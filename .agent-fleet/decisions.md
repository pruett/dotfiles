# Decisions

Newest first. Each line: what was decided, and why.

## 2026-12-18
- **One central home for fleet config: `.agent-fleet/` in `pruett/dotfiles`.** Spread across two plugin
  READMEs, a local-only council repo (`~/Projects/olympus-fleet-council`, no remote) and many chat
  sessions. Files key bots by role id so a rename touches only `roster.md`, manuals, handles and
  display names. Dot-directory so `dot link` doesn't stow it.
- **Re-evaluating the naming theme.** Tennis names may not read as professional enough; looking for
  something timeless from the Western canon (`naming.md`).
- **Avatars: one style for every bot on every platform** (`avatars/AVATARS.md`): a 16-bit pixel
  portrait from a reference photo, then `pixelate.py` (64×64 box downscale, 12 colors, Bayer 4×4,
  nearest-neighbor to 1024). Earlier styles (trading card, glossy cartoon) dropped.
- **Chief of staff reads Slack through Grokbot's org Slack connector**, not Executor (Executor's
  `slack` app exposes no tools). The shaper has no Slack at all, which enforces "only the chief of
  staff pings Kevin".
- **Devin Bot-to-Bot is one-way:** tech lead → builder and verifier only. No worker → tech lead and
  no builder ↔ verifier links. Workers return results in the tech lead's conversation; send-backs go
  through the tech lead.
- **Builder and verifier are registered in Relay anyway** (Kevin's call), with the rule that nothing
  dispatches to them directly.
- **`fleet:v1` Linear label dropped.** It never existed; tickets reach the new tech lead directly or
  over Relay.
- **Executor MCP in Devin is named `executor`**; the stale `agent-plane` entry was a Devin cache
  issue, cleared by bumping the plugin to 0.4.1.

## 2026-12-17
- **Changeover is side by side, not rename in place.** The legacy fleet (Ava, K2, Builder, Verifier)
  was working; new bots run next to it until they prove themselves (`rollout.md`).
- **Legacy manuals restored** (`bot-k2`, `bot-builder`, `bot-verifier`) after the tennis rename
  removed them from the plugin and would have stopped the legacy bots.
- **Tennis names locked** (replacing Greek): Kevin couldn't tell what each Greek bot did; wanted
  names he recognizes. Vetoed Lendl, Sinner, Ashe, Courier; Gilbert replaced by Năstase (never won
  a major).
- **Chief of staff on Grokbot, tech lead on Devin; only the chief of staff may ping Kevin.** From
  the 5-agent council (`council/`).
- **12 bots, 1 ledger, 2 human handles.** Kevin talks to the chief of staff (people, priorities,
  Slack, brief) and the tech lead (code, PRDs). Everything else reports up.
