public struct Complex {
  public var real: Double
  public var imag: Double

  public init(real: Double, imag: Double) {
    self.real = real
    self.imag = imag
  }
}

extension Complex {
    @inlinable
    public static func + (l: Complex, r: Complex) -> Complex {
        return Complex(real: l.real + r.real, imag: l.imag + r.imag)
    }

    @inlinable
    public static func - (l: Complex, r: Complex) -> Complex {
        return Complex(real: l.real - r.real, imag: l.imag - r.imag)
    }

    @inlinable
    public static func * (l: Complex, r: Complex) -> Complex {
        return Complex(
            real: l.real * r.real - l.imag * r.imag,
            imag: l.real * r.imag + l.imag * r.real)
    }

    @inlinable
    public static func * (l: Complex, r: Double) -> Complex {
        return Complex(real: l.real * r, imag: l.imag * r)
    }
}
