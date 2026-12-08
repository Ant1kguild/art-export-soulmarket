# Значки S02, второй заход: пыль ранга, источники кристаллов, нейтральная стихия, календарь входа, знак ранга

Модель — Codex ImageGen (image_gen.imagegen), 30.11.2026, через Codex CLI 0.171 (`codex exec … -i <эталон>`). Версию модели инструмент не сообщает. Лицензия — свой ресурс.

Шесть значков по запросам ведущего S02 (30.11.2026). Эталоны в папках заданий: `ref_currency.png` — `currency_gold/souls/crystals/abyss_shards/market_coins` на сланце #142329; `ref_sources_hud.png` — `hud_calendar`, `hud_quests`, `hud_beginner_quests`, `hud_modes`; `ref_currency_sources_screen.png` — [currency_sources.webp](../../../docs/ui/baseline/screens/S02/currency_sources.webp); `ref_elements.png` — `element_fire`, `element_ice`, прежний `element_neutral`; `ref_hero_card_header.png` — верх [hero_card.webp](../../../docs/ui/baseline/screens/S02/hero_card.webp) (0, 40, 390, 330) ×2; для календаря — `ref_icon_family_last_is_old_calendar.png` (`hud_quests`, `hud_beginner_quests`, `source_events`, `currency_gold` и прежний `hud_calendar`) и `ref_medallion.png` (`ui/materials/medallion_2x.png`), фон боя — [battle-path.webp](../../../docs/ui/baseline/screens/battle-path.webp); для нейтральной стихии (второй вариант) — `ref_elements_last_is_weak.png` (`element_fire`, `element_ice`, серый диск); для знака ранга — `ref_gold_kit.png` (`currency_gold`, `tab_squad`, `tab_relics`, `squad_ability_star`, `squad_ranks`) и весь [hero_card.webp](../../../docs/ui/baseline/screens/S02/hero_card.webp).

## Значки

| Файл | Что | Где нужен |
|---|---|---|
| `currency_rank_dust_{1x,2x}` | Пыль ранга (GDD 03 Р4, Р10): горка бледной жемчужной пыли в костяной чаше с бронзовым ободком | Ряд валют, награды заданий в окне источников (сейчас там только SVG-заготовка `currency_rank_dust.svg`) |
| `source_events_{1x,2x}` | Источник «События»: красное знамя с костяным солнцем на перекладине | Окно «Кристаллы: где взять», строка «События» (сейчас значок «Режимов») |
| `source_purchase_{1x,2x}` | Источник «Покупка / предложение»: кожаный кошель с монетами и сургучной печатью | То же окно, строка покупки (сейчас знак «нового») |
| `element_neutral_{1x,2x}` | Стихия «Нейтральная»: яркие бело-золотые весы равновесия (стойка с ромбом, коромысло, две чаши) | `game/ui/kit/element_badge`, портреты героев. Заменяет прежнее пустое каменное кольцо из `ui-icons-core`; промежуточный вариант этого же захода (серый диск равновесия, sha256 2x `"+open('/private/tmp/claude-501/t7/art-jobs/neutral2/prev.sha').read().strip()+"`) отклонён ведущим: при 14–24 px на портретах читался слабее огня и льда. Его исходник остаётся в истории Git |
| `hud_calendar_{1x,2x}` | Календарь входа: отрывные пергаментные листы, кожаная планка с двумя бронзовыми кольцами, сетка 3×3 и красная отметка дня | Медальон календаря в бою (`battle.tscn`) и строка «Каждый день» окна источников. Заменяет прежнюю каменную плитку с тремя прорезями из `ui-icons-hud` (при 24 px читалась как «III», пауза, колонны); прежний исходник остался в `ui-icons-hud/sources/hud_calendar.png`. Холст и поле как у прежнего: 64/128 px, 1/2 px от края |
| `rank_badge_{1x,2x}` | Золотой знак ранга: три кованых шеврона и лавровые ветви с красным камнем, золото монеты кита | Строка «Ранг» карточки героя, слева |

Размеры и поля как у соседей по ряду: 64/128 px, предмет до 4 px от края на 2x.

## Обработка

Нарезка — `python3 assets/images/ui-ability-icons/slice_icons.py` (общий скрипт S02): альфа ≤ 8 обнуляется (дымка фона), предмет обрезается по альфе > 24 и вписывается в 60/120 px на холсте 64/128 с полем 2/4 px, как у `currency_*` и `element_*`, уменьшение LANCZOS. Рисунок не дорисовывается и не перекрашивается.

## Задание Codex · sources_icons

Текст задания, переданный `codex exec` (в папке задания лежали перечисленные эталоны):

```text
Задание: сгенерируй ТРИ изображения встроенным инструментом генерации изображений (image_gen) и сохрани их как out/currency_rank_dust.png, out/source_events.png, out/source_purchase.png в этой папке, затем запиши в out/prompt.md точные тексты всех запросов. Код для рисования не пиши, PIL/SVG для рисования не используй — только генератор. Если генератор сохранил файлы в другую папку, скопируй их в out/. Второй и третий рисуй, передавая генератору первый готовый значок как эталон манеры, чтобы все три были одной семьёй.

Эталоны оригинальной мобильной игры Soulmarked: ref_currency.png — существующие значки валют (слева направо: золото, души, кристаллы, осколки Бездны, торговые монеты); ref_sources_hud.png — значки источников наград (календарь входа, задания, задания новичка, режимы); ref_currency_sources_screen.png — окно «Кристаллы: где взять», где значки стоят слева в строках источников. Манера: живописные резные предметы с крупными гранями, свет сверху слева, тёплая светлая кость и камень, одна цветовая нота, толстые простые объёмы.

Каждое изображение — квадрат 1024×1024 на НАСТОЯЩЕМ ПРОЗРАЧНОМ фоне (альфа), один предмет фронтально, ~90% кадра, целиком, по центру. Читается при 24–32 px на тёмном сланце #142329. Без текста, цифр, подложки, рамки, круга-медальона, сияния за силуэтом, отдельных частиц и внешней тени.

1) currency_rank_dust.png — валюта «Пыль ранга» (идёт на повышение ранга героев низших ступеней), в ряд к значкам валют эталона и того же размера на холсте. Невысокая плотная горка мерцающей пыли бледного серебристо-жемчужного цвета #D8D4E2 с тёплыми золотистыми искрами в гранях, лежащая в маленькой круглой чаше из светлой кости с бронзовым ободком. Пыль — сплошная масса с крупными живописными гранями-крупинками, сверху 3–4 чуть более крупных блестящих зерна. Силуэт компактный, шире, чем выше, не похож на кристаллы, души и осколки.

2) source_events.png — источник «События» (временные события, например «Тропа пепла»). Праздничное знамя: короткая горизонтальная перекладина из тёмного дерева с бронзовыми навершиями, на ней висит полотнище тёмно-красной ткани #8E2A22 с раздвоенным ласточкиным хвостом внизу, в центре полотнища — нашитая эмблема из светлой кости: восьмилучевое солнце-звезда. По бокам перекладины два коротких свисающих шнура с кистями. Не похоже на значок «Режимы» (стопка плит).

3) source_purchase.png — источник «Покупка / предложение». Пузатый кожаный кошель с монетами тёплой коричневой кожи, горловина стянута шнуром, из горловины виднеются две золотые монеты с квадратным отверстием как на эталоне золота (#E0A53A), на шнуре висит круглая печать-ярлык из тёмно-красного сургуча с оттиском. Не путать с золотом валют: кошель главный, монет мало.
```

Запрос к генератору, записанный Codex (`out/prompt.md`):

### Запросы к image_gen

#### currency_rank_dust.png

`transparent_background: true`

Эталоны в порядке передачи — `ref_currency.png`, `ref_sources_hud.png`, `ref_currency_sources_screen.png`.

```text
Create one original painted inventory icon for the mobile fantasy game Soulmarked: Rank Dust, a currency for promoting lower-tier heroes. The three supplied images are visual references: ref_currency.png for the finish and scale of existing currency icons, ref_sources_hud.png for carved materials and broad forms, and ref_currency_sources_screen.png for the dark HUD and small display size. Produce only the new icon as a square 1024 × 1024 PNG with a genuinely transparent alpha background. The slate color #142329 is the intended display surface and must not appear as a background in the PNG.

Depict a small round pale bone bowl with a warm bronze rim, holding a low, dense mound of shimmering pale silver-pearl dust (#D8D4E2). The mound is one connected mass with a few broad hand-painted facets and warm golden glints within those facets. Show three or four slightly larger shiny grains seated on the mound, still connected to the silhouette. Make the mound read as dust, with a low rounded profile and chunky granular planes, rather than sharp crystals, shards, or an orb. Use a straight-on view with just enough elevation to see the bowl’s opening. The bowl and mound read as one compact object, wider than tall, centered and fully visible. The widest extent fills roughly 90% of the square with about 5% clear margin on both sides. Match the visual weight of the currency icons in the supplied strip.

Use the reference art’s hand-painted carved forms, broad planar cuts, warm ivory and bronze, and directional light from the upper left. Keep the detail grouping and silhouette readable at 24–32 px. No text, letters, digits, pedestal, tile, border, outer medallion, glow outside the object, loose particles, ground shadow, or checkerboard pattern. Keep all pixels outside the icon transparent.
```

#### source_events.png

`transparent_background: true`

Эталоны в порядке передачи — `out/currency_rank_dust.png`, `ref_sources_hud.png`, `ref_currency_sources_screen.png`.

```text
Create one original painted mobile RPG HUD icon for Soulmarked, representing limited-time Events such as the Trail of Ash. The first supplied image, currency_rank_dust.png, is the primary style reference. Match its hand-painted broad angular planes, soft paint texture, warm pale carved materials, chunky volumes, and light from the upper left. The second image, ref_sources_hud.png, shows the visual weight of the companion source icons. The third, ref_currency_sources_screen.png, shows the small display context. The new subject is a festive hanging banner.

Show a short horizontal crossbar of dark wood with chunky bronze finials. Hang a single broad panel of deep red cloth (#8E2A22) from it. Give the lower edge a deep central V notch forming two clear swallowtail points. In the center, sew a single large warm ivory appliqué in the shape of an eight-rayed sun-star, with exactly eight clearly separated rays and no surrounding ring. Hang one short cord with a simple stout tassel from each side of the crossbar. Keep the two tassels visually attached to the assembly. Give the cloth a few large painted folds and maintain a simple, compact silhouette. The banner is straight-on, with one dominant red color note and warm bone and bronze accents.

Square 1024 × 1024 PNG with actual alpha transparency. One icon, centered, fully visible, filling roughly 90% of the square at its widest or tallest extent. Keep the swallowtail and ivory emblem readable at 24–32 px against the intended dark slate HUD (#142329). All pixels outside the icon must be transparent. No text, letters, digits, pedestal, tile, border, outer medallion, glow outside the object, loose particles, ground shadow, or checkerboard pattern.
```

#### source_purchase.png

`transparent_background: true`

Эталоны в порядке передачи — `out/currency_rank_dust.png`, `ref_currency.png`, `ref_sources_hud.png`, `ref_currency_sources_screen.png`.

```text
Create one original painted mobile RPG HUD icon for Soulmarked, representing Purchase / Offer. The first supplied image, currency_rank_dust.png, is the primary style reference. Match its hand-painted broad angular planes, soft paint texture, warm highlights, chunky volumes, and light from the upper left. The second image, ref_currency.png, supplies the specific design of the gold currency coin, the first icon on that strip. The third, ref_sources_hud.png, shows companion source icon scale and materials. The fourth, ref_currency_sources_screen.png, shows the dark, small-size HUD context.

Depict a single rotund warm-brown leather purse with a broad, softly squared base, a gathered neck cinched tightly with a short cord, and a few large painted leather folds. At the top, exactly two partly overlapping golden coins (#E0A53A) peek out of the opening. Each coin is round with a visible square hole, like the gold coin in the supplied strip. Keep the exposed coins small and clearly secondary to the leather purse. Hang one dark red round wax seal tag on the drawstring, resting against the front of the purse, with a simple pressed abstract mark in the wax. Keep the seal and coins integrated into the compact silhouette. Show the purse frontally, with just enough view into the mouth to explain the two coins.

Square 1024 × 1024 PNG with actual alpha transparency. One icon, centered, fully visible, filling roughly 90% of the square at its widest or tallest extent. Keep the distinct leather purse silhouette, two modest golden accents, and red seal readable at 24–32 px against the intended dark slate HUD (#142329). All pixels outside the icon must be transparent. No text, letters, digits, scattered coins, pedestal, tile, border, outer medallion, glow outside the object, loose particles, ground shadow, or checkerboard pattern.
```

Ответы генератора: `exec-5ae83bb2-d99b-4615-b23f-f8ef6c061bcc.png`, `exec-664ac71d-42bb-4823-8ea1-ebbe4c24c195.png`, `exec-d623f0ad-4558-40c0-ad3a-d03d019388e6.png`.

## Задание Codex · neutral2

Текст задания, переданный `codex exec` (в папке задания лежали перечисленные эталоны):

```text
Задание: сгенерируй ОДНО изображение встроенным инструментом генерации изображений (image_gen) и сохрани как out/element_neutral.png в этой папке, затем запиши в out/prompt.md точный текст запроса. Код для рисования не пиши — только генератор. Если генератор сохранил файл в другую папку, скопируй его в out/.

Эталоны оригинальной мобильной игры Soulmarked: ref_elements_last_is_weak.png — значки стихий героев: Огонь (яркое оранжевое пламя), Лёд (яркая голубая снежинка) и последний — текущий значок Нейтральной стихии (серый каменный диск). Серый диск на портретах при 14–24 px читается слабо и теряется рядом с огнём и льдом — его заменяем. ref_hero_card_header.png — карточка героя, где стихия подписана «Нейтральная».

Нарисуй новый значок стихии «Нейтральная» — ОДИН яркий ясный символ равновесия той же силы, что пламя и снежинка: без рамки и подложки, такого же размера в кадре, массивности и живописных граней, свет сверху слева. Символ: весы равновесия из светлого бело-золотого металла — толстая вертикальная стойка с ромбом-навершием, широкое горизонтальное коромысло, на концах коромысла на коротких толстых подвесах две крупные округлые чаши, обе на одном уровне. Цвет яркий и светлый: бледное золото и слоновая кость #F4E3A6…#FFF4D6 на светах, тёплое золото #D9A84A в тенях, тонкая тёмная кромка по силуэту для отделения от тёмного фона. Никакого серого камня. Силуэт крупный и простой, читается при 14–24 px как весы так же уверенно, как пламя и снежинка. Квадрат 1024×1024 на НАСТОЯЩЕМ ПРОЗРАЧНОМ фоне (альфа), символ ~92% кадра по большей стороне, целиком, по центру. Без текста, рамки, круга, медальона, сияния за силуэтом, частиц и внешней тени.
```

Запрос к генератору, записанный Codex (`out/prompt.md`):

Эталоны оригинальной мобильной игры Soulmarked: ref_elements_last_is_weak.png — значки стихий героев: Огонь (яркое оранжевое пламя), Лёд (яркая голубая снежинка) и последний — текущий значок Нейтральной стихии (серый каменный диск). Серый диск на портретах при 14–24 px читается слабо и теряется рядом с огнём и льдом — его заменяем. ref_hero_card_header.png — карточка героя, где стихия подписана «Нейтральная».

Нарисуй новый значок стихии «Нейтральная» — ОДИН яркий ясный символ равновесия той же силы, что пламя и снежинка: без рамки и подложки, такого же размера в кадре, массивности и живописных граней, свет сверху слева. Символ: весы равновесия из светлого бело-золотого металла — толстая вертикальная стойка с ромбом-навершием, широкое горизонтальное коромысло, на концах коромысла на коротких толстых подвесах две крупные округлые чаши, обе на одном уровне. Цвет яркий и светлый: бледное золото и слоновая кость #F4E3A6…#FFF4D6 на светах, тёплое золото #D9A84A в тенях, тонкая тёмная кромка по силуэту для отделения от тёмного фона. Никакого серого камня. Силуэт крупный и простой, читается при 14–24 px как весы так же уверенно, как пламя и снежинка. Квадрат 1024×1024 на НАСТОЯЩЕМ ПРОЗРАЧНОМ фоне (альфа), символ ~92% кадра по большей стороне, целиком, по центру. Без текста, рамки, круга, медальона, сияния за силуэтом, частиц и внешней тени.

Ответы генератора: `exec-0c5f713b-0d2f-400b-9e40-06c4ff47ccd4.png`.

## Задание Codex · hud_calendar

Текст задания, переданный `codex exec` (в папке задания лежали перечисленные эталоны):

```text
Задание: сгенерируй ОДНО изображение встроенным инструментом генерации изображений (image_gen) и сохрани как out/hud_calendar.png в этой папке, затем запиши в out/prompt.md точный текст запроса. Код для рисования не пиши, PIL/SVG для рисования не используй — только генератор. Если генератор сохранил файл в другую папку, скопируй его в out/.

Эталоны оригинальной мобильной игры Soulmarked: ref_icon_family_last_is_old_calendar.png — семья значков HUD (свиток заданий, свиток новичка, знамя событий, монета) и ПОСЛЕДНИЙ — прежний значок календаря входа: каменная плитка с тремя прорезями. При 24 px он читается как «III», пауза или колонны — это ошибка, его заменяем. ref_medallion.png — круглый каменный медальон кнопки боя, внутри которого значок тоже будет стоять.

Нарисуй новый значок «Календарь входа» в манере семьи: живописный резной предмет из тёплой светлой кости и пергамента #EEE5C9 с бронзой, крупные грани, свет сверху слева, толстые простые объёмы. Предмет: настенный отрывной календарь анфас, почти квадратный (ширина чуть больше высоты): стопка из 2–3 толстых пергаментных листов с видимыми нижними краями, сверху тёмная кожаная планка-переплёт с ДВУМЯ крупными бронзовыми кольцами-пружинами, продетыми сквозь неё. На верхнем листе — простая сетка из 3 рядов по 3 крупных квадратных клеток, нарисованных тёмными тиснёными линиями (без цифр и букв), одна клетка справа в середине обведена толстым красным кольцом-отметкой #B0322A, как отмеченный день. Сетка и красная отметка должны ясно читаться при 24 px и не сливаться в полосы: клеток мало, линии толстые. Квадрат 1024×1024 на НАСТОЯЩЕМ ПРОЗРАЧНОМ фоне (альфа), предмет ~94% кадра по большей стороне, целиком, по центру. Без цифр, букв, текста, подложки, каменной плитки за календарём, рамки, медальона, сияния, частиц и внешней тени.
```

Codex передал генератору этот текст дословно (`out/prompt.md` совпадает с заданием).

Ответы генератора: `exec-970287f3-dd83-40db-962b-44510058f89e.png`.

## Задание Codex · rank_badge

Текст задания, переданный `codex exec` (в папке задания лежали перечисленные эталоны):

```text
Задание: сгенерируй ОДНО изображение встроенным инструментом генерации изображений (image_gen) и сохрани как out/rank_badge.png в этой папке, затем запиши в out/prompt.md точный текст запроса. Код для рисования не пиши — только генератор. Если генератор сохранил файл в другую папку, скопируй его в out/.

Эталоны оригинальной мобильной игры Soulmarked: ref_gold_kit.png — значки кита (золотая монета, вкладки отряда и реликвий, звезда способности, рамка рангов); ref_hero_card.png — карточка героя, строка «Ранг · Обычный (I)» с кнопкой «Повысить» в разделе «Развитие», где значок будет стоять слева.

Нарисуй золотой значок ранга героя в манере золотой монеты кита: тёплое кованое золото #E0A53A с бликами #F6D27A и глубокими охристыми тенями #9A6420, крупные живописные грани, свет сверху слева, толстые простые объёмы. Предмет: геральдический знак ранга анфас — три толстых широких шеврона углом вверх, сложенные стопкой вплотную друг над другом (верхний чуть шире подчёркнут), снизу их обнимают две короткие лавровые ветви из того же золота, сходящиеся под шевронами в маленький круглый узел с одним тёмно-красным камнем. Силуэт компактный, почти квадратный, шевроны — главное и читаются при 20–24 px. Квадрат 1024×1024 на НАСТОЯЩЕМ ПРОЗРАЧНОМ фоне (альфа), предмет ~92% кадра по большей стороне, целиком, по центру. Без цифр, букв, текста, щита-подложки, рамки, медальона, сияния, частиц и внешней тени.
```

Запрос к генератору, записанный Codex (`out/prompt.md`):

Сгенерируй одно изображение: отдельный золотой значок ранга героя для оригинальной мобильной игры Soulmarked.

Первый референс, ref_gold_kit.png, задаёт стиль. Ориентируйся на крайнюю левую золотую монету: тёплое кованое золото #E0A53A, блики #F6D27A, глубокие охристые тени #9A6420, крупные живописные грани, толстые простые объёмы и свет сверху слева. Второй референс, ref_hero_card.png, показывает контекст и масштаб: значок будет слева в строке «Ранг · Обычный (I)» рядом с кнопкой «Повысить» в разделе «Развитие». В кадре должен быть только новый значок.

Геральдический знак строго анфас. Ровно три толстых широких шеврона остриём вверх, сложенных стопкой вплотную друг над другом. Верхний шеврон чуть шире двух нижних. Чёткие охристые стыки разделяют три золотые формы, чтобы все шевроны читались при 20–24 пикселях. Снизу шевроны обнимают две короткие лавровые ветви из того же золота. Ветви сходятся под шевронами в маленький круглый узел с одним тёмно-красным камнем. Шевроны доминируют, ветви и камень второстепенны. Компактный, почти квадратный силуэт.

Квадратный PNG 1024×1024 с настоящей прозрачностью альфа. Значок целиком в кадре, по центру, занимает около 92% кадра по большей стороне. Внешний фон и открытые просветы вокруг ветвей полностью прозрачны. Без цифр, букв, текста, щита-подложки, рамки, медальона, сияния, частиц и внешней тени.

Ответы генератора: `exec-d15cf7d0-572b-4687-a198-e873d9b8b5bf.png`.
