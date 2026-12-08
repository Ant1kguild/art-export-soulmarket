# S02 · Эталоны новых экранов ядра (`docs/ui/baseline/screens/S02/`)

- **Дата генерации:** 2026-11-30
- **Генерация и упаковка экранов 1–4:** `Antigravity ImageGen (generate_image, Gemini Image Generation)`, вырез центрального холста с соотношением сторон `390:844` (`636×1376 px` из `768×1376 px`, пропорции `1:1` без геометрического растяжения или сжатия) и упаковка в `390×844 px` WebP через Pillow 12.1.1 (`Image.Resampling.LANCZOS`, `quality=92`, `method=6`).
- **Боевые эталоны 5–6** собраны из двух новых изображений Пепельной низины и элементов интерфейса предыдущей версии. Оба прохода генерации описаны ниже.
- **Входные спецификации и данные:** [S02-core.md](../../../screens/S02-core.md), [S02-windows.md](../../../screens/S02-windows.md), [S02-core-screens.md](../../../../sprints/S02-core-screens.md) (раздел «Работы», строка 5), `game/ui/samples/core_sample.json`, `shared/content/{heroes,monsters,stages,combat,offline,wallet}.json`, `shared/vectors/core_offline.json`.
- **Эталоны стиля:** [battle-path.webp](../battle-path.webp), [squad.webp](../squad.webp), [daily-boss.webp](../daily-boss.webp), [return.webp](../return.webp), [controls.webp](../../kit/controls.webp), [indicators.webp](../../kit/indicators.webp), [frames-containers.webp](../../kit/frames-containers.webp).

## Общий визуальный стиль (направление В «Сцена главная»)

- **Живопись и материалы:** сдержанное тёмное фэнтези, ручная 2D-живопись широким полусухим мазком с крупными гранями и тёплым направленным светом слева сверху на фоне холодного окружения. Интерфейс собран из предметов старой дороги: плиты мокрого сланца со сколами (`#142329`, `#263B42`, `#40575A`), каменные выемки под полосы здоровья и таймера, тяжёлая сланцево-синяя ткань со швом для заголовков и нижних вкладок, матовые вставки из белой глины и кости (`#EEE5C9`, `#DED1AD`), чеканная охра (`#E0A53A`) для главных кнопок и монет золота, ржавчина (`#C2552B`) для здоровья, янтарь для таймера, бирюзовый гранёный кристалл (`#3FC7C0`) для кристаллов и светлый узел (`#CFE7FF`) для душ.
- **Пропорции и типографика:** у экранов 1–4 центральная область генерации `636×1376 px` внутри кадра `768×1376 px` (с боковыми полями по `66 px`) имеет точное соотношение сторон `390:844` (`1:1`), благодаря чему при масштабировании в `390×844 px` все круглые медальоны, монеты, кнопки закрытия, квадратные портреты, слоты и нижние вкладки (`74×76 pt`) сохраняют геометрию `1:1` без искажений. Все надписи на русском языке, целиком, без обрезки и наложений, контраст текста не ниже 4,5 : 1.
- **Размер всех эталонов комплекта:** `390×844 px` (WebP).

## Сводная таблица эталонов

| Файл | Экран / состояние | Размер | Модель | Дата | Seed | Итераций | SHA-256 |
|---|---|---|---|---|---:|---:|---|
| `hero_card.webp` | `hero.card` · Карточка героя | 390×844 | Antigravity ImageGen (`generate_image`) | 2026-11-30 | `1795991907234` | 1 | `ba8c9f45b92c7c53d0028a55ec53c5c916183f86137c921fc70a70b9098f5d2d` |
| `map.webp` | `map` · Карта мира | 390×844 | Antigravity ImageGen (`generate_image`) | 2026-11-30 | `1795991922259` | 2 | `7861312a22e357b34fe45a62ad8f791d2eb9bde6fe17c69bf28458b33630f99f` |
| `offline_income.webp` | `w.offline_income` · Офлайн-доход | 390×844 | Antigravity ImageGen (`generate_image`) | 2026-11-30 | `1795991907225` | 1 | `44b7bbaabbe1907e834887f188a22a0b0766e9b22b626df91bffe3e9ed6ba8f1` |
| `currency_sources.webp` | `w.currency_sources` · Кристаллы: где взять | 390×844 | Antigravity ImageGen (`generate_image`) | 2026-11-30 | `1795991892560` | 1 | `aa7018b13cb07de1c658747fc1f0a24933835015a0c86b3e3555f90e03cd9bfc` |
| `boss.webp` | `battle` · Босс этапа (30 с) | 390×844 | OpenAI gpt-image → Stable Diffusion v1.5 | 2026-11-30 | `2026113125` | 2 | `0ff6de85dee9a88500738d47bfc20e0e4d16a8bd1d41389e9af8ef90588df132` |
| `boss_fail.webp` | `battle` · Провал босса | 390×844 | OpenAI gpt-image → Stable Diffusion v1.5 | 2026-11-30 | `2026113124` | 2 | `52e748b4b2f25a345216230aa8ff27f23c31391ef9d4534ee4e7df1eb9d64c02` |

---

## 1. Карточка героя (`hero_card.webp` · `hero.card`)

- **Модель:** `Antigravity ImageGen (generate_image, Gemini Image Generation)`
- **Дата:** `2026-11-30`
- **Seed:** `1795991907234`
- **Итераций:** `1`
- **Размер:** `390×844 px`
- **SHA-256:** `ba8c9f45b92c7c53d0028a55ec53c5c916183f86137c921fc70a70b9098f5d2d`
- **Эталоны:** `docs/ui/baseline/screens/squad.webp`, `docs/ui/baseline/kit/frames-containers.webp`
- **Состав по спецификации `S02-core.md` и данным `core_sample.json` (`varen`):**
  - Верхняя навигация: «← К отряду», тканевый заголовок «Варен», «К бою ✕».
  - Блок карточки №24: слева карточка ранга 1 (Обычный) с силуэтом `hire_silhouette`, круглым медальоном ступени «I», круглым знаком нейтральной стихии, уровнем «45» и костяной плашкой «образец»; справа полное имя «Варен · Старый Наёмник», состояние и предел уровня Обычного ранга «В строю · Ур. 45 / 500» (GDD 03 §6.2), «Обычный · Ранг I · Нейтральная», костяная плашка силы «⚔ 120K / с» и строка «Предел печатей: 10 · Звёзд: 8».
  - Раздел «Способности» (все 6 порогов из `core_sample.json` для `varen` + подпись ступеней множителя из `hero_level_steps.json`):
    1. ✓ «Ур. 10 · Старая привычка I» — «Урон этого героя в секунду ×2.»
    2. ✓ «Ур. 25 · Старая привычка II» — «Урон этого героя в секунду ×2.»
    3. 🔒 «Откроется на ур. 50 · Старая привычка III» — «Урон этого героя в секунду ×2.» (с охровой полосой прогресса)
    4. 🔒 «Откроется на ур. 75 · Жёсткий урок» — «Урон этого героя в секунду ×2.5.»
    5. 🔒 «Откроется на ур. 100 · Открытая ладонь» — «Урон касания +0.5% от урона отряда в секунду.»
    6. 🔒 «Откроется на ур. 125 · Лагерный порядок» — «Урон отряда в секунду +10%.»
    - Подпись без цены: «Ступени уровня: с ур. 180 ×3 каждые 20 ур., ×9 каждые 1000 ур.»
  - Раздел «Развитие» (в порядке `S02-core.md`):
    - Блок сета (`set_first_camp`): «Сет «Первый Лагерь» · Урон отряда +25%», «Варен · Джесса · Тобин · Селия (не хватает: Селия)»;
    - «Ранг · Обычный (I)» и охровая кнопка «Повысить»;
    - 🔒 «Печати · 0 / 10» — «Откроется на этапе 100»;
    - 🔒 «Звёзды · 0 ★» — слоты комплекта «Есть» и «Нужен предмет», «Откроется на этапе 60»;
    - 🔒 «Снаряжение» — «Откроется на этапе 60»;
    - 🔒 «Перековка» — «Последняя ступень ранга»;
    - 🔒 «Камень Наследия» — «Откроется на этапе 2000».

### Точный запрос (`hero_card.webp`)

```text
Hand-painted 2D dark fantasy mobile RPG UI screen for Soulmarked, strictly following the exact layout, proportions, central screen boundaries (636px wide central panel with dark 66px outer side margins on the left and right), and all Russian text from the first reference image (guide_hero_card.png), rendered in the tactile carved wet slate, stitched cloth, matte bone, and hammered ochre metal style of the second and third reference images (frames-containers.webp and squad.webp). Every circle and square keeps exact 1:1 geometric proportions without distortion.

Main background panel: a vertical slab of chipped wet dark slate stone (#142329, #263B42, #40575A) with subtle cracks, mossy moisture sheen, and beveled stone borders, framed by dark dimmed vertical side margins on the far left and far right exactly matching the first reference image.

Top header bar:
- Left: carved slate stone button reading "← К отряду".
- Center: stitched dark navy-blue cloth banner with rough golden-ochre thread stitching along the edges (matching the banner style in frames-containers.webp and squad.webp) and bold serif bone-cream title "Варен".
- Right: carved slate stone button reading "К бою" with a matte bone "✕" icon.

Hero summary carved slate container:
- Left: a tall card framed in Rank I Common chipped grey slate stone (matching frame #1 "Обычный" and the tall card #24 layout in frames-containers.webp). Inside the portrait frame is a dark atmospheric hero silhouette against misty slate shadow. At the top-left corner of the frame is a round matte bone-parchment medallion with "I". Near the bottom-left inside the frame is a circular neutral element stone emblem next to a small bone tag "45". Across the bottom edge of the frame is a matte bone-parchment plaque (#EEE5C9) reading "образец".
- Right of the portrait card:
  - Bold serif bone-cream title: "Варен · Старый Наёмник"
  - Crisp off-white line: "В строю · Ур. 45 / 500"
  - Muted slate-grey line: "Обычный · Ранг I · Нейтральная"
  - Matte bone-parchment pill (#EEE5C9) with dark crossed swords icon and bold dark text "120K / с"
  - Small muted slate text below: "Предел печатей: 10 · Звёзд: 8"

Section heading centered in bold serif bone-cream: "Способности"
Six horizontal carved dark slate row cards stacked vertically with subtle cracks and beveled stone edges:
1) Green painted checkmark icon on left, bold bone-white "Ур. 10 · Старая привычка I", muted subtext "Урон этого героя в секунду ×2."
2) Green painted checkmark icon on left, bold bone-white "Ур. 25 · Старая привычка II", muted subtext "Урон этого героя в секунду ×2."
3) Highlighted row card with warm hammered ochre border (#E0A53A) and subtle amber inner tint: bone padlock icon on left, ochre bold "Откроется на ур. 50 · Старая привычка III", off-white subtext "Урон этого героя в секунду ×2.", and a recessed horizontal progress bar below filled ~75% with hammered ochre gold (#E0A53A).
4) Bone padlock icon on left, bold bone-white "Откроется на ур. 75 · Жёсткий урок", muted subtext "Урон этого героя в секунду ×2.5."
5) Bone padlock icon on left, bold bone-white "Откроется на ур. 100 · Открытая ладонь", muted subtext "Урон касания +0.5% от урона отряда в секунду."
6) Bone padlock icon on left, bold bone-white "Откроется на ур. 125 · Лагерный порядок", muted subtext "Урон отряда в секунду +10%."

Centered small muted caption below the six rows:
"Ступени уровня: с ур. 180 ×3 каждые 20 ур., ×9 каждые 1000 ур."

Section heading centered in bold serif bone-cream: "Развитие"
Seven carved dark slate row cards stacked vertically:
- Set bonus card: bold bone-white "Сет «Первый Лагерь» · Урон отряда +25%", muted subtext "Варен · Джесса · Тобин · Селия (не хватает: Селия)"
- Rank row: left bold bone-white "Ранг · Обычный (I)", right hammered ochre-gold beveled button (#E0A53A) with dark bold text "Повысить"
- Seals row: bone padlock icon, bold "Печати · 0 / 10", right-aligned muted "Откроется на этапе 100"
- Stars row: bone padlock icon, bold "Звёзды · 0 ★", two small framed stone slots next to it reading "Есть" (green-rimmed dark slot) and "Нужен предмет" (warm copper-rimmed dark slot), right-aligned muted "Откроется на этапе 60"
- Gear row: bone padlock icon, bold "Снаряжение", right-aligned muted "Откроется на этапе 60"
- Reforge row: bone padlock icon, bold "Перековка", right-aligned muted "Последняя ступень ранга"
- Heirloom Stone row: bone padlock icon, bold "Камень Наследия", right-aligned muted "Откроется на этапе 2000"

Crisp legible Russian Cyrillic typography, zero typos, zero clipping or overlapping text, cohesive hand-painted dark fantasy game UI art.
```

---

## 2. Карта мира (`map.webp` · `map`)

- **Модель:** `Antigravity ImageGen (generate_image, Gemini Image Generation)`
- **Дата:** `2026-11-30`
- **Seed:** `1795991922259` (первая итерация `1795991896001`, выбранная вторая итерация `1795991922259`)
- **Итераций:** `2`
- **Размер:** `390×844 px`
- **SHA-256:** `7861312a22e357b34fe45a62ad8f791d2eb9bde6fe17c69bf28458b33630f99f`
- **Эталоны:** `docs/ui/baseline/screens/battle-path.webp`, `docs/ui/baseline/kit/frames-containers.webp`
- **Состав по спецификации `S02-core.md` и данным `core_sample.json` (`stages.json`, блоки по 5 этапов по GDD 02 §2.1 З5):**
  - Шапка: тканевый баннер «Карта мира · Цикл I» и каменная кнопка «К бою ✕».
  - Прокручиваемая дорога по блокам из 5 этапов снизу вверх:
    1. «Сухой брод · Этапы 1–5» — круглая точка «5» («Этап 5 · Пройден»);
    2. «Сухой брод · Этапы 6–10» — выбранная круглая точка «10» в охровом ободе («Этап 10 · Пройден»);
    3. «Безмолвные поля · Этапы 11–15» — точка «13» («Этап 13 · Пройден»), текущая охровая точка «14» («Этап 14 · Вы здесь»), прикреплённый к этапу 14 маркер закрытой пещеры «🔒 Пещера сокровищ · Нора под мостом (Этап 14) · Нужен этап 15» и закрытая точка босса «Этап 15 (Босс) · Пройдите этап 14»;
    4. «Безымянные могильники · Этапы 16–20» — закрытая точка с замком «Этап 16 · Пройдите этап 15».
  - Нижняя сланцевая панель выбранной точки: «Сухой брод · Этап 10 · Пройден», «Обычные враги зоны · Переход открыт» и основная охровая кнопка «Перейти на этап».

### Точный запрос (`map.webp`)

```text
Refine and polish the first image (soulmarked_map_v1) into a seamless, cohesive painterly dark-fantasy mobile UI screen for Soulmarked, keeping the exact layout, exact dark vertical side margins on left and right, exact 1:1 circular medallion geometry, and ALL exact Russian labels intact with zero typos.

WHAT TO IMPROVE FROM IMAGE 1:
1. SEAMLESS THREE-ZONE LANDSCAPE BLENDING:
   - Completely remove the abrupt horizontal seam lines between the three landscape zones! Blend them naturally from bottom to top with rolling terrain, mist, and atmospheric depth:
   - Bottom zone: rocky shallow river ford with wet stones and cold river water (matching battle-path.webp).
   - Transitioning smoothly upward into Middle zone: misty desolate grassy fields, windswept dry reeds, muddy track, and the weathered wooden signpost.
   - Transitioning smoothly upward into Upper zone: rolling fog and twilight misty ancient burial mounds / barrow hills (no hard white rectangle cutoff behind stage 14/15).
2. COHESIVE PAINTERLY STONE ROAD:
   - Replace the flat straight grey ribbon connecting the stage medallions with a hand-painted winding cobblestone and wet-slate flagstone path following the exact same S-curve route from stage 5 -> 10 -> 13 -> 14 (with a stone branch right to the cave plaque) -> 15 (Boss) -> 16.
3. CARVED BONE-STONE PLAQUES & SLATE PILLS:
   - Give the four matte bone-colored zone plaques (#EEE5C9) subtle chiseled stone-edge bevels and light weathering like the bone plaque in battle-path.webp, keeping their text crisp dark brown/black.
   - Give the dark slate stage label pills subtle beveled stone texture while keeping the white text super sharp.
   - In the right-hand cave plaque ("🔒 Пещера сокровищ"), leave a small clean gap between the padlock icon and the word "Пещера", with the dark painted cave archway clearly visible behind the text.

PRESERVE EXACTLY (ZERO TYPOS, ZERO CLIPPING, PERFECT 1:1 CIRCLES):
- Exact dark-slate/black vertical margins on left and right edges framing the 390:844 central screen.
- Top-left stitched dark-blue cloth banner: "Карта мира · Цикл I"
- Top-right chiseled slate button: "К бою ✕"
- Locked circular slate medallion at top + pill: "Этап 16 · Пройдите этап 15"
- Bone plaque: "Безымянные могильники · Этапы 16–20"
- Locked bronze/ochre circular boss medallion + pill: "Этап 15 (Босс) · Пройдите этап 14"
- Glowing hammered ochre circular medallion "14" + pill: "Этап 14 · Вы здесь"
- Right cave stone plaque: "🔒 Пещера сокровищ" / "Нора под мостом" / "(Этап 14)" / ochre "Нужен этап 15"
- Circular slate medallion "13" + pill: "Этап 13 · Пройден"
- Bone plaque: "Безмолвные поля · Этапы 11–15"
- Selected circular slate medallion "10" with glowing ochre rim + pill: "Этап 10 · Пройден"
- Bone plaque: "Сухой брод · Этапы 6–10"
- Circular slate medallion "5" + pill: "Этап 5 · Пройден"
- Bone plaque: "Сухой брод · Этапы 1–5"
- Bottom chiseled wet-slate panel:
  - Title: "Сухой брод · Этап 10 · Пройден"
  - Subtitle: "Обычные враги зоны · Переход открыт"
  - Large hammered ochre beveled button: "Перейти на этап"
```

---

## 3. Окно офлайн-дохода (`offline_income.webp` · `w.offline_income`)

- **Модель:** `Antigravity ImageGen (generate_image, Gemini Image Generation)`
- **Дата:** `2026-11-30`
- **Seed:** `1795991907225`
- **Итераций:** `1`
- **Размер:** `390×844 px`
- **SHA-256:** `44b7bbaabbe1907e834887f188a22a0b0766e9b22b626df91bffe3e9ed6ba8f1`
- **Эталоны:** `docs/ui/baseline/screens/battle-path.webp`, `docs/ui/baseline/kit/frames-containers.webp`, `docs/ui/baseline/kit/indicators.webp`
- **Состав по спецификации `S02-windows.md`, `offline.json` и вектору `shared/vectors/core_offline.json`:**
  - Центральное окно кита поверх затемнённого боя Сухого брода: тканевый заголовок «Офлайн-доход» и круглая кнопка закрытия «✕» (`1:1`).
  - Подзаголовок времени и этапа фарма: «Этап 50 · Учтено 24 ч из 168 ч».
  - Расчёт отряда: «Время в зачёте: 24 ч · Удержание: +20%», «Копилка: 1 / 1 сут. (24 / 24 ч)», с круглыми монетами золота по вектору `core_offline.json` (24 ч = 86 400 с на этапе 50: `O = 85 461 761 063 733`, `2·O = 170 923 522 127 466`) — «+85.4T Обычная награда» и «+170T С удвоением».
  - Матовая костяная плашка подарка от 7 суток «С возвращением» (GDD 06 §9.2 №4): 3 квадратных слота (`1:1`) с иконками и состав «Прокрутка 6 ч · 30 кристаллов · 1 билет ×2».
  - Условия удвоения (`offline.json`): «Запас билетов ×2: 0 / 3 · Цена: 14 [значок кристалла] кристаллов».
  - Нижние действия: основная охровая кнопка «Забрать» и вторичная сланцевая кнопка «Удвоить · 14 [значок кристалла]».

### Точный запрос (`offline_income.webp`)

```text
Dark fantasy mobile game UI screen for Soulmarked based strictly on the exact layout, 66px dark left and right outer margins, central 390:844 phone screen bounds, and exact Russian text in the first reference image, rendered with the hand-painted chipped wet slate stone, stitched dark navy fabric, hammered ochre gold, and matte bone parchment textures from the second and third reference images.

Dimmed background behind the modal:
- Top bar: three chipped slate currency badges showing a square-hole gold coin "12.4K", blue-silver soul orb "340", and teal crystal "25" with a "+" circle button.
- Bottom bar: five square slate-and-fabric tabs labeled "Отряд" (active ochre rim, triple hooded icon, red badge "2"), "Реликвии", "Инвентарь", "Гильдия", "Ещё" (with small red dot).

Central stone modal window (chipped wet dark slate #142329, #263B42, #40575A with carved stone bevels):
- Stitched dark navy fabric header banner with ochre cord ties: "Офлайн-доход"
- Top-right 1:1 round carved stone close button with "✕"
- Subtitle: "Этап 50 · Учтено 24 ч из 168 ч"
- Inner recessed slate slab:
  - "Время в зачёте: 24 ч · Удержание: +20%"
  - "Копилка: 1 / 1 сут. (24 / 24 ч)"
  - Round gold coin icon + "Обычная награда: +85.4T"
  - Round gold coin icon + "С удвоением: +170T"
- Matte bone parchment panel (#EEE5C9):
  - Title: "С возвращением"
  - Three 1:1 square stone slots: brass hourglass, faceted teal crystal, rolled parchment scroll
  - Caption: "Прокрутка 6 ч · 30 кристаллов · 1 билет ×2"
- Line below panel: "Запас билетов ×2: 0 / 3 · Цена: 14" + small teal crystal icon + "кристаллов"
- Bottom buttons:
  - Left primary hammered ochre button (#E0A53A): "Забрать"
  - Right secondary dark slate button with ochre border and crisp pale text: "Удвоить · 14" + small teal crystal icon

Keep exact 1:1 circular and square proportions and crisp Russian Cyrillic typography with zero typos, no overlaps, or clipping.
```

---

## 4. Лист «Кристаллы: где взять» (`currency_sources.webp` · `w.currency_sources`)

- **Модель:** `Antigravity ImageGen (generate_image, Gemini Image Generation)`
- **Дата:** `2026-11-30`
- **Seed:** `1795991892560`
- **Итераций:** `1`
- **Размер:** `390×844 px`
- **SHA-256:** `aa7018b13cb07de1c658747fc1f0a24933835015a0c86b3e3555f90e03cd9bfc`
- **Эталоны:** `docs/ui/baseline/kit/frames-containers.webp`, `docs/ui/baseline/kit/indicators.webp`
- **Состав по спецификации `S02-windows.md` и данным GDD 06 §4.2, §13.1 и GDD 08 §3.2, §7.1, §8:**
  - Вверху видна верхняя строка боя с плашками валют (`1:1`): золото «12.4K» (без «+»), души «340» (без «+»), кристаллы «25» с круглым гнездом «+».
  - Нижний лист: тканевый заголовок «Кристаллы: где взять», круглая кнопка закрытия «✕» (`1:1`) и плашка текущего баланса «25» со значком кристалла.
  - Пять бесплатных разделов сверху вниз по числам GDD 06 и 08:
    1. «Готово сейчас» — «Шкала заданий дня (50 / 100) · +15» (08 §3.2 Е6);
    2. «Каждый день» — «Календарь входа · День 3 · +20» (06 §13.1);
    3. «Задания» — «Ежедневные задания (25 / 100 очков) · +10» (08 §3.2 Е6);
    4. «События» — «Тропа пепла · Ступень 1 · осталось 2 дн. · +20» (08 §7.1 №1, §8);
    5. «Обмен» — «Осколки Бездны → Кристаллы · 1 → 320» (06 §4.2 `cur.abyss_to_crystals_1`).
  - Раздел «Покупка» отсутствует (скрыт вместе с заголовком при выключенных платежах).
  - Внизу листа — кнопка «Весь магазин».

### Точный запрос (`currency_sources.webp`)

```text
Dark fantasy mobile game UI screen for Soulmarked, faithfully rendering and texturing the exact layout, proportions, and Russian typography of the first reference image (guide_currency_sources.png) using the tactile carved wet slate, stitched cloth, hammered ochre, and currency icon art style of the second (frames-containers.webp) and third (indicators.webp) reference images.

CRITICAL FRAMING & PROPORTIONS:
- Maintain the exact 9:16 frame composition of the first reference image: keep the two solid near-black vertical side margins on the far left and far right outside the central phone viewport, framing the exact 390:844 phone screen area in the center.
- Inside the phone viewport, show a dimly darkened atmospheric fantasy landscape backdrop behind the top bar and around the modal sheet.
- Keep all circular currency icons, the circular "+" button, and the circular "✕" close button in perfect 1:1 circles without stretching.

TOP CURRENCY BAR (top of phone viewport, 3 carved dark slate pill badges matching indicators.webp):
1. Left pill: square-holed antique bronze-gold coin icon + crisp white text "12.4K" (no "+").
2. Center pill: glowing pale-blue swirling Soul orb icon + crisp white text "340" (no "+").
3. Right pill: faceted glowing turquoise crystal cluster icon + crisp white text "25" + circular carved stone "+" button socket on the right.

MAIN LOWER SLATE SHEET MODAL (matching the carved wet slate #142329, #263B42, #40575A stone frame and stitched dark-blue cloth banner style of frames-containers.webp):
- Top stitched dark navy cloth banner with subtle leather cord bindings and beveled edge, bearing crisp gold-white serif text: "Кристаллы: где взять".
- Top-right corner of the sheet: circular weathered stone/bronze close button with "✕".
- Just below the banner: centered small carved slate balance badge showing the faceted turquoise crystal cluster icon and crisp white text "25".
- Five stacked chiseled dark wet slate stone list cards (NO "Покупка" section, exactly these 5 free sources, generous padding so NO icons overlap text):
  1. Card 1: Top-left hammered ochre #E0A53A beveled badge reading "Готово сейчас". Below it, crisp white text: "Шкала заданий дня (50 / 100) · +15". On the right side of the card, a glowing faceted turquoise #3FC7C0 crystal cluster icon.
  2. Card 2: Top-left crisp white bold header "Каждый день". Below it, crisp white text: "Календарь входа · День 3 · +20". On the right side, a glowing faceted turquoise crystal cluster icon.
  3. Card 3: Top-left crisp white bold header "Задания". Below it, crisp white text: "Ежедневные задания (25 / 100 очков) · +10". On the right side, a glowing faceted turquoise crystal cluster icon.
  4. Card 4: Top-left crisp white bold header "События". Below it, crisp white text: "Тропа пепла · Ступень 1 · осталось 2 дн. · +20". On the right side, a glowing faceted turquoise crystal cluster icon.
  5. Card 5: Top-left crisp white bold header "Обмен". Below it, crisp white text: "Осколки Бездны → Кристаллы · 1 → 320" positioned cleanly on the left with clear space before the icons on the right. On the right side (well separated from "320", zero text overlap), a jagged glowing purple Abyssal Shard icon next to a faceted turquoise crystal cluster icon.
- Bottom of the sheet: wide centered chiseled dark slate stone button with subtle warm bronze/ochre rim trim, reading crisp white text: "Весь магазин".

Every single Russian word, number, dot, slash, and arrow must be spelled accurately, sharply rendered, unclipped, and completely free of overlaps. Tactile AAA dark fantasy RPG UI finish, chiseled stone cracks, subtle rim highlights, wet slate texture.
```

---

## Боевые эталоны 5–6

Этапы 125 и 124 находятся в Пепельной низине. У этапа 125 поле `boss_override` указывает на `body_hunters.velshaddin`. В списке `enemies` этапа 124 есть `body_hunters.ash_spearman`. На обоих кадрах совпадают линия холмов, старые знамёна и след красного дыма. [Образцы этапов](../../../../../game/ui/samples/core_sample.json) · [Бестиарий](../../../../../shared/content/monsters.json) · [Палитра зоны](../../../../gdd/13-art-audio.md)

Живопись выполнил OpenAI `gpt-image` (поле `softwareAgent.version` в C2PA исходных PNG). Сервис не выдал seed эскизов. Для финального рисунка каждого фона использован img2img с фиксированным seed в Stable Diffusion v1.5, веса Q4_0, `stable-diffusion.cpp` версии `b3319c0`. Эскизы 853×1844 подготовлены с центральным вырезом 512×1104. Генератор привёл холст к 512×1088. Параметры обоих проходов img2img — Euler, discrete, 20 шагов, strength 0.16, CFG 4, CPU RNG. В таблице указаны seed именно этого прохода. [Версия весов](https://huggingface.co/second-state/stable-diffusion-v1-5-GGUF/tree/031b5f5df991f511b3f5fa8fed6d99048ababb69)

Общий отрицательный запрос img2img:

```text
river, water, stone golem, typography, text, game interface, extra people, modern objects, oversaturation, photorealism
```

Pillow 12.1.1 уменьшает фон до 390×844 с центральным вырезом Lanczos. Из эскизов первого прохода взяты фигуры противников и шлейф дыма. На фигурах читаются пальцы, звенья цепи и ткань знамени. Поверх живописи собраны вырезанные по контуру элементы интерфейса из одноимённых кадров ревизии `0bc8c7418398`. На полосах здоровья цифры собраны из глифов принятого боевого эталона. Лицевая часть цифр занимает около 13 px при высоте рамки 29 px. Оба WebP упакованы без потерь. [Эталон поля боя](../battle-path.webp)

### 5. Босс этапа · Вел’Шаддин (`boss.webp`)

Широкий силуэт, тяжёлый пепельный капюшон и золотая цепь. Под здоровьем «41.2M» видны таймер «30 с» и плашка эффектов реликвий.

Вход для первого запроса — боевой экран `boss.webp` из ревизии `0bc8c7418398`. Дата генерации 2026-11-30. Seed финального фона `2026113125`. SHA-256 эталона `0ff6de85dee9a88500738d47bfc20e0e4d16a8bd1d41389e9af8ef90588df132`.

**Запрос к gpt-image**

```text
Нарисуй оригинальную игровую иллюстрацию для Soulmarked, вертикальный фон боя без HUD, в пропорциях 390:844. Приложенный боевой экран задаёт только манеру живописи, уровень детализации и освещение. Нужна цельная картина на всю площадь, без рамки, без надписей, без любых элементов интерфейса.
Место — Пепельная низина. Широкая сухая впадина после прохода древней армии, дальние невысокие холмы и слоистые дымные облака. Тонкий след красного дыма в долине, редкие сломанные древки, выцветшие старые золотистые знамёна по краям. Сухая серая земля в пепле с редкими пятнами земли цвета запёкшейся крови. Верхние 34% кадра — простор для будущих панелей, преимущественно матовое холодное небо. Внизу — сухая земля с тенями.
В центре один Вел’Шаддин, младший Узурпатор, человеческая фигура плотного сложения с широкими плечами, властно поднял одну руку в приглашающем к повиновению жесте. Тяжёлый пепельно-серый тканый капюшон, приглушённо подсвеченное человеческое лицо в глубокой тени, внушительная цепь из крупных звеньев старого золота поперёк груди, тёмные грубые ткани, затёртый багряный подбой, перевязи из шнура, тяжёлые складки. Ясный, весомый силуэт; капюшон начинается примерно на 40% высоты изображения, обе ступни примерно на 75%. Одежда тканевая, без брони. Свет падает слева сверху и цепляет верхние грани ткани и цепи. Художественное направление приложенного эталона: выразительные крупные матовые плоскости цвета, ручной полусухой живописный мазок, сдержанное тёмное фэнтези для мобильной игры, атмосферная перспектива, различимый силуэт даже при ширине экрана 390 px. Иллюстрация без реки, каменных големов, спецэффектов, цифр и букв.
```

**Запрос к Stable Diffusion v1.5 (img2img)**

```text
A hand-painted portrait game battlefield in a desolate hollow of grey ash. A broad human usurper stands beneath a heavy ash grey cowl, a thick dull gold chain across his chest and dried red lining in his robe. Preserve his outstretched hand, strong readable silhouette, dry brush planes, muted directional sunlight, distant red smoke and worn golden standards.
```

### 6. Провал босса · Пепельный копейщик (`boss_fail.webp`)

После отката обычный копейщик в лёгком доспехе держит копьё со знаменем. На плашке видны этап 124, «Стоять» и фронтир 125. Под здоровьем «8.40M» показаны сила и сообщение об отходе. Кнопка «Вызвать босса» доступна над вкладками.

Вход для первого запроса — эскиз Вел’Шаддина из первого запроса до наложения интерфейса. Дата генерации 2026-11-30. Seed финального фона `2026113124`. SHA-256 эталона `52e748b4b2f25a345216230aa8ff27f23c31391ef9d4534ee4e7df1eb9d64c02`.

**Запрос к gpt-image**

```text
Редактируй приложенную вертикальную игровую иллюстрацию Soulmarked. Сохрани ту же Пепельную низину, линию холмов, расположение потрёпанных золотых знамён, красноватый шлейф дыма и следы армий на сухой пепельной земле. Тот же размер кадра, тот же дневной свет слева, выразительный полусухой живописный мазок и крупные матовые грани цвета. Смени только противника: на этапе 124 вместо широкоплечего Узурпатора стоит один обычный Пепельный копейщик из Ловцов тел. Взрослая сухощавая фигура в лёгком доспехе из кожи поверх пепельно-серой ткани, неглубокий облегающий капюшон, потёртые шнуры. Его особый признак — одно высокое длинное копьё, на древке которого короткое рваное узкое знамя приглушённого старого золота с выцветшей багряной полосой. Держит копьё слегка наклонённым в сторону. Поставь фигуру на среднем плане по центру, меньше и стройнее босса. Верх головы примерно на 48% высоты, обе ноги полностью видны на 75% высоты, кончик копья ниже верхней трети кадра. Неброская, настороженная поза стоящего дозорного. Убери золотую цепь, парадную мантию и жест правителя. За обеими ногами видна пыльная земля. Верхние 33% и нижние 19% кадра остаются средой для будущего интерфейса. Один противник. Это фоновая живопись на полный вылет ширины экрана 390:844, без цифр, букв, игровых панелей, воды и рамки.
```

**Запрос к Stable Diffusion v1.5 (img2img)**

```text
Hand-painted game battlefield in a grey ashen hollow, with worn golden standards and red smoke on the distant hills. A lean ordinary guard in light leather and ash grey cloth holds one long spear with a narrow cloth pennant. His weathered face is shaded by a close hood. Preserve the spear, human proportions, negative space around the figure, painterly dry ground and light from the upper left.
```
