"""Материал «выемка» темы S01: углубление surface.0 в плите, зерно 42, 1x и 2x."""
import random

from PIL import Image, ImageDraw

BASE = (0x14, 0x23, 0x29)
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
    dark = (0x0C, 0x16, 0x1A)
    light = (0x26, 0x3B, 0x42)
    d.line([(0, 0), (size - 1, 0)], fill=dark, width=4 * s)
    d.line([(0, 0), (0, size - 1)], fill=dark, width=3 * s)
    d.line([(0, size - 1), (size - 1, size - 1)], fill=light, width=3 * s)
    d.line([(size - 1, 0), (size - 1, size - 1)], fill=light, width=2 * s)
    return img


def build(out):
    names = []
    for size, suffix in [(96, "1x"), (192, "2x")]:
        name = f"materials/material_recess_{suffix}.png"
        path = out / name
        path.parent.mkdir(parents=True, exist_ok=True)
        _build(size).save(path)
        names.append(name)
    return names
