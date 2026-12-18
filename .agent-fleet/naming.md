# Naming: Shoulders of Giants

**Theme locked 2026-12-18.** Every bot in the fleet, on every platform, is named after a giant: a
real man who founded or defined the field that matches the bot's job. Kevin is **Newton**, who wrote
"If I have seen further, it is by standing on the shoulders of Giants": the bots are the giants, and
Kevin stands on them.

Current assignments are in [`roster.md`](roster.md).

## Rules for naming a new bot (or renaming one)

1. **A real historical man.** No mythical or fictional figures, and only male figures (Kevin's
   call, 2026-12-18). Any era, any field.
2. **The name says the job.** Someone who knows the figure should guess what the bot does: the one
   thing he's famous for is the bot's one job. This is the rule the Greek names failed.
3. **Recognizable.** Prefer names a PM would know without a gloss. If a name needs a one-line
   explanation, put it in the roster's role column.
4. **One name per bot, never reused.** Not Newton (Kevin). Not a name a retired bot used.
5. **Easy to say and spell.** It becomes a Relay handle (`<name>-<platform>`, lowercase ASCII, no
   accents) and will be spoken in the V3 voice brief. Avoid names that sound like another bot's.
6. **No collisions with tools in the stack** (the reason the council dropped Apollo, Prometheus,
   Atlas and Hermes).
7. **Same theme on every platform.** Grokbot and Devin bots are not split by theme.

After choosing, add the bot to `roster.md`, its face and background to `avatars/AVATARS.md`, and a
line to `decisions.md`.

## Why each name

<!-- fleet:why -->
| Name | Role | The one thing he's known for |
|---|---|---|
| Franklin | chief-of-staff | Diplomat and America's first Postmaster General: every message to Kevin goes through him |
| Socrates | shaper | The Socratic method: asks questions until the idea holds up |
| Aristotle | tech-lead | The great systematizer and tutor of Alexander: designs the plan, teaches the builders |
| Archimedes | builder | The engineer: "Give me a lever and I'll move the world" |
| Turing | verifier | The Turing test: is it really what it claims to be? |
| Darwin | fleet-coach | Selection: the fleet keeps what works and drops what doesn't |
| Edison | hill-climber | Tried thousands of filaments before one worked |
| Herodotus | scribe | The first historian: records what happened and who decided it |
| Pythagoras | analyst | "All is number": reads the world through its numbers |
| Hammurabi | lintsmith | Wrote the first code of laws in stone |
| Gutenberg | merger | The press that released work to the world |
| Euclid | prover | Axioms and proofs |
<!-- /fleet:why -->

## Bench (unused names that fit, for future bots or swaps)

| Name | Would fit |
|---|---|
| Cicero | chief of staff, comms, speechwriting |
| Galileo | observability, monitoring ("measure what is measurable") |
| da Vinci | design, prototyping, Figma |
| Solon | rules, policy, permissions |
| Gödel | formal limits, proofs |
| Plato | teaching, onboarding docs |
| Linnaeus | taxonomy, naming, tagging, triage |
| Babbage | infrastructure, build machines |
| Pepys | diary, daily logs |
| Bayes | experiments, A/B testing |
| Herschel | discovery, search |
| Hippocrates | incident response ("first, do no harm"), health checks |

## Themes considered and set aside (2026-12-18)

- **Greek mythology** (the council's original): half the names (Metis, Kairos, Ananke) didn't say
  the job; Hermes collides with React Native's engine.
- **Tennis players** (2026-12-17): recognizable, but not professional enough.
- **Classical thinkers only:** the seed of this theme; widened to any era so it never runs out.
- **Homer's *Odyssey*** and an Odyssey + Giants hybrid (Grokbot as Homeric characters, Devin as
  Giants): liked, but one theme across platforms is simpler.
- **Arthurian legend, Norse mythology:** great top 4 (Kay, Merlin, Galahad, Percival; Heimdall,
  Huginn, Muninn) but obscure past that.
- **Also explored:** Roman offices, Starfleet, Asimov's robots, *The West Wing*, Ocean's Eleven,
  MI6, Matrix, Dune, Hitchhiker's Guide, Middle-earth, Hogwarts, ships of exploration, NASA
  missions, Bletchley Park, Tarot, *Alice in Wonderland*.

Ideas worth keeping from those: Asimov's Three Laws as a framing for each bot's hard boundaries; the
shared ledger could be called the **Library of Alexandria**.

## Display names

Each bot shows as `<Name> • <Title>`, with a one-word title per role (locked 2026-12-18, `titles` in
`fleet.ts`): Lead, Builder, Verifier, Coach, Optimizer, Lintsmith, Merger, Prover on Devin; Chief of
Staff, Shaper, Scribe, Analyst on Grokbot. Role ids (`tech-lead`, `hill-climber`, …) stay as they are.
