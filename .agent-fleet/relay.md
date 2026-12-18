# Relay

Relay is the Executor app that lets bots on different platforms wake each other
(`tools.relay.*`, source in `~/Projects/personal/executor-apps/apps/relay`). Every bot that must be
woken by another platform needs an incoming webhook registered here.

## Registered handles (2026-12-18)

`ava-grok` is no longer registered (gone from `listAccounts` on 2026-12-18).

<!-- fleet:relay-handles -->
| Handle | Role | Registered / tested | Notes |
|---|---|---|---|
| `franklin-grok` | chief-of-staff | ✅ `tsk_1834970f37` |  |
| `sampras-grok` | chief-of-staff (Sampras, until Franklin is proven) | ✅ `tsk_3aa3aee668` | |
| `socrates-grok` | shaper | ✅ `tsk_d4d2a08ec6` |  |
| `mcenroe-grok` | shaper (McEnroe, until Socrates is proven) | ✅ `tsk_004b6997f7` | |
| `aristotle-devin` | tech-lead | ✅ `tsk_20dc7e190a` |  |
| `federer-devin` | tech-lead (Federer, until Aristotle is proven) | ✅ `tsk_48c4f56a96` | |
| `archimedes-devin` | builder | not registered | Nothing dispatches to it over Relay; only Bot-to-Bot |
| `alcaraz-devin` | builder (Alcaraz, until Archimedes is proven) | not tested; nothing should dispatch to it | |
| `turing-devin` | verifier | not registered | Nothing dispatches to it over Relay; only Bot-to-Bot |
| `djokovic-devin` | verifier (Djokovic, until Turing is proven) | not tested; nothing should dispatch to it | |
| `darwin-devin` | fleet-coach | not registered |  |
| `edison-devin` | hill-climber | not registered | Nothing dispatches to it over Relay; only Bot-to-Bot |
| `herodotus-grok` | scribe | ✅ `tsk_4eb8fa0714` |  |
| `pythagoras-grok` | analyst | ✅ `tsk_d99c8012bf` |  |
| `hammurabi-devin` | lintsmith | not registered | Nothing dispatches to it over Relay; only Bot-to-Bot |
| `gutenberg-devin` | merger | not registered | Nothing dispatches to it over Relay; only Bot-to-Bot |
| `euclid-devin` | prover | not registered | Nothing dispatches to it over Relay; only Bot-to-Bot |
| `k2-devin` | legacy tech-lead (K2) | in use; remove at retirement | |
| `claude-local` | local harness | no webhook | Dispatches and takes over tasks |
| `codex-local` | local harness | no webhook | Dispatches and takes over tasks |
<!-- /fleet:relay-handles -->

Devin org linked for ad-hoc sessions: `suppco` (`org-55c927aacc88411392a8b728edfd4ff1`).

## Registering a bot

1. In the bot's platform settings, add an **incoming webhook trigger** (Grokbot and Devin both show a
   URL and a signing secret). Copy the setup of a bot that already has one if the menu is unclear.
2. In the Executor dashboard, **Relay → Accounts** → add a Bot Webhook Callback under the bot's
   handle with that URL and secret. Enter secrets there, never in chat.
3. Check: `tools.relay.listAccounts({})` lists the handle with `hasSigningSecret: true`.

## Testing a bot (round trip)

From any Executor session as `claude-local`:

```js
const t = await tools.relay.dispatchToBot({
  ownerBot: "claude-local", targetBot: "<handle>",
  title: "Wiring check: relay round-trip",
  prompt: "Connection test from claude-local, no work and no messages to anyone. Load your manual, call tools.relay.getThread for this taskId, then reply with tools.relay.postUpdate({ taskId, sender: \"<handle>\", status: \"completed\", kind: \"completion\", message: <short readiness checklist> }).",
});
// t.webhookDelivery.ok must be true (HTTP 200); then poll tools.relay.getThread({ taskId: t.task.id })
```

From a shell: `executor call tools.relay.getThread --input '{"taskId":"tsk_..."}'`.
A failed delivery shows the target URL in `webhookDelivery.errorText`, which catches URL typos.

## Envelope (target design, from the spec §4D)

Every cross-platform call is keyed by `linear_id` and carries `task_id`, `from`, `to`,
`intent` (`ask | do | report`), `prd_rev`, `head_sha`, `base_sha`, `idem_key`, `refs`, `reply_to`,
`deadline`, `evidence`. Today's `dispatchToBot` covers `title`, `prompt`, `ownerBot`, `targetBot`,
`repo`, `linearIssue`, `contextRefs`; the rest is not built yet (see `open-issues.md`).
