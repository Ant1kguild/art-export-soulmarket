# return_palm_soul

Ладонь метки с отлетающей душой — кнопка «Вернуться». Создано 06.12.2026, OpenAI gpt-image (встроенная генерация изображений через Codex CLI; версию модели инструмент не сообщает). Заглушка в `game/ui/kit/return_button.gd` (`TODO(art): return_palm_soul`). Решение QA2 №29.

## Эталоны

- `game/assets/ui/icons/squad_mark_level_2x.png`
- `game/assets/ui/icons/currency_souls_2x.png`

## Обработка

Рисунок 1024×1024 обрезается по контуру с полем 3 % и уменьшается Lanczos до 112×112 (@2x, 56 pt) и 56×56 (@1x). Проверен в 24 pt.

## Запрос и ответ генератора (дословно из `out/prompt.md` задания)

# Return Palm Soul

- **Model:** OpenAI ImageGen (built-in tool; exact backend model ID was not exposed).
- **Date:** 2026-12-06

## Exact prompt

```text
Create exactly one square 1024 × 1024 dark-fantasy game UI icon with a fully transparent background and real alpha. Use the first reference, squad_mark_level_2x.png, for the identity and shape of the Marked One's hand and its circular palm seal, and match its hand-painted rendering closely. Use the second reference, currency_souls_2x.png, for the luminous pale-blue ribbon of soul energy.

Show a large, open stone-and-bone hand facing straight toward the viewer, with chunky upright fingers, the thumb on the viewer's left, and a short wrist. Keep the palm broad and dominant. In the center of the palm paint one distinct circular glowing seal, ochre #E0A030 with a warm #F2E8A0 glow. From the palm, a single compact soul wisp lifts upward and slightly right in one short, broad curl, with a bright pale cold blue-white #CFE7FF body inspired by the currency reference. Let it emerge beside the upper-right edge of the seal so that both the ring and the wisp read separately. Keep the wisp away from the fingertips, preserving the recognizable open-hand silhouette. The wisp is the only blue luminous element.

Match the references' game icon style: hand-painted, chunky faceted weathered stone and bone, matte painterly texture, soft upper-left light, and a thin dark outline approximately 2 px when scaled to 128 px. Use bone cream, ochre, dark slate and muted cold blue-green stone. Favor large shapes and clear value separation so the palm, seal and bright wisp remain readable at 24 × 24. Fill the canvas with a compact centered silhouette and a small transparent margin on every side. No scene, no frame, no text, no drop shadow, no sparks, no haze, and no painted checkerboard.
```

Стиль-преамбула, приложенная ко всем запросам: рисунок интерфейса как у эталонных значков кита, гранёный потёртый камень и кость, мягкий свет слева сверху, тёмная обводка около 2 px при 128 px, матовая живопись, без текста, рамки и тени, палитра кость, охра `#E0A030`, тёмный сланец, сине-зелёный камень, тёплый свет `#F2E8A0`; фон прозрачный.
