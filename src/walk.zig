const std = @import("std");
const Io = std.Io;
const Color = @import("color.zig").Color;

fn print_file(w: *Io.Writer, name: []const u8, is_dir: bool, use_color: bool, depth: usize) !void {
    if (is_dir) {
        // is dir
        try w.splatByteAll(' ', depth * 2);
        try Color.blue.write(w, use_color);
        try w.print("{s}/", .{name});
        try Color.reset.write(w, use_color);
        try w.writeAll("\n");
    } else {
        // is File
        try w.splatByteAll(' ', depth * 2);
        try w.print("{s}\n", .{name});
    }
}

pub fn walk(io: Io, w: *Io.Writer, allocator: std.mem.Allocator, path: []const u8, use_color: bool, depth: usize) !void {
    var dir = Io.Dir.cwd().openDir(io, path, .{ .iterate = true }) catch |err| {
        std.log.err("Opendir failed for '{s}': {s}", .{ path, @errorName(err) });
        return err;
    };
    defer dir.close(io);

    var iter = dir.iterate();

    while (try iter.next(io)) |entry| {
        // ignore files
        if (std.mem.eql(u8, entry.name, ".") or std.mem.eql(u8, entry.name, "..")) {
            continue;
        }

        if (entry.kind == .directory) {
            try print_file(w, entry.name, true, use_color, depth);

            // walk to sub path
            const sub_path = try std.fs.path.join(allocator, &.{ path, entry.name });
            defer allocator.free(sub_path);
            try walk(io, w, allocator, sub_path, use_color, depth + 1);
        } else {
            try print_file(w, entry.name, false, use_color, depth);
        }
    }
}
