"""Deterministic generator for S06-10 core combat FX assets.

Produces:
- Godot 4.7 GL Compatibility shader (`core_fx.gdshader` + `.uid`)
- `mark_hit` (8 frames 128x128 WebP + 4x2 atlas), baked `#F2E8A0` (`accent.mark`)
- `critical_hit` (10 frames 128x128 WebP + 5x2 atlas), baked `#E5463C` (`state.danger`)
- `enemy_death` (12 frames 128x128 WebP + 4x3 atlas), base silhouette fracture into
  neutral stone-bone essence (`#EEE5C9`, `#B8B2A3`), zero blood (GDD 13 A-8) and zero
  hardcoded reward particles
- `enemy_death_gold` (12 frames 128x128 WebP + 4x3 atlas), optional reward layer of
  rising faceted gold motes (`#E0A53A`, `accent.gold`) toggled on confirmed gold reward
- `enemy_death_soul` (12 frames 128x128 WebP + 4x3 atlas), optional reward layer of
  rising soul essence wisps (`#CFE7FF`, `accent.soul`) toggled on confirmed soul reward
- `fx_manifest.json` with frame layouts, durations, reward layer bindings, baked HEX
  palette and budgets.

Invoked automatically by `tools/assets.py build` / `tools/assets.py check` via `build(out)`.
Running this script directly also refreshes source PNG sheets, review comparison
sheets, and `assets/src/fx/provenance.json` (deterministic generator outputs only;
Godot GPU verification evidence is stored separately in `review/godot_fx_verification.json`).
"""

from __future__ import annotations

import hashlib
import json
import math
import random
import shutil
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

SRC_DIR = Path(__file__).resolve().parent
SHADER_NAME = "core_fx.gdshader"
SHADER_UID_NAME = "core_fx.gdshader.uid"
MANIFEST_NAME = "fx_manifest.json"

FRAME_SIZE = 128
SUPERSAMPLE = 2
WORK_SIZE = FRAME_SIZE * SUPERSAMPLE
SEED = 610

# Deterministic lossless WebP preserving exact baked RGBA values (no chroma shift).
WEBP_OPTIONS = {
    "format": "WEBP",
    "lossless": True,
    "exact": True,
    "method": 6,
}

# Palette strictly from GDD 13 §2.2 / §2.3 and docs/art/bible.md.
HEX_PALETTE = {
    "mark_core": "#F2E8A0",     # accent.mark
    "mark_mid": "#D9C676",      # warm ochre shade
    "mark_ochre": "#B7863F",    # Dry Ford ochre accent
    "crit_core": "#E5463C",     # state.danger
    "crit_deep": "#A82620",     # deep crimson bevel
    "crit_rust": "#C2552B",     # state.warning rust
    "soul_core": "#CFE7FF",     # accent.soul
    "soul_soft": "#92BDE6",     # cool soul trail
    "gold_core": "#E0A53A",     # accent.gold
    "gold_light": "#EBD69D",    # bible gold rim
    "bone_light": "#EEE5C9",    # text.primary / neutral essence core
    "clay_light": "#DED1AD",    # text.secondary / neutral essence mist
    "essence_ash": "#B8B2A3",   # GDD 13 §2.7 Neutral ash dust
    "surface_0": "#142329",     # surface.0 dark contour
    "surface_1": "#263B42",     # surface.1 slate shadow
    "surface_2": "#40575A",     # surface.2 stone mass
    "slate_edge": "#718783",    # bible wet slate highlight
}


def _hex_to_rgb(value: str) -> tuple[int, int, int]:
    value = value.lstrip("#")
    return (int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16))


RGB = {name: _hex_to_rgb(code) for name, code in HEX_PALETTE.items()}


def _clamp01(value: float) -> float:
    return max(0.0, min(1.0, value))


def _ease_out_cubic(t: float) -> float:
    t = _clamp01(t)
    return 1.0 - (1.0 - t) ** 3


def _ease_in_quad(t: float) -> float:
    t = _clamp01(t)
    return t * t


def _new_canvas() -> np.ndarray:
    """Straight-alpha float32 RGBA canvas (H, W, 4) in [0, 1]."""
    return np.zeros((WORK_SIZE, WORK_SIZE, 4), dtype=np.float32)


def _alpha_over(dst: np.ndarray, src: np.ndarray) -> np.ndarray:
    """Porter-Duff straight-alpha compositing without dark fringes."""
    sa = src[..., 3:4]
    da = dst[..., 3:4]
    out_a = sa + da * (1.0 - sa)
    safe_a = np.where(out_a > 1e-6, out_a, 1.0)
    out_rgb = (src[..., :3] * sa + dst[..., :3] * da * (1.0 - sa)) / safe_a
    out_rgb = np.where(out_a > 1e-6, out_rgb, 0.0)
    return np.concatenate([np.clip(out_rgb, 0.0, 1.0), np.clip(out_a, 0.0, 1.0)], axis=-1)


def _stamp_pil_layer(canvas: np.ndarray, img: Image.Image, opacity: float = 1.0) -> np.ndarray:
    arr = np.asarray(img.convert("RGBA"), dtype=np.float32) / 255.0
    if opacity < 1.0:
        arr[..., 3] *= _clamp01(opacity)
    return _alpha_over(canvas, arr)


def _add_radial_glow(
    canvas: np.ndarray,
    cx: float,
    cy: float,
    radius: float,
    color: tuple[int, int, int],
    peak_alpha: float,
    power: float = 1.8,
) -> np.ndarray:
    """Soft radial halo painted in straight alpha (preserves exact hue)."""
    if radius <= 0.5 or peak_alpha <= 0.001:
        return canvas
    yy, xx = np.mgrid[0:WORK_SIZE, 0:WORK_SIZE]
    dist = np.hypot(xx - cx, yy - cy)
    norm = np.clip(1.0 - dist / radius, 0.0, 1.0)
    alpha = (norm ** power) * _clamp01(peak_alpha)
    layer = np.zeros_like(canvas)
    layer[..., 0] = color[0] / 255.0
    layer[..., 1] = color[1] / 255.0
    layer[..., 2] = color[2] / 255.0
    layer[..., 3] = alpha
    return _alpha_over(canvas, layer)


def _add_ring_sdf(
    canvas: np.ndarray,
    cx: float,
    cy: float,
    radius: float,
    thickness: float,
    color: tuple[int, int, int],
    alpha: float,
    segments: int = 0,
    gap_ratio: float = 0.0,
    angle_offset: float = 0.0,
    jagged: float = 0.0,
) -> np.ndarray:
    """Crisp anti-aliased engraved ring or broken shockwave arc."""
    if thickness <= 0.25 or alpha <= 0.001 or radius <= 1.0:
        return canvas
    yy, xx = np.mgrid[0:WORK_SIZE, 0:WORK_SIZE]
    dx = xx - cx
    dy = yy - cy
    ang = np.arctan2(dy, dx)
    r = np.hypot(dx, dy)
    if jagged > 0.0:
        r = r + jagged * (
            np.sin(ang * 7.0 + angle_offset) * 0.65
            + np.cos(ang * 13.0 - angle_offset * 1.3) * 0.35
        )
    half_t = thickness * 0.5
    edge = np.abs(r - radius) - half_t
    mask = np.clip(0.5 - edge / 1.6, 0.0, 1.0)

    if segments > 0 and gap_ratio > 0.0:
        phase = ((ang - angle_offset) % (2.0 * math.pi / segments)) / (2.0 * math.pi / segments)
        arc_len = 1.0 - _clamp01(gap_ratio)
        # Smooth angular caps
        cap = 0.04
        in_seg = np.minimum(
            np.clip(phase / cap, 0.0, 1.0),
            np.clip((arc_len - phase) / cap, 0.0, 1.0),
        )
        mask *= in_seg

    layer = np.zeros_like(canvas)
    layer[..., 0] = color[0] / 255.0
    layer[..., 1] = color[1] / 255.0
    layer[..., 2] = color[2] / 255.0
    layer[..., 3] = mask * _clamp01(alpha)
    return _alpha_over(canvas, layer)


def _downsample_frame(canvas: np.ndarray) -> Image.Image:
    """Premultiply -> exact 2x2 box downsample -> unpremultiply.

    Eliminates dark fringe on alpha edges while keeping uniform opaque cores
    bit-exact with zero Lanczos ringing.
    """
    a = np.clip(canvas[..., 3:4], 0.0, 1.0)
    premul = np.concatenate([canvas[..., :3] * a, a], axis=-1)
    h, w = FRAME_SIZE, FRAME_SIZE
    pooled = premul.reshape(h, SUPERSAMPLE, w, SUPERSAMPLE, 4).mean(axis=(1, 3))
    pa = pooled[..., 3:4]
    safe_a = np.where(pa > 1e-6, pa, 1.0)
    rgb = np.where(pa > 1e-6, pooled[..., :3] / safe_a, 0.0)
    rgba = np.concatenate([np.clip(rgb, 0.0, 1.0), np.clip(pa, 0.0, 1.0)], axis=-1)
    u8 = np.rint(rgba * 255.0).astype(np.uint8)
    # Zero RGB on fully transparent pixels for clean deterministic compression.
    u8[u8[..., 3] == 0] = 0
    return Image.fromarray(u8, mode="RGBA")


def _polygon_pts(
    cx: float,
    cy: float,
    radii: list[float],
    angles: list[float],
) -> list[tuple[float, float]]:
    return [(cx + math.cos(a) * r, cy + math.sin(a) * r) for r, a in zip(radii, angles)]


def _draw_diamond(
    draw: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    rx: float,
    ry: float,
    angle: float,
    fill: tuple[int, int, int, int],
) -> None:
    ca, sa = math.cos(angle), math.sin(angle)
    local = [(rx, 0.0), (0.0, ry), (-rx, 0.0), (0.0, -ry)]
    pts = [(cx + x * ca - y * sa, cy + x * sa + y * ca) for x, y in local]
    draw.polygon(pts, fill=fill)


def _draw_shard(
    draw: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    length: float,
    width: float,
    angle: float,
    fill: tuple[int, int, int, int],
    outline: tuple[int, int, int, int] | None = None,
) -> None:
    ca, sa = math.cos(angle), math.sin(angle)
    local = [
        (length * 0.65, 0.0),
        (-length * 0.12, width * 0.52),
        (-length * 0.55, 0.0),
        (-length * 0.12, -width * 0.52),
    ]
    pts = [(cx + x * ca - y * sa, cy + x * sa + y * ca) for x, y in local]
    if outline is not None:
        pad = 2.2
        outer = [
            (length * 0.65 + pad, 0.0),
            (-length * 0.12, width * 0.52 + pad),
            (-length * 0.55 - pad, 0.0),
            (-length * 0.12, -width * 0.52 - pad),
        ]
        opts = [(cx + x * ca - y * sa, cy + x * sa + y * ca) for x, y in outer]
        draw.polygon(opts, fill=outline)
    draw.polygon(pts, fill=fill)


def _pack_atlas(frames: list[Image.Image], cols: int, rows: int) -> Image.Image:
    atlas = Image.new("RGBA", (cols * FRAME_SIZE, rows * FRAME_SIZE), (0, 0, 0, 0))
    for idx, frame in enumerate(frames):
        col = idx % cols
        row = idx // cols
        atlas.paste(frame, (col * FRAME_SIZE, row * FRAME_SIZE))
    return atlas


def _save_webp(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, **WEBP_OPTIONS)


def prepare_shared(out: Path) -> list[str]:
    """Verify deterministic WebP settings and copy Compatibility shader to game/assets/fx."""
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)

    # Assert lossless exact WebP settings remain locked.
    if not (WEBP_OPTIONS.get("lossless") and WEBP_OPTIONS.get("exact")):
        raise RuntimeError("WEBP_OPTIONS must preserve exact baked RGBA colors")

    written: list[str] = []
    for name in (SHADER_NAME, SHADER_UID_NAME):
        src = SRC_DIR / name
        if not src.is_file():
            raise FileNotFoundError(f"Missing shader source file: {src}")
        dst = out / name
        shutil.copyfile(src, dst)
        written.append(name)
    return written


def _generate_mark_hit_frames() -> list[Image.Image]:
    """8 frames (128x128) of the Marked's sigil touch flash (`#F2E8A0`, `accent.mark`).

    Compact rounded-diamond sigil knot + 4 symmetric carved rays + expanding ring.
    Clearly distinct in silhouette and scale from the jagged 8-spike critical hit.
    """
    frames: list[Image.Image] = []
    cx = cy = WORK_SIZE * 0.5
    rng = random.Random(SEED + 101)
    dust_specs = [
        (i * (math.pi / 4.0) + rng.uniform(-0.18, 0.18), rng.uniform(0.75, 1.15), rng.uniform(2.8, 5.2))
        for i in range(8)
    ]

    count = 8
    for idx in range(count):
        t = idx / count  # 0.0 .. 0.875 so the last frame keeps a subtle fading tail
        canvas = _new_canvas()

        # Soft warm aura (strictly accent.mark hue, never white)
        glow_r = WORK_SIZE * (0.24 + 0.24 * _ease_out_cubic(t))
        glow_a = 0.44 * (1.0 - t * 0.92) ** 1.15 if idx >= 1 else 0.30
        canvas = _add_radial_glow(canvas, cx, cy, glow_r, RGB["mark_core"], glow_a, power=2.0)

        # Expanding carved sigil ring
        if idx >= 1:
            ring_t = (idx - 1) / (count - 1)
            ring_r = 26.0 + 68.0 * _ease_out_cubic(ring_t)
            ring_thick = max(2.2, 12.0 * (1.0 - ring_t * 0.72))
            ring_alpha = max(0.18, 0.96 * (1.0 - ring_t ** 1.3))
            gap = 0.0 if idx <= 2 else min(0.68, (ring_t - 0.14) * 0.85)
            # Subtle dark engraved rim under the ring on peak frames for readability on bright zones
            if idx <= 3:
                canvas = _add_ring_sdf(
                    canvas, cx, cy, ring_r, ring_thick + 5.0,
                    RGB["surface_0"], ring_alpha * 0.55,
                    segments=4 if gap > 0 else 0, gap_ratio=gap, angle_offset=math.pi / 4.0,
                )
            canvas = _add_ring_sdf(
                canvas, cx, cy, ring_r, ring_thick,
                RGB["mark_core"] if idx <= 3 else RGB["mark_mid"],
                ring_alpha,
                segments=4 if gap > 0 else 0, gap_ratio=gap, angle_offset=math.pi / 4.0,
            )

        # Crisp vector layer: 4 cardinal rays + central sigil star-knot + dust flecks
        layer = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
        draw = ImageDraw.Draw(layer)

        # 4 calm symmetric cardinal rays (distinct from 8 jagged crit spikes)
        if idx <= 5:
            ray_prog = _ease_out_cubic(min(1.0, idx / 3.0))
            ray_fade = 1.0 if idx <= 2 else max(0.16, 1.0 - (idx - 2) / 3.6)
            ray_len = 24.0 + 58.0 * ray_prog
            ray_w = max(4.0, (17.0 if idx in (1, 2) else 12.5) * ray_fade)
            ray_offset = 6.0 + 20.0 * max(0.0, t - 0.22)
            ray_alpha = int(round(255 * ray_fade))
            for k in range(4):
                ang = k * (math.pi / 2.0)
                rcx = cx + math.cos(ang) * (ray_offset + ray_len * 0.32)
                rcy = cy + math.sin(ang) * (ray_offset + ray_len * 0.32)
                outline = (*RGB["surface_0"], int(round(160 * ray_fade))) if idx <= 2 else None
                _draw_shard(
                    draw, rcx, rcy, ray_len, ray_w, ang,
                    fill=(*RGB["mark_mid"], ray_alpha),
                    outline=outline,
                )
                # Exact baked core inner spine on peak frames
                if idx <= 3:
                    _draw_shard(
                        draw, rcx, rcy, ray_len * 0.72, ray_w * 0.56, ang,
                        fill=(*RGB["mark_core"], 255 if idx <= 2 else ray_alpha),
                    )

        # Central sigil knot (sleek 4-point diamond star + circular seal — exact baked #F2E8A0 core!)
        if idx <= 3:
            core_scale = {0: 0.76, 1: 1.08, 2: 1.0, 3: 0.62}[idx]
            core_alpha = 255 if idx <= 2 else 210
            angles = [i * (math.pi / 4.0) for i in range(8)]
            outer_r = [((42.0 if i % 2 == 0 else 21.0) * core_scale) for i in range(8)]
            mid_r = [((37.0 if i % 2 == 0 else 18.0) * core_scale) for i in range(8)]
            inner_r = [((31.0 if i % 2 == 0 else 14.5) * core_scale) for i in range(8)]
            draw.polygon(_polygon_pts(cx, cy, outer_r, angles), fill=(*RGB["surface_0"], int(round(190 * (core_alpha / 255.0)))))
            draw.polygon(_polygon_pts(cx, cy, mid_r, angles), fill=(*RGB["mark_mid"], core_alpha))
            draw.polygon(_polygon_pts(cx, cy, inner_r, angles), fill=(*RGB["mark_core"], core_alpha))
            # Solid opaque #F2E8A0 circular seal plateau (verified by eyedropper!)
            r_in = 17.0 * core_scale
            draw.ellipse(
                [cx - r_in, cy - r_in, cx + r_in, cy + r_in],
                fill=(*RGB["mark_core"], core_alpha),
            )

        # Floating warm stone-light specks
        if idx >= 1:
            spark_t = (idx - 1) / (count - 1)
            spark_alpha = max(0.20, 1.0 - spark_t ** 1.1)
            for ang, speed, size in dust_specs:
                dist = 24.0 + 76.0 * speed * _ease_out_cubic(spark_t)
                sx = cx + math.cos(ang) * dist
                sy = cy + math.sin(ang) * dist
                sr = max(2.2, size * (1.0 - 0.45 * spark_t))
                col = RGB["mark_core"] if spark_t < 0.75 else RGB["mark_mid"]
                a_u8 = int(round(255 * spark_alpha))
                _draw_diamond(draw, sx, sy, sr * 1.45, sr * 0.85, ang, fill=(*col, a_u8))

        canvas = _stamp_pil_layer(canvas, layer)
        frames.append(_downsample_frame(canvas))

    return frames


def _generate_critical_hit_frames() -> list[Image.Image]:
    """10 frames (128x128) of the Critical Hit scarlet fracture (`#E5463C`, `state.danger`).

    Dramatic diagonal cleave + 8 asymmetric jagged spikes + fractured shockwave + flying
    angular shards. Strictly scarlet `#E5463C` core with ZERO white blowout.
    """
    frames: list[Image.Image] = []
    cx = cy = WORK_SIZE * 0.5
    rng = random.Random(SEED + 202)

    # 8 asymmetric spike angles & lengths for unmistakably jagged crit silhouette
    spike_specs = [
        (-0.62, 1.18, 1.05),
        (-0.62 + math.pi, 1.18, 1.05),
        (0.18, 0.82, 0.85),
        (0.18 + math.pi, 0.82, 0.85),
        (0.95, 0.95, 0.92),
        (0.95 + math.pi, 0.95, 0.92),
        (-1.42, 0.72, 0.78),
        (-1.42 + math.pi, 0.72, 0.78),
    ]
    shard_specs = [
        (
            ang + rng.uniform(-0.14, 0.14),
            rng.uniform(0.85, 1.15),
            rng.uniform(13.0, 21.0),
            rng.uniform(6.5, 10.5),
            i % 3,
        )
        for i, (ang, _, _) in enumerate(spike_specs)
    ]

    count = 10
    for idx in range(count):
        t = idx / count  # 0.0 .. 0.90 so final frame keeps subtle scarlet embers
        canvas = _new_canvas()

        # Deep crimson aura — NEVER white!
        glow_r = WORK_SIZE * (0.28 + 0.28 * _ease_out_cubic(t))
        glow_a = 0.44 * (1.0 - t * 0.9) ** 1.1 if idx >= 1 else 0.28
        canvas = _add_radial_glow(canvas, cx, cy, glow_r, RGB["crit_core"], glow_a, power=1.7)

        # Fractured jagged outer shockwave ring
        if idx >= 1:
            ring_t = (idx - 1) / (count - 1)
            ring_r = 32.0 + 78.0 * _ease_out_cubic(ring_t)
            ring_thick = max(2.4, 15.0 * (1.0 - ring_t * 0.72))
            ring_alpha = max(0.18, 0.95 * (1.0 - ring_t ** 1.3))
            gap = 0.08 if idx <= 2 else min(0.72, 0.14 + ring_t * 0.65)
            if idx <= 4:
                canvas = _add_ring_sdf(
                    canvas, cx, cy, ring_r, ring_thick + 5.5,
                    RGB["surface_0"], ring_alpha * 0.65,
                    segments=6, gap_ratio=gap, angle_offset=-0.35, jagged=4.5,
                )
            canvas = _add_ring_sdf(
                canvas, cx, cy, ring_r, ring_thick,
                RGB["crit_core"] if idx <= 4 else RGB["crit_rust"],
                ring_alpha,
                segments=6, gap_ratio=gap, angle_offset=-0.35, jagged=4.5,
            )

        layer = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
        draw = ImageDraw.Draw(layer)

        # Diagonal cleave blade (strong structural shape for colorblind readability)
        if idx <= 5:
            cleave_len = 86.0 + 28.0 * _ease_out_cubic(min(1.0, idx / 2.0))
            cleave_w = max(3.5, {0: 15.0, 1: 24.0, 2: 20.0, 3: 14.0, 4: 9.0, 5: 5.5}[idx])
            cleave_a = 255 if idx <= 3 else int(round(255 * (1.0 - (idx - 3) / 2.8)))
            _draw_shard(
                draw, cx, cy, cleave_len * 1.45, cleave_w, -0.62,
                fill=(*RGB["crit_core"], cleave_a),
                outline=(*RGB["surface_0"], int(round(cleave_a * 0.85))),
            )

        # 8 jagged crimson spikes
        if 1 <= idx <= 6:
            sp_prog = _ease_out_cubic(min(1.0, (idx - 0.3) / 2.6))
            sp_fade = 1.0 if idx <= 3 else max(0.16, 1.0 - (idx - 3) / 3.5)
            sp_a = int(round(255 * sp_fade))
            for ang, l_mul, w_mul in spike_specs:
                length = (46.0 + 48.0 * sp_prog) * l_mul
                width = max(4.5, 19.0 * w_mul * sp_fade)
                offset = 10.0 + 22.0 * max(0.0, (idx - 2) / 5.0)
                sx = cx + math.cos(ang) * (offset + length * 0.28)
                sy = cy + math.sin(ang) * (offset + length * 0.28)
                _draw_shard(
                    draw, sx, sy, length, width, ang,
                    fill=(*RGB["crit_deep"], sp_a),
                    outline=(*RGB["surface_0"], int(round(190 * sp_fade))) if idx <= 4 else None,
                )
                _draw_shard(
                    draw, sx, sy, length * 0.82, width * 0.66, ang,
                    fill=(*RGB["crit_core"], 255 if idx <= 3 else sp_a),
                )

        # Solid scarlet core fracture starburst (16-vertex jagged 8-point star — exact baked #E5463C, NO white!)
        if idx <= 4:
            core_scale = {0: 0.52, 1: 1.15, 2: 1.22, 3: 0.96, 4: 0.58}[idx]
            core_a = 255 if idx <= 3 else 200
            star_n = 16
            angles = [i * (2.0 * math.pi / star_n) - 0.62 for i in range(star_n)]
            outer_r = [((48.0 if i % 2 == 0 else 22.0) * core_scale) for i in range(star_n)]
            mid_r = [((42.0 if i % 2 == 0 else 19.0) * core_scale) for i in range(star_n)]
            inner_r = [((35.0 if i % 2 == 0 else 16.0) * core_scale) for i in range(star_n)]
            draw.polygon(_polygon_pts(cx, cy, outer_r, angles), fill=(*RGB["surface_0"], int(round(core_a * 0.85))))
            draw.polygon(_polygon_pts(cx, cy, mid_r, angles), fill=(*RGB["crit_deep"], core_a))
            draw.polygon(_polygon_pts(cx, cy, inner_r, angles), fill=(*RGB["crit_core"], core_a))
            # Solid inner plateau of exact #E5463C (guaranteed pure scarlet core)
            r_plat = 18.0 * core_scale
            draw.ellipse(
                [cx - r_plat, cy - r_plat, cx + r_plat, cy + r_plat],
                fill=(*RGB["crit_core"], core_a),
            )

        # Ejecting angular crimson & rust shards
        if idx >= 2:
            sh_t = (idx - 2) / (count - 2)
            sh_fade = max(0.20, 1.0 - sh_t ** 1.1)
            sh_a = int(round(255 * sh_fade))
            for ang, speed, slen, swid, variant in shard_specs:
                dist = 36.0 + 78.0 * speed * _ease_out_cubic(sh_t)
                sx = cx + math.cos(ang) * dist
                sy = cy + math.sin(ang) * dist
                scale = max(0.35, 1.0 - 0.58 * sh_t)
                fill_rgb = RGB["crit_core"] if variant != 2 else RGB["crit_rust"]
                outline = (*RGB["surface_0"], int(round(sh_a * 0.75))) if sh_t < 0.6 else None
                _draw_shard(
                    draw, sx, sy, slen * scale, swid * scale, ang,
                    fill=(*fill_rgb, sh_a),
                    outline=outline,
                )

        canvas = _stamp_pil_layer(canvas, layer)
        frames.append(_downsample_frame(canvas))

    return frames


def _generate_enemy_death_frames() -> list[Image.Image]:
    """12 frames (128x128) of enemy silhouette fracturing into neutral essence.

    Strictly NO blood (zero crimson/red hues, GDD 13 A-8) and NO reward particles:
    - Stone-slate enemy silhouette (`#142329`, `#263B42`, `#40575A`, `#718783`)
    - Fractures along neutral bone-light veins (`#EEE5C9`) and dissolves radially
      into fading ash/essence motes (`#EEE5C9`, `#DED1AD`, `#B8B2A3`).
    - Rising reward particles for gold (`#E0A53A`) and souls (`#CFE7FF`) live in
      independent overlay sheets (`enemy_death_gold`, `enemy_death_soul`) so the
      combat scene enables each only when the server confirms that reward.
    """
    frames: list[Image.Image] = []
    cx = WORK_SIZE * 0.5
    base_cy = WORK_SIZE * 0.58
    rng = random.Random(SEED + 303)

    # Enemy carapace silhouette decomposed into 10 interlocking stone chunks
    # (arranged as a low broad stone-creature silhouette echoing Dry Ford fauna)
    chunks = [
        # (dx, dy, radius_x, radius_y, angle, vx, vy, spin, shade_key)
        (0.0, -34.0, 26.0, 18.0, 0.05, 0.0, -44.0, 0.4, "surface_2"),
        (-30.0, -22.0, 22.0, 18.0, -0.35, -42.0, -30.0, -0.7, "surface_2"),
        (30.0, -20.0, 23.0, 17.0, 0.30, 44.0, -28.0, 0.6, "surface_1"),
        (-42.0, 4.0, 20.0, 20.0, -0.55, -54.0, -8.0, -0.9, "surface_1"),
        (42.0, 6.0, 20.0, 19.0, 0.50, 52.0, -6.0, 0.85, "surface_1"),
        (-14.0, -4.0, 25.0, 22.0, -0.10, -20.0, -18.0, -0.35, "surface_2"),
        (16.0, -2.0, 24.0, 21.0, 0.14, 22.0, -16.0, 0.45, "surface_1"),
        (-24.0, 24.0, 21.0, 16.0, -0.22, -32.0, 12.0, -0.6, "surface_1"),
        (24.0, 24.0, 21.0, 16.0, 0.24, 34.0, 14.0, 0.55, "surface_1"),
        (0.0, 18.0, 24.0, 18.0, 0.02, 2.0, 6.0, 0.25, "surface_2"),
    ]

    # Pre-generate deterministic polygon jitter for each stone chunk
    chunk_polys = []
    for _c in chunks:
        n_verts = 6
        angs = [k * (2.0 * math.pi / n_verts) + rng.uniform(-0.18, 0.18) for k in range(n_verts)]
        r_jits = [rng.uniform(0.84, 1.08) for _ in range(n_verts)]
        chunk_polys.append((angs, r_jits))

    # Neutral radially dissipating essence dust (dissolves outward, never mimics reward trails)
    dust_motes = [
        # (angle, start_r, travel_r, size, bright)
        (i * (2.0 * math.pi / 12.0) + rng.uniform(-0.16, 0.16), rng.uniform(6.0, 22.0), rng.uniform(46.0, 74.0), rng.uniform(4.2, 7.6), i % 2 == 0)
        for i in range(12)
    ]

    count = 12
    for idx in range(count):
        t = idx / (count - 1)
        canvas = _new_canvas()

        # Soft neutral essence glow peaking during rupture (frames 1-8)
        if 1 <= idx <= 8:
            bloom_peak = math.sin(_clamp01((idx - 0.5) / 7.8) * math.pi)
            bloom_r = WORK_SIZE * (0.20 + 0.26 * _ease_out_cubic(t))
            canvas = _add_radial_glow(
                canvas, cx, base_cy, bloom_r, RGB["clay_light"], 0.36 * bloom_peak, power=2.0
            )

        # Expanding neutral essence rupture ring (frames 2-6)
        if 2 <= idx <= 6:
            rt = (idx - 2) / 4.0
            ring_r = 24.0 + 68.0 * _ease_out_cubic(rt)
            ring_a = 0.82 * (1.0 - rt ** 1.25)
            canvas = _add_ring_sdf(
                canvas, cx, base_cy, ring_r, max(2.2, 9.0 * (1.0 - rt * 0.7)),
                RGB["bone_light"] if idx <= 4 else RGB["essence_ash"],
                ring_a, segments=6, gap_ratio=0.18 + 0.55 * rt, angle_offset=0.25,
            )

        # Stone enemy silhouette fracturing and crumbling away (frames 0-7)
        if idx <= 7:
            stone_layer = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
            sdraw = ImageDraw.Draw(stone_layer)

            break_t = _clamp01((idx - 1.2) / 5.5) if idx >= 2 else 0.0
            disp = _ease_out_cubic(break_t)
            shrink = 1.0 - 0.78 * _ease_in_quad(break_t)
            stone_alpha = 255 if idx <= 2 else int(round(255 * max(0.0, 1.0 - (idx - 2) / 5.4)))

            if stone_alpha > 4:
                for (dx, dy, rx, ry, ang0, vx, vy, spin, shade_key), (angs, r_jits) in zip(chunks, chunk_polys):
                    px = cx + dx + vx * disp
                    py = base_cy + dy + vy * disp
                    rot = ang0 + spin * disp
                    ca, sa = math.cos(rot), math.sin(rot)
                    pts_outer = []
                    pts_inner = []
                    pts_light = []
                    for a, jit in zip(angs, r_jits):
                        lx = math.cos(a) * rx * jit * shrink
                        ly = math.sin(a) * ry * jit * shrink
                        wx = px + lx * ca - ly * sa
                        wy = py + lx * sa + ly * ca
                        pts_inner.append((wx, wy))
                        ox = px + (lx * 1.14) * ca - (ly * 1.14) * sa
                        oy = py + (lx * 1.14) * sa + (ly * 1.14) * ca
                        pts_outer.append((ox, oy))
                        hx = px + (lx * 0.65 - 2.2 * shrink) * ca - (ly * 0.65 - 2.2 * shrink) * sa
                        hy = py + (lx * 0.65 - 2.2 * shrink) * sa + (ly * 0.65 - 2.2 * shrink) * ca
                        pts_light.append((hx, hy))
                    sdraw.polygon(pts_outer, fill=(*RGB["surface_0"], stone_alpha))
                    sdraw.polygon(pts_inner, fill=(*RGB[shade_key], stone_alpha))
                    if shrink > 0.45:
                        sdraw.polygon(pts_light, fill=(*RGB["slate_edge"], int(round(stone_alpha * 0.42))))

                # Luminous neutral bone-light fracture veins inside the silhouette (frames 0-3)
                if idx <= 3:
                    vein_w = {0: 3, 1: 6, 2: 8, 3: 5}[idx]
                    vein_a = {0: 195, 1: 255, 2: 255, 3: 180}[idx]
                    veins = [
                        [(cx - 4, base_cy - 36), (cx - 10, base_cy - 6), (cx + 8, base_cy + 14), (cx + 2, base_cy + 32)],
                        [(cx - 38, base_cy - 10), (cx - 10, base_cy - 6), (cx + 22, base_cy - 12), (cx + 42, base_cy + 4)],
                        [(cx - 26, base_cy + 24), (cx - 6, base_cy + 8), (cx + 26, base_cy + 22)],
                    ]
                    for line in veins:
                        shifted = [
                            (x + (x - cx) * 0.25 * disp, y + (y - base_cy) * 0.25 * disp)
                            for x, y in line
                        ]
                        sdraw.line(shifted, fill=(*RGB["bone_light"], vein_a), width=vein_w, joint="curve")

            canvas = _stamp_pil_layer(canvas, stone_layer)

        # Central neutral essence burst & radially dissipating ash/essence dust (frames 2-11)
        if idx >= 2:
            ess_layer = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
            edraw = ImageDraw.Draw(ess_layer)
            et = (idx - 2) / (count - 3)  # 0.0 .. 1.0 across frames 2..11

            # Central neutral rupture core (frames 2-4) — opaque #EEE5C9
            if idx <= 4:
                knot_r = {2: 16.0, 3: 20.0, 4: 13.0}[idx]
                knot_a = 255 if idx in (2, 3) else 205
                edraw.ellipse(
                    [cx - knot_r - 3, base_cy - 4 - knot_r - 3, cx + knot_r + 3, base_cy - 4 + knot_r + 3],
                    fill=(*RGB["essence_ash"], int(round(knot_a * 0.65))),
                )
                edraw.ellipse(
                    [cx - knot_r, base_cy - 4 - knot_r, cx + knot_r, base_cy - 4 + knot_r],
                    fill=(*RGB["bone_light"], knot_a),
                )

            # Outwardly dissipating essence flecks (radial dispersion, fading cleanly to frame 11)
            spread = _ease_out_cubic(et)
            fade = 1.0 if et < 0.35 else max(0.08, 1.0 - (et - 0.35) / 0.72)
            a_u8 = int(round(240 * fade))
            for ang, r0, r_travel, size, bright in dust_motes:
                dist = r0 + r_travel * spread
                px = cx + math.cos(ang) * dist
                py = base_cy + math.sin(ang) * dist * 0.82
                if py < 10.0 or py > WORK_SIZE - 10.0 or px < 10.0 or px > WORK_SIZE - 10.0:
                    continue
                rad = max(1.8, size * (1.0 - 0.58 * et))
                col = RGB["bone_light"] if (bright and et < 0.65) else RGB["essence_ash"]
                _draw_diamond(edraw, px, py, rad * 1.1, rad * 0.85, ang, fill=(*col, a_u8))

            canvas = _stamp_pil_layer(canvas, ess_layer)

        frames.append(_downsample_frame(canvas))

    return frames


def _generate_enemy_death_gold_frames() -> list[Image.Image]:
    """12 frames (128x128) of independent gold reward particles (`#E0A53A`, `accent.gold`).

    Synchronized 1:1 with `enemy_death` (frame 0 transparent pre-rupture, frame 1 subtle
    gold gleam inside the fracture, frames 2..11 rising faceted gold motes toward HUD).
    Strictly gold-only: zero soul pixels and zero blood.
    """
    frames: list[Image.Image] = []
    cx = WORK_SIZE * 0.5
    base_cy = WORK_SIZE * 0.58

    # Faceted gold motes rising toward top gold counter (horizontally spread clear of soul wisps)
    gold_particles = [
        # (start_x, start_y, drift_x, rise_y, phase, size)
        (-18.0, -8.0, -34.0, -90.0, 0.4, 11.0),
        (18.0, -6.0, 36.0, -88.0, 1.5, 11.5),
        (-2.0, 8.0, -10.0, -96.0, 2.2, 12.0),
        (-34.0, 10.0, -38.0, -76.0, 2.9, 9.5),
        (34.0, 8.0, 36.0, -74.0, 3.8, 9.5),
        (8.0, -22.0, 20.0, -94.0, 4.6, 10.5),
    ]

    count = 12
    for idx in range(count):
        canvas = _new_canvas()

        # Frame 0: enemy silhouette is intact; no reward particles yet.
        if idx == 1:
            # Pre-rupture gold glint emerging from the center fracture
            canvas = _add_radial_glow(canvas, cx, base_cy - 4.0, 28.0, RGB["gold_core"], 0.36, power=2.0)
        elif idx >= 2:
            et = (idx - 2) / (count - 3)  # 0.0 .. 1.0 across frames 2..11
            if idx <= 6:
                bloom_peak = math.sin(_clamp01((idx - 1.5) / 5.5) * math.pi)
                canvas = _add_radial_glow(
                    canvas, cx, base_cy - 22.0 * _ease_out_cubic(et), 52.0, RGB["gold_core"], 0.24 * bloom_peak, power=2.1
                )

            layer = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
            draw = ImageDraw.Draw(layer)
            rise = _ease_out_cubic(et)
            for gx0, gy0, dx, ry, phase, size in gold_particles:
                sway = math.cos(et * math.pi * 2.2 + phase) * 6.5
                px = cx + gx0 + dx * rise * 0.65 + sway
                py = base_cy + gy0 + ry * rise
                if py < 12.0 or py > WORK_SIZE - 8.0 or px < 10.0 or px > WORK_SIZE - 10.0:
                    continue
                life_fade = 1.0 if et < 0.42 else max(0.18, 1.0 - (et - 0.42) / 0.68)
                a_u8 = 255 if (idx in (2, 3, 4, 5) and life_fade > 0.85) else int(round(255 * life_fade))
                rad = max(2.6, size * (1.0 - 0.40 * et))
                tilt = 0.08 * math.sin(phase)
                # Crisp dark contour on peak gold motes for light-zone contrast & monochrome distinction
                if idx <= 6:
                    _draw_diamond(
                        draw, px, py, rad * 1.18, rad * 1.50, tilt,
                        fill=(*RGB["surface_0"], int(round(a_u8 * 0.72))),
                    )
                # Exact baked #E0A53A faceted gold coin/diamond
                _draw_diamond(
                    draw, px, py, rad * 0.92, rad * 1.22, tilt,
                    fill=(*RGB["gold_core"], a_u8),
                )
                # Small warm gold bevel glint
                if rad > 5.0:
                    _draw_diamond(
                        draw, px - rad * 0.18, py - rad * 0.26, rad * 0.24, rad * 0.34, tilt,
                        fill=(*RGB["gold_light"], int(round(a_u8 * 0.82))),
                    )

            canvas = _stamp_pil_layer(canvas, layer)

        frames.append(_downsample_frame(canvas))

    return frames


def _generate_enemy_death_soul_frames() -> list[Image.Image]:
    """12 frames (128x128) of independent soul reward particles (`#CFE7FF`, `accent.soul`).

    Synchronized 1:1 with `enemy_death` (frame 0 transparent pre-rupture, frame 1 subtle
    soul gleam inside the fracture, frames 2..11 rising soul wisps toward the soul counter).
    Strictly soul-only: zero gold pixels and zero blood.
    """
    frames: list[Image.Image] = []
    cx = WORK_SIZE * 0.5
    base_cy = WORK_SIZE * 0.58

    # Rising soul wisps toward top HUD soul counter (offset cleanly from gold trajectories)
    soul_particles = [
        # (start_x, start_y, drift_x, rise_y, phase, size)
        (0.0, -6.0, -6.0, -98.0, 0.0, 14.0),
        (-24.0, 4.0, -24.0, -92.0, 0.5, 11.5),
        (24.0, 2.0, 24.0, -98.0, 1.1, 12.0),
        (-38.0, -12.0, -20.0, -82.0, 1.8, 9.5),
        (38.0, -10.0, 22.0, -86.0, 2.4, 9.5),
        (-10.0, 18.0, -4.0, -104.0, 3.0, 10.5),
        (12.0, 16.0, 10.0, -102.0, 3.7, 10.0),
        (-28.0, 22.0, -14.0, -76.0, 4.2, 8.5),
        (28.0, 20.0, 14.0, -78.0, 4.9, 8.5),
    ]

    count = 12
    for idx in range(count):
        canvas = _new_canvas()

        # Frame 0: enemy silhouette is intact; no reward particles yet.
        if idx == 1:
            # Pre-rupture cool soul gleam inside the fracture
            canvas = _add_radial_glow(canvas, cx, base_cy - 4.0, 30.0, RGB["soul_core"], 0.36, power=2.0)
        elif idx >= 2:
            et = (idx - 2) / (count - 3)  # 0.0 .. 1.0 across frames 2..11
            if idx <= 8:
                bloom_peak = math.sin(_clamp01((idx - 1.5) / 7.5) * math.pi)
                bloom_cy = base_cy - 32.0 * _ease_out_cubic(et)
                canvas = _add_radial_glow(
                    canvas, cx, bloom_cy, WORK_SIZE * (0.18 + 0.22 * _ease_out_cubic(et)),
                    RGB["soul_core"], 0.34 * bloom_peak, power=1.9,
                )

            layer = Image.new("RGBA", (WORK_SIZE, WORK_SIZE), (0, 0, 0, 0))
            draw = ImageDraw.Draw(layer)

            # Central soul knot core during rupture peak (frames 2-4) — exact opaque #CFE7FF
            if idx <= 4:
                knot_r = {2: 16.0, 3: 22.0, 4: 14.0}[idx]
                knot_a = 255 if idx in (2, 3) else 220
                draw.ellipse(
                    [cx - knot_r - 3, base_cy - 6 - knot_r - 3, cx + knot_r + 3, base_cy - 6 + knot_r + 3],
                    fill=(*RGB["soul_soft"], int(round(knot_a * 0.7))),
                )
                draw.ellipse(
                    [cx - knot_r, base_cy - 6 - knot_r, cx + knot_r, base_cy - 6 + knot_r],
                    fill=(*RGB["soul_core"], knot_a),
                )

            # Rising soul wisps (#CFE7FF) with cool vertical trail (#92BDE6)
            rise = _ease_out_cubic(et)
            for sx0, sy0, dx, ry, phase, size in soul_particles:
                sway = math.sin(et * math.pi * 2.0 + phase) * 8.5 * (1.0 - 0.3 * et)
                px = cx + sx0 + dx * rise * 0.52 + sway
                py = base_cy + sy0 + ry * rise
                if py < 12.0 or py > WORK_SIZE - 8.0 or px < 10.0 or px > WORK_SIZE - 10.0:
                    continue
                life_fade = 1.0 if et < 0.45 else max(0.16, 1.0 - (et - 0.45) / 0.66)
                a_u8 = 255 if (idx in (2, 3, 4, 5) and life_fade > 0.85) else int(round(255 * life_fade))
                if a_u8 <= 6:
                    continue
                rad = max(2.4, size * (1.0 - 0.46 * et))
                tail_len = rad * (1.6 + 1.1 * rise)
                _draw_shard(
                    draw, px, py + tail_len * 0.35, tail_len * 1.5, rad * 1.15, math.pi / 2.0,
                    fill=(*RGB["soul_soft"], int(round(a_u8 * 0.65))),
                )
                draw.ellipse(
                    [px - rad * 0.72, py - rad * 0.72, px + rad * 0.72, py + rad * 0.72],
                    fill=(*RGB["soul_core"], a_u8),
                )

            canvas = _stamp_pil_layer(canvas, layer)

        frames.append(_downsample_frame(canvas))

    return frames


def render_mark_hit(out: Path) -> list[str]:
    """Render and write `mark_hit_00..07.webp` and `mark_hit_atlas.webp`."""
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    frames = _generate_mark_hit_frames()
    written: list[str] = []
    for idx, frame in enumerate(frames):
        name = f"mark_hit_{idx:02d}.webp"
        _save_webp(frame, out / name)
        written.append(name)
    atlas_name = "mark_hit_atlas.webp"
    _save_webp(_pack_atlas(frames, cols=4, rows=2), out / atlas_name)
    written.append(atlas_name)
    return written


def render_critical_hit(out: Path) -> list[str]:
    """Render and write `critical_hit_00..09.webp` and `critical_hit_atlas.webp`."""
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    frames = _generate_critical_hit_frames()
    written: list[str] = []
    for idx, frame in enumerate(frames):
        name = f"critical_hit_{idx:02d}.webp"
        _save_webp(frame, out / name)
        written.append(name)
    atlas_name = "critical_hit_atlas.webp"
    _save_webp(_pack_atlas(frames, cols=5, rows=2), out / atlas_name)
    written.append(atlas_name)
    return written


def _write_frame_set(out: Path, prefix: str, frames: list[Image.Image], cols: int, rows: int) -> list[str]:
    written: list[str] = []
    for idx, frame in enumerate(frames):
        name = f"{prefix}_{idx:02d}.webp"
        _save_webp(frame, out / name)
        written.append(name)
    atlas_name = f"{prefix}_atlas.webp"
    _save_webp(_pack_atlas(frames, cols=cols, rows=rows), out / atlas_name)
    written.append(atlas_name)
    return written


def render_enemy_death(out: Path) -> list[str]:
    """Render and write base `enemy_death_*` plus independent `enemy_death_gold_*` and `enemy_death_soul_*` layers."""
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    written: list[str] = []
    written.extend(_write_frame_set(out, "enemy_death", _generate_enemy_death_frames(), cols=4, rows=3))
    written.extend(_write_frame_set(out, "enemy_death_gold", _generate_enemy_death_gold_frames(), cols=4, rows=3))
    written.extend(_write_frame_set(out, "enemy_death_soul", _generate_enemy_death_soul_frames(), cols=4, rows=3))
    return written


def write_manifest(out: Path) -> list[str]:
    """Write deterministic FX metadata and technical budgets to `fx_manifest.json`."""
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    atlas_vram_bytes = (
        512 * 256  # mark_hit_atlas
        + 640 * 256  # critical_hit_atlas
        + 512 * 384  # enemy_death_atlas (base)
        + 512 * 384  # enemy_death_gold_atlas (optional reward layer)
        + 512 * 384  # enemy_death_soul_atlas (optional reward layer)
    ) * 4
    manifest = {
        "schema_version": 2,
        "renderer": "gl_compatibility",
        "shader": f"res://assets/fx/{SHADER_NAME}",
        "webp_format": {
            "lossless": True,
            "exact_rgb": True,
            "method": WEBP_OPTIONS["method"],
        },
        "budgets": {
            "draw_calls_per_effect": 1,
            "draw_calls_per_layer": 1,
            "max_draw_calls_enemy_death": 3,
            "triangles_per_effect": 2,
            "triangles_per_layer": 2,
            "max_triangles_enemy_death": 6,
            "battle_draw_calls_limit": 80,
            "particle_pool_low_quality": 40,
            "particle_pool_high_quality": 120,
            "atlas_vram_bytes": atlas_vram_bytes,
            "texture_memory_limit_low_bytes": 40_000_000,
            "texture_memory_limit_high_bytes": 60_000_000,
        },
        "effects": {
            "mark_hit": {
                "frame_size": [FRAME_SIZE, FRAME_SIZE],
                "frame_count": 8,
                "atlas": "mark_hit_atlas.webp",
                "atlas_grid": [4, 2],
                "atlas_size": [512, 256],
                "frames": [f"mark_hit_{i:02d}.webp" for i in range(8)],
                "duration_sec": 0.12,
                "response_sec": 0.18,
                "peak_frame": 1,
                "decay_frame": 5,
                "baked_colors": {"accent.mark": HEX_PALETTE["mark_core"]},
            },
            "critical_hit": {
                "frame_size": [FRAME_SIZE, FRAME_SIZE],
                "frame_count": 10,
                "atlas": "critical_hit_atlas.webp",
                "atlas_grid": [5, 2],
                "atlas_size": [640, 256],
                "frames": [f"critical_hit_{i:02d}.webp" for i in range(10)],
                "duration_sec": 0.25,
                "peak_frame": 2,
                "decay_frame": 6,
                "baked_colors": {"state.danger": HEX_PALETTE["crit_core"]},
            },
            "enemy_death": {
                "role": "base_dissolve",
                "frame_size": [FRAME_SIZE, FRAME_SIZE],
                "frame_count": 12,
                "atlas": "enemy_death_atlas.webp",
                "atlas_grid": [4, 3],
                "atlas_size": [512, 384],
                "frames": [f"enemy_death_{i:02d}.webp" for i in range(12)],
                "duration_sec": 0.65,
                "peak_frame": 3,
                "decay_frame": 8,
                "no_blood": True,
                "baked_colors": {
                    "essence.core": HEX_PALETTE["bone_light"],
                    "essence.ash": HEX_PALETTE["essence_ash"],
                },
                "reward_layers": {
                    "gold": "enemy_death_gold",
                    "souls": "enemy_death_soul",
                },
            },
            "enemy_death_gold": {
                "role": "reward_layer",
                "parent_effect": "enemy_death",
                "reward_type": "gold",
                "optional": True,
                "frame_size": [FRAME_SIZE, FRAME_SIZE],
                "frame_count": 12,
                "atlas": "enemy_death_gold_atlas.webp",
                "atlas_grid": [4, 3],
                "atlas_size": [512, 384],
                "frames": [f"enemy_death_gold_{i:02d}.webp" for i in range(12)],
                "duration_sec": 0.65,
                "active_frame_range": [1, 11],
                "peak_frame": 3,
                "decay_frame": 8,
                "no_blood": True,
                "baked_colors": {
                    "accent.gold": HEX_PALETTE["gold_core"],
                },
            },
            "enemy_death_soul": {
                "role": "reward_layer",
                "parent_effect": "enemy_death",
                "reward_type": "souls",
                "optional": True,
                "frame_size": [FRAME_SIZE, FRAME_SIZE],
                "frame_count": 12,
                "atlas": "enemy_death_soul_atlas.webp",
                "atlas_grid": [4, 3],
                "atlas_size": [512, 384],
                "frames": [f"enemy_death_soul_{i:02d}.webp" for i in range(12)],
                "duration_sec": 0.65,
                "active_frame_range": [1, 11],
                "peak_frame": 3,
                "decay_frame": 8,
                "no_blood": True,
                "baked_colors": {
                    "accent.soul": HEX_PALETTE["soul_core"],
                },
            },
        },
    }
    (out / MANIFEST_NAME).write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    return [MANIFEST_NAME]


def build(out: Path) -> list[str]:
    """Entry point for `tools/assets.py build` and `tools/assets.py check`."""
    out = Path(out)
    written: list[str] = []
    written.extend(prepare_shared(out))
    written.extend(render_mark_hit(out))
    written.extend(render_critical_hit(out))
    written.extend(render_enemy_death(out))
    written.extend(write_manifest(out))
    return written


def _composite_frames(layers: list[list[Image.Image]]) -> list[Image.Image]:
    """Alpha-composite synchronized frame lists for review preview rows."""
    count = len(layers[0])
    out: list[Image.Image] = []
    for idx in range(count):
        acc = layers[0][idx].convert("RGBA")
        for layer in layers[1:]:
            acc = Image.alpha_composite(acc, layer[idx].convert("RGBA"))
        out.append(acc)
    return out


def _build_source_sheets_and_review(game_fx_dir: Path) -> dict:
    """Write source PNG frame sheets, GDD color comparison sheet, and deterministic provenance.json.

    Godot GPU verification evidence (`review/godot_fx_preview.png`, its `.provenance.json`,
    and `review/godot_fx_verification.json`) is stored separately so regenerating assets
    never drops verification records or introduces non-deterministic fields into `provenance.json`.
    """
    frames_dir = SRC_DIR / "frames"
    review_dir = SRC_DIR / "review"
    frames_dir.mkdir(parents=True, exist_ok=True)
    review_dir.mkdir(parents=True, exist_ok=True)

    mark_frames = _generate_mark_hit_frames()
    crit_frames = _generate_critical_hit_frames()
    death_base_frames = _generate_enemy_death_frames()
    death_gold_frames = _generate_enemy_death_gold_frames()
    death_soul_frames = _generate_enemy_death_soul_frames()
    death_all_frames = _composite_frames([death_base_frames, death_soul_frames, death_gold_frames])

    sheet_sets = [
        ("mark_hit", mark_frames, 4, 2),
        ("critical_hit", crit_frames, 5, 2),
        ("enemy_death", death_base_frames, 4, 3),
        ("enemy_death_gold", death_gold_frames, 4, 3),
        ("enemy_death_soul", death_soul_frames, 4, 3),
    ]

    source_files: dict[str, str] = {}
    for shader_file in (SHADER_NAME, SHADER_UID_NAME):
        source_files[shader_file] = hashlib.sha256((SRC_DIR / shader_file).read_bytes()).hexdigest()

    for name, frames, cols, rows in sheet_sets:
        sheet = _pack_atlas(frames, cols=cols, rows=rows)
        sheet_path = frames_dir / f"{name}_sheet.png"
        sheet.save(sheet_path, format="PNG")
        source_files[f"frames/{name}_sheet.png"] = hashlib.sha256(sheet_path.read_bytes()).hexdigest()

    compare_rows = [
        ("mark_hit", mark_frames, [HEX_PALETTE["mark_core"]], 1, 5),
        ("critical_hit", crit_frames, [HEX_PALETTE["crit_core"]], 2, 6),
        ("enemy_death (base, no rewards)", death_base_frames, [HEX_PALETTE["bone_light"], HEX_PALETTE["essence_ash"]], 3, 8),
        ("enemy_death_gold (gold layer)", death_gold_frames, [HEX_PALETTE["gold_core"]], 3, 8),
        ("enemy_death_soul (soul layer)", death_soul_frames, [HEX_PALETTE["soul_core"]], 3, 8),
        ("enemy_death + soul + gold", death_all_frames, [HEX_PALETTE["soul_core"], HEX_PALETTE["gold_core"]], 3, 8),
    ]

    # Build comparison sheet: GDD swatches | Peak on Dark | Peak on Light | Decay on Dark | Grayscale Peak
    cell = 128
    pad = 16
    label_h = 28
    cols_cmp = 5
    width = pad + cols_cmp * (cell + pad)
    height = pad + len(compare_rows) * (cell + label_h + pad) + 32
    compare = Image.new("RGB", (width, height), RGB["surface_0"])
    cdraw = ImageDraw.Draw(compare)
    headers = ["GDD Swatch", "Peak (Dark)", "Peak (Light)", "Decay (Dark)", "Peak (Gray)"]
    for ci, title in enumerate(headers):
        x0 = pad + ci * (cell + pad)
        cdraw.text((x0 + 4, 8), title, fill=RGB["bone_light"])

    dark_bg = Image.new("RGBA", (cell, cell), (*RGB["surface_1"], 255))
    light_bg = Image.new("RGBA", (cell, cell), (0xD9, 0xD2, 0xC3, 255))  # Dry Ford clay / bright zone

    for ri, (label, frames, swatches, peak_i, decay_i) in enumerate(compare_rows):
        y_top = 32 + pad + ri * (cell + label_h + pad)
        cdraw.text((pad, y_top), f"{label} (peak #{peak_i:02d}, decay #{decay_i:02d})", fill=RGB["bone_light"])
        y0 = y_top + label_h

        # Column 0: exact GDD swatch(es)
        sw_img = Image.new("RGB", (cell, cell), RGB["surface_0"])
        sdraw = ImageDraw.Draw(sw_img)
        band_h = cell // len(swatches)
        for bi, hx in enumerate(swatches):
            sdraw.rectangle([0, bi * band_h, cell, (bi + 1) * band_h], fill=_hex_to_rgb(hx))
            sdraw.rectangle([4, bi * band_h + 4, 72, bi * band_h + 20], fill=RGB["surface_0"])
            sdraw.text((8, bi * band_h + 6), hx, fill=RGB["bone_light"])
        compare.paste(sw_img, (pad, y0))

        # Column 1: peak on dark
        peak_dark = Image.alpha_composite(dark_bg, frames[peak_i]).convert("RGB")
        compare.paste(peak_dark, (pad + 1 * (cell + pad), y0))

        # Column 2: peak on light (checks no dark fringe & contrast)
        peak_light = Image.alpha_composite(light_bg, frames[peak_i]).convert("RGB")
        compare.paste(peak_light, (pad + 2 * (cell + pad), y0))

        # Column 3: decay on dark
        decay_dark = Image.alpha_composite(dark_bg, frames[decay_i]).convert("RGB")
        compare.paste(decay_dark, (pad + 3 * (cell + pad), y0))

        # Column 4: grayscale peak (verifies shape readability without color, GDD 13 A-7)
        peak_gray = peak_dark.convert("L").convert("RGB")
        compare.paste(peak_gray, (pad + 4 * (cell + pad), y0))

    compare_path = review_dir / "fx_color_compare.png"
    compare.save(compare_path, format="PNG")
    source_files["review/fx_color_compare.png"] = hashlib.sha256(compare_path.read_bytes()).hexdigest()

    # Record SHA-256 and deterministic disk budgets of every generated game asset
    game_files: dict[str, dict] = {}
    atlas_disk_bytes = 0
    total_disk_bytes = 0
    for p in sorted(game_fx_dir.iterdir()):
        if p.is_file() and not p.name.endswith(".import"):
            data = p.read_bytes()
            size = len(data)
            total_disk_bytes += size
            if p.name.endswith("_atlas.webp"):
                atlas_disk_bytes += size
            game_files[f"fx/{p.name}"] = {
                "bytes": size,
                "sha256": hashlib.sha256(data).hexdigest(),
            }

    atlas_vram_bytes = (512 * 256 + 640 * 256 + 3 * (512 * 384)) * 4
    provenance = {
        "work": "S06-10",
        "date": "2026-11-29",
        "license": "Свой ресурс",
        "generator": "assets/src/fx/generate_core_fx.py",
        "seed": SEED,
        "webp_options": WEBP_OPTIONS,
        "frame_size": [FRAME_SIZE, FRAME_SIZE],
        "godot_verification_file": "review/godot_fx_verification.json",
        "effects": {
            "mark_hit": {"frames": 8, "grid": [4, 2], "duration_sec": 0.12, "baked_hex": [HEX_PALETTE["mark_core"]]},
            "critical_hit": {"frames": 10, "grid": [5, 2], "duration_sec": 0.25, "baked_hex": [HEX_PALETTE["crit_core"]]},
            "enemy_death": {
                "role": "base_dissolve",
                "frames": 12,
                "grid": [4, 3],
                "duration_sec": 0.65,
                "no_blood": True,
                "baked_hex": [HEX_PALETTE["bone_light"], HEX_PALETTE["essence_ash"]],
                "reward_layers": {"gold": "enemy_death_gold", "souls": "enemy_death_soul"},
            },
            "enemy_death_gold": {
                "role": "reward_layer",
                "reward_type": "gold",
                "frames": 12,
                "grid": [4, 3],
                "duration_sec": 0.65,
                "no_blood": True,
                "baked_hex": [HEX_PALETTE["gold_core"]],
            },
            "enemy_death_soul": {
                "role": "reward_layer",
                "reward_type": "souls",
                "frames": 12,
                "grid": [4, 3],
                "duration_sec": 0.65,
                "no_blood": True,
                "baked_hex": [HEX_PALETTE["soul_core"]],
            },
        },
        "budgets": {
            "draw_calls_per_effect": 1,
            "draw_calls_per_layer": 1,
            "max_draw_calls_enemy_death": 3,
            "triangles_per_effect": 2,
            "triangles_per_layer": 2,
            "max_triangles_enemy_death": 6,
            "battle_draw_calls_limit": 80,
            "atlas_vram_bytes": atlas_vram_bytes,
            "atlas_disk_bytes": atlas_disk_bytes,
            "total_game_fx_disk_bytes": total_disk_bytes,
            "particle_pool_low_quality": 40,
            "particle_pool_high_quality": 120,
        },
        "source_artifacts": source_files,
        "game_files": game_files,
    }
    prov_path = SRC_DIR / "provenance.json"
    prov_path.write_text(json.dumps(provenance, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return provenance


if __name__ == "__main__":
    repo_root = SRC_DIR.parents[2]
    target = repo_root / "game/assets/fx"
    produced = build(target)
    _build_source_sheets_and_review(target)
    print(f"Generated {len(produced)} game FX files in {target}")
