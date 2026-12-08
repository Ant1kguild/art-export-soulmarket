# Реликвии за души · группа А

Названия и порядок взяты из [GDD 05 §7.1](../../../docs/gdd/05-return-souls-relics.md#71-обычные-за-души-29). У [амулета реликвий](../ui-icons-squad/sources/relics.png) заимствованы широкая фаска и направление света. Предметы стоят на прозрачном фоне. Материалы и кромки сверяются с [образцами HUD](../ui-icons-hud/references/) и [заданием на значки](../../../docs/ui/baseline/prompts/brief-icons.md).

## Соответствия эталонам

| № | ID | Силуэт реликвии | Ориентир для рисунка |
|---|---|---|---|
| 1 | `long_wick` | Длинный фитиль. Открытый виток с поднятым тлеющим концом | Светлая скрутка узла на амулете, охристая кромка угля как у `hud_new` |
| 2 | `cracked_idol` | Треснувший идол. Широкая каменная голова со сколотой макушкой, ступенчатый разлом пересекает глаз | Выступы и глубокие глазницы `hud_daily_boss`, светлая каменная грань амулета |
| 3 | `harvest_sickle` | Серп Жатвы. Широкий полумесяц лезвия на короткой рукояти | Угловатый блик на оправе амулета вдоль лезвия |
| 4 | `calling_bell` | Зовущий колокол. Расклёшенный раструб, крупный выступающий язык | Короткая дужка амулета и тёплая охра его оправы |
| 5 | `sovereign_palm` | Ладонь Владыки. Раскрытая кисть с замкнутым кольцом посередине | Кисть `hud_skill_seal`, с просветами между пальцами |
| 6 | `hexer_sting` | Жало колдуна. Короткий загнутый шип с одной крупной обратной зазубриной | Клиновидная фаска `hud_boost` по выпуклой стороне жала |
| 7 | `ihar_hourglass` | Песочные часы Ихара. Две широкие чаши и узкий перехват | Профиль часов навыка `skill_golden_hour`, песок ледяного цвета узла амулета |
| 8 | `mason_knuckles` | Кастет каменщика. Поперечная каменная скоба с зубчатым верхом и проёмами для пальцев | Светлые срезы и массивная перемычка оправы амулета |
| 9 | `barrage_knot` | Узел шквала. Петля с двумя короткими концами, расходящимися по диагонали | Плетение амулета и расходящиеся штрихи `skill_mark_barrage` |
| 10 | `surge_knot` | Узел прилива. Две встречные петли в форме волны | Изгиб и бирюзовый отлив струй `skill_essence_surge` |
| 11 | `weak_spot_knot` | Узел слабого места. Угловатая звезда с отверстием в центре | Костяные острия и просвет `skill_weak_spot` |
| 12 | `golden_hour_knot` | Узел золотого часа. Стоячая восьмёрка с узкой талией | Силуэт двух колб и охра песка `skill_golden_hour` |
| 13 | `coinstrike_knot` | Узел монетного удара. Плоская круглая обвязка с квадратным окном и боковым выступом | Контур монеты с выступом `skill_coinstrike` |
| 14 | `burning_knot` | Узел жара. Венец из петли с тремя восходящими языками | Огненный верх и округлый низ `skill_burning_mark` |

## Генерация

Модель — Codex ImageGen (`image_gen.imagegen`), 03.12.2026. Версия модели в ответе инструмента не указана. Оба рисунка получены отдельными текстовыми запросами с `transparent_background=true`. В `sources/` сохранены исходники WebP без потерь.

### long_wick

Нарисуй один оригинальный игровой предмет Soulmarked — реликвию «Длинный фитиль». Квадратная инвентарная иконка на настоящей прозрачности. Предмет старой дороги: длинный, толщиной с большой палец, пеньковый светильный фитиль, лежащий свободной спиралью в один неполный оборот внизу; один заметно более длинный конец смело поднимается из неё по диагонали вправо вверх и заканчивается коротким тлеющим угольком с охристо-янтарной кромкой. Открытый подковообразный виток имеет широкий сквозной просвет. Другой конец короткий и обрезан. Асимметричная композиция, шнур занимает большую часть квадрата. Рисованный вручную живописный игровой HUD, как костяной восьмигранный амулет Soulmarked со светлым узлом и бронзовыми фасками. Сильные резные плоскости, матовая льняная поверхность цвета тёплой кости #EEE5C9, широкие косые сегменты кручения, единственный цветовой акцент на угольке. Контраст на тёмном сланце #142329. Свет сверху слева. Читаемый силуэт и фактура даже при 32 px, крупные массы вместо мелких волокон. Предмет полностью в кадре с прозрачным полем, без нарисованной подложки, рамки, букв, цифр, пламени свечи, дыма, искр и отбрасываемой тени.

Для игрового варианта исходный рисунок фитиля передан генератору повторно с уточнением.

Перерисуй этот значок «Длинный фитиль» для игры Soulmarked, сохрани живописные тёпло-костяные грани, верхний левый свет, настоящий прозрачный квадратный фон и ясную асимметричную форму одного витка пенькового шнура. В 32 px уголь тлеющего кончика должен читаться как самостоятельное пятно 5×5 пикселей. Сделай длинный поднятый конец КОРОЧЕ И ТОЛЩЕ, изгиб плавнее и массивнее. Верхняя почти пятая часть фитиля (не менее 18% горизонтали силуэта в ширину) — это сам обугленный скрут, повёрнутый к зрителю овальным срезом, чья широкая плоскость целиком тлеет янтарной охрой с угольным нижним краем. Без огня, ореола и искр. Сделай хлопковые скрутки крупнее, примерно пять широких косых граней на восходящем участке. Предмет похож на толстый восковой лампадный фитиль, лежащий свободной спиралью с поднятым из неё концом и большим сквозным просветом. Никаких дополнительных предметов, фона, букв, рамок. Полный предмет по центру, квадратная игровая иконка.

### cracked_idol

Нарисуй один оригинальный игровой предмет Soulmarked — «Треснувший идол». Иконка реликвии для инвентаря на настоящем прозрачном фоне. Маленький приземистый придорожный идол из одного блока выветренного песчаника. Почти фронтально, лишь слегка видна правая боковая плоскость. Широкая голова похожа на угловатую плоскую трапецию, две тяжёлые надбровные плиты с тенью под бровями, один выступающий нос. Под лицом короткое туловище с простым расширенным основанием. Главный признак: ОДИН глубокий широкий сквозной разлом от верхнего края головы по диагонали ступенькой через один глаз и до края плеча. У разлома ясно смещены края и выщерблен крупный зубец в наружном силуэте макушки. Сделай зияние в 1/8 ширины предмета и сдвинь отколотую сторону вниз. Оригинальный вымышленный каменный лик странников, без сходства с культурными памятниками. Рисованный вручную живописный миниатюрный HUD, как семейство Soulmarked: резной костяной амулет с широкими плоскостями и светлыми кромками; ясное лицо каменного босса. Свет сверху слева. Камень светлый костяной #EEE5C9, прохладная серо-сланцевая тень в расколе и на боковой грани. Ясный крупный знак в 32 px на #142329. Минимум деталей: без мелких трещин, орнаментов, одежды и посторонних предметов. Единственная цельная композиция по центру в квадрате, полностью видна с прозрачным полем. Без букв, цифр, медальона, рамки, фона, внешнего свечения и падающей тени.

## Генерация № 3–6

Codex ImageGen (`image_gen.imagegen`), 03.12.2026. Каждый запрос состоит из общего начала и описания предмета. У всех четырёх исходников включена прозрачность.

Нарисуй одиночную прозрачную квадратную иконку реликвии для инвентаря Soulmarked. Стиль уже нарисованных реликвий: миниатюрная живописная предметная иллюстрация, матовый старый материал, ясный резной объём, широкие плоскости цвета тёплой кости #EEE5C9, свет сверху слева. Крупный предмет целиком, равномерное прозрачное поле со всех сторон; композиция хорошо читается при 32 px на сланце #142329. Минимум деталей, никаких букв, узоров, рамок, медальона-подложки, падающих теней или внешнего свечения.

### harvest_sickle

Серп Жатвы. Широкое открытое серповидное лезвие старого жатвенного серпа, крупный вогнутый просвет. Верхняя дуга выступает влево и заканчивается остриём, нижняя пятка справа переходит в короткую толстую деревянную рукоять, наклонённую влево вниз. Серебристо-костяной металл с выраженной светлой фаской вдоль лезвия, одна охристая обмотка рукояти. Виден характерный профиль старого полевого инструмента.

### calling_bell

Первый вариант. Зовущий колокол. Весь предмет показан слегка снизу в три четверти: короткая толстая петля на макушке, купол с узкими плечами, широкий расклёшенный раструб. Из тёмного овального устья заметно выступает один массивный округлый язык на коротком стержне. Старый кованый колокол тёплой светлой бронзы с крупным светлым бликом, один широкий пояс по краю. Чуть наклонён, без трещин и гравировок.

Второй вариант. Зовущий колокол. Строго фронтальный почти ортографический вид чуть сбоку, уровень взгляда на центре купола. Небольшой гранёный старинный бронзовый дорожный колокол с короткой широкой петлёй наверху, узкими плечами и широким расклёшенным плоским снизу устьем. Самое важное в силуэте: из середины нижней горизонтальной кромки колокола ВНИЗ НАРУЖУ далеко свешивается толстый видимый стержень и завершается тяжёлой шаровидной гирькой-языком диаметром около четверти ширины колокола; весь этот шар явно находится НИЖЕ края раструба, на высоте отдельной нижней пятой части значка. Тёплая сатиновая бронза, охристая светлая фаска в верхнем левом свете, чеканная массивная форма. Без орнамента.

Для игрового варианта к запросу второго варианта добавлено уточнение.

Главное требование: очень светлый колокол из вытертой БЛЕДНОЙ ШАМПАНСКОЙ БРОНЗЫ. Основной локальный цвет светлого матового металла — бежево-золотистый #E8CA8C и слоновая кость #F6E5BC, даже теневые плоскости корпуса светлые приглушённо-медовые #BD985D. Большая передняя плоскость освещена целиком. Тёмные участки только внутри петли и в узком срезе раструба. Ярко видна круглая светлая гирька под кромкой. Проём в верхней дужке достаточно широкий. Уверенный массивный силуэт, похожий на приземистый колокол, помещается полностью в квадрат.

### sovereign_palm

Ладонь Владыки. Прямо спереди видна одинокая раскрытая резная ладонь из тёплой кости, короткое усечённое запястье, четыре слегка разведённых пальца разной длины вверх и отставленный большой палец влево. Глубокие прозрачные зазоры между пальцами читаются даже в силуэте. Посреди ладони врезано ОДНО широкое тёмное замкнутое кольцо вокруг светлого центра, большая простая метка. Формы вырублены широкими гранями, древний дорожный талисман. Избегай рисунка складок человеческой кожи.

### hexer_sting

Жало колдуна. Цельный загнутый шип из старой кости с ОДНОЙ крупной обратной зазубриной на внешнем крае: широкое основание вверху слева и остриё направо вниз, короткое мощное зазубренное жало, асимметрично. В силуэте главная вершина и большой отдельный треугольный зубец, разделённые глубоким V-образным вырезом. Плоскость старой слоновой кости с клиновидной фаской на выпуклой стороне и одной холодной серо-лиловой боковой гранью. Без рукояти, лезвия серпа, насекомого или шнура.

## Генерация № 7–10

Модель — `generate_image` (субагент `image-generator`), 03.12.2026. В качестве стилевых вложений переданы `relics.png`, `sovereign_palm.webp`, `harvest_sickle.webp` и значки соответствующих навыков (`skill_golden_hour.png`, `skill_mark_barrage.png`, `skill_essence_surge.png`). Рисунки получены в квадратном формате 1:1 на однородном тёмном обсидианово-сланцевом фоне `#0B1216` (включая сквозные проёмы), после чего внешний фон и внутренние отверстия вырезаны в прозрачную альфу с расслоением краевых пикселей и сохранены в `sources/` как WebP без потерь.

### ihar_hourglass

Single centered 1:1 square RPG inventory relic icon for Soulmarked: "Ihar's Hourglass" (Песочные часы Ихара). Front view, slightly angled to show carved depth, NO side pillars or outer frame so the outer silhouette has two wide rounded bulbs pinching sharply inward to a narrow waist in the center, capped at the top and bottom by thick, heavy faceted carved pale-bone stone slabs (#EEE5C9 lit top-left, #CBB994 midtone, #7E7158 shadow). Inside the thick frosted pale-grey/bone glass bulbs (opaque milky-frost glass body #AFC2CC to #748B99, never dark or see-through black), pale icy soul-blue sand (#CFE7FF highlight, #8FBCE0 midtone, matching the pale blue knot in relics.png) forms a wide cone in the upper bulb, pours in a thick bold stream through the narrow waist (waist at least 22% of object width so it reads solidly at 32 px), and settles as a wide faceted mound in the lower bulb. NO coin inside. Hand-painted matte digital game icon with broad chiseled planes, crisp top-left warm light, zero black outlines, bold chunky shapes readable at 32x32 px (every detail at least 1/8 of icon size). Centered with ~10% clear margin on all four sides on a completely flat, solid, uniform very dark obsidian-slate background (#0B1216) edge-to-edge — NO checkerboard, NO vignette, NO glow, NO cast shadow, NO floor, NO text, NO frame or medallion.

### mason_knuckles

Первый вариант (ракурс три четверти):

Single centered 1:1 square RPG inventory relic icon for Soulmarked: "Mason's Knuckles" (Кастет каменщика). Front slightly angled 3/4 view (tilted slightly diagonally ~15 degrees for dynamic silhouette) of a heavy, chunky archaic stone-mason's knuckle duster / transverse stone grip carved from a single block of pale weathered bone-limestone (#EEE5C9 bright top-left bevels, #D4C4A0 midtones, #7D7058 carved shadow planes) with one narrow warm ochre leather wrap (#C98A35) on the lower palm bridge. Bold unmistakable silhouette designed to read cleanly at 32x32 px: a wide transverse stone brace with THREE large, wide, rounded-rectangular finger openings punching cleanly all the way through the stone (each finger hole wide and open, showing the pure solid #0B1216 background inside, separated by thick sturdy stone pillars), a thick curved bottom palm rest bar, and THREE large angular chisel-faceted strike teeth jutting prominently along the top ridge with deep V-notches between them. Hand-painted matte digital game icon with broad chiseled stone facets, crisp top-left light, zero black outlines, zero fine cracks or tiny engravings, every tooth, pillar, and finger hole bold enough to exceed 4 px when scaled to 32x32 px. Centered with ~10% clear margin on all four sides on a completely flat, solid, uniform very dark obsidian-slate background (#0B1216) edge-to-edge (and inside the 3 finger holes) — NO checkerboard, NO vignette, NO glow, NO cast shadow, NO floor, NO text, NO frame or medallion.

Для игрового варианта ракурс развёрнут строго фронтально, чтобы боковые скосы не сужали проёмы пальцев при 32 px:

Switch from the angled 3/4 view to a straight-on orthographic front view (only minimal chiseled bevels, no side-angle foreshortening), and make the knuckle brace clearly wider horizontally than tall (~4:3 horizontal transverse proportions: «Поперечная каменная скоба с зубчатым верхом и проёмами для пальцев»). Keep three extra-wide rounded-rectangular finger holes (~16–18% of total object width each) separated by sturdy stone pillars, three large sharply notched chisel-faceted stone teeth along the top crest, and a curved lower stone palm bar with a warm ochre leather wrap (#C98A35) centered at the bottom on a flat #0B1216 background.

### barrage_knot

Single centered 1:1 square RPG inventory relic icon for Soulmarked: "Barrage Knot" (Узел шквала). A carved ancient traveler's talisman knot sculpted from thick faceted warm bone-stone and stiff waxed cord (#EEE5C9 bright top-left planes, #F2E8A0 warm mark-flash bevel highlight along the upper edges, #C9B58C midtones, #7A6B52 shadow facets). Unmistakable bold silhouette built for 32x32 px readability: ONE large, thick rounded-arch loop in the upper half with a wide, clean central through-hole (showing pure solid #0B1216 background inside the loop), tight bold over-under crossover collar in the middle, and TWO thick, short, chiseled blunt ends splaying sharply outward diagonally down-left and down-right (at roughly a 90-degree V-angle with a wide empty V-gap between the two ends, echoing the diagonal splayed bars of skill_mark_barrage). Keep the cord thick and chunky (at least 18% of icon width) with broad carved facets rather than thin rope strands. Hand-painted matte digital game icon, crisp top-left light, zero black outlines, zero tassels or fraying threads. Centered with ~10% clear margin on all four sides on a completely flat, solid, uniform very dark obsidian-slate background (#0B1216) edge-to-edge (and inside the upper loop hole) — NO checkerboard, NO vignette, NO glow, NO cast shadow, NO floor, NO text, NO frame or medallion.

### surge_knot

Single centered 1:1 square RPG inventory relic icon for Soulmarked: "Surge Knot" (Узел прилива). A carved ancient traveler's talisman sculpted as TWO interlocking counter-curving knot loops forming a bold horizontal-diagonal rolling S-wave silhouette: the left thick faceted loop rises and curls over to the right like a cresting wave with a pointed curved wave-tip, interlocking at the center with the opposing right thick faceted loop that sweeps under and curls upward to the left, with two distinct open through-holes/bays inside the two opposing wave loops (showing pure solid #0B1216 background inside both openings). Material and palette: broad chiseled planes of pale warm bone (#EEE5C9) on the outer/lower structure transitioning smoothly on the cresting inner wave ridges into rich matte sea-turquoise stone/essence (#7AE3DA bright top-left highlight, #3FC7C0 midtone, #297B78 shadow facet, matching the turquoise essence swirls of skill_essence_surge). Strands and wave tips are thick, bold, and sculptural so every loop, opening, and wave crest exceeds 4 px when scaled down to 32x32 px. Hand-painted matte digital game icon, crisp top-left light, zero black outlines, zero water droplets or fine spray. Centered with ~10% clear margin on all four sides on a completely flat, solid, uniform very dark obsidian-slate background (#0B1216) edge-to-edge — NO checkerboard, NO vignette, NO glow, NO cast shadow, NO floor, NO text, NO frame or medallion.

## Экспорт

Использованы функции `load`, `subject` и `save_square` из [скрипта нарезки S02](../ui-ability-icons/slice_icons.py). Альфа до 8 включительно обнуляется, границы рисунка определяются по альфе выше 24. Предмет вписывается по центру в 60×60 или 120×120 px с фильтром Lanczos. Игровые PNG имеют холсты 64×64 и 128×128 px соответственно. Контрольные суммы исходников и экспорта записаны в [provenance.json](provenance.json).

На [листе первых двух реликвий](proof-01-02.png) показаны версии 64 и 32 px на сланце `#142329`. У фитиля в силуэте читаются открытый виток и поднятый конец, у идола — выщербина над правой бровью. При 32 px медианный контраст пикселей с альфой ≥ 230 к подложке составляет 5,66:1 у фитиля и 7,63:1 у идола.

Для № 3–6 применены те же пороги альфы, поля и фильтр в Pillow. На листе обе версии PNG приведены к 64 px. В размере 32 px у серпа видно раскрытую дугу, у колокола — язык под раструбом, у ладони — разведённые пальцы, у жала — обратный зубец. Медианный контраст к сланцу при альфе ≥ 230 составил 4,39:1, 8,35:1, 9,06:1 и 7,75:1 соответственно. [Лист реликвий № 3–6](proof-03-06.png)

Для № 7–10 применены те же пороги альфы, поля и масштабирование Lanczos. В размере 32 px проверены все мелкие детали и просветы: у песочных часов Ихара ширина перехвата и голубой струи песка не опускается ниже 4 px; у кастета каменщика три проёма для пальцев имеют габариты 6×7 px каждый, а проём под ладонь — 14×4 px; у узла шквала центральное окно петли составляет 10×8 px при толщине шнура от 5,66 px; у узла прилива оба встречных окна петель составляют 6×6 px. Максимальное перекрытие силуэтов IoU среди № 1–10 со сдвигом ±2 px равно 0,651 (при пороге 0,70). Медианный контраст к сланцу `#142329` при альфе ≥ 230 составил 6,43:1, 7,93:1, 7,66:1 и 7,19:1 соответственно. [Лист реликвий № 7–10](proof-07-10.png)

## Генерация № 11–14

Модель — `generate_image` (субагент `image-generator`), 03.12.2026. В качестве стилевых вложений переданы `relics.png`, `barrage_knot.webp`, `surge_knot.webp` и значки соответствующих навыков (`skill_weak_spot.png`, `skill_golden_hour.png`, `skill_coinstrike.png`, `skill_burning_mark.png`). Рисунки получены в квадратном формате 1:1 на однородном тёмном обсидианово-сланцевом фоне `#0B1216` (включая сквозные проёмы), после чего внешний фон и внутренние отверстия вырезаны в прозрачную альфу с расслоением краевых пикселей и сохранены в `sources/` как WebP без потерь.

### weak_spot_knot

Single centered 1:1 square RPG inventory relic icon for Soulmarked: "Weak Spot Knot" (Узел слабого места). An angular four-pointed / star-like carved ancient traveler's knot sculpted from thick faceted pale warm bone-stone (#EEE5C9 bright top-left planes, #CBB994 midtones, #7A6B52 shadow facets) with four bold angular chiseled bone-stone spear-tips radiating outward around one large, wide, clean central diamond/square through-hole (#0B1216 inside, at least 22% of icon width) and thick chunky knot strands. Hand-painted matte digital game icon, crisp top-left light, zero black outlines, centered with ~10% clear margin on flat solid #0B1216 background.

### golden_hour_knot

Single centered 1:1 square RPG inventory relic icon for Soulmarked: "Golden Hour Knot" (Узел золотого часа). A standing vertical figure-8 carved ancient traveler's knot sculpted from thick faceted pale warm bone-stone (#EEE5C9/#CBB994/#7A6B52) with warm golden-ochre accents (#E8B84B/#C98A35) along the inner/lower crossover curves. One tall vertical figure-8 knot with an upper rounded loop and a lower rounded loop pinched tightly at a narrow central waist, with two wide clean open through-holes (#0B1216 inside, ~20% width each). Hand-painted matte digital game icon, crisp top-left light, zero black outlines, centered on flat solid #0B1216 background.

### coinstrike_knot

Single centered 1:1 square RPG inventory relic icon for Soulmarked: "Coinstrike Knot" (Узел монетного удара). A flat circular carved ancient traveler's knot-coin sculpted from thick faceted warm bone-stone and antique pale bronze-gold (#EEE5C9/#E8CA8C/#9E7C45). Thick chunky circular wrapped-cord ring with one large clean sharp-cornered square through-hole in the exact center (#0B1216 inside) and one bold prominent rectangular/angular side knot-lug jutting outward on the right edge. Hand-painted matte digital game icon, crisp top-left light, zero black outlines, centered on flat solid #0B1216 background.

### burning_knot

Single centered 1:1 square RPG inventory relic icon for Soulmarked: "Burning Knot" (Узел жара). A carved ancient traveler's talisman knot sculpted from thick faceted warm bone-stone (#EEE5C9/#CBB994/#7A6B52) at the rounded lower loop, transitioning smoothly into carved ember-amber and warm flame-ochre (#F29F3D/#D95E26/#8C3316) on three bold rising flame-tongues at the top (tall center tongue flanked by two shorter angled side tongues with clear V-notches). Heavy thick rounded loop base with one clean central through-hole (#0B1216 inside), zero sparks or glow, centered on flat solid #0B1216 background.

Для № 11–14 применены те же пороги альфы, поля (2 px на 1×, 4 px на 2×) и масштабирование Lanczos. В размере 32 px проверены контуры и проёмы: у узла слабого места центральное окно составляет 11×11 px; у узла золотого часа оба окна петли — по 5×6 px; у узла монетного удара квадратное окно — 6×6 px и хорошо читается боковой выступ; у узла жара нижнее окно петли — 8×6 px при отчётливых трёх языках сверху. Медианный контраст к сланцу `#142329` при альфе ≥ 230 составил 7,34:1, 5,57:1, 7,00:1 и 6,25:1 соответственно. [Лист реликвий № 11–14](proof-11-14.png)
