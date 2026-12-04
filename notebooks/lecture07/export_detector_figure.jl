"""
Runs the detection notebook headless and writes its boxes figure to the Lecture 7 deck as
`slides/decks/lecture-07/public/figures/06-detector-boxes.jpg`.

    julia +dyad-3.5.0 --project=notebooks/lecture07/detection-env notebooks/lecture07/export_detector_figure.jl
"""
module ExportDetectorFigure

started = time()
include(joinpath(@__DIR__, "04-detection.pluto.jl"))
println("notebook ran in $(round(time() - started; digits = 1)) s; ",
    "$(round(frame_ms; digits = 1)) ms per frame")
foreach(d -> println("  ", label(d), "  box ", round.(Int, d.box)), detections[frame])

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-07", "public", "figures",
    "06-detector-boxes.jpg")

p = boxes_plot(frames[1], detections[1]; fontsize = 22, width = 1280)
width, height = p[:size]
PlotlyKaleido.is_running() || PlotlyKaleido.restart()
figure = Plots.plotlybase_syncplot(p)
# Plots hands the image's `z` over already transposed, and PlotlyBase flags any matrix `z` with
# `transpose = true` on top: the image comes out transposed. Rows, unflagged.
for trace in figure.data
    z = get(trace.fields, :z, nothing)
    if z isa AbstractMatrix
        trace["z"] = [collect(c) for c in eachcol(z)]
        trace["transpose"] = false
    end
end
# The image fills the figure edge to edge, with no room kept for the axes Plots hides.
figure.layout[:margin] = Dict(:l => 0, :r => 0, :t => 0, :b => 0)
for axis in (:xaxis, :yaxis)
    figure.layout[axis][:domain] = [0, 1]
    figure.layout[axis][:visible] = false
end
PlotlyKaleido.savefig(OUT, figure; width, height, format = "jpeg")
filesize(OUT) > 0 || error("$(basename(OUT)) was written empty")
println("wrote ", OUT)

end
