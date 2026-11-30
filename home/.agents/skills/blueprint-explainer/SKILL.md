---
name: blueprint-explainer
description: Blueprint look and motion for HyperFrames explainer scenes - dot-grid sheet, one-blue isometric line drawings, exploded diagrams, ink-only charts and counters. Use when a video scene should look "blueprint", "technical drawing", "exploded view" or "makingsoftware / Dan Hollick style", or when writing or reviewing a scene brief in that style.
---

# Blueprint explainer

A design preset for the `hyperframes` skill, in the same form as its `assets/frame-presets/`: [`FRAME.md`](FRAME.md) is the look (tokens, type, furniture, frame treatments, self-audit). This file adds what the presets leave out: the motion, and the brief. Read the `hyperframes` skill first; its workflow, composition contract and checks apply unchanged.

`<SKILLS>` below is the folder that holds this skill and `hyperframes`.

## Build a scene

1. **Adopt the spec.** Copy `<SKILLS>/blueprint-explainer/FRAME.md` to the video project root as `frame.md`; hyperframes' `references/look.md` then treats it as the project's design spec. Done when `frame.md` is the first of `frame.md`, `design.md`, `DESIGN.md` at the root.
2. **Copy the kit** into the project once:
   ```bash
   SK=<SKILLS>/blueprint-explainer
   mkdir -p assets/blueprint assets/fonts assets/vendor
   cp $SK/references/{palette.css,components.css,draw.js,motion.js} assets/blueprint/
   cp $SK/assets/fonts/* assets/fonts/
   cp -n $SK/assets/vendor/gsap.min.js assets/vendor/
   ```
   In `index.html` `<head>`, in order: `assets/vendor/gsap.min.js`, `assets/blueprint/palette.css`, `assets/blueprint/components.css`, `assets/blueprint/draw.js`, `assets/blueprint/motion.js`. `palette.css` declares the font locally (`BPMono`). Done when `check` reports no font or network findings.
3. **Write the brief** with the template below. Done when every layer has a fill, a lift and a callout side, and exactly one part is the accent.
4. **Build the scene** as a sub-composition: copy `examples/exploded-stack/compositions/exploded-stack.html` and replace the drawing block, callouts and beats.
5. **Check and look**: `check --json` (0 errors), then snapshots of the build, the exploded hold and the rest hold. Done when every item of FRAME.md's Pre-Render Self-Audit passes.

## Drawing an exploded object

`references/draw.js` draws in SVG (isometric 30°, world px; x down-right, y down-left, z up). `examples/exploded-stack` is the full worked version.

1. `const P = BP.iso(ox, oy)`: the screen origin of world (0,0,0). Place it so the exploded stack fits the sheet: cover top ≥ 100px, base bottom ≤ 960px.
2. One `<g>` per layer, created bottom → top so upper layers paint over lower ones: `L.base = BP.el("g", {id:"layer-base"}, svg)`.
3. Fill each layer with `BP.slab(g, {P, x, y, z, w, d, h, fill})` or `BP.tray(...)`. At rest each layer's `z` is the top of the one below, so the closed object hides its insides.
4. Callouts: `BP.leader(L.mesh, {at, labelX, text})`, inside the layer's group so they ride with it.
5. Guides: in the base group, from the base corners up to the cover's exploded height (`BP.guide`).

## Motion

`references/motion.js` helpers take `(tl, targets, at, opts)` and return the end time. The raw GSAP, to adapt:

```js
// Stroke draw-on (BP.drawOn): trace each outline; fill fades in from 55% of the trace
const len = el.getTotalLength();
gsap.set(el, { attr: { "stroke-dasharray": `${len} ${len}` }, strokeDashoffset: len, fillOpacity: 0 });
tl.to(el, { strokeDashoffset: 0, duration: 0.6, ease: "power2.inOut" }, at);
tl.to(el, { fillOpacity: 1, duration: 0.3 }, at + 0.33);

// Explode / collapse (BP.explode / BP.collapse): same curve both ways, a y tween on the layer group
const explodeEase = (t) => Math.pow(1 - Math.pow(1 - t, 3.1), 1.8);
tl.to("#layer-cover", { y: -380, duration: 1.6, ease: explodeEase }, at);
tl.to("#layer-cover", { y: 0, duration: 1.55, ease: explodeEase }, at2);

// Counter (BP.counter): text set from tween progress, so seeking is exact
const p = { v: 0 };
tl.to(p, { v: 380, duration: 1.6, ease: explodeEase, onUpdate: () => (el.textContent = "+" + String(Math.round(p.v)).padStart(3, "0") + " PX") }, at);

// Camera (BP.camera): move a stage wrapper, never the clip
tl.to("#stage", { x: -320, y: 60, scale: 1.35, duration: 1.6, ease: "power2.inOut" }, at);
// Also: BP.calloutsIn / calloutsOut, BP.drawGuide (masked trace so dashes never crawl),
// BP.barsGrow (height + y from the baseline), BP.typeOn (metadata, no cursor)
```

| Beat | Duration | Ease |
|---|---|---|
| Metadata type-on | 30–40 chars/s, from 0.1 s | none |
| Construct (draw-on), per layer bottom → top | 0.6 s, layers 0.25 s apart | power2.inOut |
| Rest hold before explode | 0.4–1.1 s | – |
| Explode | 1.6 s | `explodeEase` |
| Callouts in | from 70% of the explode; leader 0.3 s, text 0.2 s, 0.06 s apart | – |
| Guides draw | from 75% of the explode, 0.5 s | power2.out |
| Exploded hold | ≥ 1.5 s, + 0.3 s per callout beyond 4 | – |
| Callouts out | 0.15 s, all together, at collapse start | power1.in |
| Collapse | 1.55 s | `explodeEase` |
| Final rest hold | ≥ 1.3 s | – |
| Bars | 0.7 s each, 0.06 s apart | expo.out |
| Counter | same start, duration and ease as the motion it measures | – |
| Camera | 1.2–2.0 s, only between beats | power2.inOut |

One thing moves per beat, and a landed drawing is still: the base stays put, the object never rotates or bounces, the camera never creeps.

## The brief

Describe each scene as a figure. Fill every line.

```
FIGURE   FIG_00<n> · [ <SUBJECT NAME> ] · [ <YEAR> ] · <duration> s
IDEA     <the one thing the viewer understands by the end, one sentence>
OBJECT   <the physical or system object, as layers bottom → top>
LAYERS   <name> | <slab|tray|cells> | <fill face|tint|accent> | <w×d×h> | lift <px> | callout <L|R>
HERO     <the one accent part and why it matters>
DATA     <counter or bars: values, unit, source>   (or "none")
BEATS    <t> <construct|explode|callouts|hold|collapse|camera|counter> <what>
AVOID    <anything off-style for this scene>
```

Example, exploded system:

```
FIGURE   FIG_002 · [ TRACED LLM CALL ] · [ 2026 ] · 9 s
IDEA     A single model call is four layers, and tracing sits underneath all of them.
OBJECT   a request module seen in isometric, opened up
LAYERS   TRACE LOG    | tray  | face   | 420×300×14 | lift 0   | callout L
         PROMPT       | slab  | tint   | 380×260×10 | lift 110 | callout L
         MODEL        | slab  | accent | 140×110×26 | lift 110 | callout R   (sits on PROMPT)
         TOOL CALLS   | cells | tint   | 6×4 grid   | lift 230 | callout L
         RESPONSE     | slab  | face   | 420×300×40 | lift 380 | callout R
HERO     MODEL: the part the trace explains
DATA     counter "SPANS" 0 → 12, same timing as the explode
BEATS    0.2 construct bottom → top · 2.0 explode 1.6 s + counter · 3.1 callouts · 3.6–5.8 hold · 5.8 collapse · 7.4–9 hold
AVOID    arrows between layers, any second accent, sideways explode
```

Example, data figure:

```
FIGURE   FIG_003 · [ COST PER DAY ] · [ 2026 ] · 7 s
IDEA     One day's spend was three times the others.
OBJECT   bar chart on the sheet, no object
LAYERS   none
HERO     Thursday's bar (accent); all others tint
DATA     MON 120 · TUE 210 · WED 160 · THU 330 · FRI 190 (USD, from the script); hero number "0330", key "THU · USD"
BEATS    0.2 axis draws on 0.5 s · 0.6 bars grow · 1.2 values fade in · 1.4 hero counter 0 → 330 · 2.6 camera push 1.25× toward THU · 4.2–7 hold
AVOID    legends, pie charts, colours outside the palette
```

## Original work only

The style is inspired by Dan Hollick's *Making Software*. Draw your own subjects and write your own figure titles; his drawings, compositions, text, layouts and wordmark stay out of every scene and render. The only font is the bundled Departure Mono (OFL); see `assets/LICENSES.md`.
