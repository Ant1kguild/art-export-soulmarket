"""Материал «чеканка» темы S01: чеканная охра на surface.1, зерно 42, 1x и 2x."""
import random

from PIL import Image, ImageDraw

BASE = (0x26, 0x3B, 0x42)
SEED = 42


def _build(size):
    rng = random.Random(SEED + size)
    img = Image.new("RGB", (size, size), BASE)
    px = img.load()
    for y in range(size):
        for x in range(size):
            f = rng.uniform(0.94, 1.06)
            px[x, y] = tuple(max(0, min(255, round(c * f))) for c in BASE)
    d = ImageDraw.Draw(img)
    s = max(1, size // 96)
    dark = tuple(round(c * 0.7) for c in BASE)
    stamp = (0x67, 0x5D, 0x3A)
    m = 10 * s
    d.rectangle([m, m, size - m, size - m], outline=dark, width=3 * s)
    cx, cy, r = size // 2, size // 2, 9 * s
    d.rectangle([cx - r, cy - r, cx + r, cy + r], outline=stamp, width=2 * s)
    for i in range(8):
        x = m + (size - 2 * m) * i // 7
        d.ellipse([x - s, m - s, x + s, m + s], fill=stamp)
    return img


def build(out):
    names = []
    for size, suffix in [(96, "1x"), (192, "2x")]:
        name = f"materials/material_stamping_{suffix}.png"
        path = out / name
        path.parent.mkdir(parents=True, exist_ok=True)
        _build(size).save(path)
        names.append(name)
    return names
