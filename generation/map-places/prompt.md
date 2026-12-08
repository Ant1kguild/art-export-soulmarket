# map-places

Особые места карты: пещера сокровищ, сюжетная пещера и ворота великого босса.

Создано Codex ImageGen (image_gen.imagegen), codex-cli 0.171.0 30.11.2026 для рисованной карты мира S02 (решение владельца 7). Модель инструмент не сообщил. Код только режет, масштабирует и пережимает рисунок. Эталоны — поле `refs` в `provenance.json`.

## Пещеры

### Задание Codex

```text
Use your image generation tool (image_gen). Do not write drawing code; only the image generator draws.

Generate TWO separate images, map vignettes that stand next to the road on a painted world map (same high bird's-eye 3/4 view from above as a fantasy board-game map).

1) out/treasure_cave.png — TREASURE CAVE. Canvas 1024 x 1024, PNG with a truly transparent background (alpha). A small rocky hill of dark wet slate with a dark cave mouth facing the viewer; inside the mouth an old iron-bound wooden treasure chest, a heap of gold coins and a warm gold glint spilling out onto the stones in front. A few pebbles and dry grass at the foot. The vignette is one compact island object occupying about 85% of the canvas, centred, with soft natural edges fading into transparency at the base (no square ground patch).
2) out/story_cave.png — STORY CAVE. Same canvas, view and size. Pass image 1 to the generator as the reference so the rock and lighting match. A hillside cave entrance framed by an ancient carved stone archway with worn runes, a broken wooden mill wheel and old sacks leaning beside it, a faint pale violet light deep inside the cave, a few candles on the threshold. Compact island object, about 85% of the canvas, soft edges into transparency.

Both: Style: Soulmarked, a dark-fantasy idle mobile game. Hand-painted, matte, painterly brushwork, muted desaturated colors, soft light from the upper left, the same finish as the attached references. Dark enough to sit on dark terrain, with a clear readable silhouette at 110 px size. No text, no frames, no UI, no characters, no outline, no drop shadow outside the silhouette.
The attached image is the game's world map screen (its cave plaque shows the cave idea and the painting manner).

Save both files in out/ (create it if needed); copy them there if the generator saved elsewhere. Then write out/prompt.md with the exact prompts and the tool/model name. Reply with the file paths.
```

### Отчёт Codex с точным запросом генератору

### Soulmarked cave prompts

Both images were generated with the built-in OpenAI ImageGen tool (`image_gen__imagegen`). The tool did not report a model identifier. Both calls used `transparent_background: true`.

#### Treasure cave

Input image 1 was `ref1_ref_map.png`, the supplied world-map screenshot.

```text
Use case: stylized-concept.
Create one production-ready painted map vignette for Soulmarked, a dark-fantasy idle mobile game. The attached world-map screenshot is a reference for the matte painted finish, subdued color palette, and cave concept on the plaque. Paint only the freestanding terrain object.

A small rocky hill made of dark wet slate, with a large, deeply shadowed cave mouth facing the viewer and the top and flanks of the hill visibly seen from a high bird's-eye three-quarter angle. Just inside the mouth, show a weathered iron-bound wooden treasure chest and a distinct heap of gold coins. A restrained warm glint from the treasure spills onto the stones immediately in front. Add just a few pebbles and tufts of dry grass at the foot.

The asset is a single compact, centered island on a square 1024 × 1024 PNG canvas, filling about 85 percent of the canvas while leaving transparent clearance on every side. The irregular base hugs the foot of the hill and tapers naturally into alpha through sparse grass and soft painted edges. Use a genuinely transparent background with zero-alpha empty space all around. Keep the cave mouth and treasure distinct in silhouette and value at a 110-pixel display size against dark painted terrain.

Match the hand-painted world-map finish with visible matte brushwork, muted desaturated charcoal and blue-gray slate, restrained highlights, and soft light from the upper left. Use the high three-quarter overhead angle of a painted fantasy board-game map. No road, distant scenery, square ground patch, platform, checkerboard, text, letters, frames, UI, people, cartoon contour, or drop shadow outside the silhouette.
```

#### Story cave

Input image 1 was the original generated treasure cave, `exec-c6df0c12-4ce0-47d7-8b8a-a445dd68853e.png`, before resizing and padding.

```text
Use case: stylized-concept.
Create one new production-ready painted map vignette for Soulmarked, a dark-fantasy idle mobile game. Input image 1 is the generated Treasure Cave. Reuse its high bird's-eye three-quarter camera, scale, dark wet slate, subdued color palette, matte brushwork, and soft upper-left lighting. Its subject is a style reference for a companion asset.

Paint a small hillside cave entrance framed by an ancient carved stone archway cut into the same dark slate. Show a few worn, shallow runic marks carved into the arch stones as weathered ornament, with no readable words. Place a broken wooden mill wheel and a pair of battered old sacks leaning beside the entrance. Deep in the largely dark opening, show a faint pale violet light. Place a few small lit candles on the threshold. Give the arch and wheel distinct readable shapes at a 110-pixel display size against dark painted terrain.

The asset is a single compact, centered island on a square 1024 × 1024 PNG canvas. Leave roughly 7 to 8 percent clear margin on both left and right so the visible island fills about 85 percent of the canvas at its widest. Keep the base low, irregular, and tight to the foot of the hill, with soft natural painted edges fading directly into alpha. Use a genuinely transparent background with zero-alpha empty space all around.

Match the first cave's hand-painted matte finish, muted desaturated charcoal and blue-gray stone, and broad readable shapes. Keep highlights localized and retain the high overhead three-quarter view with the front of the arch, the top of the hill, and some of the flanks visible. No road, distant scenery, square ground patch, platform, checkerboard, readable text, frames, UI, people, cartoon contour, or drop shadow outside the silhouette.
```

## Ворота великого босса

### Задание Codex

```text
Use your image generation tool (image_gen). Do not write drawing code; only the image generator draws.

Task: paint a GREAT BOSS GATE for a painted world map — a fortified barrier that blocks the road; the great boss guards it.
Canvas: exactly 1536 x 1024 pixels, PNG with a truly transparent background (alpha).
View: the same high bird's-eye 3/4 view from above as a fantasy board-game map (we look down at it, the front face visible).
Object: a wide, low ancient stone wall spanning the whole width, with two squat round towers at the ends and a central gatehouse; the arch in the middle is shut by a heavy black iron portcullis with spikes. Above the arch a big horned bone skull crest set into bronze. Two iron braziers with dull red embers flank the gate. Bones, broken spears and old banners in crimson and tarnished gold at the foot of the wall. Weathered dark slate stone #2A363B, blackened iron, tarnished bronze #8C5A2B, ember red glow.
The wall runs across the full width, its two ends crumbling softly into transparency. The object occupies the middle 75% of the height; above and below it is transparent.
Style: Soulmarked, a dark-fantasy idle mobile game. Hand-painted, matte, painterly brushwork, muted desaturated colors, soft light from the upper left, the same finish as the attached references.
The attached image is the game's world map screen; match its painting manner and darkness.
No text, no characters, no UI, no frame, no outer drop shadow.

Save as out/gate.png (with alpha) in the current directory (create out/ if needed). If the generator saves elsewhere, copy it to out/gate.png. Then write out/prompt.md with the exact prompt and the tool/model name. Reply with the file path.
```

### Отчёт Codex с точным запросом генератору

### Great Boss Gate

- Tool `image_gen.imagegen` (built-in OpenAI image generator)
- Model identifier undisclosed by the tool
- Setting `transparent_background=true`
- Image 1 `/Users/sergeymishchanka/.codex/generated_images/01a22e27-536d-7a72-8740-266013b8b852/exec-4fdb0958-b026-49ba-ad1a-a6a50944ff2e.png`
- Image 2 `ref1_ref_map.png`
- PNG export sets the top and bottom 128 rows to transparent padding.

#### Exact prompt

```text
Output a landscape 3:2 1536x1024 PNG, a single transparent game sprite. Image 1 is the existing gate design to refine. Image 2 is the Soulmarked world map reference for the matte, muted, hand-painted finish.

Retain the design of the GREAT BOSS GATE from Image 1: the wide low ancient slate curtain wall, the two squat round end towers, the central gatehouse and its shut spiked black-iron portcullis, the large horned bone skull in tarnished bronze, two low red-ember braziers, bones, broken spears and old faded crimson and tarnished gold banners at its foot. Keep the high bird's-eye three-quarter perspective, with a large visible roof area as well as a readable front facade. Make the masonry dark slate (#2A363B) with soft upper-left light and the bronze dull brown (#8C5A2B). Match Image 2's painterly, dark, desaturated treatment.

On the specified 1536x1024 canvas, make the silhouette fill the width with the side walls crumbling softly into a few irregular chips that reach the left and right edges. The silhouette should occupy approximately the middle 75 percent of the canvas height. Bring the gatehouse roof up to around y=130 and the lowest fragments down to about y=890. Achieve that height with a slightly deeper gatehouse roof plane viewed from above, and a little more height in the gate opening. Keep the two towers squat. Keep the frontal wall continuous across the image.

Precisely cut out the fortification with clean true RGBA transparency. The entire top 128 pixels and bottom 128 pixels must be fully transparent, alpha exactly zero. The open space above the side curtain walls and behind the towers is also fully transparent. Preserve soft antialiased edges and tiny crumbling stone fragments only just at the two ends of the wall. Keep the area underneath the asset transparent wherever it is not occupied by the stone or clustered props. No vignette, haze, backdrop, drop shadow, ground plane, landscape, text, characters, UI, frame or checkerboard.
```
