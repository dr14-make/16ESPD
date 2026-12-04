"""
    DetectionPlots

Plots of [`Detector`](@ref) output for the detection notebook and the deck: a frame with its
labeled boxes, and the per-frame scores a tracker receives. Plots' plotly backend; include
`detector.jl` first.
"""
module DetectionPlots

using Plots
using ..Detector: Detection, class_color, draw_boxes, label, score_track

export boxes_plot, scores_plot

"""
    boxes_plot(img, dets; fontsize = 16, width = 960) -> Plots.Plot

`img` with each detection's box burned in and a label `class score` on a tab of the box's color
above it, in image pixel coordinates, `width` pixels wide at the image's aspect ratio.
"""
function boxes_plot(img, dets::AbstractVector{Detection}; fontsize = 16, width = 960)
    h, w = size(img)
    # Plots' plotly backend draws a color matrix transposed and bottom-up; this undoes both.
    p = plot(permutedims(draw_boxes(img, dets)); yflip = true, xlims = (0.5, w + 0.5),
        ylims = (0.5, h + 0.5), size = (width, round(Int, width * h / w)), axis = false,
        ticks = false, grid = false, legend = false, margin = 0Plots.mm)
    px = w / width
    tab_h = 1.9 * fontsize * px
    placed = NTuple{4, Float64}[]
    overlaps(a, b) = a[1] < b[3] && b[1] < a[3] && a[2] < b[4] && b[2] < a[4]
    free(t) = !any(q -> overlaps(t, q), placed)
    for d in dets
        x1, y1, x2, y2 = d.box
        tab_w = 0.75 * fontsize * length(label(d)) * px
        # Above the box at its left edge, else at its right edge, else below it, else stacked
        # higher up with a leader line down to the box.
        tabs = ((x1, y1 - tab_h), (x2 - tab_w, y1 - tab_h), (x1, y2))
        i = findfirst(t -> free((t[1], t[2], t[1] + tab_w, t[2] + tab_h)), tabs)
        left, top = i === nothing ? (x1, y1 - tab_h) : tabs[i]
        if i === nothing
            while !free((left, top, left + tab_w, top + tab_h))
                top -= tab_h
            end
            plot!(p, [x1 + 1, x1 + 1], [top + tab_h, y1]; color = class_color(d.class),
                linewidth = 2)
        end
        push!(placed, (left, top, left + tab_w, top + tab_h))
        plot!(p, Shape([left, left + tab_w, left + tab_w, left],
                [top, top, top + tab_h, top + tab_h]);
            fillcolor = class_color(d.class), linewidth = 0)
        annotate!(p, left + 0.2 * fontsize * px, top + tab_h / 2,
            text(label(d), fontsize, :black, :left, :vcenter))
    end
    return p
end

"""
    scores_plot(frames, frame) -> Plots.Plot

Left: the best score of each class in frame `frame` of `frames` (one detection list per frame).
Right: each class's best score over all frames, 0 where a frame missed it, with `frame` marked.
"""
function scores_plot(frames::AbstractVector{<:AbstractVector{Detection}}, frame::Integer)
    classes = unique(d.class for dets in frames for d in dets)
    current = [score_track(frames[frame:frame], c)[1] for c in classes]
    bars = bar(classes, current; color = class_color.(classes), ylims = (0, 1),
        ylabel = "score", title = "frame $frame", legend = false)
    track = plot(; xlabel = "frame", ylabel = "score", ylims = (0, 1), title = "per frame",
        xlims = (0.5, length(frames) + 0.5), legend = :topright)
    for c in classes
        plot!(track, 1:length(frames), score_track(frames, c); label = c,
            color = class_color(c), marker = :circle, linewidth = 2)
    end
    vline!(track, [frame]; color = :gray, linestyle = :dash, label = "")
    return plot(bars, track; layout = (1, 2), size = (960, 320))
end

end
