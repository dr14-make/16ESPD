using Test
import Pkg

const DETECTION_ENV = normpath(@__DIR__, "..", "notebooks", "lecture07", "detection-env")

# The detector's packages are test extras, not library deps: `Pkg.test` brings them in, while a
# `--project` run of this suite borrows them from the detection notebook's own environment.
if Base.find_package("ONNXRunTime") === nothing
    Pkg.activate(Pkg.instantiate, DETECTION_ENV)
    push!(LOAD_PATH, DETECTION_ENV)
end

include(joinpath(@__DIR__, "..", "notebooks", "lecture07", "detector.jl"))
using .Detector
using .Detector: decode
import Downloads
using ImageCore: N0f8, RGB
using JpegTurbo: jpeg_decode

const STILL = joinpath(@__DIR__, "..", "data", "lecture07", "dashcam_i10_trucks.jpg")

box_iou(a, b) = Detector.iou(Detection("", 0, a), Detection("", 0, b))

@testset "letterbox: long side to S, top-left, gray pad, BGR 0-255" begin
    red = fill(RGB{N0f8}(1, 0, 0), 360, 640)
    x, r = letterbox(red, 416)
    @test size(x) == (1, 3, 416, 416)
    @test r ≈ 416 / 640
    rows = round(Int, 360 * r)
    @test all(x[1, 3, 1:rows, :] .== 255) && all(x[1, 1:2, 1:rows, :] .== 0)
    @test all(x[1, :, (rows + 1):end, :] .== 114)
end

@testset "decode: anchor cell and stride to image pixels" begin
    S, r = 64, 0.5
    n = sum(abs2(S ÷ s) for s in (8, 16, 32))
    out = zeros(Float32, 1, n, 85)
    # Stride-16 grid is 4 × 4 and starts after the 8 × 8 stride-8 grid; cell (gx 2, gy 1).
    k = 64 + 1 * 4 + 2 + 1
    out[1, k, 1:4] .= (0.5, 0.25, log(2), log(1))
    out[1, k, 5] = 0.8
    out[1, k, 5 + 8] = 0.5
    dets = decode(out, S, r, 0.1)
    @test length(dets) == 1
    d = only(dets)
    @test d.class == "truck" && d.score ≈ 0.4
    # Center (2.5·16, 1.25·16) = (40, 20), size (32, 16), all over r.
    @test collect(d.box) ≈ [48, 24, 112, 56]
    @test isempty(decode(out, S, r, 0.5))
end

@testset "nms: per class, highest score first" begin
    a = Detection("car", 0.9, (0, 0, 10, 10))
    b = Detection("car", 0.6, (1, 1, 11, 11))
    c = Detection("truck", 0.7, (1, 1, 11, 11))
    d = Detection("car", 0.5, (20, 20, 30, 30))
    kept = nms([b, d, a, c])
    @test kept == [a, c, d]
end

@testset "detect finds the truck on the CC0 dashcam still" begin
    model = try
        load_detector(:nano)
    catch e
        e isa Downloads.RequestError || rethrow()
        @warn "YOLOX model download failed, skipping the detection checks" exception = e
        nothing
    end
    if model === nothing
        @test_skip "truck on the dashcam still"
    else
        img = jpeg_decode(RGB{N0f8}, STILL)
        dets = detect(model, img)
        trucks = filter(d -> d.class == "truck", dets)
        @test !isempty(trucks)
        truck = first(trucks)
        # The trailer rear in the right lane.
        @test box_iou(truck.box, (987, 499, 1170, 616)) > 0.8
        @test 0.15 < truck.score < 0.5
        @test issorted(dets; by = d -> -d.score)

        times = [(@elapsed detect(model, img)) for _ in 1:10]
        frame_ms = 1000 * sort(times)[5]
        println("YOLOX-nano full pipeline, median of 10 warm frames: $(round(frame_ms; digits = 1)) ms")
        @test frame_ms < 250
    end
end
