# FFT Benchmark Project

A multi-language FFT (Fast Fourier Transform) performance benchmark comparing Rust, MoonBit, Swift, and Go implementations.

## Features

- **Multi-language support**: Rust, MoonBit, Swift, and Go implementations
- **Automated building**: Auto-builds all language programs
- **Performance benchmarking**: Runs multiple tests with statistical analysis
- **Result visualization**: Generates performance comparison charts
- **Optional verification**: MoonBit ↔ Rust result verification
- **Verbose logging**: Optional detailed command execution logs

## Requirements

This project has been tested on the following environments:
- MoonBit (for running `bench_runner.mbtx` and building the MoonBit benchmark)
- Rust 1.89.0
- Swift 6.0
- Go 1.22
- Python 3 + `matplotlib` (optional, for generating `bench_avg.png` via `bench_plot.py`)

## Quick Start

```bash
# Basic benchmark (build + test)
moon run bench_runner.mbtx

# Skip building (if already built)
moon run bench_runner.mbtx -- --no-build

# Custom parameters
moon run bench_runner.mbtx -- --runs 20 --inputs 16 18 20 24

# Enable verification
moon run bench_runner.mbtx -- --verify --verbose
```

## Examples

```bash
# Quick test (skip build, 5 runs)
moon run bench_runner.mbtx -- --no-build --runs 5

# Detailed test (build all, 20 runs, enable verification)
moon run bench_runner.mbtx -- --runs 20 --verify --verbose

# Custom input sizes
moon run bench_runner.mbtx -- --inputs 16 18 20 22 24 --runs 15

# Skip chart generation
moon run bench_runner.mbtx -- --no-plot
```

## Output

- **Build progress**: Shows building status for each language
- **Test results**: Statistical summary table with min/max/median/average times
- **Chart**: Generates `bench_avg.png` performance comparison chart
- **Verification**: Optional MoonBit ↔ Rust result verification

## Default Settings

- Input sizes: 18, 20, 22 (2^18, 2^20, 2^22 complex points)
- Runs per input: 10
- Verification: disabled by default
- Chart output: `bench_avg.png`
- Verification files: `./.verify_out/`

## Troubleshooting

- Use `--verbose` for detailed error information
- Ensure all language environments are properly installed
- Check write permissions for verification directory
