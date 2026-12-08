# boss_skull

Медальон черепа босса, 3 состояния трещин. Создано 06.12.2026, OpenAI gpt-image (встроенная генерация изображений через Codex CLI; версию модели инструмент не сообщает). Решение QA2 №10; `art-direction-r2.md` §3 «Медальон черепа».

## Эталоны

- `game/assets/ui/icons/stage_skull.png`
- `game/assets/ui/icons/currency_gold_2x.png`

## Обработка

Лист 3072×1024 делится на три медальона 1024×1024, каждый обрезается по контуру и уменьшается Lanczos до 72×72 (@2x, 36 pt) и 36×36 (@1x). Состояния: `whole` — целый (прогноз «Отряд слабее»), `cracked` — тонкая трещина («Силы почти равны»), `split` — глубокая трещина с охряным светом («Отряд сильнее», «расколот» в офлайн-награде).

## Запрос и ответ генератора (дословно из `out/prompt.md` задания)

# Boss skull medallions

- Model: OpenAI ImageGen (built-in `image_gen` tool, exact model ID unavailable)
- Date: 2026-12-06

## Exact generation prompt

```text
Create one production-ready dark fantasy game UI sprite sheet as a 3072×1024 PNG, exactly 3:1 aspect ratio. Three circular medallions arranged in a single row, centered at (512,512), (1536,512), and (2560,512), each inside its own equal square cell with clear transparent padding. True transparent background (RGBA), with no cast shadow, text, watermarks, labels, separators or extra frames.

Reference image 1, stage_skull.png, defines the stylized skull anatomy and hand-painted rendering. Reference image 2, currency_gold_2x.png, defines the chunky beveled circular socket shape. Paint the socket as chipped, cold blue-green dark slate with a cold edge. Set a weathered cream bone skull, strictly straight-on, inside the socket. Match the reference icons' matte, chunky faceted stone and bone, painterly texture, crisp silhouette, dark fantasy treatment, soft upper-left light and thin dark contour equivalent to 2 px at 128 px icon size.

Start with a single base medallion and duplicate it twice. Keep the circular stone silhouette, ring chips, skull shape, anatomy, placement, eye shading and basic lighting identical across all three. In all states the eye sockets are mostly dark with dim ochre undertones. Modify only the bone where it cracks.
Left: whole skull, absolutely no cracks or glowing streaks.
Middle: one narrow, high-contrast angular fissure from crown to viewer-left eye socket, with a thin leak of warm light. Do not extend the fissure below the eye socket.
Right: same upper crack expanded into a deep, wider jagged split that continues from crown via viewer-left eye through the cheek to the lower edge of the skull, dark cut walls around the ochre-lit inner seam, a few small chips flaking off close to the split within the stone socket. Keep the skull aligned and recognizable.
Use bone cream, ochre #E0A030, dark slate, cool blue-green stone, and warm glow #F2E8A0. Use the crack silhouettes to make all three states distinguishable even in grayscale at 32×32 px per icon. Render each icon at the same scale; use the full 3:1 canvas.
```

The tool received both reference images and was called with `transparent_background: true`.

Стиль-преамбула, приложенная ко всем запросам: рисунок интерфейса как у эталонных значков кита, гранёный потёртый камень и кость, мягкий свет слева сверху, тёмная обводка около 2 px при 128 px, матовая живопись, без текста, рамки и тени, палитра кость, охра `#E0A030`, тёмный сланец, сине-зелёный камень, тёплый свет `#F2E8A0`; фон прозрачный.
