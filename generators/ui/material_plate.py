"""Материал «плита» темы S01: сланцевая плита surface.2, зерно 42, 1x и 2x."""
import random

from PIL import Image, ImageDraw

BASE = (0x40, 0x57, 0x5A)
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
    dark = tuple(round(c * 0.72) for c in BASE)
    light = tuple(min(255, round(c * 1.10)) for c in BASE)
    d.line([(0, 0), (size - 1, 0)], fill=light, width=3 * s)
    d.line([(0, 0), (0, size - 1)], fill=light, width=2 * s)
    d.line([(0, size - 1), (size - 1, size - 1)], fill=dark, width=3 * s)
    d.polygon([(size - 14 * s, 0), (size - 1, 0), (size - 1, 10 * s)], fill=dark)
    return img


def build(out):
    names = []
    for size, suffix in [(96, "1x"), (192, "2x")]:
        name = f"materials/material_plate_{suffix}.png"
        path = out / name
        path.parent.mkdir(parents=True, exist_ok=True)
        _build(size).save(path)
        names.append(name)
    return names
