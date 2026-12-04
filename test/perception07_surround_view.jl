# Lecture 7 surround view: four calibrated views stitch into the road as it is, and a camera off
# its calibration tears the seam where its view overlaps its neighbors'.

include("../notebooks/lecture07/surround_view.jl")
using .CameraGeometry, .SurroundView

const L07_RIG = surround_rig()
const L07_GRID = surround_grid()
const L07_SCENE = surround_scene()
const L07_STITCH = stitch(render_views(L07_SCENE, L07_RIG), L07_RIG, L07_GRID)

@testset "Lecture 7 surround view: the calibrated stitch is the road" begin
    s = L07_STITCH
    seen = sum(w -> w .> 0, s.weights)
    # Every camera overlaps its two neighbors; opposite cameras never meet.
    @test count(>=(2), seen) > 15_000
    @test count(>=(3), seen) == 0

    # Against the road itself at each covered cell's center: only resampling blur at paint and
    # checker edges is left. Measured 0.059.
    covered = findall(>(0), seen)
    truth = [L07_SCENE(ground_point(L07_GRID, I[1], I[2])...) for I in covered]
    @test sqrt(sum(abs2, s.image[covered] .- truth) / length(covered)) < 0.07

    # Measured 0.040 against a checker contrast of 0.77.
    @test seam_error(s) < 0.05
end

@testset "Lecture 7 surround view: 2° of pitch on one camera tears its seams" begin
    left = 3
    @test keys(L07_RIG)[left] == :left
    bumped = merge(L07_RIG, (; left = with_pose_error(L07_RIG.left; pitch = deg2rad(2))))
    s = stitch(render_views(L07_SCENE, bumped), L07_RIG, L07_GRID)

    # Measured 0.213 against 0.040, a ratio of 5.3.
    @test seam_error(s) > 4 * seam_error(L07_STITCH)
    # The tear is confined to the bumped camera's seams.
    @test seam_error(s, 1, left) > 4 * seam_error(L07_STITCH, 1, left)
    @test seam_error(s, 2, left) > 4 * seam_error(L07_STITCH, 2, left)
    @test seam_error(s, 1, 4) == seam_error(L07_STITCH, 1, 4)
    @test seam_error(s, 2, 4) == seam_error(L07_STITCH, 2, 4)
end
