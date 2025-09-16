#!/usr/bin/env python3
import math
import sys
import time
import numpy as np
from fft import FFT

def round_num(n, precision=2):
    """Round to specified precision"""
    return round(n * (10 ** precision)) / (10 ** precision)

def generate_inputs(length):
    """Generate test signals matching Go implementation"""
    real_arr = np.zeros(length, dtype=np.float64)
    imag_arr = np.zeros(length, dtype=np.float64)
    for i in range(length):
        theta = (i / length) * math.pi
        re = 1.0 * math.cos(10.0 * theta) + 0.5 * math.cos(25.0 * theta)
        im = 1.0 * math.sin(10.0 * theta) + 0.5 * math.sin(25.0 * theta)
        real_arr[i] = round_num(re)
        imag_arr[i] = round_num(im)
    return real_arr, imag_arr

def main():
    if len(sys.argv) < 2:
        print(f"usage: {sys.argv[0]} <size>", file=sys.stderr)
        sys.exit(1)
    
    try:
        size = int(sys.argv[1])
        if size < 0:
            raise ValueError("size must be non-negative")
    except ValueError:
        print("invalid <size>; must be a non-negative integer", file=sys.stderr)
        sys.exit(1)
    
    n = 1 << size  # 2^size
    real_arr, imag_arr = generate_inputs(n)
    
    start = time.perf_counter()
    FFT(real_arr, imag_arr)  # in-place transform
    elapsed = time.perf_counter() - start
    ms = elapsed * 1000.0
    
    print(f"execution time: {ms:.3f} ms")

if __name__ == "__main__":
    main()
