# Атлас материалов Soulmarked

Исходный набор из 16 рисунков создан Codex ImageGen (`image_gen.imagegen`) 27.11.2026. Каждый запрос отправлен отдельно с прозрачным фоном и тремя изображениями, перечисленными в порядке приложения. У нажатой охры ниже записана генерация для S01c от 28.11.2026.

1. [controls.webp](../../../docs/ui/baseline/kit/controls.webp)
2. [indicators.webp](../../../docs/ui/baseline/kit/indicators.webp)
3. [c-chosen.webp](../../../docs/ui/baseline/direction/c-chosen.webp)

## Раскрой

Координаты в эталоне — левый, верхний, правый и нижний края, начало в левом верхнем углу. Размеры образцов взяты по ширине видимых рамок из [описания кита](../../../docs/ui/kit.md). Для плиты показаны плашка и строка или панель, для кнопки с ржавой кромкой применена сетка вторичной кнопки. Ткань показана на вкладке и на ширине заголовка режима 208×40 для проверки шага стежка. Полосы показаны при частичном и полном заполнении. Для здоровья взяты 35%, для прогресса 25%, для брони и таймера выбран пример с половиной ширины. Округление — до пикселя.

| Материал | Эталон · область, px | Два образца, pt | Нарезка | 1x, px | 2x, px | 3x, px |
|---|---|---|---|---|---|---|
| Светлая плита | c-chosen.webp · 317, 139, 697, 242 | 86×40 / 366×64 | 9 частей | `slate_slab_light_1x.png` 144×44 | `slate_slab_light_2x.png` 288×88 | `slate_slab_light_3x.png` 432×132 |
| Тёмная плита | controls.webp · 82, 1368, 481, 1459 | 48×40 / 366×216 | 9 частей | `slate_slab_dark_1x.png` 144×80 | `slate_slab_dark_2x.png` 288×160 | `slate_slab_dark_3x.png` 432×240 |
| Выемка | indicators.webp · 751, 263, 1009, 323 | 150×4 / 310×24 | 9 частей | `recess_1x.png` 148×12 | `recess_2x.png` 296×24 | `recess_3x.png` 444×36 |
| Охра · обычная | controls.webp · 22, 139, 193, 240 | 100×34 / 342×56 | 9 частей | `ochre_normal_1x.png` 120×38 | `ochre_normal_2x.png` 240×76 | `ochre_normal_3x.png` 360×114 |
| Охра · нажатая | controls.webp · 202, 139, 362, 240 | 100×34 / 342×56 | 9 частей | `ochre_pressed_1x.png` 120×38 | `ochre_pressed_2x.png` 240×76 | `ochre_pressed_3x.png` 360×114 |
| Серый камень | controls.webp · 368, 139, 523, 240 | 100×34 / 342×56 | 9 частей | `ochre_stone_1x.png` 120×38 | `ochre_stone_2x.png` 240×76 | `ochre_stone_3x.png` 360×114 |
| Светлая кромка | controls.webp · 29, 318, 278, 384 | 108×44 / 342×48 | 9 частей | `slate_edge_light_1x.png` 148×36 | `slate_edge_light_2x.png` 296×72 | `slate_edge_light_3x.png` 444×108 |
| Ржавая кромка | controls.webp · 53, 455, 340, 527 | 108×44 / 342×48 | 9 частей | `slate_edge_rust_1x.png` 148×36 | `slate_edge_rust_2x.png` 296×72 | `slate_edge_rust_3x.png` 444×108 |
| Ткань со швом | controls.webp · 229, 1140, 418, 1290 | 74×76 / 208×40 | 9 частей | `cloth_seam_1x.png` 74×76 | `cloth_seam_2x.png` 148×152 | `cloth_seam_3x.png` 222×228 |
| Костяная вставка | indicators.webp · 207, 1019, 708, 1108 | 112×30 / 170×28 | 9 частей | `bone_inlay_1x.png` 140×28 | `bone_inlay_2x.png` 280×56 | `bone_inlay_3x.png` 420×84 |
| Каменное гнездо | c-chosen.webp · 666, 249, 700, 284 | 48×48 / 56×56 | целиком | `stone_socket_1x.png` 56×56 | `stone_socket_2x.png` 112×112 | `stone_socket_3x.png` 168×168 |
| Медальон | controls.webp · 55, 592, 186, 721 | 34×34 / 56×56 | целиком | `medallion_1x.png` 56×56 | `medallion_2x.png` 112×112 | `medallion_3x.png` 168×168 |
| Здоровье | indicators.webp · 500, 277, 573, 312 | 109×24 / 310×24 | 3 части | `fill_health_1x.png` 156×18 | `fill_health_2x.png` 312×36 | `fill_health_3x.png` 468×54 |
| Броня | indicators.webp · 266, 445, 349, 477 | 155×12 / 310×12 | 3 части | `fill_armor_1x.png` 120×12 | `fill_armor_2x.png` 240×24 | `fill_armor_3x.png` 360×36 |
| Таймер | indicators.webp · 271, 492, 374, 519 | 125×8 / 250×8 | 3 части | `fill_timer_1x.png` 100×8 | `fill_timer_2x.png` 200×16 | `fill_timer_3x.png` 300×24 |
| Прогресс | indicators.webp · 764, 725, 996, 752 | 38×4 / 150×4 | 3 части | `fill_progress_1x.png` 54×4 | `fill_progress_2x.png` 108×8 | `fill_progress_3x.png` 162×12 |
| Тёмная панель | hero_card.webp (S02) · 10, 55, 380, 520 | 390×476 | 9 частей | `slate_panel_1x.png` 128×192 | `slate_panel_2x.png` 256×384 | `slate_panel_3x.png` 384×576 |

Мастера в `sources/` — обрезанные по внешнему силуэту ответы модели в WebP без потерь после уменьшения. Растровые файлы для игры сохраняют прозрачность. В [slices.json](../../../game/assets/ui/materials/slices.json) поля заданы в пикселях 1x. Для исходника 2x или 3x каждое поле умножается на плотность. Для `three_patch` сохраняются левый и правый торцы. Режим `whole` означает «масштабируется целиком». Четыре поля у таких материалов равны нулю.

## Запросы

Для исходного набора каждый запрос состоит из общего абзаца и задания материала, приведённого под его именем.

> Правка по трём изображениям. Вынеси один указанный материал из игрового интерфейса Soulmarked в отдельный чистый мастер-спрайт. Эталон 1 — лист управления, эталон 2 — индикаторы, эталон 3 — выбранное направление со сценой боя. Дай только сам предмет анфас, без перспективы, на действительно прозрачном фоне, без внешней тени. Без текста, символов, чисел, украшений или подписей. Ручная живописная огранка, ясные крупные грани, матовые поверхности, свет сверху слева как в эталоне. Спокойное, почти равномерное по тону поле для будущего текста. Силуэт целиком.

### slate_slab_light

Светлая сланцевая плита со сколом. Форма жетона из шапки этапа на третьем эталоне, вытянутый прямоугольник 3:1 со скошенными углами. Лицевая плоскость холодный серо-синий сланец среднего тона. Один явный неглубокий треугольный скол в левом верхнем углу, края из 2–3 слоёв сланца с тонкими светлыми фасками. Всё повреждение внутри угла. Читаемые мазки, без гранитного зерна.

Ответ `exec-8dcf8de4-ceb4-4855-aa72-2ce3d2f70547.png`. Мастер [slate_slab_light.webp](sources/slate_slab_light.webp).

### slate_slab_dark

Первый запрос. Тёмная сланцевая плита. Жетон этапа из нижнего ряда на листе управления. Вытянутый прямоугольник шириной ровно в три высоты, плоская тёмно-сизая лицевая плоскость, тёмные края слоистого сланца. Матовый ломаный холодный блик по верху, небольшой характерный скол у верхнего правого угла. 9-slice для рамки.

На кадре 366×216 грани вытягивались по высоте. Итоговый запрос.

Сделай тёмную сланцевую плиту для широкой панели навыков 366×216 pt. Это НЕ узкая полоска. Только один крупный прямоугольник со сторонами примерно 1,7:1, в горизонтальном кадре, лицевая сторона почти чёрного сине-серого сланца с видимыми небольшими живописными клиньями слоистой породы (20–30 мягко различимых плоскостей в середине), как у правой части жетона этапа на эталонах. Предельно тонкая естественная каменная светлая фаска по краю, не толще 2% высоты. Только короткие срезы углов, не больше 3% ширины; возле правого верхнего угла компактный скол той же ширины. Внутри пусто, все живописные грани природные, очень сдержанные по контрасту. Не добавляй монограмму, надпись и кант иного материала. Панель предназначена для 9-slice.

Ответ `exec-a127e6f1-1e39-4235-9ae8-1f24f3d738f4.png`. Мастер [slate_slab_dark.webp](sources/slate_slab_dark.webp).

### recess

Исходник пустой выемки полосы здоровья из правого края второго ряда индикаторов. Углубление вытянутой горизонтальной формы длиной в шесть высот, со срезанными углами; низкая фасетированная графитово-сизая каменная кромка и глухое почти чёрное каменное дно. Дно внутри НЕ прозрачно. Самостоятельная пустая дорожка целиком.

Ответ `exec-83fa2657-e03b-4799-87b6-09dce0abc80e.png`. Мастер [recess.webp](sources/recess.webp).

### ochre_normal

Сними только золотисто-охристое тело первой обычной кнопки «Нанять» первого ряда управления. Горизонтальная пластина 2.5:1 с короткими срезанными углами, кованая тёплая жёлто-охристая гранёная поверхность, большая светлая чеканная верхняя грань и короткая тёмная нижняя грань. Достаточно светлая для чёрной надписи. Сохранить неправильные плоскости чеканки, без монеты и текста.

Ответ `exec-36cde122-9dea-44a4-be19-d9c40c64e061.png`. Мастер [ochre_normal.webp](sources/ochre_normal.webp).

### ochre_pressed

Codex ImageGen (`image_gen.imagegen`), 28.11.2026, прозрачный фон. Для первого запроса взят кроп `(193, 128)–(365, 252)` [листа управления](../../../docs/ui/baseline/kit/controls.webp), увеличенный ×4.

> Use case: stylized-concept. Create one orthographic 2D game UI sprite, the surface of the pressed state of the attached reference button. Treat the attached art as mood and material reference. Remove all text and coins. Wide rectangular plate, width 3.16 times the height. Three long straight edges and a straight bottom, four small diagonally clipped corners, each cut about 4 percent of width. This sprite depicts the view inside a shallow recessed opening. The transparent background directly touches a narrow painted umber contact shadow at the top edge: there is zero outer frame, zero lip, zero bevel outside this shadow. From top to bottom, first 5 percent of height is flat opaque dark warm umber (#422C10) along the full width and around the corner cuts; next 3 percent has a brisk smooth transition to a lighter ochre; entire middle is warm ochre (#9A7137 to #A0783D) with softly hammered planes and mild mineral texture; bottom can have a little more amber and darkens very slightly at the edge. Soft illumination from below only. At the top and through both top corner cuts, only shadow, no lit edge, no double line, no streaks. Keep upper short sides similarly in shadow. The only part that reads as a rim at top is dark, matte and 5 percent of height. Simple empty surface for live black type. True transparent alpha exterior with clean cut edge. No drop shadow, border frame outside the cutout, raised bevels, gradients across the exterior, UI lettering, marks, or presentation background.

Ответ `exec-afd6212b-220f-487d-afaa-8d0b127651ca.png`. Для правки взят его кроп по габариту альфы ≥128, приведённый к 832×264 px фильтром Lanczos. Финальный запрос с этим изображением, Codex ImageGen, 28.11.2026, прозрачный фон.

> Use case: precise-object-edit. Edit the attached transparent game sprite, keeping its exact chamfered outline, aspect ratio, face texture, quiet facets, sides and bottom. Correct only the INSIDE TOP EDGE. Keep the very first thin dark contact stripe bordering the entire silhouette on top (roughly 5% of the body height, opaque soft brown around RGB 65,45,18). The broad diffuse dark shadow beneath the stripe currently covers much of the face. Remove that diffuse shadow below the thin stripe, right up to the inner boundary of the stripe. Immediately below the stripe, match the uniform brightness and subtly faceted amber-ochre of the existing central face (target RGB about 151,110,50). The result has just a tight dark flat upper seam that almost abruptly gives way to the uniformly colored face. Through the chamfered corners the seam and the corner remain shaded dark. The entire top, including the very first perimeter pixel, has only a dark thin seam followed by continuous face, with no raised rim, shine, bright edge, or pale accent. Keep clean true transparency outside the complete silhouette. Do not add text, decorative edging, ground, or any other object.

Ответ `exec-116f9fa4-1f85-483d-b9bc-39a457a59504.png`. Кроп по габариту альфы ≥128, `(0, 17)–(2170, 706)`, сохранён без потерь в мастер WebP версии `1e3d671`.

Для каждой плотности `s` верхние 16 строк мастера масштабированы до `120s × 2s`, остальная часть до `120s × 36s`. Участки собраны сверху вниз в PNG с исходной прозрачностью. Обе части масштабированы Lanczos. Поля 9-slice 11 / 8 / 11 / 7 px при 1× из [карты раскроя](../../../game/assets/ui/materials/slices.json).

#### S01c · Четвёртая повторная проверка

Codex ImageGen (`image_gen.imagegen`), 28.11.2026, прозрачный фон. Эталон для каждого запроса — [лист управления](../../../docs/ui/baseline/kit/controls.webp), ряд 1, кроп `(193, 128)–(365, 252)` по записи выше, увеличенный ×4 фильтром Lanczos. Зерно в ответах отсутствует.

**Запрос 1.** Кроп эталона и силуэт обычной охры `ochre_normal_2x.png`, увеличенный ×4 фильтром Lanczos.

> Create the replacement pressed-state texture for an original game's primary button. Image 1 is the approved visual reference for the hammered umber-gold material. Image 2 is the exact silhouette and texture edit target. Preserve the geometry and alpha silhouette of image 2 exactly (same canvas, same corners and placement). Only change the lighting and coloration INSIDE that alpha. Output a single orthographic transparent sprite. Pay particular attention to geometry: four long absolutely straight 45-degree corner cuts, top cuts extending right/left about 7.5 percent of total width and 23 percent of total height, wide straight horizontal top, with NO square or rounded corners. Those long diagonal ends matter; copy image 2 instead of redesigning. Top edge is recessed: 2.2 pt of dark flat contact shadow around #473017, which is about the first 4 percent of height at top. Narrow and sharply defined, including near the diagonal corners, directly followed by the warm ochre face without a highlight, pale stroke or double rim. Face must be comfortably legible with black type after a light dimming: use base sRGB around (172,126,66), low-contrast hammered planes, no glare, brightest face at most slightly above that. Keep the lower edge shallow and preserve chamfers there too. Flat stone/metal illumination appropriate to a button pressed into a shallow socket. No text, symbols, coin, painted background, checkerboard, external shadow, mockup or alternative objects. True transparent RGBA. Do not reduce the diagonal chamfer dimensions.

Ответ `exec-a9c87b98-48bd-489c-939c-67d202f2339a.png`.

**Запрос 2.** Кроп первого ответа `(9, 12)–(2162, 709)` в 960×311 px и кроп эталона.

> Precisely edit the FIRST attached transparent sprite for the pressed primary button state. The SECOND image is the approved color/material reference, not an edit target. Keep the first sprite's blocky straight 45° chamfers (each extends 7.5% of overall width and 22% of overall height), whole transparent silhouette and position exactly as in the FIRST image. No new geometry. Keep the texture and low-relief hammered facets. Lift ONLY the middle ochre plate brightness to a fairly uniform sRGB (175, 130, 68); wide lighter midtones, muted brown-gold color. Maintain a darker pressed surface than a regular golden button. Along the very first 4% of the full sprite height the upper contact seam is dark brown #473017 and matte, without shine; across the next 1% transition promptly to the middle ochre color. At 6% from top it already has the same hue and luminance as the central face. No broad dark gradient below the seam. No light band or highlighted facet running parallel to the top. At each diagonal upper corner the rim is also shade, with no highlight strokes. The lower rim stays quiet and dark enough to define the edges. Erase all non-object pixels so output is native RGBA with pure transparent exterior. Return one orthographic sprite only, same chamfered geometry and crop as the FIRST image. No text, coin, checkerboard, background, or second sprite.

Ответ `exec-577a6477-5403-4d1a-874f-098f8540be7c.png`.

**Запрос 3.** Тот же кроп первого ответа, силуэт обычной охры и кроп эталона.

> Edit the FIRST transparent image, a textured octagonal button plate with four sharp exact 45 degree corner cuts. Keep its silhouette, overall width, plane pattern, and alpha, including the long diagonal corners. The first image is much too dark overall. Make the ENTIRE broad central face very noticeably brighter and slightly less saturated, flat medium-light honey gold (target #C39456 / RGB 195,148,86); imagine exterior daylight on the central hammered face. The SECOND image shows the exact color family and approximately the desired lighter midtones. The THIRD is the approved material reference crop. Keep the pressed cue as an isolated VERY thin dark chocolate-umber contact stripe on the top 4% of height (#513817 / RGB 81,56,23), immediately adjoining the bright central gold on its inner side, with a crisp clean transition. The thin stripe is dark, NOT a specular highlight. Remove the soft shaded gradient under the stripe, and remove any luminous parallel streak or bright top bevel. At one-twentieth of the sprite height the gold face should already reach its usual center color. Carry narrow dark shading around the top diagonal edges. Preserve the large diagonal corner cuts, with no outside contour or stroke. A shallow bottom edge plus broad hammered soft facets. Produce one wide native transparent game texture without words, letters, symbols, checkerboard or objects. The alpha cutouts must stay genuinely clear. Prioritize the exact geometry and a real substantial lift of the inner plate, all across the text-bearing middle.

Ответ `exec-4ec97aee-4297-49d0-9061-0c4973faf714.png`.

**Запрос 4.** Третий ответ без преобразований и кроп эталона.

> Make a precise finishing edit of the FIRST attached game texture, on native transparency. Its hammered ochre central face is approved for color and texture: keep those broad #C39456 midtones. SECOND image is the approved control reference for the material, not an edit target. Change only the chamfer geometry and the top rim of the first texture. At the upper corners the current cut has the right horizontal width but is slightly too tall: preserve its horizontal length of 7.5% of sprite width and make the vertical depth of both straight diagonal cuts 18% of sprite height. At the lower corners, the cut is similarly too tall: make both straight diagonals 6.5% of sprite width and 15% of sprite height. All four are properly clipped diagonal corners, not rounded. Long flat straight top and bottom, and tall flat vertical left and right sides on the true alpha silhouette. The first image's dark umber top seam is the right kind of pressed contact shadow: retain the sharp transition and dark ~#503617 tone. Make the top dark stripe a little thicker, around 5% of sprite height, with no surrounding specular glint or light bevel. Around the two upper diagonal cuts the adjoining surface does not brighten. Immediately after the stripe, resume the same golden tones as at the center. Keep the upper facet subdued and never brighter than the rest of the face. Keep the quiet dark lower surface. Exterior blank, genuinely transparent, no cast shadow or outside frame. One orthographic sprite only, no letters, marks, currency, other objects, or checkerboard.

Ответ `exec-fa59e301-bbbc-41a7-b67b-44e3b16c9e33.png`.

**Запрос 5.** Четвёртый ответ без преобразований и кроп эталона.

> Precise edit of the first attached transparent game texture for the Soulmarked primary button. Second image is approved visual reference for the hammered material. The first image already has the right octagonal silhouette, straight sidewalls, four clearly cut diagonal corners, canvas, tonal palette, and alpha. Keep all of those exactly. Keep the opaque dark brown #452D12 flat upper rim exactly as it is. Edit ONLY the first ochre plate facet immediately below that dark rim, and the adjacent ochre top corner facets. They are too bright and look like a raised rim. They need to be a distinctly subdued medium brown ochre #AB7B40, slightly darker than the rest of the golden plate rather than lighter. Have this first facet blend naturally into the surrounding hammered polygons, retaining their texture, without a noticeable horizontal bright line or glow under the dark rim. No change to any other facets, the main face (which should stay bright for black game type), or the lower shaded rim. Maintain the top dark rim and both upper transparent chamfers. Return the one orthographic sprite on true transparent RGBA; no marks, no words, and no external frame or drop shadow.

Ответ `exec-d604ed30-57b4-4a9e-bb01-5dbc7eaf8800.png`.

Пятый ответ использован для мастера. Кроп `(0, 38)–(2170, 712)` задаёт ширину тёмной кромки. Для выравнивания с обычной охрой добавлено прозрачное поле по 8 px сверху и по 2 px с боков. Кроп перенесён на холст без маски и приведён Lanczos к 832×309 px, как у обычной охры. Мастер сохранён в WebP lossless RGBA. Экспорт 120×38, 240×76 и 360×114 выполнен из целого мастера штатным `tools/materials_atlas.py`. Поля 9-slice при 1× — 11 / 8 / 11 / 7 px. [Замеры и отклонённые варианты](../../../docs/ui/review/S01c/theme/recheck-4/README.md)

### ochre_stone

Сними только серую недоступную третью кнопку «Нанять» первого ряда управления. Пропорция 2.5:1, прямоугольник с коротко скошенными углами. Серая графитовая каменная широкая лицевая плоскость с тихими крупными тёмными гранями, отличительная серебристо-серая приподнятая верхняя фаска и угловые сколы. Средний тон холодного серого, темнее нормальной жёлтой охры, никаких тёплых оттенков. Без чисел и иконок.

Ответ `exec-1e9dcd82-af41-446b-a29a-7710bc706367.png`. Мастер [ochre_stone.webp](sources/ochre_stone.webp).

### slate_edge_light

Изолируй пустую тёмно-сизую сланцевую кнопку из первой колонки второго ряда управления. Ширина в четыре высоты, коротко срезанные углы, лёгкая светлая серебристо-сланцевая фасетированная кромка толщиной 1/12 высоты, скол у левого угла, матовый сине-чёрный центр с крупными плоскостями как в эталоне. Без надписи.

Ответ `exec-f6997c83-0b89-4413-b655-c70a6ab2ee02.png`. Мастер [slate_edge_light.webp](sources/slate_edge_light.webp).

### slate_edge_rust

Изолируй пустую кнопку опасного действия из первой колонки третьего ряда управления. Вытянутый прямоугольник 4:1 с коротко срезанными углами, тёмный графитовый сланец и узкая ржаво-красная гранёная медно-железная кромка толщиной 1/12 высоты. По верху несколько чётких светлых граней, по низу затемнено. Сохрани вид чернёного центра, убрать надпись и значок.

Ответ `exec-d7ec0aac-fa44-438b-90c7-bf6d74b844d5.png`. Мастер [slate_edge_rust.webp](sources/slate_edge_rust.webp).

### cloth_seam

Одиночная невыбранная тканевая вкладка нижнего ряда направления В и ряда вкладок управления. Почти квадратная вырезка плотного тёмного серо-синего льна, широкий пустой центр, подвёрнутый край, несколько коротких редких грубых стежков потускневшей льняной нитью вдоль края. Слегка бахромчатый нижний край с едва заметным спуском в центре, натуральные порезы на углах, мягкая тканая фактура. Нет камня, обрамлений, креплений, ярких золотых кантов, значков или надписи.

Ответ `exec-ca5aee4a-f8a9-44d2-a85b-c39805dd3b99.png`. Мастер [cloth_seam.webp](sources/cloth_seam.webp).

### bone_inlay

Выдели пустую светлую костяную плашку из ряда Сила листа индикаторов. Длина в пять высот, срезанные углы, резная слегка желтоватая кость с широкими плоскостями и парой деликатных трещинок возле края, тёплый тёмный торец по низу, лицо пригодно для чёрных цифр. Только единый кусок бледной кости без перегородок, значков, гравировок и букв.

Ответ `exec-c290f612-4820-46e6-aaec-b26ac4c93e14.png`. Мастер [bone_inlay.webp](sources/bone_inlay.webp).

### stone_socket

Выдели последнее пустое каменное гнездо из ряда круглых насечек непосредственно под плашкой этапа на третьем изображении. Строго круглая неглубокая выемка анфас, утопленное сплошное очень тёмное каменное дно, тонкий низкий ломаный серо-сланцевый обод с тенью под верхом и тонким светом снизу. Камень снаружи обода обрезан в круглую форму. Прозрачно только снаружи круглого гнезда. Без фишки, подсветки или знака.

Ответ `exec-f811de5f-d64a-43c7-bcd3-a730a2c9b941.png`. Мастер [stone_socket.webp](sources/stone_socket.webp).

### medallion

Выдели пустой круглый сланцевый медальон из ряда кнопок со свитком на листе управления. Полностью убери свиток. Строго круглый диск, глубоко-сизый матовый сплошной центр, выразительный внешний обод из крупных граней поднятого сколотого камня толщиной около одной десятой диаметра, яркие верхние серебристо-серые грани, тёмная нижняя кромка. В интерьере медальона только камень.

Ответ `exec-f8689cd5-993a-45b6-99b4-913018c96d1d.png`. Мастер [medallion.webp](sources/medallion.webp).

### fill_health

Только отдельная красно-терракотовая каменная вкладка здоровья из ряда здоровья второго эталона, БЕЗ окружающей рамки или дорожки. Длинная горизонтальная сплошная узкая полоса 8:1 с малыми срезами на торцах, красно-ржавая живописная сердцевина, видимые матовые многоугольные микросколы и неглубокая более светлая верхняя грань. Плавно однородный ритм по длине, формат для повтора в ширину. Без текста.

Ответ `exec-1fa22635-b006-4c3b-985b-b3ca6673627f.png`. Мастер [fill_health.webp](sources/fill_health.webp).

### fill_armor

Только отдельная серо-стальная вкладка брони из строки со щитом и числом 450 на листе индикаторов. Вынь длинную сплошную узкую полоску 8:1 без гнезда и окружающей рамки. Дымчато-серебристые металлические плоские грани, крупная, но неглубокая рубка, слегка срезанные концы. Цвет нейтральный серый с лёгкой синевой, верхняя грань чуть светлее. Однородное повторяемое по длине тело, без символов.

Ответ `exec-f72e5ccb-94d1-4a33-9745-75de8f177b73.png`. Мастер [fill_armor.webp](sources/fill_armor.webp).

### fill_timer

Только отдельная вкладка таймера из строки с песочными часами 24 с на листе индикаторов. Вынь длинную сплошную узкую полосу 8:1, без рамки, гнезда или значков. Тёмный янтарно-медовый пигмент на матовом гранёном металле, коричнево-охристые короткие косые фасетки, небольшие срезы на торцах, спокойный повторяемый ритм по длине без центрального блика.

Ответ `exec-5c02d8b3-85bf-43f0-b7ad-213f65540dc8.png`. Мастер [fill_timer.webp](sources/fill_timer.webp).

### fill_progress

Только отдельная жёлтая вкладка из полной полосы в ряду «Прогресс» листа индикаторов. Вынь горизонтальную узкую сплошную полосу 8:1, без гнезда, рамки или счётчика. Светлое золото и жёлтая охра, невысокая чеканка из неровных широких фасеток, тонкая светлая верхняя грань, срезанные торцы, ровная яркость по длине. Без частиц и свечения.

Ответ `exec-63c87808-e3da-42b4-aa07-b52e1ef7ea90.png`. Мастер [fill_progress.webp](sources/fill_progress.webp).

## Материалы темы S01b

Codex ImageGen (`image_gen.imagegen`), 28.11.2026. Каждый запрос использует общий абзац и три изображения в порядке выше. Требования для новых спрайтов — 9-slice, один предмет на прозрачном фоне, поля вокруг, без текста и внешней тени. Координаты областей ниже заданы как x, y, ширина, высота.

### slate_edge_light_pressed

Материал slate_edge_light_pressed: вторичная кнопка «Подробнее» в нажатом состоянии, второй образец второго ряда controls.webp, область x289 y318 w227 h68. Плоский тёмный холодный сланцевый прямоугольник 4.1:1 с небольшими срезанными углами. Утопленная темная верхняя и боковая внутренняя фаска, приглушённая сизая нижняя кромка, чёткие небольшие угловые сколы. Поле кнопки сохраняет тёмный тон для светлого текста. Только один изолированный сланцевый прямоугольник по центру холста с равномерными полями прозрачности и непрозрачной серединой. 9-slice, без тени.

Области `controls.webp`: [[289, 318, 227, 68]]. Размер 1× 148×36 px. Ответ `exec-d866381c-862d-4975-8daf-4c929216d662.png`. Мастер [slate_edge_light_pressed.webp](sources/slate_edge_light_pressed.webp).

### slate_edge_light_disabled

Материал slate_edge_light_disabled: вторичная кнопка «Подробнее» в недоступном состоянии, третья второго ряда controls.webp, область x526 y318 w239 h68. Вытянутая плита 4.1:1 с коротко скошенными углами, глухая серая сланцевая плоскость с тихими плоскими клиньями и тонкой каменной фаской нейтрального пепельного оттенка, очень мало насыщенных синих тонов, приглушённый свет, маленькие выщербленные углы. Непрозрачное поле прохладного тёмно-серого цвета для беловатой надписи, тёмная внутренняя плоскость уровня примерно RGB 55, 57, 57. Только один предмет без теней за силуэтом. 9-slice.

Области `controls.webp`: [[526, 318, 239, 68]]. Размер 1× 148×36 px. Ответ `exec-8e09bbd8-356c-4906-a7fa-46208de8978d.png`. Мастер [slate_edge_light_disabled.webp](sources/slate_edge_light_disabled.webp).

### slate_edge_rust_pressed

Материал slate_edge_rust_pressed: нажатая опасная кнопка «Удалить», второй образец третьего ряда controls.webp, область x372 y455 w287 h77. Один широкий прямоугольник примерно 4.1:1 с короткими срезанными углами, вдавленная тёмная тёплая графитовая каменная плоскость, тёмная внутренняя тень по верхнему краю, тонкая тёмно-ржавая каменная фаска с рыжим бликом по нижнему краю и небольшими угловыми сколами. Середина непрозрачная и тёмная, как в нажатом состоянии эталона. Без предупреждающего знака, надписи, огня или тени за силуэтом. 9-slice.

Области `controls.webp`: [[372, 455, 287, 77]]. Размер 1× 148×36 px. Ответ `exec-a759ccd2-f771-4f23-a9f9-da90b8a014db.png`. Мастер [slate_edge_rust_pressed.webp](sources/slate_edge_rust_pressed.webp).

### slate_edge_rust_disabled

Материал slate_edge_rust_disabled: недоступная опасная кнопка «Удалить», третья в третьем ряду controls.webp, область x685 y455 w293 h77. Один горизонтальный прямоугольник шириной примерно в четыре высоты, короткие срезы углов, маленькие каменные сколы, тонкая выцветшая ржаво-серая кромка и тёмная нейтральная угольная сланцевая середина, глухая и матовая. Тихая текстура крупных каменных плоскостей. Кромка очень слабого кирпично-медного оттенка, холодная и десатурированная, без свечения. Середина непрозрачная и тёмная, как эталон. Без знака восклицания, надписи и теней за силуэтом. 9-slice.

Области `controls.webp`: [[685, 455, 293, 77]]. Размер 1× 148×36 px. Ответ `exec-22561194-3035-44a3-bea4-bd3912282dec.png`. Мастер [slate_edge_rust_disabled.webp](sources/slate_edge_rust_disabled.webp).

### focus_edge

Материал focus_edge: только тонкая тёплая кремово-золотая светящаяся кромка фокуса из первого и второго рядов controls.webp, области x524 y130 w170 h114 и x770 y309 w236 h78. Один замкнутый восьмиугольный контур горизонтальной кнопки со скошенными углами, 132:50. Тонкое яркое тёплое ядро линии с коротким золотистым ореолом как на эталоне. Вся середина полностью прозрачна, без камня, тела кнопки, золотой пластины, тени, знака или текста. Центр не закрашивать. Свечение только непосредственно вдоль кромки. Прозрачные поля вокруг. 9-slice.

Области `controls.webp`: [[524, 130, 170, 114], [770, 309, 236, 78]]. Размер 1× 132×50 px. Ответ `exec-514d726a-614e-4a7d-bb62-0182c0ca08cd.png`. Мастер [focus_edge.webp](sources/focus_edge.webp).

## cloth_seam_selected

Codex ImageGen (`image_gen.imagegen`), 28.11.2026. Вырезка первого места ряда 7 и принятая обычная вкладка приложены к запросу. Альфа сохранена, мастер обрезан и экспортирован в 1×, 2× и 3×.

> Create one production game UI material sprite for Soulmarked, the SELECTED version of the attached existing normal cloth tab. Image 1 is the approved appearance reference, the leftmost tab only. Image 2 is the accepted normal tab material; match its silhouette and woven blue-grey cloth, top folded seam and gently descending center hem. Match the reference leftmost tab's bright burnished muted yellow ochre outer piping, top and sides and stronger gold along the shallow V-shaped hem, with short irregular worn gold fringe mostly at the bottom corners. Interior is entirely dark desaturated slate-blue densely woven fabric with discreet stitches by the rim, dark enough for ivory text to be placed later. No icons, text, badges, symbols, typography, highlights in the center or associated interface. Single rectangular banner plate centered and straight, head-on orthographic, width about 1.4 times height, no perspective, no drop shadow beyond silhouette. Croppable real transparent background, modest transparent margin all around. Maintain coherent subtle material texture at 78×56 pixels. Output the isolated textured selected tab only.

## slate_panel

S02, 30.11.2026. Codex ImageGen (`image_gen.imagegen`) через Codex CLI 0.171. Большая тёмная панель для 9-slice вместо плитки 144×44 `slate_slab_light`, которая на панели 390×476 pt давала полосы. Эталоны в папке задания: вырезка панели карточки героя [hero_card.webp](../../../docs/ui/baseline/screens/S02/hero_card.webp) (10, 55, 380, 520) ×2 и нижнее окно [frames-containers.webp](../../../docs/ui/baseline/kit/frames-containers.webp) (0, 1150, 1024, 1536). Поле ровное (σ яркости ≈ 1,3 из 255), обод светлого сланца около 3 pt с тонкой бронзово-охристой линией, срезанные углы. Генератор отдал непрозрачный кадр: четыре треугольника за срезами углов сделаны прозрачными заливкой от угла кадра (допуск 30 по сумме RGB, сглаживание 0,8 px), остальное не менялось. Экспорт — `python3 tools/materials_atlas.py export slate_panel`, поля 8 px 1x со всех сторон. Проверка растяжения на 390×476 pt по 2x — без полос.

Задание Codex:

```text
Задание: сгенерируй ОДНО изображение встроенным инструментом генерации изображений (image_gen) и сохрани результат в out/slate_panel.png в этой папке. Затем запиши в out/prompt.md точный текст запроса, который ты передал генератору. Код для рисования не пиши, Python/PIL не используй для создания картинки — только генератор изображений. Если генератор вернул файл в другой папке, скопируй его в out/.

Приложены эталоны оригинальной мобильной игры Soulmarked: ref_hero_card_panel.png (большая тёмная панель карточки героя) и ref_window.png (окно из кита). Нужен материал БОЛЬШОЙ ПАНЕЛИ для девятисрезного растяжения (9-slice).

Что нарисовать: одна прямоугольная плита из тёмного мокрого сланца, вид строго спереди, вертикальный формат 1024×1536, плита занимает ВЕСЬ кадр до краёв. Цвет поля — глубокий холодный сине-зелёный сланец около #1B2A30…#22323A, как фон карточки героя на эталоне. Поверхность поля — очень спокойная, ровно освещённая, едва заметная мелкая зернистость камня и лёгкие пятна влаги, БЕЗ направленных штрихов, полос, трещин, бликов, градиента и крупных деталей: середину будут растягивать, любые полосы станут видны. Яркость поля одинакова от края до края.
По краю — тонкий ровный обод шириной около 3% короткой стороны: приподнятая фаска светлого сланца #5A6B70 с тонкой тёплой бронзово-охристой линией #A07A3C по внутренней кромке, как тонкая рамка панели на эталоне. Обод одинаковый по всей длине каждой стороны: без сколов, выщерблин и пятен на прямых участках. Углы слегка срезаны (небольшая фаска 45°), детализация камня только в самих углах. Мягкая внутренняя тень от обода внутрь поля шириной не больше 2% кадра.
Без текста, без украшений, без заклёпок, без рисунка внутри, без внешней тени, без окружения. Живописная тёмная фэнтези-манера кита, свет сверху слева.
```

Запрос к генератору, записанный Codex:

> Создай одно изображение 1024 × 1536 пикселей (вертикальный формат 2:3), готовую текстуру большой панели для 9-slice в мобильной игре Soulmarked. Первый референс задаёт цвет и сдержанность тёмного поля карточки героя. Второй показывает живописную обработку сланца в ките. Используй референсы как образцы материала и палитры.
>
> Одна прямоугольная плита из тёмного мокрого сланца. Камера строго перпендикулярна поверхности. Плита заполняет весь кадр, её внешние стороны совпадают с четырьмя краями изображения. Срезы под 45° небольшие и ограничены самими углами. Весь кадр непрозрачный. Нет полей, окружения, видимых боковых граней или внешней тени.
>
> Основное поле — глубокий холодный сине-зелёный сланец в диапазоне #1B2A30–#22323A. Равномерная яркость на всей площади поля. Только едва различимые мелкое зерно камня и слабые мелкие следы влаги. Середина должна выдерживать сильное растяжение в обоих направлениях. Убери из поля направленные мазки, полосы, прожилки, трещины, блики, градиенты и крупные пятна или детали.
>
> По периметру идёт тонкий приподнятый обод из светлого сланца #5A6B70 шириной около 31 пикселя (3% короткой стороны) с тонкой тёплой бронзово-охристой линией #A07A3C вдоль внутренней кромки. Профиль, толщина, тон и освещение одинаковы по всей длине каждого прямого участка. Прямые участки гладкие и непрерывные, без сколов, выщерблин, стыков и пятен. Детализация камня только в небольших срезанных углах. Мягкая внутренняя тень от обода затухает в пределах 20 пикселей. Живописная тёмная фэнтези-манера. Мягкий свет сверху слева читается только на фасках. Основное поле сохраняет равномерную яркость.
>
> Без текста, иконок, украшений, заклёпок и рисунка внутри. Выведи одно изображение самой плиты, без макета интерфейса.

Ответ `exec-16c21dc0-b579-4b4b-a209-5593a91e3948.png`. Мастер [slate_panel.webp](sources/slate_panel.webp).
