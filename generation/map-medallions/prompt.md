# map-medallions

Медальоны точек этапов (обычный, пройден, текущий, закрыт, босс, великий босс) и кольцо выбора. Лист 3 × 2 разрезан по ячейкам и обрезан по альфе.

Создано Codex ImageGen (image_gen.imagegen), codex-cli 0.171.0 30.11.2026 для рисованной карты мира S02 (решение владельца 7). Модель инструмент не сообщил. Код только режет, масштабирует и пережимает рисунок. Эталоны — поле `refs` в `provenance.json`.

## Медальоны

### Задание Codex

```text
Use your image generation tool (image_gen). Do not write drawing code; only the image generator draws.

Task: paint a SET OF SIX round stage medallions for a world map of the game, on one sheet.
Canvas: exactly 1536 x 1024 pixels, PNG with a truly transparent background (alpha).
Layout: a grid of 3 columns x 2 rows of equal cells (512 x 512 each). One medallion per cell, centred in its cell, each medallion's outer silhouette about 400 px across (the two boss medallions may reach 470 px with their crests), with transparent space around it so the cells can be cut apart. All six must look like one family: same stone and metal materials, same top-left light, same front view (perfect circles, no perspective).
Every medallion has a FLAT, EMPTY, DARK CENTRAL FIELD (a round recessed disc about 60% of the diameter) — the game prints the stage number there in white, so do not put any symbol, number, letter or highlight in the central field.
Row 1:
 1. NORMAL (future, reachable): dark wet slate disc #2A363B with a chiselled grey stone rim, cool and calm.
 2. CLEARED: the same slate disc with a worn dark-bronze inner ring and a small engraved bronze laurel/notch at the bottom of the rim — a quiet "done" look.
 3. CURRENT: hammered ochre-gold metal rim #B7863F with warm highlights and a faint warm glow around the rim, the central field a deep warm dark brown.
Row 2:
 4. LOCKED: the slate disc darker and colder, rim cracked and dull, almost no highlights (the game puts a lock icon on top).
 5. STAGE BOSS: dark bronze rim with four short iron spikes at the diagonals and a small bone-coloured horned skull crest sitting on top of the rim (above the central field, not inside it); central field dark red-brown #2B1614.
 6. GREAT BOSS: bigger and more menacing: blackened iron and bronze rim with a jagged crown of five spikes on top, a crowned skull crest on the top of the rim, two curved horns on the sides, a faint dull-red ember glow at the rim; central field very dark crimson #1E0F10.
Style: Soulmarked, a dark-fantasy idle mobile game. Hand-painted, matte, painterly brushwork, muted desaturated colors, soft light from the upper left, the same finish as the attached references.
The attached image is the game's world map screen; its round medallions show the intended size class and materials — make them richer and more detailed.
No text, no numbers, no letters, no lock icons, no background, no drop shadow outside the silhouettes.

Save as out/medallions.png (with alpha) in the current directory (create out/ if needed). If the generator saves elsewhere, copy it to out/medallions.png. Then write out/prompt.md with the exact prompt and the tool/model name. Reply with the file path.
```

### Отчёт Codex с точным запросом генератору

### Medallion sprite atlas

- Tool `image_gen` (`image_gen__imagegen`)
- Model built-in OpenAI image generator. The tool does not expose a model ID.
- Transparent background `true`
- Reference 1 `/Users/sergeymishchanka/.codex/generated_images/01a22e27-5386-7f31-8cdb-56832e744ecc/exec-619eb3fa-3625-4451-bad0-3a42ac2d3a6e.png`
- Reference 2 `ref1_ref_map.png`

#### Exact prompt

```text
Finish the first attached source image as a precisely spaced game UI sprite atlas. The second attached source, the Soulmarked world map, is the finish reference. Output one 1536 by 1024 RGBA PNG of six isolated hand-painted dark-fantasy stage medallions. Preserve reading order and the die-cut silhouette character of the source sheet. Work within the existing layout. Keep every cutout isolated by generous fully transparent gutters, including an empty middle horizontal band of at least 52 pixels from y=486 to y=537. In particular put the Great Boss crown below that empty band, as in the first reference, where its crown is fully contained in the lower row. Preserve this spacing even if it requires a smaller boss. The three top sprites should each have their bounding box centered on y=256, and the three lower sprites on y=768. Each column center is on x=256, x=768 or x=1280. Target a 390–400 px round outline for the four standard types, a 410–425 px tall outline for Stage Boss, and a 430–450 px tall outline for Great Boss. Keep the 512px grid implicit and the borders between cells empty. Outside the physical medallions only use alpha zero; clean antialiased edge contours. No exterior haze, shadow, smoke, checkerboard, guides, frame, background or glow. Gold and ember lighting stays inside the painted material, on the rim.

Face-on true circles. Give every medallion a noticeably thicker rim than the first reference, so the clean round disc in the middle spans about 60% of the diameter of the main circular body. A broad, perfectly flat, smooth near-solid-color dark recessed center is needed for a separate number overlay. Maintain a full uninterrupted circular field, free of any texture, highlight or adornment. Confine the skulls, laurel and accents to the outer rim.

Top row left to right — NORMAL: matte cool grey chiseled wet stone ring with restrained carving, flat slate field #2A363B. CLEARED: matching slate and stone, with a thin dark-bronze inlay and a thumbnail-sized, subtle bronze laurel engraved entirely inside the bottom rim. CURRENT: gently lit hammered ochre-gold rim #B7863F, flat deep warm-brown center.
Bottom row left to right — LOCKED: dull and distinctly darker cracked stone than the Normal rim with a colder darker slate circular field. STAGE BOSS: flat #2B1614 center, dark bronze rim, four short diagonal iron spikes, small bone-colored horned skull crest on the upper edge of the rim, skull tip completely clear of the field. GREAT BOSS: flat #1E0F10 center, deep blackened iron with bronze accents, low crown of five short jagged spikes above a crowned skull set on the top rim, exactly two curved horns at the sides and faint burnt red ember accents inside the rim. Keep both boss crests compact so the outside outline fits entirely in the cell with comfortable vertical padding, and the center discs remain complete unobstructed circles.

Use the same soft top-left lighting and restrained matte painterly detail throughout, matching the game's reference palette and surfaces. Keep camera straight on and render exactly six discrete sprites. No text, numbers, letters, lock icons, central symbols or watermark.
```

## Кольцо выбора

### Задание Codex

```text
Use your image generation tool (image_gen). Do not write drawing code; only the image generator draws.

Task: paint one SELECTION RING for a round stage medallion on a world map: a thin hammered ochre-gold metal ring #D8A048 with a soft warm glow on its outside and inside edge, like a polished gold halo around a coin.
Canvas: exactly 1024 x 1024 pixels, PNG with a truly transparent background (alpha). The ring is a perfect circle centred in the canvas, outer diameter about 900 px, the ring band about 50 px thick plus the glow; the whole inside of the ring is fully transparent (a medallion is shown through it).
Four tiny diamond-shaped studs on the ring at top, bottom, left and right.
Style: Soulmarked, a dark-fantasy idle mobile game. Hand-painted, matte, painterly brushwork, muted desaturated colors, soft light from the upper left, the same finish as the attached references.
The attached image is the game's world map; its glowing ochre ring around medallion "10" is the idea — make it crisper and more refined.
No text, no background, no filled centre.

Save as out/ring.png (with alpha) in the current directory (create out/ if needed). If the generator saves elsewhere, copy it to out/ring.png. Then write out/prompt.md with the exact prompt and the tool/model name. Reply with the file path.
```

### Отчёт Codex с точным запросом генератору

### Selection ring generation

Tool: OpenAI `image_gen.imagegen` (built-in image generator). The tool does not expose a model ID.

Reference image: `ref1_ref_map.png`
Transparency setting: `transparent_background=true`

#### Exact prompt

```text
Paint one isolated, clean circular selection ring game sprite for Soulmarked. Use the attached world map only as a style reference, matching the muted warm ochre halo on the dark medallion numbered 10. Show only the empty gold ring, completely front-facing and orthographic.

Render a perfectly round, symmetrical annulus with the circle center at the exact center of a square 1024 × 1024 transparent PNG. The outside diameter is approximately 900 pixels and the band width approximately 50 pixels. All four margins must be equal. The only interruption in the metal surface is exactly four tiny diamond-shaped gold studs, centered on the band at the cardinal points. The metal is base #D8A048, subtly hammered, matte, hand-painted, with subdued upper-left illumination and crisp fine bevels. Paint a narrow, softly luminous warm gold line along both rims. A very short soft edge gives it a quiet gold glow. It should look refined when shown at 56 pixels across in a dark-fantasy mobile map.

Treat the center and exterior as empty transparent space, as if this were a transparent layer in a layered game sprite. End any glow immediately next to the band. Keep the wide opening and outer margin uniformly at zero alpha, free of any wisps, bleed, specks, grain or other pixels. No disc, no medallion, no center fill, no background, no checkerboard, no text.
```
