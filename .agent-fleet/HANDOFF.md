# Handoff: get the Giants fleet up and running

> **2026-12-18: cutover done for the tennis bots.** Kevin deleted Sampras, McEnroe, Federer, Alcaraz
> and Djokovic. K2, Builder and Verifier keep running until the Giants workflow is proven on a real
> ticket, then go too. Tennis references below are history. Live state: `roster.md` (generated from `fleet.ts`).

You're picking up a long-running workstream with Kevin: building his cross-platform agent fleet
(Grokbot + Devin, bridged by Executor and its Relay app). The previous session (Claude Code,
2026-12-18) centralized everything in `~/.dotfiles/.agent-fleet/` and locked the naming theme. Your
job is to get the fleet running under the new names, step by step, guiding Kevin through anything
that has to be clicked in a UI.

## Read first (in this order)

1. `~/.dotfiles/.agent-fleet/README.md`: the index
2. `roster.md`: the 12 roles, Giants names, handles, and what's live today
3. `rollout.md`: where we are, the Giants rename plan, the side-by-side changeover
4. `open-issues.md`, `decisions.md`, `naming.md`
5. `setup/grokbot.md`, `setup/devin.md`, `relay.md`, `topology.md`
6. The live manuals you'll copy: `.plugins/devin/skills/bot-{federer,alcaraz,djokovic}/SKILL.md`,
   `.plugins/grokbot/skills/bot-{sampras,mcenroe}/SKILL.md`, and `.plugins/devin/README.md`
   (how Devin manuals are published).

## State as of handoff

- Live V1 bots (tennis names, all wired and Relay-tested): Sampras `sampras-grok` (chief of staff),
  McEnroe `mcenroe-grok` (shaper), Federer `federer-devin` (tech lead), Alcaraz `alcaraz-devin`
  (builder), Djokovic `djokovic-devin` (verifier).
- Legacy bots still running in parallel: K2 `k2-devin` with Builder and Verifier. Ava `ava-grok`
  may have been deleted (unconfirmed); its handle is still in Relay.
- Naming theme locked: **Shoulders of Giants**. V1 targets: Franklin (chief of staff),
  Socrates (shaper), Aristotle (tech lead), Archimedes (builder), Turing (verifier). Later:
  Darwin, Edison, Herodotus, Pythagoras, Hammurabi, Gutenberg, Euclid. Kevin is Newton.

## What to do next (in order)

1. **Write the 5 Giants manuals** by copying the tennis ones and renaming:
   - Devin: `bot-federer` → `bot-aristotle`, `bot-alcaraz` → `bot-archimedes`,
     `bot-djokovic` → `bot-turing` (in `.plugins/devin/skills/`).
   - Grokbot: `bot-sampras` → `bot-franklin`, `bot-mcenroe` → `bot-socrates`
     (in `.plugins/grokbot/skills/`).
   - Keep the tennis manuals: those bots keep running until their replacements are proven.
   - **Handles during the transition:** a manual must never point only at a bot that doesn't exist
     yet. Where a manual names another role's handle, tell it to use the Giants handle if
     `tools.relay.listAccounts({})` lists it, otherwise the tennis handle (e.g. "send to
     `franklin-grok`, or `sampras-grok` until Franklin is registered").
   - Update the shared `.skills/sdlc-{build,verify,learn}` wording that says "Federer or K2" to
     include Aristotle, then `dot skills sync`.
2. **Fix the Grokbot stub issue** while writing the new stubs: name
   `tools.github.api.repos.getContent` (not `tools.github.mcp.get_file_contents`, which returns a
   handle without text inside Grokbot). See `open-issues.md`.
3. **Update `setup/grokbot.md` and `setup/devin.md`** with the Giants stubs, and the avatar prompts
   from `avatars/AVATARS.md` (each prompt is the shared prompt with the bot's row filled in; Kevin
   attaches a reference image and runs `avatars/pixelate.py` on the result).
4. **Commit and push `~/.dotfiles`**, then run `dot skills publish` (opens a PR on
   `SuppleCo/ai-tools`). **Ask Kevin before merging that PR.**
5. **Guide Kevin through creating the bots**, one platform at a time, giving him exact text to
   paste (he doesn't want to read READMEs): Devin triad first (Aristotle, Archimedes, Turing,
   one-way Bot-to-Bot: Aristotle → Archimedes and Turing only), then Franklin, then Socrates.
   For each: he adds the incoming webhook in the bot's settings and registers it in Executor
   **Relay → Accounts**; you verify with `tools.relay.listAccounts({})` and run the round-trip test
   in `relay.md`, then report the bot's reply.
6. **Keep the fleet true as you go:** status, Relay registration and test task ids go in
   `fleet.ts`, then `dot agent-fleet render`; prose in `rollout.md`, `decisions.md`, `open-issues.md`.
   Commit and push.

## Still open after the rename

- Kevin's OKRs aren't stored in `tools.memory` (scope `work`); the shaper's ranking and the Dawn
  Brief need them. Kevin will send them to the chief of staff.
- First real low-risk ticket end to end (tech lead → builder → verifier → Kevin merges).
- Retire tennis and legacy bots per `rollout.md` once the Giants bots are proven.
- Phase 2 manuals, starting with Darwin (fleet coach).

## How Kevin works

- Short answers; lead with the result; plain words; name concrete things (file:line, command).
- Proceed on reversible steps without asking. Ask before merging PRs, posting to Slack or Linear,
  deleting anything remote, or publishing beyond `pruett/dotfiles`.
- When he has to paste something, give the exact text in a code block, nothing to sift through.
- Never ask for secrets in chat; webhook secrets go straight into Executor.
- Changes to the fleet are gradual and side by side, never rename in place.
- Use Executor (`tools.relay.*`, `tools.memory.*`) for fleet checks; read the `relay` and `memory`
  skills via Executor before using them. Identify yourself as `agy-local` in Relay.
