const std = @import("std");
const Io = std.Io;

const Color = @import("color.zig").Color;
const walk = @import("walk.zig").walk;

pub fn main(init: std.process.Init) !void {
    var path: []const u8 = ".";

    const arena: std.mem.Allocator = init.arena.allocator();

    // Accessing command line arguments:
    const args = try init.minimal.args.toSlice(arena);
    const argc = args.len;
    var use_color = true;

    // path flag
    if (argc > 1) {
        path = args[1];
    }

    // color flag
    if (argc > 2) {
        use_color = if (std.mem.eql(u8, args[2], "n")) false else true;
    }

    const io = init.io;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;
    try walk(io, stdout_writer, arena, path, use_color, "");

    try stdout_writer.flush(); // Don't forget to flush!
}
