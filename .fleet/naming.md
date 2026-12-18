# Naming

Status: **under review** (2026-12-18). Current names are tennis players (`roster.md`).

## What a theme must do

1. **The name says the job.** This is why Greek mythology was dropped on 2026-12-17: Kevin couldn't
   tell what Metis, Kairos or Ananke did. Tennis fixed recognition but reads as less professional.
2. **Timeless and from the Western canon**, with enough depth for 12+ distinct figures.
3. **Professional** in a Slack thread with PMs and leadership.
4. **No collisions** with tools in the stack (the council already retired Apollo, Prometheus, Atlas;
   Hermes collides with React Native's Hermes engine) or with each other when spoken aloud (the
   chief-of-staff brief will be voiced in V3).
5. **Room to grow** past 12 without reaching for obscure figures.

## Candidates (role → name)

| Role id | Classical thinkers | Greek mythology (council) | Arthurian legend | Norse mythology |
|---|---|---|---|---|
| `chief-of-staff` | **Cicero**: statesman, orator, the great letter-writer | Hermes: herald of the gods | **Kay**: Arthur's seneschal, literally the chief of staff | Heimdall: watchman who sounds the horn |
| `shaper` | **Socrates**: the Socratic method, sharp questions | Metis: counsel | **Percival**: the knight who must ask the right question | Huginn: Odin's raven of thought |
| `scribe` | **Herodotus**: the first historian | Clio: muse of history | Taliesin: the bard who records | Muninn: Odin's raven of memory |
| `analyst` | **Pythagoras**: everything is number | Helios: the sun that sees all | Lady of the Lake: sees what's below | Mímir: the well of knowledge |
| `tech-lead` | **Aristotle**: systematizer, logic, tutor of Alexander | Athena: craft and strategy | **Merlin**: the advisor who designs the plan | Odin: (Kevin's role) |
| `builder` | **Archimedes**: engineer, "Eureka" | Hephaestus: the smith | Lancelot: the champion who does the deeds | Brokkr: the dwarf smith |
| `verifier` | **Diogenes**: searched with a lantern for one honest man | Argus: the hundred-eyed watchman | **Galahad**: the pure knight, nothing false passes | Forseti: god of justice |
| `fleet-coach` | **Plato**: founded the Academy, taught Aristotle | Chiron: trainer of heroes | Ector: raised and trained Arthur | Bragi: the skald |
| `hill-climber` | **Eratosthenes**: measured the Earth by experiment | Daedalus: inventor | Gawain: tests himself and returns better | Sindri: forges, then improves |
| `lintsmith` | **Solon**: the lawgiver who wrote the rules down | Talos: bronze automaton patrolling the coast | Gareth: the kitchen knight who does the unglamorous work | Tyr: god of law |
| `merger` | **Cato**: the Censor, the gate that says no | Kairos: the opportune moment | **Bedivere**/Excalibur: knows when to return the sword | Heimdall at Bifröst: guards the bridge |
| `prover` | **Euclid**: axioms and proofs | Ananke: necessity | — (the theme runs out) | Norns: weave what must be |

## Assessment

| Theme | Name says the job | Professional | Recognizable | Collisions / risks |
|---|---|---|---|---|
| **Classical thinkers** (recommended) | Strong: Socrates questions, Archimedes builds, Euclid proves, Herodotus records | Strong: these are the founders of the fields | High for 9 of 12; Eratosthenes, Solon, Cato need a one-line gloss | Few; real people, so no "god" grandiosity |
| Greek mythology | Weak for half (Metis, Kairos, Ananke, Talos) | Strong | Mixed | Hermes (RN engine), Apollo/Atlas taken; the reason it was dropped |
| Arthurian legend | Good for Kay, Merlin, Percival, Galahad; thin past that | Medium: romantic, playful | Medium | Fewer than 12 strong fits |
| Norse mythology | Good for Heimdall, Huginn, Muninn | Medium: reads as Marvel | Low beyond Odin/Thor/Loki | Odin taken by Kevin; obscure figures |

Other ideas considered and set aside: Shakespeare characters (memorable, but many are flawed or
tragic), constellations (professional but carry no job meaning), Roman office titles (Consul,
Praetor, Censor: functional but titles, not names), Renaissance polymaths (too few with distinct
fields).

## Rename cost (whatever is chosen)

Per bot: manual folder `bot-<name>`, Relay handle `<name>-<platform>`, display name, avatar, and the
stub text. Bots are recreated side by side per `rollout.md`, not renamed in place. Phase 2/3 bots
are written directly under the new names.
