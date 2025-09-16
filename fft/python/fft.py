import math
import numpy as np
import numba
from numba import njit

@njit(numba.void(numba.float64[:], numba.float64[:]))
def FFT(real_arr, imag_arr):
    n = len(real_arr)
    
    # Bit-reversal permutation
    j = 0
    for i in range(1, n):
        bit = n >> 1
        while j >= bit:
            j -= bit
            bit >>= 1
        j += bit
        if i < j:
            # Swap both real and imaginary parts
            real_arr[i], real_arr[j] = real_arr[j], real_arr[i]
            imag_arr[i], imag_arr[j] = imag_arr[j], imag_arr[i]
    
    # Iterative FFT - exact match to Go implementation structure
    length = 2
    while length <= n:
        half_len = length // 2
        ang = -2 * math.pi / length
        wn_real, wn_imag = math.cos(ang), math.sin(ang)
        
        for i in range(0, n, length):
            w_real, w_imag = 1.0, 0.0
            for j in range(half_len):
                # p = arr[i + j]
                p_real, p_imag = real_arr[i + j], imag_arr[i + j]
                
                # q = w.mul(arr[i + j + half_len])
                q_real = w_real * real_arr[i + j + half_len] - w_imag * imag_arr[i + j + half_len]
                q_imag = w_real * imag_arr[i + j + half_len] + w_imag * real_arr[i + j + half_len]
                
                # arr[i + j] = p.add(q)
                real_arr[i + j] = p_real + q_real
                imag_arr[i + j] = p_imag + q_imag
                
                # arr[i + j + half_len] = p.sub(q)
                real_arr[i + j + half_len] = p_real - q_real
                imag_arr[i + j + half_len] = p_imag - q_imag
                
                # w = w.mul(wn)
                new_w_real = w_real * wn_real - w_imag * wn_imag
                new_w_imag = w_real * wn_imag + w_imag * wn_real
                w_real, w_imag = new_w_real, new_w_imag
        length *= 2
    
    # Apply normalization factor
    factor = 1.0 / math.sqrt(n)
    for i in range(n):
        real_arr[i] *= factor
        imag_arr[i] *= factor
