module StudentCheckTests
using Test
include("../scripts/handson08_student.jl")
const H = VehicleSystemsComponents.HandsOn08

passes(result, n) = length(result.rows) == n && all(r -> r.pass, result.rows) && isempty(result.failures)

@testset "Student checks pass the reference components" begin
    @test passes(check_acc(H.ReferenceACC), 21)
    @test passes(check_aeb(H.ReferenceAEBRun), 14)
    @test passes(check_lane(H.ReferenceLaneKeeper), 5)
end

@testset "Copies into a student project" begin
    mktempdir() do dir
        notebook = get_scoring_notebook(dir)
        @test notebook == joinpath(dir, "08-scoring.pluto.jl")
        @test read(notebook) == read(joinpath(@__DIR__, "..", "notebooks", "lecture08", "08-scoring.pluto.jl"))
        @test uperm(notebook) & 0x02 != 0
        write(notebook, "edited")
        @test_throws ErrorException get_scoring_notebook(dir)
        @test read(notebook, String) == "edited"
        get_scoring_notebook(dir; force = true)
        @test read(notebook, String) != "edited"

        @test_throws ErrorException get_validation_script(dir)
        @test !isfile(joinpath(dir, "validate_lecture08.jl"))
        write(joinpath(dir, "Project.toml"), "name = \"MyCar\"\n")
        script = get_validation_script(dir)
        @test read(script) == read(joinpath(@__DIR__, "..", "scripts", "templates", "validate_lecture08.jl"))
        @test !any(x -> x isa Expr && x.head in (:error, :incomplete), Meta.parseall(read(script, String)).args)
        write(script, "edited")
        @test_throws ErrorException get_validation_script(dir)
        @test read(script, String) == "edited"
        get_validation_script(dir; force = true)
        @test read(script, String) != "edited"
    end
end
end
