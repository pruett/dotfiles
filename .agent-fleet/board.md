# Board

Board is the Executor app that lets bots on different platforms wake each other and share one
thread per ticket (`tools.board.*`, source in `~/Projects/personal/executor-apps/apps/board`).
It replaced the Relay app, deleted 2026-12-21. Every bot that must be woken by another platform
needs an incoming webhook registered here.

## Registered handles

<!-- fleet:board-handles -->
| Handle | Role | Registered / tested | Notes |
|---|---|---|---|
| `franklin-grok` | chief-of-staff | ✅ `tsk_1834970f37` |  |
| `socrates-grok` | shaper | ✅ `tsk_d4d2a08ec6` |  |
| `aristotle-devin` | tech-lead | ✅ `tsk_20dc7e190a` |  |
| `archimedes-devin` | builder | not registered | Nothing dispatches to it over Board; only Bot-to-Bot |
| `turing-devin` | verifier | not registered | Nothing dispatches to it over Board; only Bot-to-Bot |
| `darwin-devin` | fleet-coach | ✅ `thr_9604df158b` |  |
| `edison-devin` | hill-climber | not registered | Nothing dispatches to it over Board; only Bot-to-Bot |
| `herodotus-grok` | scribe | ✅ `tsk_4eb8fa0714` |  |
| `galileo-grok` | analyst | ✅ `thr_f4583c53aa` |  |
| `hammurabi-devin` | lintsmith | not registered | Nothing dispatches to it over Board; only Bot-to-Bot |
| `gutenberg-devin` | merger | not registered | Nothing dispatches to it over Board; only Bot-to-Bot |
| `euclid-devin` | prover | not registered | Nothing dispatches to it over Board; only Bot-to-Bot |
| `claude-local` | local harness | no webhook | Dispatches and takes over tasks |
| `codex-local` | local harness | no webhook | Dispatches and takes over tasks |
<!-- /fleet:board-handles -->

Devin orgs linked for ad-hoc sessions: `FunctionHealth/SuppCo` and `FunctionHealth/engineering`
(`tools.board.listAccounts`).

## Registering a bot

1. In the bot's platform settings, add an **incoming webhook trigger** (Grokbot and Devin both show a
   URL and a signing secret). Copy the setup of a bot that already has one if the menu is unclear.
2. In the Executor dashboard, **Board → Accounts** → add a bot webhook under the bot's handle with
   that URL and secret. Enter secrets there, never in chat.
3. Check: `tools.board.listAccounts({})` lists the handle with `hasSigningSecret: true`.

## Testing a bot (round trip)

From any Executor session as `claude-local`:

```js
const t = await tools.board.open({
  sender: "claude-local", wake: ["<handle>"],
  title: "Wiring check: Board round trip",
  body: "Connection test from claude-local, no work and no messages to anyone. Boot your manual, call tools.board.read for this thread, then reply with tools.board.post({ threadId, sender: \"<handle>\", status: \"completed\", body: <short readiness checklist> }).",
});
// t.deliveries[0].ok must be true (HTTP 200); then poll tools.board.read({ threadId: t.thread.id })
```

From a shell: `executor call tools.board.read --input '{"threadId":"thr_..."}'`.
A failed delivery shows up in `tools.board.inbox({ bot: "<handle>" })`; retry with
`tools.board.retryDeliveries`.
