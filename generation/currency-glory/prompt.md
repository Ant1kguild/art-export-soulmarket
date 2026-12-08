# currency-glory

Значок валюты «Слава» в манере душ, золота и кристаллов (замечание владельца W6). Создано Codex ImageGen 04.12.2026, код обрезает прозрачные поля и уменьшает до 128×128 и 64×64. Первый ответ со звездой отклонён, второй сделан по нему.

Эталоны: значки `currency_gold`, `currency_souls`, `currency_crystals`, `currency_market_coins`.

## Отклонённый запрос

# Image generation requests

## Request 1

Tool: `image_gen__imagegen` (built-in image_gen)

Settings

- `transparent_background: true`
- `referenced_image_paths` in order
  1. `glory/row.png`
- `num_last_images_to_include` omitted

Exact prompt

```text
Use case: stylized-concept
Create exactly one standalone currency icon sprite for GLORY, the currency won in arena duels. Output a square 1024 × 1024 PNG with genuine transparent alpha. Image 1 (row.png) is a style reference showing the four existing game currencies. Create a fifth icon in the same hand-painted matte style, with broad bevels, the same visual weight and roundness, and light from the upper left. Output only the new icon.
Center a closed, compact, circular laurel wreath of warm aged gold (#E0A53A highlights and #8A5A22 shades). The silhouette is as wide as it is tall and fills about 90% of the canvas. Build the wreath with a few very thick overlapping leaves, at most six per side, each at least 12% of the canvas width. Inside the wreath, place one large faceted ruby-red gem in the shape of an upright five-pointed star with blunt, broad points. Use #D4503F for the gem and #F08A7A for a light facet. The gem fills the opening, with a thin dark separation from the wreath. Keep both forms clear at 26 pixels. No thin stems, ribbon, text, numbers, backing plate, outline grid, cast shadow, glow, or backdrop. Transparent alpha all around the outer silhouette.
```

## Request 2

Tool: `image_gen__imagegen` (built-in image_gen)

Settings

- `transparent_background: true`
- `referenced_image_paths` in order
  1. `glory/row.png`
- `num_last_images_to_include` omitted

Exact prompt

```text
Use case: stylized-concept
Create one standalone GLORY currency sprite for a game, referencing Image 1 (row.png) for the painted matte texture, broad bevels, visual weight, and upper-left lighting. Render a centered, front-facing circular laurel wreath in aged warm gold (#E0A53A lights, #8A5A22 shades) around a single large faceted ruby-red star gem (#D4503F, with a #F08A7A highlight facet). The gem has exactly five broad, blunt points and nearly fills the wreath opening, leaving a narrow dark gap. Render the wreath as a single row of exactly five oversized, thick, overlapping leaves on each side, ten leaves total. Each leaf is at least 12% of the canvas width. The uppermost pair overlap at twelve o’clock and the lowest pair overlap at six o’clock, making the gold ring visibly closed and the overall silhouette round, as wide as it is tall. Use broad simple surfaces that read at 26 pixels. The standalone icon should fill about 90% of a 1024 × 1024 square PNG on true transparent alpha, with transparent margin all around. No additional leaves, thin stems, ribbon, writing, numbers, backing plate, outline grid, cast shadow, glow, or backdrop.
```

## Saved output

Request 2 was selected. The generated PNG was resampled to 1024 × 1024 with macOS `sips`, preserving the alpha channel.

## Принятый запрос

# Image generation request

Tool: `image_gen.imagegen`

Settings

- `transparent_background: true`
- `referenced_image_paths`, in order:
  1. `glory2/row.png`
  2. `glory2/first.png`

Exact prompt

```text
Reference 1 (row.png) shows the existing gold coin, soul orb, crystal, and trade coin. Match their game currency icon style. Reference 2 (first.png) is the GLORY icon draft. Keep its rendering manner, warm gold laurel wreath, and lighting while replacing the center and opening a small gap at the top of the wreath.

Generate ONE standalone currency icon sprite on genuinely transparent alpha, square 1024 x 1024: GLORY, the currency won in arena duels. Same hand-painted matte finish, broad bevels and upper-left light as the references. Subject: the compact warm gold laurel wreath of the draft, open at the top by a small gap, and inside it, instead of the star, a solid heraldic SHIELD of ruby-red enamel (#D4503F, light facet #F08A7A, shade #7E2A20) with a flat top, a pointed bottom, a thin gold rim and one single broad vertical ridge. NO star of any kind, no hammer, no letters, no cross. The shield fills the inside of the wreath with a thin gap. Silhouette about as wide as it is tall, with an empty margin of 4% on every side. Must read at 26 px: at most five thick leaves per side. No text, no plate, no cast shadow, no glow, no background, transparent all around. The open space between the shield and leaves and the gap at the top must also be transparent. Center the complete uncropped icon.
```

The generator returned a 1254 × 1254 PNG. The delivered PNG was resized to 1024 × 1024 with `sips`, preserving alpha.
