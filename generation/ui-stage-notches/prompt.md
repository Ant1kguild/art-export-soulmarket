# ui-stage-notches

Создано Codex ImageGen (`image_gen.imagegen`) через codex-cli 0.171.0 29.11.2026 по второму разбору UI S01d. Модель инструмент не сообщил. Эталоны — в `provenance.json`, поле `refs`.

## Задание Codex

```text
Use your image generation tool. Attached battle.webp is the reference battle screen of the mobile game Soulmarked; indicators.webp is its indicator sheet (dark fantasy, hand-painted, matte, top-left light). Under the stage number «124 ▶» the reference shows the stage progress as a row of slanted bone-colored bars ( / / / / ) — the current one glows gold — ending with a small skull for the boss stage.
Task: paint three separate small UI icons, each with its own image request, each a single slanted bar (tilted about 25° to the right, rounded ends, like a carved bone/stone peg), readable at 6×16 px:
1) out/stage_notch_done.png — passed stage: warm bone color (#D9C9A3) with darker edge.
2) out/stage_notch_current.png — current stage: bright glowing gold (#F2A93B) with a soft warm glow.
3) out/stage_notch_next.png — future stage: dark slate (#4A5A60) with a lighter thin edge, clearly dimmer.
Requirements: each bar alone, centered on a tall canvas of aspect 1:2 (for example 256×512), filling about 80% of the height, truly transparent background (PNG with alpha), no text.
Write out/prompt.md with the exact prompts and tool name, reply with the paths.
```

## Запрос к генератору (отчёт Codex)

# Soulmarked stage notch prompts

Tool `image_gen.imagegen` (built-in ImageGen). All six calls used `transparent_background: true`.

Each icon had a separate generation request and a separate refinement request. The first requests used `battle.webp` and `indicators.webp` in that order. The refinement requests each used only their corresponding first image as input. The PNGs in this directory are 256 × 512 exports of the refinements.

## `stage_notch_done.png`

### Generation

```text
Generate one original 2D raster UI icon for the Soulmarked dark-fantasy mobile game. Reference image 1 (battle.webp) shows the slanted stage progress pegs below “124 ▶”; use that row for the object and finish. Reference image 2 (indicators.webp) supplies the hand-painted, matte, carved-stone material and upper-left lighting. Paint just one slim carved peg with subtly rounded ends and a simple shallow bevel. Face-on view, almost vertical like a slash, with its top leaning right by 25 degrees from vertical. Keep a straight, uniform-width body about one sixth as thick as it is long. Use a few broad, low-noise shapes so the solid stroke remains easy to see at 6 × 16 pixels. Center the peg on a 1:2 portrait canvas, with its solid body taking up about 80% of the canvas height and clear transparent margins on every side.

Passed stage. Paint the face warm aged bone (#D9C9A3), with a narrow darker tan bevel on the lower-right edge and a restrained upper-left highlight. Matte, gently hand-painted surface. No glow.

Deliver an RGBA PNG with a fully transparent background around the peg and its glow, if any. No background fill, checkerboard pattern, cast shadow, plaque, skull, symbols, text, border, or other objects.
```

### Refinement

Input image `exec-f449d904-c907-4655-b067-67e274a5001a.png` from the generation above.

```text
Refine the referenced single hand-painted Soulmarked stage peg. Preserve its carved, subtly rounded ends, straight silhouette, and upper-left lighting. The main correction is its orientation and scale. On a 1:2 portrait canvas, place the center of the lower cap at about (17% of width, 86% of height) and the center of the upper cap at about (83% of width, 14% of height). This gives a 25-degree right lean from vertical, with the top visibly farther right. The solid peg should span from near 10% to near 90% of the canvas height, have an even thickness of roughly 19% of the canvas width, and be centered. It must read as a continuous diagonal stroke when downsampled to 6 by 16 pixels. Keep the hand-painted facets soft and broad.

Keep the painted bone face warm beige, targeted at #D9C9A3, with a narrow darker tan bevel on the lower right and a soft cream highlight on the upper left. No glow.

Render only the one peg as an RGBA PNG. Background pixels must be fully transparent, including the canvas edges, with genuine translucent falloff for the gold halo. No backdrop, dark shadow, checkerboard, words, or extra objects.
```

## `stage_notch_current.png`

### Generation

```text
Generate one original 2D raster UI icon for the Soulmarked dark-fantasy mobile game. Reference image 1 (battle.webp) shows the slanted stage progress pegs below “124 ▶”; use that row for the object and finish. Reference image 2 (indicators.webp) supplies the hand-painted, matte, carved-stone material and upper-left lighting. Paint just one slim carved peg with subtly rounded ends and a simple shallow bevel. Face-on view, almost vertical like a slash, with its top leaning right by 25 degrees from vertical. Keep a straight, uniform-width body about one sixth as thick as it is long. Use a few broad, low-noise shapes so the solid stroke remains easy to see at 6 × 16 pixels. Center the peg on a 1:2 portrait canvas, with its solid body taking up about 80% of the canvas height and clear transparent margins on every side.

Current stage. Paint the face bright glowing amber-gold (#F2A93B), with a warm pale-gold top-left highlight and a very compact, soft amber glow fading directly into transparency. Keep the solid silhouette sharply readable and confine the glow to the immediate edge.

Deliver an RGBA PNG with a fully transparent background around the peg and its glow, if any. No background fill, checkerboard pattern, cast shadow, plaque, skull, symbols, text, border, or other objects.
```

### Refinement

Input image `exec-1a6d9d73-1ba7-457d-bc94-ab583a545f35.png` from the generation above.

```text
Refine the referenced single hand-painted Soulmarked stage peg. Preserve its carved, subtly rounded ends, straight silhouette, and upper-left lighting. The main correction is its orientation and scale. On a 1:2 portrait canvas, place the center of the lower cap at about (17% of width, 86% of height) and the center of the upper cap at about (83% of width, 14% of height). This gives a 25-degree right lean from vertical, with the top visibly farther right. The solid peg should span from near 10% to near 90% of the canvas height, have an even thickness of roughly 19% of the canvas width, and be centered. It must read as a continuous diagonal stroke when downsampled to 6 by 16 pixels. Keep the hand-painted facets soft and broad.

Keep the painted face luminous golden amber, targeted at #F2A93B, with a pale-gold highlight. Make the soft warm gold halo compact and low-opacity, with the brightest pixels on the solid face. Avoid a strong red or burnt-orange cast.

Render only the one peg as an RGBA PNG. Background pixels must be fully transparent, including the canvas edges, with genuine translucent falloff for the gold halo. No backdrop, dark shadow, checkerboard, words, or extra objects.
```

## `stage_notch_next.png`

### Generation

```text
Generate one original 2D raster UI icon for the Soulmarked dark-fantasy mobile game. Reference image 1 (battle.webp) shows the slanted stage progress pegs below “124 ▶”; use that row for the object and finish. Reference image 2 (indicators.webp) supplies the hand-painted, matte, carved-stone material and upper-left lighting. Paint just one slim carved peg with subtly rounded ends and a simple shallow bevel. Face-on view, almost vertical like a slash, with its top leaning right by 25 degrees from vertical. Keep a straight, uniform-width body about one sixth as thick as it is long. Use a few broad, low-noise shapes so the solid stroke remains easy to see at 6 × 16 pixels. Center the peg on a 1:2 portrait canvas, with its solid body taking up about 80% of the canvas height and clear transparent margins on every side.

Future stage. Paint the face dark blue-gray slate (#4A5A60), with a fine lighter slate bevel along the upper-left edge. Keep the whole peg clearly dim, with a quiet matte surface and just enough definition to read against a dark stage plaque. No glow.

Deliver an RGBA PNG with a fully transparent background around the peg and its glow, if any. No background fill, checkerboard pattern, cast shadow, plaque, skull, symbols, text, border, or other objects.
```

### Refinement

Input image `exec-a69c21c2-5c9d-4e02-bba9-6521d127c65b.png` from the generation above.

```text
Refine the referenced single hand-painted Soulmarked stage peg. Preserve its carved, subtly rounded ends, straight silhouette, and upper-left lighting. The main correction is its orientation and scale. On a 1:2 portrait canvas, place the center of the lower cap at about (17% of width, 86% of height) and the center of the upper cap at about (83% of width, 14% of height). This gives a 25-degree right lean from vertical, with the top visibly farther right. The solid peg should span from near 10% to near 90% of the canvas height, have an even thickness of roughly 19% of the canvas width, and be centered. It must read as a continuous diagonal stroke when downsampled to 6 by 16 pixels. Keep the hand-painted facets soft and broad.

Keep the matte dark slate face centered on #4A5A60, with a fine cool lighter edge on the upper left. It should be noticeably dimmer than bone and gold, but distinct on a #263536 UI plaque. No glow.

Render only the one peg as an RGBA PNG. Background pixels must be fully transparent, including the canvas edges, with genuine translucent falloff for the gold halo. No backdrop, dark shadow, checkerboard, words, or extra objects.
```
