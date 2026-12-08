# Великий босс · значок и медальон · S02

Модель — Codex ImageGen (image_gen.imagegen), 30.11.2026, через Codex CLI 0.171 (`codex exec … -i <эталон>`). Версию модели инструмент не сообщает. Лицензия — свой ресурс.

Своя иконка великого босса (решение владельца 30.11.2026, п. 6): череп в бронзовой короне с пятью зубцами и красным камнем — отличается от `stage_skull` (простой череп) и `hud_daily_boss` (рогатый). `great_boss_{1x,2x}` — для плашки этапа, размер как у `stage_skull.png` (55×63 в 1x, 110×126 в 2x). `great_boss_medallion_{1x,2x}` — медальон слева от полос босса, как «Великий босс» на [indicators.webp](../../../docs/ui/baseline/kit/indicators.webp): щит из сколотого тёмного сланца, бронзовая окантовка с четырьмя шипами, тот же череп (64×88 в 1x, 128×176 в 2x). Эталоны в папке задания: `ref_great_boss_medallion.png` — вырезка (580, 370, 1010, 560) из indicators.webp ×2; `ref_existing_skulls_do_not_copy.png` — `stage_skull` и `hud_daily_boss` как то, что повторять нельзя.

## Обработка

Нарезка — `python3 assets/images/ui-ability-icons/slice_icons.py` (общий скрипт S02): альфа ≤ 8 обнуляется (дымка фона), предмет обрезается по альфе > 24, вписывается с прозрачным полем и уменьшается LANCZOS. Рисунок не дорисовывается и не перекрашивается. Значок вписан в холст 55×63 / 110×126 без поля, медальон — в 64×88 / 128×176.

## Задание Codex · great_boss

Текст задания, переданный `codex exec` (в папке задания лежали перечисленные эталоны):

```text
Задание: сгенерируй ДВА изображения встроенным инструментом генерации изображений (image_gen) и сохрани их как out/great_boss.png и out/great_boss_medallion.png в этой папке, затем запиши в out/prompt.md точные тексты обоих запросов. Код для рисования не пиши, PIL/SVG для рисования не используй — только генератор. Если генератор сохранил файлы в другую папку, скопируй их в out/. Для второго изображения передай генератору первое как эталон, чтобы череп был тем же самым.

Эталоны: ref_great_boss_medallion.png — блок «Великий босс» из кита индикаторов оригинальной игры Soulmarked (слева от полос здоровья, брони и таймера — череп в тёмной каменной рамке). ref_existing_skulls_do_not_copy.png — два уже существующих значка: слева обычный череп этапа, справа рогатый череп ежедневного босса. Новый значок должен быть ЗАМЕТНО ДРУГИМ, но в той же манере.

1) great_boss.png — значок «Великий босс» для плашки этапа. Квадрат 1024×1024 на НАСТОЯЩЕМ ПРОЗРАЧНОМ фоне (альфа). Один череп из светлой тёплой кости #E6DABB с тёмными глазницами, фронтально, без рогов, в массивной зубчатой КОРОНЕ из потемневшей бронзы с охристыми гранями (#B07A30): 5 крупных острых зубцов, широкий обруч на лбу, в центре обруча — один небольшой тускло-красный камень. Нижняя челюсть с крупными клыками, как у черепа на эталоне кита. Свет сверху слева. Толстые простые объёмы, читается при 24–32 px: корона и череп ясно различимы силуэтом. Предмет занимает ~88% кадра, целиком, по центру. Без текста, подложки, рамки, сияния, частиц и внешней тени.

2) great_boss_medallion.png — медальон «Великий босс» слева от полос босса, как на ref_great_boss_medallion.png. Вертикальный формат 1024×1536 на НАСТОЯЩЕМ ПРОЗРАЧНОМ фоне. Тот же коронованный череп из первого изображения, крупно, внутри щитовидной рамки-медальона: внешний зубчатый обод из тёмного мокрого сланца #2A363B со сколами, как на эталоне, поверх него — бронзовая окантовка с охристыми гранями и четырьмя кованными шипами, внутри — тёмное углублённое поле #141E22. Нижний конец рамки сужается в острый зубец, как на эталоне. Череп заполняет поле, корона выступает за верхний край поля, но не за внешний обод. Рамка занимает ~92% высоты, по центру. Свет сверху слева. Без текста, полос, сияния и внешней тени.
```

Запрос к генератору, записанный Codex (`out/prompt.md`):

### Промпты image_gen

#### great_boss.png

```text
Create one original game UI sprite for the Soulmarked stage badge: an isolated “Great Boss” crowned skull. Square 1024 × 1024 PNG, genuinely transparent background with an actual alpha channel and fully transparent exterior. Use ref_great_boss_medallion.png solely as a reference for the chunky hand-painted, bevelled dark-fantasy rendering and the pronounced fang shapes. Use ref_existing_skulls_do_not_copy.png as a reference for the matching faceted icon style and as a comparison for a clearly distinct silhouette. Create a new skull design.

One head-on, hornless skull of light warm bone (#E6DABB) with large deep dark eye sockets and a distinct lower jaw with large fangs. Put a massive darkened bronze crown across the forehead, with broad bevels catching ochre highlights (#B07A30), exactly five large sharply pointed crown teeth, a wide continuous forehead band, and one small muted red stone centered on that band. Make all five points easy to count. The crown and skull should have simple, thick volumes and an immediately distinct silhouette at 24–32 pixels. Light from upper left. Use the same restrained, hand-painted dark-fantasy icon style as the references, with a few broad faceted planes and crisp edges.

Center the complete silhouette, filling approximately 88% of the square along its longest dimension. Keep every edge inside the canvas. No other objects, text, backing plate, frame, horns, glow, particles, drop shadow, ground shadow, or rendered checkerboard. All pixels outside the sprite must be transparent.
```

Эталоны по порядку: `ref_great_boss_medallion.png`, `ref_existing_skulls_do_not_copy.png`. Параметр `transparent_background: true`.

#### great_boss_medallion.png

```text
Finish the Soulmarked Great Boss shield medallion as a single game UI sprite on a 1024 × 1536 portrait PNG, with a genuine alpha channel and a clean, fully transparent exterior.

Image 1 (great_boss.png) is the authoritative appearance of the crowned skull. Keep this same front-facing skull, including its cheeks, sockets, pale warm bone (#E6DABB), four main fangs, darkened bronze crown with exactly five pointed teeth, wide forehead band, and centered muted red stone. Preserve its proportions, colors and upper-left lighting. Scale uniformly if needed. Image 2 is the medallion draft to refine. Image 3 (ref_great_boss_medallion.png) shows the chipped slate and pointed lower silhouette of the intended shield in the left-hand portion only.

Correct the layering at the top of the draft. The top boundary of the recessed dark field and its bronze trim must visibly run BEHIND the five crown teeth. Lower this interior boundary enough that the crown teeth overlap it, rising in front of it and over the slate surface. Leave enough dark slate above the tips so the crown stays completely inside the outer slate silhouette. The trim should visibly disappear where the crown occludes it and reappear beside it. Do not cover or clip any crown teeth. Keep the crowned skull large within the shield.

Keep the single pointed shield structure, thick jagged chipped dark wet slate outer rim (#2A363B), recessed field (#141E22), and thin dark bronze trim with ochre bevels (#B07A30) and exactly four forged spikes, two on each side. Light the frame from upper left. Center the full shield at approximately 92% of the portrait height with clear margins on all sides. Cut out the silhouette cleanly to true transparency with no haze, glow, exterior shadow, particles, opaque backdrop, checkerboard, lettering, digits, or status bars.
```

Эталоны по порядку: `out/great_boss.png`, промежуточный медальон, `ref_great_boss_medallion.png`. Параметр `transparent_background: true`.

<details>
<summary>Промпт промежуточного медальона, использованного как второй эталон</summary>

```text
Create one portrait game UI sprite for the Soulmarked Great Boss status display: the standalone crowned-skull shield medallion that sits to the left of the boss bars. Portrait canvas exactly 1024 × 1536 (2:3), PNG with a genuine alpha channel and a fully transparent exterior.

Use the first supplied image, great_boss.png, as the direct compositing source for the skull. Keep this very same front-facing skull and crown, with the original proportions and silhouette, the same large dark eye sockets, warm pale bone (#E6DABB), faceted cheeks and four main fangs, the dark bronze crown with exactly five tall points, wide forehead band and single muted red stone. Preserve its shapes, colors, and upper-left lighting. Only reposition it and scale it uniformly so it fills the field. The second supplied image, ref_great_boss_medallion.png, is a reference for the overall shield shape and chipped stone finish of the left-hand medallion only.

Build a single shield-shaped medallion behind the skull. The wide outer rim is dark wet slate (#2A363B) with chunky jagged bevels and chipped facets, narrowing at the bottom to one sharp central point. Over the slate, run a thin dark bronze trim with restrained ochre highlights (#B07A30) and exactly four clearly separated forged spikes, two on each side. The recessed solid field inside the shield is dark blue-black (#141E22). Set the crown high so that the points rise above the upper edge of that recessed field while remaining fully inside the outline of the outer slate rim. The fangs should sit above the shield’s lower point. Retain the bold hand-painted faceted treatment, and light the frame from the same upper left as the skull.

Center the complete medallion with clear transparent margins on all sides. Its outer frame fills approximately 92% of the portrait canvas height. No lettering, numbers, bars, meters, additional objects, outer glow, particles, drop shadow, ground shadow, or rendered checkerboard. All pixels outside the medallion silhouette must be transparent.
```

Эталоны по порядку: `out/great_boss.png`, `ref_great_boss_medallion.png`. Параметр `transparent_background: true`.

</details>

Ответы генератора: `exec-0c68c8c8-62e9-402e-b76b-e60b0ba15a2b.png`, `exec-1b9ff649-d5b8-48d7-82ca-28ea934e7265.png`, `exec-60e1b40e-bbcf-4af6-af35-c8ac10c826f4.png`.
