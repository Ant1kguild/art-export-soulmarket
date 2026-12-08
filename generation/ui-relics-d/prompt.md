# Реликвии группы Д

Состав группы задаёт [работа 12 спринта S07](../../../docs/sprints/S07-return-relics.md#работы). Имена файлов берутся из [каталога GDD 05 §7.3](../../../docs/gdd/05-return-souls-relics.md).

| № | Реликвия | Идентификатор |
|---|---|---|
| 48 | Око глубин I | `eye_of_depths_1` |
| 49 | Око глубин II | `eye_of_depths_2` |
| 50 | Око глубин III | `eye_of_depths_3` |
| 51 | Око глубин IV | `eye_of_depths_4` |
| 52 | Око глубин V | `eye_of_depths_5` |
| 53 | Путевой камень | `waystone` |
| 54 | Дневник Предела I | `limit_journal_1` |
| 55 | Дневник Предела II | `limit_journal_2` |

Игровые файлы — `game/assets/ui/icons/relic_<id>_1x.png` (64 × 64) и `relic_<id>_2x.png` (128 × 128).

## Лист приёмки

На листе слева стоят амулет и три образца HUD. Справа каждый игровой PNG 1× показан в исходных 64 px и уменьшен до 32 px фильтром Lanczos. В сером виде сохранены полутона, в одноцветном — исходная прозрачность. Минимальный средний контраст к сланцу `#142329` у Путевого камня — 4,39 : 1 при пороге 3 : 1. [Лист сравнения](../../../docs/ui/review/S07/relics-d/comparison.png) · [Метод замера](../../../tools/squad_icon_measure.py)

Ширина отличительных деталей измерена на сетке 32 × 32 по маске с альфа ≥ 128. Номер строки отсчитывается от верхнего края с нуля.

| Реликвия | Деталь силуэта | Строка | Ширина, px |
|---|---|---:|---|
| Око глубин I | Один нижний зубец | 23 | 6 |
| Око глубин II | Два нижних зубца | 22 | 5 и 5 |
| Око глубин III | Один верхний зубец | 7 | 8 |
| Око глубин IV | Два верхних зубца | 7 | 8 и 8 |
| Око глубин V | Три верхних зубца | 7 | 4, 8 и 4 |
| Путевой камень | Скошенная вершина стелы | 5 | 9 |
| Дневник Предела I | Закладка закрытой книги | 27 | 4 |
| Дневник Предела II | Две закладки раскрытой книги | 27 | 4 и 4 |

### Проверки VR-11 · 03.12.2026

На `0b0b8e1d` сверены все восемь пар PNG для позиций 48–55. Размеры составляют 64 × 64 и 128 × 128 px, SHA-256 совпадают у 16 экспортов и восьми исходников. Все экспорты перечислены в лицензии. [Хеши](provenance.json) · [Лицензия](../../licenses/S07-12.md)

До исправления на VR-11 и на базе до первой иконки (`8c1b0010`) с одной и той же отдельной БД упали 13 тестов. Скрипт копирования обнаружил `/tmp/.git` у предка каталога для тестового дампа. Полный stderr двух запусков совпал побайтно. [Полный stderr](../../../docs/verification/S07-12/check-server.stderr.log)

Тесты копирования, восстановления и повторного обезличивания теперь выбирают для дампа временный каталог вне Git. При стандартном `/tmp` команда `make check-server check-content check-game` завершилась с кодом 0. Прошли проверка типов, 1159 тестов Vitest в 35 файлах и проверка контента. Godot 4.7.2 импортировал проект и выполнил 135 тестов без падений. [Протокол проверок](../../../docs/verification/S07-12/checks.log)

## Око глубин I и II

Модель — Codex ImageGen (`image_gen.imagegen`), 03.12.2026. Лицензия — свой ресурс. Свет и материалы сверены с [амулетом реликвий](../ui-icons-squad/sources/relics.png), [образцами HUD](../ui-icons-hud/references/) и [описанием стиля](../../../docs/ui/baseline/prompts/brief-icons.md).

Оба запроса используют `transparent_background: true`. Для второй ступени в генератор передан рисунок первой. Исходники сохранены в WebP без потерь. При экспорте PNG фон с альфой ≤ 8 очищен, предмет обрезан по альфе > 24 и вписан по центру в 60 × 60 или 120 × 120 px с фильтром Lanczos.

### Око глубин I

Нарисуй отдельную игровую реликвию Soulmarked «Око глубин I» для слота инвентаря, квадратный прозрачный PNG. Это древний каменный оберег странника в виде широкого, почти горизонтального миндалевидного глаза с заострёнными левым и правым концами. В массивную светло-костяную оправу вставлен округлый ледяно-голубой камень, глубокий тёмный вертикальный зрачок и один сдержанный верхний блик. Оправа обхватывает его как два крупных резных века. Первая ступень узнаётся по ОДНОМУ широкому и короткому трапециевидному костяному зубцу, выступающему строго из центра нижнего века вниз. У зубца простое широкое основание и скошенный торец, на силуэте он примерно в одну пятую ширины глаза и одну четверть высоты оберега. Остальная кромка гладкая. Амулет целиком, вид спереди с едва видимой толщиной нижней и правой граней. Живописная тёмная фэнтези-гравюра предметов старой дороги: широкие рубленые фаски, мягкая сухая кисть, матовая тёплая кость #EEE5C9, глубокие тени сланца, одна холодная голубая нота. Мягкий золотистый свет сверху слева. Форма и материалы как у значков HUD Soulmarked. На фоне #142329 оберег должен читаться в 32 px по форме и крупным контрастным плоскостям. По центру, занимает около 86% ширины, чистые прозрачные поля со всех сторон. Только предмет, без подложки, цепочки, ушка, букв, цифр, рамки слота, мелкого орнамента, внешней тени и сияния.

### Око глубин II

Сделай ступень II этого же предмета Soulmarked, «Око глубин II». Исходный рисунок — Око глубин I. Измени только метку ступени на самой нижней внешней кромке. Вместо единственного центрального зубца сделай ДВА крупных одинаковых выступающих трапециевидных костяных зубца рядом, один чуть левее и другой чуть правее центра. Между зубцами должен быть широкий открытый снизу просвет до нижнего века: ширина выемки равна ширине каждого зубца и примерно 15% от ширины глаза; каждый зубец выступает вниз на 16% ширины глаза. Это пара заметных и раздельных выступов силуэта, различимых в монохромном значке 32 px. Верх выемки повторяет плавную дугу века. В середине нижнего века больше нет зубца. Сохрани широкий миндалевидный глаз, размеры и углы светлой резной оправы, ледяно-голубой камень, зрачок, блик, свет слева сверху, прежнюю кисть и степень детализации. Камера, пропорции самого глаза, масштаб и положение в кадре остаются теми же. Игровая иконка, предмет полностью виден, прозрачный фон с настоящим альфа-каналом, чистый внешний край, без фона, подложки, рамки, текста, цифр, сияния или падающей тени.

## Око глубин III, IV и V

Модель — `generate_image` (субагент `image-generator`), 03.12.2026. Лицензия — свой ресурс. В генератор передавались эталон `eye_of_depths_2` на ровном белом поле `#FFFFFF` и предыдущая ступень серии. Внешний белый фон `#FFFFFF` вырезан связной компонентой от краёв кадра с расслоением граничной каймы по внутреннему цвету предмета (без светлого ореола на `#142329`), исходники сохранены в `sources/eye_of_depths_{3,4,5}.webp` (WebP без потерь). При экспорте PNG альфа ≤ 8 обнулена, предмет обрезан по альфе > 24 и вписан по центру в 60 × 60 (`_1x.png`, холст 64 × 64) и 120 × 120 px (`_2x.png`, холст 128 × 128) с фильтром Lanczos.

### Око глубин III

```text
A single 2D game inventory relic icon of an ancient carved bone eye talisman, centered in a 1:1 square composition on a completely pure solid flat white (#FFFFFF) background with generous ~10% white margin on all four sides. Edit the first reference image while preserving its exact hand-painted fantasy illustration style, chiseled brushwork, warm carved bone palette (#EEE5C9 cream bone, golden ochre, and umber shadow facets), upper-left warm directional lighting, pointed left and right eye corners, icy-blue faceted gemstone iris, sharp vertical black slit pupil, and single crisp white upper-left specular highlight. Keep the exact same two wide, chunky trapezoidal carved bone teeth protruding downward from the bottom eyelid with the wide open pure white (#FFFFFF) central gap between them. Add ONE bold, wide, chunky trapezoidal carved bone tooth protruding straight upward from the exact center of the upper eyelid (width about 17% of the eye width, height about 16% of the eye width), featuring chiseled bone facets, a flat beveled top edge, and warm golden top-left rim lighting matching the bottom teeth; keep the rest of the upper eyelid smooth and unchanged. Ensure every outer rim of the bone talisman has distinct warm bone, ochre, or umber pigment (no pure white highlights bleeding into the background) so the silhouette is crisp. Pure flat #FFFFFF white background everywhere outside the icon and inside all gaps, with strictly no drop shadow, no cast shadow, no ambient occlusion haze, no glow, no border, and no text.
```

### Око глубин IV

```text
A single 2D game inventory relic icon of an ancient carved bone eye talisman, centered in a 1:1 square composition on a completely pure solid flat white (#FFFFFF) background with generous ~10% white margin on all four sides. Match the exact hand-painted fantasy illustration style, chiseled brushwork, warm carved bone palette (#EEE5C9 cream bone, golden ochre, and umber shadow facets), upper-left warm directional lighting, horizontal almond-shaped eye, pointed left and right eye corners, icy-blue faceted gemstone iris, sharp vertical black slit pupil, and single crisp white upper-left specular highlight from the reference images. Keep the exact same two wide, chunky trapezoidal carved bone teeth protruding downward from the bottom eyelid with the wide open pure white (#FFFFFF) central U-notch between them. On the upper eyelid, instead of the single central tooth in the second reference, sculpt TWO bold, wide, chunky trapezoidal carved bone teeth protruding straight UPWARD—one left of center and one right of center, same height (~15% of eye width tall) and width, vertically mirroring the two bottom teeth—separated by a wide, deep, completely open pure white (#FFFFFF) central U-shaped notch between them (~15% of the eye width wide, reaching cleanly down to the smooth upper eyelid arch) so both top teeth read clearly as two separate protrusions at 32x32 px. Each upper tooth has chiseled warm bone facets, a flat beveled top edge, and golden-cream upper-left rim lighting. Every outer rim of the bone talisman and inside the notches must have distinct warm bone, ochre, or umber pigment against pure flat #FFFFFF white background, with strictly no drop shadow, no cast shadow, no ambient haze, no glow, no border, and no text.
```

### Око глубин V

```text
A single 2D game inventory relic icon of an ancient carved bone eye talisman, centered in a 1:1 square composition on a completely pure solid flat white (#FFFFFF) background with generous ~10% white margin on all four sides. Match the exact hand-painted fantasy illustration style, chiseled brushwork, warm carved bone palette (#EEE5C9 cream bone, golden ochre, and umber shadow facets), upper-left warm directional lighting, horizontal almond-shaped eye, pointed left and right eye corners, icy-blue faceted gemstone iris, sharp vertical black slit pupil, and single crisp white upper-left specular highlight from the reference images. Keep the exact same two wide, chunky trapezoidal carved bone teeth protruding downward from the bottom eyelid with the wide open pure white (#FFFFFF) central U-notch between them. On the upper eyelid, sculpt a crown of THREE bold, chunky trapezoidal carved bone teeth protruding upward: one vertical central tooth matching the center tooth in the second reference (slightly taller, ~17% of eye width tall) flanked symmetrically along the upper eyelid arch by one outer-left upper tooth and one outer-right upper tooth (~14-15% of eye width tall, slightly splayed outward like a crown), separated by TWO wide, deep, completely open pure white (#FFFFFF) U-shaped gaps reaching cleanly all the way down to the smooth upper eyelid arch so all three upper teeth and both open white gaps read distinctly even at 32x32 px. Each upper tooth has chiseled warm bone facets, a flat beveled top edge, and golden-cream upper-left rim lighting. Every outer rim of the bone talisman and inside every notch must have distinct warm bone, ochre, or umber pigment against pure flat #FFFFFF white background, with strictly no drop shadow, no cast shadow, no ambient haze, no glow, no border, and no text.
```

## Путевой камень и Дневники Предела I и II

Модель — Codex ImageGen (`image_gen.imagegen`), 03.12.2026. Лицензия — свой ресурс. Эталоны — [амулет реликвий](../ui-icons-squad/sources/relics.png), [свиток HUD](../ui-icons-hud/references/hud_scroll.png) и [Предел](../ui-icons-hud/references/hud_limit.png). Для первого варианта раскрытого дневника в генератор передан первый вариант закрытого. Затем закладки обоих дневников укрупнены отдельными запросами по исходному рисунку каждого.

У всех трёх запросов включён `transparent_background`. Исходники с альфой сохранены в `sources/` в WebP без потерь. При экспорте PNG значения альфы до 8 включительно обнулены. Предмет обрезан по альфе > 24 и вписан по центру в 60 × 60 или 120 × 120 px с фильтром Lanczos.

### Путевой камень

Нарисуй одиночную игровую реликвию Soulmarked «Путевой камень» (stylized-concept). Квадратная инвентарная иконка с настоящей прозрачностью. Небольшой древний дорожный межевой камень, один цельный приземистый пятигранный менгир с косым сколотым верхом, широким плоским низом и явно различимой затенённой правой боковой гранью. На широкой передней плоскости один крупный знак дороги: широкая светло-костяная каменная инкрустация, которая пересекает лицо камня снизу вверх одним угловатым изгибом к вершине. Ширина светлой дороги около одной пятой ширины камня, одинаково ясная на всей длине, по сторонам от неё широкие свободные поверхности. Внешний камень среднесветлый серо-шалфейный песчаник с тёмными оливково-сланцевыми боками, дорога цвета тёплой кости #EEE5C9. Матовая рисованная фэнтези-миниатюра в духе HUD Soulmarked: резкие крупные плоскости сколов, ясные переходы светотени, очень сдержанная фактура, золотистый свет сверху слева. Камень воспринимается как старый путевой знак, форма асимметричная, массивная, объёмная. Ракурс почти спереди. Сосредоточь рисунок в 3–4 крупных тональных пятнах для читаемости при 32 px на сланце #142329. Весь предмет виден, центр квадратного кадра, примерно 80% высоты, широкое чистое прозрачное поле. Без букв, цифр, пейзажа, земли, мелкой гравировки, рамки слота, падающей тени и внешнего свечения.

### Дневник Предела I

Нарисуй одиночную игровую реликвию Soulmarked «Дневник Предела I» (stylized-concept). Дорожный дневник странника: одна закрытая толстая небольшая книга, портретный формат, в три четверти чуть сверху, корешок слева, спереди виден крупный нижний срез тёплого пергамента. Главный силуэт — простой вертикальный прямоугольник с закруглёнными углами в перспективе, слегка наклонён. На среднесветлой коньячно-охристой коже переплёта — один крупный узнаваемый знак Предела, костяная застёжка в форме грубо огранённого кольца, как рассветное солнце над перевалом. Открытая середина кольца очень широкая, цельное толстое кольцо ловит золотой свет слева сверху, не добавляй вокруг него украшений. Одна широкая короткая закладка глухого кирпичного цвета выступает снизу, около пятой доли ширины обложки. Визуальный язык готовых иконок HUD Soulmarked: живописная фэнтези-миниатюра, светлая кость #EEE5C9, резкие крупные плоскости тёплых светов и теней, сдержанная сухая кисть. Страницы собраны в один толстый светлый блок; минимум линий, только главные формы. Нарисуй предмет хорошо различимым при 32 px на сланце #142329. Весь дневник по центру квадратного кадра с запасом поля с четырёх сторон. Прозрачный PNG, прозрачные поля вокруг самого предмета, без фона, подложки, падающей тени, букв, цифр, уголков из металла, окантовки, россыпи предметов или свечения.

Уточнение после просмотра при 32 px.

Уточни этот исходник «Дневник Предела I» для настоящей игровой иконки 32 px. Сохрани закрытый том в три четверти, охристую кожу, единый светлый блок обреза и кольцо на переплёте. Сделай две точные правки читаемости. (1) ОДНА кирпично-красная лента-закладка ДЛИННАЯ, очень широкая: ОТ НИЖНЕЙ КРОМКИ ОБЛОЖКИ до прямого конца она заметно свисает ЕЩЁ НА ЧЕТВЕРТЬ ВЫСОТЫ КНИГИ в пустое пространство, ширина закладки — целая четверть ширины книги. Книга с выступающим язычком снизу должна читаться в одноцветной заливке. (2) Застёжка — одно массивное костяное кольцо, занимает 65% ширины обложки, широкое как бублик, наружный диаметр вдвое больше внутреннего. Кожу сделай чуть более светлой, цвета старой охры. Остальное сохрани. Кисть с крупными мягкими плоскостями. Оригинальный предмет мира старой дороги, без текста и мелких орнаментов. Впиши ВЕСЬ предмет целиком, включая конец ленты, с полем хотя бы 10% со всех сторон, на квадратном холсте с полностью прозрачным фоном. Без тени под предметом.

### Дневник Предела II

Нарисуй вторую ступень игровой реликвии Soulmarked «Дневник Предела II» (stylized-concept). За образец переплёта, рубленой кисти, материала и тёплого света бери приложенный рисунок «Дневник Предела I». Это тот же толстый дневник странника, но теперь РАСКРЫТЫЙ на середине: широкий ясный двудольный силуэт двух развёрнутых листов с глубокой V-образной выемкой наверху посередине и видимой линией корешка посередине. Ракурс почти спереди-сверху, обрезы снизу видны, общий силуэт шире своей высоты. Согретая охристая кожа из референса выступает по краям как толстая обложка, бумага матовая с оттенками светлой кости и мёда. На левом листе один хорошо различимый знак Предела — широкое кольцо, нанесённое тёмной сепией, отсылка к застёжке оригинала; правый лист чистый. Две широкие короткие закладки кирпичного цвета выступают ниже нижней кромки, из левой и правой половин, с большим открытым просветом между ними. Сведи пергамент и обрезы к нескольким крупным группам граней, избегай тонких рисунков и множества линий. Свет слева сверху, мягкая сухая кисть и золотистые сколы по эталону. Иконка с цельным выразительным силуэтом для 32 px на #142329. Весь объект с чистым прозрачным полем около 10% со всех сторон, квадратный прозрачный холст. Только книга, без букв, цифр, надписей, боковых предметов, сияния, подложки и падающей тени.

Уточнение после просмотра при 32 px.

Уточни этот исходник раскрытого «Дневника Предела II» для игры Soulmarked, сохрани узнаваемый характер кожаного переплёта, свет и рисунок страниц. Надо укрупнить опознавательные детали так, чтобы их силуэт безусловно различался при 32 px. Две отдельные кирпично-красные закладки должны быть длинными и широкими: каждая — шириной 18% полной ширины разворота, и каждая выступает ВНИЗ ОТ КРАЯ НИЖНЕЙ ОБЛОЖКИ на 23% ширины всего разворота. Это два отчётливых плоских языка ткани, заметных в одноцветном силуэте, с пространством между ними. Канавку наверху между двумя страницами углуби до широкой V: сам верх каждой страницы у корешка западает заметно вниз, сзади видна прозрачность. На левом листе оставь тёмно-охристый печатный знак-кольцо с крупным светлым отверстием, увеличь его до ширины почти всей страницы, толщина штриха около четверти диаметра. Краска тёмная и матовая. Правая страница чистая. Сделай очень ясные крупные плоскости тёплого пергамента и свет, идущий с верхнего левого угла, как на резных предметах HUD Soulmarked. Впиши ВЕСЬ предмет с концами обеих лент в квадратный прозрачный холст с небольшими чистыми полями. Только раскрытая книга, без текстов, линий письма, тонкого декора и падающей тени.
