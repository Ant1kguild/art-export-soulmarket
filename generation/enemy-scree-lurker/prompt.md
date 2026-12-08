# enemy-scree-lurker

Создано Codex ImageGen (`image_gen.imagegen`) через codex-cli 0.171.0 29.11.2026 по разбору UI/UX S01d. Модель инструмент не сообщил. Эталоны — в `provenance.json`, поле `refs`.

## Задание Codex

```text
Use your image generation tool. Attached image ref.webp is the reference battle screen of the mobile game Soulmarked (dark fantasy, hand-painted, matte, top-left light).
Task: paint the enemy creature from the center of the reference — a squat golem built of stacked flat slate slabs, with a glowing amber eye slit, standing in shallow water — as a standalone game sprite.
Requirements: the creature alone, full silhouette, three-quarter front view facing left-front like the reference, truly transparent background (PNG with alpha), no water, no ground, no shadow plate, no text. Same painterly style, palette and lighting as the reference, crisp edges, readable at 300 px. Square canvas, the creature fills about 90% of the width.
Save the final image as out/scree_lurker.png (PNG with transparency) in the current directory. Then write out/prompt.md with the exact image prompt you sent to the image tool and the model/tool name, and reply with the file paths.
```

## Запрос к генератору (отчёт Codex)

# Scree Lurker image generation

Tool — OpenAI’s built-in `image_gen.imagegen` (ImageGen). The tool did not report a model version.

Reference image — `ref.webp`

`transparent_background` — `true`

## Exact image prompt

```text
Paint a single transparent game sprite of the slate golem in the center of the supplied Soulmarked battle screen. Use the image only as a reference for the creature's design, pose, palette, and style.

Match its very low, broad, squat silhouette. Build it from large, stacked, flat slate slabs with chipped edges and broad faces. Keep the two wide, asymmetrical shoulder slabs, the small wedge-shaped head tucked low between them, the single narrow glowing amber eye slit, the broad low chest, the heavy slab forearms reaching down on each side, and the two short blocky feet. Show a three-quarter front view facing toward the viewer's left, as in the reference. Paint the full silhouette, including the slightly rounded foot and forearm bases that are obscured by shallow water in the reference.

Use the reference's hand-painted, matte dark-fantasy look. Paint muted blue-gray, green-gray, and charcoal slate, with warm sandy highlights from the upper left and cool shadows between the slabs. Keep the amber glow tight to the eye slit. Use clear large shapes and crisp silhouette edges that remain readable when the square sprite is displayed at 300 px.

Center the entire creature on a square canvas. It should fill about 90% of the canvas width with clear margins and no cropping. Deliver a genuine alpha-transparent PNG. Everything outside the creature must be fully transparent. Include no water, reflections, ground, base, shadow plate, cast shadow, scenery, floating debris, UI, text, or watermark.
```
