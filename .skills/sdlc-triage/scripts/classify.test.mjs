import assert from "node:assert/strict"
import test from "node:test"
import { buildRequest, classifyRequest, decideRoute } from "./classify.mjs"

const makeAnswers = ({
  kind = "feature",
  change = 0.95,
  multi = 0.2,
  reverse = 0.1,
  missing = 0.05,
  reserved = 0.02,
} = {}) => ({
  work_kind: { type: "choice", choice: kind, confidence: 0.9, probabilities: { [kind]: 0.9 } },
  requests_code_change: { type: "noul", noul: change },
  spans_multiple_systems: { type: "noul", noul: multi },
  hard_to_reverse: { type: "noul", noul: reverse },
  missing_goal: { type: "noul", noul: missing },
  has_reserved_action: { type: "noul", noul: reserved },
})

test("routes each work kind deterministically via code truth table", () => {
  assert.equal(decideRoute(makeAnswers({ kind: "question", change: 0.05 })).route, "answer")
  assert.equal(decideRoute(makeAnswers({ kind: "ui_tweak", multi: 0.1 })).route, "quick-fix")
  assert.equal(decideRoute(makeAnswers({ kind: "chore", multi: 0.2 })).route, "quick-fix")
  assert.equal(decideRoute(makeAnswers({ kind: "ui_tweak", multi: 0.85 })).route, "feature")

  const shortBug = decideRoute(makeAnswers({ kind: "bug", multi: 0.2 }))
  assert.equal(shortBug.route, "bug")
  assert.equal(shortBug.size, "short")

  const fullBug = decideRoute(makeAnswers({ kind: "bug", multi: 0.9 }))
  assert.equal(fullBug.route, "bug")
  assert.equal(fullBug.size, "full")

  const feat = decideRoute(makeAnswers({ kind: "feature", multi: 0.8 }))
  assert.equal(feat.route, "feature")
  assert.equal(feat.size, "full")
  assert.equal(feat.reviewTradeoffs, false)

  const arch = decideRoute(makeAnswers({ kind: "architecture", reverse: 0.85 }))
  assert.equal(arch.route, "architecture")
  assert.equal(arch.reviewTradeoffs, true)

  // Even a "feature" that is hard to reverse escalates to architecture trade-offs.
  const riskyFeat = decideRoute(makeAnswers({ kind: "feature", reverse: 0.8 }))
  assert.equal(riskyFeat.route, "architecture")
  assert.equal(riskyFeat.reviewTradeoffs, true)

  const unclear = decideRoute(makeAnswers({ kind: "feature", missing: 0.85 }))
  assert.equal(unclear.route, "unclear")

  const gated = decideRoute(makeAnswers({ kind: "chore", reserved: 0.9 }))
  assert.equal(gated.gateWarning, true)
})

test("buildRequest omits empty fields and dryRun returns exact payload", async () => {
  const payload = buildRequest({ title: "Fix button spacing", body: "Add 8px gap on mobile" })
  assert.deepEqual(payload.state, {
    request: { title: "Fix button spacing", body: "Add 8px gap on mobile" },
  })
  assert.equal(payload.model, "jev-latest")

  const dry = await classifyRequest({ title: "Fix spacing" }, { dryRun: true })
  assert.equal(dry.dryRun, true)
  assert.equal(dry.payload.state.request.title, "Fix spacing")
})

test("classifyRequest sends Bearer auth, parses Jev response, and fails loudly on HTTP error", async () => {
  let seenAuth = ""
  const ok = await classifyRequest(
    { title: "Q5 brand list flashes A-Z", body: "Repro on /onboarding/q5" },
    {
      apiKey: "ts_test_key",
      fetch: async (_url, init) => {
        seenAuth = init.headers.Authorization
        return new Response(
          JSON.stringify({
            model: "jev-1.14.0",
            answers: makeAnswers({ kind: "bug", multi: 0.15 }),
            usage: { input_tokens: 120, output_tokens: 30 },
          }),
          { status: 200 },
        )
      },
    },
  )
  assert.equal(seenAuth, "Bearer ts_test_key")
  assert.equal(ok.route, "bug")
  assert.equal(ok.size, "short")
  assert.equal(ok.model, "jev-1.14.0")

  await assert.rejects(
    () =>
      classifyRequest(
        { title: "Test" },
        {
          apiKey: "ts_test_key",
          fetch: async () => new Response("unauthorized", { status: 401 }),
        },
      ),
    /HTTP 401/,
  )
})
