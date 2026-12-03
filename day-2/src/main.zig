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
    var distance: usize = 0;
    var index: usize = 0;
    var array = try std.ArrayList(u8).initCapacity(arena, try stdin_reader.getSize());
    while (true) {
        const byte = reader.takeByte() catch |err| {
            if (err == error.EndOfStream) break;
            return err;
        };
        try array.appendBounded(byte);
        switch (byte) {
            'r' => {
                if (index >= 0) {
                    distance += 6 - index;
                    index = 0;
                }
                index = 0;
            },
            'o' => {
                if (index >= 1) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 1 - index;
                index = 1;
            },
            'y' => {
                if (index >= 2) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 2 - index;
                index = 2;
            },
            'g' => {
                if (index >= 3) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 3 - index;
                index = 3;
            },
            'b' => {
                if (index >= 4) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 4 - index;
                index = 4;
            },
            'v' => {
                if (index >= 5) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 5 - index;
                index = 5;
            },
            else => {},
        }
        // std.debug.print("{c} - dist: {} index: {} \n", .{ byte, distance, index });
    }
    std.debug.print("Distance {}\n", .{distance});

    std.mem.sort(u8, array.items, {}, lessThanFn);
    distance = 0;
    index = 0;
    for (array.items) |byte| {
        switch (byte) {
            'r' => {
                if (index >= 0) {
                    distance += 6 - index;
                    index = 0;
                }
                index = 0;
            },
            'o' => {
                if (index >= 1) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 1 - index;
                index = 1;
            },
            'y' => {
                if (index >= 2) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 2 - index;
                index = 2;
            },
            'g' => {
                if (index >= 3) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 3 - index;
                index = 3;
            },
            'b' => {
                if (index >= 4) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 4 - index;
                index = 4;
            },
            'v' => {
                if (index >= 5) {
                    distance += 6 - index;
                    index = 0;
                }
                distance += 5 - index;
                index = 5;
            },
            else => {},
        }
        // std.debug.print("{c} - dist: {} index: {} \n", .{ byte, distance, index });
    }

    std.debug.print("Distance optimized {}\n", .{distance});
}

pub fn lessThanFn(_: void, lhs: u8, rhs: u8) bool {
    const lhs_id: u8 = switch (lhs) {
        'r' => 0,
        'v' => 1,
        'b' => 2,
        'g' => 3,
        'y' => 4,
        'o' => 5,
        else => 9,
    };
    const rhs_id: u8 = switch (rhs) {
        'r' => 0,
        'v' => 1,
        'b' => 2,
        'g' => 3,
        'y' => 4,
        'o' => 5,
        else => 9,
    };
    return lhs_id < rhs_id;
}
