# Dispatching reviewers

Review sends one filled prompt to fresh-context, read-only reviewers, scaled to PR risk and size:

- **Small or low-risk PRs:** review directly, or dispatch 1 fresh reviewer (`rev-claude` or a single read-only subagent).
- **Large, cross-cutting, or high-risk PRs** (auth, billing, data, migrations, core architecture, or multi-model review requested): fan out to 2–3 reviewers across model families. Two model families catch more than one.

## With Herdr (`HERDR_ENV=1`)

Pick 1 reviewer (`rev-claude`) for small or low-risk PRs, or fan out to 2–3 (`rev-claude`, `rev-codex`, `rev-agy`) for large, cross-cutting, or high-risk PRs: `rev-claude` (Opus 5.5), `rev-codex` (GPT-6 Luna, read-only sandbox), and `rev-agy` (Gemini 4 Neon, plan mode, which leaves the checkout untouched). Save the filled prompt to `<scratchpad>/review-prompt.md`, then for each selected reviewer:

```bash
env_flags=()
for v in CLAUDE_CONFIG_DIR ANTHROPIC_API_KEY CLAUDE_CODE_OAUTH_TOKEN CODEX_HOME OPENAI_API_KEY; do
  val=$(printenv "$v") && env_flags+=(--env "$v=$val")
done
out=$(herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$PWD" --label <id> --no-focus "${env_flags[@]}")
pane=$(jq -r '.result.root_pane.pane_id' <<<"$out")
herdr agent start <id> --kind <kind> --pane "$pane" -- <args>
herdr agent prompt <id> "$(cat <scratchpad>/review-prompt.md)"
```

| id | `<kind>` | `<args>` |
|---|---|---|
| `rev-claude` | `claude` | `--model claude-opus-5-5` |
| `rev-codex` | `codex` | `-m gpt-6-luna -s read-only` |
| `rev-agy` | `agy` | `--model gemini-4-neon-high --mode plan` |

Never echo `env_flags`; it can hold secrets. Start all selected reviewers before waiting on any. Collect each with `herdr agent wait <id> --timeout 1800000`, then `herdr agent read <id> --source recent-unwrapped --lines 400`. If `agent start` returns `agent_not_ready`, read the pane: answer a trust-this-folder prompt with `herdr agent send-keys`, then `herdr agent wait <id>` before prompting.

## Without Herdr

Launch 1 `general-purpose` subagent for small or low-risk PRs, or 2 in parallel (`model: "opus"` and `model: "fable"`) for large, cross-cutting, or high-risk PRs, with the filled prompt as their task. Say in the verdict when every reviewer was Claude.
