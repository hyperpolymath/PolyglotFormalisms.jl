# SPDX-License-Identifier: MPL-2.0
using Test
using TOML

@testset "Project.toml" begin
    root = pkgdir(PolyglotFormalisms)
    project = TOML.parsefile(joinpath(root, "Project.toml"))
    weakdeps = project["weakdeps"]
    extensions = project["extensions"]

    # A uuid made of one repeated digit is a placeholder: no package has it, so
    # the dependency cannot be resolved and its extension can never load.
    for (name, uuid) in merge(project["deps"], weakdeps)
        @test length(unique(replace(uuid, "-" => ""))) > 1
        @test haskey(project["compat"], name)
    end

    # Every extension has a file and a declared trigger, and no file is orphaned.
    for (extension, trigger) in extensions
        @test isfile(joinpath(root, "ext", extension * ".jl"))
        @test haskey(weakdeps, trigger)
    end
    @test Set(readdir(joinpath(root, "ext"))) == Set(string.(keys(extensions), ".jl"))
end
