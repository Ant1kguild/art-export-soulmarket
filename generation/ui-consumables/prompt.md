# ui-consumables

Создано Codex ImageGen (`image_gen.imagegen`) через codex-cli 0.171.0 29.11.2026 по разбору UI/UX S01d. Модель инструмент не сообщил. Эталоны — в `provenance.json`, поле `refs`.

## Задание Codex

```text
Use your image generation tool. Attached ref.webp is the reference "daily boss" screen of the mobile game Soulmarked; its bottom row shows five consumable item icons on square slate tiles: (1) a burning hand with flames (Mark Fury), (2) a dark round glass flask with a cork and fuse (bomb flask, −18% health), (3) a curved ivory war horn (summon squad), (4) a circle of broken rune stones (rune ward), (5) an old brass hourglass (time). Attached controls.webp is the UI kit sheet for style.
Task: paint these five item icons as separate game icons, each the object alone, no tile, no frame, no number badge, no text, truly transparent background (PNG with alpha), centered, filling about 85% of a square canvas, same hand-painted matte style, palette and top-left light as the references, readable at 48 px.
Generate each icon with a separate image request. Save them as out/consumable_mark_fury.png, out/consumable_bomb_flask.png, out/consumable_war_horn.png, out/consumable_rune_ward.png, out/consumable_hourglass.png. Then write out/prompt.md with the exact prompt of each request and the model/tool name, and reply with the file paths.
```

## Запрос к генератору (отчёт Codex)

# Soulmarked consumable icon prompts

Tool `image_gen.imagegen` (built-in ImageGen). The tool did not report a model ID.

The five requests each used `ref.webp` and `controls.webp` in that order and set `transparent_background` to `true`.

## `consumable_mark_fury.png`

```text
Use case: stylized-concept. Asset type: a single finished consumable icon for Soulmarked's mobile game UI.

Input image 1 (ref.webp) is the daily boss screen. Use only the corresponding item motif in its bottom row as the shape, materials and palette reference. Input image 2 (controls.webp) is the style reference for the kit's hand-painted matte rendering, subdued mineral palette and warm top-left lighting.

First item in the bottom row. Paint the Mark Fury emblem as an upright open hand, palm facing the viewer and fingers spread, with a bold dark circular mark in the palm. The warm honey-ivory hand is surrounded by a compact set of painted yellow, orange and ember-red flame tongues that rise behind and between the fingers. Keep the hand and its palm mark immediately recognizable at 48 px, with the tallest flame above the fingertips and a clean short wrist at the bottom.

Paint with broad faceted strokes, tactile matte surfaces, restrained weathering, simple internal shapes and clear value separation. Match the references' compact hand-painted dark-fantasy icon style. Light comes from the top left. Design the silhouette and major internal features to read in a 48 px downsample.

Output one single object cutout, optically centered on a square canvas, the longest silhouette dimension about 85% of the canvas. Leave an even transparent margin and keep every part inside the canvas. Use a genuine transparent background with alpha, including gaps in the silhouette. No checkerboard painted into the image, tile, backdrop, frame, badge, digits, text, watermark, ground plane, external shadow or floating decoration.
```

## `consumable_bomb_flask.png`

```text
Use case: stylized-concept. Asset type: a single finished consumable icon for Soulmarked's mobile game UI.

Input image 1 (ref.webp) is the daily boss screen. Use only the corresponding item motif in its bottom row as the shape, materials and palette reference. Input image 2 (controls.webp) is the style reference for the kit's hand-painted matte rendering, subdued mineral palette and warm top-left lighting.

Second item in the bottom row. Paint a single squat, dark round smoked-glass flask with a broad circular belly, a short narrow neck, an obvious cork and one short bent braided fuse protruding up and to the right from the cork. Show a dark granular fill in the bottom of the bottle. Use muted warm bronze along the lip, a broad warm upper-left reflection, cool charcoal-gray on the far side and a weighty flat glass foot. Readability comes from the round body and distinct cork-and-fuse silhouette.

Paint with broad faceted strokes, tactile matte surfaces, restrained weathering, simple internal shapes and clear value separation. Match the references' compact hand-painted dark-fantasy icon style. Light comes from the top left. Design the silhouette and major internal features to read in a 48 px downsample.

Output one single object cutout, optically centered on a square canvas, the longest silhouette dimension about 85% of the canvas. Leave an even transparent margin and keep every part inside the canvas. Use a genuine transparent background with alpha, including gaps in the silhouette. No checkerboard painted into the image, tile, backdrop, frame, badge, digits, text, watermark, ground plane, external shadow or floating decoration.
```

## `consumable_war_horn.png`

```text
Use case: stylized-concept. Asset type: a single finished consumable icon for Soulmarked's mobile game UI.

Input image 1 (ref.webp) is the daily boss screen. Use only the corresponding item motif in its bottom row as the shape, materials and palette reference. Input image 2 (controls.webp) is the style reference for the kit's hand-painted matte rendering, subdued mineral palette and warm top-left lighting.

Third item in the bottom row. Paint one curved ivory war horn in three-quarter view, sweeping from a narrow mouthpiece at lower left to a large flared open bell at upper right. Use warm weathered ivory and ochre with a few broad worn bronze or leather bands that follow the curve. The bell has a clearly visible dark interior and a thick pale rim catching the top-left light. Keep the silhouette distinctly curved and recognizable at 48 px.

Paint with broad faceted strokes, tactile matte surfaces, restrained weathering, simple internal shapes and clear value separation. Match the references' compact hand-painted dark-fantasy icon style. Light comes from the top left. Design the silhouette and major internal features to read in a 48 px downsample.

Output one single object cutout, optically centered on a square canvas, the longest silhouette dimension about 85% of the canvas. Leave an even transparent margin and keep every part inside the canvas. Use a genuine transparent background with alpha, including gaps in the silhouette. No checkerboard painted into the image, tile, backdrop, frame, badge, digits, text, watermark, ground plane, external shadow or floating decoration.
```

## `consumable_rune_ward.png`

```text
Use case: stylized-concept. Asset type: a single finished consumable icon for Soulmarked's mobile game UI.

Input image 1 (ref.webp) is the daily boss screen. Use only the corresponding item motif in its bottom row as the shape, materials and palette reference. Input image 2 (controls.webp) is the style reference for the kit's hand-painted matte rendering, subdued mineral palette and warm top-left lighting.

Fourth item in the bottom row. Paint an irregular circle made of roughly nine visibly separate, chipped gray slate rune-stone fragments as one ward icon. Follow the broken-circle silhouette in the reference, varying larger angular blocks and smaller shards, with a distinct gap between neighboring stones. Keep the ring center and gaps fully transparent. A few worn, shallow geometric rune cuts in the larger stones are material details. Cool gray stone, warm-gray lit facets at upper left, charcoal facets at lower right, no magical glow.

Paint with broad faceted strokes, tactile matte surfaces, restrained weathering, simple internal shapes and clear value separation. Match the references' compact hand-painted dark-fantasy icon style. Light comes from the top left. Design the silhouette and major internal features to read in a 48 px downsample.

Output one single object cutout, optically centered on a square canvas, the longest silhouette dimension about 85% of the canvas. Leave an even transparent margin and keep every part inside the canvas. Use a genuine transparent background with alpha, including gaps in the silhouette. No checkerboard painted into the image, tile, backdrop, frame, badge, digits, text, watermark, ground plane, external shadow or floating decoration.
```

## `consumable_hourglass.png`

```text
Use case: stylized-concept. Asset type: a single finished consumable icon for Soulmarked's mobile game UI.

Input image 1 (ref.webp) is the daily boss screen. Use only the corresponding item motif in its bottom row as the shape, materials and palette reference. Input image 2 (controls.webp) is the style reference for the kit's hand-painted matte rendering, subdued mineral palette and warm top-left lighting.

Fifth item in the bottom row. Paint one standing medieval hourglass with broad, thick, slightly faceted caps and two visible supports made of old matte brass. Show the hourglass-shaped glass vessel clearly, with warm ochre sand visible against the darker interior, a narrow throat, a little falling sand and a small mound below. Use warm brass and ivory highlights at upper left and umber shadow at lower right. Keep the hourglass silhouette upright, compact and legible at 48 px.

Paint with broad faceted strokes, tactile matte surfaces, restrained weathering, simple internal shapes and clear value separation. Match the references' compact hand-painted dark-fantasy icon style. Light comes from the top left. Design the silhouette and major internal features to read in a 48 px downsample.

Output one single object cutout, optically centered on a square canvas, the longest silhouette dimension about 85% of the canvas. Leave an even transparent margin and keep every part inside the canvas. Use a genuine transparent background with alpha, including gaps in the silhouette. No checkerboard painted into the image, tile, backdrop, frame, badge, digits, text, watermark, ground plane, external shadow or floating decoration.
```
