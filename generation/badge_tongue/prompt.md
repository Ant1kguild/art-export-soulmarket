# badge_tongue

Каменный язычок жетона душ пути, врезанный в угол плиты валюты. Создано 07.12.2026, OpenAI gpt-image через Codex CLI. Вторая попытка по замечанию критика: первая версия (плоский тёмный прямоугольник) заменена.

## Эталоны

- `game/assets/ui/materials/slate_slab_dark_2x.png` (материал и цвет сланца)
- кадр `sheet3/img/r2-souls.webp` аудита QA2 (плита валюты HUD, как задумано)

## Что нарисовано

Сланец `slate_slab_dark` с объёмом: светлая фаска по верхней грани, тёмная передняя грань с фактурой, тень снизу, сколотый свободный (правый) конец, мелкие сколы на фаске. Левый конец чистый (уходит в плиту). Без золота и охры. 56×20 pt, 9-slice по горизонтали, поля 8 pt.

## Обработка

Рисунок 1792×640 (вторая из двух проб второй попытки; первая попытка — плоский прямоугольник, отвергнута критиком) обрезается по контуру (≈1761×407). Сборка под пропорцию 56:20: левое поле и правый скол (по 8 pt) берутся как есть, середина по ширине сжимается Lanczos без разрывов в стыках. Затем Lanczos до 56×20, 112×40, 168×60. 9-slice по горизонтали: поля 8 pt, середина тянется без шва.

## Запрос и ответ генератора (дословно из `out/prompt.md`)

# Slate badge tongue

- **Date** 2026-12-07
- **Model** OpenAI ImageGen via the built-in `image_gen` tool. The tool does not expose a versioned model ID.
- **Reference** `slate_slab_dark_2x.png` (material and palette)
- **Generation setting** `transparent_background=true`
- **Export** Resampled to 1792 × 640 and cleared residual 1/255 alpha pixels.

## Exact generation prompt

```text
Create one isolated game UI sprite on a genuinely transparent RGBA canvas, intended final dimensions 1792 × 640 (2.8:1). Image 1 is the material reference. Match its dark blue-green slate palette (#1F333B to #2A4048) and subtle hand-painted chiseled texture.

The sprite is a compact, thick, flat horizontal stone tab that looks wedged into the corner of a larger slate slab. Show the tab alone. View it head-on with a slight downward angle so the front face and a clearly visible top face read as solid volume. Run a distinctly lighter chiseled pale slate (#5B7479) top face and bevel along the full top edge, with upper-left illumination and a few small nicks. Keep the dark front face calm and evenly textured throughout its broad horizontal middle, with straight, level top and bottom runs so the center can be horizontally stretched. Add a deep dark contact shadow tucked along the bottom edge and a thin dark outline. Make the left end straight and clean as if buried in the slab. The right end is visibly broken, with a jagged chip, a missing corner in the silhouette, and distinct exposed fracture facets.

Painterly hand-painted dark fantasy game UI. Matte stone. No gold, ochre, gloss, text, glow, extra objects, or background. Fill roughly the whole canvas width, with a small transparent margin on all sides. Compose the visible tab for a 2.8:1 final canvas, even if the native output canvas is taller.
```

Запрос: прозрачная плитка тёмного сланца 2,8:1, светлая верхняя фаска `#5B7479`, тёмная передняя грань, тень по низу, сколотый правый конец, левый конец чистый, середина ровная по горизонтали; без золота, охры, блеска, текста.
