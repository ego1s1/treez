const std = @import("std");
const Io = std.Io;

const treez = @import("treez");
const Color = @import("color.zig").Color;
const walk = @import("walk.zig").walk;

pub fn main(init: std.process.Init) !void {
    var path: []const u8 = ".";

    // This is appropriate for anything that lives as long as the process.
    const arena: std.mem.Allocator = init.arena.allocator();

    // Accessing command line arguments:
    const args = try init.minimal.args.toSlice(arena);
    const argc = args.len;
    var use_color = true;
    if (argc > 1) {
        path = args[1];
    }

    if (argc > 2) {
        use_color = if (std.mem.eql(u8, args[2], "n")) false else true;
    }

    // In order to do I/O operations need an `Io` instance.
    const io = init.io;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;
    try walk(io, stdout_writer, arena, path, use_color, 1);

    //try stdout_writer.print("Path {s}\n", .{path});

    try stdout_writer.flush(); // Don't forget to flush!
}
