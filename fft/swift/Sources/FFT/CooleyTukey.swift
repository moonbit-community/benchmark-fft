import Foundation

@_optimize(speed)
public func fft(_ arr: inout [Complex]) {
    let n = arr.count

    // Validate: n must be power of two
    guard n > 0 && (n & (n - 1)) == 0 else {
        fatalError("FFT requires array size to be a power of two. Got: \(n)")
    }

    // Step 1: Precompute log2(n)
    let log2n = n.bitWidth - n.leadingZeroBitCount - 1 // e.g., n=4 → 64-61-1 = 2

    // Step 2: Bit-reversal permutation (only reverse log2n bits!)
    for i in 0..<n {
        let reversed = bitReverse(i, width: log2n)
        if i < reversed {
            arr.swapAt(i, reversed)
        }
    }

    // Step 3: Iterative Cooley-Tukey FFT
    arr.withUnsafeMutableBufferPointer { buffer in
    var len = 2
    while len <= n {
        let halfLen = len / 2
        let ang = -2.0 * Double.pi / Double(len)
        let wn = Complex(real: cos(ang), imag: sin(ang))

        var start = 0
        while start < n {
            var w = Complex(real: 1, imag: 0)
            var j = 0
            while j < halfLen {
                let u = buffer[start + j]
                let v = w * buffer[start + j + halfLen]
                buffer[start + j] = u + v
                buffer[start + j + halfLen] = u - v
                w = w * wn
                j &+= 1
            }
            start &+= len
        }

        len &<<= 1
    }
}

    // Step 4: Normalize
    let factor = 1.0 / sqrt(Double(n))
    for i in 0..<n {
        arr[i] = arr[i] * factor
    }
}

private func bitReverse(_ x: Int, width: Int) -> Int {
    var v = UInt(bitPattern: x)
    v = (v & 0x5555555555555555) << 1 | (v & 0xAAAAAAAAAAAAAAAA) >> 1
    v = (v & 0x3333333333333333) << 2 | (v & 0xCCCCCCCCCCCCCCCC) >> 2
    v = (v & 0x0F0F0F0F0F0F0F0F) << 4 | (v & 0xF0F0F0F0F0F0F0F0) >> 4
    v = (v & 0x00FF00FF00FF00FF) << 8 | (v & 0xFF00FF00FF00FF00) >> 8
    v = (v & 0x0000FFFF0000FFFF) << 16 | (v & 0xFFFF0000FFFF0000) >> 16
    v = v << 32 | v >> 32
    return Int(bitPattern: v) >> (Int.bitWidth - width)
}