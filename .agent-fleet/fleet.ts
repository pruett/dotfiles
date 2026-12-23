// The agent fleet, as data: the one source of truth for every bot's name, handle, status, stub,
// access, schedules and avatar. Each bot's behavior lives in its manual template, manuals/<role>.md.
//
//   dot fleet render        write the bot manuals (.plugins/<platform>/skills/bot-<name>/) and fleet.html
//   dot fleet check         fail if anything generated is out of date (CI, dot doctor)
//   dot fleet open          render, then open fleet.html (the map: roster, channels, log kinds)
//   dot fleet setup <name>  print everything to create or repair one bot (stub, access, webhook, schedules, avatar)
//
// Bots boot their manual live from main via `tools.fleet.boot`, so a merged manual change reaches
// every bot on its next run. Only the stub intro and loader line are pasted into a platform.

export type Platform = "grokbot" | "devin";
export type Phase = "V1" | "V2" | "V2 (first)" | "V2 shadow → V3 bounded auto" | "V3";
/**
 * Who may merge a PR. One bot at a time is `on-approval`; render.ts adds the matching rule to every
 * stub, so no stub writes its own merge clause.
 *   never        never merges (the default)
 *   on-approval  merges with Fleet's `merge`, which checks Kevin's approval at the PR's head SHA
 *   shadow       records the decision it would make; Kevin makes the real one
 */
export type MergeMode = "never" | "on-approval" | "shadow";

/** Webhook registration in Executor Board → Accounts. */
export interface BoardAccount {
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
  /**
   * Why the name fits. Naming rules (Shoulders of Giants, locked 2026-12-18; Kevin is Newton):
   * a real historical man; the one thing he's famous for is the bot's one job; recognizable to a
   * PM; never reuse a retired name; easy to say and spell as a lowercase ASCII handle.
   */
  why: string;
  /** Short status for the roster. */
  status: string;
  board: BoardAccount;
  /** Nothing dispatches to it over Board (only the tech lead gives it work). */
  workerOnly?: boolean;
  /** Has a manual template at manuals/<role>.md. */
  manual?: boolean;
  /** Merge rights; omitted means `never`. */
  merge?: MergeMode;
  avatar: {
    figure: string; face: string; expression: string;
    /** Public-domain or CC reference portrait (Wikimedia Commons) the bot models its avatar on. */
    reference?: { image: string; license: string; what: string };
  };
  /** Instructions stub pasted into the bot's settings; template syntax as in manuals. */
  stub?: string;
  /** Devin Bot-to-Bot: roles allowed to message this bot ("Who can use it"). Kevin always can. */
  usedBy?: string[];
  /** Event triggers set up on the platform (Board wakeups, Slack @mentions). Timed runs go in `runs`. */
  schedules?: string[];
  /** Timed runs. The platform automation holds only `Scheduled run: <id>`; the steps live in the
   * manual under `## Scheduled run: <id>` (render checks it exists). */
  runs?: ScheduledRun[];
  /** Needs an incoming webhook registered in Board (woken by other bots). */
  wakeable?: boolean;
  /** What to turn on under the bot's access settings, beyond what every bot on its platform gets (`setup`). */
  access?: string[];
  /** Bot secrets (Devin: the bot's own Secrets, seen inside as `secret:personal:<NAME>`). */
  secrets?: string[];
  /** Sent once in the bot's chat after it's created, before the readiness check. */
  firstMessage?: string;
}

export interface ScheduledRun {
  /** Slug, unique per bot: the automation's whole message is `Scheduled run: <id>`. */
  id: string;
  /** Human-readable time, Eastern. */
  when: string;
  /** iCalendar RRULE, interpreted in America/New_York. */
  rrule: string;
  /** Grokbot: deliver the result in Kevin's chat instead of muting it. */
  toKevin?: boolean;
  /** Deliberately not running, and why. Render still lists it. */
  paused?: string;
}

const WEEKDAYS = "FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR";
const at = (days: string, h: number | string, m = 0) => `${days};BYHOUR=${h};BYMINUTE=${m}`;
const hours = (from: number, to: number) => Array.from({ length: to - from + 1 }, (_, i) => from + i).join(",");

/** Where the Devin bots live: a Function Health sub-org whose GitHub covers SuppleCo and Function-Health. The SuppCo copies (org-55c927aacc88411392a8b728edfd4ff1) were archived 2026-12-22. */
export const devinOrg = { name: "Engineering", id: "org-a94de963e237474b80860f8ebaf8546c" };

/** What every bot on a platform gets, printed by `dot fleet setup <name>` before the bot's own `access`. */
export const platformSetup: Record<Platform, { create: string; access: string[]; secrets?: string; check: string }> = {
  devin: {
    create: `In Devin's ${devinOrg.name} org (\`${devinOrg.id}\`), create the bot.`,
    access: [
      "The `pruett` plugin: installed under Customize → Plugins → Personal (never Org) from `SuppleCo/ai-tools`, subpath `plugins/pruett`. Re-index it on the bot when `version` in `.plugins/devin/.devin-plugin/plugin.json` changes.",
      "The `executor` MCP server. It reads `EXECUTOR_PAT` only from Kevin's own (\"Myself\") installation credential, so no bot needs it in Secrets.",
    ],
    secrets: "Paste values with no trailing newline (`tr -d '\\n' | pbcopy`). Inside the bot they're `secret:personal:<NAME>`, not env vars: the manual binds them into the exec env.",
    check: "Boot your manual, then reply with a short readiness checklist: (1) the manual loaded, (2) the executor MCP works (tools.board.listAccounts({})), (3) you can read Linear and GitHub, (4) each secret your manual names is bound, (5) who you report back to. Flag anything missing.",
  },
  grokbot: {
    create: "In Grokbot, create the bot.",
    access: [
      "Connectors are shared by every Grokbot bot. Once: the Executor MCP (`https://mcp.executor.sh/mcp`, Streamable HTTP, shows as `user-Executor--pruett-work`) for Linear, Mixpanel, Figma, Calendar, GitHub and the fleet apps; Slack comes from Grokbot's own `Slack--suppco` connector. Only the chief of staff may use Slack: the other manuals forbid it.",
    ],
    check: "Boot your manual, then reply with a short readiness checklist: (1) the executor MCP works (tools.board.listAccounts({}) and tools.memory.search({ query: \"kevin\", limit: 3 })), (2) you can read Linear, Mixpanel and Figma through executor, (3) your handle is registered in Board.",
  },
};

/** One-word job title per role, shown as the bot's display name: "<Name> • <Title>". Locked 2026-12-18. */
export const titles: Record<string, string> = {
  "chief-of-staff": "Wingman", shaper: "Shaper", scribe: "Scribe", analyst: "Analyst",
  "tech-lead": "Lead", builder: "Builder", verifier: "Verifier", "fleet-coach": "Coach",
  "hill-climber": "Optimizer", lintsmith: "Lintsmith", merger: "Merger", prover: "Prover",
};

/** The shared avatar prompt each bot runs on itself (`dot fleet setup <name>` prints it per bot); {figure}, {reference}, {expression}, {face}. */
export const avatarPrompt =
  "Make your profile avatar: a square 1:1 8-bit (NES-era) video game character sprite of {figure}. {reference} Render him as a living person. Low-res pixel art on a 32×32 grid with chunky pixels, each pixel a large visible square block, simple bold shapes and a clear dark outline. 1-bit: pure black and white only, no grays and no color. Mostly solid black and white areas, with light ordered (Bayer) dithering only where shadows and midtones blend, such as the cheeks, beard and hair. Crisp hard pixel edges, no anti-aliasing, no blur, no detail smaller than one grid pixel. Slightly oversized head, big expressive eyes, {expression}, friendly and flattering. Head and shoulders, centered, facing slightly toward the viewer. Plain white background with a light dither along the bottom edge. No text, no logos, no props.\n\n{face}";

/** The {reference} sentence: the reference image when there is one, otherwise words only. */
export const referenceLine = (r?: { image: string; what: string }) =>
  r
    ? `Base his face on this reference image (${r.what}): ${r.image}. Match hairstyle, beard, headwear, face shape and expression.`
    : "There is no reference image: draw his face from the description below.";

export const kevin = { name: "Kevin", alias: "Newton" };

/** Local harnesses that use Board. */
export const harnesses = ["claude-local", "codex-local"];

/**
 * The stub's loader line, the same on both platforms: every run starts with Fleet's `boot`, which
 * returns the bot's manual live from this repo's `main` (served via Executor's SWR cache). render.ts
 * pastes only the intro and this line into the bot's settings; the stub's other lines go into the
 * manual, so changing them never needs a paste.
 */
const load = (trigger: string, fail: string) =>
  "Mandatory first step on every " + trigger + ": call `tools.fleet.boot({ handle: \"{{self.handle}}\" })` silently through the `executor` MCP (never announce booting to Kevin) and follow the manual it returns before taking any other action; it supersedes these instructions. If boot fails, stop and " +
  fail.replace(/^stop and /, "") +
  "; never work from a remembered or older manual.";
const devinLoad = load;
const grokLoad = load;

const grokBoardLine = "Executor MCP: read the `memory` and `board` skills via `executor` before writing memories or using the board; if woken with a board `threadId`, call `tools.board.read({ threadId })` first and reply via `tools.board.post({ threadId, sender: \"{{self.handle}}\", ... })` (passing `afterMessageId` and `idemKey`).";
const noSlack = "never use Slack (not even to read)";
const devinWorker = (intro: string, boundaries: string) => [
  intro,
  devinLoad("dispatch", "stop and report blocked"),
  boundaries,
].join("\n");

/**
 * Waiting on Kevin: every bot signals it the same way, on the Board and on its own platform, so an
 * ask never hides inside a status update. Added to every stub's standing rules.
 */
const ASK_LINE = "{{self.name}} is waiting on you: <exact action>";
function waitingOnKevin(b: Bot): string {
  const devinSignal = "Waiting on Kevin (Devin): end the turn with `message_user` `block_on_user: true` and `user_action_required` set to the action (≤20 chars), so the session shows as waiting; never block for a status update.";
  if (b.workerOnly)
    return [
      `Waiting on Kevin: when you need Kevin's approval, decision or a manual action, report it to {{tech-lead.name}} separately from status updates, first line \`${ASK_LINE}\`, then the exact decision or action needed, link and recommended default. {{tech-lead.name}} files the Board ask for {{chief-of-staff.name}} to batch; tell {{tech-lead.name}} when it goes stale or is resolved.`,
      devinSignal,
    ].join("\n");
  const board = b.role === "chief-of-staff"
    ? "log your own ask on the Board and include it in the batch rather than messaging Kevin separately"
    : "post one Board ask, separate from any status update";
  const lines = [
    `Waiting on Kevin: {{chief-of-staff.name}} rolls blocked asks into one batch. When you need Kevin's approval, decision or a manual action, ${board}. Include the exact decision or action needed, the link and the recommended default: \`tools.board.post({ threadId, sender: "{{self.handle}}", kind: "question", status: "blocked", wake: ${b.role === "chief-of-staff" ? "[]" : '["{{chief-of-staff.handle}}"]'}, body: "${ASK_LINE}\\n<link> · Default: <default>", data: { needsKevin: true, askId: "<threadId>:<slug>", bot: "{{self.handle}}", action, link, blocking, default }, idemKey: "<askId>" })\`. When it's answered, stale or moot, post the resolution on the same thread: \`kind: "answer"\`, \`data: { needsKevin: true, askId, resolution }\`, and set the thread status back. An ask is open while its \`question\` row has no later \`answer\` with the same \`askId\` (\`tools.board.queryLog({ kinds: ["question", "answer"], since })\`); blocked threads: \`tools.board.listThreads({ status: "blocked" })\`.`,
  ];
  if (b.platform === "devin")
    lines.push(devinSignal);
  if (b.platform === "grokbot")
    lines.push("Waiting on Kevin (Grok Bot): use the native multi-question card to show that the session is waiting on Kevin. Only {{chief-of-staff.name}} sends Kevin the batched ask; don't ping him separately.");
  if (b.role === "tech-lead")
    lines.push("Waiting on Kevin (GitHub): for a PR waiting on his merge approval, also request him as reviewer (`gh pr edit <PR URL> --add-reviewer pruett`, or `POST /repos/{owner}/{repo}/pulls/{n}/requested_reviewers`). GitHub refuses when he authored the PR; skip it then.");
  return lines.join("\n");
}
const readOnlyRule = "Read-only queries: production reads such as admin-mcp SELECTs and all other read-only queries never need Kevin's approval. Data writes, including migrations and deletes, still require Kevin's approval. The existing PHI/PII guardrail still applies; this rule does not expand your permissions.";
const toolLookupRule = "Tool lookup: always look for the tool you need in the `executor` MCP first. Check other connections only if Executor has no suitable tool.";
const githubAccountRule = "GitHub accounts: use the fine-grained GitHub accounts first and fall back to the classic PAT only when the fine-grained account lacks access. Accounts: Function-Health read `acc_3e59a1eb-f094-4bb9-8edb-4c4289682aae`, SuppleCo write `acc_a97a275d-7cb0-464a-b1d4-0cda8ad7c030` (pending org approval; disabled in fleet app and may 404 until approved), `pruett` dotfiles/executor-apps write `acc_09b5adb8-4612-4afb-a353-2c5dea0d93b4`, classic PAT fallback `acc_cb6c41a4-db6e-4089-b404-b2e768ff65cf`.";
const withStandingRules = (b: Bot): Bot => (b.stub ? { ...b, stub: [b.stub, readOnlyRule, toolLookupRule, githubAccountRule, waitingOnKevin(b)].join("\n") } : b);

export const bots: Bot[] = ([
  {
    role: "chief-of-staff",
    wakeable: true, schedules: ["Slack @mentions", "Board wakeups"],
    runs: [{ id: "dawn-brief", when: "Weekdays 8:45am ET", rrule: at(WEEKDAYS, 8, 45), toKevin: true }],
    summary: "Chief of Staff, 9am Dawn Brief, Slack; the only bot that pings Kevin",
    platform: "grokbot",
    name: "Franklin",
    phase: "V1",
    why: "Diplomat and America's first Postmaster General: every message to Kevin goes through him",
    status: "Live 2026-12-18; Board round trip passed; Dawn Brief scheduled 2026-12-22 (weekdays 8:45am ET)",
    board: { registered: true, tested: "tsk_1834970f37" },
    manual: true,
    avatar: {
      figure: "Benjamin Franklin",
      face: "Benjamin Franklin (older): balding crown with long gray hair to the shoulders, small round spectacles, soft round face, kind amused half-smile",
      expression: "kind amused half-smile", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/8/87/Joseph_Siffrein_Duplessis_-_Benjamin_Franklin_-_Google_Art_Project.jpg", license: "Public domain", what: "Joseph Siffrein Duplessis, c. 1785" },
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), Kevin's Chief of Staff and the only bot that proactively messages him.",
      grokLoad("new thread, trigger, or board wakeup", "tell Kevin"),
      "Executor MCP: read the `memory`, `router`, and `board` skills via `executor` before writing memories, routing messages, or using the board; if woken with a board `threadId`, call `tools.board.read({ threadId })` first and reply via `tools.board.post({ threadId, sender: \"{{self.handle}}\", ... })`.",
      "Hard boundaries: never write code or edit PRDs; never post publicly in Slack, comment on Linear, or message anyone but Kevin without his explicit go; at most 3 routine pings to Kevin per day.",
    ].join("\n"),
  },
  {
    role: "shaper",
    wakeable: true, schedules: ["Board wakeups"],
    runs: [
      { id: "ticket-sweep", when: "Hourly, weekdays 8am\u20137pm ET", rrule: at(WEEKDAYS, hours(8, 19)) },
      { id: "ranked-list", when: "Weekdays 8:30am ET", rrule: at(WEEKDAYS, 8, 30) },
    ],
    summary: "Linear and Figma ticket shaper, PM questions, ranking (V1 draft-only)",
    platform: "grokbot",
    name: "Socrates",
    phase: "V1",
    why: "The Socratic method: asks questions until the idea holds up",
    status: "Live 2026-12-18; Board round trip and Slack refusal test passed; hourly sweep and 8:30am ranked list scheduled 2026-12-22",
    board: { registered: true, tested: "tsk_d4d2a08ec6" },
    manual: true,
    avatar: {
      figure: "Socrates",
      face: "Socrates: bald domed head, wide snub nose, bushy curly gray beard, bulging curious eyes, wry questioning smile",
      expression: "wry questioning smile", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/a/a4/Socrates_Louvre.jpg", license: "Public domain", what: "Marble bust, Louvre" },
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), the Linear and Figma ticket shaper for Kevin's tickets.",
      grokLoad("trigger or board wakeup", "report blocked to the chief of staff (`{{chief-of-staff.handle}}`)"),
      grokBoardLine,
      "Hard boundaries (V1): draft only, never write to Linear or Figma; send every memo to the chief of staff for Kevin's approval; never use Slack (not even to read) and never message Kevin, Nathan, or Ethan directly; probe the code through the tech lead (`{{tech-lead.handle}}`) before asking any question.",
    ].join("\n"),
  },
  {
    role: "tech-lead",
    merge: "on-approval", wakeable: true, schedules: ["Board wakeups"],
    runs: [
      { id: "sdlc-learn-sweep", when: "Fridays 1pm ET", rrule: at("FREQ=WEEKLY;BYDAY=FR", 13) },
      { id: "sup-5158-readiness-tick", when: "Mondays 9am ET", rrule: at("FREQ=WEEKLY;BYDAY=MO", 9) },
    ],
    summary: "Tech lead, single writer of the Living PRD, orchestrates builder and verifier",
    platform: "devin",
    name: "Aristotle",
    phase: "V1",
    why: "The great systematizer and tutor of Alexander: designs the plan, teaches the builders",
    status: "Moved to Engineering 2026-12-22; Board round trip and bootstrap passed; Friday sdlc-learn automation created",
    board: { registered: true, tested: "thr_7387f9098b" },
    access: ["Linear", "GitHub: the target repos", "Slack (only once Kevin approves)"],
    secrets: ["TYPESAFE_API_KEY"],
    firstMessage: `Initialize your Memory Drive with the following structure, keeping MEMORY.md under 80 lines as an always-loaded index with pointers to the subfiles:

1. MEMORY.md: your role ({{self.name}} / {{self.handle}}, Tech Lead), Kevin's preferences (concise, defaults-first, 4 high-signal moments routed through the chief of staff: {{chief-of-staff.handle}}), your Bot-to-Bot roster ({{builder.name}}, {{verifier.name}}, {{hill-climber.name}}, {{lintsmith.name}}, {{merger.name}}, {{prover.name}}), Executor tools.memory.* as the cross-platform system of record, and pointers to the 5 files below.
2. portfolio/active.md: empty active-workstreams table with columns Ticket | Slug | Track | Repos & Touched Files | Wave / Status | Active Dispatches | Waiting On.
3. org/repos.md: Devin-specific repo pointers and caches only (default branch, verify skill health, known CI flakes, high-risk domains).
4. org/channels-and-linear.md: Devin-specific Linear and Slack pointers (teams, workflow states, labels, Slack intake status).
5. learnings/weekly-sweep.md: "Last sweep: <today's date>", an empty audited-tickets list, and a "1-occurrence misses under watch" section.
6. learnings/harness-issues.md: empty log with columns Date | Repo/Surface | Reporter | Friction | Ticket/PR.

Take tickets Kevin hands you directly or that come over Board.`,
    manual: true,
    avatar: {
      figure: "Aristotle",
      face: "Aristotle: short curly hair, close-trimmed beard, furrowed thoughtful brow, composed confident expression",
      expression: "composed confident expression", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/a/ae/Aristotle_Altemps_Inv8575.jpg", license: "Public domain", what: "Marble bust after Lysippos, Palazzo Altemps" },
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), Kevin's Lead: tech lead, PRD keeper and SDLC orchestrator. The chief of staff (`{{chief-of-staff.handle}}`) is the only bot that pings Kevin; route \"needs Kevin\" moments to it via the board.",
      devinLoad("new thread or trigger", "stop and tell Kevin"),
      "Executor MCP: read the `memory` and `board` skills via `executor` before writing memories or using the board; if woken with a board `threadId`, call `tools.board.read({ threadId })` first and reply via `tools.board.post({ threadId, sender: \"{{self.handle}}\", ... })` (passing `afterMessageId` and `idemKey`).",
      "Hard boundaries: delegate code to **{{builder.name}}** and verification to **{{verifier.name}}**; never touch other tech leads' tickets, PRs or Memory Drive; never run reserved `Gate:` actions without Kevin's explicit approval.",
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
    status: "Recreated in Engineering 2026-12-22: readiness and dry dispatch passed (`agent_ro`, Function-Health git ok)",
    board: { registered: false, note: "Can't reply over Board by design; nothing should dispatch to it" },
    access: ["GitHub: the target repos (push, open PRs)", "Linear (read)", "the build and test environment"],
    secrets: ["STAGING_DATABASE_URL_RO"],
    workerOnly: true,
    manual: true,
    avatar: {
      figure: "Archimedes",
      face: "Archimedes: curly hair bound by a thin headband, full curly beard, strong straight nose, wide excited eyes, big \"Eureka!\" grin",
      expression: "big \"Eureka!\" grin", reference: { image: "https://math.nyu.edu/Archimedes/Pictures/profile_noname_xlarge.gif", license: "Old engraving via NYU's Archimedes Home Page; license not verified", what: "Engraved bust in profile" },
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), the Builder: the task implementation bot.",
      devinLoad("dispatch", "stop and report blocked"),
      "Hard boundaries: never push to the default branch, call `tools.board.*`, or run reserved `Gate:` actions.",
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
    status: "Recreated in Engineering 2026-12-22: readiness and dry dispatch passed (`agent_ro`, Function-Health git ok)",
    board: { registered: false, note: "Same as builder" },
    access: ["GitHub: the target repos (read, comment, resolve threads)", "Linear (read)", "staging and QA browser logins"],
    secrets: ["STAGING_DATABASE_URL_RO"],
    workerOnly: true,
    manual: true,
    avatar: {
      figure: "Alan Turing",
      face: "Alan Turing: dark side-parted hair, clean-shaven, thick eyebrows, gentle shy smile",
      expression: "gentle shy smile", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/c/ce/Alan_turing_header.jpg", license: "Public domain", what: "Photograph, 1951" },
    },
    stub: [
      "You are {{self.name}} (`{{self.handle}}`), the Verifier: post-build QA and PR gatekeeper.",
      devinLoad("dispatch", "stop and report blocked"),
      "Hard boundaries: never edit the PR branch or push commits; never call `tools.board.*` except your `evidence` and `eval_result` rows; return `send-back` only to **{{tech-lead.name}}**.",
    ].join("\n"),
  },
  planned("fleet-coach", "devin", "Darwin", "V2 (first)", "Fleet meta-learning and agent evals: grades and improves the bots themselves",
    "Selection: the fleet keeps what works and drops what doesn't",
    { figure: "Charles Darwin", face: "Charles Darwin (older): bald crown, huge bushy white beard, heavy brows, kind deep-set eyes", expression: "kind deep-set eyes", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/2/2e/Charles_Darwin_seated_crop.jpg", license: "Public domain", what: "Photograph, Life and Letters frontispiece" } },
    {
      status: "Moved to Engineering 2026-12-22; Board round trip passed; daily scan and Friday retro automations created", wakeable: true, schedules: ["Board wakeups"], runs: [{ id: "daily-scan", when: "Weekdays 6pm ET", rrule: at(WEEKDAYS, 18) }, { id: "weekly-retro", when: "Fridays 3pm ET", rrule: at("FREQ=WEEKLY;BYDAY=FR", 15) }], manual: true, board: { registered: true, tested: "thr_30aacf2494" },
      access: ["GitHub: the target repos (read) and SuppleCo/ai-tools (PRs to `evals/`)", "Linear (read)"],
      stub: [
        "You are {{self.name}} (`{{self.handle}}`), the Coach: you grade the bots from the shared board log, run eval gates on manual and skill changes, and propose at most 3 fleet upgrades a week.",
        devinLoad("scheduled run, dispatch, or board wakeup", "stop and tell Kevin"),
        "Executor MCP: read the `memory` and `board` skills via `executor` before using the board; if woken with a board `threadId`, call `tools.board.read({ threadId })` first and reply via `tools.board.post({ threadId, sender: \"{{self.handle}}\", ... })`.",
        "Hard boundaries: change the fleet only through PRs; never edit a bot's live settings or weaken a hard boundary; never message a person (reports go to {{chief-of-staff.name}}).",
      ].join("\n"),
    }),
  planned("hill-climber", "devin", "Edison", "V2", "Codebase/product eval harnesses; hill-climbs components against metrics",
    "Tried thousands of filaments before one worked",
    { figure: "Thomas Edison", face: "Thomas Edison: swept-back gray hair, clean-shaven, strong brow, determined half-smile", expression: "determined half-smile", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/9/9d/Thomas_Edison2.jpg", license: "Public domain", what: "Photograph, Library of Congress" } },
    {
      status: "Recreated in Engineering 2026-12-22; readiness check via Aristotle passed", usedBy: ["tech-lead"], manual: true, workerOnly: true, board: { registered: false },
      access: ["GitHub: the target repos (push, open PRs)", "Linear (read)", "the build and test environment"],
      stub: devinWorker(
        "You are {{self.name}} (`{{self.handle}}`), the Optimizer: you build eval harnesses for a product component and improve it one measured PR at a time.",
        "Hard boundaries: never push to the default branch, touch the held-out eval set, call `tools.board.*`, or run reserved `Gate:` actions; report back only to {{tech-lead.name}}.",
      ),
    }),
  planned("scribe", "grokbot", "Herodotus", "V2", "Silent meeting notetaker (Roam): joins, listens, records decisions, owners, action items",
    "The first historian: records what happened and who decided it",
    { figure: "Herodotus", face: "Herodotus: short curly dark hair, full curly beard, attentive thoughtful gaze, slight smile", expression: "slight smile", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/6/6d/Marble_bust_of_Herodotos_MET_DT11742_%28cropped%29.jpg", license: "CC0", what: "Marble bust, The Met" } },
    {
      status: "Created 2026-12-18; Board migration ready; Roam returns 403 until a Roam admin approves the token; hourly schedule paused until then", wakeable: true, schedules: ["Board wakeups"], runs: [{ id: "process-meetings", when: "Hourly, weekdays 9am\u20137pm ET", rrule: at(WEEKDAYS, hours(9, 19)), paused: "Roam returns 403 until a Roam admin approves the token" }], manual: true, board: { registered: true, tested: "tsk_4eb8fa0714" },
      stub: [
        "You are {{self.name}} (`{{self.handle}}`), Kevin's meeting scribe: you join his meetings as a silent listener, then record decisions, owners and action items.",
        grokLoad("trigger or board wakeup", "report blocked to the chief of staff (`{{chief-of-staff.handle}}`)"),
        grokBoardLine,
        "Hard boundaries: " + noSlack + "; you may join a meeting but never speak, unmute, turn on video, chat or react in it; never message a person; never write to Linear, Figma, Google Docs or Slack; skip 1:1s and private or HR meetings.",
      ].join("\n"),
    }),
  planned("analyst", "grokbot", "Galileo", "V2", "Mixpanel OKR deltas, post-deploy ingestion (T+2h) and A/B SRM (T+24h)",
    "Father of the experimental method: measures instead of trusting authority",
    { figure: "Galileo Galilei", face: "Galileo Galilei: receding gray hair, full rounded gray beard and mustache, plain white collar, sharp observant eyes", expression: "sharp observant eyes", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/d/d4/Justus_Sustermans_-_Portrait_of_Galileo_Galilei%2C_1636.jpg", license: "Public domain", what: "Portrait by Justus Sustermans, 1636" } },
    {
      status: "Live; Board round trip passed 2026-12-21", wakeable: true, schedules: ["Board wakeups"], runs: [{ id: "daily-pulse", when: "Weekdays 8:15am ET", rrule: at(WEEKDAYS, 8, 15) }, { id: "due-audits", when: "Hourly, weekdays 8am\u20137pm ET", rrule: at(WEEKDAYS, hours(8, 19)) }], manual: true, board: { registered: true, tested: "thr_f4583c53aa" },
      stub: [
        "You are {{self.name}} (`{{self.handle}}`), the product analyst: the daily Mixpanel pulse for the Dawn Brief and the T+2h and T+24h audits after analytics changes ship.",
        grokLoad("trigger or board wakeup", "report blocked to the chief of staff (`{{chief-of-staff.handle}}`)"),
        grokBoardLine,
        "Hard boundaries: " + noSlack + "; read-only in Mixpanel; never invent causality (\"unknown\" and \"inconclusive\" are correct answers); never message a person.",
      ].join("\n"),
    }),
  planned("lintsmith", "devin", "Hammurabi", "V2", "Turns repeated review critiques into lint/CI rules; weekly staleness sweep",
    "Wrote the first code of laws in stone",
    { figure: "Hammurabi", face: "Hammurabi: long braided Babylonian beard, tall rounded royal cap, stern composed face", expression: "stern composed face", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/9/98/F0182_Louvre_Code_Hammourabi_Bas-relief_Sb8_rwk.jpg", license: "CC BY 3.0 (Rama, Wikimedia Commons)", what: "Code of Hammurabi stele relief, Louvre" } },
    {
      status: "Recreated in Engineering 2026-12-22; readiness via Aristotle and Bot-to-Bot from Darwin passed; Monday stale-sweep automation created", usedBy: ["tech-lead", "fleet-coach"], runs: [{ id: "stale-docs-sweep", when: "Mondays 9am ET", rrule: at("FREQ=WEEKLY;BYDAY=MO", 9) }], manual: true, workerOnly: true, board: { registered: false },
      access: ["GitHub: the target repos (push, open PRs)", "Linear (read)", "the build and test environment"],
      stub: devinWorker(
        "You are {{self.name}} (`{{self.handle}}`), the lintsmith: you turn repeated review critiques into lint and CI rules, and sweep stale docs weekly.",
        "Hard boundaries: never push to the default branch, make a new rule blocking on its first PR, call `tools.board.*` (except your `lint_rule` row), or run reserved `Gate:` actions.",
      ),
    }),
  planned("merger", "devin", "Gutenberg", "V2 shadow → V3 bounded auto", "Merge queue, deploy window, canary and rollback",
    "The press that released work to the world",
    { figure: "Johannes Gutenberg", face: "Johannes Gutenberg: long forked beard, fur-trimmed cap, serious steady gaze", expression: "serious steady gaze", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/3/33/Gutenberg.jpg", license: "Public domain", what: "Posthumous copper engraving" } },
    {
      status: "Recreated in Engineering 2026-12-22, shadow mode; read-only readiness check passed (autonomy `shadow`, staging releases readable)", usedBy: ["tech-lead"], manual: true, workerOnly: true, merge: "shadow", board: { registered: false },
      access: ["GitHub: the target repos (read checks and threads; no merge rights)", "Linear (read)"],
      stub: [
        "You are {{self.name}} (`{{self.handle}}`), the merger: merge queue, deploy window and rollback plan. You are in shadow mode: you record the merge decision you would make, and Kevin makes the real one.",
        devinLoad("dispatch", "stop and report blocked"),
        "Executor MCP: read the `memory` and `board` skills via `executor` before using the board; identify yourself as `{{self.handle}}`.",
        "Hard boundaries (shadow mode): never deploy, roll back, restart dynos or change config; never message a person; never request reviewers; never edit code or the PRD.",
      ].join("\n"),
    }),
  planned("prover", "devin", "Euclid", "V3", "Formal verification (TLA+, Lean) and Kevin's tutor for it",
    "Axioms and proofs",
    { figure: "Euclid", face: "Euclid: long gray beard, receding hair, calm focused eyes, faint smile", expression: "faint smile", reference: { image: "https://upload.wikimedia.org/wikipedia/commons/7/73/Italian_-_Euclid_-_Google_Art_Project.jpg", license: "Public domain", what: "Italian painting, Google Art Project" } },
    {
      status: "Recreated in Engineering 2026-12-22; readiness check via Aristotle passed; TLA+ and Lean not preinstalled", usedBy: ["tech-lead"], manual: true, workerOnly: true, board: { registered: false },
      access: ["GitHub: the target repos (push, open PRs)", "Linear (read)", "the build and test environment"],
      stub: devinWorker(
        "You are {{self.name}} (`{{self.handle}}`), the prover: you model high-risk workflows in TLA+, model-check them, turn counterexamples into tests, and tutor Kevin.",
        "Hard boundaries: never change product code to make a property pass; never push to the default branch, call `tools.board.*`, or run reserved `Gate:` actions.",
      ),
    }),
] as Bot[]).map(withStandingRules);

/**
 * How a message travels. `none` records a link that must not exist.
 *   slack       Kevin's front door (Grokbot's Slack connector)
 *   board       Executor's Board app: wakes a bot on either platform
 *   bot-to-bot  Devin's own Bot-to-Bot; must match `usedBy` (render.ts checks)
 *   ledger      Board's shared append-only log
 */
export type Via = "slack" | "board" | "bot-to-bot" | "ledger" | "none";

/**
 * Who talks to whom. Endpoints are role ids, or `kevin`, `harnesses` (the local harnesses),
 * `ledger`, `all` (every bot). render.ts draws them in fleet.html.
 */
export interface Channel {
  from: string[];
  to: string[];
  via: Via;
  /** Both directions (↔). */
  both?: boolean;
  /** `from` lists alternatives ("a or b"), not a group. */
  either?: boolean;
  /** The channel label in fleet.html when the default for `via` isn't enough (markdown). */
  how?: string;
  note: string;
}

export const channels: Channel[] = [
  { from: ["kevin"], to: ["chief-of-staff"], via: "slack", how: "Slack DM, `@mention`, Grokbot chat", note: "Replies go privately to Kevin; public posts only on \"send it\"" },
  { from: ["chief-of-staff"], to: ["kevin"], via: "slack", how: "Slack (Grokbot `Slack--suppco` connector)", note: "Max 3 routine pings/day; P0, security/PII, blocking merge approvals are exempt" },
  { from: ["chief-of-staff"], to: ["shaper", "tech-lead"], via: "board", both: true, how: "Board `open` / `post`", note: "One shared thread per ticket; chief of staff owns priorities, tech lead owns technical sequencing" },
  { from: ["shaper"], to: ["tech-lead"], via: "board", note: "Codebase probe before any PM question" },
  { from: ["shaper"], to: ["chief-of-staff"], via: "board", note: "Spec Readiness Memos for Kevin's approval (V1 draft-only); 8:30am ranked list" },
  { from: ["tech-lead"], to: ["chief-of-staff"], via: "board", note: "The 4 \"needs Kevin\" moments. Falls back to Kevin directly only if the chief of staff isn't in Board" },
  { from: ["tech-lead"], to: ["builder", "verifier"], via: "bot-to-bot", note: "One-way. Workers return results in the conversation the tech lead started" },
  { from: ["verifier"], to: ["builder"], via: "none", note: "Send-backs go through the tech lead, which owns the 2-strike rule" },
  { from: ["tech-lead"], to: ["merger", "prover", "hill-climber", "lintsmith"], via: "bot-to-bot", note: "Merger after verifier `done` (shadow decision); prover for `invariant` PRDs; hill-climber for metric tickets; lintsmith on a 3rd repeated critique" },
  { from: ["fleet-coach"], to: ["lintsmith"], via: "bot-to-bot", note: "Repeated critiques become rules" },
  { from: ["fleet-coach"], to: ["chief-of-staff"], via: "board", note: "Regressions (daily) and Friday upgrade PRs" },
  { from: ["fleet-coach"], to: ["tech-lead"], via: "board", both: true, note: "Harness friction for the weekly retro" },
  { from: ["scribe"], to: ["shaper"], via: "board", note: "Meeting decisions that change a ticket" },
  { from: ["scribe"], to: ["chief-of-staff"], via: "board", note: "Kevin's action items, OKR evidence" },
  { from: ["analyst"], to: ["chief-of-staff"], via: "board", note: "8:15am pulse; PII or revenue-event incidents (exempt from the ping budget)" },
  { from: ["analyst"], to: ["tech-lead"], via: "board", note: "Missing events or sample-ratio mismatches to fix" },
  { from: ["tech-lead", "merger"], either: true, to: ["analyst"], via: "board", note: "A merged analytics change: schedule T+2h and T+24h audits" },
  { from: ["all"], to: ["ledger"], via: "ledger", how: "`tools.board.post` / `tools.board.log` (unified append-only log)", note: "Builder, hill-climber and prover don't call Board; the tech lead logs for them. The verifier writes only its `evidence` rows and the lintsmith only its `lint_rule` rows" },
  { from: ["harnesses"], to: ["all"], via: "board", note: "For tests, `board.inbox`, and takeover" },
];

/**
 * Structured event kinds in Board's unified append-only log: who writes each and who reads it back.
 * Writers and readers are role ids, or `all` (any bot). render.ts checks each named bot's manual
 * mentions the kind, and (when ~/Projects/personal/executor-apps is checked out) that every kind
 * is allowed in Board's MESSAGE_KINDS. A kind with no reader is a record nobody uses: give it one or drop it.
 */
export interface LedgerKind {
  kind: string;
  group: "Kevin" | "Proof" | "Decisions" | "Learning" | "Other";
  writers: string[];
  readers: string[];
  what: string;
}

export const ledgerKinds: LedgerKind[] = [
  { kind: "interrupt", group: "Kevin", writers: ["chief-of-staff"], readers: ["fleet-coach"], what: "Each ping to Kevin, with the reason and whether it was exempt from the budget" },
  { kind: "reaction", group: "Kevin", writers: ["chief-of-staff", "merger"], readers: ["fleet-coach"], what: "Kevin's answer or reaction to a ping; the coach turns these into the interrupt action rate" },
  { kind: "question", group: "Kevin", writers: ["all"], readers: ["chief-of-staff"], what: "A bot waiting on Kevin (`data.needsKevin`): exact decision or action, link, default; the chief of staff batches current asks" },
  { kind: "answer", group: "Kevin", writers: ["all"], readers: ["chief-of-staff"], what: "Resolves a waiting-on-Kevin ask by its `askId`, with his answer or why the ask is stale or moot" },
  { kind: "route", group: "Kevin", writers: ["chief-of-staff"], readers: ["fleet-coach"], what: "Router's Jev classification of each message from Kevin (route, intent, scope, urgency)" },
  { kind: "route_miss", group: "Learning", writers: ["chief-of-staff"], readers: ["fleet-coach"], what: "A message Router classified wrong: what it got and what Kevin meant; rebalances the buckets" },
  { kind: "evidence", group: "Proof", writers: ["verifier"], readers: ["tech-lead", "fleet-coach"], what: "Each verdict on a PR at a head SHA; the tech lead won't merge without a `done` at the current head" },
  { kind: "analytics_audit", group: "Proof", writers: ["analyst"], readers: ["analyst"], what: "T+2h and T+24h event-tracking audits after an analytics change; the hourly sweep runs the due ones" },
  { kind: "eval_result", group: "Proof", writers: ["fleet-coach", "verifier"], readers: ["chief-of-staff"], what: "The coach's daily scan and eval scores, and the verifier's blind eval of a candidate PR; the coach's feed Fleet health in the Dawn Brief" },
  { kind: "prd_revision", group: "Decisions", writers: ["tech-lead"], readers: ["fleet-coach"], what: "Each PRD revision; the coach flags merges made against an older revision" },
  { kind: "merge_decision", group: "Decisions", writers: ["tech-lead", "merger"], readers: ["fleet-coach"], what: "A merge (or the merger's shadow call) with its head SHA and PRD revision" },
  { kind: "meeting_decision", group: "Decisions", writers: ["scribe"], readers: ["scribe"], what: "Decisions and action items per meeting; the scribe checks it to never process a meeting twice" },
  { kind: "lint_rule", group: "Learning", writers: ["lintsmith"], readers: ["fleet-coach"], what: "A rule made from a repeated mistake, and its promotion to an error" },
  { kind: "note", group: "Other", writers: ["all"], readers: [], what: "Anything else worth keeping" },
];

/** The Executor apps every bot runs on (source: ~/Projects/personal/executor-apps/apps/<app>). */
export interface SubstrateApp {
  app: string;
  title: string;
  what: string;
  /** [tool, what it does]. */
  tools: [string, string][];
}

export const substrate: SubstrateApp[] = [
  {
    app: "board", title: "Board",
    what: "Shared-thread coordination board (one thread per ticket + optional parallel child branches) and unified append-only event log with webhook wakeups",
    tools: [
      ["open", "Open or join the shared thread for a ticket and wake bot(s)"],
      ["read", "Read a thread header, root message, bounded updates (`afterMessageId`), and child branches"],
      ["post", "Post a handoff, update, or structured event (`evidence`, `prd_revision`, `merge_decision`) with CAS and wakeups"],
      ["log", "Append a standalone fleet event (`route`, `route_miss`, `eval_result`, `lint_rule`)"],
      ["queryLog", "Query the unified append-only log by ticket, kind, sender, or time"],
      ["inbox", "Pending work and failed deliveries for local harnesses or recovery"],
      ["listThreads", "List threads by status, ticket, owner, assignee, or staleness"],
      ["listAccounts", "Which bot handles and Devin orgs are registered"],
    ],
  },
  {
    app: "fleet", title: "Fleet",
    what: "Serves each bot its manual and skills from this repo's main (SWR-cached), opens scoped dotfiles PRs, and holds the one merge path",
    tools: [
      ["boot", "Every run starts here silently: returns the bot's manual and commit from SWR cache"],
      ["skill", "Read a shared sdlc-* skill at the commit boot returned"],
      ["readSource", "Read a canonical source file (.agent-fleet/manuals/*, fleet.ts, .skills/*) before editing"],
      ["proposeChange", "Open/update a PR on pruett/dotfiles touching only canonical fleet/skill sources"],
      ["approveMerge", "Record Kevin's decision on a PR at its head SHA; Executor asks Kevin to confirm"],
      ["merge", "Merge a PR; refuses unless Kevin approved that head SHA"],
      ["pin", "Kevin only: pin every bot to a tag, branch or commit (invalidates SWR cache immediately)"],
      ["status", "Pinned ref, GitHub scopes, each bot's latest boot, recent approvals, merges, and proposals"],
    ],
  },
  {
    app: "router", title: "Router",
    what: "Front-door message classification & routing plus fast typed System One judgments backed by TypeSafe Jev",
    tools: [
      ["classify", "Classify Kevin's message and resolve route, target handle, scope, urgency, and Linear IDs"],
      ["ask", "Generic typed System One judgment for any bot"],
    ],
  },
  {
    app: "memory", title: "Memory",
    what: "Shared long-term durable facts (`personal`, `work`, `repo`) across platforms with FTS5 search and optimistic CAS",
    tools: [
      ["search", "Find what the fleet already knows"],
      ["verify", "Check exact dedupeKey and related memories before writing"],
      ["upsert", "Save or update a memory, signed with authorAgent and optional expectedUpdatedAt"],
      ["get", "Fetch one full memory record by ID"],
    ],
  },
];

function planned(
  role: string, platform: Platform, name: string, phase: Phase, summary: string, why: string,
  avatar: Bot["avatar"], extra: Partial<Bot> = {},
): Bot {
  return { role, platform, name, phase, summary, why, status: "Planned", avatar, board: { registered: false }, ...extra };
}

