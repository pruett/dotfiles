#!/usr/bin/env python3
"""Lock an AI-generated avatar to the fleet's pixel grid.

Downscale to 32x32 (box), reduce to black and white with Bayer 4x4 ordered dithering,
upscale to 1024x1024 (nearest-neighbor). See AVATARS.md next to this file.

Usage: python3 pixelate.py INPUT OUTPUT [--grid 32] [--colors 2] [--size 1024]
(--colors 2, the default, is pure black and white; more colors use a median-cut palette.)
Needs Pillow (`pip install pillow`).
"""
import argparse

from PIL import Image

BAYER4 = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def pixelate(src, grid, colors, size, spread):
    small = Image.open(src).convert("RGB").resize((grid, grid), Image.BOX)
    if colors == 2:
        small = small.convert("L").convert("RGB")
        palette = [(0, 0, 0), (255, 255, 255)]
    else:
        pal_img = small.quantize(colors, method=Image.Quantize.MEDIANCUT)
        flat = pal_img.getpalette()[: colors * 3]
        palette = [tuple(flat[i : i + 3]) for i in range(0, len(flat), 3)]
    if spread is None:
        spread = 128 if colors == 2 else 48

    out = Image.new("RGB", (grid, grid))
    px, dst = small.load(), out.load()
    for y in range(grid):
        for x in range(grid):
            # Bayer threshold in [-0.5, 0.5), scaled into a color offset.
            off = (BAYER4[y % 4][x % 4] + 0.5) / 16 - 0.5
            r, g, b = (c + off * spread for c in px[x, y])
            dst[x, y] = min(
                palette,
                key=lambda p: (p[0] - r) ** 2 + (p[1] - g) ** 2 + (p[2] - b) ** 2,
            )
    return out.resize((size, size), Image.NEAREST)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("input")
    ap.add_argument("output")
    ap.add_argument("--grid", type=int, default=32)
    ap.add_argument("--colors", type=int, default=2)
    ap.add_argument("--size", type=int, default=1024)
    ap.add_argument("--spread", type=float, default=None, help="dither strength (0 = none; default 128 (light) for black and white, 48 otherwise)")
    a = ap.parse_args()
    pixelate(a.input, a.grid, a.colors, a.size, a.spread).save(a.output)


if __name__ == "__main__":
    main()
