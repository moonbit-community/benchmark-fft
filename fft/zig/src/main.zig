const std = @import("std");
const PI = @import("root.zig").PI;
const fft = @import("root.zig").fft;
const Complex = @import("root.zig").Complex;

fn round(n: f64) f64 {
    return @round(n * 100.0) / 100.0;
}

fn generate_inputs(len: usize, alloc: std.mem.Allocator) ![]Complex {
    var res = try alloc.alloc(Complex, len);
    for (0..len) |i| {
        const theta: f64 = @as(f64, @floatFromInt(i)) / @as(f64, @floatFromInt(len)) * PI;
        const re = 1.0 * @cos(10.0 * theta) + 0.5 * @cos(25.0 * theta);
        const im = 1.0 * @sin(10.0 * theta) + 0.5 * @sin(25.0 * theta);
        res[i] = Complex.init(round(re), round(im));
    }
    return res;
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    const size = try std.fmt.parseInt(usize, args[1], 10);
    const signals = try generate_inputs(@as(usize, 1) << @as(u6, @intCast(size)), allocator);
    defer allocator.free(signals);

    var timer = try std.time.Timer.start();
    const start = timer.read();
    try fft(signals, allocator);
    const end = timer.read();

    if (args.len > 2) {
        const file = try std.fs.cwd().openFile(args[2], .{});
        defer file.close();

        const content = try file.readToEndAlloc(allocator, std.math.maxInt(usize));
        defer allocator.free(content);

        var lines = std.mem.splitSequence(u8, content, "\n");
        var input = std.ArrayList(Complex).empty;
        defer input.deinit(allocator);

        while (lines.next()) |line| {
            if (line.len == 0) continue;

            var parts = std.mem.splitSequence(u8, line, ",");
            const re_str = parts.next() orelse return error.InvalidFormat;
            const im_str = parts.next() orelse return error.InvalidFormat;

            const re = try std.fmt.parseFloat(f64, re_str);
            const im = try std.fmt.parseFloat(f64, im_str);

            try input.append(allocator, Complex.init(re, im));
        }

        for (signals, 0..) |signal, i| {
            const expected = input.items[i];
            if (signal.re != expected.re or signal.im != expected.im) {
                std.debug.print("Mismatch at index {}: expected {d:.3} + {d:.3}i, got {d:.3} + {d:.3}i\n", .{ i, expected.re, expected.im, signal.re, signal.im });
                return error.AssertionFailed;
            }
        }

        std.debug.print("All assertions passed!\n", .{});
    } else {
        const elapsed_ns = end - start;
        const elapsed_ms = @as(f64, @floatFromInt(elapsed_ns)) / 1_000_000.0;
        std.debug.print("execution time: {d:.3} ms\n", .{elapsed_ms});
    }
}
