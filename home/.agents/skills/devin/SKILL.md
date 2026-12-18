---
name: devin
description: "Run the Devin CLI against the right Function Health sub-org (SuppCo or Engineering) with `devin` or `devin-as`. Use before any `devin` command: starting a session, `devin -p`, `devin auth`, `devin cloud`, or switching sub-orgs."
---

# Devin

Devin runs on a single Function Health Enterprise login (`functionhealth.devinenterprise.com`, stored in `~/.local/share/devin`) with two sub-orgs sharing `~/.config/devin/config.json`. Both `devin` and `devin-as` always pass `--cloud` (driving Devin Cloud sessions, never the local agent).

| Sub-org | Org ID | Command | Work it covers |
|---|---|---|---|
| **SuppCo** *(default)* | `org-55c927aacc88411392a8b728edfd4ff1` | `devin …` or `devin-as suppco …` | SuppCo repos (`SuppleCo/web`, `SuppleCo/backend`) and tasks — has SuppCo's MCP servers configured |
| **Engineering** | `org-a94de963e237474b80860f8ebaf8546c` | `devin-as engineering …` *(alias: `functionhealth`, `fh`)* | Function Health engineering repos (`Function-Health/*`, `Function-Rainbow/*`) |

Everything after the sub-org name passes straight to `devin` with `--config` overriding `devin.org_id` while keeping all other settings from `~/.config/devin/config.json`.

## CLI vs. Executor `relay`

- **Use Executor `tools.relay.*`** (`dispatchToBot` to `aristotle-devin`, or `dispatchToDevin` for an ad-hoc org session) when delegating work that should be tracked in the shared relay ledger and visible across planes (`franklin-grok`, `aristotle-devin`, `claude-local`).
- **Use `devin` / `devin-as` CLI** for direct CLI control, auth, plugin install/update, or quick one-off sessions outside the relay ledger.

## Check login and sub-orgs

- `devin-as` alone prints login status and both sub-orgs (noting which is the default for plain `devin`).
- `devin auth status` shows the logged-in Function Health account.
- `devin cloud drs whoami` / `devin-as engineering cloud drs whoami` confirms the active `org_id`.
- If the login ever points to the wrong host, run `devin auth logout && devin auth login` and sign in to `functionhealth.devinenterprise.com` in the browser.
