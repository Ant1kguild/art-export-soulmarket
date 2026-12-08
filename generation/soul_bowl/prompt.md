# soul_bowl

Каменная чаша душ, полная и пустая. Создано 06.12.2026, OpenAI gpt-image (встроенная генерация изображений через Codex CLI; версию модели инструмент не сообщает). Решение QA2 `art-direction-r2.md` §3 «Гнездо-чаша душ», r3 «Чаша крупная». Душа в полной чаше нарисована внутри; если код кладёт `currency_souls` сам, брать `soul_bowl_empty`.

## Эталоны

- `docs/ui/baseline/screens/return.webp (чаша, вырезка 160,380–660,620)`
- `game/assets/ui/icons/currency_souls_2x.png`

## Обработка

Лист 2048×1024 делится пополам; обе чаши обрезаются по общей рамке (чтобы стояли одинаково) и вписываются в холст. `soul_bowl_{full,empty}_{1x,2x,3x}` — холст 44×40 pt (88×80 и 132×120), чаша прижата к низу, над ней место для узла `currency_souls`. `soul_bowl_big_*_{2x,3x}` — ширина 130 pt (260 и 390 px) по пропорции чаши для окна «Возвращение». Вырезка по контуру из эталона не годится (в нём душа, туман и фон), поэтому чаша перерисована генерацией по вырезке как эталону.

## Запрос и ответ генератора (дословно из `out/prompt.md` задания)

# Soul bowl

Date: 2026-12-06

Image generator: OpenAI ImageGen (`image_gen` built-in tool). The tool does not report a model version.

## Exact prompt

```text
Create one production sprite sheet for a dark-fantasy game UI, 2048 × 1024 px, with two side-by-side 1024 × 1024 cells on a genuinely transparent RGBA canvas. Image 1 (bowl_ref.png) is the geometry and material reference for the bowl only. Image 2 (currency_souls_2x.png) is the soul-knot and icon finish reference. Draw the same shallow, wide carved stone bowl twice in the same position, size and slightly elevated three-quarter view: a chipped elliptical rim, deep enough to cradle the knot, chunky uneven angular facets, and a broad slanted slate exterior closely matching Image 1. Simplify the facets into large, legible masses. Center each bowl horizontally, align their bases and rims between cells, and center the overall pair vertically with generous clear space and no clipping. Make the bowls fill most of their cells' width so the states are instantly readable at 44 × 40 pixels per frame.

LEFT CELL: the bowl contains a single cold blue-white soul knot modeled closely on Image 2, a rounded luminous blue mass with a clean pale ribbon curling through it. The upper third of the soul rises above the rear rim, and the foreground rim occludes its lower portion. The soul casts a restrained #CFE7FF cold glow along the rim.
RIGHT CELL: the identical empty stone bowl with a thin, faint cold haze confined to its interior bottom. Its basin is clearly visible.

Match the hand-painted game icon style: matte painterly finish, weathered grey and blue-green slate in broad facets, soft upper-left light, restrained bone-cream and ochre #E0A030 highlights with a hint of warm #F2E8A0 in the lit stone, and a thin dark contour equivalent to about 2 px at 128 px. Keep reflected soul light cold. Preserve identical silhouettes, chipped edges, and exterior facets between frames, as if switching the state of a single game sprite. Fully transparent negative space. No scenery, floor, table, text, frame, divider, drop shadow, or external glow.
```

Стиль-преамбула, приложенная ко всем запросам: рисунок интерфейса как у эталонных значков кита, гранёный потёртый камень и кость, мягкий свет слева сверху, тёмная обводка около 2 px при 128 px, матовая живопись, без текста, рамки и тени, палитра кость, охра `#E0A030`, тёмный сланец, сине-зелёный камень, тёплый свет `#F2E8A0`; фон прозрачный.
