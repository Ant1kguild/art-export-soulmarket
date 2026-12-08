# tutorial_palm

Ладонь метки — указатель обучения. Создано 06.12.2026, OpenAI gpt-image (встроенная генерация изображений через Codex CLI; версию модели инструмент не сообщает). Заглушка `squad_mark_level` в `game/ui/tutorial/tutorial_highlight.tscn` (`TODO(art): tutorial_palm`) заменяется на `tutorial_palm_raised` / `tutorial_palm_pressed`. Решение QA2 №2, №3.

## Эталоны

- `game/assets/ui/icons/combat_marked_palm_2x.png`
- `game/assets/ui/icons/squad_mark_level_2x.png`

## Обработка

Лист 2048×1024 с двумя кадрами делится пополам; каждый кадр обрезается по общему квадрату вокруг ладони и уменьшается Lanczos до 104×104 (@2x, 52 pt) и 52×52 (@1x). Кадр «нажата» смещён и сжат самой генерацией.

## Запрос и ответ генератора (дословно из `out/prompt.md` задания)

# Tutorial palm

- Model: OpenAI ImageGen (built-in `image_gen` tool, model version undisclosed).
- Date: 2026-12-06 (Europe/Warsaw).
- Generation inputs: `combat_marked_palm_2x.png` and `squad_mark_level_2x.png`, with transparent background enabled.
- Final export: scaled uniformly to 2048 × 1024, aligned the two cells, and cleared isolated one-level alpha noise from the background.

## Exact prompt

```text
Create one production-ready 2048 × 1024 transparent PNG sprite sheet for a dark fantasy game UI. Two square 1024 × 1024 frames side by side, one isolated icon per half, each centered in its own cell with ample transparent padding, invisible seam. Match the hand-painted look of the attached combat_marked_palm_2x (dark faceted stone, silhouette and outline) and squad_mark_level_2x (bone and leather facets, palm seal and warm glow). Both are style references; depict a new pointing pose.

Draw the RIGHT hand of the Marked One, palm facing the viewer and tilted roughly 30 degrees on the diagonal, wrist entering from the upper-right, the extended index pointing diagonally down-left, thumb tucked aside and the other three fingers bent loosely so the palm stays visible. Worn leather fingerless glove-gauntlet, partial exposed bone-cream finger segments and charcoal slate, cold blue-green stone-like armor accents, warm ochre #E0A030. Distinct simple round seal embedded in the center of the palm with an ochre rim and warm cream #F2E8A0 light. Keep the seal and the directional index instantly legible at 48 px.

LEFT HALF: calm raised pointing hand, soft restrained light from the seal. RIGHT HALF: the same underlying drawing duplicated as the pressed button state. Translate it subtly down and left within its own cell, scale it down about 4 percent, flex the bent fingers a little closer to the palm, keep the same pointing index, silhouette, leather seams, armor facets and seal position. Make the seal flare noticeably brighter and add one small, thin concentric ring-shaped flash around it, localized to the palm so the silhouette stays clean.

Chunky, broad hand-painted facets, weathered stone and bone, matte painterly texture, soft upper-left light and thin dark contour equivalent to 2 px at 128 px. Clean icon silhouettes. Real transparency everywhere outside silhouettes. No text, labels, frame, divider, drop shadow, background, or ornamental particle scatter.
```

Стиль-преамбула, приложенная ко всем запросам: рисунок интерфейса как у эталонных значков кита, гранёный потёртый камень и кость, мягкий свет слева сверху, тёмная обводка около 2 px при 128 px, матовая живопись, без текста, рамки и тени, палитра кость, охра `#E0A030`, тёмный сланец, сине-зелёный камень, тёплый свет `#F2E8A0`; фон прозрачный.
