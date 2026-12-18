# Fleet avatars

The one avatar style for every bot in Kevin's fleet, on every platform (Grokbot, Devin, local
harnesses): a black-and-white 16-bit console pixel-art portrait of the bot's namesake, a Shoulders of Giants figure
(see `../naming.md`), dithered and locked to a
64×64 grid. New bots get their avatar from this page.

## How to make one

Each bot makes its own: paste its prompt (in `setup/grokbot.md` or `setup/devin.md`, generated
from `fleet.ts`) into the bot's chat, and set the image it returns as the bot's avatar. Optional
finishing step below if a result isn't crisp enough.

## Prompt

<!-- fleet:avatar-prompt -->
```text
Make your profile avatar: a square 1:1 retro 16-bit console character portrait of [NAME]. [REFERENCE] Render him as a living person. True low-resolution pixel art on a 64×64 grid, each pixel a large visible square block. 1-bit: pure black and white only, no grays and no color. Heavy ordered (Bayer 4×4) dithering everywhere, with the crosshatch dot pattern clearly visible: every midtone of skin, hair, beard and clothing is a black-and-white dither pattern, never a solid fill. Crisp hard pixel edges, no anti-aliasing, no blur, no fine detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, [EXPRESSION], friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background is a dithered vertical gradient from white at the top to near-black at the bottom, dithered across its full height. No text, no logos, no props.

[FACE]
```
<!-- /fleet:avatar-prompt -->

- `[NAME]`: the namesake, e.g. `Alan Turing`.
- `[REFERENCE]`: "Base his face on this reference image (<what it is>): <URL>. Match hairstyle,
  beard, headwear, face shape and expression." When a figure has no usable public-domain or CC
  image, it says instead: "There is no reference image: draw his face from the description below."
  At 64×64 in black and white, the words carry most of the likeness anyway.
- `[EXPRESSION]`: the expression from the bot's Face column, e.g. `gentle shy smile`.
- `[FACE]`: the bot's whole Face line. If the model refuses the real name, drop the name and keep
  the description.

All avatars are pure black and white (1-bit, dithered), so the set reads as one family; the faces
tell them apart.

## Finishing step

Downscale to 64×64 with box sampling, reduce to black and white with Bayer 4×4 ordered dithering,
then upscale to 1024×1024 with nearest-neighbor:

```sh
python3 ~/.dotfiles/.agent-fleet/avatars/pixelate.py generated.png turing.png   # needs Pillow
```

## Roster

<!-- fleet:avatars -->
| Bot | Role | Face | Reference image |
|---|---|---|---|
| Franklin | chief-of-staff | Benjamin Franklin (older): balding crown with long gray hair to the shoulders, small round spectacles, soft round face, kind amused half-smile | [Joseph Siffrein Duplessis, c. 1785](https://upload.wikimedia.org/wikipedia/commons/8/87/Joseph_Siffrein_Duplessis_-_Benjamin_Franklin_-_Google_Art_Project.jpg) (Public domain) |
| Socrates | shaper | Socrates: bald domed head, wide snub nose, bushy curly gray beard, bulging curious eyes, wry questioning smile | [Marble bust, Louvre](https://upload.wikimedia.org/wikipedia/commons/a/a4/Socrates_Louvre.jpg) (Public domain) |
| Aristotle | tech-lead | Aristotle: short curly hair, close-trimmed beard, furrowed thoughtful brow, composed confident expression | [Marble bust after Lysippos, Palazzo Altemps](https://upload.wikimedia.org/wikipedia/commons/a/ae/Aristotle_Altemps_Inv8575.jpg) (Public domain) |
| Archimedes | builder | Archimedes: wild gray hair and beard, wide excited eyes, big "Eureka!" grin | [Domenico Fetti, 1620](https://upload.wikimedia.org/wikipedia/commons/e/e7/Domenico-Fetti_Archimedes_1620.jpg) (Public domain) |
| Turing | verifier | Alan Turing: dark side-parted hair, clean-shaven, thick eyebrows, gentle shy smile | [Photograph, 1951](https://upload.wikimedia.org/wikipedia/commons/c/ce/Alan_turing_header.jpg) (Public domain) |
| Darwin | fleet-coach | Charles Darwin (older): bald crown, huge bushy white beard, heavy brows, kind deep-set eyes | [Photograph, Life and Letters frontispiece](https://upload.wikimedia.org/wikipedia/commons/2/2e/Charles_Darwin_seated_crop.jpg) (Public domain) |
| Edison | hill-climber | Thomas Edison: swept-back gray hair, clean-shaven, strong brow, determined half-smile | [Photograph, Library of Congress](https://upload.wikimedia.org/wikipedia/commons/9/9d/Thomas_Edison2.jpg) (Public domain) |
| Herodotus | scribe | Herodotus: short curly dark hair, full curly beard, attentive thoughtful gaze, slight smile | [Marble bust, The Met](https://upload.wikimedia.org/wikipedia/commons/6/6d/Marble_bust_of_Herodotos_MET_DT11742_%28cropped%29.jpg) (CC0) |
| Pythagoras | analyst | Pythagoras: long wavy gray hair and long flowing beard, calm wise eyes, serene expression | [Roman marble bust](https://upload.wikimedia.org/wikipedia/commons/e/e0/Pythagoras_in_the_Roman_Forum%2C_Colosseum.jpg) (Public domain) |
| Hammurabi | lintsmith | Hammurabi: long braided Babylonian beard, tall rounded royal cap, stern composed face | [Code of Hammurabi stele relief, Louvre](https://upload.wikimedia.org/wikipedia/commons/9/98/F0182_Louvre_Code_Hammourabi_Bas-relief_Sb8_rwk.jpg) (CC BY 3.0 (Rama, Wikimedia Commons)) |
| Gutenberg | merger | Johannes Gutenberg: long forked beard, fur-trimmed cap, serious steady gaze | [Posthumous copper engraving](https://upload.wikimedia.org/wikipedia/commons/3/33/Gutenberg.jpg) (Public domain) |
| Euclid | prover | Euclid: long gray beard, receding hair, calm focused eyes, faint smile | [Italian painting, Google Art Project](https://upload.wikimedia.org/wikipedia/commons/7/73/Italian_-_Euclid_-_Google_Art_Project.jpg) (Public domain) |
<!-- /fleet:avatars -->

