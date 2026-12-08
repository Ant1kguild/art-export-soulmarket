"""Материал «кость» темы S01: костяная вставка text.secondary, зерно 42, 1x и 2x."""
import random

from PIL import Image, ImageDraw

BASE = (0xDE, 0xD1, 0xAD)
SEED = 42


def _build(size):
    rng = random.Random(SEED + size)
    img = Image.new("RGB", (size, size), BASE)
    px = img.load()
    for y in range(size):
        for x in range(size):
            f = rng.uniform(0.95, 1.04)
            px[x, y] = tuple(max(0, min(255, round(c * f))) for c in BASE)
    d = ImageDraw.Draw(img)
    s = max(1, size // 96)
    speck = (0xD2, 0xCC, 0xB0)
    edge = (0xAA, 0x9A, 0x6D)
    for _ in range(24 * s):
        x, y = rng.randrange(size), rng.randrange(size)
        d.ellipse([x, y, x + 2 * s, y + 1 * s], fill=speck)
    d.line([(0, 0), (size - 1, 0)], fill=edge, width=2 * s)
    d.line([(0, size - 1), (size - 1, size - 1)], fill=edge, width=2 * s)
    return img


def build(out):
    names = []
    for size, suffix in [(96, "1x"), (192, "2x")]:
        name = f"materials/material_bone_{suffix}.png"
        path = out / name
        path.parent.mkdir(parents=True, exist_ok=True)
        _build(size).save(path)
        names.append(name)
    return names
