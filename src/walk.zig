const std = @import("std");
const Io = std.Io;
const Color = @import("color.zig").Color;

const Entry = struct {
    name: []const u8,
    is_dir: bool,
};

fn print_file(w: *Io.Writer, prefix: []const u8, name: []const u8, is_dir: bool, use_color: bool, isLast: bool) !void {
    try w.writeAll(prefix);
    try w.writeAll(if (isLast) "└── " else "├── ");

    if (is_dir) {
        try Color.blue.write(w, use_color);
        try w.print("{s}/", .{name});
        try Color.reset.write(w, use_color);
        try w.writeAll("\n");
    } else {
        try w.print("{s}\n", .{name});
    }
}

pub fn walk(io: Io, w: *Io.Writer, allocator: std.mem.Allocator, path: []const u8, use_color: bool, prefix: []const u8) !void {
    var dir = Io.Dir.cwd().openDir(io, path, .{ .iterate = true }) catch |err| {
        std.log.err("Opendir failed for '{s}': {s}", .{ path, @errorName(err) });
        return err;
    };
    defer dir.close(io);

    var entries: std.ArrayList(Entry) = .empty;
    defer {
        for (entries.items) |item| allocator.free(item.name);
        entries.deinit(allocator);
    }

    var iter = dir.iterate();
    while (try iter.next(io)) |entry| {
        if (std.mem.eql(u8, entry.name, ".") or std.mem.eql(u8, entry.name, "..")) {
            continue;
        }
        const duped = try allocator.dupe(u8, entry.name);
        errdefer allocator.free(duped);
        try entries.append(allocator, .{ .name = duped, .is_dir = (entry.kind == .directory) });
    }

    for (entries.items, 0..) |item, i| {
        const isLast = (i == entries.items.len - 1);
        try print_file(w, prefix, item.name, item.is_dir, use_color, isLast);

        if (item.is_dir) {
            const sub_path = try std.fs.path.join(allocator, &.{ path, item.name });
            defer allocator.free(sub_path);

            const next_prefix = try std.fmt.allocPrint(allocator, "{s}{s}", .{ prefix, if (isLast) "    " else "│   " });
            defer allocator.free(next_prefix);

            // recursive walk
            try walk(io, w, allocator, sub_path, use_color, next_prefix);
        }
    }
}
