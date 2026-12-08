# ash_wind

Текстура пепельного ветра (И-4). Создано 06.12.2026, OpenAI gpt-image (встроенная генерация изображений через Codex CLI; версию модели инструмент не сообщает). `art-direction-r2.md` И-4; тёплый серый, без красного.

## Эталоны

- `game/assets/ui/icons/number_soul_trail_2x.png (только как образец мягкого света)`

## Обработка

Рисунок 2048×1024 с мягкой альфой, бесшовный по горизонтали (шов сглажен Codex). Для масштабирования лента утраивается по ширине, уменьшается Lanczos и вырезается средняя треть, чтобы шов остался бесшовным: 512×256 (@2x) и 256×128 (@1x). Движение — кодом.

## Запрос и ответ генератора (дословно из `out/prompt.md` задания)

# Ash wind texture

- Date: 2026-12-06
- Model: OpenAI ImageGen (built-in image generation tool; model version not exposed)
- Style reference: `number_soul_trail_2x.png`

## Exact prompt

Create one 2048 × 1024 (2:1 landscape) RGBA texture for a horizontally looping dark fantasy game wind overlay. Use the supplied soul-trail icon only as a style reference for its hand-painted brushwork, matte surface, soft tapered strokes, upper-left lighting and subtly dark contours. Fill the canvas evenly with drifting ash and dust: numerous dispersed fine floating particles, small pale and charcoal flecks, fine horizontal wind streaks, and several soft, faint smoky wisps. Keep all streaks mostly horizontal and the distribution even across the canvas, with no central motif or large focal point. Match the reference’s dark-fantasy game UI rendering, with subtle weathered stone and bone facets and thin dark contours at the fleck scale, softened into the transparency so there are no hard shapes. The dominant midtone is warm grey #8A8580. Use soft pale bone cream and warm glow #F2E8A0, charcoal and dark slate, with very restrained weathered ochre #E0A030 and cold blue-green undertones. The background must be fully transparent with a real alpha channel and the ash, dust, and wisps must use graded partial alpha with feathered edges. Ensure the texture wraps horizontally across the entire composition; the left and right columns should match exactly, with no faded-out margins or border. No blood, red, hard silhouettes, frame, text, or drop shadow. Output only the texture.

The tool was called with transparent background enabled. The generated RGBA image was resampled to 2048 × 1024 and its horizontal edges were blended in premultiplied alpha. Near-zero alpha was cleared.

Стиль-преамбула, приложенная ко всем запросам: рисунок интерфейса как у эталонных значков кита, гранёный потёртый камень и кость, мягкий свет слева сверху, тёмная обводка около 2 px при 128 px, матовая живопись, без текста, рамки и тени, палитра кость, охра `#E0A030`, тёмный сланец, сине-зелёный камень, тёплый свет `#F2E8A0`; фон прозрачный.
