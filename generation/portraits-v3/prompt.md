# Портреты героев v3 (Св-112)

**Модель.** Codex CLI 0.171.0 (`gpt-6.2-sol`), встроенный инструмент изображений `image_gen`. Дата — 07.12.2026.

**Как сделано.** Одна работа Codex на героя: `codex exec --skip-git-repo-check -s workspace-write -C <работа> -i ref_face.png -i ref_turn.png - < prompt.txt`. Вложения — лицо и поворот образца расы из [reference-v3](../../../docs/art/reference-v3/README.md) (у орков — Бренна). Запрос собирает [gen.py](gen.py) из [briefs.json](briefs.json): имя, прозвище и строка героя, история, раса и класс по [roster-v3](../../../docs/gdd/roster-v3.md), стихия, ранг, знаки Меченого и Ренегата, правила кадра Л1–Л4. Точный запрос каждого героя — поле `prompt` в [prompts.jsonl](prompts.jsonl). У 16 героев-образцов запроса нет: их портрет — лицо из reference-v3.

**Обработка.** Кадр 1024×1024 → Lanczos 256×256 RGB → WebP quality 90, method 6 (`game/assets/portraits/v3/<id>.webp`). Квадрат кропа малых карточек (П-7) считает [crops.py](crops.py): лицо находит OpenCV Haar, глаза ставятся на 42 % стороны, сторона — 2,5 ширины лица в пределах 160–200 px.

**Шаблон запроса** (подставляются поля героя):

```
The attached images are the approved race references of the game: ref_face.png (face portrait reference) and ref_turn.png (full-body turnaround) of a <Race>.
Use your built-in image generation tool (do not draw with code) to create ONE new square portrait (about 1024x1024) and save it as out/<id>_face.png.

Who: <Name> ("<Nick>"), a <man|woman> of the <Race (features)> race. Character note: <line>
Background story (Russian, use it only for personality, occupation, age and props; the race is ALWAYS <Race> regardless of any race word in this text): <bio>
Show: <class props>; <element rim light>; <rank ornament>; <Marked palm | Renegade hood and crossed-out cords>.

Rules:
- A DIFFERENT individual from the person in ref_face.png: different face, age, hairstyle and outfit. Keep only the race anatomy, the painted Korean MMO key-art rendering style, the framing and the background of ref_face.png.
- Head and shoulders, face almost frontal (slight 3/4), eyes open, centre between the pupils at about 50% of the width and 42% of the height, the head about half of the frame height, top of the head and chin fully visible, with a clear margin of background above the highest point (horns, crest, hair, crown) and below the shoulders line.
- Plain flat neutral dark-grey background (#3A3A3E), no scenery, no bokeh; soft rim light; face evenly lit and clearly readable; nothing covers the face; race features readable at 64 px.
- No text, letters, logos, watermark or frame. Original character, not from any existing game.
```

Пилот (19 героев, по одному на расу) шёл без строки про запас над головой: великан и минотавр стояли у верхнего края.

## Второй проход: разная внешность (07.12.2026, Св-112)

Владелец не принял первый проход: герои одной расы были похожи (общий шаблон лица, одежда, палитра). Поэтому:

1. Шесть критиков (Claude Sonnet) по листам рас разделили портреты на группы похожих и оставили не больше одного из группы — [keep.json](keep.json): 77 портретов первого прохода и 16 лиц эталонов. Остальные 389 перерисованы.
2. [traits.py](traits.py) дал каждому герою набор признаков из словаря расы: возраст, форма лица, кожа (мех, чешуя, кора, камень), глаза, причёска и цвет волос, борода, особая примета, головной убор, одежда класса и её главный цвет, признаки расы (рога, клыки, плавники, гребень, капюшон, листва, прожилки). Внутри расы у ближайших героев различаются 6–10 признаков. Явные факты истории сохранены: седина и старость, слепота, рыжие волосы. Итог — [looks.json](looks.json).
3. Вложения второго прохода: `style.png` — лица шести эталонов других рас (только манера рисунка), `race.png` — поворот образца расы (только анатомия). Лицо того же расы не прикладывается, чтобы не копировался один шаблон.
4. В запросе — обязательный блок `APPEARANCE` со всеми признаками героя. Поле `pass` в [prompts.jsonl](prompts.jsonl) называет проход, `attachments` — вложения, `look` — признаки.
5. Проверка: шесть критиков по листам искали дефекты и пары, которые можно спутать в списке 64 px; 54 героя перерисованы с пометкой, чем отличаться (5 дефектов и 49 пар похожих); после итогового критика ещё 18 (пары, похожие в 64 px).

## Третий проход: поза и без карикатуры (07.12.2026, Св-112)

Владелец заметил два дефекта: минотавры с чёрным мехом вышли тёмными человеческими лицами с рогами и тюрбаном — карикатура; у многих героев подняты руки и над плечами торчит оружие.

1. **Поза.** Три критика нашли 215 портретов с поднятой рукой, оружием над плечами или предметом в воздухе. Они перерисованы режимом «тот же персонаж»: вложение `same.png` — текущий портрет героя, запрос меняет только позу и предметы (поле `mode: posefix` в [prompts.jsonl](prompts.jsonl)). Для героев-эталонов так же: облик эталона сохранён. Повторная проверка 206 листов — дефектов нет.
2. **Без карикатуры.** Аудит всех рас (Claude Opus) нашёл 12 портретов и пограничные случаи; причина — независимая раздача признаков сочетала тёмную кожу или мех с тюрбаном, перьями, раскраской и «тяжёлым надбровьем». В [traits.py](traits.py) эти признаки убраны у нечеловеческих рас, у минотавров нет чёрного меха, у ифритов — фантастическая кожа. 24 портрета перерисованы с нуля; затем ещё 8 великанов (читались как крупные люди: палитра великанов теперь только камень), ящеролюд Рхун и дриада Сорвен.
3. Правила позы вошли в шаблон запроса: руки опущены, оружие ниже плеч, ничего в воздухе.

## Четвёртый проход: усы и гномы (07.12.2026, Св-112)

Владелец: «хватит делать этих казахских усов», у магов странные бороды, половина гномов нарисована некрасиво. Два критика нашли 72 портрета с усами без бороды, козлиными бородками, бакенбардами, длинными или плетёными бородами. 66 исправлены режимом «тот же персонаж, другая растительность на лице» (`mode: edit` в [prompts.jsonl](prompts.jsonl)), 6 из них после повторной проверки — ещё раз до гладко выбритых; три с короткой бородой у пожилых оставлены. В [traits.py](traits.py) словарь бород без висячих усов, бакенбард и козлиных бородок, половина мужчин — бритые. Шесть гномов нарисованы заново: вложение `style.png` — лицо эталона Тобба (манера и пропорции), герой — другой.
