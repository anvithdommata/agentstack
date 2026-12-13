---
name: council
description: "Review a diff with a fresh-context Neon reviewer (plus Opus second opinion only on risky changes), triage every finding yourself, and loop fix→re-review with a hard round cap and early stop. Use for /council, before merging or opening a PR, or when asked to review a change."
---

# Council

A fresh-context reviewer from a different model family finds problems; the orchestrator or author agent decides what to do with them. The user never reads raw reviewer output or relays fix prompts. They only see the outcome.

## Effort matches risk (and $20-plan budgets)

- **Default reviewer:** `antigravity` / `gemini-4-neon` (`high`) via T3 `delegate_task`. Never have the implementer's model family review its own diff.
- **Routine** (small, low blast radius): 1 Neon (`high`) reviewer, **cap 2 rounds** (usually 1). This is the default.
- **Risky** (auth, payments, data loss or migrations, concurrency, a public API or protocol, a pattern others will copy, anything in `.claude/sensitive-paths`): Neon (`high`) first for correctness/behavior, plus `claudeAgent` / `claude-opus-5-5` (`medium`) as a second opinion for security/failure modes only when warranted, **cap 3 rounds**.
- Respect temporary thread overrides from `AGENTS.md` (e.g., "use Opus for review").

Reviewers run in a **fresh context**: they get the goal, the diff and repo access, never the author's reasoning. Review is read-only. Reviewers never edit, commit or push.

**Token discipline:**
- Run lint, types and tests first. Don't start a reviewer until they pass.
- Skip the council entirely for trivial changes (see `/land` token rules).
- Give reviewers the diff and tell them to follow it outward: open the callers, callees and tests of every changed function, but don't scan unrelated parts of the repo.
- Cap reviewer replies: findings only, no restating the diff, no praise. Keep the evidence (file:line and the failing scenario) in full. Never shorten a finding so far that it can't be verified.
- Never stop on an unclear or low-confidence "no findings" on a risky change; escalate to Opus (`medium`) as a second opinion.
- Re-review rounds send only the new fixes plus the ledger, never the full diff again.

## Brief to the reviewer

```
Review only. Do not edit, commit, push, or start subagents.
Goal: <1-2 sentences>. Out of scope: <...>. Checks already run: <results>.
Diff: git diff <base> (read untracked files too). Read the surrounding code.
Find bugs, broken callers, and mismatch with the goal. Skip style unless it hides a bug.
Hold to the smallest change: flag code, tests or guards the goal doesn't need.
Every finding needs file:line evidence, never a guess from a name.
blocker = the intended case is wrong. should = a real bug callers will hit.
nit = everything else (other paths, rare cases, small perf, extra compat).
pre-existing = bug that existed before this diff. Report separately.
Reply: VERDICT: APPROVE or CHANGES, then "S1 [blocker|should|nit] file:line claim. Fix: ..." with stable ids.
Start with a count, and say plainly "nothing to fix" when that's true.
```

## Triage (the agent's job)

Check each finding and its severity yourself. Another path, a rare case or a small cost is a nit, whatever label it came with.

- **Agree:** make the smallest fix. Prefer deleting or narrowing code over a new helper, option, lock or cache. Fix the case that happened; if it's a *class* of bug, fix every instance.
- **Disagree:** say why, with evidence (file:line, test, output).
- **Nit or out of scope:** decline in one line and list it as a follow-up. Don't fix nits by default; each fix is another commit and another round.
- **Pre-existing:** note it, don't fix it here.

Do not agree just to end the loop. Keep a ledger: id, severity, outcome.

## Convergence (hard rules)

- **Round cap: 2** for routine changes, or **3** for risky changes while a blocker or should is still open with evidence. After the cap, stop and reconsider the approach, or report what's stuck. Hitting the cap is never approval.
- **Round 1 is full.** Later rounds re-review only the new fixes and the open ids.
- **Stop early** if a round returns only nits.
- **No repeats.** Send the ledger so reviewers don't re-raise settled findings.
- **Watch drift.** If a round mostly flags old code this diff didn't touch, you're mining pre-existing bugs. Stop.
- **Don't let the diff grow.** Re-check `git diff --shortstat` each round; if review grew it, cut first.
- Don't edit files under review while a reviewer is running.
- Done means no blocker or should is open on the current diff, however many nits remain.

## Output

One short block: rounds run, reviewer model(s), fixed vs declined (with reasons), diff size before and after, pre-existing issues, and anything that needs the user (sensitive paths, a decision only they can make).

## Feed the loop

When a finding is dismissed as noise or the same type keeps recurring, add one line to `.claude/review-log.md` (date, finding type, fixed or dismissed, why). `/postmortem` uses this to tune the system.
