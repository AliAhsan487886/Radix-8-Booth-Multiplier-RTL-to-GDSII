#!/usr/bin/env python3
"""Independent algorithm-level check; not an HDL simulation."""

def booth8(a: int, b: int) -> int:
    # Coefficients indexed by overlapping four-bit recoding window.
    coefficients = (0, 1, 1, 2, 2, 3, 3, 4, -4, -3, -3, -2, -2, -1, -1, 0)
    previous = 0
    accumulator = 0
    multiplier = b
    for iteration in range(3):
        window = ((multiplier & 7) << 1) | previous
        accumulator += (coefficients[window] * a) << (3 * iteration)
        previous = (multiplier >> 2) & 1
        multiplier >>= 3
    return accumulator & 0xFFFF


def main() -> None:
    for a in range(256):
        for b in range(256):
            actual = booth8(a, b)
            if actual != a * b:
                raise AssertionError(f"A={a} B={b} result={actual} expected={a*b}")
    print("PASS: independent Radix-8 arithmetic model, all 65,536 unsigned 8-bit input pairs.")
    print("This does not establish exhaustive RTL or gate-level simulation coverage.")


if __name__ == "__main__":
    main()
