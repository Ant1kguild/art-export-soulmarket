# S06 · Работа 9: Фоны зон слоями (3 слоя WebP) и атласы по зоне

## Источники и способ создания

- **Дата:** 29.11.2026
- **Модель исходных концептов и послойных PNG:**
  - Сухой брод (`dry-ford`, историческая версия S06): встроенная генерация изображений Codex (`image_gen.imagegen`), три исходных слоя [assets/concepts/dry-ford/layer-far.png](../../concepts/dry-ford/layer-far.png), [layer-mid.png](../../concepts/dry-ford/layer-mid.png), [layer-near.png](../../concepts/dry-ford/layer-near.png) и прежний портретный концепт [assets/concepts/dry-ford/portrait.png](../../concepts/dry-ford/portrait.png) ([запросы генерации](../../concepts/dry-ford/portrait-prompt.md), [паспорт концепта S06](../../concepts/dry-ford/prompt.md)).
  - Сухой брод (`dry-ford`, действующая версия Св-45, 03.12.2026): встроенная генерация изображений Codex (`image_gen.imagegen`), общий лист [assets/models/dry-ford/source-sheet.webp](../../models/dry-ford/source-sheet.webp), концепт [assets/models/dry-ford/concept.png](../../models/dry-ford/concept.png) и три исходных плана `far.webp`, `mid.webp`, `near.webp` ([паспорт зоны](../../models/dry-ford/prompt.md), [происхождение](../../models/dry-ford/provenance.json), [скрипт сборки](../../models/dry-ford/cut_layers.py)).
  - Безмолвные поля (`silent-fields`): встроенная генерация изображений (`generate_image`) + Pillow, принятый концепт [assets/models/silent-fields/concept.png](../../models/silent-fields/concept.png) ([запрос и пробы цвета](../../models/silent-fields/prompt.md)) и три послойных исходника PNG до сжатия WebP: [silent-fields/far.png](silent-fields/far.png), [silent-fields/mid.png](silent-fields/mid.png), [silent-fields/near.png](silent-fields/near.png).
  - Безымянные могильники (`nameless-barrows`): встроенная генерация изображений (`generate_image`) + Pillow, принятый концепт [assets/models/nameless-barrows/concept-s06.png](../../models/nameless-barrows/concept-s06.png) ([запрос и пробы цвета](../../models/nameless-barrows/prompt.md)) и три послойных исходника PNG до сжатия WebP: [nameless-barrows/far.png](nameless-barrows/far.png), [nameless-barrows/mid.png](nameless-barrows/mid.png), [nameless-barrows/near.png](nameless-barrows/near.png).
- **Инструмент разделения, дорисовки краёв и упаковки WebP:** Python 3 / Pillow 13.0.0 (`format="WEBP"`, `quality=82`, `alpha_quality=100`, `method=6`, 1080×1920 px).
- **Спецификация:** [docs/art/core-spec.md §1–§3](../../../docs/art/core-spec.md) и [GDD 13 §2.3, §4.2–4.3](../../../docs/gdd/13-art-audio.md).
- **Кадры Godot и листы сравнения «концепт | кадр Godot»:** [docs/ui/review/S06/backgrounds-review.md](../../../docs/ui/review/S06/backgrounds-review.md).

## Слои параллакса и дорисовка под смещение

По каждой из трёх зон созданы три слоя `1080×1920 px` (`far.webp`, `mid.webp`, `near.webp`) из послойных исходников PNG и таблица областей атласа зоны `atlas.json`:

1. **Сухой брод (`dry_ford` → `game/assets/backgrounds/dry-ford/`, Св-45, 03.12.2026):**
   - `far.webp` (скорость `0.10`, `opacity: 1.0`, `alpha=1`): кадрированный дальний план с листа ImageGen — непрозрачное сланцевое небо (`#4A5560`), светлый горизонт, пологие дальние увалы и речной просвет до нижнего края холста.
   - `mid.webp` (скорость `0.35`, `opacity: 1.0`, `alpha=0…1`): прозрачный верх над линией берега (`alpha=0`), мокрый сланцевый берег, уменьшенный путевой камень с осокой справа (`84×70 px`) и прямая горизонтальная тропа из белой глины (`#D9D2C3`, `y≈1368..1529`) слева направо через весь кадр без излома на зеркальных стыках.
   - `near.webp` (скорость `0.70`, `opacity: 1.0`, `alpha=0` в боевой зоне): два раздельных сланцевых уступа с осокой (`x=203..505, y=1643..1814` и `x=664..876, y=1674..1839`) ниже `y=1536`, целиком видимые при параллаксе ±60 px и на карточке серии; центральная боевая зона полностью прозрачна (`alpha=0`).

2. **Безмолвные поля (`silent_fields` → `game/assets/backgrounds/silent-fields/`):**
   - `far.webp` (из `silent-fields/far.png`, скорость `0.10`, `opacity: 1.0`, `alpha=1`): низкое белёсое небо (`#DBDBD9`), пологие дальние холмы в сером дыму (`#91918F`, `#8B8E8C`) и дорисованное матовыми горизонтальными мазками продолжение дальней равнины до нижнего края холста без межевого столба и без ближних уступов.
   - `mid.webp` (из `silent-fields/mid.png`, скорость `0.35`, `opacity: 1.0`, `alpha=0…1`): прозрачный верх над линией дальних холмов (`alpha=0`), широкая серо-пыльная грунтовая дорога (`#9F9D97`), поля выцветшей соломы (`#BEB5A6`, `#B5AEA0`) по бокам и покосившийся межевой столб справа (`#89847D`); участки под нижними угловыми уступами дорисованы продолжением полотна грунтовой дороги и краёв поля.
   - `near.webp` (из `silent-fields/near.png`, скорость `0.70`, `opacity: 1.0`, `alpha=0` в центре): два раздельных земляных уступа (`#494845`) с пучками сухой соломы (`#8A8276`) в нижнем левом и нижнем правом углах; центральная боевая зона и проход дороги до нижней кромки полностью прозрачны (`alpha=0`).

3. **Безымянные могильники (`nameless_barrows` → `game/assets/backgrounds/nameless-barrows/`):**
   - `far.webp` (из `nameless-barrows/far.png`, скорость `0.10`, `opacity: 1.0`, `alpha=1`): холодное сумеречное небо (`#585B5C` … `#989695`), округлые силуэты дальних курганных насыпей (`#515352`) и дорисованное продолжение дальних склонов и долины за монолитом и до нижнего края холста.
   - `mid.webp` (из `nameless-barrows/mid.png`, скорость `0.35`, `opacity: 1.0`, `alpha=0…1`): прозрачный верх над гребнями ближних склонов и горизонтом долины (`alpha=0`), склоны сухого дёрна (`#6A6761`), широкая тропа оттенка кости (`#DDDAD4`) и наклонённый каменный монолит справа со светлым сколом (`#D1CEC9`) и ржавым окислом у основания (`#898580`); участки под нижними уступами дорисованы продолжением светлой меловой тропы.
   - `near.webp` (из `nameless-barrows/near.png`, скорость `0.70`, `opacity: 1.0`, `alpha=0` в центре): два раздельных уступа из тёмного сланца и сухого дёрна с ржавым окислом (`#464442`) и двумя гладкими камнями цвета кости (`#C0BDB8`) в нижних углах; центральная боевая зона и нижний проход тропы полностью прозрачны (`alpha=0`).

## Запросы исходных концептов

### Сухой брод (`dry-ford`)

Историческая версия S06 создана по запросам из [assets/concepts/dry-ford/portrait-prompt.md](../../concepts/dry-ford/portrait-prompt.md) (27.11.2026). Действующий фон Св-45 с дорогой слева направо создан одной работой Codex `image_gen.imagegen` (03.12.2026), см. [assets/models/dry-ford/prompt.md](../../models/dry-ford/prompt.md) и [происхождение](../../models/dry-ford/provenance.json).

### Безмолвные поля (`silent-fields`)

```text
Portrait 9:16 vertical 2D environment concept art of Silent Fields (Безмолвные поля) for the dark fantasy game Soulmarked, painted in the exact same restrained hand-painted matte digital brushwork with broad flat planes and subtle edge texture as the reference Dry Ford portrait. Eye-level traveler perspective looking down an empty dirt road through abandoned dead farmlands after the Harvest. Soft directional light from the top-left. Three clear parallax depth planes:
1) Far plane (top 45%): low whitish overcast sky (#B8BAB6 to #D4D3CA) and distant low rolling hills shrouded in flat grey smoke and haze (#8B8E8C, #6E716F), no sharp mountain peaks.
2) Mid plane (middle): a wide, open, flat compacted grey-earth and pale dust road (#7A7972, #9E9884) winding through the center from the horizon down to the bottom edge, flanked on the left and right sides by low harvested fields of faded dry straw (#C8B77F, #A99B6B) and a single weathered wooden fence post or abandoned stone boundary marker on the right side (around 78% width, 60% height) catching the top-left light. The central combat area (30% to 70% width in the middle and lower half) must remain completely open, flat, and uncluttered so combat sprites stand out clearly.
3) Near plane (bottom corners only): two separate asymmetric low earthen bank and dry straw clumps entering only at the bottom-left and bottom-right corners (#4E504D, #6C6858, #C8B77F), leaving a wide open road passage between 35% and 70% width all the way to the bottom pixel row.
Color palette strictly muted and desaturated by 30%: faded straw (#C8B77F, #A89A6E), grey smoke (#8B8E8C, #6D716F), whitish low sky (#C9C9C1), dark slate-earth shadows (#363B3C, #262C2E). Three large tonal masses, rare broad facets, detail only on the periphery. Full bleed edge-to-edge painting with NO characters, NO people, NO monsters, NO animals, NO birds, NO buildings with windows, NO glowing magic, NO text, NO watermark, NO borders or frames.
```

### Безымянные могильники (`nameless-barrows`)

```text
Portrait 9:16 vertical 2D environment concept art of Nameless Barrows (Безымянные могильники) for the dark fantasy game Soulmarked, painted in the exact same restrained hand-painted matte digital brushwork with broad flat planes and subtle edge texture as the reference Dry Ford concept. Eye-level traveler perspective looking along an ancient forgotten path winding between low burial mounds of vanished peoples. Soft directional twilight light from the top-left. Three clear parallax depth planes:
1) Far plane (top 45%): cold twilight sky (#464E54 at top grading to muted pale dusk #98978A near the horizon) and low rounded silhouettes of distant ancient earthen barrow mounds (#4D4C38, #3D413C), no sharp peaks.
2) Mid plane (middle): an open, flat pale bone-colored chalk and packed dry earth path (#C8BFA8, #E3D9C6) curving gently through the center from the horizon to the bottom edge, bordered on left and right by low slopes of dry olive-brown turf (#5E5A3C, #4A4730) and a single tilted, uninscribed weathered monolith slab on the right side (around 78% width, 60% height) with a pale bone-colored chipped upper facet (#E3D9C6) and a muted rust mineral stain (#8C4A2C) at its base. The central combat zone (30% to 70% width in the middle and lower half) must remain completely open and flat so enemy sprites stand out clearly.
3) Near plane (bottom corners only): two separate asymmetric low foreground ledges of dark turf and slate stone with subtle rust-colored mineral earth (#36382C, #5E5A3C, #8C4A2C) and a smooth pale bone-colored stone (#E3D9C6) entering only at the bottom-left and bottom-right corners, leaving a wide unobstructed path between 35% and 70% width all the way down to the bottom edge.
Color palette strictly muted and desaturated by 30%: dry turf (#5E5A3C, #484632), pale bone mineral/chalk (#E3D9C6, #C4BBA6), muted rust oxide (#8C4A2C, #6E3E28), twilight sky (#464E54, #8E8D82), deep slate shadows (#232B2E). Three large tonal masses, rare broad facets, detail only on the periphery. Full bleed edge-to-edge painting with NO characters, NO skeletons, NO skulls, NO blood, NO religious symbols, NO crosses, NO runes or inscriptions, NO text, NO watermark, NO borders or frames.
```
