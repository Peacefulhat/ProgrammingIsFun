const std = @import("std");
pub fn build(b: *std.Build) !void {
    // we can define our module by calling b.addModule().
    // first arg passed to the this function is name of our module.
    // module name is different from package name.
    // second argument is struct
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const mod = b.addModule("json", .{
        .root_source_file = b.path("src/root.zig"),
    });

    const exe = b.addExecutable(.{
        .name = "builds_zig",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .imports = &.{
                .{ .name = "json", .module = mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(exe);
}
