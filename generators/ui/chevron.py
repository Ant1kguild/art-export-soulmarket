"""Шеврон «›» строки меню кита (Св-75): служебная форма вместо отражённой «←» шапки.

Квадрат 14 pt, два штриха под 45° толщиной 2,5 pt с круглыми концами, цвет text.secondary #DED1AD α 0,9,
подложка #142329 на 1 px ниже, как у остальных значков. Рисуется с запасом ×8 и сжимается — @1x и @2x.
"""
from PIL import Image, ImageDraw

SIDE_PT = 14
STROKE_PT = 2.5
INK = (0xDE, 0xD1, 0xAD, round(255 * 0.9))
OUTLINE = (0x14, 0x23, 0x29, 255)
SUPER = 8
# Вершины «›» в pt квадрата: стрелка уже квадрата и стоит по центру.
POINTS_PT = [(5.25, 3.0), (9.25, 7.0), (5.25, 11.0)]


def _stroke(draw, points, width, fill):
    draw.line(points, fill=fill, width=round(width), joint="curve")
    radius = width / 2.0
    for x, y in (points[0], points[-1]):
        draw.ellipse([x - radius, y - radius, x + radius, y + radius], fill=fill)


def _build(px_per_pt):
    scale = px_per_pt * SUPER
    side = SIDE_PT * scale
    img = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    points = [(x * scale, y * scale) for x, y in POINTS_PT]
    shadow = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    _stroke(ImageDraw.Draw(shadow), [(x, y + SUPER) for x, y in points], STROKE_PT * scale, OUTLINE)
    ink = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    _stroke(ImageDraw.Draw(ink), points, STROKE_PT * scale, INK)
    img = Image.alpha_composite(img, shadow)
    img = Image.alpha_composite(img, ink)
    return img.resize((SIDE_PT * px_per_pt, SIDE_PT * px_per_pt), Image.Resampling.LANCZOS)


def build(out):
    names = []
    for px_per_pt, suffix in [(1, "1x"), (2, "2x")]:
        name = f"icons/ui_chevron_right_{suffix}.png"
        path = out / name
        path.parent.mkdir(parents=True, exist_ok=True)
        _build(px_per_pt).save(path)
        names.append(name)
    return names
