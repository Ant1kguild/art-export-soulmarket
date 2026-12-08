"""Насечка-разделитель `MetaRow` (К2, QA №2, art-direction-r2 §2): вертикальная зарубка, высеченная резцом в камне.

Высота 12 pt, ширина 2,5 pt, концы сужены, как след резца. Внутри тёмная канавка, на правой нижней кромке
светлая фаска 1 px (свет слева сверху, А-2). Два тона: на сланце — канавка #142329 и фаска #DED1AD 40 %;
на кости и пергаменте — канавка умбры #3B220A и фаска светлее фона. Рисуется ×8 и сжимается усреднением блоков (целочисленно, одинаково на любой платформе) — @1x и @2x.
Без сторонних изображений, текста, сети и случайности.
"""
from PIL import Image, ImageDraw

WIDTH_PT = 2.5
HEIGHT_PT = 12
SUPER = 8
TONES = {
    "slate": {"groove": (0x14, 0x23, 0x29, 255), "bevel": (0xDE, 0xD1, 0xAD, round(255 * 0.4))},
    "bone": {"groove": (0x3B, 0x22, 0x0A, 255), "bevel": (0xF4, 0xEE, 0xD5, round(255 * 0.7))},
}


def _canvas(px_per_pt):
    width = max(4, round((WIDTH_PT + 1) * px_per_pt))
    return width, HEIGHT_PT * px_per_pt


def _build(px_per_pt, tone):
    width, height = _canvas(px_per_pt)
    scale = SUPER
    big = Image.new("RGBA", (width * scale, height * scale), (0, 0, 0, 0))
    groove_w = WIDTH_PT * px_per_pt * scale
    cx = (width * scale - groove_w) / 2 - px_per_pt * scale * 0.25
    # Канавка-веретено: сужена к концам.
    def pts(x0, y0, w, h):
        return [(round(x), round(y)) for x, y in [(x0 + w / 2, y0), (x0 + w, y0 + h * 0.18), (x0 + w, y0 + h * 0.82),
                                                  (x0 + w / 2, y0 + h), (x0, y0 + h * 0.82), (x0, y0 + h * 0.18)]]

    def spindle(x0, y0, w, h, fill):
        ImageDraw.Draw(big).polygon(pts(x0, y0, w, h), fill=fill)
    top = 0.0
    full_h = height * scale - px_per_pt * scale
    # Фаска: сдвиг на 1 px вправо и вниз, под канавкой.
    spindle(cx + px_per_pt * scale, top + px_per_pt * scale, groove_w, full_h, TONES[tone]["bevel"])
    spindle(cx, top, groove_w, full_h, (0, 0, 0, 0))
    mask = Image.new("RGBA", big.size, (0, 0, 0, 0))
    ImageDraw.Draw(mask).polygon(pts(cx, top, groove_w, full_h), fill=TONES[tone]["groove"])
    big = Image.alpha_composite(big, mask)
    # Без LANCZOS: его ядро считает синус через libm, и байты на Linux и Mac расходятся.
    return big.reduce(scale)


def build(out):
    names = []
    for tone in TONES:
        for px_per_pt, suffix in [(1, "1x"), (2, "2x")]:
            name = f"icons/ui_separator_notch_{tone}_{suffix}.png"
            path = out / name
            path.parent.mkdir(parents=True, exist_ok=True)
            _build(px_per_pt, tone).save(path)
            names.append(name)
    return names
