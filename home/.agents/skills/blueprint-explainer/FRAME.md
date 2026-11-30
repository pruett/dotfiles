---
version: alpha
name: Blueprint — Frame (video / frame layer)
description: >
  Technical-drawing explainer look for HyperFrames. Every frame is a figure: one isometric line
  drawing on a dotted sheet, labelled like a plate in a manual, in one blue ink. Atoms are
  sacred — near-white paper, a dotted sheet with corner ticks, one blue ink for every line and
  label, three blue fills with exactly one accent part, Departure Mono uppercase at multiples of
  11px. Motion is part of this spec (see SKILL.md): parts trace on, the object explodes straight
  up, callouts ride with their layer, the object closes again.
unit: the frame — 1920×1080 primary; 9:16 and 1:1 documented
principle: atoms are sacred · composition is free · numbers come from the script

colors:
  paper: "#F9F9FA"
  sheet: "#F7F7FC"
  sheet-rule: "#E4E4EF"
  dot: "#CFCDE6"
  ink: "#2A36E0"
  ink-soft: "#7C86EE"
  meta: "#6B6B6B"
  face: "#EFF2F5"
  tint: "#DFE6FC"
  accent: "#8C9BF9"
  signal: "#E5484D"

typography:
  meta:        { fontFamily: "Departure Mono", px: 22, weight: 400, tracking: "0.04em", upper: true }
  label:       { fontFamily: "Departure Mono", px: 33, weight: 400, tracking: "0.04em", upper: true }
  value:       { fontFamily: "Departure Mono", px: 44, weight: 400, tracking: "0.04em", tabular: true }
  title:       { fontFamily: "Departure Mono", px: 66, weight: 400, tracking: "0.04em", upper: true }
  hero-number: { fontFamily: "Departure Mono", px: 132, weight: 400, tracking: "0.04em", tabular: true }

spacing:
  sheet-x: "96px"        # sheet inset left/right
  sheet-y: "64px"        # sheet inset top/bottom
  meta-inset: "18px"     # corner labels inside the sheet
  title-safe: "48px"     # inside the sheet
  grid: "12px"           # dot pitch
  label-left-end: "560px"
  label-right-start: "1360px"

components:
  sheet:
    backgroundColor: "{colors.sheet}"
    backgroundImage: "radial-gradient(circle, {colors.dot} 1.1px, transparent 1.7px), tiled at {spacing.grid}"
    border: "1px solid {colors.sheet-rule}"
    placement: "inset {spacing.sheet-x} / {spacing.sheet-y} on {colors.paper}; dots only inside"
    description: "The dotted drawing sheet on plain paper. Present on every frame."
  corner-ticks:
    stroke: "2px {colors.ink}"
    size: "16px L marks"
    placement: "the four sheet corners"
  vertical-meta:
    typography: "{typography.meta}"
    color: "{colors.meta}"
    transform: "writing-mode: vertical-rl; text-orientation: sideways"
    placement: "FIG_00N top-left · [ SUBJECT ] top-right · [ YEAR ] bottom-right, {spacing.meta-inset} inside the sheet"
  outline:
    stroke: "2px {colors.ink}, round joins"
    description: "Every part outline. Inner detail 1.5px."
  guide:
    stroke: "1.5px {colors.ink-soft}, dash 14 8"
    description: "Construction lines joining matching corners of exploded layers; shown only while exploded."
  leader:
    stroke: "2px {colors.ink}, horizontal"
    arrowhead: "10×8px filled, touching the part"
    gap: "16px to the label"
    typography: "{typography.label}"
  dimension:
    stroke: "2px {colors.ink}, parallel to the edge, offset 40–46px"
    ticks: "45° slashes; dashed extension lines"
    typography: "{typography.label}, centred and rotated with the line"
  bar:
    fill: "{colors.tint}; the one bar that matters {colors.accent}"
    stroke: "2px {colors.ink}"
    value: "{typography.label}, 22px above the bar"
  counter:
    typography: "{typography.value} or {typography.hero-number}"
    format: "zero-padded so width never jumps (0412); 22px meta key above, 22px unit below"
---

# Blueprint — Frame (video / frame layer)

## Overview

Blueprint is a **plate from a technical manual**: one object, drawn in isometric line work on a
dotted sheet, opened up to show what it is made of. One blue does every outline, leader and
label. Fills are three steps of the same blue, and exactly one part (the thing the scene is
about) carries the accent.

**Key characteristics at frame scale:**

- **Paper outside, dotted sheet inside**, four corner ticks, three vertical metadata labels.
- **One ink** (`{colors.ink}`) for all line work and reading text; grey `{colors.meta}` only for corner metadata.
- **Three fills** — `face` for shells, `tint` for boards and secondary faces, `accent` for the one hero part.
- **Departure Mono only**, uppercase, at multiples of 11px (it is a pixel font).
- **Exploded isometric diagrams** and **ink-only charts** as the two kinds of figure.

## The Frame

### Frame Craft Bar

- **Squint** — the drawing (or the chart) is the one dominant mass; labels are small and sit in the side columns.
- **Silence** — the sheet reads ≥ 40% dots around the figure; nothing floats in the margins.
- **Restraint** — one accent part per frame, at most one `signal` element, no other hue.
- **Reference** — aim at a **cutaway plate in an engineering manual**; failure looks like an **infographic with icons, gradients and a legend**.

- **Primary:** 1920×1080 (16:9). **Vertical:** 1080×1920. **Square:** 1080×1080.
- **Safe area:** the sheet minus `{spacing.title-safe}`.

### Layout at 1920×1080

```
x: 0    96                 560  600              1320  1360              1824  1920
y:0  +------------------------------- paper ----------------------------------+
  64 |    +----------------------------- sheet (dots) ----------------------+    |
     |    | FIG_00N (vertical)                         [ NAME ] (vertical) |    |
     |    |   title zone x144-900, y120 (optional)                         |    |
     |    |   left labels  |   object / chart zone  |  right labels       |    |
     |    |   end x=560    |   x600-1320, y100-960  |  start x=1360       |    |
     |    |   readout key y~896                                            |    |
     |    |   +380 PX     y~948                          [ YEAR ] (vert.) |    |
1016 |    +----------------------------------------------------------------+    |
1080 +------------------------------------------------------------------------+
```

## Colors

`{colors.paper}` is the page outside the sheet (no dots); `{colors.sheet}` carries the dots.
`{colors.ink}` is the only ink; `{colors.ink-soft}` is for dashed guides and gridlines only.
`{colors.meta}` is corner metadata only (4.9:1 on the sheet). `{colors.signal}` marks an error or
alert state, at most one element per frame. Side faces of a part use the same fill with
`filter: brightness(0.96)`. Light ground only.

## Typography

One family, one weight: **Departure Mono 400** (SIL OFL 1.1, bundled with this skill). Sizes are
multiples of 11px so the pixels land whole: 22 meta, 33 labels and dimension values (the reading
floor), 44 counters and chart values, 66 one optional title, 132 one hero number. Labels are
UPPERCASE, `letter-spacing: 0.04em`. Emphasis comes from size and ink vs grey; there is no bold.

## Depth & Surface

Flat fills and line weight only: 2px outlines, 1.5px inner detail, 1.5px dashed guides. Depth
comes from the isometric drawing itself. No gradient (the dot pattern excepted), shadow, glow or
blur.

## Shapes

Isometric 30° projection: x runs down-right, y down-left, z up. Parts are slabs (closed boxes),
trays (open boxes) and cells (flat grids of squares, which read as a sensor, memory or grid).
Square corners.

## Components

- **sheet / corner-ticks / vertical-meta** — the frame furniture on every frame.
- **outline / guide** — the line work of the drawing.
- **leader / dimension** — callouts and measurements, in the side columns.
- **bar / counter** — the data figure.

## Frame Treatments

### 1 · Exploded System (the signature)

**Ground** paper + dotted sheet + ticks + meta. **Focal** an isometric object of 3–5 layers,
centred near x = 960, resting low so the explode fills the space above. **Composes** layers
bottom → top, each a slab, tray or cells; leaders inside each layer's group, left labels ending
at x = 560, right labels starting at x = 1360; guides from the base corners while exploded.
**Accent** the one hero layer. **Fixed** straight-up explode, base never moves. **Free** the
object, its layers, which side each callout takes. **Density** standard.

### 2 · Data Figure

**Ground** as above. **Focal** a bar chart in x 360–1560: tint bars with 2px ink outlines, one
accent bar, values 22px above each bar, a 2px ink baseline, gridlines 1px `ink-soft` dash `2 6`.
**Chrome** one hero number top-right with its meta key. **Accent** the one bar that matters.
**Fixed** no legend, no other colour. **Free** values (from the script). **Density** standard.

### 3 · Detail / Dimension

**Ground** as above. **Focal** one part, larger, with 1–3 dimension lines and a counter that
measures the motion. **Accent** the measured part. **Density** sparse.

## Composition Rules

### Do

- Keep the sheet, ticks and three vertical labels on every frame.
- Draw every line in `ink`; fill from `face`, `tint`, `accent` only.
- Put each callout inside its layer's group and anchor it on a face the layers above do not hide.
- Explode straight up the screen, lifts growing with height (e.g. 0 / 110 / 230 / 380px); the top layer travels 35–45% of frame height.
- Drive every number in a frame from one data object taken from the script.

### Don't

- Don't add a second accent, a legend, icons, arrows between layers, or a sideways explode.
- Don't use bold, mixed case, or a size off the 11px scale.
- Don't place dots outside the sheet.

## Aspect-Ratio Behavior

| Treatment       | 16:9                         | 9:16                                   | 1:1                        |
| --------------- | ---------------------------- | -------------------------------------- | -------------------------- |
| Exploded System | labels left and right        | labels stacked below the object        | labels on one side         |
| Data Figure     | 5–8 bars                     | 3–5 bars, taller                       | 4–6 bars                   |
| Detail          | part centred, dims either side | part upper, dims below               | part centred               |

The sheet insets stay in px; keep reading text ≥ 33px at every ratio.

## Numerals & Claims (hard rule)

Never invent values. Counters, bar heights and dimension values come from the script; until then
render `— value —`. `FIG_00N` ordinals are decorative and may be sequential.

## Pre-Render Self-Audit

- **Furniture** — paper, dotted sheet, four ticks, three vertical labels.
- **Ink** — one blue for every line and label; fills face/tint/accent; one accent (+ ≤ 1 signal).
- **Type** — Departure Mono, uppercase, multiples of 11px; reading text ≥ 33px.
- **Explode** — straight up, base fixed; callouts ride with their layer; guides only while exploded.
- **Surface** — no gradient, shadow or blur.
- **Fabrication** — every number traces to the script.

## Known Gaps

- **Motion lives in SKILL.md** (vocabulary and timing), and the kit's `motion.js` implements it.
- **Light ground only.**
