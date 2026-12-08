"""Генератор запасных трёхслойных фонов для 8 зон (зоны 4–11, S06b работа 7).

Выпускает 24 WebP-слоя (far, mid, near размером 1080×1920) и atlas.json
для каждой из 8 зон в каталог game/assets/backgrounds/fallback/<catalog>/.
Детерминировано: без сети и случайных чисел.
"""
from __future__ import annotations

import hashlib
import json
import math
import sys
from pathlib import Path
from typing import Any

import numpy as np
from PIL import Image, ImageDraw

SRC_DIR = Path(__file__).resolve().parent
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

import _common  # noqa: E402
import tail_art_common  # noqa: E402
import tail_art_sprite  # noqa: E402

OUTPUT_DIR = "backgrounds/fallback"

LAYER_SPECS: tuple[tuple[str, float, str], ...] = (
    ("far", 0.10, "opaque"),
    ("mid", 0.35, "cutout"),
    ("near", 0.70, "peripheral"),
)


def _hex_to_rgb(hex_str: str) -> tuple[int, int, int]:
    cleaned = hex_str.strip().lstrip("#")
    return (int(cleaned[0:2], 16), int(cleaned[2:4], 16), int(cleaned[4:6], 16))


def _mix(c1: tuple[int, int, int], c2: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    t = max(0.0, min(1.0, t))
    return (
        round(c1[0] + (c2[0] - c1[0]) * t),
        round(c1[1] + (c2[1] - c1[1]) * t),
        round(c1[2] + (c2[2] - c1[2]) * t),
    )


def _desaturate(rgb: tuple[int, int, int], amount: float) -> tuple[int, int, int]:
    lum = round(0.299 * rgb[0] + 0.587 * rgb[1] + 0.114 * rgb[2])
    return _mix(rgb, (lum, lum, lum), amount)


def _vertical_gradient(
    width: int,
    height: int,
    stops: list[tuple[float, tuple[int, int, int]]],
) -> Image.Image:
    """Строит вертикальный градиент 1080×1920 по опорным точкам y in [0, 1]."""
    ys = np.linspace(0.0, 1.0, height, dtype=np.float32)
    r = np.zeros(height, dtype=np.float32)
    g = np.zeros(height, dtype=np.float32)
    b = np.zeros(height, dtype=np.float32)
    for i in range(len(stops) - 1):
        y0, c0 = stops[i]
        y1, c1 = stops[i + 1]
        mask = (ys >= y0) & (ys <= y1 if i == len(stops) - 2 else ys < y1)
        span = max(1e-6, y1 - y0)
        t = np.clip((ys[mask] - y0) / span, 0.0, 1.0)
        r[mask] = c0[0] + (c1[0] - c0[0]) * t
        g[mask] = c0[1] + (c1[1] - c0[1]) * t
        b[mask] = c0[2] + (c1[2] - c0[2]) * t
    col = np.stack([r, g, b], axis=-1).clip(0, 255).astype(np.uint8)
    arr = np.broadcast_to(col[:, None, :], (height, width, 3)).copy()
    return Image.fromarray(arr, mode="RGB")


def _ridge_points(
    width: int,
    base_y: float,
    amp: float,
    freq1: float,
    freq2: float,
    phase: float,
    height: int,
    bottom_y: int | None = None,
) -> list[tuple[float, float]]:
    pts: list[tuple[float, float]] = []
    steps = 48
    for i in range(steps + 1):
        u = i / steps
        x = u * width
        y = base_y + amp * (
            0.65 * math.sin(u * math.pi * freq1 + phase)
            + 0.35 * math.cos(u * math.pi * freq2 + phase * 1.7)
        )
        pts.append((x, y))
    end_y = bottom_y if bottom_y is not None else height
    pts.append((float(width), float(end_y)))
    pts.append((0.0, float(end_y)))
    return pts


def _zone_colors(zone: dict[str, Any]) -> dict[str, tuple[int, int, int]]:
    palette = zone.get("palette", {})
    base = [_hex_to_rgb(c) for c in palette.get("base", [])]
    accent = _hex_to_rgb(palette.get("accent", "#888888"))
    primary = base[0] if len(base) >= 1 else (90, 92, 90)
    secondary = base[1] if len(base) >= 2 else _mix(primary, (180, 180, 175), 0.4)
    tertiary = base[2] if len(base) >= 3 else accent
    return {
        "primary": primary,
        "secondary": secondary,
        "tertiary": tertiary,
        "accent": accent,
    }


def _render_void_edge(width: int, height: int, colors: dict[str, tuple[int, int, int]]) -> dict[str, Image.Image]:
    """Особая зона 11 (void_edge): #0D0D12 и тонкие контуры #E8E4FF вне боевой зоны."""
    bg = colors["primary"]
    line = colors["accent"]

    far = Image.new("RGB", (width, height), bg)
    draw_far = ImageDraw.Draw(far)
    # Дальний горизонт и верхняя дуга вне боевой зоны (y 30-80% чиста от линий).
    horizon_y = round(height * 0.27)
    draw_far.line([(0, horizon_y), (width, horizon_y)], fill=_mix(bg, line, 0.35), width=2)
    draw_far.arc(
        [-round(width * 0.2), round(height * 0.04), round(width * 1.2), round(height * 0.28)],
        start=190,
        end=350,
        fill=_mix(bg, line, 0.45),
        width=2,
    )

    mid = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw_mid = ImageDraw.Draw(mid)
    ground_y = round(height * 0.82)
    draw_mid.rectangle([0, ground_y, width, height], fill=(*bg, 255))
    draw_mid.line([(0, ground_y), (width, ground_y)], fill=(*line, 180), width=3)
    draw_mid.line(
        [(0, round(height * 0.88)), (round(width * 0.35), round(height * 0.84)), (width, round(height * 0.90))],
        fill=(*line, 120),
        width=2,
    )

    near = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw_near = ImageDraw.Draw(near)
    # Контурные осколки строго по краям (x < 8% или x > 92%) и снизу (y > 83%).
    # Контур толщиной 2 px рисуется целочисленно: PIL.polygon(width=2) считает края
    # во float и на Linux x86_64 даёт два другие пикселя (S06b, жалоба 05.12).
    def _shard(points: list[tuple[int, int]]) -> None:
        draw_near.polygon(points, fill=(*bg, 220))
        for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
            draw_near.polygon([(x + dx, y + dy) for x, y in points], outline=(*line, 190))

    _shard([(0, round(height * 0.18)), (round(width * 0.07), round(height * 0.25)), (0, round(height * 0.55))])
    _shard([(width, round(height * 0.20)), (round(width * 0.93), round(height * 0.28)), (width, round(height * 0.58))])
    draw_near.rectangle([0, round(height * 0.86), width, height], fill=(*bg, 255))
    draw_near.line([(0, round(height * 0.86)), (width, round(height * 0.86))], fill=(*line, 210), width=2)

    return {"far": far, "mid": mid, "near": near}


def render_zone_layers(zone: dict[str, Any]) -> dict[str, Image.Image]:
    """Рисует 3 простых слоя фона (far, mid, near) размером 1080×1920 по палитре зоны."""
    width, height = tail_art_common.BACKGROUND_SIZE
    zone_id = str(zone.get("id", ""))
    colors = _zone_colors(zone)

    if zone_id == "void_edge":
        return _render_void_edge(width, height, colors)

    primary = colors["primary"]
    secondary = colors["secondary"]
    tertiary = colors["tertiary"]
    accent = colors["accent"]

    # Спокойная палитра сдержанной насыщенности для открытой боевой зоны (B5).
    sky_top = _desaturate(_mix(primary, secondary, 0.35), 0.35)
    sky_mid = _desaturate(_mix(secondary, tertiary, 0.30), 0.30)
    horizon_tone = _mix(sky_mid, primary, 0.35)
    ground_tone = _desaturate(_mix(primary, secondary, 0.22), 0.25)
    ground_dark = _mix(primary, (18, 20, 22), 0.38)
    accent_soft = _mix(ground_tone, accent, 0.55)

    # Слой 1: far — непрозрачное небо и дальние гряды (горизонт ~0.36).
    far = _vertical_gradient(
        width,
        height,
        [
            (0.0, sky_top),
            (0.36, sky_mid),
            (0.55, horizon_tone),
            (1.0, ground_tone),
        ],
    )
    draw_far = ImageDraw.Draw(far)
    zone_seed = int.from_bytes(hashlib.sha256(zone_id.encode("utf-8")).digest()[:4], "big")
    phase = (zone_seed % 628) / 100.0

    far_ridge = _ridge_points(
        width,
        base_y=height * 0.33,
        amp=height * 0.045,
        freq1=2.0 + (zone_seed % 3),
        freq2=5.0,
        phase=phase,
        height=height,
    )
    draw_far.polygon(far_ridge, fill=_mix(sky_mid, ground_dark, 0.42))

    distant_ridge = _ridge_points(
        width,
        base_y=height * 0.39,
        amp=height * 0.032,
        freq1=3.0,
        freq2=7.0,
        phase=phase + 1.1,
        height=height,
    )
    draw_far.polygon(distant_ridge, fill=_mix(horizon_tone, ground_tone, 0.65))

    # Для пещерных/лесных зон добавляем мягкий верхний свод в самой верхней части (y < 0.22).
    if zone_id in ("lower_veins", "ringwood", "hollow_eye_ridge"):
        canopy = _ridge_points(
            width,
            base_y=height * 0.14,
            amp=height * 0.04,
            freq1=2.5,
            freq2=6.0,
            phase=phase + 0.4,
            height=height,
            bottom_y=0,
        )
        draw_far.polygon(canopy, fill=_mix(ground_dark, sky_top, 0.25))

    # Слой 2: mid — земля с ровной открытой боевой зоной и простыми массами по бокам/низу.
    mid = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw_mid = ImageDraw.Draw(mid)
    mid_ridge = _ridge_points(
        width,
        base_y=height * 0.44,
        amp=height * 0.020,
        freq1=2.0,
        freq2=4.0,
        phase=phase + 2.3,
        height=height,
    )
    draw_mid.polygon(mid_ridge, fill=(*ground_tone, 255))

    # Мягкая дорожка/плато в боевой зоне, без резких границ.
    draw_mid.polygon(
        [
            (round(width * 0.16), round(height * 0.46)),
            (round(width * 0.84), round(height * 0.46)),
            (round(width * 0.94), round(height * 0.84)),
            (round(width * 0.06), round(height * 0.84)),
        ],
        fill=(*_mix(ground_tone, secondary, 0.25), 255),
    )

    # Небольшие акцентные камни/детали только за пределами центральной области или у низа.
    draw_mid.polygon(
        [
            (0, round(height * 0.68)),
            (round(width * 0.08), round(height * 0.72)),
            (round(width * 0.12), round(height * 0.84)),
            (0, round(height * 0.88)),
        ],
        fill=(*accent_soft, 255),
    )
    draw_mid.polygon(
        [
            (width, round(height * 0.66)),
            (round(width * 0.91), round(height * 0.71)),
            (round(width * 0.88), round(height * 0.84)),
            (width, round(height * 0.89)),
        ],
        fill=(*accent_soft, 255),
    )

    # Слой 3: near — периферийное обрамление (в боевой зоне x 10-90%, y 30-80% альфа строго 0).
    near = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw_near = ImageDraw.Draw(near)
    # Нижняя полоса переднего плана (y >= 0.83).
    near_floor = _ridge_points(
        width,
        base_y=height * 0.84,
        amp=height * 0.015,
        freq1=3.0,
        freq2=5.0,
        phase=phase + 0.7,
        height=height,
    )
    draw_near.polygon(near_floor, fill=(*ground_dark, 255))

    # Левый и правый периферийные силуэты (x < 0.085 и x > 0.915 — вне x 10-90%).
    draw_near.polygon(
        [
            (0, round(height * 0.10)),
            (round(width * 0.075), round(height * 0.22)),
            (round(width * 0.065), round(height * 0.62)),
            (round(width * 0.085), round(height * 0.86)),
            (0, round(height * 0.90)),
        ],
        fill=(*_mix(ground_dark, accent, 0.20), 255),
    )
    draw_near.polygon(
        [
            (width, round(height * 0.12)),
            (round(width * 0.925), round(height * 0.24)),
            (round(width * 0.935), round(height * 0.64)),
            (round(width * 0.915), round(height * 0.86)),
            (width, round(height * 0.90)),
        ],
        fill=(*_mix(ground_dark, accent, 0.20), 255),
    )

    # Гарантируем 100% прозрачность боевой зоны (x 10-90%, y 30-80%) на слое near (B3).
    near_arr = np.array(near)
    x0 = math.ceil(width * 0.10)
    x1 = math.floor(width * 0.90)
    y0 = math.ceil(height * 0.30)
    y1 = math.floor(height * 0.80)
    near_arr[y0:y1, x0:x1, 3] = 0
    near = Image.fromarray(near_arr, mode="RGBA")

    return {"far": far, "mid": mid, "near": near}


def _encode_zone_layers(layers: dict[str, Image.Image]) -> tuple[dict[str, bytes], int]:
    """Сжимает 3 слоя фона с quality 85..80 в рамках бюджета 300 000 байт."""
    chosen_bytes: dict[str, bytes] = {}
    chosen_q = tail_art_common.BACKGROUND_WEBP_QUALITY_MAX
    for q in range(tail_art_common.BACKGROUND_WEBP_QUALITY_MAX, tail_art_common.BACKGROUND_WEBP_QUALITY_MIN - 1, -1):
        encoded = {
            name: tail_art_sprite.encode_webp_bytes(
                img,
                quality=q,
                method=tail_art_common.WEBP_METHOD,
                alpha_quality=tail_art_common.WEBP_ALPHA_QUALITY,
                exact=tail_art_common.WEBP_EXACT,
            )
            for name, img in layers.items()
        }
        chosen_bytes = encoded
        chosen_q = q
        if sum(len(b) for b in encoded.values()) <= tail_art_common.BACKGROUND_BUDGET_BYTES:
            break
    return chosen_bytes, chosen_q


def _build_atlas(
    zone: dict[str, Any],
    encoded: dict[str, bytes],
    quality: int,
) -> dict[str, Any]:
    zone_id = str(zone["id"])
    catalog = str(zone["catalog"])
    width, height = tail_art_common.BACKGROUND_SIZE

    bg_layers: list[dict[str, Any]] = []
    layers_map: dict[str, dict[str, Any]] = {}
    pages: list[dict[str, Any]] = []
    sprites: dict[str, dict[str, Any]] = {}
    total_bytes = 0

    for order, (name, parallax, alpha_mode) in enumerate(LAYER_SPECS):
        payload = encoded[name]
        size_bytes = len(payload)
        total_bytes += size_bytes
        digest = hashlib.sha256(payload).hexdigest()
        rel_file = f"backgrounds/fallback/{catalog}/{name}.webp"
        res_path = f"res://assets/{rel_file}"

        entry = {
            "id": name,
            "name": name,
            "order": order,
            "file": rel_file,
            "texture": f"{name}.webp",
            "res_path": res_path,
            "parallax": parallax,
            "speed": parallax,
            "opacity": 1.0,
            "alpha": alpha_mode,
            "width": width,
            "height": height,
            "size": [width, height],
            "region": {"x": 0, "y": 0, "w": width, "h": height},
            "rect": [0, 0, width, height],
            "bytes": size_bytes,
            "sha256": digest,
        }
        bg_layers.append(entry)
        layers_map[name] = entry
        pages.append(
            {
                "page": f"{name}.webp",
                "file": rel_file,
                "res_path": res_path,
                "layer": name,
                "width": width,
                "height": height,
                "size": [width, height],
                "bytes": size_bytes,
                "sha256": digest,
            }
        )
        sprites[rel_file] = {
            "page": f"{name}.webp",
            "file": rel_file,
            "res_path": res_path,
            "layer": name,
            "parallax": parallax,
            "opacity": 1.0,
            "x": 0,
            "y": 0,
            "w": width,
            "h": height,
            "rect": [0, 0, width, height],
            "size": [width, height],
        }

    return {
        "id": zone_id,
        "zone_id": zone_id,
        "catalog": catalog,
        "kind": "zone_background_atlas",
        "format": "WEBP",
        "quality": quality,
        "size": [width, height],
        "width": width,
        "height": height,
        "bg_layers": bg_layers,
        "layers": layers_map,
        "pages": pages,
        "sprites": sprites,
        "budget": {
            "textures_bytes": total_bytes,
            "bg_budget_limit_bytes": tail_art_common.BACKGROUND_BUDGET_BYTES,
            "zone_budget_limit_bytes": tail_art_common.ZONE_BUDGET_BYTES,
        },
    }


def build(out: Path) -> list[str]:
    """Генерирует 24 слоя фонов для 8 зон (4–11) и atlas.json для каждой зоны."""
    out_dir = Path(out)
    zones = _common.load_fallback_zones()
    produced: list[str] = []

    for zone in zones:
        catalog = str(zone["catalog"])
        layers = render_zone_layers(zone)
        encoded, quality = _encode_zone_layers(layers)

        zone_dir = out_dir / catalog
        zone_dir.mkdir(parents=True, exist_ok=True)
        for name, _, _ in LAYER_SPECS:
            rel = f"{catalog}/{name}.webp"
            (out_dir / rel).write_bytes(encoded[name])
            produced.append(rel)

        atlas = _build_atlas(zone, encoded, quality)
        atlas_rel = f"{catalog}/atlas.json"
        (out_dir / atlas_rel).write_text(
            json.dumps(atlas, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        produced.append(atlas_rel)

    return produced


if __name__ == "__main__":
    target = tail_art_common.GAME_ASSETS / OUTPUT_DIR
    files = build(target)
    print(f"Generated {len(files)} fallback background files in {target}")
