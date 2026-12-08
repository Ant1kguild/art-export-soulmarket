"""Запасной силуэт Зубчатой раковины из маски принятого концепта (работа 23 S06).

Применяется, только если 2D-спрайт из концепта не принят арт-директором (работа 24).
Тот же вход, что у игрового спрайта: concept.png (3/4), triposg-input.png (фронт
из листа ракурсов) и средняя ячейка turnaround.png, отражённая по горизонтали
(battle_left). Маска выделяется тем же алгоритмом, что в
assets/models/jagged-shell/make_sprites_2d.py (фон #DEDDDA, заполнение внутренних
пустот, крупнейшая компонента), заливается цветом силуэта #1B3036 и собирается на
холст 512x512 в одном масштабе с общей базовой линией y=480.

Запуск через tools/assets.py: файлы пишутся в game/assets/fallback/jagged-shell/.
Детерминировано: без сети и случайных чисел.
"""
from __future__ import annotations

from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

OUTPUT_DIR = "fallback/jagged-shell"

ROOT = Path(__file__).resolve().parents[3]
MODEL = ROOT / "assets/models/jagged-shell"
BG = np.array([222, 221, 218], dtype=float)  # #DEDDDA
SIL = (27, 48, 54)  # #1B3036

CANVAS = 512
FIG_H = 448
MAX_W = 464
BASE_Y = 480
T_MASK = 16


def _flood_exterior(inv: np.ndarray) -> np.ndarray:
    h, w = inv.shape
    seen = np.zeros_like(inv)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if inv[y, x] and not seen[y, x]:
                seen[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if inv[y, x] and not seen[y, x]:
                seen[y, x] = True
                q.append((y, x))
    while q:
        y, x = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and inv[ny, nx] and not seen[ny, nx]:
                seen[ny, nx] = True
                q.append((ny, nx))
    return seen


def _largest_component(mask: np.ndarray) -> np.ndarray:
    h, w = mask.shape
    seen = np.zeros_like(mask)
    best: list[tuple[int, int]] = []
    ys, xs = np.where(mask)
    for y0, x0 in zip(ys.tolist(), xs.tolist()):
        if seen[y0, x0]:
            continue
        comp: list[tuple[int, int]] = []
        q = deque([(y0, x0)])
        seen[y0, x0] = True
        while q:
            y, x = q.popleft()
            comp.append((y, x))
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((ny, nx))
        if len(comp) > len(best):
            best = comp
    out = np.zeros_like(mask)
    for y, x in best:
        out[y, x] = True
    return out


def _mask(rgb: np.ndarray) -> np.ndarray:
    diff = np.abs(rgb.astype(float) - BG).sum(axis=2)
    mask = diff > T_MASK
    exterior = _flood_exterior(~mask)
    filled = _largest_component(mask | (~mask & ~exterior))
    ys, xs = np.where(filled)
    y0, y1, x0, x1 = ys.min(), ys.max(), xs.min(), xs.max()
    pad = 2
    y0, y1 = max(0, y0 - pad), min(mask.shape[0] - 1, y1 + pad)
    x0, x1 = max(0, x0 - pad), min(mask.shape[1] - 1, x1 + pad)
    return filled[y0 : y1 + 1, x0 : x1 + 1]


def _compose(mask: np.ndarray, scale: float) -> Image.Image:
    img = Image.fromarray((mask * 255).astype(np.uint8), "L")
    img = img.filter(ImageFilter.GaussianBlur(0.8))
    w, h = img.size
    size = (max(1, round(w * scale)), max(1, round(h * scale)))
    img = img.resize(size, Image.LANCZOS)
    a = np.asarray(img).astype(float) / 255.0
    rgba = np.zeros((size[1], size[0], 4), dtype=np.uint8)
    rgba[..., 0], rgba[..., 1], rgba[..., 2] = SIL
    rgba[..., 3] = (a * 255).round().astype(np.uint8)
    sprite = Image.fromarray(rgba, "RGBA")
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    canvas.paste(sprite, ((CANVAS - size[0]) // 2, BASE_Y - size[1]), sprite)
    return canvas


def _sources() -> dict[str, np.ndarray]:
    out = {
        "color_000": np.asarray(Image.open(MODEL / "triposg-input.png").convert("RGB")),
        "color_030": np.asarray(Image.open(MODEL / "concept.png").convert("RGB")),
    }
    ta = np.asarray(Image.open(MODEL / "turnaround.png").convert("RGB"))
    side = Image.fromarray(ta[:, 724:1448]).transpose(Image.FLIP_LEFT_RIGHT)
    out["battle_left"] = np.asarray(side)
    return out


def build(out: Path) -> list[str]:
    masks = {view: _mask(rgb) for view, rgb in _sources().items()}
    scale = min(min(FIG_H / m.shape[0], MAX_W / m.shape[1]) for m in masks.values())
    names = []
    for view in ("color_000", "color_030", "battle_left"):
        name = f"{view}.webp"
        _compose(masks[view], scale).save(Path(out) / name, "WEBP", lossless=True, quality=100, method=6)
        names.append(name)
    return names
