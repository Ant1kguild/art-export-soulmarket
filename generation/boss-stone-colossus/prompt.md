# boss-stone-colossus

Создано Codex ImageGen (`image_gen.imagegen`) через codex-cli 0.171.0 29.11.2026 по разбору UI/UX S01d. Модель инструмент не сообщил. Эталоны — в `provenance.json`, поле `refs`.

## Задание Codex

```text
Use your image generation tool. Attached image ref.webp is the reference "daily boss" battle screen of the mobile game Soulmarked (dark fantasy, hand-painted, matte, top-left light).
Task: paint the boss from the reference — a giant stone colossus of cracked rock with glowing orange fissures, striding forward, arms hanging with huge stone fists — as a standalone game sprite.
Requirements: the colossus alone, full figure from head to feet, three-quarter front view like the reference, truly transparent background (PNG with alpha), no landscape, no ground, no text, no UI. Same painterly style, palette and light as the reference. Portrait canvas 3:4, the figure fills about 90% of the height.
Save the final image as out/stone_colossus.png (PNG with transparency) in the current directory. Then write out/prompt.md with the exact image prompt you sent to the image tool and the model/tool name, and reply with the file paths.
```

## Запрос к генератору (отчёт Codex)

# Stone colossus image prompt

Image tool `image_gen.imagegen` (built-in OpenAI image generation). The tool does not expose a model identifier.

Reference image `ref.webp`. The tool received `transparent_background: true`.

```text
Paint the stone colossus in the supplied Soulmarked daily-boss screenshot as a standalone 2D game sprite. Match the boss design, three-quarter front angle, slightly low viewpoint, and heavy forward stride. At image left, the near leg strides toward the viewer. At image right, the other leg trails behind. Both arms hang low, with the elbows and huge loosely clenched stone fists hanging close to the body. Keep the small, stern, carved humanoid head, broad layered chest and shoulders, and massive slabs of fractured stone. Reconstruct the tips and soles of both feet where grass hides them in the reference.

Use a hand-painted matte dark-fantasy treatment with visible broad brushwork on the rock facets. Match the reference's muted warm gray and charcoal stone, cool slate shadows, and soft ochre light from the upper left. Put narrow orange light deep in a few prominent cracks in the shoulder, chest, and near leg. Keep the glow within the stone.

Frame the entire head-to-toe figure on a 3:4 portrait canvas. Its height should be about 90% of the canvas, with a generous, even border of empty space on the left and right. Keep the silhouette inside the central 86% of the canvas width by keeping the hanging arms close to the torso. Every knuckle, elbow, and toe must fit clearly inside the frame. Maintain clean, softly antialiased edges with no colored halo. The background and gaps between limbs must be fully transparent alpha. Include only the colossus. No ground or cast shadow, no scenery, no debris or effects outside the silhouette, no text, and no interface.
```
