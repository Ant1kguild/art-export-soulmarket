"""Портрет Сухого брода 1080x1920 из трёх слоёв: дальний, средний, ближний.

Цвета — только палитра «Сухой брод» из docs/art/bible.md, переданная
арт-директором (см. portrait-prompt.md). Портрет — только наложение слоёв.
Запуск: python3 assets/concepts/dry-ford/generate_layers.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

W, H = 1080, 1920
OUT = Path(__file__).resolve().parent

SKY_TOP = "#566B71"
SKY_HORIZON = "#C4C4AD"
SLATE_SHADOW = "#263B42"
SLATE_BASE = "#2F4348"
SLATE_FACE = "#506766"
SLATE_LIGHT = "#718783"
CLAY = "#DED1AD"
CLAY_LIGHT = "#EEE5C9"
CLAY_CHIP = "#D2CCB0"
OCHRE = "#AA9A6D"
WATER = "#667D7E"
WATER_DEEP = "#304850"


def build_far():
    im = Image.new("RGBA", (W, H), WATER_DEEP)
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W, 760], fill=SKY_TOP)
    d.polygon([(0, 560), (270, 520), (540, 575), (810, 530), (1080, 585),
               (1080, 760), (0, 760)], fill=SKY_HORIZON)
    d.polygon([(0, 500), (180, 380), (330, 470), (470, 330), (620, 455),
               (760, 360), (920, 480), (1080, 400), (1080, 900), (0, 900)],
              fill=SLATE_LIGHT)
    d.polygon([(0, 640), (220, 540), (430, 650), (650, 545), (860, 660),
               (1080, 570), (1080, 980), (0, 980)], fill=SLATE_FACE)
    d.polygon([(120, 500), (300, 380), (360, 455), (230, 520), (130, 545)],
              fill=SLATE_LIGHT)
    d.polygon([(630, 445), (760, 365), (830, 445), (730, 510), (645, 505)],
              fill=SLATE_LIGHT)
    d.polygon([(0, 900), (1080, 860), (1080, 1120), (0, 1160)], fill=WATER)
    d.polygon([(0, 1080), (1080, 1030), (1080, 1180), (0, 1240)], fill=WATER_DEEP)
    return im


def build_mid():
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Вода среднего плана.
    d.polygon([(150, 860), (930, 860), (1080, 1560), (0, 1560)], fill=WATER)
    d.polygon([(150, 860), (930, 860), (990, 1180), (90, 1180)], fill=WATER)
    # Светлая полоса брода: узкая у горизонта, широкая к низу кадра.
    d.polygon([(475, 875), (610, 875), (660, 1080), (760, 1330),
               (880, 1920), (230, 1920), (330, 1330), (430, 1080)], fill=CLAY)
    d.polygon([(505, 900), (585, 900), (640, 1120), (560, 1300),
               (430, 1310), (465, 1100)], fill=CLAY_LIGHT)
    d.polygon([(600, 1420), (700, 1400), (790, 1700), (700, 1900),
               (560, 1880), (545, 1600)], fill=CLAY_LIGHT)
    # Левый сланцевый берег.
    d.polygon([(0, 680), (330, 760), (420, 980), (360, 1300), (180, 1560),
               (0, 1560)], fill=SLATE_BASE)
    d.polygon([(0, 680), (330, 760), (370, 880), (180, 830), (0, 900)],
              fill=SLATE_LIGHT)
    d.polygon([(0, 1080), (210, 1020), (330, 1180), (240, 1420), (0, 1480)],
              fill=SLATE_SHADOW)
    d.polygon([(40, 900), (190, 855), (300, 950), (170, 1010), (50, 990)],
              fill=SLATE_FACE)
    # Правый сланцевый берег.
    d.polygon([(1080, 660), (760, 750), (680, 990), (740, 1310),
               (920, 1560), (1080, 1560)], fill=SLATE_BASE)
    d.polygon([(1080, 660), (760, 750), (720, 870), (900, 820), (1080, 890)],
              fill=SLATE_LIGHT)
    d.polygon([(1080, 1070), (880, 1010), (790, 1190), (880, 1430),
               (1080, 1490)], fill=SLATE_SHADOW)
    d.polygon([(1030, 905), (905, 855), (805, 955), (935, 1015), (1045, 995)],
              fill=SLATE_FACE)
    # Путевой камень справа от дороги, светлый скол на верхнем краю.
    d.polygon([(760, 1180), (790, 900), (860, 790), (925, 815), (945, 920),
               (935, 1180), (855, 1245)], fill=SLATE_SHADOW)
    d.polygon([(760, 1180), (790, 900), (860, 790), (870, 1010), (855, 1245)],
              fill=SLATE_LIGHT)
    d.polygon([(860, 790), (925, 815), (915, 858), (852, 838)], fill=CLAY_CHIP)
    d.polygon([(870, 1010), (935, 1180), (855, 1245)], fill=SLATE_FACE)
    return im


def build_near():
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Крупные уступы внизу по бокам.
    d.polygon([(0, 1500), (300, 1420), (430, 1620), (360, 1920), (0, 1920)],
              fill=SLATE_SHADOW)
    d.polygon([(0, 1500), (300, 1420), (360, 1540), (150, 1600), (0, 1650)],
              fill=SLATE_FACE)
    d.polygon([(1080, 1480), (790, 1410), (670, 1630), (750, 1920),
               (1080, 1920)], fill=SLATE_SHADOW)
    d.polygon([(1080, 1480), (790, 1410), (740, 1545), (930, 1605),
               (1080, 1640)], fill=SLATE_FACE)
    d.polygon([(60, 1680), (210, 1630), (300, 1760), (180, 1845), (70, 1800)],
              fill=SLATE_LIGHT)
    d.polygon([(1010, 1670), (880, 1625), (805, 1765), (925, 1850),
               (1025, 1795)], fill=SLATE_LIGHT)
    # Окатанная галька вдоль нижнего края и по краю отмели.
    pebbles = [
        (330, 1780, 470, 1860, SLATE_LIGHT), (450, 1830, 620, 1915, CLAY),
        (600, 1770, 760, 1865, SLATE_FACE), (250, 1860, 390, 1920, CLAY_CHIP),
        (690, 1850, 850, 1920, CLAY), (140, 1830, 260, 1905, SLATE_FACE),
        (830, 1800, 960, 1885, SLATE_LIGHT), (500, 1705, 600, 1775, CLAY_CHIP),
    ]
    for x0, y0, x1, y1, color in pebbles:
        d.ellipse([x0, y0, x1, y1], fill=color)
    # Редкие сухие стебли по берегам.
    for x, top in [(95, 1560), (135, 1610), (985, 1550), (945, 1605),
                   (300, 1660), (790, 1655)]:
        d.line([(x, 1920), (x + 10, top)], fill=OCHRE, width=6)
        d.line([(x + 4, 1920), (x + 30, top + 90)], fill=OCHRE, width=4)
        d.line([(x + 8, 1920), (x - 14, top + 110)], fill=OCHRE, width=4)
    return im


def main():
    far = build_far()
    mid = build_mid()
    near = build_near()
    far.save(OUT / "layer-far.png")
    mid.save(OUT / "layer-mid.png")
    near.save(OUT / "layer-near.png")
    portrait = Image.alpha_composite(Image.alpha_composite(far, mid), near)
    portrait.save(OUT / "portrait.png")
    print("layer-far.png layer-mid.png layer-near.png portrait.png")


if __name__ == "__main__":
    main()
