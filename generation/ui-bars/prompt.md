# Значки полос S01b

Модель Codex ImageGen (`image_gen.imagegen`), 28.11.2026. Исходники с альфа-каналом обрезаны и уменьшены до 1× и 2×. Для пунктира прозрачный просвет занимает половину плитки.

## hourglass

Эталон ряда 3 [indicators.webp](../../../docs/ui/baseline/kit/indicators.webp), [вырезка](refs/hourglass.png).

> Create one original raster UI sprite using the attached approved Soulmarked indicators crop as the visual reference: a tiny ochre hourglass for the boss timer, frontal and upright. Preserve the silhouette of row 3: two flat brass rails, two inward curved amber glass sides touching at the waist, ochre sand at the bottom, dark recess only inside the hourglass. The icon should have simple highlights and a short chunky silhouette readable at 14 screen pixels, matching the antique brass and worn bevel of the reference. Center one isolated icon with ample space on TRUE transparent alpha. No plate, ambient shadow, text, dial, frame, border or surrounding art.

## limit-dash

Эталон ряда 5 [indicators.webp](../../../docs/ui/baseline/kit/indicators.webp), [вырезка](refs/limit-dash.png).

> Use the attached Soulmarked indicators row 5 crop as style reference. Generate exactly one isolated tiny horizontal dash sprite, matching one of the repeated warm gray dashes embedded in the dark recess of the 25% progress bar. A simple blunt, slightly chipped warm gray limestone sliver, horizontal proportions 3:1, with restrained pale top edge and a darker bottom edge. Front facing, sharp silhouette. Center, large enough to crop and downscale to a four by two pixel mark. TRUE transparent alpha around the sliver. No surrounding groove, other marks, shadows, glow, frames or text.

## fill-chips

Codex ImageGen (`image_gen.imagegen`), 28.11.2026. [Ряд 2](refs/health-chip.png), [ряд 3](refs/boss-chip.png), [ряд 5](refs/progress-chip.png). Материал и тон сверены с игровыми текстурами [здоровья](../../../game/assets/ui/materials/fill_health_2x.png) и [прогресса](../../../game/assets/ui/materials/fill_progress_2x.png).

Из правого края двух полос исходника вырезаны торцы 2× для красного здоровья (22×36 px) и охрового прогресса (20×20 px). Альфа-канал сохранён.

> Generate one raster sprite atlas of two right-hand end caps for Soulmarked's cracked stone UI progress bars on true transparent alpha. Use references 1 and 2 (indicators rows 2 and 3) for the silhouette of the red health cap, reference 3 (row 5) for the gold progress cap, and images 4 and 5 for the exact material, colour, top lighting and dark lower bevel of the existing fill art that each cap must join. Draw two clearly separated horizontal stone strips stacked vertically: muted burnt red on top, worn antique gold underneath. Both are front-on, parallel to the image edge, about 4 times wider than tall, with straight uninterrupted top and bottom edges along the left 85% of each strip and a vertical flat left edge for cropping. At the right edge depict an unmistakable chipped corner and shallow jagged break, matching the asymmetric cut of the red reference: from a short downward bevel at the upper end the silhouette reaches its furthest right edge at mid-height, then an irregular notch and chipped bevel cut back inward towards the bottom. Both caps must remain solid opaque coloured stone through the exact horizontal center to their farthest-right point. The ragged cuts at the top and bottom must reveal genuine fully transparent alpha, so the host game's recess shows through. Draw raised facets and a small worn highlight facing the break. Keep the facets small and the silhouette legible downscaled to 18 px tall for red and 10 px tall for gold. The rightmost 8–12 px at those sizes will be cropped as a separate end cap to abut the accepted fill; match the face and the tiny top and bottom bevels of images 4 and 5 closely. No panel, frame, text, drop shadow, icons, or background. Leave generous transparent space between the two strips.
