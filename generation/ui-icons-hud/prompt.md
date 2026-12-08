# Иконки экрана боя · S01b, работа 4

Генерация встроенным Codex ImageGen (`image_gen.imagegen`), 27.11.2026. Инструмент не сообщает версию модели. Свой ресурс Soulmarked.

Для каждой иконки к отдельному запросу приложена указанная PNG-вырезка. Координаты в запросах относятся к оригинальным листам 1024×1536. Форма задана [инвентарём иконок экрана боя](../../../docs/ui/kit.md#работа-4--экран-боя--19).

Исходники в `sources/` совпадают побайтно с выбранными ответами ImageGen. Для игры обрезаны прозрачные поля, рисунок вписан с сохранением пропорций в 62×62 и 124×124 px и центрирован в прозрачном PNG 64×64 и 128×128 px.

| Иконка | Силуэт | Размер знака, pt | Вырезка | Исходник | PNG в `game/assets/ui/icons/` |
|---|---|---:|---|---|---|
| Режимы | Три уложенные друг на друга каменные плитки. | — | [PNG](references/hud_modes.png) | [PNG](sources/hud_modes.png) | `hud_modes_1x.png`, `hud_modes_2x.png` |
| Чат | Облачко речи из камня. | — | [PNG](references/hud_chat.png) | [PNG](sources/hud_chat.png) | `hud_chat_1x.png`, `hud_chat_2x.png` |
| Печать навыков | Ладонь с кольцом метки в круглом каменном медальоне. | — | [PNG](references/hud_skill_seal.png) | [PNG](sources/hud_skill_seal.png) | `hud_skill_seal_1x.png`, `hud_skill_seal_2x.png` |
| Предел | Гора с замкнутым кругом души. | — | [PNG](references/hud_limit.png) | [PNG](sources/hud_limit.png) | `hud_limit_1x.png`, `hud_limit_2x.png` |
| Задания новичка | Раскрытый свиток с крупной искрой метки на углу. | — | [PNG](references/hud_beginner_quests.png) | [PNG](sources/hud_beginner_quests.png) | `hud_beginner_quests_1x.png`, `hud_beginner_quests_2x.png` |
| Задания | Свиток с сургучной печатью. | — | [PNG](references/hud_quests.png) | [PNG](sources/hud_quests.png) | `hud_quests_1x.png`, `hud_quests_2x.png` |
| Календарь | Каменная скрижаль с насечками. | — | [PNG](references/hud_calendar.png) | [PNG](sources/hud_calendar.png) | `hud_calendar_1x.png`, `hud_calendar_2x.png` |
| Ежедневный босс | Рогатый череп. | — | [PNG](references/hud_daily_boss.png) | [PNG](sources/hud_daily_boss.png) | `hud_daily_boss_1x.png`, `hud_daily_boss_2x.png` |
| Усиление | Восходящие шевроны. | — | [PNG](references/hud_boost.png) | [PNG](sources/hud_boost.png) | `hud_boost_1x.png`, `hud_boost_2x.png` |
| Карта | Сложенная карта с угловатой линией дороги. | — | [PNG](references/hud_map.png) | [PNG](sources/hud_map.png) | `hud_map_1x.png`, `hud_map_2x.png` |
| Назад | Стрела, обращённая влево. | — | [PNG](references/hud_back.png) | [PNG](sources/hud_back.png) | `hud_back_1x.png`, `hud_back_2x.png` |
| Закрыть | Каменный крест. | — | [PNG](references/hud_close.png) | [PNG](sources/hud_close.png) | `hud_close_1x.png`, `hud_close_2x.png` |
| Свиток | Развёрнутый лист с двумя свёрнутыми краями. | — | [PNG](references/hud_scroll.png) | [PNG](sources/hud_scroll.png) | `hud_scroll_1x.png`, `hud_scroll_2x.png` |
| Панцирь | Выпуклый щиток из трёх сегментов панциря. | — | [PNG](references/hud_shell.png) | [PNG](sources/hud_shell.png) | `hud_shell_1x.png`, `hud_shell_2x.png` |
| Замок | Висячий замок. | 24 | [PNG](references/hud_lock.png) | [PNG](sources/hud_lock.png) | `hud_lock_1x.png`, `hud_lock_2x.png` |
| Ромб новизны | Светящийся ромб. | 8 | [PNG](references/hud_new.png) | [PNG](sources/hud_new.png) | `hud_new_1x.png`, `hud_new_2x.png` |
| Кружок-счётчик | Круглый жетон с числом в центре. | 20 | [PNG](references/hud_counter.png) | [PNG](sources/hud_counter.png) | `hud_counter_1x.png`, `hud_counter_2x.png` |
| Кольцо загрузки | Разомкнутое кольцо с одним широким концом. | 24 | [PNG](references/hud_loading.png) | [PNG](sources/hud_loading.png) | `hud_loading_1x.png`, `hud_loading_2x.png` |
| Предупреждение | Треугольник с восклицательным знаком. | — | [PNG](references/hud_warning.png) | [PNG](sources/hud_warning.png) | `hud_warning_1x.png`, `hud_warning_2x.png` |

## hud_modes

Режимы. Приложена [вырезка](references/hud_modes.png) из [бейзлайна](../../../docs/ui/baseline/screens/battle-path.webp), (886, 354)–(980, 432).

Отобран ответ `exec-ee9dc0af-73bd-4012-8be2-7a41423eebdb.png`, сохранён как [исходник](sources/hud_modes.png).

```text
Generate one production HUD icon for original Soulmarked. Exactly three stacked broad tan sandstone tablets, ascending in size from top to bottom, slightly offset, matching the three stones inside the attached approved Modes button crop. Isolate the stones from the outer medallion and caption. Weathered matte carved stone, restrained hand-painted large planes, frontal, upper-left light. Keep chunky bold structural features at least 16% of the icon extent in their narrow dimension, for 32px. Bright tan faces for high contrast to dark slate (3:1 minimum), shadow only in the clefts. Center the one full icon with clear generous margins all around. Produce a square PNG with true transparent alpha. No visible ground, visible background, cast shadow, lettering, border or extra objects.
```

## hud_chat

Чат. Приложена [вырезка](references/hud_chat.png) из [бейзлайна](../../../docs/ui/baseline/screens/battle-path.webp), (60, 1158)–(144, 1232).

Отобран ответ `exec-33cff0d8-653c-435b-995c-9cb958c66696.png`, сохранён как [исходник](sources/hud_chat.png).

```text
Paint a single native HUD sprite for original Soulmarked using the attached approved baseline crop as reference. A single compact ROUNDED RECTANGULAR warm pale sand-stone speech bubble with a broad lower-left triangular tail, same shape and stones as attached baseline. The three dark ROUND dots are cleared holes in one row, deliberately small 13–15% of full width per hole, exactly equally spaced, centers about 26% of full width apart. Think enlarged 32px game icon with 4px dots at x=7,16,25 and extremely chunky bright intervening stone and broad side margins. Huge bright planar face, a few natural facet surfaces, no crack texture other than matte material. Remove the badge and stone holder. Hand-painted matte stone or parchment with simple, large planes, broad bevels and light from the upper left. Legible at 32 pixels when composited over #142329 slate. One entire centered square transparent PNG with clean empty margins and genuine alpha. No border, cast shadow, watermark, ground or added captions.
```

## hud_skill_seal

Печать навыков. Приложена [вырезка](references/hud_skill_seal.png) из [бейзлайна](../../../docs/ui/baseline/kit/controls.webp), (176, 780)–(344, 948).

Отобран ответ `exec-c4cbb867-421c-4a61-a4f3-6769aaaa5b66.png`, сохранён как [исходник](sources/hud_skill_seal.png).

```text
Single isolated original Soulmarked ability seal sprite on true transparent PNG. Faithfully follow attached approved calm ability hand medallion crop. Thin understated cool slate circular holder behind a huge front-on warm pale amber flat palm that practically FILLS the disk. Four unusually chunky upright finger bars and one broad left thumb, very short and wide blunt finger tips roughly 14 percent of total diameter each, 4.5 px minimum at 32 px. In the palm is one carved very dark ring with an especially thick uninterrupted circular band, with a warm pale dot in its center. Apply the dark annular mark like a HUGE dark o-shaped stamp, one wide continuous ring about 4 PX thick at 32 px with a small clearly pale center. Keep a tiny broad light ground for the mark. Stay close on color and shape to the attached calm seal, but bold enough at 32px. Matte weathered warm cream hand lit upper left, slate disk with a plain subtle ash rim, no sparks, no fire, no notification. No ground, outside shadows, icons, text, or extra objects. Icon completely within the square transparent canvas with clear margin.
```

## hud_limit

Предел. Приложена [вырезка](references/hud_limit.png) из [бейзлайна](../../../docs/ui/baseline/screens/return.webp), (274, 116)–(734, 326).
Гора и круг взяты из пейзажа Возвращения. В наборе бейзлайна отдельного значка Предела нет.
Отобран ответ `exec-9f3c3bd0-7db8-409d-b30c-022d452deb8d.png`, сохранён как [исходник](sources/hud_limit.png).

```text
Paint a single native HUD sprite for original Soulmarked using the attached approved baseline crop as reference. One chunky low blue-slate triangular mountain with broad pale facets beneath a thick round closed light-ice-blue soul circle, same mountain and circle motif on the approved landscape crop. The circular halo should dominate the top half, approximately 55 percent of total width, and be exceptionally bold: on a 32px sprite a 16px outer diameter halo with inner diameter about 5px, a matte 5-pixel thick wide icy-blue band, clear transparent center. Halo and summit have a transparent gap. Keep all features large and simplified, omit the sky, ground, and streams of light. Halo is a substantial painted ghost-stone ring, no filament. Hand-painted matte stone or parchment with simple, large planes, broad bevels and light from the upper left. Legible at 32 pixels when composited over #142329 slate. One entire centered square transparent PNG with clean empty margins and genuine alpha. No border, cast shadow, watermark, ground or added captions.
```

## hud_beginner_quests

Задания новичка. Приложена [вырезка](references/hud_beginner_quests.png) из [бейзлайна](../../../docs/ui/baseline/screens/battle-path.webp), (860, 502)–(1006, 644).

Отобран ответ `exec-67959f5d-5b25-4e07-9e29-a980be851d85.png`, сохранён как [исходник](sources/hud_beginner_quests.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. Open light parchment scroll with two chunky short rolled ends and a large, bright warm-gold diamond-shaped mark spark overlapping its upper right corner, as in the crop. No round stone holder. To distinguish it from a generic scroll, make the spark about a third of the width and angle the scroll slightly. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_quests

Задания. Приложена [вырезка](references/hud_quests.png) из [бейзлайна](../../../docs/ui/baseline/kit/controls.webp), (78, 618)–(162, 700).
Эталон задаёт бумагу и форму свитка. Сургучная печать задана в ките.
Отобран ответ `exec-3bccd8d1-944a-415b-963a-f706b81c37a0.png`, сохранён как [исходник](sources/hud_quests.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. Open warm parchment scroll with two heavy rolled ends, same parchment as the approved crop, and a large single brick-red circular wax seal with simple pressed stone-like texture in the lower right of the scroll. Grayscale must make the seal clearly distinct. No lettering, writing, or outer medallion. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_calendar

Календарь. Приложена [вырезка](references/hud_calendar.png) из [бейзлайна](../../../docs/ui/baseline/screens/battle-path.webp), (348, 138)–(654, 246).
Плашка этапа задаёт камень и насечки. Форма календаря задана в ките.
Отобран ответ `exec-b284f76c-33bd-461b-a6d8-d93b28db83ed.png`, сохранён как [исходник](sources/hud_calendar.png).

```text
Draw one compact nearly square sandstone calendar tablet for Soulmarked on genuine clear PNG alpha. Faithfully match the matte slate and warm pale chipped faces of the approved attached stage plate. The sculpted tablet has a pale warm stone central face. The only signs on the face are three bold DARK rectangular chiseled holes with slightly rounded ends, set SIDE BY SIDE vertically, each about one fifth of the whole tablet width and about one third of its height. Approximately 5 or 6 pixels thick each after shrinking the tablet to 32px, and at least a comparable 4px of white stone between the holes. Think a Roman calendar stone with THREE simple thick vertical tally slots set next to each other. Strictly vertical, not diagonal. Allow room for chunky blank margins and give each slot a wide dark center. No other decoration, numbers, letters, visible background, border UI, drop shadow. Entire sprite isolated centered. Hand-painted worn broad matte stone steps with subdued upper-left light.
```

## hud_daily_boss

Ежедневный босс. Приложена [вырезка](references/hud_daily_boss.png) из [бейзлайна](../../../docs/ui/baseline/kit/indicators.webp), (606, 390)–(696, 520).
В орнаменте есть череп. Рога заданы в ките.
Отобран ответ `exec-1b248d9a-4106-4d03-8126-0fca047233d9.png`, сохранён как [исходник](sources/hud_daily_boss.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. Broad, front-facing ancient ivory-bone skull carved like the one in the approved cropped boss ornament, with two prominent chunky upward swept horns. Broad eye sockets, a sturdy short jaw, no individually etched teeth, clear bone front planes. No dark shield backplate behind it. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_boost

Усиление. Приложена [вырезка](references/hud_boost.png) из [бейзлайна](../../../docs/ui/baseline/screens/battle-path.webp), (60, 490)–(138, 566).

Отобран ответ `exec-0f83999d-029b-4115-9a65-eb07b915a19f.png`, сохранён как [исходник](sources/hud_boost.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. Exactly two separated very thick ascending stacked chevrons carved from warm pale stone as in the reference, with stout angled arms and broad clear separation. Keep upright centered chevrons. Omit the round holder and golden cooldown arc. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_map

Карта. Приложена [вырезка](references/hud_map.png) из [бейзлайна](../../../docs/ui/baseline/screens/battle-path.webp), (190, 364)–(446, 440).
Плашка силы задаёт тон светлой состаренной поверхности. Складки и дорога заданы в ките.
Отобран ответ `exec-786ff560-25c9-481d-bb4b-41ac4a234352.png`, сохранён как [исходник](sources/hud_map.png).

```text
Paint one isolated game HUD folded map icon, true transparent square PNG, for Soulmarked. Reference crop supplied for its warm muted bone color, aged matte light surface and broad shading. The icon itself is a squat SQUARE piece of cream parchment, three broad vertical folds like an accordion, with a rough but simple paper edge, no frame or medallion. Across the middle is an EXTREMELY THICK DARK CHARCOAL ZIGZAG ROAD in a single high contrast stripe. The stripe is as thick as the width of ONE of the three paper panels, about a quarter of the WHOLE icon width, with squared caps where it reaches the left and right outer paper edges. Think 8 PIXELS thickness measured across the stripe on a 32px icon. It should look like one irregular extremely bold wide dark ribbon or a huge dark country road painted on the paper, with only TWO moderate angular turns, and with blank cream area above and below. Use chunky, flat matte painted broad planes, a little weathering, and upper-left light. Keep the map front-facing, entirely in frame, centered with transparency around it. No symbols, arrows, swords, letters, numbers, inks other than the road, flat stage plate, texture scratches, cast shadow, watermarks or background.
```

## hud_back

Назад. Приложена [вырезка](references/hud_back.png) из [бейзлайна](../../../docs/ui/baseline/screens/daily-boss.webp), (48, 24)–(132, 82).

Отобран ответ `exec-406ba4a5-e7a3-4e53-90ad-6fb4c1265b6f.png`, сохранён как [исходник](sources/hud_back.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. One solid left-pointing pale warm bone sandstone arrow glyph. Match the simple horizontal stem and angled arrowhead in the reference back button; make the stem and arms wide and blunt enough at 32 px. Isolate from the dark slate button behind it. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_close

Закрыть. Приложена [вырезка](references/hud_close.png) из [бейзлайна](../../../docs/ui/baseline/kit/frames-containers.webp), (900, 1164)–(962, 1230).
У образца тёмный крест на светлом медальоне. Для сравнения на сланце крест сгенерирован из светлого камня.
Отобран ответ `exec-02352e90-db25-4a8a-943e-918ca8214da8.png`, сохранён как [исходник](sources/hud_close.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. One pale stone diagonal X, two evenly thick crossing bars, slanted plus-shaped cut stone ends, shallow strong bevels, exact easy-to-read silhouette of the X in the approved reference popup corner. Light warm sandstone for a dark holder. Isolate from the round holder behind it. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_scroll

Свиток. Приложена [вырезка](references/hud_scroll.png) из [бейзлайна](../../../docs/ui/baseline/kit/controls.webp), (78, 618)–(162, 700).

Отобран ответ `exec-1938771a-3b24-4fdc-b43c-349cdfefd544.png`, сохранён как [исходник](sources/hud_scroll.png).

```text
Draw one genuine transparent alpha PNG cutout icon for Soulmarked. One plain light-warm parchment scroll, open parchment held by TWO LARGE thick horizontal rollers, faithfully matching the approved scroll crop's material, 3D cream planes and precise unrolled scroll silhouette. Use a lower roll that is as thick as the upper roll; each roll is at least 20% of total icon height, 6 full pixels thick when the sprite is displayed at 32 pixels. Both rolls stick out to the left and the right, so the short thick rounded ends can be seen clearly at HUD scale. Slightly tilted as in the approved reference with visible big curled rolled edges and broad unlettered parchment. Freshly clear silhouette and high lightness. No wax seal, spark, writing, outside medallion, numbers, shadow, background or caption. Square alpha canvas, centered full sprite.
```

## hud_shell

Панцирь. Приложена [вырезка](references/hud_shell.png) из [бейзлайна](../../../docs/ui/baseline/screens/daily-boss.webp), (58, 322)–(134, 404).
Иконка брони задаёт контур. Три сегмента панциря заданы в ките.
Отобран ответ `exec-3feb9bbe-d77b-4913-bf7f-3fce347e26dc.png`, сохранён как [исходник](sources/hud_shell.png).

```text
Draw one isolated original Soulmarked shell-armor HUD glyph on genuine transparent PNG alpha. Use the overall heraldic heater-shield outline from the attached approved backplate-free armor shield in the Daily Boss screen, and the attached light muted tan-bone tones and warm highlights. The ACTUAL shell pieces are THREE hefty separate, huge, strongly convex sandstone scutes arranged to form a shield as a group: upper left pale scute, upper right pale scute, a large pointed bottom scute. The top two together form the two shoulders. Leave WIDE CLEAR GAPS OF TRANSPARENT SPACE between these three pieces, forming a simple recognizable T or Y through the whole icon, approximately a 5 pixel wide gap at 32px display size. Each piece has strong carved broad light planes. No separate outline or bezel so the negative gaps remain transparent to the exterior. All three scutes are present, clean and distinct from each other, no chips in the gaps. Very subtly weathered matte old stone, frontal and centered. No caption, symbols, basing plate, shadow or visible background.
```

## hud_lock

Замок. Приложена [вырезка](references/hud_lock.png) из [бейзлайна](../../../docs/ui/baseline/kit/controls.webp), (892, 632)–(940, 690).

Отобран ответ `exec-846a8e4a-192e-4ee3-af2a-e40fe4429d56.png`, сохранён как [исходник](sources/hud_lock.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. One simple closed pale warm sandstone padlock front-on, a thick U-shaped shackle with fully open dark gap and a solid squat body with one distinct large dark keyhole, as in the attached approved crop. Omit the scroll and button behind it. Thick bright shackle and blocky body; no thin filament. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_new

Ромб новизны. Приложена [вырезка](references/hud_new.png) из [бейзлайна](../../../docs/ui/baseline/screens/battle-path.webp), (952, 508)–(1004, 558).

Отобран ответ `exec-343ce08a-8d11-49dd-b778-0a9b73e220c3.png`, сохранён как [исходник](sources/hud_new.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. Exactly one small distinct glowing amber diamond status marker with a broad bright warm ivory diamond center and a thick golden beveled contour matching the crop. Keep the glow within the shape and the pure diamond outline clear. Omit the outer stone button and scroll. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_counter

Кружок-счётчик. Приложена [вырезка](references/hud_counter.png) из [бейзлайна](../../../docs/ui/baseline/kit/controls.webp), (764, 590)–(814, 642).

Отобран ответ `exec-2aef7fdb-92a5-48c5-bdea-52014615577c.png`, сохранён как [исходник](sources/hud_counter.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. One round red-rust enamel and stone notification token, cream numeral “3” at its center, like the attached sprite crop. Thick bright burnt orange bevel, deep brick-rust broad face for contrast with the numeral and against charcoal, extra-bold simple blocky cream digit. No slate plate or scroll behind it. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_counter_blank

28.11.2026, встроенный Codex ImageGen (`image_gen.imagegen`). Цель правки — [жетон с цифрой](../../../game/assets/ui/icons/hud_counter_2x.png). Эталон материала — [вырезка](references/hud_counter.png) из [листа управления](../../../docs/ui/baseline/kit/controls.webp).

Исходник `exec-cb253d76-7b49-4d07-af8a-23ff59c308b5.png` сохранён как [hud_counter_blank.png](sources/hud_counter_blank.png). Для игры кадрирован и уменьшен до 128×128 px.

```text
Precise object edit, production HUD sprite for Soulmarked. First image is the edit target, the approved rust-red circular enamel token; second image is the approved baseline crop for style. Remove the cream numeral completely from the first image and continue the dark brick-rust matte enamel in its place. Keep the same circular silhouette, orange weathered carved edge, thickness, upper-left lighting, warm palette and front-facing composition. The center must be empty and dark enough that warm ivory UI numerals over the central two-thirds will have a WCAG contrast ratio of at least 4.5:1. No letters, numbers, shapes or highlights in the center. True transparent alpha outside the token, with clean margins and no background or cast shadow.
```

## hud_loading

Кольцо загрузки. Приложена [вырезка](references/hud_loading.png) из [бейзлайна](../../../docs/ui/baseline/kit/controls.webp), (906, 182)–(960, 234).

Отобран ответ `exec-9dbbedce-b444-4092-96db-52be6cea0bd5.png`, сохранён как [исходник](sources/hud_loading.png).

```text
Generate a single production HUD icon for the original Soulmarked game from the attached approved baseline crop. One open pale warm sandstone loading ring, about three quarters of a circle, styled like the reference. Both ends broad and blunt, one end visibly wider than the other. Even the narrow end is at least 17% of outside diameter. Empty transparent center and fully transparent gap. Omit the dark control and surrounding caption from the crop. Restrained hand-painted matte materials with large carved planes and upper-left light. Important recognizable forms and internal marks must be very bold, at least 16 percent of the icon extent in their narrow dimension for legibility at 32 px. Make the main faces bright enough for at least 3:1 contrast against dark slate #142329, with shadows limited to recesses. Center one entire icon on a square PNG with genuine transparent alpha and clean margins. No extra objects, no background, cast shadow, watermark or added labels.
```

## hud_warning

Предупреждение. Приложена [вырезка](references/hud_warning.png) из [бейзлайна](../../../docs/ui/baseline/kit/controls.webp), (96, 464)–(154, 512).

Отобран ответ `exec-a4550876-9ba0-4f6e-98c7-7e46b557bbe6.png`, сохранён как [исходник](sources/hud_warning.png).

```text
Paint a single native HUD sprite for original Soulmarked using the attached approved baseline crop as reference. A vivid recognizable single warning triangle as in the approved crop, bright burnt orange matte stone with broad beveled facets and a single very broad DARK exclamation mark. A FAT block-shaped charcoal shaft and a large circular dot, both with width 18-20% of triangle width all along their tips and base, separated by a visible gap. A stylized symbol centered face on, bold big mark, maintain high lightness contrast against both dark slate and the orange triangle. No surrounding button, no letters. Hand-painted matte stone or parchment with simple, large planes, broad bevels and light from the upper left. Legible at 32 pixels when composited over #142329 slate. One entire centered square transparent PNG with clean empty margins and genuine alpha. No border, cast shadow, watermark, ground or added captions.
```

## Знаки плашки этапа

Сгенерированы 28.11.2026 встроенным Codex ImageGen (`image_gen.imagegen`). Инструмент не сообщает версию модели. Свой ресурс Soulmarked.

Приложены вырезки `stage_plate/row_controls` и `stage_plate/row_indicators` из [карты областей](../../../docs/ui/baseline/regions.json).

| Знак | Силуэт | Эталон | PNG в `game/assets/ui/icons/` |
|---|---|---|---|
| Ход | Правый треугольник | [controls, ряд 8](references/stage-controls-row-8.png) | `hud_stage_play_1x.png`, `hud_stage_play_2x.png` |
| Пауза | Две вертикальные полосы | [controls, ряд 8](references/stage-controls-row-8.png) | `hud_stage_pause_1x.png`, `hud_stage_pause_2x.png` |
| Заполненная насечка | Одна вертикальная вставка | [indicators, ряд 4](references/stage-indicators-row-4.png), [материал с экрана боя](references/stage-battle-material.png) | `hud_stage_tick_1x.png`, `hud_stage_tick_2x.png` |
| Зарубка стены | Косая прорезь с медной кромкой | [indicators, ряд 4](references/stage-indicators-row-4.png) | `hud_stage_wall_1x.png`, `hud_stage_wall_2x.png` |

Формат набора — RGBA PNG 64×64 и 128×128. Исходники сохранены побайтно. Игровые PNG получены кадрированием по видимой альфе от 16/255 и вписыванием с сохранением пропорций в 62×62 и 124×124 px на прозрачном холсте. Координаты кадрирования и SHA-256 записаны в [журнале происхождения](provenance.json).

### hud_stage_play

Ход. К запросу приложен [controls, ряд 8](references/stage-controls-row-8.png). Ответ `exec-09c4e4c8-d1d8-4a3f-ab17-4bd8fecb01a4.png` сохранён как [исходник](sources/hud_stage_play.png).

```text
Use the attached approved Soulmarked controls sheet row 8 as the visual reference. Draw one isolated game HUD sprite: the solid right-pointing forward/play triangle immediately to the right of 124 on the LEFT slate button. Faithfully match its silhouette: flat vertical left edge, straight upper and lower diagonals meeting at a single right point, about 26 units wide by 31 high, viewed straight on. Match its matte warm pale ivory sandstone, softly worn straight edges, shallow beveled facets with upper-left light and a muted ochre shade at the lower edge. Keep the large pale front face bright and quiet as in the row. Repaint at high resolution for a 32 px game icon, centered with all edges visible. Square PNG with genuine transparent alpha. Isolate the triangle alone; omit the button, numerals, captions, border, shadows outside the shape, texture noise and extra symbols.
```

### hud_stage_pause

Пауза. К запросу приложен [controls, ряд 8](references/stage-controls-row-8.png). Ответ `exec-c468d954-e853-49a1-8cf5-1fc5cfa9f967.png` сохранён как [исходник](sources/hud_stage_pause.png).

```text
Use the attached approved Soulmarked controls sheet row 8 as the visual reference. Draw one isolated game HUD sprite: the PAUSE symbol immediately to the right of 124 on the RIGHT slate button. Exactly two upright sandstone rectangular bars, identical in height and width, flush along both top and bottom, with a clearly transparent vertical gap. Match the reference proportions of about 11 units per bar, 8 units for the gap, and 36 units tall. Straight edges and square ends, very shallow bevel with discreet warm ochre shading at the bottom and upper-left light, flat matte warm pale ivory sandstone faces. Front orthographic view, no perspective block depth. Keep both bars bright and simple for a 32 px game icon. Square PNG with genuine transparent alpha, centered, all edges visible. Isolate the two bars alone; omit the button, numerals, captions, border, shadows outside the shape and extra symbols.
```

### hud_stage_tick

Заполненная насечка. К запросу приложен [indicators, ряд 4](references/stage-indicators-row-4.png) и [материал с экрана боя](references/stage-battle-material.png). Ответ `exec-5a05adb4-d01c-4c13-8400-b8939bb79c0c.png` сохранён как [исходник](sources/hud_stage_tick.png).

```text
Create one isolated filled stage progress notch sprite for the original Soulmarked game. Image 1 is the approved indicators sheet row 4: take the form of ONE of the small straight upright slots cut across the horizontal track between 124 and the skull in its second example. Draw the solid fitted inlay that would fill that slot, a short thick upright rectangle with crisp squared ends and tiny worn bevels, about 8 units wide by 19 high, no horizontal arms or bar. The second reference is the approved battle screen stage plate: use the light, warm matte weathered limestone of the two completed inlays at bottom left for material and illumination only. The sprite is vertical like the slot in Image 1. Its front face is solid warm ivory buff stone, slightly darker than the 124 digits, with a broad unbroken face and a very narrow shadow plane, lit from upper left. Frontal view without perspective and readable at 32 px. One square PNG with true transparent alpha, entire single clean inlay centered, no outer shadow, no glowing edge, no surrounding track, text, numerals, button or additional forms.
```

### hud_stage_wall

Зарубка стены. К запросу приложен [indicators, ряд 4](references/stage-indicators-row-4.png). Ответ `exec-d61c49e9-5bd2-48df-8576-c828713e527c.png` сохранён как [исходник](sources/hud_stage_wall.png).

```text
Use the attached approved Soulmarked indicators sheet row 4 as sole visual reference. Create a single transparent game icon of the diagonal copper-stone cut in the rightmost sample, Стена прошлого пути. Draw one steep, nearly vertical slash, climbing toward the right, with two pointed upper tips and a narrow lower tip, angular chisel facets and no branches. Keep the slightly uneven chipped shoulders where the reference slit meets the track, but omit the track and surrounding plate. Reproduce the broad dark brown diagonal groove between two continuous distinct matte copper-sandstone banks that are bright on both sides, like the enlarged ref. A chunky gouge carved through a strip of stone, with broad surface faces, not two thin drawn lines. Plan for a 32-pixel sprite: across its middle the left light copper face is about 4 pixels wide, the deep brown groove about 3 pixels wide, the right light copper face about 4 pixels wide. All follow the same diagonal, held that broad for the central half of the length, then taper to the tips. Warm pale amber-copper faces (#D7A274) with limited shadows, deep brown core, chipped stone texture, no metallic gloss. Plane-on view, no exterior cast shadow, particles, letters or other objects. Invisible background with real transparent alpha. Center the whole isolated cut in the square.
```

### Вырезки ряда 4

Череп, бронзовая рамка и резные насечки взяты из утверждённого листа [«Индикаторы»](../../../docs/ui/baseline/kit/indicators.webp). Модель ImageGen, дата 27.11.2026. [Запрос к исходному листу](../../../docs/ui/baseline/prompts/kit-indicators.prompt.md)

Череп и дорожка выделены масками по контуру. Рамка собрана из двух краёв и полосы между числом и черепом для 9-slice. Координаты вырезок записаны в [provenance.json](provenance.json).
