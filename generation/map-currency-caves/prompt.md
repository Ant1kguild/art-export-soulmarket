# map-currency-caves

Валютные пещеры карты (GDD 02 П6, П7): Логово кристального вора и Шахта Золотожила, в одной манере с пещерами сокровищ и сюжетной (они переданы генератору как эталон).

Создано Codex ImageGen (image_gen.imagegen), codex-cli 0.171.0 01.12.2026 для карты мира S02 (решение владельца о валютных пещерах). Модель инструмент не сообщил. Код только режет, масштабирует и пережимает рисунок. Эталоны — поле `refs` в `provenance.json`.

## Валютные пещеры

### Задание Codex

```text
Use your image generation tool (image_gen). Do not write drawing code; only the image generator draws.

Generate TWO separate images: map vignettes that stand next to the road on a painted world map, in the SAME family as the two attached cave vignettes (ref1_treasure_cave.png and ref2_story_cave.png): same high bird's-eye 3/4 view from above, same rock material, palette, brushwork, lighting from the upper left, same scale and the same compact "island" composition with soft edges fading into transparency at the base. Pass ref1_treasure_cave.png to the generator as the style reference for both.

1) out/thief_den.png — THIEF'S DEN (lair of a crystal thief, a currency cave). Canvas 1024 x 1024, PNG with a truly transparent background (alpha). A low dark rocky burrow among broken boulders with a narrow crawl-hole entrance; around the entrance a small scattered stash of glowing teal-cyan crystals (#3FC7C0), a torn leather sack spilling crystal shards, a few scratch marks on the rock and a tiny lantern. The crystals are the brightest accent and must read clearly at small size. The vignette occupies about 85% of the canvas, centred.

2) out/goldvein_mine.png — GOLDVEIN MINE (a currency cave). Same canvas and composition. A mine entrance cut into a dark rock outcrop, framed by old wooden mine timbers (two posts and a lintel), a rusty minecart on a short rail track in front, thick veins of raw gold running through the rock face around the entrance, a few gold nuggets in the cart. Warm gold #E0A53A is the accent. The vignette occupies about 85% of the canvas, centred.

Both: hand-painted, matte, dark fantasy, muted colours like the references, dark enough to sit on dark terrain, a clear readable silhouette at 110 px. No text, no frames, no UI, no characters or creatures, no outline, no drop shadow outside the silhouette.

Save both files in out/ (create it if needed); copy them there if the generator saved elsewhere. Then write out/prompt.md with the exact prompts and the tool/model name. Reply with the file paths.
```

### Отчёт Codex с точным запросом генератору

### Currency cave generation prompts

Tool `image_gen.imagegen` (built-in OpenAI image generator). The tool response did not identify a backend model version.

Both calls used `transparent_background: true` and passed `ref1_treasure_cave.png` as the style reference.

#### `out/thief_den.png`

```text
Create a single standalone, hand-painted dark-fantasy game map vignette to stand beside the road on a painted world map. Use the attached ref1_treasure_cave.png as the style reference. Match its high bird’s-eye three-quarter camera, scale, angular fractured slate-gray rock, muted moss and earth tones, matte painterly brushwork, and soft upper-left lighting. Match its compact island silhouette, with an irregular rocky ground apron and small base-edge details fading softly into real transparency. Center the island on a square 1024 × 1024 canvas, about 85% of the canvas across its widest dimension, with clear transparent margins on all sides. Output one RGBA PNG with a genuine alpha channel and a fully transparent background.

Subject: Thief’s Den, the lair of a crystal thief. A low, dark rocky burrow among broken boulders, with a narrow crawl-hole entrance visible from above. Beside the mouth, place a small scattered stash of glowing teal-cyan crystals (#3FC7C0), including a torn leather sack spilling several distinct crystal shards. Add a few scratch marks etched in the rock and a tiny, subdued lantern. Keep the crystals the brightest accent and clearly readable at 110 px, with any reflected cyan confined to nearby surfaces.

Keep the overall value range muted and dark to sit naturally on dark terrain. Group the entrance and accent into strong simple shapes, with a clear silhouette at 110 px. No text, lettering, frames, UI, characters, creatures, outlines, exterior drop shadow, backdrop, or rendered checkerboard.
```

#### `out/goldvein_mine.png`

```text
Create a single standalone, hand-painted dark-fantasy game map vignette to stand beside the road on a painted world map. Use the attached ref1_treasure_cave.png as the style reference. Match its high bird’s-eye three-quarter camera, scale, angular fractured slate-gray rock, muted moss and earth tones, matte painterly brushwork, and soft upper-left lighting. Match its compact island silhouette, with an irregular rocky ground apron and small base-edge details fading softly into real transparency. Center the island on a square 1024 × 1024 canvas, about 85% of the canvas across its widest dimension, with clear transparent margins on all sides. Output one RGBA PNG with a genuine alpha channel and a fully transparent background.

Subject: Goldvein Mine. A dark mine entrance cut into a fractured rock outcrop and framed by old wooden mine timbers, with two upright posts supporting one lintel. Park a rusty minecart with a few raw gold nuggets on a short rail track extending from the opening across the compact rocky base. Show thick veins of raw gold embedded in the exposed rock face around the opening. Use warm gold (#E0A53A) as the concentrated accent, with the mine framing and cart distinct at 110 px.

Keep the overall value range muted and dark to sit naturally on dark terrain. Group the entrance and accent into strong simple shapes, with a clear silhouette at 110 px. No text, lettering, frames, UI, characters, creatures, outlines, exterior drop shadow, backdrop, or rendered checkerboard.
```
