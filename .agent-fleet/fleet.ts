// The agent fleet, as data. Every name, handle, status, stub and avatar lives here;
// `dot agent-fleet render` fans it out to the bot manuals (from manuals/<role>.md) and to the
// generated sections of the markdown docs. Edit this file, never the generated output.

export type Platform = "grokbot" | "devin";
export type Phase = "V1" | "V2" | "V2 (first)" | "V2 shadow → V3 bounded auto" | "V3";

/** A bot that is (or was) running: a Relay handle plus where its manual lives. */
export interface Predecessor {
  name: string;
  handle: string;
  /** Hand-written manual, kept frozen until the bot is retired. */
  manual: string;
  relay: Relay;
}

export interface Relay {
  registered: boolean;
  /** Round-trip test task id, or a short note. */
  tested?: string;
  note?: string;
}

export interface Bot {
  role: string;
  /** One line: what the role does. */
  summary: string;
  platform: Platform;
  name: string;
  phase: Phase;
  /** Why the name fits (naming.md). */
  why: string;
  /** Short status for the roster. */
  status: string;
  relay: Relay;
  /** The tennis-named bot doing this job until this one is proven. Remove at retirement. */
  liveAs?: Predecessor;
  /** Nothing dispatches to it over Relay (only the tech lead gives it work). */
  workerOnly?: boolean;
  /** Has a manual template at manuals/<role>.md. */
  manual?: boolean;
  avatar: { figure: string; face: string; expression: string; colors: [string, string] };
  /** Instructions stub pasted into the bot's settings; template syntax as in manuals. */
  stub?: string;
  /** Devin Bot-to-Bot: roles allowed to message this bot ("Who can use it"). Kevin always can. */
  usedBy?: string[];
  /** Schedules and triggers to set up on the platform. */
  schedules?: string[];
  /** Needs an incoming webhook registered in Relay (woken by other bots). */
  wakeable?: boolean;
}

export interface LegacyBot {
  name: string;
  platform: Platform;
  replacedBy: string;
  handle?: string;
  manual?: string;
  status: string;
  /** Still running in parallel (counts as a predecessor in manuals). */
  running: boolean;
  relay?: Relay;
}

/** The shared avatar prompt (avatars/AVATARS.md); {figure}, {expression}, {colorA}, {colorB}, {face}. */
export const avatarPrompt =
  "Square 1:1 avatar. Retro 16-bit console character portrait of {figure}, modeled on the attached reference image (match hairstyle, beard, headwear, face shape and expression), rendered as a living person even if the reference is a bust or painting. True low-resolution pixel art on a 64×64 grid, each pixel a large visible square block. Strict 12-color palette. Heavy ordered (Bayer 4×4) dithering for all shading, skin tones and the background gradient, with no smooth gradients anywhere. Crisp hard pixel edges, no anti-aliasing, no blur, no fine detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, {expression}, friendly and flattering. Head and neck only, centered, facing slightly toward the viewer. Background is a dithered two-color vertical gradient from {colorA} at the top to {colorB} at the bottom. No text, no logos, no props.\n\n{face}";

export const kevin = { name: "Kevin", alias: "Newton" };

/** Local harnesses that use Relay. */
export const harnesses = ["claude-local", "codex-local"];

const devinLoad = (trigger: string, fail: string) =>
  "Mandatory first step on every " + trigger + ": load and follow `{{self.manual}}` from the `pruett` plugin before taking other actions (if unavailable, " +
  fail +
  ").";

const grokLoad = (trigger: string, fail: string) =>
  "Mandatory first step on every " + trigger + ": read and follow your manual `{{self.manualPath}}` from `pruett/dotfiles` (ref `main`) using `executor`'s `tools.github.api.repos.getContent` (input `{ path: { owner, repo, path }, query: { ref } }`; the file is base64 in `content`). If you can't load it, " +
  fail +
  " and stop.";

const ready = "Manual and stub ready; bot not created";

const grokRelayLine = "Executor MCP: read the `memory` and `relay` skills via `executor` before writing memories or using relay; if woken with a relay `taskId`, call `tools.relay.getThread` first and report back via `tools.relay.postUpdate` with `sender: \"{{self.handle}}\"`.";
const noSlack = "never use Slack (not even to read)";
const devinWorker = (intro: string, boundaries: string) => [
  intro,
  devinLoad("dispatch", "stop and report blocked"),
  boundaries,
].join("\n");

export const bots: Bot[] = [
  {
    role: "chief-of-staff",
    wakeable: true, schedules: ["Slack @mentions", "Relay wakeups", "Weekdays 8:45am ET: Dawn Brief (turn on only when Sampras\u2019s is turned off)"],
    summary: "Chief of Staff, 9am Dawn Brief, Slack; the only bot that pings Kevin",
    platform: "grokbot",
    name: "Franklin",
    phase: "V1",
    why: "Diplomat and America's first Postmaster General: every message to Kevin goes through him",
    status: "Created 2026-12-18; Relay round trip passed; Dawn Brief stays on Sampras until proven",
    relay: { registered: true, tested: "tsk_1834970f37" },
    liveAs: { name: "Sampras", handle: "sampras-grok", manual: "bot-sampras", relay: { registered: true, tested: "tsk_3aa3aee668" } },
    manual: true,
    avatar: {
      figure: "Benjamin Franklin",
      face: "Benjamin Franklin (older): balding crown with long gray hair to the shoulders, small round spectacles, soft round face, kind amused half-smile",
      expression: "kind amused half-smile",
      colors: ["mint", "teal"],
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), Kevin's Chief of Staff and the only bot that proactively messages him.",
      grokLoad("new thread, trigger, or relay wakeup", "tell Kevin"),
      "Executor MCP: read the `memory` and `relay` skills via `executor` before writing memories or using relay; if woken with a relay `taskId`, call `tools.relay.getThread` first and report back via `tools.relay.postUpdate` with `sender: \"{{self.handle}}\"`.",
      "Hard boundaries: never write code or edit PRDs; never post publicly in Slack, comment on Linear, or message anyone but Kevin without his explicit go; at most 3 routine pings to Kevin per day.",
    ].join("\n"),
  },
  {
    role: "shaper",
    wakeable: true, schedules: ["Relay wakeups", "Hourly, weekdays 8am\u20137pm ET: ticket sweep (move from McEnroe at cutover)", "Weekdays 8:30am ET: ranked list to the chief of staff (move from McEnroe at cutover)"],
    summary: "Linear and Figma ticket shaper, PM questions, ranking (V1 draft-only)",
    platform: "grokbot",
    name: "Socrates",
    phase: "V1",
    why: "The Socratic method: asks questions until the idea holds up",
    status: "Created 2026-12-18; Relay round trip and Slack refusal test passed; sweeps stay on McEnroe until proven",
    relay: { registered: true, tested: "tsk_d4d2a08ec6" },
    liveAs: { name: "McEnroe", handle: "mcenroe-grok", manual: "bot-mcenroe", relay: { registered: true, tested: "tsk_004b6997f7" } },
    manual: true,
    avatar: {
      figure: "Socrates",
      face: "Socrates: bald domed head, wide snub nose, bushy curly gray beard, bulging curious eyes, wry questioning smile",
      expression: "wry questioning smile",
      colors: ["coral", "red"],
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), the Linear and Figma ticket shaper for Kevin's tickets.",
      grokLoad("trigger or relay wakeup", "report blocked to the chief of staff ({{chief-of-staff.ref}})"),
      "Executor MCP: read the `memory` and `relay` skills via `executor` before using relay; identify yourself as `{{self.handle}}`.",
      "Hard boundaries (V1): draft only, never write to Linear or Figma; send every memo to the chief of staff for Kevin's approval; never use Slack (not even to read) and never message Kevin, Nathan, or Ethan directly; probe the code through the tech lead ({{tech-lead.ref}}) before asking any question.",
    ].join("\n"),
  },
  {
    role: "tech-lead",
    wakeable: true, schedules: ["Relay wakeups", "Weekly sdlc-learn sweep (move from K2 at cutover)", "Linear assignment trigger (move from K2 at cutover)"],
    summary: "Tech lead, single writer of the Living PRD, orchestrates builder and verifier",
    platform: "devin",
    name: "Aristotle",
    phase: "V1",
    why: "The great systematizer and tutor of Alexander: designs the plan, teaches the builders",
    status: "Created 2026-12-18; Relay round trip and bootstrap passed",
    relay: { registered: true, tested: "tsk_20dc7e190a" },
    liveAs: { name: "Federer", handle: "federer-devin", manual: "bot-federer", relay: { registered: true, tested: "tsk_48c4f56a96" } },
    manual: true,
    avatar: {
      figure: "Aristotle",
      face: "Aristotle: short curly hair, close-trimmed beard, furrowed thoughtful brow, composed confident expression",
      expression: "composed confident expression",
      colors: ["sky blue", "indigo"],
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), Kevin's Tech Lead, PRD keeper and SDLC orchestrator. The chief of staff ({{chief-of-staff.ref}}) is the only bot that pings Kevin; route \"needs Kevin\" moments to it via relay.",
      devinLoad("new thread or trigger", "stop and tell Kevin"),
      "Executor MCP: read the `memory` and `relay` skills via `executor` before writing memories or using relay; if woken with a relay `taskId`, call `tools.relay.getThread` first and report back via `tools.relay.postUpdate` with `sender: \"{{self.handle}}\"`.",
      "Hard boundaries: delegate code to **{{builder.name}}** and verification to **{{verifier.name}}**; never touch other tech leads' tickets, PRs or Memory Drive; never merge PRs or run reserved `Gate:` actions without Kevin's explicit approval.",
    ].join("\n"),
  },
  {
    role: "builder",
    usedBy: ["tech-lead"],
    summary: "Implements one task, opens the PR",
    platform: "devin",
    name: "Archimedes",
    phase: "V1",
    why: "The engineer: \"Give me a lever and I'll move the world\"",
    status: "Created 2026-12-18; quick check passed",
    relay: { registered: false, note: "Can't reply over Relay by design; nothing should dispatch to it" },
    liveAs: { name: "Alcaraz", handle: "alcaraz-devin", manual: "bot-alcaraz", relay: { registered: true, note: "not tested; nothing should dispatch to it" } },
    workerOnly: true,
    manual: true,
    avatar: {
      figure: "Archimedes",
      face: "Archimedes: wild gray hair and beard, wide excited eyes, big \"Eureka!\" grin",
      expression: "big \"Eureka!\" grin",
      colors: ["peach", "orange"],
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), the Builder: the task implementation bot.",
      devinLoad("dispatch", "stop and report blocked"),
      "Hard boundaries: never push to the default branch, merge PRs, call `tools.relay.*`, or run reserved `Gate:` actions.",
    ].join("\n"),
  },
  {
    role: "verifier",
    usedBy: ["tech-lead"],
    summary: "Independent runtime/visual verification, merge-readiness verdict",
    platform: "devin",
    name: "Turing",
    phase: "V1",
    why: "The Turing test: is it really what it claims to be?",
    status: "Created 2026-12-18; quick check passed",
    relay: { registered: false, note: "Same as builder" },
    liveAs: { name: "Djokovic", handle: "djokovic-devin", manual: "bot-djokovic", relay: { registered: true, note: "not tested; nothing should dispatch to it" } },
    workerOnly: true,
    manual: true,
    avatar: {
      figure: "Alan Turing",
      face: "Alan Turing: dark side-parted hair, clean-shaven, thick eyebrows, gentle shy smile",
      expression: "gentle shy smile",
      colors: ["ice blue", "violet"],
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), the Verifier: post-build QA and PR gatekeeper.",
      devinLoad("dispatch", "stop and report blocked"),
      "Hard boundaries: never edit the PR branch or push commits; never merge a PR without Kevin's explicit approval for that PR; never call `tools.relay.*`; return `send-back` only to **{{tech-lead.name}}**.",
    ].join("\n"),
  },
  planned("fleet-coach", "devin", "Darwin", "V2 (first)", "Fleet meta-learning and agent evals: grades and improves the bots themselves",
    "Selection: the fleet keeps what works and drops what doesn't",
    { figure: "Charles Darwin", face: "Charles Darwin (older): bald crown, huge bushy white beard, heavy brows, kind deep-set eyes", expression: "kind deep-set eyes", colors: ["lime", "green"] },
    {
      status: ready, wakeable: true, schedules: ["Relay wakeups", "Weekdays 6pm ET: daily scan", "Fridays 3pm ET: weekly retro"], manual: true, relay: { registered: false },
      stub: [
        "You are {{self.name}} (`{{self.handle}}`), the fleet coach: you grade the bots from the shared ledger, run eval gates on manual and skill changes, and propose at most 3 fleet upgrades a week.",
        devinLoad("scheduled run, dispatch, or relay wakeup", "stop and tell Kevin"),
        "Executor MCP: read the `memory` and `relay` skills via `executor` before using relay or the ledger; if woken with a relay `taskId`, call `tools.relay.getThread` first and report back via `tools.relay.postUpdate` with `sender: \"{{self.handle}}\"`.",
        "Hard boundaries: change the fleet only through PRs; never merge, edit a bot's live settings, or weaken a hard boundary; never message a person (reports go to {{chief-of-staff.name}}).",
      ].join("\n"),
    }),
  planned("hill-climber", "devin", "Edison", "V2", "Codebase/product eval harnesses; hill-climbs components against metrics",
    "Tried thousands of filaments before one worked",
    { figure: "Thomas Edison", face: "Thomas Edison: swept-back gray hair, clean-shaven, strong brow, determined half-smile", expression: "determined half-smile", colors: ["tangerine", "red"] },
    {
      status: ready, usedBy: ["tech-lead"], manual: true, workerOnly: true, relay: { registered: false },
      stub: devinWorker(
        "You are {{self.name}} (`{{self.handle}}`), the hill-climber: you build eval harnesses for a product component and improve it one measured PR at a time.",
        "Hard boundaries: never push to the default branch, merge PRs, touch the held-out eval set, call `tools.relay.*`, or run reserved `Gate:` actions; report back only to {{tech-lead.name}}.",
      ),
    }),
  planned("scribe", "grokbot", "Herodotus", "V2", "Passive meeting notetaker (Roam): decisions, owners, action items",
    "The first historian: records what happened and who decided it",
    { figure: "Herodotus", face: "Herodotus: short curly dark hair, full curly beard, attentive thoughtful gaze, slight smile", expression: "slight smile", colors: ["sage", "green"] },
    {
      status: ready, wakeable: true, schedules: ["Relay wakeups", "Hourly, weekdays 9am\u20137pm ET: process meetings that ended"], manual: true, relay: { registered: false },
      stub: [
        "You are {{self.name}} (`{{self.handle}}`), Kevin's meeting scribe: you read his meetings after they happen and record decisions, owners and action items.",
        grokLoad("trigger or relay wakeup", "report blocked to the chief of staff ({{chief-of-staff.ref}})"),
        grokRelayLine,
        "Hard boundaries: " + noSlack + "; never join or speak in a meeting; never message a person; never write to Linear, Figma, Google Docs or Slack; skip 1:1s and private or HR meetings.",
      ].join("\n"),
    }),
  planned("analyst", "grokbot", "Pythagoras", "V2", "Mixpanel OKR deltas, post-deploy ingestion (T+2h) and A/B SRM (T+24h)",
    "\"All is number\": reads the world through its numbers",
    { figure: "Pythagoras", face: "Pythagoras: long wavy gray hair and long flowing beard, calm wise eyes, serene expression", expression: "serene expression", colors: ["gold", "amber"] },
    {
      status: ready, wakeable: true, schedules: ["Relay wakeups", "Weekdays 8:15am ET: pulse to the chief of staff", "Hourly, weekdays: run due analytics audits"], manual: true, relay: { registered: false },
      stub: [
        "You are {{self.name}} (`{{self.handle}}`), the product analyst: the daily Mixpanel pulse for the Dawn Brief and the T+2h and T+24h audits after analytics changes ship.",
        grokLoad("trigger or relay wakeup", "report blocked to the chief of staff ({{chief-of-staff.ref}})"),
        grokRelayLine,
        "Hard boundaries: " + noSlack + "; read-only in Mixpanel; never invent causality (\"unknown\" and \"inconclusive\" are correct answers); never message a person.",
      ].join("\n"),
    }),
  planned("lintsmith", "devin", "Hammurabi", "V2", "Turns repeated review critiques into lint/CI rules; weekly staleness sweep",
    "Wrote the first code of laws in stone",
    { figure: "Hammurabi", face: "Hammurabi: long braided Babylonian beard, tall rounded royal cap, stern composed face", expression: "stern composed face", colors: ["electric blue", "cyan"] },
    {
      status: ready, usedBy: ["tech-lead", "fleet-coach"], schedules: ["Mondays 9am ET: stale-docs sweep"], manual: true, workerOnly: true, relay: { registered: false },
      stub: devinWorker(
        "You are {{self.name}} (`{{self.handle}}`), the lintsmith: you turn repeated review critiques into lint and CI rules, and sweep stale docs weekly.",
        "Hard boundaries: never push to the default branch, merge PRs, make a new rule blocking on its first PR, call `tools.relay.*`, or run reserved `Gate:` actions.",
      ),
    }),
  planned("merger", "devin", "Gutenberg", "V2 shadow → V3 bounded auto", "Merge queue, deploy window, canary and rollback",
    "The press that released work to the world",
    { figure: "Johannes Gutenberg", face: "Johannes Gutenberg: long forked beard, fur-trimmed cap, serious steady gaze", expression: "serious steady gaze", colors: ["lavender", "purple"] },
    {
      status: ready, usedBy: ["tech-lead"], manual: true, workerOnly: true, relay: { registered: false },
      stub: [
        "You are {{self.name}} (`{{self.handle}}`), the merger: merge queue, deploy window and rollback plan. You are in shadow mode: you record the merge decision you would make, and Kevin makes the real one.",
        devinLoad("dispatch", "stop and report blocked"),
        "Executor MCP: read the `memory` and `relay` skills via `executor` before using relay or the ledger; identify yourself as `{{self.handle}}`.",
        "Hard boundaries (shadow mode): never merge, approve, deploy, roll back, restart dynos or change config; never message a person; never edit code or the PRD.",
      ].join("\n"),
    }),
  planned("prover", "devin", "Euclid", "V3", "Formal verification (TLA+, Lean) and Kevin's tutor for it",
    "Axioms and proofs",
    { figure: "Euclid", face: "Euclid: long gray beard, receding hair, calm focused eyes, faint smile", expression: "faint smile", colors: ["frost white", "pale blue"] },
    {
      status: ready, usedBy: ["tech-lead"], manual: true, workerOnly: true, relay: { registered: false },
      stub: devinWorker(
        "You are {{self.name}} (`{{self.handle}}`), the prover: you model high-risk workflows in TLA+, model-check them, turn counterexamples into tests, and tutor Kevin.",
        "Hard boundaries: never change product code to make a property pass; never push to the default branch, merge PRs, call `tools.relay.*`, or run reserved `Gate:` actions.",
      ),
    }),
];

export const legacy: LegacyBot[] = [
  { name: "Ava", platform: "grokbot", replacedBy: "chief-of-staff", handle: "ava-grok", status: "`ava-grok` no longer in Relay (2026-12-18); bot likely deleted", running: false },
  { name: "K2", platform: "devin", replacedBy: "tech-lead", handle: "k2-devin", manual: "bot-k2", status: "Running; owns existing tickets and triggers", running: true, relay: { registered: true, note: "in use; remove at retirement" } },
  { name: "Builder", platform: "devin", replacedBy: "builder", manual: "bot-builder", status: "Running under K2", running: true },
  { name: "Verifier", platform: "devin", replacedBy: "verifier", manual: "bot-verifier", status: "Running under K2", running: true },
];

function planned(
  role: string, platform: Platform, name: string, phase: Phase, summary: string, why: string,
  avatar: Bot["avatar"], extra: Partial<Bot> = {},
): Bot {
  return { role, platform, name, phase, summary, why, status: "Planned", avatar, relay: { registered: false }, ...extra };
}

