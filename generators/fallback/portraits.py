"""Генератор запасных погрудных портретов по 10 расам героев (S06b работа 7).

Выпускает 10 WebP-файлов (256×256) в каталог game/assets/portraits/fallback/.
Ровный матовый серо-оливковый фон Св-27 (#59574D) и средне-серый силуэт без лица и текста.
Детерминировано: без сети и случайных чисел.
"""
from __future__ import annotations

import math
import sys
from pathlib import Path
from typing import Callable

from PIL import Image, ImageDraw

SRC_DIR = Path(__file__).resolve().parent
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

import _common  # noqa: E402
import tail_art_common  # noqa: E402
import tail_art_sprite  # noqa: E402

OUTPUT_DIR = "portraits/fallback"

# Ровный матовый серо-оливковый фон среднего тона (#55534A-#5E5C50, tail-spec P4).
BG_RGB = (89, 87, 77)
# Средне-серый силуэт без лица и текста, чётко отделяется от фона.
SILHOUETTE_RGB = (142, 144, 138)
WORK_SIZE = 768


def _pt(x: float, y: float) -> tuple[float, float]:
    return (x * WORK_SIZE, y * WORK_SIZE)


def _catmull_rom(pts: list[tuple[float, float]], samples_per_seg: int = 8) -> list[tuple[float, float]]:
    if len(pts) < 3:
        return pts
    n = len(pts)
    out: list[tuple[float, float]] = []
    for i in range(n):
        p0 = pts[(i - 1) % n]
        p1 = pts[i]
        p2 = pts[(i + 1) % n]
        p3 = pts[(i + 2) % n]
        for s in range(samples_per_seg):
            t = s / samples_per_seg
            t2 = t * t
            t3 = t2 * t
            x = 0.5 * (
                (2 * p1[0])
                + (-p0[0] + p2[0]) * t
                + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2
                + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3
            )
            y = 0.5 * (
                (2 * p1[1])
                + (-p0[1] + p2[1]) * t
                + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2
                + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3
            )
            out.append((x, y))
    return out


def _poly(draw: ImageDraw.ImageDraw, norm_pts: list[tuple[float, float]], *, fill: int = 255, smooth: bool = True) -> None:
    pts = [_pt(x, y) for x, y in norm_pts]
    if smooth:
        pts = _catmull_rom(pts, samples_per_seg=8)
    draw.polygon(pts, fill=fill)


def _ellipse(draw: ImageDraw.ImageDraw, cx: float, cy: float, rx: float, ry: float, *, fill: int = 255) -> None:
    draw.ellipse(
        [(cx - rx) * WORK_SIZE, (cy - ry) * WORK_SIZE, (cx + rx) * WORK_SIZE, (cy + ry) * WORK_SIZE],
        fill=fill,
    )


def _limb(
    draw: ImageDraw.ImageDraw,
    joints: list[tuple[float, float]],
    radii: list[float],
    *,
    fill: int = 255,
) -> None:
    pts = [_pt(x, y) for x, y in joints]
    rads = [r * WORK_SIZE for r in radii]
    steps = 16
    for i in range(len(pts) - 1):
        x0, y0 = pts[i]
        x1, y1 = pts[i + 1]
        r0, r1 = rads[i], rads[i + 1]
        for s in range(steps + 1):
            t = s / steps
            x = x0 + (x1 - x0) * t
            y = y0 + (y1 - y0) * t
            r = r0 + (r1 - r0) * t
            draw.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def _draw_base_bust(
    draw: ImageDraw.ImageDraw,
    *,
    head_cx: float = 0.50,
    head_top: float = 0.05,
    chin_y: float = 0.47,
    head_rx: float = 0.145,
    neck_w: float = 0.075,
    shoulder_w: float = 0.36,
    shoulder_y: float = 0.62,
) -> None:
    """Рисует базовый погрудный силуэт: голова ~42% кадра, отступ сверху 5%."""
    head_cy = (head_top + chin_y) * 0.5
    head_ry = (chin_y - head_top) * 0.5
    # Череп и челюсть
    _ellipse(draw, head_cx, head_cy - head_ry * 0.10, head_rx, head_ry * 0.88)
    _poly(
        draw,
        [
            (head_cx - head_rx * 0.85, head_cy),
            (head_cx + head_rx * 0.85, head_cy),
            (head_cx + head_rx * 0.58, chin_y - 0.02),
            (head_cx, chin_y),
            (head_cx - head_rx * 0.58, chin_y - 0.02),
        ],
    )
    # Шея и грудь до низа кадра
    _poly(
        draw,
        [
            (head_cx - neck_w, chin_y - 0.04),
            (head_cx + neck_w, chin_y - 0.04),
            (head_cx + neck_w * 1.15, shoulder_y - 0.06),
            (head_cx + shoulder_w, shoulder_y),
            (head_cx + shoulder_w * 1.08, 1.02),
            (head_cx - shoulder_w * 1.08, 1.02),
            (head_cx - shoulder_w, shoulder_y),
            (head_cx - neck_w * 1.15, shoulder_y - 0.06),
        ],
    )


def _race_hum(draw: ImageDraw.ImageDraw) -> None:
    _draw_base_bust(draw, shoulder_w=0.35, shoulder_y=0.63)
    # Дорожный воротник и рукоять/поклажа за правым плечом
    _poly(draw, [(0.34, 0.54), (0.66, 0.54), (0.62, 0.68), (0.38, 0.68)])
    _limb(draw, [(0.68, 0.56), (0.80, 0.34)], [0.032, 0.024])
    _ellipse(draw, 0.81, 0.32, 0.042, 0.036)


def _race_mrk(draw: ImageDraw.ImageDraw) -> None:
    _draw_base_bust(draw, shoulder_w=0.36, shoulder_y=0.63)
    # Высокий плащевой воротник
    _poly(draw, [(0.33, 0.44), (0.40, 0.58), (0.28, 0.68), (0.24, 0.52)])
    _poly(draw, [(0.67, 0.44), (0.60, 0.58), (0.72, 0.68), (0.76, 0.52)])
    # Поднятая к груди ладонь с меткой
    _limb(draw, [(0.24, 0.98), (0.30, 0.78), (0.36, 0.64)], [0.055, 0.046, 0.038])
    _ellipse(draw, 0.37, 0.60, 0.048, 0.060)
    # Вырез-метка в центре ладони
    _ellipse(draw, 0.37, 0.60, 0.016, 0.022, fill=0)


def _race_root(draw: ImageDraw.ImageDraw) -> None:
    _draw_base_bust(draw, head_rx=0.135, neck_w=0.065, shoulder_w=0.32, shoulder_y=0.64)
    # Волосы-корни и ветвистые отростки
    _limb(draw, [(0.42, 0.14), (0.30, 0.28), (0.26, 0.48), (0.22, 0.66)], [0.032, 0.026, 0.020, 0.012])
    _limb(draw, [(0.58, 0.14), (0.70, 0.28), (0.74, 0.48), (0.78, 0.66)], [0.032, 0.026, 0.020, 0.012])
    _limb(draw, [(0.36, 0.58), (0.24, 0.44), (0.18, 0.34)], [0.028, 0.018, 0.010])
    _limb(draw, [(0.64, 0.58), (0.76, 0.44), (0.82, 0.34)], [0.028, 0.018, 0.010])


def _race_horn(draw: ImageDraw.ImageDraw) -> None:
    _draw_base_bust(draw, head_rx=0.15, neck_w=0.088, shoulder_w=0.41, shoulder_y=0.61)
    # Широкие изогнутые рога по бокам головы (не выше y=0.05 макушки)
    _limb(draw, [(0.38, 0.18), (0.25, 0.13), (0.16, 0.19), (0.13, 0.30)], [0.042, 0.036, 0.024, 0.010])
    _limb(draw, [(0.62, 0.18), (0.75, 0.13), (0.84, 0.19), (0.87, 0.30)], [0.042, 0.036, 0.024, 0.010])
    # Меховая накидка на плечах
    _poly(draw, [(0.14, 0.66), (0.36, 0.53), (0.64, 0.53), (0.86, 0.66), (0.84, 0.78), (0.16, 0.78)])


def _race_tide(draw: ImageDraw.ImageDraw) -> None:
    _draw_base_bust(draw, head_rx=0.135, neck_w=0.070, shoulder_w=0.34, shoulder_y=0.63)
    # Ушные плавники по бокам головы
    _poly(draw, [(0.36, 0.22), (0.22, 0.19), (0.20, 0.33), (0.36, 0.36)])
    _poly(draw, [(0.64, 0.22), (0.78, 0.19), (0.80, 0.33), (0.64, 0.36)])
    # Плавниковый гребень на плечах
    _poly(draw, [(0.24, 0.62), (0.14, 0.52), (0.18, 0.74), (0.30, 0.74)])
    _poly(draw, [(0.76, 0.62), (0.86, 0.52), (0.82, 0.74), (0.70, 0.74)])


def _race_ash(draw: ImageDraw.ImageDraw) -> None:
    # Худой угловатый силуэт
    _draw_base_bust(draw, head_rx=0.132, neck_w=0.062, shoulder_w=0.33, shoulder_y=0.62)
    # Угловатые обгоревшие наплечники
    _poly(draw, [(0.15, 0.64), (0.34, 0.54), (0.38, 0.70), (0.18, 0.72)], smooth=False)
    _poly(draw, [(0.85, 0.64), (0.66, 0.54), (0.62, 0.70), (0.82, 0.72)], smooth=False)
    # Характерные тонкие трещины-зазубрины на краю плеча
    _poly(draw, [(0.24, 0.72), (0.28, 0.80), (0.22, 0.84)], fill=0, smooth=False)


def _race_gau(draw: ImageDraw.ImageDraw) -> None:
    # Капюшон: голова 40-45% кадра (y=0.05..0.47)
    _poly(
        draw,
        [
            (0.50, 0.05),
            (0.65, 0.16),
            (0.69, 0.38),
            (0.60, 0.47),
            (0.40, 0.47),
            (0.31, 0.38),
            (0.35, 0.16),
        ],
    )
    # Мантия и плечи
    _poly(
        draw,
        [
            (0.35, 0.43),
            (0.65, 0.43),
            (0.84, 0.63),
            (0.88, 1.02),
            (0.12, 1.02),
            (0.16, 0.63),
        ],
    )
    # Ритуальные шнуры на груди
    _limb(draw, [(0.38, 0.52), (0.34, 0.78), (0.32, 0.95)], [0.016, 0.014, 0.010])
    _limb(draw, [(0.62, 0.52), (0.66, 0.78), (0.68, 0.95)], [0.016, 0.014, 0.010])


def _race_deep(draw: ImageDraw.ImageDraw) -> None:
    # Массивные плечи выходят за кадр с двух сторон (P3)
    _draw_base_bust(draw, head_rx=0.155, neck_w=0.115, shoulder_w=0.55, shoulder_y=0.56)
    # Наросты на массивных плечах
    _poly(draw, [(0.08, 0.60), (0.16, 0.45), (0.28, 0.54), (0.22, 0.68)])
    _poly(draw, [(0.92, 0.60), (0.84, 0.45), (0.72, 0.54), (0.78, 0.68)])


def _race_void(draw: ImageDraw.ImageDraw) -> None:
    _draw_base_bust(draw, shoulder_w=0.35, shoulder_y=0.63)
    # Неполный силуэт: вырез части правого плеча/груди цветом фона + парящие осколки
    _poly(
        draw,
        [
            (0.56, 0.46),
            (0.88, 0.56),
            (0.90, 0.86),
            (0.64, 0.80),
            (0.52, 0.64),
        ],
        fill=0,
    )
    _ellipse(draw, 0.74, 0.64, 0.024, 0.024)
    _ellipse(draw, 0.80, 0.72, 0.018, 0.018)
    _ellipse(draw, 0.66, 0.55, 0.015, 0.015)


def _race_demi(draw: ImageDraw.ImageDraw) -> None:
    _draw_base_bust(draw, head_rx=0.15, neck_w=0.085, shoulder_w=0.40, shoulder_y=0.60)
    # Широкий плащ и стилизованный поток стихии вокруг плеч (ниже макушки)
    _poly(draw, [(0.10, 0.68), (0.34, 0.52), (0.66, 0.52), (0.90, 0.68), (0.92, 1.02), (0.08, 1.02)])
    _limb(draw, [(0.18, 0.44), (0.26, 0.28), (0.34, 0.20)], [0.018, 0.014, 0.008])
    _limb(draw, [(0.82, 0.44), (0.74, 0.28), (0.66, 0.20)], [0.018, 0.014, 0.008])


RACE_RENDERERS: dict[str, Callable[[ImageDraw.ImageDraw], None]] = {
    "hum": _race_hum,
    "mrk": _race_mrk,
    "root": _race_root,
    "horn": _race_horn,
    "tide": _race_tide,
    "ash": _race_ash,
    "gau": _race_gau,
    "deep": _race_deep,
    "void": _race_void,
    "demi": _race_demi,
}


def render_hero_silhouette(race: str, size: int = tail_art_common.PORTRAIT_GAME_PX) -> Image.Image:
    """Рисует погрудный средне-серый силуэт расы героя на ровном матовом фоне Св-27."""
    renderer = RACE_RENDERERS.get(race)
    if renderer is None:
        raise ValueError(f"Unknown hero race for fallback portrait: {race!r}")

    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    draw = ImageDraw.Draw(mask)
    renderer(draw)

    canvas = Image.new("RGB", (WORK_SIZE, WORK_SIZE), BG_RGB)
    sil_layer = Image.new("RGB", (WORK_SIZE, WORK_SIZE), SILHOUETTE_RGB)
    canvas.paste(sil_layer, mask=mask)

    if size != WORK_SIZE:
        canvas = canvas.resize((size, size), Image.Resampling.LANCZOS)
    return canvas


def build(out: Path) -> list[str]:
    """Генерирует 10 запасных портретов по расам героев размером 256×256 WebP."""
    out_dir = Path(out)
    out_dir.mkdir(parents=True, exist_ok=True)
    races = _common.load_hero_races()
    produced: list[str] = []

    for race in races:
        img = render_hero_silhouette(race, size=tail_art_common.PORTRAIT_GAME_PX)
        rel = f"{race}.webp"
        _common.save_webp(
            img,
            out_dir / rel,
            quality=tail_art_common.PORTRAIT_WEBP_QUALITY,
            method=tail_art_common.PORTRAIT_WEBP_METHOD,
            alpha_quality=None,
            exact=tail_art_common.WEBP_EXACT,
        )
        produced.append(rel)

    return produced


if __name__ == "__main__":
    target = tail_art_common.GAME_ASSETS / OUTPUT_DIR
    files = build(target)
    print(f"Generated {len(files)} fallback portraits in {target}")
