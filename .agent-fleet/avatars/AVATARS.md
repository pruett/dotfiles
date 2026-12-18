# Fleet avatars

The one avatar style for every bot in Kevin's fleet, on every platform (Grokbot, Devin, local
harnesses): a 16-bit console pixel-art portrait of the bot's namesake, a Shoulders of Giants figure
(see `../naming.md`), dithered and locked to a
64×64 grid. New bots get their avatar from this page.

## How to make one

Each bot makes its own: paste its prompt (in `setup/grokbot.md` or `setup/devin.md`, generated
from `fleet.ts`) into the bot's chat, and set the image it returns as the bot's avatar. Optional
finishing step below if a result isn't crisp enough.

## Prompt

<!-- fleet:avatar-prompt -->
```text
Make your profile avatar: a square 1:1 retro 16-bit console pixel-art portrait of [NAME], drawn from his best-known portraits and rendered as a living person. True 64×64 pixel grid with big visible square pixels, a strict 12-color palette, heavy ordered (Bayer 4×4) dithering for all shading, skin tones and the background, crisp hard pixel edges, no anti-aliasing, no blur, no smooth gradients. Slightly oversized head, big expressive eyes, [EXPRESSION], friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background: a dithered vertical gradient from [COLOR A] at the top to [COLOR B] at the bottom. No text, no logos, no props.

[FACE]
```
<!-- /fleet:avatar-prompt -->

- `[NAME]`: the namesake, e.g. `Turing`.
- `[EXPRESSION]`: the expression from the bot's Face column, e.g. `gentle shy smile`.
- `[COLOR A]`, `[COLOR B]`: the bot's two background colors.
- `[FACE]`: the bot's whole Face line. If the model refuses the real name, drop the name and keep
  the description.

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

