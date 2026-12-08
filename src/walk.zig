const std = @import("std");
const Io = std.Io;
const Color = @import("color.zig").Color;

pub fn walk(io: Io, w: *Io.Writer, path: []const u8, use_color: bool) !void {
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
            // is dir
            try Color.blue.write(w, use_color);
            try w.print("{s}/", .{entry.name});
            try Color.reset.write(w, use_color);
            try w.writeAll("\n");
        } else if (entry.kind == .sym_link) {
            // is sym_link
            try Color.green.write(w, use_color);
            try w.print("{s}/", .{entry.name});
            try Color.reset.write(w, use_color);
            try w.writeAll("\n");
        } else {
            // is File
            try w.print("{s}\n", .{entry.name});
        }
    }
}
