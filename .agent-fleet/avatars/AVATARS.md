# Fleet avatars

The one avatar style for every bot in Kevin's fleet, on every platform (Grokbot, Devin, local
harnesses): a 16-bit console pixel-art portrait of the bot's namesake, dithered and locked to a
64×64 grid. New bots get their avatar from this page.

## How to make one

1. Find a clear, front-facing reference photo of the person and attach it to the image model
   (Nano Banana).
2. Paste the prompt below, filling in the 4 placeholders from the bot's row in the roster.
3. Run the finishing step on the result. Image models never fully commit to the grid; this forces it.

## Prompt

```text
Square 1:1 avatar. Retro 16-bit console character portrait of [NAME], modeled on the attached reference photo (match hairstyle, headband or accessories, face shape and expression). True low-resolution pixel art on a 64×64 grid, each pixel a large visible square block. Strict 12-color palette. Heavy ordered (Bayer 4×4) dithering for all shading, skin tones and the background gradient, with no smooth gradients anywhere. Crisp hard pixel edges, no anti-aliasing, no blur, no fine detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, [EXPRESSION], friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background is a dithered two-color vertical gradient from [COLOR A] at the top to [COLOR B] at the bottom. No text, no logos, no props, no sports gear.

[FACE]
```

- `[NAME]`: the namesake, e.g. `Djokovic`.
- `[EXPRESSION]`: the expression from the bot's Face column, e.g. `wide confident smile`.
- `[COLOR A]`, `[COLOR B]`: the bot's two background colors.
- `[FACE]`: the bot's whole Face line. If the model refuses the real name, drop the name from the
  prompt and keep the photo and description.

Each bot gets its own background pair, so the set reads as a family but no two avatars match.

## Finishing step

Downscale to 64×64 with box sampling, reduce to 12 colors with Bayer 4×4 ordered dithering, then
upscale to 1024×1024 with nearest-neighbor:

```sh
python3 ~/.dotfiles/.agent-fleet/avatars/pixelate.py generated.png djokovic.png   # needs Pillow
```

## Roster

| Bot | Platform | Background (top → bottom) | Face | Reference photo |
|---|---|---|---|---|
| Sampras | Grokbot | Mint → teal | Pete Sampras: short dark wavy hair, heavy dark eyebrows, olive skin, calm closed-mouth half-smile, composed eyes | |
| McEnroe | Grokbot | Coral → red | John McEnroe (young): shaggy curly reddish-brown hair, intense narrowed eyes, one eyebrow raised, mouth open mid-protest | |
| Murray | Grokbot | Sage → green | Andy Murray: short dark brown hair, scruffy stubble, deadpan expression, one eyebrow slightly raised | |
| Năstase | Grokbot | Gold → amber | Ilie Năstase (1970s): mop of dark curly hair, sideburns, mischievous wink and grin | |
| Federer | Devin | Sky blue → indigo | Roger Federer: neat short brown hair, light stubble, defined jaw, warm relaxed smile, kind brown eyes | |
| Alcaraz | Devin | Peach → orange | Carlos Alcaraz: young face, short dark curly hair, thick dark eyebrows, huge bright toothy grin | |
| Djokovic | Devin | Ice blue → violet | Novak Djokovic: short dark hair swept up, slim face, light stubble, focused eyes, wide confident smile | [photo](https://www.generalatlantic.com/wp-content/uploads/2026/06/Novak-16.jpg) |
| Agassi | Devin | Lime → green | Andre Agassi: shaved bald head, light stubble, big warm grin, bright eyes | |
| Nadal | Devin | Tangerine → red | Rafael Nadal: shoulder-length dark hair, strong eyebrows, determined focused stare, small smile | |
| Roddick | Devin | Electric blue → cyan | Andy Roddick: short spiky brown hair, cocky lopsided smirk | |
| Laver | Devin | Lavender → purple | Rod Laver (1960s): short ginger hair, freckles, thin face, prominent nose, gentle smile | |
| Borg | Devin | Frost white → pale blue | Björn Borg (1970s): long straight blond hair, light blond beard, calm icy blue eyes, serene expression | |

Add the reference photo link here when you make each avatar, so it can be regenerated the same way.
