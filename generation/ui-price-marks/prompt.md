# ui-price-marks

Создано Codex ImageGen (`image_gen.imagegen`) через codex-cli 0.171.0 29.11.2026 по второму разбору UI S01d. Модель инструмент не сообщил. Эталоны — в `provenance.json`, поле `refs`.

## Задание Codex

```text
Use your image generation tool. Attached squad.webp is the reference Squad screen of the mobile game Soulmarked (dark fantasy, hand-painted, matte, top-left light); controls.webp is its UI kit. On the ochre price buttons («↑ ◎ 4.80K») a small gold coin precedes the price: in the reference it is seen slightly from above at a three-quarter camera angle, so its rim thickness is visible, with a square hole, worn dark-bronze engraving and a soft dark drop shadow under it that separates it from the ochre button.
Task: paint that price coin as one small UI icon: an old bronze-gold coin with a square center hole, tilted about 30° toward the viewer (three-quarter view, visible rim edge), dark engraved ring pattern, strong value contrast (dark rim, lighter face) so it reads at 16 px on an ochre (#CD954E) button, plus a soft dark drop shadow below-right baked into the image.
Requirements: the coin and its shadow only, centered, about 85% of a square canvas, truly transparent background (PNG with alpha), no text.
Save as out/price_coin.png, write out/prompt.md with the exact prompt and tool name, reply with the path.
```

## Запрос к генератору (отчёт Codex)

# Price coin generation

- Tool `image_gen__imagegen` (built-in ImageGen)
- References in order `squad.webp`, `controls.webp`
- Setting `transparent_background: true`

## Exact prompt

```text
Repaint the bronze price coin immediately before “4.80K” on the first ochre upgrade button in the first attached reference, squad.webp, as a single isolated UI sprite. Use squad.webp for the coin's angle, proportions, and patina. Use the second attached reference, controls.webp, for the matte hand-painted dark fantasy finish and square-hole coin family.

Show one worn round bronze-gold coin, viewed slightly from above at about 30 degrees off frontal. Keep the silhouette nearly round and the disk shallow. Show the thickness clearly as a dark bronze band along the lower and right edges. Use soft light from the upper left. Paint the broad face in light muted old gold, framed by a dark worn outer rim and a single clearly engraved dark ring. Use a few understated weathered brush marks. The square center hole is mildly skewed by perspective, with one deep dark inner bevel and genuine zero alpha through the opening. The silhouette, front face, engraving, and square opening must be distinct as a 16 px price icon composited on #CD954E ochre.

Fill the square canvas generously. The centered coin with its shadow should span approximately 85% of the canvas width, leaving about 7.5% clear on each side. Bake in a compact soft dark brown drop shadow just below and right of the coin, with smooth fading alpha entirely inside the canvas. Output real alpha transparency in the square hole and everywhere outside the cutout and its shadow. Only one coin and its shadow. No button, ground, texture outside the coin, simulated checkerboard, letters, numerals, symbols, glow, or additional objects.
```

## PNG export

Trimmed the square canvas to 1140 × 1140 px and rounded residual alpha values of 1/255 to zero. The retained RGB pixels and all other alpha values are identical to the generated output.
