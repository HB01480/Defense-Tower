const std = @import("std");


pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    
    const sdl3_dep = b.dependency("sdl3", .{
        .target = target,
        .optimize = optimize,

        .ext_image = true,
        .ext_mixer = true,
        // .ext_net = false,
        // .ext_shadercross = false,
        // .ext_shadercross_dxc = false,
        .ext_ttf = true,
        // .log_message_stack_size = 1024,
        // .main = false,
        // .renderer_debug_text_stack_size = 1024,

        // Options passed directly to https://github.com/castholm/SDL (SDL3 C Bindings):
        // .c_sdl_preferred_linkage = .static,
        // .c_sdl_strip = false,
        // .c_sdl_sanitize_c = .off,
        // .c_sdl_lto = .none,
        // .c_sdl_emscripten_pthreads = false,
        // .c_sdl_install_build_config_h = false,

        // Options if `ext_image` is enabled:
        // .image_enable_bmp = true,
        // .image_enable_gif = true,
        // .image_enable_jpg = true,
        // .image_enable_lbm = true,
        // .image_enable_pcx = true,
        .image_enable_png = true,
        // .image_enable_pnm = true,
        // .image_enable_qoi = true,
        .image_enable_svg = true,
        // .image_enable_tga = true,
        // .image_enable_xcf = true,
        // .image_enable_xpm = true,
        // .image_enable_xv = true,
        // 
        // Options if `ext_mixer` is enabled:
        // .mixer_shared = false,
        // 
        // Options if `ext_net` is enabled:
        // .net_shared = false,
    });

    const exe_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),

        .target = target,
        .optimize = optimize,

        .imports = &.{
            .{.name = "sdl3", .module = sdl3_dep.module("sdl3") },
        }
    });

    const options = b.addOptions();
    options.addOption(bool, "debug", optimize == .debug);

    exe_mod.addOptions("build_options", options);

    const exe = b.addExecutable(.{
        .name = "Defense_Tower",
        .root_module = exe_mod,
    });

    b.installArtifact(exe);

    // This is where the interesting part begins.
    // As you can see we are re-defining the same executable but
    // we're binding it to a dedicated build step.
    const check_exe = b.addExecutable(.{
        .name = "foo",
        .root_module = exe_mod,
    });
    // There is no `b.installArtifact(exe_check);` here.

    const check = b.step("check", "Check if the app compiles");
    check.dependOn(&check_exe.step);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());
}
