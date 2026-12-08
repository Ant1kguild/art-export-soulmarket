"""Генератор запасных средне-серых силуэтов 15 рас врагов на 3 холстах (S06b работа 7).

Выпускает 135 WebP-файлов: 15 рас × 3 холста (512, 768, 1024) × 3 ракурса
(battle_left, color_030, color_000) в каталог game/assets/sprites/fallback/.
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

OUTPUT_DIR = "sprites/fallback"

# Единый ровный средне-серый тон силуэта без лица и текста (tail-spec §14 F2).
SILHOUETTE_RGB = (122, 124, 120)
WORK_SIZE = 1024

CANVAS_SPECS: tuple[tuple[int, str], ...] = (
    (512, "medium"),
    (768, "boss"),
    (1024, "great_boss"),
)


def _pt(x: float, y: float) -> tuple[float, float]:
    return (x * WORK_SIZE, y * WORK_SIZE)


def _catmull_rom(pts: list[tuple[float, float]], samples_per_seg: int = 10) -> list[tuple[float, float]]:
    """Сглаживает замкнутый или открытый контур сплайном Catmull-Rom."""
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


def _poly(draw: ImageDraw.ImageDraw, norm_pts: list[tuple[float, float]], smooth: bool = True) -> None:
    pts = [_pt(x, y) for x, y in norm_pts]
    if smooth:
        pts = _catmull_rom(pts, samples_per_seg=8)
    draw.polygon(pts, fill=255)


def _limb(
    draw: ImageDraw.ImageDraw,
    joints: list[tuple[float, float]],
    radii: list[float],
) -> None:
    """Рисует сужающуюся конечность вдоль ломаной с заданными радиусами в узлах."""
    if len(joints) < 2 or len(joints) != len(radii):
        raise ValueError("joints and radii must match and have >= 2 points")
    pts = [_pt(x, y) for x, y in joints]
    rads = [r * WORK_SIZE for r in radii]
    steps = 16
    for i in range(len(pts) - 1):
        x0, y0 = pts[i]
        x1, y1 = pts[i + 1]
        r0, r1 = rads[i], rads[i + 1]
        for s in range(steps + 1):
            t = s / steps
            cx = x0 + (x1 - x0) * t
            cy = y0 + (y1 - y0) * t
            cr = r0 + (r1 - r0) * t
            draw.ellipse((cx - cr, cy - cr, cx + cr, cy + cr), fill=255)


def _oval(draw: ImageDraw.ImageDraw, cx: float, cy: float, rx: float, ry: float, angle_deg: float = 0.0) -> None:
    """Рисует повёрнутый овал без жёстких углов."""
    pts: list[tuple[float, float]] = []
    rad = math.radians(angle_deg)
    ca, sa = math.cos(rad), math.sin(rad)
    for k in range(24):
        th = 2.0 * math.pi * k / 24
        lx = rx * math.cos(th)
        ly = ry * math.sin(th)
        gx = cx + lx * ca - ly * sa
        gy = cy + lx * sa + ly * ca
        pts.append(_pt(gx, gy))
    draw.polygon(pts, fill=255)


def _draw_scree(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Осыпь: приземистый каменный хищник с гребнем шипов, смотрящий влево
        _poly(draw, [(0.26, 0.42), (0.38, 0.30), (0.56, 0.28), (0.72, 0.36), (0.76, 0.56), (0.58, 0.64), (0.34, 0.60)])
        _poly(draw, [(0.16, 0.44), (0.24, 0.36), (0.34, 0.40), (0.32, 0.54), (0.18, 0.52)], smooth=False)
        for sx, sy, h in ((0.40, 0.31, 0.11), (0.49, 0.28, 0.13), (0.59, 0.30, 0.10)):
            _poly(draw, [(sx - 0.04, sy + 0.03), (sx - 0.01, sy - h), (sx + 0.05, sy + 0.03)], smooth=False)
        _limb(draw, [(0.34, 0.55), (0.27, 0.72), (0.24, 0.88)], [0.055, 0.042, 0.032])
        _limb(draw, [(0.44, 0.58), (0.40, 0.74), (0.38, 0.88)], [0.05, 0.038, 0.03])
        _limb(draw, [(0.66, 0.54), (0.73, 0.71), (0.70, 0.88)], [0.055, 0.042, 0.032])
        _limb(draw, [(0.74, 0.48), (0.86, 0.44), (0.90, 0.36)], [0.035, 0.022, 0.012])
    else:
        _poly(draw, [(0.30, 0.36), (0.50, 0.26), (0.70, 0.36), (0.72, 0.58), (0.50, 0.64), (0.28, 0.58)])
        _poly(draw, [(0.41, 0.38), (0.50, 0.30), (0.59, 0.38), (0.56, 0.54), (0.44, 0.54)], smooth=False)
        for sx, sy, h in ((0.38, 0.31, 0.10), (0.50, 0.26, 0.13), (0.62, 0.31, 0.10)):
            _poly(draw, [(sx - 0.04, sy + 0.03), (sx, sy - h), (sx + 0.04, sy + 0.03)], smooth=False)
        _limb(draw, [(0.32, 0.54), (0.25, 0.72), (0.27, 0.88)], [0.055, 0.042, 0.032])
        _limb(draw, [(0.68, 0.54), (0.75, 0.72), (0.73, 0.88)], [0.055, 0.042, 0.032])
        _limb(draw, [(0.40, 0.58), (0.39, 0.76), (0.38, 0.88)], [0.045, 0.035, 0.028])
        _limb(draw, [(0.60, 0.58), (0.61, 0.76), (0.62, 0.88)], [0.045, 0.035, 0.028])


def _draw_river_shells(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Панцирный крабовидный зверь с крупной клешнёй слева
        _poly(draw, [(0.32, 0.38), (0.50, 0.24), (0.72, 0.30), (0.80, 0.50), (0.68, 0.64), (0.38, 0.62)])
        _limb(draw, [(0.36, 0.52), (0.22, 0.48), (0.14, 0.40)], [0.048, 0.045, 0.035])
        _poly(draw, [(0.12, 0.38), (0.18, 0.30), (0.24, 0.36), (0.18, 0.44)], smooth=False)
        _limb(draw, [(0.42, 0.60), (0.34, 0.75), (0.30, 0.88)], [0.042, 0.030, 0.018])
        _limb(draw, [(0.54, 0.62), (0.50, 0.76), (0.48, 0.88)], [0.042, 0.030, 0.018])
        _limb(draw, [(0.66, 0.60), (0.74, 0.75), (0.78, 0.88)], [0.042, 0.030, 0.018])
        _limb(draw, [(0.76, 0.54), (0.86, 0.70), (0.88, 0.86)], [0.038, 0.026, 0.016])
    else:
        _poly(draw, [(0.26, 0.42), (0.38, 0.24), (0.62, 0.24), (0.74, 0.42), (0.68, 0.62), (0.32, 0.62)])
        _limb(draw, [(0.28, 0.50), (0.16, 0.42), (0.14, 0.32)], [0.045, 0.042, 0.032])
        _limb(draw, [(0.72, 0.50), (0.84, 0.42), (0.86, 0.32)], [0.045, 0.042, 0.032])
        for sx, ex in ((0.34, 0.22), (0.43, 0.37), (0.57, 0.63), (0.66, 0.78)):
            _limb(draw, [(sx, 0.60), ((sx + ex) / 2, 0.75), (ex, 0.88)], [0.04, 0.028, 0.018])


def _draw_ratfolk(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Крысолюд: сутулый двуногий с вытянутой мордой, ушами и длинным хвостом
        _oval(draw, 0.52, 0.52, 0.14, 0.18, angle_deg=22)
        _poly(draw, [(0.24, 0.36), (0.36, 0.28), (0.46, 0.35), (0.42, 0.45), (0.24, 0.41)])
        _poly(draw, [(0.40, 0.29), (0.45, 0.16), (0.50, 0.28)])
        _limb(draw, [(0.42, 0.48), (0.28, 0.56), (0.22, 0.63)], [0.036, 0.026, 0.018])
        _limb(draw, [(0.56, 0.46), (0.66, 0.55), (0.62, 0.64)], [0.034, 0.024, 0.016])
        _limb(draw, [(0.48, 0.66), (0.40, 0.78), (0.36, 0.88)], [0.045, 0.030, 0.020])
        _limb(draw, [(0.58, 0.66), (0.62, 0.78), (0.60, 0.88)], [0.045, 0.030, 0.020])
        _limb(draw, [(0.64, 0.62), (0.78, 0.68), (0.88, 0.58), (0.86, 0.44)], [0.026, 0.018, 0.012, 0.008])
    else:
        _oval(draw, 0.50, 0.52, 0.15, 0.18)
        _poly(draw, [(0.40, 0.32), (0.50, 0.24), (0.60, 0.32), (0.56, 0.44), (0.44, 0.44)])
        _poly(draw, [(0.38, 0.26), (0.33, 0.15), (0.43, 0.24)])
        _poly(draw, [(0.62, 0.26), (0.67, 0.15), (0.57, 0.24)])
        _limb(draw, [(0.36, 0.46), (0.26, 0.58), (0.28, 0.68)], [0.036, 0.026, 0.018])
        _limb(draw, [(0.64, 0.46), (0.74, 0.58), (0.72, 0.68)], [0.036, 0.026, 0.018])
        _limb(draw, [(0.42, 0.66), (0.38, 0.78), (0.36, 0.88)], [0.045, 0.030, 0.020])
        _limb(draw, [(0.58, 0.66), (0.62, 0.78), (0.64, 0.88)], [0.045, 0.030, 0.020])


def _draw_emptied(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Опустошённый: высокий худой силуэт со склонённой головой и длинными руками
        _poly(draw, [(0.42, 0.28), (0.56, 0.26), (0.62, 0.56), (0.58, 0.82), (0.48, 0.78), (0.42, 0.86), (0.38, 0.54)])
        _oval(draw, 0.40, 0.22, 0.08, 0.09, angle_deg=-15)
        _limb(draw, [(0.42, 0.34), (0.30, 0.50), (0.24, 0.68)], [0.032, 0.022, 0.014])
        _limb(draw, [(0.56, 0.36), (0.66, 0.52), (0.68, 0.70)], [0.032, 0.022, 0.014])
        _limb(draw, [(0.46, 0.66), (0.42, 0.78), (0.38, 0.88)], [0.036, 0.024, 0.016])
        _limb(draw, [(0.54, 0.66), (0.58, 0.78), (0.58, 0.88)], [0.036, 0.024, 0.016])
    else:
        _poly(draw, [(0.38, 0.28), (0.62, 0.28), (0.64, 0.56), (0.58, 0.84), (0.50, 0.78), (0.42, 0.84), (0.36, 0.56)])
        _oval(draw, 0.50, 0.20, 0.08, 0.09)
        _limb(draw, [(0.38, 0.32), (0.28, 0.52), (0.24, 0.70)], [0.032, 0.022, 0.014])
        _limb(draw, [(0.62, 0.32), (0.72, 0.52), (0.76, 0.70)], [0.032, 0.022, 0.014])
        _limb(draw, [(0.44, 0.68), (0.42, 0.80), (0.40, 0.88)], [0.036, 0.024, 0.016])
        _limb(draw, [(0.56, 0.68), (0.58, 0.80), (0.60, 0.88)], [0.036, 0.024, 0.016])


def _draw_nameless(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Безымянный: широкоплечий рогатый страж с широким плащом
        _poly(draw, [(0.34, 0.32), (0.64, 0.32), (0.70, 0.58), (0.62, 0.76), (0.38, 0.76), (0.32, 0.56)])
        _oval(draw, 0.46, 0.24, 0.09, 0.09)
        _limb(draw, [(0.40, 0.20), (0.30, 0.10), (0.24, 0.14)], [0.026, 0.018, 0.010])
        _limb(draw, [(0.52, 0.20), (0.60, 0.08), (0.68, 0.12)], [0.026, 0.018, 0.010])
        _limb(draw, [(0.34, 0.36), (0.22, 0.52), (0.20, 0.68)], [0.045, 0.032, 0.022])
        _limb(draw, [(0.64, 0.36), (0.76, 0.50), (0.74, 0.66)], [0.045, 0.032, 0.022])
        _limb(draw, [(0.42, 0.70), (0.38, 0.80), (0.36, 0.88)], [0.052, 0.038, 0.028])
        _limb(draw, [(0.58, 0.70), (0.62, 0.80), (0.64, 0.88)], [0.052, 0.038, 0.028])
    else:
        _poly(draw, [(0.30, 0.32), (0.70, 0.32), (0.68, 0.62), (0.60, 0.76), (0.40, 0.76), (0.32, 0.62)])
        _oval(draw, 0.50, 0.24, 0.09, 0.09)
        _limb(draw, [(0.42, 0.18), (0.32, 0.08), (0.24, 0.12)], [0.026, 0.018, 0.010])
        _limb(draw, [(0.58, 0.18), (0.68, 0.08), (0.76, 0.12)], [0.026, 0.018, 0.010])
        _limb(draw, [(0.30, 0.36), (0.20, 0.54), (0.22, 0.70)], [0.045, 0.032, 0.022])
        _limb(draw, [(0.70, 0.36), (0.80, 0.54), (0.78, 0.70)], [0.045, 0.032, 0.022])
        _limb(draw, [(0.40, 0.70), (0.38, 0.80), (0.36, 0.88)], [0.052, 0.038, 0.028])
        _limb(draw, [(0.60, 0.70), (0.62, 0.80), (0.64, 0.88)], [0.052, 0.038, 0.028])


def _draw_salt_idols(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Соляной идол: массивный ходок с кристаллическим гребнем на плечах
        _poly(draw, [(0.34, 0.34), (0.58, 0.28), (0.68, 0.44), (0.62, 0.66), (0.38, 0.66), (0.30, 0.50)])
        _oval(draw, 0.34, 0.28, 0.08, 0.08)
        for px, py, h in ((0.44, 0.28, 0.14), (0.54, 0.26, 0.16), (0.63, 0.34, 0.12)):
            _poly(draw, [(px - 0.04, py + 0.04), (px + 0.01, py - h), (px + 0.05, py + 0.04)], smooth=False)
        _limb(draw, [(0.36, 0.46), (0.24, 0.62), (0.22, 0.78)], [0.048, 0.038, 0.028])
        _limb(draw, [(0.44, 0.62), (0.40, 0.76), (0.38, 0.88)], [0.052, 0.040, 0.032])
        _limb(draw, [(0.58, 0.62), (0.62, 0.76), (0.64, 0.88)], [0.052, 0.040, 0.032])
    else:
        _poly(draw, [(0.30, 0.34), (0.70, 0.34), (0.66, 0.66), (0.34, 0.66)])
        _oval(draw, 0.50, 0.26, 0.08, 0.09)
        for px, py, h in ((0.36, 0.32, 0.14), (0.50, 0.24, 0.14), (0.64, 0.32, 0.14)):
            _poly(draw, [(px - 0.04, py + 0.04), (px, py - h), (px + 0.04, py + 0.04)], smooth=False)
        _limb(draw, [(0.30, 0.38), (0.20, 0.56), (0.22, 0.74)], [0.048, 0.038, 0.028])
        _limb(draw, [(0.70, 0.38), (0.80, 0.56), (0.78, 0.74)], [0.048, 0.038, 0.028])
        _limb(draw, [(0.40, 0.62), (0.38, 0.76), (0.36, 0.88)], [0.052, 0.040, 0.032])
        _limb(draw, [(0.60, 0.62), (0.62, 0.76), (0.64, 0.88)], [0.052, 0.040, 0.032])


def _draw_ringtrees(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Кольцедрев: корявый ходячий ствол с ветвями-рогами и корнями-ногами
        _poly(draw, [(0.42, 0.28), (0.56, 0.28), (0.60, 0.64), (0.40, 0.64)])
        _limb(draw, [(0.44, 0.28), (0.32, 0.14), (0.24, 0.10)], [0.035, 0.022, 0.012])
        _limb(draw, [(0.54, 0.28), (0.66, 0.14), (0.74, 0.12)], [0.035, 0.022, 0.012])
        _limb(draw, [(0.48, 0.26), (0.46, 0.12), (0.52, 0.08)], [0.028, 0.018, 0.010])
        _limb(draw, [(0.40, 0.40), (0.26, 0.48), (0.18, 0.58)], [0.036, 0.024, 0.014])
        _limb(draw, [(0.60, 0.42), (0.74, 0.50), (0.80, 0.60)], [0.036, 0.024, 0.014])
        _limb(draw, [(0.42, 0.62), (0.34, 0.76), (0.28, 0.88)], [0.044, 0.032, 0.020])
        _limb(draw, [(0.52, 0.62), (0.52, 0.76), (0.50, 0.88)], [0.042, 0.030, 0.018])
        _limb(draw, [(0.58, 0.62), (0.68, 0.76), (0.72, 0.88)], [0.044, 0.032, 0.020])
    else:
        _poly(draw, [(0.40, 0.28), (0.60, 0.28), (0.62, 0.64), (0.38, 0.64)])
        _limb(draw, [(0.42, 0.28), (0.28, 0.14), (0.22, 0.10)], [0.035, 0.022, 0.012])
        _limb(draw, [(0.58, 0.28), (0.72, 0.14), (0.78, 0.10)], [0.035, 0.022, 0.012])
        _limb(draw, [(0.50, 0.26), (0.50, 0.10)], [0.030, 0.014])
        _limb(draw, [(0.38, 0.40), (0.24, 0.50), (0.20, 0.62)], [0.036, 0.024, 0.014])
        _limb(draw, [(0.62, 0.40), (0.76, 0.50), (0.80, 0.62)], [0.036, 0.024, 0.014])
        _limb(draw, [(0.40, 0.62), (0.32, 0.78), (0.28, 0.88)], [0.044, 0.032, 0.020])
        _limb(draw, [(0.60, 0.62), (0.68, 0.78), (0.72, 0.88)], [0.044, 0.032, 0.020])


def _draw_spinners(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Прядильщик: паукообразное с крупным брюшком справа и 6 лапами
        _oval(draw, 0.64, 0.44, 0.16, 0.14, angle_deg=-15)
        _oval(draw, 0.40, 0.48, 0.11, 0.10)
        _limb(draw, [(0.32, 0.52), (0.22, 0.54), (0.18, 0.62)], [0.024, 0.018, 0.010])
        for bx, kx, fx in ((0.36, 0.22, 0.18), (0.44, 0.34, 0.32), (0.54, 0.58, 0.60), (0.66, 0.80, 0.84)):
            _limb(draw, [(bx, 0.52), (kx, 0.44), (fx, 0.86)], [0.028, 0.020, 0.012])
    else:
        _oval(draw, 0.50, 0.42, 0.16, 0.15)
        _oval(draw, 0.50, 0.52, 0.12, 0.10)
        for bx, kx, fx in ((0.38, 0.20, 0.16), (0.42, 0.28, 0.28), (0.58, 0.72, 0.72), (0.62, 0.80, 0.84)):
            _limb(draw, [(bx, 0.52), (kx, 0.42), (fx, 0.86)], [0.028, 0.020, 0.012])


def _draw_frozen(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Мёрзлый: ледяной волк/зверь с косматой гривой из сосулек
        _poly(draw, [(0.28, 0.44), (0.44, 0.34), (0.68, 0.38), (0.76, 0.54), (0.56, 0.58), (0.34, 0.56)])
        _poly(draw, [(0.16, 0.42), (0.26, 0.34), (0.34, 0.40), (0.30, 0.50), (0.18, 0.48)])
        for sx, sy in ((0.34, 0.34), (0.42, 0.31), (0.52, 0.33)):
            _poly(draw, [(sx - 0.03, sy + 0.04), (sx + 0.02, sy - 0.10), (sx + 0.05, sy + 0.04)], smooth=False)
        _limb(draw, [(0.34, 0.54), (0.28, 0.70), (0.24, 0.88)], [0.042, 0.030, 0.022])
        _limb(draw, [(0.42, 0.56), (0.44, 0.72), (0.42, 0.88)], [0.038, 0.028, 0.020])
        _limb(draw, [(0.64, 0.54), (0.72, 0.70), (0.70, 0.88)], [0.044, 0.032, 0.022])
        _limb(draw, [(0.74, 0.44), (0.86, 0.38), (0.90, 0.46)], [0.038, 0.028, 0.016])
    else:
        _poly(draw, [(0.30, 0.36), (0.50, 0.28), (0.70, 0.36), (0.66, 0.58), (0.34, 0.58)])
        _oval(draw, 0.50, 0.38, 0.10, 0.11)
        for sx, sy in ((0.36, 0.30), (0.50, 0.26), (0.64, 0.30)):
            _poly(draw, [(sx - 0.03, sy + 0.04), (sx, sy - 0.10), (sx + 0.03, sy + 0.04)], smooth=False)
        _limb(draw, [(0.36, 0.56), (0.30, 0.72), (0.28, 0.88)], [0.044, 0.032, 0.022])
        _limb(draw, [(0.64, 0.56), (0.70, 0.72), (0.72, 0.88)], [0.044, 0.032, 0.022])


def _draw_mirebrutes(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Болотный громила: тяжеловесный горбатый титан с длинными передними лапами
        _poly(draw, [(0.30, 0.36), (0.52, 0.24), (0.72, 0.34), (0.74, 0.62), (0.52, 0.68), (0.32, 0.60)])
        _oval(draw, 0.30, 0.36, 0.09, 0.09)
        _limb(draw, [(0.34, 0.46), (0.22, 0.64), (0.20, 0.86)], [0.068, 0.056, 0.048])
        _limb(draw, [(0.52, 0.50), (0.44, 0.68), (0.42, 0.86)], [0.064, 0.052, 0.044])
        _limb(draw, [(0.64, 0.60), (0.70, 0.74), (0.70, 0.88)], [0.062, 0.048, 0.038])
    else:
        _poly(draw, [(0.26, 0.34), (0.50, 0.24), (0.74, 0.34), (0.72, 0.64), (0.28, 0.64)])
        _oval(draw, 0.50, 0.32, 0.10, 0.10)
        _limb(draw, [(0.26, 0.40), (0.18, 0.62), (0.20, 0.86)], [0.068, 0.056, 0.048])
        _limb(draw, [(0.74, 0.40), (0.82, 0.62), (0.80, 0.86)], [0.068, 0.056, 0.048])
        _limb(draw, [(0.38, 0.62), (0.36, 0.76), (0.36, 0.88)], [0.062, 0.048, 0.038])
        _limb(draw, [(0.62, 0.62), (0.64, 0.76), (0.64, 0.88)], [0.062, 0.048, 0.038])


def _draw_body_hunters(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Охотник за телами: ловкий силуэт в остроконечном капюшоне с двумя клинками
        _poly(draw, [(0.36, 0.32), (0.56, 0.30), (0.68, 0.58), (0.74, 0.78), (0.52, 0.72), (0.38, 0.64)])
        _poly(draw, [(0.34, 0.28), (0.44, 0.16), (0.54, 0.26), (0.48, 0.36), (0.34, 0.34)])
        _limb(draw, [(0.38, 0.42), (0.24, 0.48), (0.16, 0.42)], [0.034, 0.024, 0.012])
        _limb(draw, [(0.54, 0.42), (0.64, 0.54), (0.58, 0.66)], [0.034, 0.024, 0.012])
        _limb(draw, [(0.42, 0.64), (0.34, 0.76), (0.30, 0.88)], [0.044, 0.032, 0.022])
        _limb(draw, [(0.56, 0.64), (0.62, 0.76), (0.64, 0.88)], [0.044, 0.032, 0.022])
    else:
        _poly(draw, [(0.34, 0.34), (0.66, 0.34), (0.72, 0.64), (0.64, 0.78), (0.36, 0.78), (0.28, 0.64)])
        _poly(draw, [(0.40, 0.30), (0.50, 0.16), (0.60, 0.30), (0.56, 0.38), (0.44, 0.38)])
        _limb(draw, [(0.34, 0.40), (0.22, 0.52), (0.18, 0.64)], [0.034, 0.024, 0.012])
        _limb(draw, [(0.66, 0.40), (0.78, 0.52), (0.82, 0.64)], [0.034, 0.024, 0.012])
        _limb(draw, [(0.42, 0.72), (0.38, 0.82), (0.36, 0.88)], [0.044, 0.032, 0.022])
        _limb(draw, [(0.58, 0.72), (0.62, 0.82), (0.64, 0.88)], [0.044, 0.032, 0.022])


def _draw_void(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Пустота: парящая рогатая фигура со щупальцами снизу
        _poly(draw, [(0.34, 0.32), (0.58, 0.28), (0.64, 0.54), (0.56, 0.68), (0.38, 0.66), (0.30, 0.50)])
        _oval(draw, 0.44, 0.22, 0.08, 0.09)
        _limb(draw, [(0.38, 0.18), (0.32, 0.08)], [0.022, 0.008])
        _limb(draw, [(0.50, 0.18), (0.58, 0.08)], [0.022, 0.008])
        _limb(draw, [(0.36, 0.62), (0.28, 0.76), (0.24, 0.88)], [0.032, 0.020, 0.010])
        _limb(draw, [(0.46, 0.64), (0.44, 0.78), (0.42, 0.88)], [0.034, 0.020, 0.010])
        _limb(draw, [(0.56, 0.64), (0.64, 0.78), (0.68, 0.88)], [0.032, 0.020, 0.010])
        _limb(draw, [(0.34, 0.38), (0.22, 0.46), (0.18, 0.56)], [0.032, 0.022, 0.012])
    else:
        _poly(draw, [(0.32, 0.32), (0.68, 0.32), (0.64, 0.62), (0.54, 0.70), (0.46, 0.70), (0.36, 0.62)])
        _oval(draw, 0.50, 0.22, 0.08, 0.09)
        _limb(draw, [(0.42, 0.18), (0.36, 0.08)], [0.022, 0.008])
        _limb(draw, [(0.58, 0.18), (0.64, 0.08)], [0.022, 0.008])
        for sx, ex in ((0.38, 0.28), (0.46, 0.42), (0.54, 0.58), (0.62, 0.72)):
            _limb(draw, [(sx, 0.64), ((sx + ex) / 2, 0.78), (ex, 0.88)], [0.030, 0.018, 0.009])


def _draw_herald(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Вестник: крылатое парящее существо с длинными перьевыми крыльями и хвостом
        _oval(draw, 0.46, 0.46, 0.09, 0.18, angle_deg=10)
        _oval(draw, 0.42, 0.24, 0.07, 0.08)
        _poly(draw, [(0.50, 0.36), (0.76, 0.16), (0.86, 0.28), (0.74, 0.48), (0.54, 0.54)])
        _poly(draw, [(0.40, 0.38), (0.22, 0.24), (0.18, 0.38), (0.32, 0.50)])
        _limb(draw, [(0.46, 0.62), (0.42, 0.76), (0.38, 0.88)], [0.036, 0.022, 0.010])
        _limb(draw, [(0.50, 0.62), (0.56, 0.76), (0.60, 0.88)], [0.034, 0.020, 0.010])
    else:
        _oval(draw, 0.50, 0.46, 0.10, 0.18)
        _oval(draw, 0.50, 0.24, 0.07, 0.08)
        _poly(draw, [(0.42, 0.36), (0.16, 0.18), (0.14, 0.34), (0.28, 0.50), (0.42, 0.52)])
        _poly(draw, [(0.58, 0.36), (0.84, 0.18), (0.86, 0.34), (0.72, 0.50), (0.58, 0.52)])
        _limb(draw, [(0.46, 0.62), (0.42, 0.76), (0.40, 0.88)], [0.034, 0.020, 0.010])
        _limb(draw, [(0.54, 0.62), (0.58, 0.76), (0.60, 0.88)], [0.034, 0.020, 0.010])


def _draw_chest(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Сундук-мимик: приоткрытая крышка-гребень, массивное тело, 4 лапы
        _poly(draw, [(0.26, 0.44), (0.68, 0.42), (0.74, 0.64), (0.30, 0.66)])
        _poly(draw, [(0.22, 0.34), (0.54, 0.24), (0.70, 0.38), (0.64, 0.44), (0.28, 0.40)])
        _limb(draw, [(0.34, 0.64), (0.26, 0.76), (0.24, 0.88)], [0.044, 0.032, 0.024])
        _limb(draw, [(0.46, 0.64), (0.42, 0.76), (0.40, 0.88)], [0.044, 0.032, 0.024])
        _limb(draw, [(0.62, 0.64), (0.68, 0.76), (0.70, 0.88)], [0.044, 0.032, 0.024])
        _limb(draw, [(0.70, 0.56), (0.80, 0.70), (0.82, 0.84)], [0.038, 0.028, 0.020])
    else:
        _poly(draw, [(0.28, 0.42), (0.72, 0.42), (0.70, 0.66), (0.30, 0.66)])
        _poly(draw, [(0.28, 0.32), (0.50, 0.24), (0.72, 0.32), (0.70, 0.40), (0.30, 0.40)])
        for sx, ex in ((0.34, 0.26), (0.44, 0.40), (0.56, 0.60), (0.66, 0.74)):
            _limb(draw, [(sx, 0.64), ((sx + ex) / 2, 0.76), (ex, 0.88)], [0.042, 0.030, 0.022])


def _draw_default(draw: ImageDraw.ImageDraw, front: bool) -> None:
    if not front:
        # Запасной зверь по умолчанию: узнаваемый настороженный силуэт с рогами, лапами и хвостом
        _oval(draw, 0.50, 0.48, 0.14, 0.16, angle_deg=15)
        _oval(draw, 0.36, 0.28, 0.085, 0.085)
        _limb(draw, [(0.38, 0.22), (0.44, 0.12), (0.50, 0.14)], [0.022, 0.014, 0.008])
        _limb(draw, [(0.38, 0.44), (0.24, 0.54), (0.20, 0.64)], [0.038, 0.028, 0.018])
        _limb(draw, [(0.54, 0.44), (0.64, 0.54), (0.60, 0.66)], [0.036, 0.026, 0.018])
        _limb(draw, [(0.44, 0.62), (0.38, 0.76), (0.36, 0.88)], [0.048, 0.034, 0.024])
        _limb(draw, [(0.56, 0.62), (0.62, 0.76), (0.64, 0.88)], [0.048, 0.034, 0.024])
        _limb(draw, [(0.62, 0.58), (0.76, 0.62), (0.84, 0.52)], [0.028, 0.018, 0.010])
    else:
        _oval(draw, 0.50, 0.48, 0.16, 0.16)
        _oval(draw, 0.50, 0.26, 0.085, 0.085)
        _limb(draw, [(0.44, 0.20), (0.38, 0.10)], [0.022, 0.008])
        _limb(draw, [(0.56, 0.20), (0.62, 0.10)], [0.022, 0.008])
        _limb(draw, [(0.34, 0.42), (0.22, 0.56), (0.24, 0.68)], [0.038, 0.028, 0.018])
        _limb(draw, [(0.66, 0.42), (0.78, 0.56), (0.76, 0.68)], [0.038, 0.028, 0.018])
        _limb(draw, [(0.42, 0.62), (0.38, 0.76), (0.36, 0.88)], [0.048, 0.034, 0.024])
        _limb(draw, [(0.58, 0.62), (0.62, 0.76), (0.64, 0.88)], [0.048, 0.034, 0.024])


RACE_PAINTERS: dict[str, Callable[[ImageDraw.ImageDraw, bool], None]] = {
    "scree": _draw_scree,
    "river_shells": _draw_river_shells,
    "ratfolk": _draw_ratfolk,
    "emptied": _draw_emptied,
    "nameless": _draw_nameless,
    "salt_idols": _draw_salt_idols,
    "ringtrees": _draw_ringtrees,
    "spinners": _draw_spinners,
    "frozen": _draw_frozen,
    "mirebrutes": _draw_mirebrutes,
    "body_hunters": _draw_body_hunters,
    "void": _draw_void,
    "herald": _draw_herald,
    "chest": _draw_chest,
    "default": _draw_default,
}


def render_race_silhouette(race: str, *, front: bool = False) -> Image.Image:
    """Рисует средне-серый живой силуэт расы на прозрачном рабочем холсте 1024×1024."""
    painter = RACE_PAINTERS.get(race, _draw_default)
    mask = Image.new("L", (WORK_SIZE, WORK_SIZE), 0)
    draw = ImageDraw.Draw(mask)
    painter(draw, front)
    rgba = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (*SILHOUETTE_RGB, 0))
    rgba.putalpha(mask)
    return rgba


def _encode_set_within_budget(
    views: dict[str, Image.Image],
    bytes_budget: int,
) -> dict[str, bytes]:
    """Подбирает quality по §2, чтобы 3 ракурса уложились в бюджет байтов."""
    chosen: dict[str, bytes] = {}
    for q in range(
        tail_art_common.SPRITE_QUALITY_START,
        tail_art_common.SPRITE_QUALITY_MIN - 1,
        -tail_art_common.SPRITE_QUALITY_STEP,
    ):
        q_other = max(
            tail_art_common.SPRITE_OTHER_VIEW_QUALITY_MIN,
            q - tail_art_common.SPRITE_OTHER_VIEW_QUALITY_DELTA,
        )
        encoded = {
            "battle_left": tail_art_sprite.encode_webp_bytes(views["battle_left"], quality=q),
            "color_030": tail_art_sprite.encode_webp_bytes(views["color_030"], quality=q_other),
            "color_000": tail_art_sprite.encode_webp_bytes(views["color_000"], quality=q_other),
        }
        chosen = encoded
        if sum(len(v) for v in encoded.values()) <= bytes_budget:
            break
    return chosen


def build(out: Path) -> list[str]:
    """Генерирует 135 запасных спрайтов (15 рас × 3 холста × 3 ракурса)."""
    out_dir = Path(out)
    races = _common.load_enemy_races()
    produced: list[str] = []

    for race in races:
        battle_raw = render_race_silhouette(race, front=False)
        front_raw = render_race_silhouette(race, front=True)
        battle_crop, _ = tail_art_sprite.clean_and_crop_alpha(battle_raw)
        front_crop, _ = tail_art_sprite.clean_and_crop_alpha(front_raw)

        for canvas, size_class in CANVAS_SPECS:
            spec = tail_art_common.SIZE_CLASSES[size_class]
            baseline = tail_art_common.baseline_px(canvas)
            target_h = round(spec["figure_fraction"] * canvas)

            battle_placed, battle_info = tail_art_sprite.place_figure_on_canvas(
                battle_crop,
                canvas=canvas,
                target_height=target_h,
                baseline=baseline,
            )
            front_placed, _ = tail_art_sprite.place_figure_on_canvas(
                front_crop,
                canvas=canvas,
                target_height=battle_info["height"],
                baseline=baseline,
            )
            views = {
                "battle_left": battle_placed,
                "color_030": battle_placed.transpose(Image.Transpose.FLIP_LEFT_RIGHT),
                "color_000": front_placed,
            }
            encoded = _encode_set_within_budget(views, int(spec["bytes_budget"]))
            for view_name in tail_art_common.SPRITE_VIEWS:
                rel = f"{race}/{canvas}/{view_name}.webp"
                dst = out_dir / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                dst.write_bytes(encoded[view_name])
                produced.append(rel)

    return produced


if __name__ == "__main__":
    target = tail_art_common.GAME_ASSETS / OUTPUT_DIR
    files = build(target)
    print(f"Generated {len(files)} fallback sprites in {target}")
