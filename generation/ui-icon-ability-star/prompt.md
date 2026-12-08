# ui-icon-ability-star

Создано Codex ImageGen (`image_gen.imagegen`) через codex-cli 0.171.0 29.11.2026 по разбору UI/UX S01d. Модель инструмент не сообщил. Эталоны — в `provenance.json`, поле `refs`.

## Задание Codex

```text
Use your image generation tool. Attached squad.webp is the reference Squad screen of the mobile game Soulmarked; attached controls.webp is its UI kit sheet (dark fantasy, hand-painted, matte, top-left light). On the ochre price buttons, small dark engraved marks precede the price (an up arrow for a level-up).
Task: paint one small UI icon — a solid four-pointed star (✦ shape, four long sharp rays with concave sides, rays vertical and horizontal) as a dark engraved umber mark (#3B220A to #5A3612 tones, subtle lighter bevel on the upper-left edges) meant to sit on an ochre button, meaning "this upgrade unlocks an ability". It must not look like a five-pointed star or a sparkle with extra rays.
Requirements: the star alone, centered, filling about 85% of a square canvas, truly transparent background (PNG with alpha), no button, no text, no glow, readable at 14 px.
Save as out/squad_ability_star.png in the current directory, write out/prompt.md with the exact image prompt and the tool name, and reply with the path.
```

## Запрос к генератору (отчёт Codex)

# Soulmarked ability star

Tool `image_gen.imagegen` (built-in image generation). Both calls used `transparent_background: true`.

## Generation prompt

```text
Generate a single square PNG game UI sprite for the mobile dark-fantasy game Soulmarked. The reference is the matte, hand-painted dark engravings on the ochre price buttons in the Squad screen and the controls kit, especially the dark up-arrow before a price. This new mark means “this upgrade unlocks an ability.”

Paint exactly one solid four-pointed star with the silhouette of ✦. Give it four long, sharp, equally prominent points aimed straight up, right, down, and left, connected by four smoothly concave edges. Use a substantial, solid center so all four rays read distinctly when the whole sprite is scaled to 14 × 14 px. Keep the silhouette clean, balanced, and aligned to both canvas axes. The star is centered on a square canvas, and its tip-to-tip width and height each cover approximately 85% of the canvas.

Render the star as a dark engraved umber mark, with a deep matte interior in #3B220A to #5A3612 tones. Add only a very narrow, subdued lighter umber bevel just inside the upper-left edges, consistent with top-left lighting. Keep the center dark and opaque, with very subtle hand-painted tonal variation. Front-facing and flat in silhouette.

Export the star by itself on genuine transparent alpha, including transparent space between the rays and outside all edges. No button, backing material, frame, outline, text, cast shadow, glow, extra rays, accents, or other marks. Exactly four sharp cardinal tips.
```

## Revision prompt

The revision used the first generated PNG as the reference image.

```text
Refine this single engraved Soulmarked UI star sprite for its final game export. Keep the existing hand-painted matte dark umber fill and the subtle narrow lighter umber bevel just inside the upper-left edge. Keep exactly four long points with smoothly concave edges and a solid center. Preserve the front-facing silhouette, with all tips at the cardinal directions and no diagonals. Give the four rays equal tip-to-center length.

The correction is tighter square framing. Enlarge the star about 10–12% relative to the canvas and re-center it precisely. Put the left and right tips at 7.5% and 92.5% of canvas width, and top and bottom tips at 7.5% and 92.5% of canvas height. The visible star itself should span 85% of both dimensions. Keep the rays clear and crisp when the entire square is resized to 14 × 14 pixels. Use dark umber in the #3B220A to #5A3612 range with the subdued top-left bevel.

Output one PNG with real transparency. All pixels beyond the antialiased star edge must be fully transparent. No background, button, checkerboard, outline, cast shadow, halo, glow, separate texture, extra marks, text, or other rays.
```
