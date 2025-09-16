///|
/// The function implementing the Cooley–Tukey algorithm for Fast Fourier Transform (FFT), as
/// described in <https://cp-algorithms.com/algebra/fft.html#implementation>.
/// This is an iterative, in-place version.
///
/// The input signal is modified in-place.
pub fn fft(arr : Array[Complex]) -> Unit {
  let n = arr.length()

  // Bit-reversal permutation
  let mut i = 1
  let mut j = 0
  while i < n {
    let mut bit = n >> 1
    while (j & bit) != 0 {
      j = j ^ bit
      bit = bit >> 1
    }
    j = j ^ bit
    if i < j {
      let temp = arr[i]
      arr[i] = arr[j]
      arr[j] = temp
    }
    i = i + 1
  }

  // Iterative FFT using butterfly transforms
  let mut len = 2
  while len <= n {
    let ang = -2.0 * @math.PI / Double::from_int(len) // Note: Negative for forward FFT
    let wlen = { real: @math.cos(ang), imag: @math.sin(ang) }

    let mut i = 0
    while i < n {
      let mut w = { real: 1.0, imag: 0.0 }
      let mut j = 0
      while j < len / 2 {
        let u = arr[i + j]
        let v = w * arr[i + j + len / 2]
        arr[i + j] = u + v
        arr[i + j + len / 2] = u - v
        w = w * wlen
        j = j + 1
      }
      i = i + len
    }
    len = len * 2
  }

  // Apply normalization factor (1/sqrt(n)) to all elements
  let factor = 1.0 / Double::from_int(n).sqrt()
  for i in 0..<n {
    arr[i] = arr[i].mul_scalar(factor)
  }
}
