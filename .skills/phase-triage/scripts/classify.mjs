#!/usr/bin/env node
/**
 * Jev request classifier for SDLC intake.
 *
 * Judgments come from TypeSafe's Jev (`POST /v1/systemone` in one parallel call);
 * routing decisions live in code (`decideRoute`) as an explicit, testable truth table.
 */
import { readFileSync, realpathSync } from "node:fs"
import { pathToFileURL } from "node:url"

export const API_URL = "https://api.typesafe.ai/v1/systemone"
export const DEFAULT_MODEL = "jev-latest"

export const THRESHOLDS = {
  yes: 0.7,
  no: 0.3,
}

export const QUESTIONS = {
  work_kind: {
    type: "choice",
    instructions: "What kind of engineering request is `request`?",
    criteria: {
      question:
        "Asks for information, an explanation, research, or a status update without requesting a change to code, config, or docs.",
      ui_tweak:
        "Visual, copy, styling, spacing, or minor single-screen UI adjustment where surrounding behavior and data model stay the same.",
      bug: "Reports broken behavior, a crash, regression, error, or mismatch between actual and expected behavior.",
      chore:
        "Routine maintenance, dependency bump, cleanup, docs update, or small behavior-preserving refactor within one area.",
      feature:
        "Requests a new user-facing capability, workflow, API endpoint, or meaningful behavioral addition.",
      architecture:
        "Proposes or asks to decide a system-wide design, database schema or public API contract change, cross-service boundary, vendor choice, or major structural rewrite.",
    },
  },
  requests_code_change: {
    type: "noul",
    instructions: "Does `request` ask to make a change to code, configuration, or documentation?",
    criteria: {
      true: "Asks to implement, fix, tweak, refactor, update, or remove something in a repository.",
      false: "Only asks a question, requests status or research, or discusses ideas without asking for a repository change.",
    },
  },
  spans_multiple_systems: {
    type: "noul",
    instructions:
      "Does fulfilling `request` require changing more than one layer, service, repository, or shared data contract (such as schema plus API plus UI)?",
    criteria: {
      true: "Touches multiple layers, repositories, services, or shared contracts.",
      false: "Contained within a single layer, component, or small group of closely related files.",
    },
  },
  hard_to_reverse: {
    type: "noul",
    instructions:
      "Does `request` involve a decision that is expensive or risky to undo once shipped (such as a schema migration, public API contract, vendor choice, or core architecture boundary)?",
    criteria: {
      true: "Involves a data migration, public contract, vendor/infrastructure choice, or cross-cutting architectural boundary.",
      false: "Local change that is straightforward to revert or adjust in a follow-up PR.",
    },
  },
  missing_goal: {
    type: "noul",
    instructions:
      "Is the desired user-facing outcome in `request` missing or contradictory such that an engineer would have to guess what success looks like?",
    criteria: {
      true: "Core goal or success condition is absent or self-contradictory; a smart engineer could not pick a safe default.",
      false: "The core goal is clear enough to act on, even if minor implementation details remain open.",
    },
  },
  has_reserved_action: {
    type: "noul",
    instructions:
      "Does `request` ask to deploy to production, create or modify secrets, spend money, delete remote data or branches, or write directly to a production database?",
    criteria: {
      true: "Explicitly asks to perform a production deploy, secret change, paid action, remote deletion, or production write.",
      false: "Only involves code changes, tests, PRs, or read-only queries.",
    },
  },
}

/** Build the TypeSafe System One request payload from structured request fields. */
export function buildRequest(input, model = DEFAULT_MODEL) {
  const request = {}
  if (input.title?.trim()) request.title = input.title.trim()
  if (input.body?.trim()) request.body = input.body.trim()
  if (input.repo?.trim()) request.repo = input.repo.trim()
  if (Array.isArray(input.labels) && input.labels.length > 0) request.labels = input.labels
  if (Array.isArray(input.comments) && input.comments.length > 0) request.comments = input.comments

  if (Object.keys(request).length === 0) {
    throw new Error("Request input is empty: provide at least --title, --body, or JSON on stdin.")
  }

  return {
    model,
    state: { request },
    questions: QUESTIONS,
  }
}

/**
 * Deterministic truth table mapping Jev judgments -> SDLC route.
 * Every combination produces an explicit route with clear next action.
 */
export function decideRoute(answers) {
  const kind = answers.work_kind?.choice
  const kindProbs = answers.work_kind?.probabilities ?? {}
  const requestsChange = answers.requests_code_change?.noul
  const multiSystem = answers.spans_multiple_systems?.noul
  const hardToReverse = answers.hard_to_reverse?.noul
  const missingGoal = answers.missing_goal?.noul
  const reservedAction = answers.has_reserved_action?.noul

  const missingFields = []
  if (typeof kind !== "string") missingFields.push("work_kind.choice")
  for (const [k, v] of Object.entries({
    requests_code_change: requestsChange,
    spans_multiple_systems: multiSystem,
    hard_to_reverse: hardToReverse,
    missing_goal: missingGoal,
    has_reserved_action: reservedAction,
  })) {
    if (typeof v !== "number") missingFields.push(`${k}.noul`)
  }
  if (missingFields.length > 0) {
    throw new Error(`Incomplete Jev response; missing: ${missingFields.join(", ")}`)
  }

  const gateWarning = reservedAction >= THRESHOLDS.yes
  const judgments = {
    work_kind: kind,
    work_kind_probabilities: kindProbs,
    requests_code_change: requestsChange,
    spans_multiple_systems: multiSystem,
    hard_to_reverse: hardToReverse,
    missing_goal: missingGoal,
    has_reserved_action: reservedAction,
  }

  if (missingGoal >= THRESHOLDS.yes) {
    return {
      route: "unclear",
      size: "none",
      nextSkill: null,
      reviewTradeoffs: false,
      gateWarning,
      reason: `Desired outcome is unclear (missing_goal=${missingGoal.toFixed(2)}); ask one clarifying question with a default.`,
      judgments,
    }
  }

  if (requestsChange < THRESHOLDS.no || (kind === "question" && requestsChange < THRESHOLDS.yes)) {
    return {
      route: "answer",
      size: "none",
      nextSkill: null,
      reviewTradeoffs: false,
      gateWarning,
      reason: `No repository change requested (work_kind=${kind}, requests_code_change=${requestsChange.toFixed(2)}); answer directly.`,
      judgments,
    }
  }

  if (kind === "architecture" || hardToReverse >= THRESHOLDS.yes) {
    return {
      route: "architecture",
      size: "full",
      nextSkill: "/phase-plan",
      reviewTradeoffs: true,
      gateWarning,
      reason: `High-impact or hard-to-reverse change (work_kind=${kind}, hard_to_reverse=${hardToReverse.toFixed(2)}); draw two shapes + ADR and surface trade-offs.`,
      judgments,
    }
  }

  if (kind === "bug") {
    const size = multiSystem >= THRESHOLDS.yes ? "full" : "short"
    return {
      route: "bug",
      size,
      nextSkill: "/phase-plan",
      reviewTradeoffs: false,
      gateWarning,
      reason: `Bug report (${size} track, spans_multiple_systems=${multiSystem.toFixed(2)}); reproduce first, publish PRD, and move forward without blocking.`,
      judgments,
    }
  }

  if ((kind === "ui_tweak" || kind === "chore") && multiSystem < THRESHOLDS.yes) {
    return {
      route: "quick-fix",
      size: "brief",
      nextSkill: "/phase-build",
      reviewTradeoffs: false,
      gateWarning,
      reason: `Contained ${kind} (spans_multiple_systems=${multiSystem.toFixed(2)}, hard_to_reverse=${hardToReverse.toFixed(2)}); skip full PRD and run brief -> build -> verify -> review.`,
      judgments,
    }
  }

  return {
    route: "feature",
    size: "full",
    nextSkill: "/phase-plan",
    reviewTradeoffs: false,
    gateWarning,
    reason: `Feature or multi-system change (work_kind=${kind}, spans_multiple_systems=${multiSystem.toFixed(2)}); publish full PRD and dispatch /phase-swarm without blocking.`,
    judgments,
  }
}

export async function classifyRequest(input, opts = {}) {
  const apiKey = opts.apiKey ?? process.env.TYPESAFE_API_KEY
  const model = opts.model ?? DEFAULT_MODEL
  const fetchImpl = opts.fetch ?? globalThis.fetch
  const payload = buildRequest(input, model)

  if (opts.dryRun) {
    return { dryRun: true, endpoint: API_URL, payload }
  }

  if (!apiKey || !apiKey.trim()) {
    throw new Error("Missing TYPESAFE_API_KEY environment variable.")
  }

  const res = await fetchImpl(API_URL, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${apiKey.trim()}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(payload),
  })

  const rawText = await res.text()
  if (!res.ok) {
    throw new Error(`TypeSafe API HTTP ${res.status}: ${rawText.slice(0, 500)}`)
  }

  let data
  try {
    data = JSON.parse(rawText)
  } catch {
    throw new Error(`TypeSafe API returned non-JSON body: ${rawText.slice(0, 300)}`)
  }

  const decision = decideRoute(data.answers ?? {})
  return {
    ...decision,
    model: data.model ?? model,
    usage: data.usage ?? null,
  }
}

function parseArgs(argv) {
  const input = { title: "", body: "", repo: "", labels: [], comments: [] }
  let dryRun = false
  let model = DEFAULT_MODEL

  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i]
    if (arg === "--dry-run") {
      dryRun = true
    } else if (arg === "--title") {
      input.title = argv[++i] ?? ""
    } else if (arg === "--body") {
      input.body = argv[++i] ?? ""
    } else if (arg === "--repo") {
      input.repo = argv[++i] ?? ""
    } else if (arg === "--labels") {
      const raw = argv[++i] ?? ""
      input.labels = raw
        .split(",")
        .map((s) => s.trim())
        .filter(Boolean)
    } else if (arg === "--model") {
      model = argv[++i] ?? DEFAULT_MODEL
    } else if (arg === "-h" || arg === "--help") {
      process.stdout.write(
        "Usage: classify.mjs --title <title> --body <text> [--repo <repo>] [--labels a,b] [--model jev-latest] [--dry-run]\n" +
          "Or pipe JSON { title, body, repo, labels, comments } on stdin.\n",
      )
      process.exit(0)
    } else if (!arg.startsWith("-") && !input.body) {
      input.body = arg
    } else {
      throw new Error(`Unknown argument: ${arg}`)
    }
  }

  if (!input.title && !input.body && !process.stdin.isTTY) {
    const stdinText = readFileSync(0, "utf8").trim()
    if (stdinText) {
      if (stdinText.startsWith("{")) {
        const parsed = JSON.parse(stdinText)
        Object.assign(input, parsed)
      } else {
        input.body = stdinText
      }
    }
  }

  return { input, dryRun, model }
}

if (process.argv[1] && import.meta.url === pathToFileURL(realpathSync(process.argv[1])).href) {
  try {
    const { input, dryRun, model } = parseArgs(process.argv.slice(2))
    const result = await classifyRequest(input, { dryRun, model })
    process.stdout.write(`${JSON.stringify(result, null, 2)}\n`)
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err)
    process.stderr.write(`classify error: ${message}\n`)
    process.exit(1)
  }
}
