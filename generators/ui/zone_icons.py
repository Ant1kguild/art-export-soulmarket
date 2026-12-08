"""Геометрические значки местностей карты S02 по GDD 02 §3.1."""

OUT = "#142329"
BONE = "#EEE5C9"
GOLD = "#E0A53A"
SLATE = "#506766"
ICE = "#CFE7FF"
RUST = "#C2552B"


def path(d, color=OUT, width=5):
    return f'  <path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round"/>'


def circle(cx, cy, r, fill, stroke=OUT, width=3):
    return f'  <circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>'


def polygon(points, fill, stroke=OUT, width=3):
    coords = " ".join(f"{x},{y}" for x, y in points)
    return f'  <polygon points="{coords}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" stroke-linejoin="round"/>'


FIGURES = {
    # Переправа: два камня и изгиб реки.
    "dry_ford": [
        path("M6 23 C18 14 25 33 36 24 S51 18 58 25", ICE, 6),
        path("M6 40 C18 31 25 50 36 41 S51 35 58 42", ICE, 6),
        polygon([(13, 20), (21, 13), (29, 20), (25, 27), (16, 27)], SLATE),
        polygon([(36, 43), (44, 36), (53, 43), (49, 51), (39, 51)], SLATE),
    ],
    # Вымершая ферма: пустая колосьевая нить и два полевых бороздовых холма.
    "silent_fields": [
        path("M31 55 V13", GOLD),
        path("M31 23 L20 16 M31 31 L18 25 M31 39 L18 34 M33 23 L44 16 M33 31 L46 25 M33 39 L46 34", GOLD, 4),
        path("M5 55 Q16 43 27 54 M37 54 Q48 43 59 55", SLATE, 4),
    ],
    # Могильники: два кургана и безымянный камень.
    "nameless_barrows": [
        path("M5 51 Q18 26 32 51 M29 51 Q44 32 59 51", SLATE, 5),
        path("M26 43 V14 Q32 7 38 14 V43", BONE, 6),
        path("M28 22 H36", GOLD, 3),
    ],
    # Соляная равнина: кристаллические пластины над горизонтом.
    "white_salt_flats": [
        polygon([(8, 45), (20, 17), (31, 45)], BONE),
        polygon([(27, 45), (40, 8), (55, 45)], ICE),
        path("M5 52 H59 M16 57 H48", SLATE, 4),
    ],
    # Кольцевой лес: годичные кольца и две ветви.
    "ringwood": [
        circle(32, 34, 23, GOLD),
        circle(32, 34, 14, BONE, OUT, 3),
        circle(32, 34, 5, SLATE, OUT, 2),
        path("M32 57 V46 M17 15 L10 7 M47 15 L55 7", OUT, 5),
    ],
    # Нижние жилы: вход в гору и светящаяся жила.
    "lower_veins": [
        polygon([(5, 52), (20, 17), (31, 33), (41, 10), (59, 52)], SLATE),
        path("M22 52 Q32 30 42 52", OUT, 6),
        path("M41 17 L35 28 L43 34 L37 45", GOLD, 4),
    ],
    # Гнилая топь: стоячая вода, кочки и ржавые камыши.
    "rot_mire": [
        path("M6 45 Q17 38 28 45 T50 45 M12 54 Q24 48 36 54 T57 53", SLATE, 5),
        path("M18 40 V14 M30 40 V8 M44 40 V18", RUST, 4),
        path("M13 16 H23 M25 10 H35 M39 20 H49", GOLD, 5),
    ],
    # Перевал: ледяной пик и снежная тропа.
    "frozen_pass": [
        polygon([(4, 53), (28, 8), (39, 28), (47, 17), (60, 53)], ICE),
        path("M19 23 L28 8 L35 22 M28 53 L36 40 L43 53", BONE, 4),
        path("M8 10 L14 16 M50 6 L56 12", ICE, 4),
    ],
    # Пепельная низина: обгоревшее знамя и падающие угли.
    "ash_hollow": [
        path("M19 56 V9", OUT, 6),
        polygon([(22, 12), (54, 17), (45, 31), (54, 39), (22, 35)], RUST),
        path("M8 54 Q31 43 58 54", SLATE, 5),
        circle(10, 19, 3, GOLD, OUT, 1),
        circle(48, 48, 3, GOLD, OUT, 1),
        circle(10, 35, 2, BONE, OUT, 1),
    ],
}


def build(out):
    (out / "icons").mkdir(parents=True, exist_ok=True)
    names = []
    for zone, figure in FIGURES.items():
        name = f"icons/zone_{zone}.svg"
        svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">\n'
               + "\n".join(figure) + "\n</svg>\n")
        (out / name).write_text(svg, encoding="utf-8")
        names.append(name)
    return names
