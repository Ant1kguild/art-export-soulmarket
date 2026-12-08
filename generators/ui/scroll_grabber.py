"""Бегунок полосы прокрутки кита (замечания №21, 23, 24; Св-78): светлая капсула 4 pt в зоне касания 12 pt.

Служебная форма, а не рисунок: тема кита красит её токеном text.secondary и режет 9-slice по закруглённым
концам. Файл @2x: 24×24 px — зона 12 pt, капсула 8 px (4 pt) по центру, радиус концов 4 px.
"""
from PIL import Image, ImageDraw

SIZE = 24
WIDTH = 8
SUPERSAMPLE = 8


def _build():
    big = SIZE * SUPERSAMPLE
    left = (SIZE - WIDTH) // 2 * SUPERSAMPLE
    right = left + WIDTH * SUPERSAMPLE - 1
    img = Image.new("RGBA", (big, big), (255, 255, 255, 0))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([left, 0, right, big - 1], radius=WIDTH * SUPERSAMPLE // 2, fill=(255, 255, 255, 255))
    return img.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def build(out):
    name = "materials/scroll_grabber_2x.png"
    path = out / name
    path.parent.mkdir(parents=True, exist_ok=True)
    _build().save(path)
    return [name]
