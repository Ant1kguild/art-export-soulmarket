# hud_loading

Кольцо метки (замена костяной дуги hud_loading). Создано 06.12.2026, OpenAI gpt-image (встроенная генерация изображений через Codex CLI; версию модели инструмент не сообщает). Заменяет рисунок из `ui-icons-hud` (запись перенесена сюда). Первая попытка (костяная дуга-рог в камне) отвергнута: не «свет», а предмет; вторая принята.

## Эталоны

- `game/assets/ui/icons/hud_loading_2x.png (прежняя дуга, как описание заменяемого)`

## Обработка

Источник 1024×1024 с альфой. Альфа расширена на ~14 px размытием с усилением (кольцо ≈1,5 раза толще), чтобы читалось в 20 pt и в сером; цвет в ореоле достроен из соседних пикселей. Затем Lanczos до 128×128 (@2x, 64 pt) и 64×64 (@1x). Вращение — кодом, 0,9 с/оборот.

## Запрос и ответ генератора (дословно из `out/prompt.md` задания)

# HUD loading spinner

Model: OpenAI `gpt-image` (built-in image generation, as identified in the source PNG metadata)  
Date: 2026-12-06  
Generation setting: `transparent_background: true`

## Exact prompt

Create one 1024 × 1024 transparent PNG sprite for a hand-painted dark-fantasy game HUD. A single open circular comet trail made entirely of soft warm light. Center the underlying true circle on the canvas, face-on, with an outer diameter around 85% of the square. Place the round glowing head near the upper left and draw the arc counterclockwise down the left side, across the bottom and up the right, ending in a thin, melting, fading tail near the upper right. Leave a clearly open 90-degree gap across the top. The head is a bright, soft, near-white #FFF6C8 blob with smoothly diffused edges. Paint the trail warm #F2E8A0, tapering smoothly in thickness and opacity. Add a narrow, subtle ochre #E0A030 halo that dissipates into genuine transparency. Preserve a clear continuous arc, bright head, and open gap when downsampled to 20 px in grayscale. Use the tactile, painterly restraint and bone-cream and ochre palette of classic dark fantasy HUD artwork, expressed completely through soft luminance gradients and very subtle brush texture. The supplied bone C arc describes the asset being replaced. The new shape should feel emissive and insubstantial throughout. No bone, stone, metal, solid body, facets, hard outline, sparks, text, frame, background fill, checkerboard, or drop shadow. Leave the center, open gap, and surrounding canvas transparent with real alpha. Output one icon.

Стиль-преамбула, приложенная ко всем запросам: рисунок интерфейса как у эталонных значков кита, гранёный потёртый камень и кость, мягкий свет слева сверху, тёмная обводка около 2 px при 128 px, матовая живопись, без текста, рамки и тени, палитра кость, охра `#E0A030`, тёмный сланец, сине-зелёный камень, тёплый свет `#F2E8A0`; фон прозрачный.

Первая попытка (`костяная дуга-рог`): запрос тот же без слов «made purely of soft glowing LIGHT … not faceted stone» и «round glowing head». Результат — гранёный рог из кости, отвергнут.
