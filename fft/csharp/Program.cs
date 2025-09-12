using System.Diagnostics;
using System.Globalization;
using System.Numerics;

namespace FFT;

public static class Program
{
    private static class FFT
    {
        // Below this threshold, we use stackalloc for performance. Above it, we use heap allocation for safety.
        private const int StackAllocThreshold = 1 << 16;

        public static void Fft(Complex[] arr)
        {
            _Fft(arr.AsSpan());
            var factor = 1.0 / Math.Sqrt(arr.Length);
            for (int i = 0; i < arr.Length; i++)
            {
                arr[i] *= factor;
            }
        }

        private static void _Fft(Span<Complex> arr)
        {
            int n = arr.Length;
            if (n <= 1) return;

            int halfN = n / 2;

            if (n <= StackAllocThreshold)
            {
                // Fast path: Use stack allocation for small arrays.
                Span<Complex> a0 = stackalloc Complex[halfN];
                Span<Complex> a1 = stackalloc Complex[halfN];
                PerformFftStep(arr, a0, a1);
            }
            else
            {
                // Safe path: Use heap allocation for large arrays to prevent stack overflow.
                Span<Complex> a0 = new Complex[halfN];
                Span<Complex> a1 = new Complex[halfN];
                PerformFftStep(arr, a0, a1);
            }
        }

        private static void PerformFftStep(Span<Complex> arr, Span<Complex> a0, Span<Complex> a1)
        {
            int n = arr.Length;
            int halfN = n / 2;

            for (int i = 0; i < halfN; i++)
            {
                a0[i] = arr[2 * i];
                a1[i] = arr[2 * i + 1];
            }

            _Fft(a0);
            _Fft(a1);

            double ang = -2.0 * Math.PI / n;
            var w = new Complex(1.0, 0.0);
            var wn = new Complex(Math.Cos(ang), Math.Sin(ang));

            for (int i = 0; i < halfN; i++)
            {
                var p = a0[i];
                var q = w * a1[i];
                arr[i] = p + q;
                arr[i + halfN] = p - q;
                w *= wn;
            }
        }
    }
    
    private static double Round(double n)
    {
        return Math.Round(n * 100.0) / 100.0;
    }

    private static Complex[] GenerateInputs(int len)
    {
        var res = new Complex[len];
        for (int i = 0; i < len; i++)
        {
            double theta = (double)i / len * Math.PI;
            double re = 1.0 * Math.Cos(10.0 * theta) + 0.5 * Math.Cos(25.0 * theta);
            double im = 1.0 * Math.Sin(10.0 * theta) + 0.5 * Math.Sin(25.0 * theta);
            res[i] = new Complex(Round(re), Round(im));
        }
        return res;
    }

    public static void Main(string[] args)
    {
        if (args.Length == 0)
        {
            Console.WriteLine("Usage: dotnet run -- <size> [verification-file]");
            return;
        }
            
        int size = int.Parse(args[0]);
        var signals = GenerateInputs(1 << size);

        var stopwatch = new Stopwatch();
        stopwatch.Start();
        FFT.Fft(signals);
        stopwatch.Stop();

        if (args.Length > 1)
        {
            // Verification mode
            var expectedLines = File.ReadAllLines(args[1]);
            bool allPassed = true;
            for (int i = 0; i < signals.Length; i++)
            {
                var parts = expectedLines[i].Split(',');
                var expected = new Complex(
                    double.Parse(parts[0], CultureInfo.InvariantCulture),
                    double.Parse(parts[1], CultureInfo.InvariantCulture)
                );

                // System.Numerics.Complex's == operator checks for exact equality.
                // This is sufficient here because the inputs are rounded.
                if (signals[i] != expected)
                {
                    Console.WriteLine($"Mismatch at index {i}: expected {expected}, got {signals[i]}");
                    allPassed = false;
                    break; 
                }
            }

            if (allPassed)
            {
                Console.WriteLine("All assertions passed!");
            }
        }
        else
        {
            // Performance test mode
            Console.WriteLine($"execution time: {stopwatch.Elapsed.TotalMilliseconds:F3} ms");
        }
    }
}

