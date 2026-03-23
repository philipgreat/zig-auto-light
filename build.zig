const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe = b.addExecutable(.{
        .name = "lights",
        // 0.15.x 版本的新写法：
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            //.link_libc = true,
        }),
    });
    //exe.linkage = .dynamic;
    b.installArtifact(exe);
}