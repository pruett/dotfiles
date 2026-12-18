# Open issues

| Issue | Impact | Fix |
|---|---|---|
| Grokbot stubs name `tools.github.mcp.get_file_contents`, which returns a resource handle without text inside Grokbot | Both Grok bots fall back to `tools.github.api.repos.getContent` on their own; if the fallback ever fails, the stub says stop | Fixed in the Franklin and Socrates stubs; Franklin loaded its manual with `repos.getContent` on 2026-12-18 (`tsk_1834970f37`). The tennis bots keep their fallback until retired |
| No OKRs in `tools.memory` (scope `work`); SuppCo doesn't write them down | Ranking and the Dawn Brief score against Linear projects and stated priorities instead | Chief of staff gathers OKR evidence and proposes a quarter's OKRs (`bot-franklin`, OKR gathering) |
| `tools.memory.search("kevin")` returns 0 items | Shared memory is empty; bots know only what their manuals say | Fills as bots work; seed preferences and repo facts if needed |
| Executor `slack` app exposes 0 tools | Nothing, since the chief of staff uses Grokbot's Slack connector | Reconnect Slack in Executor only if a Devin bot needs Slack |
| Tech-lead bootstrap said "Sampras isn't live yet" | Stale line in Federer's Memory Drive; its manual already routes to Sampras now that it's in Relay | Tell Federer once: "Sampras is live in Relay; route needs-Kevin to it" |
| Relay envelope and ledger not built to the spec | No `prd_rev` pinning, idempotency, or replay safety yet | `rollout.md` → Plumbing still to build |
| V1 bots still run under tennis names | Two naming schemes live at once | Giants rename in `rollout.md` |
| Engineering sub-org (`org-a94de963e237474b80860f8ebaf8546c`) has no triad | Only SuppCo is covered | Clone the Devin setup there when needed |
| Grokbot can't scope connectors per bot | Socrates (and McEnroe) can technically use Slack; only their manuals stop them | Slack refusal test on each shaper; revisit if Grokbot adds per-bot connectors |
| Generated manuals vs Devin's backport PRs | A Devin `/sdlc-learn` or fleet-coach PR on `SuppleCo/ai-tools` edits a generated `bot-*` file; the backport would drift from `.agent-fleet/manuals/` | `dot agent-fleet check` fails in CI on the backport; move the change into the template by hand |
| Memory upsert needs `category` and `subject` | Manuals say "key `x`"; bots must map it to `subject` + `dedupeKey` | Fine as is; bots read the signature. Revisit if writes fail |
