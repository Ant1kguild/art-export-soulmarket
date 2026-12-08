"""Детерминированный генератор запасного арта этапов 31–60 (S05, работа 14).

Создаёт в `game/assets/fallback/`:
- `background.webp` — общий фон этапов 31–60 (1080×1920, WebP);
- `silhouettes/<race>.webp` — по 1 силуэту (512×512, RGBA WebP lossless) на каждую
  расу обычных врагов и боссов этапов 31–60 из `shared/content/stages.json` и
  `shared/content/monsters.json`.

Подключается к `tools/assets.py build` / `check` через `OUTPUT_DIR = "fallback"` и `build(out)`.
При прямом запуске может также собрать лист сверки всех силуэтов на общем фоне
(`--review-sheet <путь.png>`).
"""

from __future__ import annotations

import argparse
import json
import math
from pathlib import Path
from typing import Callable, Iterable, Sequence

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUTPUT_DIR = "fallback"
STAGES_MIN = 31
STAGES_MAX = 60

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_STAGES = ROOT / "shared/content/stages.json"
DEFAULT_MONSTERS = ROOT / "shared/content/monsters.json"
FONTS_DIR = ROOT / "game/ui/theme/fonts"

BG_SIZE = (1080, 1920)
SILHOUETTE_SIZE = 512
SUPERSAMPLE = 2
WORK_SIZE = SILHOUETTE_SIZE * SUPERSAMPLE
SEED = 514

BG_WEBP_OPTIONS = {
    "format": "WEBP",
    "quality": 84,
    "method": 6,
}

SILHOUETTE_WEBP_OPTIONS = {
    "format": "WEBP",
    "lossless": True,
    "exact": True,
    "method": 6,
}

# Базовая палитра игры (GDD 13 §2.2–2.4, docs/art/bible.md)
HEX = {
    "surface_0": "#142329",
    "surface_1": "#263B42",
    "surface_2": "#40575A",
    "bone": "#EEE5C9",
    "clay": "#DED1AD",
    "ochre": "#B7863F",
    "ochre_light": "#D9BC82",
    "soul": "#CFE7FF",
    "ice": "#A9CBE3",
    "resin": "#D79A34",
    "resin_light": "#F2C96B",
    "silk": "#D8D6E0",
    "mire_green": "#7FA23A",
    "mire_rust": "#8A5E36",
    "rat_rust": "#C46B3B",
    "ash_pale": "#B2B7B2",
}


def _rgb(code: str) -> tuple[int, int, int]:
    h = code.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def _lerp_rgb(
    a: tuple[int, int, int], b: tuple[int, int, int], t: float
) -> tuple[int, int, int]:
    t = max(0.0, min(1.0, t))
    return (
        round(a[0] + (b[0] - a[0]) * t),
        round(a[1] + (b[1] - a[1]) * t),
        round(a[2] + (b[2] - a[2]) * t),
    )


# ---------------------------------------------------------------------------
# Чтение рас этапов 31–60 из shared/content/
# ---------------------------------------------------------------------------


def discover_races(
    stages_path: Path = DEFAULT_STAGES,
    monsters_path: Path = DEFAULT_MONSTERS,
    stage_min: int = STAGES_MIN,
    stage_max: int = STAGES_MAX,
) -> tuple[str, ...]:
    """Определяет упорядоченный набор рас обычных врагов и боссов этапов 31–60."""
    stages_doc = json.loads(Path(stages_path).read_text(encoding="utf-8"))
    monsters_doc = json.loads(Path(monsters_path).read_text(encoding="utf-8"))

    by_id = {m["id"]: m for m in monsters_doc}
    races: set[str] = set()

    for stage in stages_doc["stages"]:
        level = int(stage["level"])
        if not (stage_min <= level <= stage_max):
            continue
        ids: list[str] = []
        for pool_key in ("enemies", "bosses", "great"):
            ids.extend(stage.get(pool_key) or ())
        override = stage.get("boss_override")
        if override:
            ids.append(override)
        for monster_id in ids:
            monster = by_id.get(monster_id)
            if monster is None:
                raise ValueError(
                    f"stages.json этап {level}: вид {monster_id!r} не найден в monsters.json"
                )
            races.add(str(monster["race"]))

    return tuple(sorted(races))


def race_stage_summary(
    stages_path: Path = DEFAULT_STAGES,
    monsters_path: Path = DEFAULT_MONSTERS,
) -> dict[str, dict[str, object]]:
    """Сводка этапов, зон и ролей по каждой расе этапов 31–60 для листа сверки."""
    stages_doc = json.loads(Path(stages_path).read_text(encoding="utf-8"))
    monsters_doc = json.loads(Path(monsters_path).read_text(encoding="utf-8"))
    by_id = {m["id"]: m for m in monsters_doc}

    info: dict[str, dict[str, object]] = {}
    for stage in stages_doc["stages"]:
        level = int(stage["level"])
        if not (STAGES_MIN <= level <= STAGES_MAX):
            continue
        zone = str(stage["zone"])
        for pool_key in ("enemies", "bosses", "great"):
            for mid in stage.get(pool_key) or ():
                race = str(by_id[mid]["race"])
                slot = info.setdefault(
                    race, {"levels": set(), "zones": set(), "boss_overrides": []}
                )
                slot["levels"].add(level)
                slot["zones"].add(zone)
        bo = stage.get("boss_override")
        if bo:
            race = str(by_id[bo]["race"])
            slot = info.setdefault(
                race, {"levels": set(), "zones": set(), "boss_overrides": []}
            )
            slot["levels"].add(level)
            slot["zones"].add(zone)
            slot["boss_overrides"].append((level, bo))
    return info


# ---------------------------------------------------------------------------
# Вспомогательная векторная геометрия (кривые Безье, органические формы)
# ---------------------------------------------------------------------------


def _pt(x: float, y: float, scale: float = 1.0) -> tuple[float, float]:
    return (x * scale, y * scale)


def _cubic_bezier(
    p0: tuple[float, float],
    p1: tuple[float, float],
    p2: tuple[float, float],
    p3: tuple[float, float],
    steps: int = 20,
) -> list[tuple[float, float]]:
    pts: list[tuple[float, float]] = []
    for i in range(steps + 1):
        t = i / steps
        mt = 1.0 - t
        x = (
            mt * mt * mt * p0[0]
            + 3.0 * mt * mt * t * p1[0]
            + 3.0 * mt * t * t * p2[0]
            + t * t * t * p3[0]
        )
        y = (
            mt * mt * mt * p0[1]
            + 3.0 * mt * mt * t * p1[1]
            + 3.0 * mt * t * t * p2[1]
            + t * t * t * p3[1]
        )
        pts.append((x, y))
    return pts


def _tapered_polyline(
    pts: Sequence[tuple[float, float]],
    widths: Sequence[float],
) -> list[tuple[float, float]]:
    """Строит замкнутый полигон переменной толщины вдоль ломаной."""
    n = len(pts)
    if n < 2:
        return []
    left: list[tuple[float, float]] = []
    right: list[tuple[float, float]] = []
    for i in range(n):
        if i == 0:
            dx = pts[1][0] - pts[0][0]
            dy = pts[1][1] - pts[0][1]
        elif i == n - 1:
            dx = pts[-1][0] - pts[-2][0]
            dy = pts[-1][1] - pts[-2][1]
        else:
            dx = pts[i + 1][0] - pts[i - 1][0]
            dy = pts[i + 1][1] - pts[i - 1][1]
        length = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / length, dx / length
        w = widths[i] * 0.5
        left.append((pts[i][0] + nx * w, pts[i][1] + ny * w))
        right.append((pts[i][0] - nx * w, pts[i][1] - ny * w))
    return left + list(reversed(right))


def _draw_tapered_curve(
    draw: ImageDraw.ImageDraw,
    p0: tuple[float, float],
    p1: tuple[float, float],
    p2: tuple[float, float],
    p3: tuple[float, float],
    w_start: float,
    w_end: float,
    fill: int | tuple[int, ...],
    steps: int = 24,
    cap_start: bool = True,
    cap_end: bool = True,
) -> None:
    pts = _cubic_bezier(p0, p1, p2, p3, steps=steps)
    widths = [w_start + (w_end - w_start) * (i / steps) for i in range(steps + 1)]
    poly = _tapered_polyline(pts, widths)
    if len(poly) >= 3:
        draw.polygon(poly, fill=fill)
    if cap_start and w_start > 1.0:
        r = w_start * 0.5
        draw.ellipse((p0[0] - r, p0[1] - r, p0[0] + r, p0[1] + r), fill=fill)
    if cap_end and w_end > 1.0:
        r = w_end * 0.5
        draw.ellipse((p3[0] - r, p3[1] - r, p3[0] + r, p3[1] + r), fill=fill)


def _draw_capsule(
    draw: ImageDraw.ImageDraw,
    a: tuple[float, float],
    b: tuple[float, float],
    wa: float,
    wb: float,
    fill: int | tuple[int, ...],
) -> None:
    poly = _tapered_polyline([a, b], [wa, wb])
    if len(poly) >= 3:
        draw.polygon(poly, fill=fill)
    if wa > 1.0:
        ra = wa * 0.5
        draw.ellipse((a[0] - ra, a[1] - ra, a[0] + ra, a[1] + ra), fill=fill)
    if wb > 1.0:
        rb = wb * 0.5
        draw.ellipse((b[0] - rb, b[1] - rb, b[0] + rb, b[1] + rb), fill=fill)


def _draw_rotated_ellipse(
    draw: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    rx: float,
    ry: float,
    angle_deg: float,
    fill: int | tuple[int, ...],
    steps: int = 36,
) -> None:
    rad = math.radians(angle_deg)
    ca, sa = math.cos(rad), math.sin(rad)
    pts = []
    for i in range(steps):
        th = (2.0 * math.pi * i) / steps
        lx = rx * math.cos(th)
        ly = ry * math.sin(th)
        pts.append((cx + lx * ca - ly * sa, cy + lx * sa + ly * ca))
    draw.polygon(pts, fill=fill)


def _scale_pts(pts: Sequence[tuple[float, float]], s: float) -> list[tuple[float, float]]:
    return [(x * s, y * s) for x, y in pts]


# ---------------------------------------------------------------------------
# 1. Общий фон этапов 31–60 (1080×1920, WebP)
# ---------------------------------------------------------------------------


def _build_background_image() -> Image.Image:
    """Строит спокойный приглушённый фон старой дороги за границами Сухого брода.

    Композиция учитывает:
    - портрет 390×844 и широкий экран 1280×720 (`stretch_mode = KEEP_ASPECT_COVERED`);
    - свет слева-сверху (GDD 13 А-2);
    - приглушённая насыщенность (≥30% ниже врагов, GDD 13 А-6);
    - открытая центральная зона (y ≈ 0.35..0.72) для силуэта врага и летящих чисел;
    - тёмные края под верхним HUD и нижней панелью вкладок для читаемости.
    """
    w, h = BG_SIZE
    rng = np.random.default_rng(SEED)

    y_grid = np.linspace(0.0, 1.0, h, dtype=np.float32)[:, None]
    x_grid = np.linspace(0.0, 1.0, w, dtype=np.float32)[None, :]

    # Базовый вертикальный градиент: тёмный сланец сверху → мягкий костяной туман у горизонта →
    # приглушённый сырой сланец внизу.
    stops_y = np.array([0.00, 0.20, 0.38, 0.455, 0.49, 0.62, 0.80, 1.00], dtype=np.float32)
    stops_rgb = np.array(
        [
            [0x1E, 0x2D, 0x33],  # верхнее небо под плашками валют
            [0x37, 0x4A, 0x50],  # холодная сланцевая высь
            [0x67, 0x76, 0x74],  # предгоризонтная дымка
            [0x97, 0x9B, 0x8F],  # мягкий просвет горизонта
            [0x6A, 0x76, 0x73],  # дальняя равнина в тумане
            [0x40, 0x50, 0x54],  # середина боевой площадки
            [0x2A, 0x3A, 0x40],  # ближняя земля
            [0x17, 0x24, 0x2A],  # нижний край под вкладками
        ],
        dtype=np.float32,
    )

    arr = np.zeros((h, w, 3), dtype=np.float32)
    for c in range(3):
        arr[:, :, c] = np.interp(y_grid[:, 0], stops_y, stops_rgb[:, c])[:, None]

    # Тёпло-бледный направленный свет слева-сверху (GDD 13 А-2)
    dx_light = (x_grid - 0.16) / 0.56
    dy_light = (y_grid - 0.13) / 0.34
    sky_glow = np.exp(-0.5 * (dx_light * dx_light + dy_light * dy_light))
    arr += sky_glow[:, :, None] * np.array([30.0, 29.0, 20.0], dtype=np.float32)

    # Мягкий просвет тумана в перевале по центру (x ≈ 0.49, y ≈ 0.455)
    dx_pass = (x_grid - 0.49) / 0.30
    dy_pass = (y_grid - 0.455) / 0.08
    pass_glow = np.exp(-0.5 * (dx_pass * dx_pass + dy_pass * dy_pass))
    arr += pass_glow[:, :, None] * np.array([34.0, 33.0, 25.0], dtype=np.float32)

    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGB").convert("RGBA")

    # Диагональные мазки облачной дымки (мягкий гравюрный характер, как в dry-ford)
    clouds = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    cd = ImageDraw.Draw(clouds)
    cloud_bands = [
        ([(0, 175), (275, 92), (550, 148), (335, 232), (0, 275)], (196, 193, 174, 46)),
        ([(125, 315), (535, 195), (890, 245), (655, 355), (200, 395)], (182, 184, 169, 36)),
        ([(550, 125), (925, 45), (1080, 82), (1080, 205), (755, 225)], (34, 49, 56, 56)),
        ([(0, 425), (320, 345), (710, 405), (495, 488), (0, 515)], (202, 198, 179, 40)),
        ([(410, 505), (850, 415), (1080, 458), (1080, 568), (550, 585)], (178, 180, 166, 34)),
        ([(0, 625), (440, 578), (870, 622), (1080, 602), (1080, 745), (0, 765)], (168, 172, 160, 28)),
    ]
    for pts, col in cloud_bands:
        cd.polygon(pts, fill=col)
    clouds = clouds.filter(ImageFilter.GaussianBlur(radius=36))
    img = Image.alpha_composite(img, clouds)

    # Дальняя горная гряда (два мягких эшелона, уходящих в просвет по центру)
    far_ridge = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    fd = ImageDraw.Draw(far_ridge)
    far_back = [
        (0, 915),
        (0, 725),
        (95, 692),
        (182, 706),
        (280, 755),
        (372, 812),
        (465, 862),
        (555, 868),
        (652, 828),
        (748, 772),
        (855, 722),
        (962, 686),
        (1080, 698),
        (1080, 915),
    ]
    fd.polygon(far_back, fill=(84, 98, 99, 225))
    # Мягкие освещённые слева склоны дальнего хребта (повторяют линию гребня)
    fd.polygon(
        [(0, 725), (95, 692), (182, 706), (138, 742), (42, 768), (0, 772)],
        fill=(114, 124, 118, 145),
    )
    fd.polygon(
        [(652, 828), (748, 772), (855, 722), (962, 686), (924, 738), (812, 786), (702, 842)],
        fill=(104, 115, 111, 120),
    )
    far_ridge = far_ridge.filter(ImageFilter.GaussianBlur(radius=5))
    img = Image.alpha_composite(img, far_ridge)

    # Полоса утренней дымки у подножия дальних склонов
    mist_band = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    md = ImageDraw.Draw(mist_band)
    md.rectangle((0, 828, w, 962), fill=(166, 169, 156, 84))
    mist_band = mist_band.filter(ImageFilter.GaussianBlur(radius=30))
    img = Image.alpha_composite(img, mist_band)

    # Извилистая старая дорога (S-изгиб от перевала к нижнему краю, как на dry-ford/mid.webp)
    road = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rd = ImageDraw.Draw(road)
    center_pts = _cubic_bezier((512, 892), (446, 1085), (618, 1385), (496, 1920), steps=44)
    outer_widths = [52.0 + 640.0 * ((i / 44.0) ** 1.38) for i in range(45)]
    inner_widths = [26.0 + 430.0 * ((i / 44.0) ** 1.38) for i in range(45)]
    rd.polygon(_tapered_polyline(center_pts, outer_widths), fill=(92, 99, 93, 185))
    rd.polygon(_tapered_polyline(center_pts, inner_widths), fill=(122, 124, 112, 175))
    # Более светлая вытоптанная колея слева от середины (свет слева-сверху)
    track_pts = [(x - 8 - 22 * (i / 44.0), y) for i, (x, y) in enumerate(center_pts)]
    track_w = [14.0 + 210.0 * ((i / 44.0) ** 1.45) for i in range(45)]
    rd.polygon(_tapered_polyline(track_pts, track_w), fill=(142, 141, 127, 115))
    road = road.filter(ImageFilter.GaussianBlur(radius=14))
    img = Image.alpha_composite(img, road)

    # Разрозненные выветренные плиты и слабые следы тропы (нерегулярные грани, без овалов)
    stones = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(stones)
    slab_specs = [
        # (индекс вдоль дороги 0..44, смещение x в долях ширины, полуширина, полувысота, наклон)
        (9, -0.18, 42, 7, -0.05),
        (13, 0.22, 48, 8, 0.04),
        (17, -0.12, 62, 10, -0.03),
        (21, 0.20, 66, 11, 0.06),
        (25, -0.24, 78, 13, -0.05),
        (29, 0.14, 86, 14, 0.03),
        (33, -0.18, 96, 16, -0.04),
        (37, 0.22, 104, 17, 0.05),
        (41, -0.14, 118, 19, -0.03),
    ]
    for idx, x_off_frac, sw, sh, tilt in slab_specs:
        cx_base, cy_base = center_pts[idx]
        road_w = outer_widths[idx]
        cx = cx_base + x_off_frac * road_w
        cy = cy_base
        dy = sw * tilt
        poly = [
            (cx - sw, cy - sh * 0.4 - dy),
            (cx - sw * 0.35, cy - sh - dy * 0.3),
            (cx + sw * 0.45, cy - sh * 0.8 + dy * 0.4),
            (cx + sw, cy - sh * 0.1 + dy),
            (cx + sw * 0.72, cy + sh * 0.9 + dy * 0.6),
            (cx - sw * 0.65, cy + sh * 0.85 - dy * 0.5),
        ]
        sd.polygon([(x + 3, y + 4) for x, y in poly], fill=(32, 44, 49, 55))
        sd.polygon(poly, fill=(104, 109, 102, 78))
        sd.line(poly[:3], fill=(154, 152, 139, 68), width=3)
    stones = stones.filter(ImageFilter.GaussianBlur(radius=3.5))
    img = Image.alpha_composite(img, stones)

    # Пологие сланцевые берега/откосы слева и справа — расширяют долину книзу (как в dry-ford)
    mid = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    mdd = ImageDraw.Draw(mid)

    # Левый сланцевый откос (пологий скат уходит к левому краю)
    left_bank = [
        (0, 1440),
        (0, 795),
        (104, 808),
        (214, 862),
        (314, 912),
        (366, 944),
        (318, 972),
        (238, 1004),
        (162, 1046),
        (104, 1112),
        (68, 1205),
        (36, 1320),
        (0, 1440),
    ]
    mdd.polygon(left_bank, fill=(44, 59, 64, 255))
    # Верхние грани левого откоса (свет слева-сверху)
    mdd.polygon(
        [(0, 795), (104, 808), (214, 862), (126, 886), (0, 864)],
        fill=(85, 99, 98, 240),
    )
    mdd.polygon(
        [(214, 862), (314, 912), (366, 944), (258, 956), (146, 898)],
        fill=(73, 88, 88, 230),
    )
    mdd.polygon(
        [(0, 976), (148, 956), (238, 1004), (132, 1046), (0, 1042)],
        fill=(62, 77, 79, 215),
    )
    # Теневой уступ
    mdd.polygon([(0, 864), (126, 886), (148, 956), (0, 976)], fill=(31, 44, 49, 225))
    # Низкая прибрежная осыпь слева у подножия скалы
    mdd.polygon([(0, 1245), (112, 1165), (186, 1188), (138, 1272), (0, 1340)], fill=(49, 63, 66, 235))
    mdd.polygon([(0, 1245), (112, 1165), (168, 1184), (82, 1236)], fill=(86, 98, 95, 200))

    # Правый сланцевый откос (пологий скат уходит к правому краю)
    right_bank = [
        (1080, 1460),
        (1080, 784),
        (976, 812),
        (872, 862),
        (776, 910),
        (722, 944),
        (774, 976),
        (852, 1012),
        (926, 1068),
        (978, 1152),
        (1018, 1265),
        (1054, 1375),
        (1080, 1460),
    ]
    mdd.polygon(right_bank, fill=(38, 52, 57, 255))
    mdd.polygon(
        [(976, 812), (1080, 784), (1080, 848), (938, 878), (872, 862)],
        fill=(68, 82, 84, 230),
    )
    mdd.polygon(
        [(776, 910), (872, 862), (918, 902), (814, 948), (722, 944)],
        fill=(59, 73, 76, 220),
    )

    # Приземлённый путевой камень со сколом на пологой правой насыпи
    mdd.polygon(
        [(786, 1254), (854, 1184), (966, 1162), (1080, 1182), (1080, 1332), (892, 1296), (780, 1272)],
        fill=(36, 50, 55, 250),
    )
    mdd.polygon(
        [(786, 1254), (854, 1184), (966, 1162), (912, 1222), (812, 1260)],
        fill=(66, 79, 80, 225),
    )
    waystone = [
        (856, 1226),
        (878, 1044),
        (932, 982),
        (968, 978),
        (996, 1032),
        (1014, 1220),
        (934, 1244),
    ]
    mdd.polygon(waystone, fill=(39, 54, 59, 255))
    # Освещённый светлый скол слева-сверху
    mdd.polygon(
        [(878, 1044), (932, 982), (968, 978), (948, 1028), (898, 1058)],
        fill=(146, 146, 132, 235),
    )
    mdd.polygon(
        [(856, 1226), (878, 1044), (908, 1058), (898, 1230)],
        fill=(66, 81, 82, 235),
    )
    # Малые камни у подножия путевого камня
    mdd.polygon([(804, 1246), (848, 1212), (896, 1226), (878, 1266), (812, 1268)], fill=(54, 68, 70, 245))
    mdd.polygon([(814, 1230), (848, 1212), (882, 1222), (842, 1238)], fill=(96, 106, 102, 215))

    # Мягкое сглаживание краёв откосов (убирает «бумажную вырезку»)
    mid = mid.filter(ImageFilter.GaussianBlur(radius=1.0))
    img = Image.alpha_composite(img, mid)

    # Лёгкая приземляющая дымка у стыка склонов с дорогой
    bank_mist = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bmd = ImageDraw.Draw(bank_mist)
    bmd.ellipse((150, 900, 930, 1030), fill=(154, 158, 148, 52))
    bank_mist = bank_mist.filter(ImageFilter.GaussianBlur(radius=28))
    img = Image.alpha_composite(img, bank_mist)

    # Спокойная площадка под врагом (мягкая тень контакта y ≈ 1225..1365)
    pad = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pad)
    pd.ellipse((265, 1215, 815, 1368), fill=(17, 27, 32, 102))
    pad = pad.filter(ImageFilter.GaussianBlur(radius=32))
    img = Image.alpha_composite(img, pad)

    # Ближние угловые камни в самых краях (обрамляют сцену, не мешают HUD и бою)
    near = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    nd = ImageDraw.Draw(near)
    nd.polygon(
        [(0, 1920), (0, 1545), (90, 1565), (176, 1650), (222, 1785), (248, 1920)],
        fill=(23, 35, 40, 248),
    )
    nd.polygon(
        [(0, 1545), (90, 1565), (176, 1650), (112, 1672), (0, 1618)],
        fill=(55, 69, 71, 225),
    )
    nd.polygon(
        [(1080, 1920), (1080, 1520), (982, 1555), (898, 1655), (846, 1795), (824, 1920)],
        fill=(21, 33, 38, 248),
    )
    nd.polygon(
        [(982, 1555), (1080, 1520), (1080, 1598), (950, 1640), (898, 1655)],
        fill=(48, 62, 65, 220),
    )
    img = Image.alpha_composite(img, near)

    # Финальная мягкая виньетка (читаемость верхнего HUD и нижней панели) + деликатное зерно
    out_arr = np.asarray(img.convert("RGB"), dtype=np.float32)

    top_dark = np.clip((0.18 - y_grid) / 0.18, 0.0, 1.0) ** 1.6
    bottom_dark = np.clip((y_grid - 0.80) / 0.20, 0.0, 1.0) ** 1.6
    side_dark = (np.abs(x_grid - 0.5) * 2.0) ** 2.6 * 0.24
    vignette = np.clip(1.0 - top_dark * 0.34 - bottom_dark * 0.42 - side_dark, 0.48, 1.0)
    out_arr *= vignette[:, :, None]

    grain = rng.normal(0.0, 1.8, size=(h, w, 1)).astype(np.float32)
    out_arr = np.clip(out_arr + grain, 0.0, 255.0)

    return Image.fromarray(out_arr.astype(np.uint8), mode="RGB")


def render_background(out: Path) -> str:
    """Создаёт 1 общий фон этапов 31–60 (`background.webp`) и возвращает его имя."""
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    name = "background.webp"
    image = _build_background_image()
    image.save(out / name, **BG_WEBP_OPTIONS)
    return name


# ---------------------------------------------------------------------------
# 2. Общий конвейер силуэта расы (512×512 RGBA WebP lossless)
# ---------------------------------------------------------------------------


def _shade_silhouette(
    mask_img: Image.Image,
    plane_img: Image.Image | None,
    accent_img: Image.Image | None,
    rim_accent_rgb: tuple[int, int, int],
    body_tint_rgb: tuple[int, int, int] = (0x26, 0x3B, 0x42),
) -> Image.Image:
    """Окрашивает маску силуэта 1024×1024 в стиле тёмной гравюры и уменьшает до 512×512.

    - Тёмная цельная основа (читается силуэтом в 64 px, GDD 13 А-4);
    - Мягкий объём слева-сверху (GDD 13 А-1, А-2);
    - Светлый контур ~2.5 px на тёмном фоне (GDD 13 А-6);
    - Один цветовой акцент расы поверх (GDD 13 §2.4).
    """
    w, h = mask_img.size
    mask = np.asarray(mask_img, dtype=np.float32) / 255.0
    solid = (mask > 0.5).astype(np.uint8) * 255

    solid_img = Image.fromarray(solid, mode="L")
    outer_img = solid_img.filter(ImageFilter.MaxFilter(5))
    inner_img = solid_img.filter(ImageFilter.MinFilter(7))
    outer_soft = np.asarray(outer_img.filter(ImageFilter.GaussianBlur(0.8)), dtype=np.float32) / 255.0
    inner_soft = np.asarray(inner_img.filter(ImageFilter.GaussianBlur(1.0)), dtype=np.float32) / 255.0
    mask_soft = np.asarray(solid_img.filter(ImageFilter.GaussianBlur(0.7)), dtype=np.float32) / 255.0

    # Нормаль контура для направленного контрового света слева-сверху
    blurred_for_grad = np.asarray(
        solid_img.filter(ImageFilter.GaussianBlur(6.0)), dtype=np.float32
    ) / 255.0
    gy, gx = np.gradient(blurred_for_grad)
    gnorm = np.hypot(gx, gy) + 1e-5
    light_dot = (-gx / gnorm) * (-0.72) + (-gy / gnorm) * (-0.69)
    rim_light = np.clip(0.55 + 0.45 * light_dot, 0.24, 1.0)

    # Направленный градиент тела (мягкий объём без дробления формы)
    y_norm = np.linspace(0.0, 1.0, h, dtype=np.float32)[:, None]
    x_norm = np.linspace(0.0, 1.0, w, dtype=np.float32)[None, :]
    dir_grad = np.clip(1.0 - (0.55 * x_norm + 0.65 * y_norm), 0.0, 1.0)

    dark_core = np.array([0x13, 0x20, 0x26], dtype=np.float32)
    mid_core = np.array(body_tint_rgb, dtype=np.float32) * 0.88
    body_rgb = dark_core[None, None, :] + (mid_core - dark_core)[None, None, :] * (
        0.24 + 0.76 * dir_grad[:, :, None]
    )

    if plane_img is not None:
        planes = np.asarray(plane_img.filter(ImageFilter.GaussianBlur(2.4)), dtype=np.float32) / 255.0
        plane_rgb = np.array(_lerp_rgb(body_tint_rgb, _rgb(HEX["clay"]), 0.28), dtype=np.float32)
        plane_w = (planes * mask_soft * 0.36)[:, :, None]
        body_rgb = body_rgb * (1.0 - plane_w) + plane_rgb[None, None, :] * plane_w

    rim_band = np.clip(outer_soft - inner_soft, 0.0, 1.0)
    rim_bright = np.array(_lerp_rgb(_rgb(HEX["bone"]), rim_accent_rgb, 0.32), dtype=np.float32)
    rim_shadow = np.array(_lerp_rgb(_rgb(HEX["surface_2"]), rim_accent_rgb, 0.22), dtype=np.float32)
    rim_rgb = rim_shadow[None, None, :] + (rim_bright - rim_shadow)[None, None, :] * rim_light[:, :, None]

    final_alpha = np.clip(np.maximum(mask_soft, outer_soft), 0.0, 1.0)
    rim_mix = np.clip(rim_band * (0.68 + 0.32 * rim_light), 0.0, 1.0)[:, :, None]
    rgb = body_rgb * (1.0 - rim_mix) + rim_rgb * rim_mix

    if accent_img is not None:
        acc_arr = np.asarray(accent_img, dtype=np.float32)
        raw_acc_a = acc_arr[:, :, 3] / 255.0
        acc_a = raw_acc_a * np.clip(outer_soft + 0.15, 0.0, 1.0)
        eff_acc_a = np.maximum(acc_a, raw_acc_a * 0.95)
        rgb = rgb * (1.0 - eff_acc_a[:, :, None]) + acc_arr[:, :, :3] * eff_acc_a[:, :, None]
        final_alpha = np.clip(np.maximum(final_alpha, raw_acc_a), 0.0, 1.0)

    visible = final_alpha > 0.004
    rgb = np.where(visible[:, :, None], rgb, 0.0)

    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[:, :, :3] = np.clip(np.round(rgb), 0, 255).astype(np.uint8)
    rgba[:, :, 3] = np.clip(np.round(final_alpha * 255.0), 0, 255).astype(np.uint8)

    hi = Image.fromarray(rgba, mode="RGBA")
    out = hi.resize((SILHOUETTE_SIZE, SILHOUETTE_SIZE), resample=Image.Resampling.LANCZOS)

    out_arr = np.asarray(out, dtype=np.uint8).copy()
    low_a = out_arr[:, :, 3] < 4
    out_arr[low_a] = 0
    return Image.fromarray(out_arr, mode="RGBA")


# ---------------------------------------------------------------------------
# Силуэты 8 рас этапов 31–60 (координаты заданы в сетке 512×512, масштаб s=2)
# Базовая линия опоры: y ≈ 456 (89% высоты).
# ---------------------------------------------------------------------------


def _draw_scree() -> Image.Image:
    """Scree (Осыпь): широкая арка из гранёных валунов, низкая голова, тяжёлые руки до земли."""
    s = float(SUPERSAMPLE)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    planes = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    accent = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dm = ImageDraw.Draw(mask)
    dp = ImageDraw.Draw(planes)
    da = ImageDraw.Draw(accent)

    # Массивное каменное туловище из гранёных плит (как у scree-lurker)
    body = [
        (134, 246), (178, 198), (272, 192), (374, 214),
        (398, 296), (366, 370), (256, 386), (154, 366), (124, 304),
    ]
    dm.polygon(_scale_pts(body, s), fill=255)
    # Асимметричные крупные валуны-наплечники (левый выше, правый шире)
    left_sh = [(104, 232), (132, 168), (206, 144), (242, 164), (218, 224), (132, 252)]
    right_sh = [(248, 168), (336, 134), (424, 174), (434, 232), (374, 254), (266, 218)]
    dm.polygon(_scale_pts(left_sh, s), fill=255)
    dm.polygon(_scale_pts(right_sh, s), fill=255)
    # Низкая клиновидная каменная голова
    head = [(192, 206), (236, 156), (282, 166), (298, 216), (254, 238), (204, 228)]
    dm.polygon(_scale_pts(head, s), fill=255)

    # Тяжёлая левая каменная рука с кулаком у земли
    dm.polygon(
        _scale_pts([(124, 228), (74, 292), (62, 376), (78, 434), (124, 444), (150, 412), (144, 314)], s),
        fill=255,
    )
    # Тяжёлая правая каменная рука
    dm.polygon(
        _scale_pts([(384, 234), (442, 294), (452, 378), (432, 436), (384, 444), (362, 404), (368, 316)], s),
        fill=255,
    )
    # Короткие широкие ноги-валуны
    dm.polygon(_scale_pts([(158, 360), (232, 368), (236, 446), (176, 456), (150, 438)], s), fill=255)
    dm.polygon(_scale_pts([(282, 368), (356, 360), (364, 438), (338, 456), (278, 446)], s), fill=255)

    # Крупные освещённые грани валунов
    dp.polygon(_scale_pts([(116, 204), (138, 170), (206, 148), (232, 168), (192, 208)], s), fill=230)
    dp.polygon(_scale_pts([(258, 168), (336, 140), (416, 176), (376, 216), (282, 198)], s), fill=205)
    dp.polygon(_scale_pts([(198, 198), (236, 162), (276, 170), (252, 202)], s), fill=240)
    dp.polygon(_scale_pts([(72, 294), (118, 240), (132, 304), (92, 378), (66, 358)], s), fill=185)

    # Акцент Осыпи: узкая тёмная щель глаз с тёплой охристой искрой
    da.polygon(_scale_pts([(206, 204), (240, 194), (274, 198), (264, 214), (222, 214)], s), fill=(18, 28, 32, 245))
    da.polygon(_scale_pts([(224, 202), (258, 200), (250, 209), (228, 209)], s), fill=(*_rgb(HEX["ochre_light"]), 250))
    da.line(_scale_pts([(134, 170), (204, 148), (236, 162)], s), fill=(*_rgb(HEX["ochre"]), 165), width=int(4 * s))

    return _shade_silhouette(mask, planes, accent, _rgb(HEX["ochre_light"]), _rgb(HEX["surface_2"]))


def _draw_river_shells() -> Image.Image:
    """River Shells (Речные раковины): широкий ребристый купол, зубцы стыка створок и светлый кристалл."""
    s = float(SUPERSAMPLE)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    planes = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    accent = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dm = ImageDraw.Draw(mask)
    dp = ImageDraw.Draw(planes)
    da = ImageDraw.Draw(accent)

    # Верхняя веерная створка с выраженными рёбрами и зубчатой передней кромкой
    upper = [
        (56, 304),
        (78, 244),
        (108, 212),
        (140, 184),
        (184, 166),
        (232, 154),
        (286, 158),
        (338, 178),
        (386, 214),
        (428, 266),
        (454, 324),
        (422, 342),
        (376, 326),
        (328, 338),
        (278, 320),
        (226, 334),
        (174, 314),
        (120, 328),
        (74, 314),
    ]
    dm.polygon(_scale_pts(upper, s), fill=255)
    for cx, cy, rx, ry, ang in [
        (126, 198, 28, 14, -42),
        (184, 166, 30, 14, -22),
        (252, 154, 32, 14, 0),
        (320, 170, 30, 14, 22),
        (382, 208, 28, 14, 42),
    ]:
        _draw_rotated_ellipse(dm, cx * s, cy * s, rx * s, ry * s, ang, 255)

    # Сужающийся замок створок справа
    dm.polygon(_scale_pts([(364, 314), (452, 322), (440, 376), (356, 374)], s), fill=255)

    # Нижняя массивная створка с зубцами на базовой линии y ≈ 456
    lower = [
        (70, 368),
        (118, 356),
        (168, 374),
        (222, 356),
        (276, 374),
        (332, 358),
        (388, 368),
        (438, 362),
        (434, 404),
        (392, 438),
        (322, 454),
        (236, 458),
        (146, 448),
        (92, 422),
    ]
    dm.polygon(_scale_pts(lower, s), fill=255)

    # Светлые грани веерных рёбер
    for pts in [
        [(136, 194), (192, 168), (242, 256), (176, 268)],
        [(216, 160), (278, 160), (296, 252), (248, 258)],
        [(88, 252), (136, 202), (172, 272), (104, 294)],
    ]:
        dp.polygon(_scale_pts(pts, s), fill=215)

    # Светлый кристалл внутри щели створок
    glow_bg = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dg = ImageDraw.Draw(glow_bg)
    dg.polygon(
        _scale_pts([(116, 334), (192, 318), (274, 326), (332, 344), (262, 364), (170, 362)], s),
        fill=(*_rgb(HEX["soul"]), 155),
    )
    glow_bg = glow_bg.filter(ImageFilter.GaussianBlur(radius=12 * s))
    accent = Image.alpha_composite(accent, glow_bg)
    da = ImageDraw.Draw(accent)

    crystal = [(184, 348), (212, 306), (248, 302), (270, 338), (236, 364), (194, 360)]
    da.polygon(_scale_pts(crystal, s), fill=(*_rgb(HEX["soul"]), 252))
    da.polygon(_scale_pts([(212, 306), (248, 302), (232, 334), (194, 344)], s), fill=(246, 251, 255, 255))
    da.line(_scale_pts([(98, 362), (168, 374), (222, 358), (276, 374)], s), fill=(*_rgb(HEX["bone"]), 175), width=int(3 * s))

    return _shade_silhouette(mask, planes, accent, _rgb(HEX["soul"]), _rgb(HEX["surface_2"]))


def _draw_ratfolk() -> Image.Image:
    """Ratfolk (Крысолюды): сгорбленная проворная фигура, острые уши, кривой нож и длинный S-хвост."""
    s = float(SUPERSAMPLE)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    planes = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    accent = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dm = ImageDraw.Draw(mask)
    dp = ImageDraw.Draw(planes)
    da = ImageDraw.Draw(accent)

    # Сгорбленная спина в рваной накидке
    _draw_rotated_ellipse(dm, 256 * s, 298 * s, 76 * s, 58 * s, -16, 255)
    dm.polygon(
        _scale_pts(
            [(188, 278), (254, 232), (328, 266), (350, 354), (324, 374), (294, 364), (266, 384), (210, 360)],
            s,
        ),
        fill=255,
    )

    # Вытянутая острая морда влево
    head = [(96, 244), (150, 206), (212, 204), (240, 242), (204, 276), (138, 268)]
    dm.polygon(_scale_pts(head, s), fill=255)

    # Два крупных заострённых уха
    dm.polygon(_scale_pts([(158, 210), (134, 120), (170, 146), (190, 208)], s), fill=255)
    dm.polygon(_scale_pts([(196, 208), (218, 114), (246, 152), (226, 218)], s), fill=255)

    # Передняя лапа и зазубренный подвальный нож с гардой
    _draw_capsule(dm, (204 * s, 308 * s), (144 * s, 342 * s), 28 * s, 22 * s, 255)
    _draw_capsule(dm, (144 * s, 342 * s), (124 * s, 326 * s), 20 * s, 16 * s, 255)
    # Гарда и изогнутый клинок
    dm.polygon(_scale_pts([(116, 340), (134, 314), (144, 320), (124, 346)], s), fill=255)
    dm.polygon(_scale_pts([(126, 322), (62, 276), (52, 292), (88, 328), (120, 338)], s), fill=255)

    # Вторая лапа
    _draw_capsule(dm, (262 * s, 310 * s), (226 * s, 364 * s), 26 * s, 20 * s, 255)

    # Прыгучие полусогнутые лапы на базовой линии y = 456
    _draw_capsule(dm, (224 * s, 344 * s), (192 * s, 404 * s), 34 * s, 24 * s, 255)
    _draw_capsule(dm, (192 * s, 404 * s), (208 * s, 448 * s), 22 * s, 18 * s, 255)
    dm.polygon(_scale_pts([(168, 456), (216, 438), (230, 456)], s), fill=255)

    _draw_capsule(dm, (296 * s, 350 * s), (274 * s, 408 * s), 36 * s, 24 * s, 255)
    _draw_capsule(dm, (274 * s, 408 * s), (310 * s, 448 * s), 22 * s, 18 * s, 255)
    dm.polygon(_scale_pts([(282, 456), (320, 438), (348, 456)], s), fill=255)

    # Длинный хлесткий S-хвост, чётко вынесенный в свободное пространство справа
    _draw_tapered_curve(
        dm,
        (322 * s, 340 * s),
        (438 * s, 356 * s),
        (472 * s, 232 * s),
        (378 * s, 162 * s),
        22 * s,
        8 * s,
        255,
        steps=32,
    )
    _draw_tapered_curve(
        dm,
        (378 * s, 162 * s),
        (344 * s, 138 * s),
        (356 * s, 102 * s),
        (408 * s, 96 * s),
        8 * s,
        4 * s,
        255,
        steps=18,
    )

    # Объёмные грани спины и морды
    dp.polygon(_scale_pts([(142, 214), (210, 210), (222, 238), (132, 244)], s), fill=215)
    dp.polygon(_scale_pts([(214, 248), (288, 246), (318, 288), (230, 294)], s), fill=190)

    # Акцент Крысолюдов: рыжий мех (уши, загривок), яркий глаз и кромка клинка
    rust = _rgb(HEX["rat_rust"])
    da.polygon(_scale_pts([(158, 200), (144, 142), (168, 160), (180, 198)], s), fill=(*rust, 215))
    da.polygon(_scale_pts([(204, 198), (218, 136), (236, 162), (220, 204)], s), fill=(*rust, 215))
    da.polygon(_scale_pts([(224, 242), (266, 238), (288, 258), (242, 258)], s), fill=(*rust, 155))
    da.ellipse((150 * s, 224 * s, 164 * s, 236 * s), fill=(*_rgb(HEX["ochre_light"]), 250))
    da.line(_scale_pts([(56, 284), (94, 310), (122, 326)], s), fill=(*_rgb(HEX["bone"]), 225), width=int(3 * s))

    return _shade_silhouette(mask, planes, accent, rust, (0x36, 0x35, 0x38))


def _draw_emptied() -> Image.Image:
    """the Emptied (Опустошённые): высокая сутулая человеческая фигура в рваном плаще, пустые глаза."""
    s = float(SUPERSAMPLE)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    planes = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    accent = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dm = ImageDraw.Draw(mask)
    dp = ImageDraw.Draw(planes)
    da = ImageDraw.Draw(accent)

    # Склоненная вперёд-влево голова и худая сутулая шея
    _draw_rotated_ellipse(dm, 232 * s, 112 * s, 32 * s, 40 * s, -18, 255)
    _draw_capsule(dm, (242 * s, 140 * s), (258 * s, 166 * s), 20 * s, 26 * s, 255)

    # Сутулый загривок и длинное рваное одеяние пахаря/странника с неровным подолом
    cloak = [
        (194, 178),
        (244, 154),
        (292, 156),
        (322, 184),
        (326, 236),
        (316, 314),
        (338, 378),
        (314, 360),
        (296, 390),
        (274, 362),
        (252, 386),
        (228, 358),
        (206, 382),
        (192, 344),
        (206, 286),
        (188, 224),
    ]
    dm.polygon(_scale_pts(cloak, s), fill=255)

    # Поникшая передняя (левая) рука с согнутой кистью
    _draw_tapered_curve(
        dm, (198 * s, 188 * s), (168 * s, 236 * s), (156 * s, 294 * s), (168 * s, 344 * s), 24 * s, 15 * s, 255
    )
    dm.polygon(_scale_pts([(160, 342), (176, 340), (174, 372), (164, 368), (156, 356)], s), fill=255)

    # Поникшая задняя (правая) рука, чуть отставленная назад
    _draw_tapered_curve(
        dm, (314 * s, 190 * s), (344 * s, 240 * s), (356 * s, 296 * s), (346 * s, 348 * s), 24 * s, 15 * s, 255
    )
    dm.polygon(_scale_pts([(338, 344), (354, 346), (352, 376), (340, 370)], s), fill=255)

    # Неровная шаркающая походка (левая нога вперёд, правая волочится позади)
    _draw_capsule(dm, (232 * s, 352 * s), (212 * s, 404 * s), 28 * s, 20 * s, 255)
    _draw_capsule(dm, (212 * s, 404 * s), (206 * s, 450 * s), 20 * s, 16 * s, 255)
    dm.polygon(_scale_pts([(178, 456), (218, 442), (226, 456)], s), fill=255)

    _draw_capsule(dm, (288 * s, 352 * s), (304 * s, 406 * s), 28 * s, 20 * s, 255)
    _draw_capsule(dm, (304 * s, 406 * s), (318 * s, 450 * s), 20 * s, 16 * s, 255)
    dm.polygon(_scale_pts([(300, 456), (328, 444), (346, 456)], s), fill=255)

    # Мягкие органические складки плеча и головы (без жёсткого вертикального разреза)
    _draw_rotated_ellipse(dp, 224 * s, 102 * s, 22 * s, 26 * s, -18, 175)
    _draw_tapered_curve(
        dp, (206 * s, 182 * s), (236 * s, 172 * s), (230 * s, 246 * s), (212 * s, 326 * s), 42 * s, 20 * s, 155
    )

    # Акцент Опустошённых: два пустых бледно-белых глаза без зрачков и мягкое пепельное свечение
    eye_glow = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    deg = ImageDraw.Draw(eye_glow)
    deg.ellipse((206 * s, 100 * s, 228 * s, 118 * s), fill=(235, 233, 224, 155))
    deg.ellipse((230 * s, 104 * s, 252 * s, 122 * s), fill=(235, 233, 224, 155))
    eye_glow = eye_glow.filter(ImageFilter.GaussianBlur(radius=4.5 * s))
    accent = Image.alpha_composite(accent, eye_glow)
    da = ImageDraw.Draw(accent)
    da.ellipse((211 * s, 104 * s, 223 * s, 114 * s), fill=(244, 242, 234, 255))
    da.ellipse((235 * s, 108 * s, 247 * s, 118 * s), fill=(244, 242, 234, 255))

    return _shade_silhouette(mask, planes, accent, _rgb(HEX["ash_pale"]), (0x32, 0x3D, 0x41))


def _draw_frozen() -> Image.Image:
    """the Frozen (Замёрзшие): окоченевший путник в ледяной корке и острых кристаллических шипах."""
    s = float(SUPERSAMPLE)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    planes = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    accent = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dm = ImageDraw.Draw(mask)
    dp = ImageDraw.Draw(planes)
    da = ImageDraw.Draw(accent)

    # Окоченевший торс в обледенелом плаще с рваным просветом между ног
    dm.polygon(
        _scale_pts(
            [
                (194, 174),
                (252, 150),
                (318, 168),
                (342, 234),
                (352, 346),
                (376, 408),
                (334, 404),
                (312, 368),
                (238, 364),
                (204, 396),
                (172, 356),
                (184, 242),
            ],
            s,
        ),
        fill=255,
    )
    # Угловатая голова в корке льда
    dm.polygon(_scale_pts([(192, 134), (226, 98), (270, 108), (274, 158), (222, 168), (190, 154)], s), fill=255)

    # Вытянутая окоченевшая рука вперёд (влево) с острыми ледяными пальцами
    _draw_capsule(dm, (198 * s, 206 * s), (126 * s, 244 * s), 34 * s, 24 * s, 255)
    dm.polygon(_scale_pts([(126, 234), (78, 244), (104, 256), (76, 274), (114, 266), (134, 254)], s), fill=255)

    # Уверенные раздельные ноги на базовой линии y = 456
    _draw_capsule(dm, (226 * s, 356 * s), (204 * s, 448 * s), 34 * s, 24 * s, 255)
    dm.polygon(_scale_pts([(170, 456), (216, 440), (224, 456)], s), fill=255)
    _draw_capsule(dm, (300 * s, 356 * s), (318 * s, 448 * s), 34 * s, 24 * s, 255)
    dm.polygon(_scale_pts([(298, 456), (328, 440), (350, 456)], s), fill=255)

    # Главный силуэтный признак: острые асимметричные ледяные кристаллы из плеча, спины и головы
    shards = [
        [(268, 164), (356, 60), (326, 184)],
        [(308, 198), (430, 128), (344, 236)],
        [(324, 244), (420, 224), (348, 288)],
        [(228, 106), (256, 52), (268, 114)],
        [(186, 178), (130, 126), (196, 206)],
        [(158, 248), (140, 308), (174, 258)],
    ]
    for sh in shards:
        dm.polygon(_scale_pts(sh, s), fill=255)

    # Гранёные плоскости льда и плеча
    dp.polygon(_scale_pts([(276, 160), (356, 60), (310, 168)], s), fill=245)
    dp.polygon(_scale_pts([(312, 198), (430, 128), (342, 214)], s), fill=235)
    dp.polygon(_scale_pts([(192, 134), (226, 98), (248, 132), (208, 152)], s), fill=215)
    dp.polygon(_scale_pts([(192, 184), (254, 164), (238, 314), (186, 294)], s), fill=165)

    # Акцент Замёрзших: голубые ледяные грани и холодная искра взгляда
    ice_col = _rgb(HEX["ice"])
    soul_col = _rgb(HEX["soul"])
    for sh in shards[:5]:
        mid = ((sh[0][0] + sh[2][0]) * 0.5, (sh[0][1] + sh[2][1]) * 0.5)
        da.polygon(_scale_pts([sh[0], sh[1], mid], s), fill=(*ice_col, 225))
        da.line(_scale_pts([sh[0], sh[1]], s), fill=(*soul_col, 245), width=int(3 * s))
    da.polygon(_scale_pts([(202, 130), (218, 126), (216, 134), (204, 136)], s), fill=(*soul_col, 245))

    return _shade_silhouette(mask, planes, accent, ice_col, (0x24, 0x3D, 0x4A))


def _draw_spinners() -> Image.Image:
    """Spinners (Прядильщицы): высоко поднятое паукообразное тело, 8 суставчатых ног и бледный шёлк."""
    s = float(SUPERSAMPLE)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    planes = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    accent = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dm = ImageDraw.Draw(mask)
    dp = ImageDraw.Draw(planes)
    da = ImageDraw.Draw(accent)

    # Поднятое каплевидное брюшко и хищная головогрудь
    _draw_rotated_ellipse(dm, 314 * s, 230 * s, 74 * s, 54 * s, -22, 255)
    _draw_rotated_ellipse(dm, 214 * s, 266 * s, 46 * s, 34 * s, 14, 255)
    # Острые хелицеры
    dm.polygon(_scale_pts([(172, 272), (140, 294), (166, 298), (184, 282)], s), fill=255)
    dm.polygon(_scale_pts([(186, 284), (164, 314), (184, 308), (202, 290)], s), fill=255)

    # 8 широко расставленных суставчатых ног (толщина кончиков ≥ 7 px — читается и в 64 px!)
    legs = [
        ((192, 256), (114, 196), (62, 304), (56, 448)),
        ((210, 264), (130, 138), (86, 256), (112, 452)),
        ((232, 270), (176, 112), (144, 246), (172, 454)),
        ((252, 276), (222, 336), (214, 396), (218, 452)),
        ((254, 260), (310, 110), (370, 212), (344, 452)),
        ((272, 268), (378, 134), (434, 254), (402, 454)),
        ((286, 274), (422, 198), (460, 316), (452, 448)),
        ((274, 286), (318, 338), (316, 398), (302, 452)),
    ]
    for p0, p1, p2, p3 in legs:
        _draw_capsule(dm, _pt(*p0, s), _pt(*p1, s), 16 * s, 13 * s, 255)
        _draw_capsule(dm, _pt(*p1, s), _pt(*p2, s), 13 * s, 10 * s, 255)
        _draw_capsule(dm, _pt(*p2, s), _pt(*p3, s), 10 * s, 7 * s, 255)

    _draw_rotated_ellipse(dp, 304 * s, 210 * s, 52 * s, 24 * s, -22, 215)
    _draw_rotated_ellipse(dp, 206 * s, 254 * s, 28 * s, 14 * s, 14, 210)

    # Акцент Прядильщиц: нити бледного шёлка и гроздь светлых глаз
    silk = _rgb(HEX["silk"])
    silk_lines = [
        ((114, 196), (92, 268), (86, 344), (112, 414)),
        ((130, 138), (124, 210), (144, 254), (176, 112)),
        ((162, 294), (142, 346), (176, 398), (214, 396)),
        ((358, 246), (382, 310), (376, 378), (344, 428)),
    ]
    for a, b, c, d in silk_lines:
        pts = _cubic_bezier(_pt(*a, s), _pt(*b, s), _pt(*c, s), _pt(*d, s), steps=20)
        da.line(pts, fill=(*silk, 185), width=max(3, int(2.6 * s)))
    for ex, ey, er in [(182, 260, 4.4), (194, 254, 5.2), (206, 262, 4.0), (190, 268, 3.4)]:
        da.ellipse(((ex - er) * s, (ey - er) * s, (ex + er) * s, (ey + er) * s), fill=(*silk, 252))

    return _shade_silhouette(mask, planes, accent, silk, (0x20, 0x28, 0x33))


def _draw_ringtrees() -> Image.Image:
    """Ringtrees (Кольцевые деревья): массивный корявый ствол на корнях, асимметричная крона и янтарные кольца."""
    s = float(SUPERSAMPLE)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    planes = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    accent = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dm = ImageDraw.Draw(mask)
    dp = ImageDraw.Draw(planes)
    da = ImageDraw.Draw(accent)

    # Асимметричный узловатый древний ствол с лёгким наклоном
    trunk = [
        (194, 178),
        (246, 154),
        (308, 166),
        (332, 226),
        (320, 344),
        (206, 352),
        (188, 254),
    ]
    dm.polygon(_scale_pts(trunk, s), fill=255)

    # Узловатые асимметричные корни-ноги на базовой линии y = 456
    roots = [
        ((216, 336), (174, 384), (132, 418), (94, 452), 54, 18),
        ((244, 344), (232, 396), (218, 428), (196, 456), 48, 22),
        ((286, 344), (308, 396), (324, 426), (344, 456), 52, 22),
        ((312, 332), (358, 376), (390, 414), (422, 452), 42, 16),
    ]
    for p0, p1, p2, p3, w0, w1 in roots:
        _draw_tapered_curve(dm, _pt(*p0, s), _pt(*p1, s), _pt(*p2, s), _pt(*p3, s), w0 * s, w1 * s, 255)

    # Неравные ветви-руки: левая тяжёлая сучковатая вниз, правая корявая приподнята
    _draw_tapered_curve(dm, (198 * s, 228 * s), (136 * s, 252 * s), (104 * s, 304 * s), (78 * s, 362 * s), 40 * s, 14 * s, 255)
    _draw_tapered_curve(dm, (124 * s, 286 * s), (96 * s, 270 * s), (78 * s, 252 * s), (64 * s, 230 * s), 16 * s, 7 * s, 255)
    _draw_tapered_curve(dm, (320 * s, 224 * s), (376 * s, 214 * s), (416 * s, 190 * s), (446 * s, 152 * s), 38 * s, 12 * s, 255)
    _draw_tapered_curve(dm, (390 * s, 206 * s), (416 * s, 234 * s), (432 * s, 260 * s), (442 * s, 286 * s), 18 * s, 8 * s, 255)

    # Асимметричная древняя крона: мощные раздвоенные корявые сучья и тонкие отростки
    crown_branches = [
        ((222, 174), (174, 128), (132, 106), (86, 88), 36, 8),
        ((154, 122), (144, 86), (134, 66), (118, 46), 18, 5),
        ((178, 134), (192, 96), (198, 74), (196, 52), 16, 5),
        ((254, 162), (246, 114), (236, 78), (228, 40), 34, 7),
        ((246, 110), (274, 80), (294, 58), (314, 42), 20, 6),
        ((296, 172), (344, 124), (382, 94), (422, 68), 34, 8),
        ((346, 122), (354, 86), (362, 64), (374, 46), 18, 5),
        ((374, 100), (402, 104), (422, 112), (438, 120), 14, 5),
    ]
    for p0, p1, p2, p3, w0, w1 in crown_branches:
        _draw_tapered_curve(dm, _pt(*p0, s), _pt(*p1, s), _pt(*p2, s), _pt(*p3, s), w0 * s, w1 * s, 255)

    # Светлая грань коры слева
    dp.polygon(_scale_pts([(196, 186), (244, 162), (236, 336), (202, 334)], s), fill=185)

    # Акцент Кольцевых деревьев: светящиеся янтарной смолой годовые кольца в сердцевине ствола
    resin = _rgb(HEX["resin"])
    resin_hi = _rgb(HEX["resin_light"])
    cx, cy = 262 * s, 254 * s
    glow = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dg = ImageDraw.Draw(glow)
    dg.ellipse((cx - 48 * s, cy - 56 * s, cx + 48 * s, cy + 56 * s), fill=(*resin, 130))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=10 * s))
    accent = Image.alpha_composite(accent, glow)
    da = ImageDraw.Draw(accent)
    for rx, ry, col, width in [
        (38, 46, (*resin, 220), int(4.5 * s)),
        (25, 31, (*resin_hi, 238), int(4.0 * s)),
        (13, 17, (*resin_hi, 255), int(3.5 * s)),
    ]:
        da.ellipse((cx - rx * s, cy - ry * s, cx + rx * s, cy + ry * s), outline=col, width=width)
    da.ellipse((cx - 4 * s, cy - 5 * s, cx + 4 * s, cy + 5 * s), fill=(*resin_hi, 255))

    return _shade_silhouette(mask, planes, accent, resin, (0x24, 0x3A, 0x2B))


def _draw_mirebrutes() -> Image.Image:
    """Mirebrutes (Громилы топей): массивный горбатый громила, огромная узловатая дубина и тина."""
    s = float(SUPERSAMPLE)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    planes = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    accent = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dm = ImageDraw.Draw(mask)
    dp = ImageDraw.Draw(planes)
    da = ImageDraw.Draw(accent)

    # Огромная горбатая туша с покатой массивной спиной
    _draw_rotated_ellipse(dm, 246 * s, 266 * s, 102 * s, 88 * s, -8, 255)
    _draw_rotated_ellipse(dm, 228 * s, 206 * s, 74 * s, 54 * s, -16, 255)
    # Выраженная нависшая голова с массивной челюстью влево-3/4
    head = [(126, 212), (144, 178), (186, 172), (206, 206), (188, 242), (138, 242)]
    dm.polygon(_scale_pts(head, s), fill=255)

    # Тяжёлая левая рука с огромным кулаком до колен
    _draw_tapered_curve(dm, (158 * s, 244 * s), (112 * s, 276 * s), (94 * s, 326 * s), (108 * s, 386 * s), 54 * s, 60 * s, 255)
    _draw_rotated_ellipse(dm, 112 * s, 396 * s, 42 * s, 30 * s, 8, 255)

    # Правая могучая рука, поднятая с огромной дубиной над плечом
    _draw_capsule(dm, (310 * s, 228 * s), (364 * s, 198 * s), 58 * s, 46 * s, 255)
    _draw_capsule(dm, (364 * s, 198 * s), (376 * s, 142 * s), 46 * s, 38 * s, 255)

    # Огромная корявая дубина, занесённая высоко вверх и вправо-назад (чистый контур над головой!)
    _draw_capsule(dm, (394 * s, 174 * s), (240 * s, 72 * s), 22 * s, 56 * s, 255)
    _draw_rotated_ellipse(dm, 228 * s, 68 * s, 46 * s, 28 * s, 28, 255)
    # Органические сучки и наросты на дубине
    for kx, ky, kr in [(266, 52, 14), (212, 92, 15), (186, 56, 16), (304, 92, 12)]:
        dm.ellipse(((kx - kr) * s, (ky - kr) * s, (kx + kr) * s, (ky + kr) * s), fill=255)

    # Мощные чуть согнутые ноги громилы (не ровные трубы!)
    _draw_tapered_curve(dm, (202 * s, 328 * s), (182 * s, 368 * s), (174 * s, 404 * s), (182 * s, 444 * s), 64 * s, 44 * s, 255)
    dm.polygon(_scale_pts([(142, 456), (178, 434), (218, 444), (214, 458)], s), fill=255)

    _draw_tapered_curve(dm, (288 * s, 330 * s), (308 * s, 368 * s), (316 * s, 404 * s), (310 * s, 444 * s), 64 * s, 44 * s, 255)
    dm.polygon(_scale_pts([(282, 458), (288, 442), (326, 436), (356, 456)], s), fill=255)

    # Свисающие пряди болотной тины с горба (дают естественный болотный контур)
    _draw_tapered_curve(dm, (268 * s, 184 * s), (294 * s, 220 * s), (300 * s, 260 * s), (290 * s, 294 * s), 16 * s, 5 * s, 255)

    # Верхние плоскости спины, брови и дубины
    dp.polygon(_scale_pts([(192, 54), (264, 52), (336, 114), (288, 124), (194, 82)], s), fill=215)
    dp.polygon(_scale_pts([(174, 174), (254, 162), (284, 214), (192, 224)], s), fill=190)
    dp.polygon(_scale_pts([(134, 198), (150, 178), (186, 176), (178, 200)], s), fill=205)

    # Акцент Громил топей: свисающие пряди ядовито-зелёной тины на дубине и плечах + глаз
    mire_g = _rgb(HEX["mire_green"])
    _draw_tapered_curve(da, (206 * s, 60 * s), (222 * s, 82 * s), (220 * s, 108 * s), (210 * s, 128 * s), 18 * s, 5 * s, (*mire_g, 220))
    _draw_tapered_curve(da, (242 * s, 62 * s), (260 * s, 82 * s), (264 * s, 104 * s), (256 * s, 118 * s), 14 * s, 4 * s, (*mire_g, 205))
    _draw_tapered_curve(da, (214 * s, 172 * s), (236 * s, 196 * s), (242 * s, 228 * s), (234 * s, 252 * s), 20 * s, 6 * s, (*mire_g, 195))
    _draw_tapered_curve(da, (254 * s, 174 * s), (278 * s, 204 * s), (284 * s, 240 * s), (276 * s, 272 * s), 18 * s, 5 * s, (*mire_g, 185))
    da.ellipse((142 * s, 198 * s, 156 * s, 209 * s), fill=(186, 222, 96, 250))

    return _shade_silhouette(mask, planes, accent, mire_g, (0x3A, 0x32, 0x26))


def _draw_chest() -> Image.Image:
    """Сундук сокровищ: приоткрытая крышка с клыками, окованный короб и золото в щели."""
    s = float(SUPERSAMPLE)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    planes = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    dm = ImageDraw.Draw(mask)
    dp = ImageDraw.Draw(planes)

    # Выпуклая крышка откинута вправо-назад: сундук смотрит влево, как остальные враги.
    lid = [
        (74, 250), (70, 206), (92, 162), (138, 130), (206, 112), (292, 112),
        (366, 130), (414, 166), (434, 214), (436, 300), (404, 300), (240, 276),
    ]
    dm.polygon(_scale_pts(lid, s), fill=255)
    # Короб на коротких лапах, базовая линия y ≈ 456.
    dm.polygon(_scale_pts([(86, 338), (430, 338), (420, 432), (98, 432)], s), fill=255)
    for left in (104, 356):
        dm.polygon(_scale_pts([(left, 426), (left + 56, 426), (left + 48, 456), (left + 6, 456)], s), fill=255)
    # Петля соединяет крышку и короб справа.
    dm.polygon(_scale_pts([(396, 290), (436, 290), (430, 346), (396, 346)], s), fill=255)

    # Светлые полосы оковки.
    for pts in [
        [(124, 138), (156, 124), (164, 262), (130, 258)],
        [(340, 124), (372, 134), (374, 290), (342, 286)],
        [(122, 342), (156, 342), (158, 430), (128, 430)],
        [(342, 342), (376, 342), (372, 430), (342, 430)],
    ]:
        dp.polygon(_scale_pts(pts, s), fill=230)

    # Золото светится в щели, зубы крышки и короба смыкаются поверх него.
    gold = _rgb(HEX["resin_light"])
    accent = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
    dg = ImageDraw.Draw(accent)
    dg.polygon(_scale_pts([(92, 262), (396, 296), (396, 342), (92, 342)], s), fill=(*gold, 190))
    accent = accent.filter(ImageFilter.GaussianBlur(radius=7 * s))
    da = ImageDraw.Draw(accent)
    bone = (*_rgb(HEX["bone"]), 255)
    for index in range(6):
        x = 88 + index * 50
        top = 252 + index * 6
        da.polygon(_scale_pts([(x, top), (x + 34, top + 4), (x + 14, top + 46)], s), fill=bone)
        da.polygon(_scale_pts([(x + 26, 340), (x + 54, 340), (x + 38, 308)], s), fill=bone)
    # Замок.
    da.polygon(_scale_pts([(232, 344), (276, 344), (272, 388), (254, 400), (236, 388)], s), fill=(*gold, 255))

    return _shade_silhouette(mask, planes, accent, gold, (0x3A, 0x32, 0x26))


RACE_DRAWERS: dict[str, Callable[[], Image.Image]] = {
    "chest": _draw_chest,
    "emptied": _draw_emptied,
    "frozen": _draw_frozen,
    "mirebrutes": _draw_mirebrutes,
    "ratfolk": _draw_ratfolk,
    "ringtrees": _draw_ringtrees,
    "river_shells": _draw_river_shells,
    "scree": _draw_scree,
    "spinners": _draw_spinners,
}

RACE_META: dict[str, tuple[str, str]] = {
    "emptied": ("Опустошённые", "the Emptied"),
    "frozen": ("Замёрзшие", "the Frozen"),
    "mirebrutes": ("Громилы топей", "Mirebrutes"),
    "ratfolk": ("Крысолюды", "Ratfolk"),
    "ringtrees": ("Кольцевые деревья", "Ringtrees"),
    "river_shells": ("Речные раковины", "River Shells"),
    "scree": ("Осыпь", "Scree"),
    "spinners": ("Прядильщицы", "Spinners"),
}


def render_silhouettes(
    out: Path,
    races: Iterable[str] | None = None,
    stages_path: Path = DEFAULT_STAGES,
    monsters_path: Path = DEFAULT_MONSTERS,
) -> list[str]:
    """Создаёт по 1 силуэту на каждую расу этапов 31–60 (`silhouettes/<race>.webp`)."""
    out = Path(out)
    sil_dir = out / "silhouettes"
    sil_dir.mkdir(parents=True, exist_ok=True)

    target_races = (
        tuple(sorted(set(races)))
        if races is not None
        else discover_races(stages_path=stages_path, monsters_path=monsters_path)
    )
    missing = [r for r in target_races if r not in RACE_DRAWERS]
    if missing:
        raise ValueError(f"Нет генератора силуэта для рас этапов 31–60: {', '.join(missing)}")

    written: list[str] = []
    for race in target_races:
        rel = f"silhouettes/{race}.webp"
        img = RACE_DRAWERS[race]()
        img.save(out / rel, **SILHOUETTE_WEBP_OPTIONS)
        written.append(rel)
    return written


def build(out: Path) -> list[str]:
    """Точка входа для `tools/assets.py build` и `tools/assets.py check`."""
    out = Path(out)
    written = [render_background(out)]
    written.extend(render_silhouettes(out))
    # Сундук появляется по флагу, а не из пула этапа, поэтому расы этапов его не содержат.
    written.extend(render_silhouettes(out, ("chest",)))
    return written


# ---------------------------------------------------------------------------
# Лист сверки силуэтов на общем фоне (+ проверка монохромного силуэта 64×64)
# ---------------------------------------------------------------------------


def _load_font(name: str, size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    path = FONTS_DIR / name
    if path.is_file():
        return ImageFont.truetype(str(path), size=size)
    return ImageFont.load_default()


def _monochrome_silhouette_64(sprite: Image.Image) -> Image.Image:
    """Заливка силуэта одним цветом surface.0 на светлом поле bone 64×64 (GDD 13 А-4)."""
    thumb = sprite.resize((64, 64), resample=Image.Resampling.LANCZOS)
    alpha = np.asarray(thumb.getchannel("A"), dtype=np.float32) / 255.0
    bg = np.array(_rgb(HEX["bone"]), dtype=np.float32)
    fg = np.array(_rgb(HEX["surface_0"]), dtype=np.float32)
    comp = bg[None, None, :] * (1.0 - alpha[:, :, None]) + fg[None, None, :] * alpha[:, :, None]
    return Image.fromarray(np.clip(np.round(comp), 0, 255).astype(np.uint8), mode="RGB")


def render_review_sheet(
    fallback_dir: Path,
    sheet_path: Path,
    stages_path: Path = DEFAULT_STAGES,
    monsters_path: Path = DEFAULT_MONSTERS,
) -> Path:
    """Собирает контрольный лист: все 8 силуэтов на общем фоне + миниатюры 64×64."""
    fallback_dir = Path(fallback_dir)
    sheet_path = Path(sheet_path)
    sheet_path.parent.mkdir(parents=True, exist_ok=True)

    races = discover_races(stages_path=stages_path, monsters_path=monsters_path)
    summary = race_stage_summary(stages_path=stages_path, monsters_path=monsters_path)

    bg_full = Image.open(fallback_dir / "background.webp").convert("RGBA")

    cols, rows = 4, 2
    tile_w, tile_h = 360, 480
    pad = 24
    header_h = 92
    footer_h = 74
    card_h = tile_h + footer_h
    sheet_w = pad + cols * (tile_w + pad)
    sheet_h = header_h + rows * (card_h + pad) + pad

    sheet = Image.new("RGB", (sheet_w, sheet_h), _rgb(HEX["surface_0"]))
    draw = ImageDraw.Draw(sheet)

    title_font = _load_font("NotoSans-Bold.ttf", 28)
    sub_font = _load_font("NotoSans-Regular.ttf", 16)
    card_title_font = _load_font("NotoSans-Bold.ttf", 18)
    card_sub_font = _load_font("NotoSans-Regular.ttf", 14)

    draw.text(
        (pad, 20),
        "S05-14 · Запасной арт этапов 31–60: общий фон и 8 силуэтов рас (stages.json + monsters.json)",
        fill=_rgb(HEX["bone"]),
        font=title_font,
    )
    draw.text(
        (pad, 56),
        "Фон: 1080×1920 WebP · Силуэты: 512×512 RGBA WebP lossless · Врезка справа вверху: проверка силуэта 64×64 (GDD 13 А-4)",
        fill=_rgb(HEX["clay"]),
        font=sub_font,
    )

    bg_crop = bg_full.crop((0, 320, 1080, 1760)).resize((tile_w, tile_h), resample=Image.Resampling.LANCZOS)

    for idx, race in enumerate(races):
        col = idx % cols
        row = idx // cols
        x0 = pad + col * (tile_w + pad)
        y0 = header_h + row * (card_h + pad)

        tile = bg_crop.copy()
        sprite = Image.open(fallback_dir / "silhouettes" / f"{race}.webp").convert("RGBA")
        enemy_side = 296
        sprite_scaled = sprite.resize((enemy_side, enemy_side), resample=Image.Resampling.LANCZOS)
        tile.alpha_composite(sprite_scaled, dest=((tile_w - enemy_side) // 2, 116))

        sheet.paste(tile.convert("RGB"), (x0, y0))
        draw.rectangle((x0, y0, x0 + tile_w - 1, y0 + card_h - 1), outline=_rgb(HEX["surface_2"]), width=2)
        draw.rectangle((x0, y0 + tile_h, x0 + tile_w - 1, y0 + card_h - 1), fill=_rgb(HEX["surface_1"]))

        mono64 = _monochrome_silhouette_64(sprite)
        inset_x = x0 + tile_w - 64 - 10
        inset_y = y0 + 10
        draw.rectangle((inset_x - 2, inset_y - 2, inset_x + 65, inset_y + 65), fill=_rgb(HEX["surface_0"]))
        sheet.paste(mono64, (inset_x, inset_y))

        ru_name, en_name = RACE_META.get(race, (race, race))
        race_info = summary.get(race, {})
        levels = sorted(race_info.get("levels") or ())
        lv_text = f"этапы {levels[0]}–{levels[-1]}" if levels else ""
        zones = ", ".join(sorted(race_info.get("zones") or ()))

        draw.text((x0 + 12, y0 + tile_h + 10), f"{race} · {ru_name}", fill=_rgb(HEX["bone"]), font=card_title_font)
        draw.text((x0 + 12, y0 + tile_h + 36), f"{en_name} · {lv_text}", fill=_rgb(HEX["clay"]), font=card_sub_font)
        draw.text((x0 + 12, y0 + tile_h + 54), zones, fill=_rgb(HEX["ash_pale"]), font=card_sub_font)

    sheet.save(sheet_path, format="PNG")
    return sheet_path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--out",
        type=Path,
        default=ROOT / "game/assets" / OUTPUT_DIR,
        help="Каталог вывода ресурсов (по умолчанию game/assets/fallback)",
    )
    parser.add_argument(
        "--review-sheet",
        type=Path,
        default=None,
        help="Необязательный путь PNG-листа сверки всех силуэтов на общем фоне",
    )
    args = parser.parse_args()
    written = build(args.out)
    print(f"Сгенерировано в {args.out}: {len(written)} файлов")
    for rel in written:
        size = (args.out / rel).stat().st_size
        print(f"  {rel} ({size} Б)")
    if args.review_sheet is not None:
        sheet = render_review_sheet(args.out, args.review_sheet)
        print(f"Лист сверки: {sheet}")


if __name__ == "__main__":
    main()
