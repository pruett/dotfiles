---
name: no-comments
description: Audit a diff for unnecessary comments, lint/TypeScript suppressions, and workaround justifications; delete, reshape code, or encode constraints in types/tests/checks.
disable-model-invocation: true
---

# No comments

Audit every added or touched comment and lint/type suppression in the current diff (`git diff <base>...HEAD` or the scoped files). Default to deletion: when unsure whether a keep clause applies, delete the comment.

## Keep-list (the only allowed comments)

1. Legal or license headers.
2. Non-obvious behavior forced by an external dependency, platform, vendor, or protocol we cannot reshape (proven true today on a live path). Surprises in our own code do not qualify: rename, extract, type, or reshape the code so it is self-evident without prose.
3. `// prettier-ignore`, or a lint suppression whose rule is strictly style-only or demonstrably faulty.
4. Doc comments that define a public API contract.
5. Links to an issue or RFC explaining a constraint code cannot express.

Everything else dies: narration, section banners, commented-out code, and workaround justifications. Never shorten a bad comment into a briefer alibi.

## Lint and TypeScript suppressions

Audit every `eslint-disable`, `@ts-ignore`, `@ts-expect-error`, and equivalent suppression in the diff:
- Look up the suppressed rule or error.
- If it catches real bugs or protects correctness or safety, remove the suppression and fix the root cause (type, narrowing, or code shape).

## Claimed constraints and workarounds

Comments containing `IMPORTANT`, `do not remove`, `must stay in sync`, `too risky`, or `fine for now` are signals of unencoded invariants or workarounds:
- Read nearby code and trace the symbol or call path first.
- If it describes a foreign keep-list quirk proven live today, keep it.
- If it describes an invariant in our own code, encode it as the cheapest in-scope type, runtime check, test, or lint rule, then delete the comment.
- If it justifies a workaround in our own code, fix the root cause in scope instead of bolting on symptom guards, then delete the comment.

## Done when

- Every added or touched comment in the diff matches one of the five keep clauses or has been deleted.
- Every added or touched suppression is style-only or removed with a root-cause fix.
- Every in-scope claimed invariant has been encoded in types, tests, or checks (or flagged in `Unsure` / `Act on` if out of scope).
