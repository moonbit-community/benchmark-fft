package fft

import "math"

func FFT(arr []Complex) {
	fftIterative(arr)
	factor := 1.0 / math.Sqrt(float64(len(arr)))
	for i := range arr {
		arr[i] = arr[i].MulScalar(factor)
	}
}

func fftIterative(arr []Complex) {
	n := len(arr)
	
	// Bit-reversal permutation
	bitReverse(arr)
	
	// Iterative FFT
	for len := 2; len <= n; len *= 2 {
		halfLen := len / 2
		ang := -2 * math.Pi / float64(len)
		wn := Complex{math.Cos(ang), math.Sin(ang)}
		
		for i := 0; i < n; i += len {
			w := Complex{1, 0}
			for j := 0; j < halfLen; j++ {
				p := arr[i+j]
				q := w.Mul(arr[i+j+halfLen])
				arr[i+j] = p.Add(q)
				arr[i+j+halfLen] = p.Sub(q)
				w = w.Mul(wn)
			}
		}
	}
}

func bitReverse(arr []Complex) {
	n := len(arr)
	if n <= 1 {
		return
	}
	
	// Use the efficient algorithm from Moonbit/Rust
	j := 0
	for i := 1; i < n; i++ {
		bit := n >> 1
		for j >= bit {
			j -= bit
			bit >>= 1
		}
		j += bit
		if i < j {
			arr[i], arr[j] = arr[j], arr[i]
		}
	}
}
