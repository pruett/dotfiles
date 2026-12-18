# Fleet avatars

The one avatar style for every bot in Kevin's fleet, on every platform (Grokbot, Devin, local
harnesses): a 16-bit console pixel-art portrait of the bot's namesake, a Shoulders of Giants figure
(see `../naming.md`), dithered and locked to a
64×64 grid. New bots get their avatar from this page.

## How to make one

1. Find a clear, front-facing reference image of the figure (a photo, or for older figures a
   well-known painting or bust) and attach it to the image model (Nano Banana).
2. Paste the prompt below, filling in the 4 placeholders from the bot's row in the roster.
3. Run the finishing step on the result. Image models never fully commit to the grid; this forces it.

## Prompt

<!-- fleet:avatar-prompt -->
```text
Square 1:1 avatar. Retro 16-bit console character portrait of [NAME], modeled on the attached reference image (match hairstyle, beard, headwear, face shape and expression), rendered as a living person even if the reference is a bust or painting. True low-resolution pixel art on a 64×64 grid, each pixel a large visible square block. Strict 12-color palette. Heavy ordered (Bayer 4×4) dithering for all shading, skin tones and the background gradient, with no smooth gradients anywhere. Crisp hard pixel edges, no anti-aliasing, no blur, no fine detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, [EXPRESSION], friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background is a dithered two-color vertical gradient from [COLOR A] at the top to [COLOR B] at the bottom. No text, no logos, no props.

[FACE]
```
<!-- /fleet:avatar-prompt -->

- `[NAME]`: the namesake, e.g. `Turing`.
- `[EXPRESSION]`: the expression from the bot's Face column, e.g. `gentle shy smile`.
- `[COLOR A]`, `[COLOR B]`: the bot's two background colors.
- `[FACE]`: the bot's whole Face line. If the model refuses the real name, drop the name from the
  prompt and keep the photo and description.

Each bot gets its own background pair, so the set reads as a family but no two avatars match.

## Finishing step

Downscale to 64×64 with box sampling, reduce to 12 colors with Bayer 4×4 ordered dithering, then
upscale to 1024×1024 with nearest-neighbor:

```sh
python3 ~/.dotfiles/.agent-fleet/avatars/pixelate.py generated.png turing.png   # needs Pillow
```

## Roster

Backgrounds belong to the role, so they carried over from the earlier tennis avatars.

<!-- fleet:avatars -->
| Bot | Role | Background (top → bottom) | Face |
|---|---|---|---|
| Franklin | chief-of-staff | Mint → teal | Benjamin Franklin (older): balding crown with long gray hair to the shoulders, small round spectacles, soft round face, kind amused half-smile |
| Socrates | shaper | Coral → red | Socrates: bald domed head, wide snub nose, bushy curly gray beard, bulging curious eyes, wry questioning smile |
| Aristotle | tech-lead | Sky blue → indigo | Aristotle: short curly hair, close-trimmed beard, furrowed thoughtful brow, composed confident expression |
| Archimedes | builder | Peach → orange | Archimedes: wild gray hair and beard, wide excited eyes, big "Eureka!" grin |
| Turing | verifier | Ice blue → violet | Alan Turing: dark side-parted hair, clean-shaven, thick eyebrows, gentle shy smile |
| Darwin | fleet-coach | Lime → green | Charles Darwin (older): bald crown, huge bushy white beard, heavy brows, kind deep-set eyes |
| Edison | hill-climber | Tangerine → red | Thomas Edison: swept-back gray hair, clean-shaven, strong brow, determined half-smile |
| Herodotus | scribe | Sage → green | Herodotus: short curly dark hair, full curly beard, attentive thoughtful gaze, slight smile |
| Pythagoras | analyst | Gold → amber | Pythagoras: long wavy gray hair and long flowing beard, calm wise eyes, serene expression |
| Hammurabi | lintsmith | Electric blue → cyan | Hammurabi: long braided Babylonian beard, tall rounded royal cap, stern composed face |
| Gutenberg | merger | Lavender → purple | Johannes Gutenberg: long forked beard, fur-trimmed cap, serious steady gaze |
| Euclid | prover | Frost white → pale blue | Euclid: long gray beard, receding hair, calm focused eyes, faint smile |
<!-- /fleet:avatars -->

Add the reference image link here when you make each avatar, so it can be regenerated the same way.
