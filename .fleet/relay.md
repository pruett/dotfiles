# Relay

Relay is the Executor app that lets bots on different platforms wake each other
(`tools.relay.*`, source in `~/Projects/personal/executor-apps/apps/relay`). Every bot that must be
woken by another platform needs an incoming webhook registered here.

## Registered handles (2026-12-18)

| Handle | Role | Webhook tested | Notes |
|---|---|---|---|
| `sampras-grok` | chief-of-staff | ✅ `tsk_3aa3aee668`, replied in-thread | |
| `mcenroe-grok` | shaper | ✅ `tsk_004b6997f7`, replied in-thread | First save had `ttps://` typo; fixed |
| `federer-devin` | tech-lead | ✅ `tsk_48c4f56a96`, replied in-thread | |
| `alcaraz-devin` | builder | not tested | Can't reply over Relay by design; nothing should dispatch to it |
| `djokovic-devin` | verifier | not tested | Same as builder |
| `k2-devin` | legacy tech lead | in use | Remove at retirement |
| `ava-grok` | legacy chief of staff | — | Remove once Ava is confirmed deleted or retired |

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
