# ui-title-banner

Создано Codex ImageGen (`image_gen.imagegen`) через codex-cli 0.171.0 29.11.2026 по разбору UI/UX S01d. Модель инструмент не сообщил. Эталоны — в `provenance.json`, поле `refs`.

## Задание Codex

```text
Use your image generation tool. Attached image ref.webp is the reference "Return" window of the mobile game Soulmarked (dark fantasy, hand-painted, matte, top-left light). At the very top there is a hanging dark-blue cloth banner with a frayed bottom edge and stitched seams that carries the title.
Task: paint only that cloth banner as an empty UI asset for a title: a wide horizontal hanging banner of worn dark slate-blue cloth, stitched hem at the top, slightly frayed and torn bottom edge with two short tails at the lower corners, folds only near the ends so the middle stays calm and even for text.
Requirements: front view, no perspective, truly transparent background (PNG with alpha), no text, no symbols, no rope or pole, no outer shadow. Aspect about 5:1 (for example 1500×300), same painterly style and colors as the reference.
Save the final image as out/title_banner.png (PNG with transparency) in the current directory. Then write out/prompt.md with the exact image prompt and the model/tool name, and reply with the file path.
```

## Запрос к генератору (отчёт Codex)

# Soulmarked title banner

Tool used: OpenAI built-in ImageGen (`image_gen.imagegen`), with `transparent_background: true` and `ref.webp` as the visual reference. The tool did not expose a model ID.

## Exact prompt

```text
Paint one isolated, blank cloth title banner for the Soulmarked dark-fantasy mobile game UI. Use ref.webp as a visual reference for the painted dark-blue cloth at the very top of the Return window. Paint just a new empty piece of cloth with that material, palette and lighting.

Show the complete banner straight-on and flat at eye level, with no perspective. The silhouette is an extremely wide, shallow horizontal strip, approximately five times as wide as it is tall including the tails. Center the strip with a small clear margin at both side edges and plenty of transparent room above and below if the canvas is taller than the banner. Keep all edges and threads inside the canvas. Give the banner a narrow sewn top hem with small muted stitches, a slightly irregular and lightly frayed torn lower edge, and two short cloth tails formed by the two lower corners. Keep the tails close to the bottom edge and part of the same cloth. Paint shallow folds only at the left and right ends. Leave the middle two-thirds broad, calm, dark and even, with a very subtle canvas weave so a title can be added in the UI.

Match the reference's hand-painted matte finish, worn dark slate-blue and deep desaturated navy, cool fabric shadows and low-key light from the upper left. A few subdued warm thread highlights can pick out the upper-left stitching. The cloth should read as rough, supple fabric.

Export a clean cutout on a genuinely transparent background with alpha around the entire silhouette and between edge fibers. No lettering, symbols, ornament, rope, pole, grommets, frame, other objects, background pixels, drop shadow, outer shadow or glow.
```
