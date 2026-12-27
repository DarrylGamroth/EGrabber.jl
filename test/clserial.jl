@testset "Serial library selected at first use" begin
    # Keep the mock in its own process so later tests can load the real SDK.
    mktempdir() do directory
        library = joinpath(directory, "libclseregl.so")
        source = joinpath(@__DIR__, "clserial.c")
        run(`cc -fPIC -shared $source -o $library`)
        project = dirname(Base.active_project())
        script = """
            using EGrabber, Test
            using EGrabber.ClSerial
            withenv("EURESYS_EGRABBER_LIB64" => ARGS[1]) do
                @test GetManufacturerInfo() == ("Test Serial", CL_DLL_VERSION_2_1)
                @test SerialWrite(C_NULL, "Aÿ", 42) == 2
                @test SerialWrite(C_NULL, UInt8[], 42) == 0
                @test_throws ClSerialError SerialWrite(C_NULL, "A", 42)
            end
            @test GetManufacturerInfo() == ("Test Serial", CL_DLL_VERSION_2_1)
            """
        julia = Base.julia_cmd()
        @test success(`$julia --startup-file=no --project=$project -e $script $directory`)
    end
end
