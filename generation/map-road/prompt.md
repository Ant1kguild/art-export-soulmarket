# map-road

Бесшовная лента мощёной дороги для Line2D карты мира: обрезаны пустые поля сверху и снизу, ширина 1024.

Создано Codex ImageGen (image_gen.imagegen), codex-cli 0.171.0 30.11.2026 для рисованной карты мира S02 (решение владельца 7). Модель инструмент не сообщил. Код только режет, масштабирует и пережимает рисунок. Эталоны — поле `refs` в `provenance.json`.

## Дорога

### Задание Codex

```text
Use your image generation tool (image_gen). Do not write drawing code; only the image generator draws.

Task: paint a seamless horizontal ROAD STRIP texture for a scrolling world map: an old winding-trail road made of worn cobblestones and wet slate flagstones, seen from straight above.
Canvas: exactly 1536 x 512 pixels, PNG with a truly transparent background (alpha).
The road runs straight from the left edge to the right edge, horizontally centred, about 300 px wide (top to bottom). Its two long edges are soft and irregular: a few loose pebbles, a little dry grass and dirt crumbling into transparency — no hard straight border, no shadow line.
The left and right ends must be cut straight by the canvas edge and tile seamlessly when the strip is repeated end to end (same stone pattern rhythm, same brightness at both ends).
Stones: rounded grey-blue cobbles and flat slate slabs with darker mud between them, a few puddles, moss in cracks, light from the upper left. Medium-dark value so it reads on top of dark terrain, slightly lighter than the terrain.
Style: Soulmarked, a dark-fantasy idle mobile game. Hand-painted, matte, painterly brushwork, muted desaturated colors, soft light from the upper left, the same finish as the attached references.
The attached image is the world map screen of the game: copy the look of the cobblestone road in its lower middle part.
No text, no objects on the road, no frame, no perspective, no vanishing point, no outer shadow, no glow.

Save as out/road.png (with alpha) in the current directory (create out/ if needed). If the generator saves elsewhere, copy it to out/road.png. Then write out/prompt.md with the exact prompt and the tool/model name. Reply with the file path.
```

### Отчёт Codex с точным запросом генератору

### Road strip generation

- Tool `image_gen.imagegen` (built-in OpenAI ImageGen)
- Model ID unavailable in the tool response
- Reference `ref1_ref_map.png`
- `transparent_background` set to `true`

#### Exact prompt

```text
Create a single 1536×512 (exact 3:1 ratio) horizontally periodic, top-down cobblestone road strip game texture for Soulmarked, on a genuinely transparent PNG canvas. The attached world map screenshot is a reference for the stones and muted painterly finish of the road near the ford in its lower middle section. Render only the road as an isolated texture asset.

The first and last columns are adjacent pixels in this painting. Paint across that wrap as if both canvas sides were physically joined: rocks, cracks, mud, moss, and the irregular silhouettes of both shoulders continue without any straight vertical line, sudden tonal step, or alpha mismatch. The same partially cut stones appear on the two opposite sides, with the same color values and surface texture right up to the join. Keep aggregate exposure uniform over the strip and keep the two ends exactly flush with the canvas edges. Imagine the result repeated three times and make both joins visually invisible.

Place the road horizontally at the vertical center, with a mostly solid roadbed and irregular loose shoulders spanning about 300px from top to bottom including edge detail. Leave the space farther above and below completely empty with alpha exactly zero. The surface is orthographic old trail paving: mix worn rounded grey-blue cobbles and larger flat wet slate flagstones, dark muddy joints, a few shallow muted puddles and traces of moss. Use soft local upper-left light on stone surfaces and restrained wet highlights. Aim for matte hand-painted dark-fantasy game art with desaturated slate, quiet medium-dark values slightly lighter than dark terrain, and worn brushwork. A few small dry grass tufts, crumbs of soil and loose pebbles break up the two long edges and dissolve into transparency. No objects on the road, surroundings, UI, text, frame, background fill, outer shadow, halo, glow, perspective, or vanishing point.
```

#### PNG export

Trimmed three source columns from each end, then resized to 1536 × 512 with wrap-aware sampling. Alpha values of 1–2 on the 8-bit scale were cleared as matte noise.
