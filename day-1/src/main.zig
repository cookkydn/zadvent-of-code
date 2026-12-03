const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1024]u8 = undefined;
    const file = try Io.Dir.cwd().openFile(io, "data.txt", .{});
    defer file.close(io);
    var stdin_reader: Io.File.Reader = .init(file, io, &stdin_buffer);
    const reader = &stdin_reader.interface;
    var map = std.AutoHashMap(usize, u8).init(arena);
    defer map.deinit();
    while (try reader.takeDelimiter('\n')) |line| {
        if (line.len == 0) break;
        // std.debug.print("line: {s}\n", .{line});
        const number = try std.fmt.parseInt(usize, line, 10);
        if (map.contains(number)) {
            const value = map.get(number).?;
            try map.put(number, value + 1);
        } else {
            try map.put(number, 1);
        }
    }
    var best: [3]u8 = .{ 0, 0, 0 };
    var worst: [3]u8 = .{ std.math.maxInt(u8), std.math.maxInt(u8), std.math.maxInt(u8) };
    var best_key: [3]usize = .{ 0, 0, 0 };
    var worst_key: [3]usize = .{ 0, 0, 0 };
    var iterator = map.keyIterator();
    while (iterator.next()) |key| {
        const value = map.get(key.*).?;
        // Best key
        if (value >= best[0]) {
            best[2] = best[1];
            best[1] = best[0];
            best[0] = value;
            best_key[2] = best_key[1];
            best_key[1] = best_key[0];
            best_key[0] = key.*;
        } else if (value >= best[1]) {
            best[2] = best[1];
            best[1] = value;
            best_key[2] = best_key[1];
            best_key[1] = key.*;
        } else if (value > best[2]) {
            best[2] = value;
            best_key[2] = key.*;
        }

        // Worst key
        if (value <= worst[0]) {
            worst[2] = worst[1];
            worst[1] = worst[0];
            worst[0] = value;
            worst_key[2] = worst_key[1];
            worst_key[1] = worst_key[0];
            worst_key[0] = key.*;
        } else if (value <= worst[1]) {
            worst[2] = worst[1];
            worst[1] = value;
            worst_key[2] = worst_key[1];
            worst_key[1] = key.*;
        } else if (value < worst[2]) {
            worst[2] = value;
            worst_key[2] = key.*;
        }
    }

    std.debug.print(
        "Best: {}({}) {}({}) {}({})\nproduct: {}\n",
        .{
            best_key[0],
            best[0],
            best_key[1],
            best[1],
            best_key[2],
            best[2],
            best_key[0] * best_key[1] * best_key[2],
        },
    );
    std.debug.print(
        "Worst: {}({}) {}({}) {}({})\nproduct: {}\n",
        .{
            worst_key[0],
            worst[0],
            worst_key[1],
            worst[1],
            worst_key[2],
            worst[2],
            worst_key[0] * worst_key[1] * worst_key[2],
        },
    );
}
