# return-leave

Картина «дорога назад» для окна «Возвращение» (замечание владельца W1, вариант Б): Пепельная лощина, этапы 101–125. Создано Codex ImageGen 04.12.2026, код уменьшает 1448×1086 до 1080×810 и сохраняет WebP quality 84.

Эталоны: `game/assets/art/dry-ford/landscape.webp` и `game/assets/map/tile_ash_hollow.webp`.

## Запрос

# Generator request 1

Tool `image_gen.imagegen`

## Settings

- `transparent_background` = `false`
- `referenced_image_paths` in order
  1. `leave/landscape.png`
  2. `leave/tile.png`

## Exact prompt

```text
Create one fully opaque, edge-to-edge, 4:3 landscape-format painted game illustration of Ash Hollow, an old battlefield covered with grey ash. Target canvas: 1448 × 1086 pixels.

Reference 1 (landscape.png) sets the painting style, camera and composition. Match its hand-painted matte brushwork, eye-level camera, low distant hills, strong near-to-far depth, soft upper-left illumination and clarity of large, simple shapes. Reference 2 (tile.png) sets the location, subject details, materials and palette. Repaint that place from eye level, with the grey ash, burnt stumps, torn red-and-gold cloth and broken wooden cart recognizable.

The pale, trodden road of broad, flat stones enters wide and centered at the bottom edge. It is the strongest continuous shape, receding and winding between low ash-covered hills toward a bright gap in the distant horizon slightly right of center. Place a single tall, torn red-and-gold war banner near the far left edge, with the cloth above the lower left quarter. On the right sits a broken wooden cart with a visible wheel. Use a few charred stumps, low ash dunes and sparse, tiny glowing embers along the sides. Keep the lower left quarter calm and open with low-detail ash for a game overlay to be added later. Paint heavy grey-violet clouds with a warm break of light over the far end of the road.

Use moderate contrast and broad matte strokes with clear silhouettes that read at 340 pixels wide. Aim for ash midtones around #6F6A6A and light road stones around #C9BDA8. Keep the whole scene legible and avoid crushed shadows. No text, characters, creatures, frame, border, vignette, medallion, number or UI.
```

## Остальные зоны (решение владельца 04.12.2026, вариант Б для всех зон)

Семь картин созданы Codex ImageGen 04.12.2026 той же командой и размером, что и Пепельная лощина: `codex exec --skip-git-repo-check -s workspace-write -i landscape.png -i leave_ash.png -i tile.png`. Эталоны по порядку: `game/assets/art/dry-ford/landscape.webp` (стиль и камера), `game/assets/ui/return/leave_ash_hollow.webp` (рамка: дорога по центру снизу, высокая деталь с одной стороны, группа предметов с другой, спокойный левый нижний угол) и плитка зоны `game/assets/map/tile_<зона>.webp`. Код уменьшает 1448×1086 до 1080×810 и сохраняет WebP quality 84; исходники лежат в `sources/` без потерь.

Общая часть запроса (английский текст, `<…>` подставляется для зоны):

```text
Use the image generation tool to create one fully opaque, edge-to-edge, 4:3 landscape-format painted game illustration of <zone name>: <mood from GDD 02>. Target canvas: 1448 x 1086 pixels. Save the final image as out.png in the current working directory.

Reference 1 (landscape.png) sets the painting style, camera and composition of the whole series. [...] Reference 2 (leave_ash.png) is a finished sibling of this series: match its framing exactly (road wide and centered at the bottom edge, receding in an S-curve, one tall landmark at one side, one prop cluster at the other). Reference 3 (tile.png) sets the location, materials and palette; repaint that place from eye level.

The path: <scene>

The road is the strongest continuous shape, entering wide and centered at the bottom edge. Keep the lower left quarter calm and open with low-detail ground for a game overlay (a medallion and a number) added later; it must still be the same ground material, not a blank patch.

Palette anchors: <palette>. Use moderate contrast and broad matte strokes with clear silhouettes that read at 340 pixels wide. [...] No text, letters, people, figures, creatures, enemies, frame, border, vignette, medallion, number or UI.
```

Сюжет зон (`<scene>` сокращённо) и опорные цвета:

| Зона | Узнаваемое место | Опорные цвета |
|---|---|---|
| `silent_fields` | грунтовая дорога через выцветшую солому, завалившийся амбар, одинокий плуг, серые дымы | солома `#CDBB86`, дым `#8A8C8C` |
| `nameless_barrows` | курганы, склеп с тёмным входом, два безымянных стоячих камня, кости | дёрн `#7C7A4E`, кость `#D6CDB4`, ржавчина `#8E4B2C` |
| `frozen_pass` | дорога из плит во льду, фургон, вмёрзший в глыбу льда, гранитные скалы с наледью, пирамидка из камней | лёд `#8FB8D0`, гранит `#6C7378` |
| `lower_veins` | пещера из чёрного камня, бледный шёлк на скалах, шахтная тележка и кирка, тёплый свет в конце | камень `#2B2D35`, шёлк `#D9D6CC`, янтарь `#E0A04A` |
| `ringwood` | лесная дорога между хвойными стволами, спил с янтарными кольцами, смола, топор в коре | хвоя `#274232`, смола `#E0A33A` |
| `rot_mire` | настил из гнилых досок через топь, ржавая тина и ядовитая зелень, коряга, лодка, раковины | тина `#A0562A`, зелень `#7FA13A` |
| `white_salt_flats` | тропа по растрескавшейся соли, розовые рассолы, солевые столбы, рёбра старого корабля, якорь | соль `#E9E4DC`, розовый `#D9A9A6`, небо `#6FA6D8` |

| `hollow_eye_ridge` | известняковая дорога по гряде, обрушенная арка с круглым пустым окном, лиловая мгла, обрывок лилового полотна | мгла `#7A6C94`, известь `#DAD6CC` |
| `void_edge` | дорога из плит, что растворяется в контурных линиях и темноте, одинокая арка, почти без цвета | чёрный `#14151A`, серый `#6F727A` |

У Гряды Пустых Глаз и Края Пустоты нет плитки на карте: третьим эталоном служит `game/assets/backgrounds/fallback/<зона>/far.webp`.

Белые солончаки в первом варианте выбивались яркостью из ряда (замечание координатора 04.12). Исходник `sources/white_salt_flats.webp` оставлен как есть, а картина зоны приглушена кодом (Pillow и numpy): `a = a**1.85 * 0.84`, затем насыщенность 0,78 по всей картине и до 0,45 в небе (линейно от горизонта к верху). Средняя яркость 196 → 136 при 122–148 у остальных.

Сухой брод берёт прежний `game/assets/art/dry-ford/landscape.webp`.
