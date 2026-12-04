"""
    Detector

YOLOX object detection on the CPU through ONNX Runtime: [`load_detector`](@ref) fetches and
opens a YOLOX model, [`detect`](@ref) turns an image into a list of [`Detection`](@ref)s, and
[`draw_boxes`](@ref) burns them into a copy of the image.

The models are the official ONNX exports of YOLOX (Megvii, Apache-2.0), downloaded on first use
into a cache outside the repository and checked against a pinned SHA-256. The module needs
ONNXRunTime, ImageCore and ImageTransformations, which live in `detection-env/` next to this file,
not in the course library.

Image coordinates throughout: pixels, `x` to the right and `y` down from the top-left corner of
the image, so a box `(x1, y1, x2, y2)` has `x1 < x2` and `y1 < y2`.
"""
module Detector

import ONNXRunTime as ORT
using Downloads: download
using ImageCore: Colorant, N0f8, RGB, channelview
using ImageTransformations: imresize
using SHA: sha256

export COCO_CLASSES, Detection, YOLOX, best_scores, detect, draw_boxes, label, letterbox,
    load_detector, nms, score_track

"COCO's 80 class names, in the order of YOLOX's class outputs."
const COCO_CLASSES = Tuple(split("""
    person bicycle car motorcycle airplane bus train truck boat traffic_light fire_hydrant
    stop_sign parking_meter bench bird cat dog horse sheep cow elephant bear zebra giraffe backpack
    umbrella handbag tie suitcase frisbee skis snowboard sports_ball kite baseball_bat
    baseball_glove skateboard surfboard tennis_racket bottle wine_glass cup fork knife spoon bowl
    banana apple sandwich orange broccoli carrot hot_dog pizza donut cake chair couch potted_plant
    bed dining_table toilet tv laptop mouse remote keyboard cell_phone microwave oven toaster sink
    refrigerator book clock vase scissors teddy_bear hair_drier toothbrush"""))

const RELEASE = "https://github.com/Megvii-BaseDetection/YOLOX/releases/download/0.1.1rc0"

"Official YOLOX ONNX exports: download URL, SHA-256 and the square input size they expect."
const MODELS = Dict(
    :nano => (url = "$RELEASE/yolox_nano.onnx", input = 416,
        sha256 = "c789161ed43c8269fcd4e67c67eeeb4e80c622da2eb296a20bc6007bd18a0b7d"),
    :s => (url = "$RELEASE/yolox_s.onnx", input = 640,
        sha256 = "c5c2d13e59ae883e6af3b45daea64af4833a4951c92d116ec270d9ddbe998063"),
)

default_cache() = get(ENV, "YOLOX_CACHE", joinpath(first(DEPOT_PATH), "yolox"))

"""
    Detection(class, score, box)

One detected object: its COCO `class` name, its `score` in [0, 1] (objectness times class
probability) and its `box = (x1, y1, x2, y2)` in image pixels.
"""
struct Detection
    class::String
    score::Float32
    box::NTuple{4, Float32}
end

"`\"truck 0.24\"`: the class and the score to two decimals."
label(d::Detection) = string(d.class, " ", round(d.score; digits = 2))

"A YOLOX model opened in ONNX Runtime, with the square input size `input` it was exported for."
struct YOLOX
    session::Any
    input::Int
end

"""
    fetch_model(name; cache_dir) -> path

The path of model `name` (`:nano` or `:s`) in `cache_dir`, downloaded first if missing. Errors
when the file's SHA-256 is not the pinned one, so a changed upstream file is never run.
"""
function fetch_model(name::Symbol; cache_dir = default_cache())
    spec = MODELS[name]
    path = joinpath(cache_dir, basename(spec.url))
    isfile(path) && hash_of(path) == spec.sha256 && return path
    mkpath(cache_dir)
    partial = download(spec.url, path * ".part")
    got = hash_of(partial)
    if got != spec.sha256
        rm(partial; force = true)
        error("$(spec.url) has SHA-256 $got, expected $(spec.sha256)")
    end
    mv(partial, path; force = true)
    return path
end

hash_of(path) = bytes2hex(open(sha256, path))

"""
    load_detector(name = :nano; cache_dir) -> YOLOX

Open YOLOX-`name` (`:nano`, 416 px input, or `:s`, 640 px) on the CPU, downloading it on first
use. `cache_dir` defaults to `\$YOLOX_CACHE`, or `yolox/` in the first Julia depot.
"""
function load_detector(name::Symbol = :nano; cache_dir = default_cache())
    path = fetch_model(name; cache_dir)
    return YOLOX(ORT.load_inference(path; execution_provider = :cpu), MODELS[name].input)
end

"""
    letterbox(img, S) -> (x, r)

YOLOX's input for `img`: scaled by `r` so its long side fits `S`, placed at the top left of an
`S × S` gray (114) canvas, as a `1 × 3 × S × S` Float32 array in BGR order and 0–255 values. A
pixel at `(x, y)` in `img` lands at `(r x, r y)` in the canvas.
"""
function letterbox(img::AbstractMatrix{<:Colorant}, S::Integer)
    h, w = size(img)
    r = min(S / h, S / w)
    nh, nw = round(Int, h * r), round(Int, w * r)
    rgb = channelview(RGB{Float32}.(imresize(img, (nh, nw))))
    x = fill(114.0f0, 1, 3, S, S)
    for (bgr, c) in enumerate((3, 2, 1))
        x[1, bgr, 1:nh, 1:nw] .= 255 .* @view rgb[c, :, :]
    end
    return x, r
end

"""
    decode(out, S, r, conf) -> Vector{Detection}

Every anchor of the raw YOLOX output `out` (`1 × N × 85`: center offsets, log sizes, objectness,
80 class probabilities) whose best class scores at least `conf`, in image pixels. Anchors run
over the strides 8, 16 and 32, row by row: the box center is `(offset + cell) · stride` and its
size `exp(log size) · stride`, both divided by the letterbox scale `r`.
"""
function decode(out::AbstractArray{<:Real, 3}, S::Integer, r::Real, conf::Real)
    dets = Detection[]
    k = 0
    for stride in (8, 16, 32)
        g = S ÷ stride
        for gy in 0:(g - 1), gx in 0:(g - 1)
            k += 1
            obj = out[1, k, 5]
            obj < conf && continue
            p, c = findmax(@view out[1, k, 6:end])
            score = obj * p
            score < conf && continue
            cx = (out[1, k, 1] + gx) * stride
            cy = (out[1, k, 2] + gy) * stride
            bw = exp(out[1, k, 3]) * stride
            bh = exp(out[1, k, 4]) * stride
            box = ((cx - bw / 2) / r, (cy - bh / 2) / r, (cx + bw / 2) / r, (cy + bh / 2) / r)
            push!(dets, Detection(COCO_CLASSES[c], score, Float32.(box)))
        end
    end
    k == size(out, 2) || error("output has $(size(out, 2)) anchors, input size $S gives $k")
    return dets
end

function iou(a::Detection, b::Detection)
    iw = max(0, min(a.box[3], b.box[3]) - max(a.box[1], b.box[1]))
    ih = max(0, min(a.box[4], b.box[4]) - max(a.box[2], b.box[2]))
    inter = iw * ih
    area(d) = (d.box[3] - d.box[1]) * (d.box[4] - d.box[2])
    return inter / (area(a) + area(b) - inter)
end

"""
    nms(dets; iou_max = 0.45) -> Vector{Detection}

Greedy per-class non-maximum suppression: highest score first, a detection is kept unless a kept
one of the same class overlaps it by an intersection over union of `iou_max` or more. Boxes of
different classes never suppress each other. Sorted by descending score.
"""
function nms(dets::AbstractVector{Detection}; iou_max::Real = 0.45)
    keep = Detection[]
    for d in sort(dets; by = d -> -d.score)
        all(k -> k.class != d.class || iou(k, d) < iou_max, keep) && push!(keep, d)
    end
    return keep
end

function clip(d::Detection, h, w)
    x1, y1, x2, y2 = d.box
    return Detection(d.class, d.score, (clamp(x1, 0, w), clamp(y1, 0, h), clamp(x2, 0, w),
        clamp(y2, 0, h)))
end

"""
    detect(model, img; conf = 0.1, iou_max = 0.45) -> Vector{Detection}

The objects YOLOX finds in `img`: letterbox, inference, decode, per-class NMS, boxes clipped to
the image. Only detections scoring at least `conf` are returned, highest score first.
"""
function detect(model::YOLOX, img::AbstractMatrix{<:Colorant}; conf::Real = 0.1,
        iou_max::Real = 0.45)
    S = model.input
    x, r = letterbox(img, S)
    session = model.session
    out = session(Dict(only(session.input_names) => x))[only(session.output_names)]
    h, w = size(img)
    return [clip(d, h, w) for d in nms(decode(out, S, r, conf); iou_max)]
end

"""
    best_scores(dets) -> Vector{Pair{String, Float32}}

The highest score of each class in `dets`, highest first.
"""
function best_scores(dets::AbstractVector{Detection})
    best = Dict{String, Float32}()
    for d in dets
        best[d.class] = max(get(best, d.class, 0.0f0), d.score)
    end
    return sort!(collect(best); by = p -> -p.second)
end

"""
    score_track(frames, class) -> Vector{Float32}

For each frame's detections in `frames`, the best score of `class`, or 0 when that frame missed
it: the per-frame signal a tracker receives for one kind of object.
"""
score_track(frames, class::AbstractString) =
    [maximum((d.score for d in dets if d.class == class); init = 0.0f0) for dets in frames]

# Okabe-Ito: distinguishable under the common color-vision deficiencies.
const PALETTE = [RGB{N0f8}(reinterpret(N0f8, UInt8(r)), reinterpret(N0f8, UInt8(g)),
    reinterpret(N0f8, UInt8(b))) for (r, g, b) in ((230, 159, 0), (86, 180, 233), (0, 158, 115),
    (240, 228, 66), (0, 114, 178), (213, 94, 0), (204, 121, 167))]

"The overlay color of `class`, fixed per class so a class keeps its color across frames."
class_color(class::AbstractString) =
    PALETTE[mod1(something(findfirst(==(class), COCO_CLASSES), 1), length(PALETTE))]

"""
    draw_boxes(img, dets; thickness = 3) -> Matrix{RGB{N0f8}}

A copy of `img` with each detection's box outlined `thickness` pixels wide, inside the box, in
its class color.
"""
function draw_boxes(img::AbstractMatrix{<:Colorant}, dets; thickness::Integer = 3)
    out = RGB{N0f8}.(img)
    h, w = size(out)
    for d in dets
        x1, y1, x2, y2 = d.box
        c1, r1 = clamp(floor(Int, x1) + 1, 1, w), clamp(floor(Int, y1) + 1, 1, h)
        c2, r2 = clamp(ceil(Int, x2), 1, w), clamp(ceil(Int, y2), 1, h)
        t = thickness - 1
        color = class_color(d.class)
        out[r1:min(r1 + t, r2), c1:c2] .= color
        out[max(r2 - t, r1):r2, c1:c2] .= color
        out[r1:r2, c1:min(c1 + t, c2)] .= color
        out[r1:r2, max(c2 - t, c1):c2] .= color
    end
    return out
end

end
