# Значки эффектов реликвий · S02

Модель — Codex ImageGen (image_gen.imagegen), 30.11.2026, через Codex CLI 0.171 (`codex exec … -i <эталон>`). Версию модели инструмент не сообщает. Лицензия — свой ресурс.

Два значка для компактной плашки «Реликвии» у босса этапа ([S02-windows.md](../../../docs/ui/screens/S02-windows.md), «Босс этапа»): `relic_health` — сколько реликвии отняли здоровья босса (расколотое каменное сердце с костяным клинком), `relic_time` — изменение времени (бронзовые песочные часы с бирюзовым песком; золотые часы уже заняты `skill_golden_hour` и полосой таймера). 64 и 128 px. Эталон в папке задания `ref_icon_style.png` — `squad_heal`, `squad_relics`, `skill_golden_hour`, `currency_souls` на сланце #142329; бой с боссом — [boss.webp](../../../docs/ui/baseline/screens/S02/boss.webp).

## Обработка

Нарезка — `python3 assets/images/ui-ability-icons/slice_icons.py` (общий скрипт S02): альфа ≤ 8 обнуляется (дымка фона), предмет обрезается по альфе > 24, вписывается с прозрачным полем и уменьшается LANCZOS. Рисунок не дорисовывается и не перекрашивается. Предмет вписан в 60/124 px.

## Задание Codex · relic_icons

Текст задания, переданный `codex exec` (в папке задания лежали перечисленные эталоны):

```text
Задание: сгенерируй ДВА изображения встроенным инструментом генерации изображений (image_gen) и сохрани как out/relic_health.png и out/relic_time.png в этой папке, затем запиши в out/prompt.md точные тексты запросов. Код для рисования не пиши — только генератор. Если генератор сохранил файл в другую папку, скопируй в out/. Второй рисуй с первым как эталоном, чтобы манера совпала.

Эталон ref_icon_style.png — существующие значки оригинальной игры Soulmarked: живописные резные предметы из светлой кости, камня и бронзы с одной цветовой нотой. Нужны два значка эффектов реликвий для компактной плашки «Реликвии» в бою с боссом (показывает, сколько реликвии отняли у босса здоровья и сколько добавили времени). Каждый — квадрат 1024×1024 на НАСТОЯЩЕМ ПРОЗРАЧНОМ фоне, предмет ~85% кадра, целиком, по центру, свет сверху слева, толстые простые объёмы, читается при 20–24 px на тёмном сланце #142329. Без текста, цифр, подложки, рамки, сияния, частиц и внешней тени.

1) relic_health.png — «реликвия против здоровья босса»: сердце из тёмно-красного камня #9E2E22 с тёплыми бликами, расколотое одной широкой зигзагообразной трещиной сверху вниз, половинки чуть разошлись; поверх сердца наискось лежит небольшой костяной клинок-реликвия с бронзовой гардой (#B07A30). Силуэт компактный, сердце читается первым.

2) relic_time.png — «реликвия времени»: песочные часы в бронзовой кованной оправе (#B07A30) с двумя колбами из мутного стекла, песок холодного бирюзово-голубого свечения #7FC6D0 (не золотой — золотые часы уже заняты другим значком), к оправе сбоку подвешен маленький костяной амулет на цепочке. Часы вертикально, чуть повёрнуты в три четверти.
```

Запрос к генератору, записанный Codex (`out/prompt.md`):

### Запросы к image_gen

В обоих вызовах задано `transparent_background: true`.

#### relic_health.png

Эталон: `ref_icon_style.png`.

```text
Create one original Soulmarked game inventory-style effect icon for the compact Relics panel in a boss fight. The attached ref_icon_style.png is a style reference only. Match its hand-painted carved-object aesthetic, chunky faceted bevels, broad brush-painted planes, warm worn edges, and restrained color. Create a new standalone icon.

The primary shape is a classic heart carved from dark red stone, base color #9E2E22, with warm highlights. Give it just one broad, unmistakable zigzag break running all the way from the top cleft to the bottom point. The two halves are slightly separated, and the gap is genuinely transparent wherever unobstructed. A small carved ivory-bone relic blade lies diagonally across the face of the heart with a warm bronze guard in #B07A30. Keep the blade subordinate and within the compact silhouette so the broken heart reads first at 20–24 pixels. Use simple, thick volumes and bold value separation, with light from the upper left.

Deliver a single square 1024 × 1024 PNG with a genuine transparent alpha background, including all empty space around the object. Center the complete silhouette, filling roughly 85% of the square along its longest dimension with breathing room on every edge. Design the colors to read when composited on dark slate #142329. Do not paint the slate, a checkerboard, a backing plate, a frame, or an external shadow. No text, numbers, halo, glow, or particles.
```

#### relic_time.png

Эталоны в порядке передачи: сгенерированный значок сердца, затем `ref_icon_style.png`.

```text
Create one original Soulmarked game inventory-style time-effect icon for the compact Relics panel in a boss fight. It must look like an immediate companion to reference image 1, the newly generated broken-heart relic. Match the first image closely in its hand-painted brushwork, chunky carved facets, worn beveled edges, material shading, light direction, restrained detail, silhouette scale, and clean cutout finish. Reference image 2, ref_icon_style.png, shows the wider Soulmarked icon family for additional art direction. Both references are for style. Create a new standalone object.

The object is an upright hourglass, turned slightly in three-quarter view. Give it a compact, thick forged bronze frame with broad worn top and bottom caps, using #B07A30 as the bronze base hue. Inside, show two joined bulbs of cloudy glass. Make the visible sand a luminous cool turquoise-blue #7FC6D0 in both bulbs, with a tiny central trickle if readable. Confine the luminosity inside the glass. The sand must stay visibly blue throughout, since a different game icon already uses gold sand. Hang one small carved ivory-bone amulet from the side of the frame on a short bronze chain. Keep it close to the hourglass so it reads as part of the same silhouette. The hourglass and blue sand read first at 20–24 pixels. Use simple, thick volumes and bold value separation, with light from the upper left.

Deliver a single square 1024 × 1024 PNG with a genuine transparent alpha background, including all empty space around the object and any openings outside the glass. Center the complete silhouette, filling roughly 85% of the square along its longest dimension with breathing room on every edge. Design the colors to read when composited on dark slate #142329. Do not paint the slate, a checkerboard, a backing plate, an icon border, or an external shadow. No text, numbers, halo, exterior glow, or particles.
```

Ответы генератора: `exec-4035cb9b-c1be-4281-aaa3-8c08db06c9f0.png`, `exec-82b7e3ed-8a54-43df-aab4-1fa8c4ac363f.png`.
