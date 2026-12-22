# Decisions

Newest first. Each line: what was decided, and why.

## 2026-12-22
- **Scheduled runs live in the repo, not in Grokbot or Devin.** Two failures today came from
  instructions kept only on the platforms: Franklin's Monday routine still called the deleted
  `relay` app, and four schedules in `fleet.ts` had never been created. Now `runs` in `fleet.ts`
  holds each run (id, rrule); the platform automation's whole message is `Scheduled run: <id>`;
  the steps are a `## Scheduled run: <id>` section in the manual (render fails if one is missing);
  `setup/*.md` has a generated paste per bot that makes its schedules match exactly; each run logs
  `run:<id>` and Darwin's daily scan flags runs that didn't happen.
- **Aristotle owns the SUP-5158 weekly readiness tick** (Mondays 9am ET), replacing Franklin's
  `sup-5158-agent-readiness-weekly-check` routine. It reports through Franklin until the loop is
  live (production backend deploy + web#2933), then runs the PRD's loop tick itself.
- **Grokbot schedules were never created; made 2026-12-22.** Franklin's Dawn Brief (8:45am) and
  Socrates's sweep and ranked list existed only in `fleet.ts`. Galileo's pulse was the only one running.
- **Socrates finds Kevin's Linear tickets by its hourly sweep, not a Linear trigger.** Its two
  schedules had never been created (made today). Grokbot's Linear trigger can't filter by assignee
  and has no comment event, so a sweep within the hour is enough.
- **SuppCo fleet copies archived, not deleted** (restorable). All 8 bots run in Engineering; Engineering
  is the default sub-org for `devin` and `devin-as`.
- **No Linear trigger on Aristotle.** Socrates already wakes on tickets assigned to Kevin and sweeps
  them hourly; work reaches Aristotle through Socrates → Franklin (Kevin's approval) → Board. A
  direct Linear trigger would skip shaping and approval. It was listed in `fleet.ts` but never set up.
- **Aristotle keeps the weekly `sdlc-learn` sweep** (Fridays 1pm ET, before Darwin's 3pm retro).
  Briefly dropped in favor of Darwin, then restored the same day: the sweep audits Aristotle's own
  closed tickets; Darwin grades the whole fleet.
- **Move to Engineering resumed and switched over** (same day, once Engineering's credits were
  restored). Board → Accounts now points `aristotle-devin` and `darwin-devin` at the Engineering
  bots; the SuppCo Aristotle and Darwin are paused (no rollback webhooks saved: Devin doesn't show a
  signing secret twice, so rolling back means unpausing and registering new ones). The new
  Aristotle started fresh: no inherited workstreams. `Function-Health/*` work now goes to
  Archimedes and Turing over Bot-to-Bot instead of ad-hoc Engineering sessions. Risk kept in view:
  Engineering's credits are shared with every Function Health engineer.
- **Move to Engineering paused; the fleet stays in SuppCo for the foreseeable future.** All 8 bots
  were recreated and verified in Engineering (webhooks created on Aristotle and Darwin), but the
  Engineering org ran out of credits before the Board switch. Its credits are shared with every
  Function Health engineer, so the fleet would compete with them and stop whenever the pool runs
  dry. Board still points at the SuppCo bots; the Engineering copies sit idle. Kept from the
  attempt: bots reach Executor through the `executor` MCP access on each bot (reusing Kevin's
  "Myself" credential), not a Secret; and the SuppCo backend blueprint fails in Engineering
  because Linuxbrew is on PATH there.
- **Devin fleet moves to the Engineering sub-org today** (reverses "stays in SuppCo for now",
  below). SuppCo's GitHub connection covers only SuppleCo, so the org-required fh-common plugin
  403s on every SuppCo session and no SuppCo bot can touch `Function-Health/*`; Engineering's
  covers both. Trade-off Kevin accepted: teammates' SuppCo bots (e.g. Jeeves) likely can't reach
  ours over Bot-to-Bot once we're in Engineering; Board webhooks work across orgs. Handles don't
  change; re-registering `aristotle-devin` and `darwin-devin` in Board → Accounts is the cutover.
  Bots move one at a time, Aristotle first, then Archimedes and Turing at once (Bot-to-Bot can't
  cross orgs).
- **Gutenberg deploys merged `SuppleCo/backend` commits to staging; production stays with people.**
  New `tools.heroku.builds.create` in the Heroku Executor app builds a commit from GitHub through
  Heroku's Builds API. It is hard-limited to `suppleco-staging`, to commits on `main`, and refuses to
  replace a release built from a non-`main` commit (a teammate's branch deploy), since staging is
  shared and redeployed several times a day. Aristotle hands Gutenberg the merge SHA after each merge.
- **`Function-Health/*` work runs as Engineering sessions started by Aristotle.** One fleet in
  SuppCo; for Function-Health repos the tech lead calls `tools.board.spawnDevin` into the
  Engineering org (one build session, one separate verify session), and they report on the same
  Board thread. Tested 2026-12-22 (`thr_46374bc996`): fh-common loads, repos readable, Board
  post-back works once `EXECUTOR_PAT` is saved on the executor MCP installation in Engineering.
- **Devin fleet stays in the SuppCo sub-org for now.** (Reversed the same day, above.) Engineering has everything the bots need
  (SuppleCo and Function-Health GitHub, fh-common), but Devin Bots appear scoped to one org, so
  teammates' SuppCo bots (e.g. Jeeves's group chat with Turing) couldn't reach them. Instead ask a
  Devin admin to add Function-Health to SuppCo's GitHub connection (or make it enterprise-wide);
  move with everyone when SuppCo merges into Engineering. Until then, Function-Health work runs as
  ad-hoc Engineering sessions via `tools.board.spawnDevin`.

## 2026-12-21
- **Devin never touches Kevin's private `pruett/*` repos.** The Function Health Devin org only
  allows the SuppleCo and Function-Health GitHub orgs, so `pruett/executor-apps` stays out of reach
  (403 for Archimedes and Turing). Work there goes to `claude-local` as a Board thread, done in
  Kevin's local session; the tech-lead manual says so. Known limit, not a gap to fix.
- **Whole fleet live now; phase gates become scorecards.** Kevin's call: run all 12 bots at once and
  learn from where the system shines or breaks, instead of waiting out the V1 and V2 exit gates.
  The gate numbers (tickets, 👍 rate, bots-per-day, shadow-merge streak) stay as measures Darwin
  tracks in its daily scan and Friday retro, and every failure goes back into the manuals through
  `tools.fleet.proposeChange`. Merge rights are the one thing not loosened by this.
- **Legacy bots retired; Relay and Agent Fleet apps deleted.** K2, Builder and Verifier go (manuals
  `bot-k2`, `bot-builder`, `bot-verifier` removed; the `sdlc-*` skills name only Aristotle). Board
  already carried every bot-to-bot message and webhook account, and Fleet every Agent Fleet tool, so
  Kevin deleted both apps without migrating Relay's old tasks. `relay.md` became `board.md`, and
  `fleet.ts` records registration as `board`.
- **PRDs live in the `prd` Executor app, not Linear Documents.** One copy with immutable revisions
  (`tools.prd.create` / `revise`), a Log that takes notes without creating revisions (`appendLog`),
  and a lookup by ticket (`list({ linearId })`). The Linear ticket gets one link to the PRD's
  read-only page, which always shows the latest revision; the Board carries `prdId` and
  `revisionId` pointers, never the text. Only Kevin and the fleet read PRDs, so nothing needs to
  be readable inside Linear. Local harnesses still use `~/.sdlc/prd/<slug>/prd.md`.

## 2026-12-19
- **Analyst renamed Pythagoras → Galileo** (`galileo-grok`). Kevin didn't connect Pythagoras with
  analytics; Galileo, the father of measuring over trusting authority, says the job. Same Grok bot:
  rename it, paste the new stub and avatar, and register `galileo-grok` in Relay with the existing
  webhook. The scribe (Herodotus) stays for now; Kevin doubts the role is needed, since meeting apps
  already take notes.
- **Direct PRs to `pruett/dotfiles` via `tools["agent-fleet"].proposeChange`; backport pipeline removed.**
  Now that `agent-fleet` holds a GitHub PAT covering `pruett/dotfiles` and every bot boots live
  from `main`, proposing manual/skill edits against `SuppleCo/ai-tools` and hourly backporting them
  was dead weight (and broke on generated `bot-*` manuals and Grokbot manuals). Bots now call
  `readSource` + `proposeChange` (strictly scoped to `.agent-fleet/manuals/*.md`,
  `.agent-fleet/fleet.ts`, and `.skills/**` on `fleet/<actor>/...` branches); a PR workflow
  (`generate-fleet-instructions.yml`) auto-renders generated files onto the branch. `SuppleCo/ai-tools`
  (`plugins/pruett`) stays as a simple one-way mirror (`dot skills publish`) for `.mcp.json`,
  plugin slash-skills, and local scripts.

## 2026-12-18
- **Build the whole team now** (Kevin: "no stone left unturned"). All 7 Phase 2/3 manuals written
  and the bots get created now, not after the V1 exit gate. The gates still apply to *autonomy*:
  the merger runs in shadow mode behind a kill switch (`fleet/merger/autonomy` in `tools.memory`),
  the prover and hill-climber only open PRs, the lintsmith's rules start as warnings.
- **Bot-to-Bot, schedules and Relay webhooks are data** (`usedBy`, `schedules`, `wakeable` in
  `fleet.ts`); the setup tables are generated.
- **OKRs paused; Franklin gathers them.** SuppCo has a quarterly kickoff but no written OKRs (Kevin
  asked the head of product). The bots stop asking Kevin for them; the chief of staff collects OKR
  evidence into `tools.memory` and proposes a quarter's OKRs for Kevin's yes.
- **Grokbot connectors are shared by every bot** (Kevin, 2026-12-18): Socrates gets Slack like
  every Grok bot, so "only the chief of staff pings Kevin" is enforced by its manual ("never use
  Slack"), not by permissions, and verified with a one-time Slack refusal test.
- **The fleet is code: `.agent-fleet/fleet.ts`.** Kevin's call: changes are made once and fan out
  programmatically instead of hand-editing markdown. `render.ts` (Node, no dependencies) generates
  the Giants manuals from role templates and every data table and stub in the docs; `dot agent-fleet
  check` runs in CI. TypeScript over YAML/TOML for type checking and helpers.
- **Giants manuals copy the tennis ones; handles fall back during the changeover.** Each manual
  names the Giants handle when `tools.relay.listAccounts` lists it, otherwise the tennis one, so no
  manual points only at a bot that doesn't exist yet. Grokbot stubs load manuals with
  `tools.github.api.repos.getContent` (`get_file_contents` returns no text inside Grokbot).
  Franklin's Dawn Brief is scheduled only once Sampras's is off, so Kevin never gets two.
- **Naming theme locked: Shoulders of Giants.** Every bot is a real historical man who founded or
  defined the field matching its job; all male (Kevin's call); same theme on every platform. Kevin
  is Newton. Roster: Franklin (chief-of-staff), Socrates (shaper), Herodotus (scribe), Pythagoras
  (analyst, chosen over Galileo), Aristotle (tech-lead), Archimedes (builder), Turing (verifier),
  Darwin (fleet-coach), Edison (hill-climber), Hammurabi (lintsmith), Gutenberg (merger), Euclid
  (prover). Rules for future names in `naming.md`. Chosen over Greek mythology, the Odyssey, an
  Odyssey + Giants hybrid, Arthurian, Norse and a dozen others because the names say the job and
  read as professional.
- **One central home for fleet config: `.agent-fleet/` in `pruett/dotfiles`.** Spread across two plugin
  READMEs, a local-only council repo (`~/Projects/olympus-fleet-council`, no remote) and many chat
  sessions. Files key bots by role id so a rename touches only `roster.md`, manuals, handles and
  display names. Dot-directory so `dot link` doesn't stow it.
- **Re-evaluated the naming theme** (tennis names didn't read as professional enough).
- **Avatars: one style for every bot on every platform** (`avatars/`, deleted 2026-12-21; the prompt and per-bot faces live in `fleet.ts`): a 16-bit pixel
  portrait from a reference photo, then `pixelate.py` (64×64 box downscale, 12 colors, Bayer 4×4,
  nearest-neighbor to 1024). Earlier styles (trading card, glossy cartoon) dropped.
- **Chief of staff reads Slack through Grokbot's org Slack connector**, not Executor (Executor's
  `slack` app exposes no tools). (Superseded below: Grokbot can't scope connectors per bot.) The shaper has no Slack at all, which enforces "only the chief of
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
  the 5-agent council (`council/`, deleted 2026-12-21; see git history).
- **12 bots, 1 ledger, 2 human handles.** Kevin talks to the chief of staff (people, priorities,
  Slack, brief) and the tech lead (code, PRDs). Everything else reports up.
