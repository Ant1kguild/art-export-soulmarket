# ui-price-marks-arrows

Создано Codex ImageGen (`image_gen.imagegen`) через codex-cli 0.171.0 29.11.2026 по второму разбору UI S01d. Модель инструмент не сообщил. Эталоны — в `provenance.json`, поле `refs`.

## Задание Codex

```text
Use your image generation tool. Attached squad.webp is the reference Squad screen of the mobile game Soulmarked (dark fantasy, hand-painted, matte, top-left light); controls.webp is its UI kit. On the ochre price buttons a dark engraved mark precedes the price.
Task: paint two separate small UI icons, each with its own image request, meant to sit on an ochre (#CD954E) button and read at 14–16 px:
1) out/price_up_arrow.png — a bold upward arrow (level up), dark umber body (#3B220A), with a thin light bone-colored outline/rim (#F3DFB0) around the whole silhouette for readability, subtle bevel.
2) out/price_ability_star.png — a four-pointed star (✦ shape: four long rays with concave sides, not five points), same dark umber body with the same thin light bone outline.
Requirements: each icon alone, centered, about 85% of a square canvas, truly transparent background (PNG with alpha), no button, no text, no glow.
Write out/prompt.md with the exact prompts and the tool name, reply with the paths.
```

## Запрос к генератору (отчёт Codex)

# Soulmarked price icon prompts

Tool `image_gen.imagegen` (built-in ImageGen). Each icon was generated and revised in its own request with `transparent_background: true`.

## `price_up_arrow.png`

### Initial request

References `squad.webp` and `controls.webp`, in that order.

~~~text
Create a single isolated price-button UI icon for Soulmarked, a hand-painted dark fantasy mobile game. Use squad.webp (the first image) as the reference for the engraved price marks on the ochre Squad buttons and controls.webp (the second image) as the reference for matte surfaces and soft top-left lighting. Use the references for finish and visual weight. The icon will be placed on an ochre (#CD954E) button and must read at 14–16 px. Render a dark umber (#3B220A) face and a thin, continuous light bone (#F3DFB0) rim around the entire outer silhouette, about one screen pixel at the intended size. Keep the body dark and solid. Use a very subtle, shallow matte bevel with light from the upper left, and crisp edges. Center the mark alone in a square canvas. Its maximum extent, including the rim, should be about 85% of the canvas, with balanced transparent padding. Output a PNG with a genuinely transparent alpha background. The only visible pixels belong to the icon. No button, backing plate, coin, text, glow, halo, or cast shadow.

Draw one bold, straight upward level-up arrow. Use a broad triangular arrowhead with clear shoulders and a thick, short rectangular stem. The upright silhouette should be simple, solid, and horizontally symmetric, with enough dark area in the stem and head to remain clear at 14–16 px.
~~~

### Revision used for delivery

Reference `price_up_arrow` from the initial request.

~~~text
Revise the attached Soulmarked upward level-up arrow UI asset for a final display size of just 14–16 pixels on an ochre (#CD954E) price button. Keep its silhouette, dark umber (#3B220A) center, matte hand-painted finish, and subtle top-left bevel. Keep the broad triangular arrowhead and the thick rectangular stem, with horizontal symmetry.

The edge needs to stay visibly bone-colored even at 14 px. Replace the hairline rim with a single sharply defined, continuous, near-flat light bone (#F3DFB0) outline, about 5% of canvas width in thickness (roughly 50–55 pixels on a 1024-pixel master, or 0.8 screen px at 16 px). Keep this stroke bright and consistent on every side and use approximately triple the edge thickness of the reference. The dark fill should still occupy most of the shape. Keep the bevel inside the fill and subdued. Center the silhouette, with the outer rim spanning 85% of the square canvas along its largest dimension, leaving 7.5% transparent margin per side on that axis. Export one standalone square PNG with fully transparent alpha outside the sharp contour. No cast shadow, halo, outer edge fringe, glow, button, background, extra symbols, or text.
~~~

## `price_ability_star.png`

### Initial request

References `squad.webp` and `controls.webp`, in that order.

~~~text
Create a single isolated price-button UI icon for Soulmarked, a hand-painted dark fantasy mobile game. Use squad.webp (the first image) as the reference for the engraved price marks on the ochre Squad buttons and controls.webp (the second image) as the reference for matte surfaces and soft top-left lighting. Use the references for finish and visual weight. The icon will be placed on an ochre (#CD954E) button and must read at 14–16 px. Render a dark umber (#3B220A) face and a thin, continuous light bone (#F3DFB0) rim around the entire outer silhouette, about one screen pixel at the intended size. Keep the body dark and solid. Use a very subtle, shallow matte bevel with light from the upper left, and crisp edges. Center the mark alone in a square canvas. Its maximum extent, including the rim, should be about 85% of the canvas, with balanced transparent padding. Output a PNG with a genuinely transparent alpha background. The only visible pixels belong to the icon. No button, backing plate, coin, text, glow, halo, or cast shadow.

Draw one bold four-pointed ability star in the shape of ✦. It has exactly four long tapered points, one each at top, right, bottom, and left, separated by four smoothly concave sides. Keep the core substantial, the rays distinct at 14–16 px, and the single dark silhouette free of internal markings. Do not draw a fifth point, diagonal points, or extra sparkles.
~~~

### Revision used for delivery

Reference `price_ability_star` from the initial request.

~~~text
Revise the attached Soulmarked four-pointed ability star UI asset for a final display size of just 14–16 pixels on an ochre (#CD954E) price button. Keep its silhouette, dark umber (#3B220A) center, matte hand-painted finish, and subtle top-left bevel. Keep exactly four tapered cardinal points and four concave sides. Slightly broaden the rays near the core for legibility while keeping their long pointed tips.

The edge needs to stay visibly bone-colored even at 14 px. Replace the hairline rim with a single sharply defined, continuous, near-flat light bone (#F3DFB0) outline, about 5% of canvas width in thickness (roughly 50–55 pixels on a 1024-pixel master, or 0.8 screen px at 16 px). Keep this stroke bright and consistent on every side and use approximately triple the edge thickness of the reference. The dark fill should still occupy most of the shape. Keep the bevel inside the fill and subdued. Center the silhouette, with the outer rim spanning 85% of the square canvas along its largest dimension, leaving 7.5% transparent margin per side on that axis. Export one standalone square PNG with fully transparent alpha outside the sharp contour. No cast shadow, halo, outer edge fringe, glow, button, background, extra symbols, or text.
~~~

The revised images were exported as 1024 × 1024 RGBA PNGs. The canvas was centered on the visible silhouette, with the longest dimension set to about 85% of the canvas. Alpha values below 8/255 were cleared during export.
