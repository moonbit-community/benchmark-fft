const std = @import("std");
pub const PI = std.math.pi;
pub const Complex = std.math.Complex(f64);

fn _fft(arr: []Complex, alloc: std.mem.Allocator) !void {
    const n = arr.len;
    if (n == 1) {
        return;
    }

    var a0 = try alloc.alloc(Complex, n / 2);
    var a1 = try alloc.alloc(Complex, n / 2);

    defer alloc.free(a0);
    defer alloc.free(a1);

    for (0..n / 2) |i| {
        a0[i] = arr[2 * i];
        a1[i] = arr[2 * i + 1];
    }

    try _fft(a0, alloc);
    try _fft(a1, alloc);

    const ang: f64 = -2.0 * PI / @as(f64, @floatFromInt(n));
    var w = Complex.init(1.0, 0.0);
    const wn = Complex.init(@cos(ang), @sin(ang));

    for (0..n / 2) |i| {
        const p = a0[i];
        const q = w.mul(a1[i]);
        arr[i] = p.add(q);
        arr[i + n / 2] = p.sub(q);
        w = w.mul(wn);
    }
}

pub fn fft(arr: []Complex, alloc: std.mem.Allocator) !void {
    try _fft(arr, alloc);
    const factor = std.math.sqrt(1.0 / @as(f64, @floatFromInt(arr.len)));
    for (arr) |*it| {
        it.re *= factor;
        it.im *= factor;
    }
}
