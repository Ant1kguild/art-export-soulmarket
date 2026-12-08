# return-map

Два рисунка для фона окна «Возвращение» (правка A1/A8 обзора владельца 04.12.2026): лист карты на пергаменте и карта Сухого брода для блока «Ford». Создано Codex ImageGen (image_gen.imagegen), codex-cli 0.171.0, 04.12.2026. Модель инструмент не сообщил. Код только масштабирует, кадрирует и пережимает рисунок в WebP quality 82 (`Pillow` LANCZOS). Исходные PNG лежат в `sources/` без потерь (WebP lossless).

Обработка: `sheet.png` 941×1672 → `return_map_sheet.webp` 1080×1920; `ford.png` 1437×1100 → ширина 1344, центральная обрезка по высоте до 1024 → `return_map_ford.webp`. Сцену `return.tscn` рисунок не меняет: подключает другой исполнитель. Клиент кадрирует лист `cover` (390×844 теряет ≈10% с каждого бока), у карты брода по краям накладывается альфа-маска.

Эталоны: `game/assets/map/tile_dry_ford.webp`, `docs/ui/baseline/screens/S02/map.webp`, `game/assets/map/road.webp` (лист, в этом порядке, PNG-копии); для карты брода — `sources/sheet.webp` и `game/assets/art/dry-ford/landscape.webp`.

## Лист карты (`return_map_sheet`)

Отчёт Codex:

# Image generation request 1

Tool `image_gen.imagegen` (built-in).

Settings supplied to the tool:

```json
{
  "transparent_background": false,
  "referenced_image_paths": [
    "/private/tmp/claude-501/s/256558978345/scratchpad/a8/sheet/tile_dry_ford.png",
    "/private/tmp/claude-501/s/256558978345/scratchpad/a8/sheet/map.png",
    "/private/tmp/claude-501/s/256558978345/scratchpad/a8/sheet/road.png"
  ]
}
```

Portrait dimensions were requested in the prompt. The built-in tool exposes no separate size setting.

Exact prompt:

```text
Generate one fully opaque portrait PNG game-window background, 1080 × 1920 if supported, otherwise the nearest available portrait size to 9:16. Paint an old hand-drawn fantasy map of the Soulmarked world on an unrolled scroll, seen straight from above. The scroll fills the canvas. Keep it calm and quiet for game text overlays.

Use the three attached images only as visual references, in this order. Image 1, tile_dry_ford.png, defines the restrained painterly manner and dry-ford details. Image 2, map.png, defines the dark-fantasy art finish and mood. Image 3, road.png, defines the shape and texture of the natural stone paving. Translate these cues into faint hand-drawn cartography on parchment. Invent a fresh composition. Do not copy any reference layout, UI, text, or terrain composition.

Worn warm bone-tone parchment, base #B5A98A, with all parchment highlights at or below #CFC3A4. Use soft stains, fine fibres, a few old fold creases and slight sun fading. The parchment extends past both side edges and has no visible left or right edge. Keep important detail clear of the outer 12% on each side. At the extreme top and bottom, wind the sheet around two dark wooden rollers with iron end caps and a dark curl of paper. Confine each roller and paper curl to its own outer 5% of the canvas height. Give each roll a soft shadow on the parchment. Soft upper-left light and a matte hand-painted finish.

In thin faded ink #2A2620 and pale washes of slate #4A5560, clay #D9D2C3 and ochre #B7863F, suggest a dry river crossing with a winding stone road trending from lower left to upper right. Draw small hills, reed tufts, scattered stones, tiny dotted route markers, a faint unlettered compass rose in the lower right, and a few non-letter ink flourishes. Dilute all cartography to about 10–15% contrast against the local parchment. Let the road become nearly imperceptible where it crosses the text-safe area. Preserve almost plain parchment from y=5% to y=14% beneath the top roller. Between y=22% and y=88%, preserve an almost plain central vertical band from x=20% to x=80%, with only very faint texture. Confine more legible map detail to the margins and lower area. No readable text, letters, numbers, place names, frame, border, vignette, buttons, UI, icons, characters, creatures, or glow.
```

Generated PNG: 941 × 1672 pixels, RGB, fully opaque. Copied at its native size.


## Карта брода (`return_map_ford`)

Отчёт Codex:

# Image generation request

Tool `image_gen__imagegen` (`image_gen.imagegen`)

## Settings

- `transparent_background` = `false`
- `referenced_image_paths` in order
  1. `/private/tmp/claude-501/s/256558978345/scratchpad/a8/ford/sheet.png`
  2. `/private/tmp/claude-501/s/256558978345/scratchpad/a8/ford/landscape.png`
- Dimensions requested in the prompt. The tool has no separate dimension setting.

## Exact prompt

```text
Use the attached references in this order: (1) sheet.png, the parchment sheet to match, and (2) landscape.png, the old landscape painting that this map replaces, showing the same objects. Output a single landscape 1344 x 1024 px image if supported, otherwise use the available landscape size closest to that aspect ratio.

Paint a landscape-format inset illustration, exactly 1344 x 1024 px, fully opaque, in the manner of an ink-and-wash fantasy map: the Dry Ford, a dried-up river crossing, drawn on the same parchment as the first attachment (same tone #B5A98A and fibres). A bird's-eye view slightly from the side: a wide pale gravel riverbed with a few shallow cold puddles, dark slate ledges on the left, a big flat boulder and reed clumps on the right, a half-sunk old boat plank, a winding stone road crossing the middle from left to right with a small dotted path continuing out of the right edge. Ink contours in #2A2620 and soft washes (slate #4A5560, clay #D9D2C3, ochre #B7863F), moderate contrast. The empty centre third, about 40% of the width and 50% of the height, stays calm low-contrast ground with no objects, because the game puts a round stone medallion and a number there. All four edges dissolve softly into plain parchment colour over about 12% of the width (no frame, no border, no hard edge). No text, no letters, no numbers, no compass, no UI, no characters, no creatures, no glow. Hand-painted, matte, painterly, soft light from the upper left, the same finish as the attached references.
```

## Output

The generator returned a 1437 × 1095 px PNG with no alpha channel. The file was copied at its generated size.

