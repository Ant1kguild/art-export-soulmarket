"""Материал «ткань» темы S01: тяжёлая сланцевая ткань, зерно 42, 1x и 2x."""
import random

from PIL import Image, ImageDraw

BASE = (0x35, 0x47, 0x4A)
SEED = 42


def _build(size):
    rng = random.Random(SEED + size)
    img = Image.new("RGB", (size, size), BASE)
    px = img.load()
    for y in range(size):
        for x in range(size):
            f = rng.uniform(0.94, 1.05)
            px[x, y] = tuple(max(0, min(255, round(c * f))) for c in BASE)
    d = ImageDraw.Draw(img)
    s = max(1, size // 96)
    fold = (0x3E, 0x50, 0x4E)
    seam = (0x44, 0x55, 0x50)
    for fx in (size // 5, 2 * size // 5, 4 * size // 5):
        d.line([(fx, 0), (fx + 4 * s, size - 1)], fill=fold, width=2 * s)
    for yy in range(6 * s, size, 12 * s):
        d.line([(0, yy), (size - 1, yy)], fill=seam, width=1 * s)
    return img


def build(out):
    names = []
    for size, suffix in [(96, "1x"), (192, "2x")]:
        name = f"materials/material_cloth_{suffix}.png"
        path = out / name
        path.parent.mkdir(parents=True, exist_ok=True)
        _build(size).save(path)
        names.append(name)
    return names
