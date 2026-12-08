# Валюты и вкладки · запросы генерации

Встроенная модель Codex ImageGen (image_gen.imagegen), 27.11.2026. Инструмент не сообщил идентификатор версии модели. Свой ресурс Soulmarked.

Валюты взяты с первого ряда индикаторов, включая осколки Бездны и торговую монету. Вкладки взяты с седьмого ряда управления.
Мечи и ладонь сверены с плашкой силы, стихии — с Отрядом и формами GDD 13 §2.7. Для слабости ломаная рамка оставлена прозрачной внутри, чтобы подставить нужную стихию.

В `sources/` по одному PNG с исходными пикселями на иконку. Для листов взята ячейка сетки, одиночные ответы сохранены целиком. Игровые PNG получены центрированием, обрезкой и Lanczos-масштабированием на поля 64×64 и 128×128 с прозрачностью.

## currencies

Иконки — `currency_gold`, `currency_souls`, `currency_crystals`, `currency_market_coins`.
Ряд 1 индикаторов, прямоугольник (195, 115)–(1020, 237).
Ответ ImageGen — `exec-20563e3f-d790-4a27-92c4-a278eee55e24.png`.

```text
Create a production sprite sheet for the original Soulmarked fantasy game, reconstructing the FIVE actual currency glyphs in the attached approved baseline crop in their exact order and materials. Hand-painted broad bevels, restrained matte stone and metal from an ancient dry river ford, light from upper left. Return a square 1024x1024 PNG on genuinely transparent alpha. Five isolated, front-facing glyphs in three equal columns and two equal rows, positions centered at (171,256), (512,256), (853,256), (171,768), (512,768); the lower-right cell is completely empty. Each glyph fits well within 260px diameter. ONLY the five sprites, no slabs, tiles, backplates, shadows outside the glyph, numbers, labels, text or grid. 1 upper left: round flat warm ochre minted gold coin with a large square THROUGH hole and one handsome outer rim, approximately #E0A53A. 2 upper middle: the luminous closed soul knot from the reference, a small translucent blue-white glass orb with a fat, palpably braided pale ice-blue loop inside, broad enough to hold at 32px, #CFE7FF. 3 upper right: bright turquoise tall six-faced crystal with one broad shorter growth on each side, keep the sloping turquoise facets and silhouette of the reference, #3FC7C0. 4 lower left: ripped jagged violet Abyss shard with a large angular fully transparent center, four asymmetric chunky purple facets, the reference's lilac-lit outer rim integrated into the shard, violet midtones sufficiently bright against dark slate. 5 lower middle: muted silver-bronze square trade coin with clipped corners and a large square THROUGH hole, neutral gold-gray highlights, rustic flat broad rim. Preserve square-vs-round, the bulky shard-vs-crystal contours, the exact front-on reference material. All defining bands, arms and apertures at least 17% of each glyph's maximum dimension for legibility at 32px; use few broad facets instead of hairline scratches. No gradients outside silhouettes, no cast shadow, no bloom, no UI frame, no text. Alpha must extend all around and through the open holes of the two coins and Abyss shard.
```

## tabs-refine

Иконки — `tab_relics`, `tab_inventory`, `tab_more`.
Ряд 7 управления, прямоугольник (20, 1133)–(1008, 1321).
Ответ ImageGen — `exec-5746fe66-ddff-47bb-831b-e2715de4546f.png`.

```text
Paint five isolated inventory UI glyph sprites for the original Soulmarked game, faithfully matching the attached APPROVED tab row. Output a transparent square PNG sprite sheet, THREE equal columns TWO equal rows, centered within each cell, lower-right cell fully empty. Leave clear inner gutters, each glyph at most 76% of cell width. Five subjects in exact reference order: (1) TOP LEFT three tan hooded traveler busts, shoulders touching, raised middle hood, three very wide black face openings; concentrate on big distinct three hoods. (2) TOP CENTER octagonal gray-blue stone amulet inside wide beaten pale brass border hung from a short upward U-shaped rope, broad chunky rope 15% of object size, no thin necklace or rings, stone centered within frame. (3) TOP RIGHT soft tan gathered road sack with chunky folds, large low neck, one very chunky leather knot and one thick oval right-hand loop with obvious big dark center. (4) BOTTOM LEFT rusty red-brown square fabric banner with two pointed torn tails, thick dark brass crossbar, TWO large crossed solid pale tools, single cluster of pale footstones under the bottom exactly as reference, brighter aged red-brown cloth than reference to keep body readable against black slate. Only the banner itself, no surrounding tab cloth. (5) BOTTOM CENTER exactly three chunky faceted gray pebbles, one above two, individual with distinct wide empty gaps and entirely separate, one to two facets per pebble. Same earthy hand-painted texture and weights as baseline, upper-left light, very large simple planes. Build all features important for identification at least 4px thick at 32px final size (1/7 of silhouette), draw chunky simple forms where appropriate. Only sprites, no cell and no UI plate or labels, badges, shadows or extras. Transparency around all sprites and holes between stones.
```

## combat

Иконки — `combat_swords`, `element_fire`.
Ряд 7 индикаторов (204, 1014)–(1012, 1113), фрагмент портретов Отряда (51, 660)–(121, 988), полный экран боя в уменьшении.
Ответ ImageGen — `exec-2d542d36-7e9c-40ce-aba5-86e1989a4970.png`.

```text
Create a production sprite sheet for the original Soulmarked fantasy interface. Follow attached approved references: image 1 is the power plate (black crossed swords and black hand), image 2 is the party's elemental badges (fire pumpkin orange, snowflake icy pale blue, neutral warm bone), image 3 is battle HUD (palm ring clearly visible). Square 1024x1024 PNG on genuine transparent alpha. Exactly six isolated glyphs laid out as three columns x two rows, centered at (171,256), (512,256), (853,256), (171,768), (512,768), (853,768); each fits well inside a 280 px square. Restrained hand-painted old road materials, broad bevels, front-on, light upper left. Top left: TWO charcoal-black crossed broad short swords in an X (both blades up, their tips separated, small broad crossguards and blocky grips), the dark engraved look of the power plate, on transparent alpha. Top center: a dark charcoal carved-stamp open raised hand with five distinct, short broad fanned fingers and a large clearly visible pale amber ring on the middle of the palm, like the dark palm on the battle HUD bone plate; no plate itself. Top right: broad ochre-orange single three-lobed tongue of flame tapering upwards with one large lighter core and upward swept silhouette. Bottom left: six-rayed pale ice-blue snowflake, a deliberate bold graphic of thick crystalline limbs with broad tips and short broad forks, no micro branches. Bottom center: neutral warm bone-gray plain stone ring, large transparent central aperture, no cracks through it; broad straightish facets and compact silhouette. Bottom right: unmistakable enemy weakness sign, a single small amber flame inside a large angular jagged broken pale-bone frame, two uneven distinct frame segments with broad cuts/open gaps, broad luminous frame with enough dark breathing room between flame and frame. Emphasize 32px readability of every structural part. Bold forms, no outlining grid. No tiles, no surrounding medallions or numbers, no text, no cast shadow, no background; fully transparent between separate forms and inside the neutral ring. Only the weakness glyph has a frame.
```

## abyss

Иконки — `currency_abyss_shards`.
Тот же фрагмент ряда 1 индикаторов, четвёртая валюта.
Ответ ImageGen — `exec-b0f04756-5bb0-40ee-ab6e-573ec95f2013.png`.

```text
Generate ONE standalone UI sprite for original Soulmarked on genuinely transparent PNG alpha: the fourth currency in the attached approved currency row crop, Abyss Shards, the irregular jagged hollow violet crystal shard. Very closely match its four tear-shaped outward corners, crooked axis, rough purple mineral material and angular dark hollow. A fully transparent actual opening, like an irregular pentagon, large and visually incontrovertible. An ancient coarse purple mineral, broad satin planes, no bloom, light from upper left. For dark slate #142329 the solid surfaces must average at least WCAG 4:1 contrast: mainly medium-light smoky lilac #AE83C8, pale purple broad bevels #C9A6DE, dark purple only on one shadow plane #5B4B8A. A bold thick shard ring, material bands no thinner than one fifth of the silhouette width, center hole about 40 percent of the silhouette width. It must read as a jagged fragment at 32px, visibly distinct from a circular coin. A single large centered object on square transparent canvas, with fully clear margins and center opening, no surrounding game UI, text, stone plate, speckles, disconnected crack chips, cast shadow or glow.
```

## combat-refine

Иконки — `combat_marked_palm`, `element_ice`, `element_neutral`.
Те же три вырезки, что в запросе combat.
Ответ ImageGen — `exec-2e52d920-8cc0-44b1-b6c4-472776fa1271.png`.

```text
A sprite sheet for the original fantasy game Soulmarked, genuinely transparent square PNG, exactly three columns by two rows and only FOUR separate sprites: top left empty, top center marked palm, top right empty, bottom left ice snowflake, bottom center neutral ring, bottom right weakness. Attached baseline images show the dark palm with amber middle ring and the party's icy snowflake and neutral colors. Ancient hand-painted chiseled stone with large matte planes lit upper left. Keep clear inner margins and center each object within its cell. TOP CENTER: very compact black charcoal/basalt upright FRONT silhouette of a raised hand with FIVE short broadly splayed thick fingers, four wide digits pointing up and thumb out to the left, thick graphic angular proportions for 32px icon, all fingers broad, no skinny fingers. One circular broad pale ochre mark in the middle of the palm, with dark interior, an unmistakable thick closed ring and ample room around it. BOTTOM LEFT: simple pale icy blue six-point snowflake #7CC6EE, SIX equally strong chunky primary spokes, one broad fork on each ray merging at its end, six heavy Y-shaped ends with much thicker short branches, like carved solid frost crystal, NOT a thin line icon, no small busy branches. BOTTOM CENTER neutral: plain compact chiseled gray ash stone open ring #B8B2A3, broad uniform 20-percent band, large fully transparent middle, six to eight broad matte facets, no cracks through the ring. BOTTOM RIGHT weakness: bold angular chipped pale stone broken frame in TWO broad segments left and right, separated at the top and bottom by obvious wide gaps, inside is ONE compact solid amber flame with a pointed top and stout body, at least a pixel of alpha between frame and flame at final size. All strokes, finger shafts, and all motif-defining features 15 percent of sprite width or thicker. Same pictorial lighting, muted large facets and values as the approved references. No effects, no medallion, no visible surrounding tile or background, no grid, no text, no disconnected speckles, no colored alpha fringe, exact placement by cell.
```

## guild

Иконки — `tab_guild`.
Тот же фрагмент ряда 7 управления, четвёртая вкладка.
Ответ ImageGen — `exec-65800932-e77a-4ab7-8fb7-e3ad1d93d6b1.png`.

```text
Paint a SINGLE isolated Guild tab icon for original Soulmarked, exactly matching the FOURTH pictorial glyph from the approved attached reference row. True transparent PNG, centered complete front-on cutout object with clear margins. Must show JUST the small upper guild crest: an old warm rusty terracotta hanging banner, simple horizontal thick pale bronze pole, two large broad old ivory tools crossed at center, it tapers to TWO fabric tails with a small stack of pale gray footstones attached at the bottom center, as in reference. Distinct from a bag or amulet. Chiseled hand-painted medieval road material with big matte planes, light upper left. Important readability at 32px: keep the cloth broadly light warm burnt-ochre/rust #BA714D, cross tools about #EEE0C2 and chunky about 17 percent of the sprite width, extra thick simple pole and tool strokes, no micro trim or marks. Contrast of the sprite to #142329 dark slate needs comfortably over 3:1. Coarse textured surface but few facets, same reference muted rusty material. No tab background, letters, dark fabric square behind it, outer girdle, badges, gloss, particles, cast shadow or other objects.
```

## squad

Иконки — `tab_squad`.
Тот же фрагмент ряда 7 управления, первая вкладка.
Ответ ImageGen — `exec-767cf8bf-eb4e-458c-93d8-4af05b32d38a.png`.

```text
Paint ONE isolated Guild-free Squad tab sprite for original Soulmarked, using only the FIRST icon of the attached approved tab row as the silhouette and material reference. Transparent square PNG, centered with a large clear transparent margin all around. Exactly three front-facing hooded traveler busts pressed shoulder to shoulder, middle one taller, flanking ones equally small. Three large and obvious nearly black open faces in a single row, large clear pale hoods and short matte weathered tan shoulders, as in the reference. Make the hoods and shoulders light warm worn linen #DAC19A with broad bone highlights, split by restrained warm medium shades, bright enough against #142329 at 32px. Around each opening leave a comfortably broad bright cloth edge and keep all three large dark apertures 15% of the sprite width in their central section. Hand-painted, chunky road-worn planes with upper-left lighting, no tiny ties, buttons, collars or facial features, no gradients outside the sprite. Shape stays horizontal and shows exactly three hoods and short connected shoulders. Only this icon, no plate, fabric tab backing, UI marks, ground, shadow, numbers, lettering, or extra signs. Clear genuine PNG alpha, top and both sides unobstructed.
```

## weakness-refine

Иконки — `element_weakness`.
Черновой ответ ImageGen exec-c3e0c2d6-f3c8-4bf5-9ffc-b8fcc7c56fb7.png в уменьшении и фрагмент ряда 7 индикаторов (204, 1014)–(1012, 1113). Форма рамки задана в GDD 13 §2.7 и описании кита.
Ответ ImageGen — `exec-cb5007b6-3916-4c29-962a-43910d22ea20.png`.

```text
Original Soulmarked game UI sprite, one enemy weakness frame, transparent PNG. Input one is the previous draft, input two the approved baseline's reference for the worn stone material. Keep its handheld hand-painted broad light-bone angular stone bevels and cut ends. Modify the draft shape ONLY to widen each of the two openings substantially: the left and the right stone piece should end visibly BEFORE the middle, with a clear transparent opening at the top and at the bottom measuring 20% of the entire sprite width, like two separated angular parentheses side by side. At 32 pixels this means at least FIVE EMPTY pixels between the closest inner ends at both top and bottom. The arcs are each one continuous very thick solid piece, thickest halfway up, about five pixels thick at display size, pale weathered stone, upper-left lighting. Slightly irregular angular octagonal outline, front view, no hairlines. This is a broken frame for an element icon to be added later, so the center and the exterior must be true transparency, absolutely nothing inside, no glyph, no flame, no text, no plate, no shadow, no ground, no extraneous stone chips. Fill approximately 75% of a square transparent canvas and keep both full pieces in frame.
```
