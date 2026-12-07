const std = @import("std");
const Io = std.Io;

const treez = @import("treez");
const Color = @import("color.zig");

fn walk(io: Io, path: []const u8) !void {
    var dir = Io.Dir.cwd().openDir(io, path, .{ .iterate = true }) catch |err| {
        std.log.err("Opendir failed for '{s}': {s}", .{ path, @errorName(err) });
        return err;
    };
    defer dir.close(io);

    var iter = dir.iterate();
    while (try iter.next(io)) |entry| {
        if (entry.kind == .directory) {
            // is dir
            try Color.blue.write(w, use_color);
        } else {
            // is File

        }
    }
}

pub fn main(init: std.process.Init) !void {
    var path: []const u8 = ".";

    // This is appropriate for anything that lives as long as the process.
    const arena: std.mem.Allocator = init.arena.allocator();

    // Accessing command line arguments:
    const args = try init.minimal.args.toSlice(arena);
    const argc = args.len;
    if (argc > 1) {
        path = args[1];
    }

    for (args) |arg| {
        std.log.info("arg: {s}", .{arg});
    }

    // In order to do I/O operations need an `Io` instance.
    const io = init.io;

    // Stdout is for the actual output of your application, for example if you
    // are implementing gzip, then only the compressed bytes should be sent to
    // stdout, not any debugging messages.
    //var stdout_buffer: [1024]u8 = undefined;
    //var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    // const stdout_writer = &stdout_file_writer.interface;
    const err = walk(io, path);
    return err;

    //try stdout_writer.print("Path {s}\n", .{path});

    //try stdout_writer.flush(); // Don't forget to flush!
    //
}

fn printPathInfo(w: *Io.Writer, path: []const u8) !void {
    try w.print("Path: {s}\n", .{path});
}
