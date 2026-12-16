// NOTE
// I did not find the solution for part two yet

const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    // Default code to read a file
    const io = init.io;
    const arena = init.arena.allocator();
    var stdin_buffer: [1024]u8 = undefined;
    const file = try Io.Dir.cwd().openFile(io, "data.txt", .{});
    defer file.close(io);
    var stdin_reader: Io.File.Reader = .init(file, io, &stdin_buffer);
    const reader = &stdin_reader.interface;

    // The actual solution
    var array = try std.ArrayList(bool).initCapacity(arena, try stdin_reader.getSize());
    var width: usize = 0;
    var height: usize = 0;
    var i: usize = 0;
    var square_count: usize = 0;
    while (true) {
        const byte = reader.takeByte() catch |err| {
            if (err == error.EndOfStream) break;
            return err;
        };
        switch (byte) {
            '#' => {
                try array.appendBounded(true);
            },
            '.' => {
                try array.appendBounded(false);
            },
            '\n' => {
                height += 1;
                if (width == 0) {
                    width = i;
                }
            },
            else => {},
        }
        i += 1;
    }
    for (0..(width - 2)) |_| {
        for (array.items, 0..) |elem, id| {
            if (elem) {
                const rel_id = id % width;
                for ((id + 1)..(id + width - rel_id)) |j| {
                    if (array.items[j]) {
                        const sq_length = j - id;
                        if (id + sq_length * width >= array.items.len) {
                            continue;
                        }
                        if (!array.items[id + sq_length * width]) {
                            continue;
                        }
                        if (!array.items[id + sq_length * (width + 1)]) {
                            continue;
                        }
                        square_count += 1;
                    }
                }
            }
        }
        print_grid(array.items, width, height);

        rotate_grid(&array.items, width, height);
    }
    print_grid(array.items, width, height);
    std.debug.print("I counted {d} squares\n", .{square_count});
}

pub fn rotate_grid(items: *[]bool, width: usize, height: usize) void {
    var array = items.*;
    var m = height;
    var n = width;
    var row: usize = 0;
    var col: usize = 0;
    var prev = false;
    var curr = false;
    while (row < m and col < n) {
        if (row + 1 == m or col + 1 == n) break;

        prev = array[(row + 1) * width + col];

        for (col..n) |i| {
            curr = array[row * width + i];
            array[row * width + i] = prev;
            prev = curr;
        }
        row += 1;
        for (row..m) |i| {
            curr = array[i * width + (n - 1)];
            array[i * width + (n - 1)] = prev;
            prev = curr;
        }
        n -= 1;
        if (row < m) {
            var i = n - 1;
            while (i >= row) : (i -= 1) {
                curr = array[(m - 1) * width + i];
                array[(m - 1) * width + i] = prev;
                prev = curr;
            }
        }
        m -= 1;

        if (col < n) {
            var i = m;
            while (i >= row) : (i -= 1) {
                curr = array[i * width + col];
                array[i * width + col] = prev;
                prev = curr;
            }
        }
        col += 1;
    }
}

pub fn print_grid(items: []bool, width: usize, height: usize) void {
    for (0..width) |a| {
        for (0..height) |b| {
            if (items[a * width + b]) std.debug.print("#", .{}) else std.debug.print(".", .{});
        }
        std.debug.print("\n", .{});
    }
    std.debug.print("\n", .{});
}
