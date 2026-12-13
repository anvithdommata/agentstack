---
name: land
description: "Take a code change from idea to a merge-ready PR: verify like a user would, self-review, run the council review loop until it converges, keep the diff lean, and open a PR with impact, risk, test and revert notes. Use for /land or when asked to finish, ship, or open a PR for work in any repo."
---

# Land

Get a change ready to merge without wasting the user's attention. The user's time and energy are the scarce resource. By the time you hand anything to them, you should already have checked it every way they would have.

## Token rules (apply throughout)

Spend tokens where they catch bugs, nowhere else. **Accuracy beats savings.** Never cut verification, never skip review on anything risky, and when unsure, spend more. Savings come from waste (repeats, noise, redundant reads), not from checking less.

**Escalate to a second opinion (Neon `high` + Opus `medium`, cap 3 rounds) when:** the change touches a sensitive path, auth, payments, data, concurrency or a public contract; the diff is large (>~300 lines) or spans many modules; the checks are weak or missing; or Neon returns anything unclear or low-confidence.

- **Cheap checks before AI review.** Lint, types, tests and build are free to re-run. Get them green first; never pay for a reviewer to find what a tool would.
- **Size the review to the change.** Typos, docs, copy and config tweaks under ~20 lines that touch no sensitive path skip `/council`. Checks plus your own diff read are enough. Routine = 1 Neon (`high`) reviewer (cap 2 rounds). Risky = Neon + Opus second opinion (cap 3 rounds).
- **Match model to role (`AGENTS.md`).** Astra (`medium`) implements and runs token-heavy verification; Neon (`high`) reviews and (`medium`) optimizes; Opus orchestrates and gives second-opinion reviews only on risky work. Don't burn Claude quota on routine diffs.
- **Trim noise, not context.** Show only the tail or failing lines of command output, and don't re-read files you just wrote. But reviewers must open callers, callees and tests of anything the diff changes; a bug is often in code the diff didn't touch. Never save tokens by hiding relevant code.
- **Script repeatable work.** UI checks run as saved Playwright tests, not live browsing. Re-running a script costs zero tokens.
- **Don't re-do settled work.** Round 2+ reviews only the new fixes. Never repeat a finding already triaged.
- **Load references only when needed.** Read `fix-ladder.md` and `pr-template.md` at the step that uses them, not up front.
- **Report usage.** End with a one-line estimate: reviewers used, rounds, and anything skipped to save tokens.

## 0. Should this exist? (ask early, not late)

- Restate the goal in one line. If there's a simpler path or an earlier decision it conflicts with, say so *before* building. Raise a change of direction early, never as a blocker on a finished PR.
- Closing work is fine. Code is cheap. If it turns out to be the wrong approach, say so and stop instead of polishing it.
- Keep changes small. Small is easy to verify, review, debug and revert.

## 1. Build, then verify like a user would

Tests, build, lint and types are the minimum, not the finish line.

- Run the project's checks (find them in CLAUDE.md, package scripts, Makefile or CI config). Show the commands and their output. Never just say "done."
- When the change has behavior a user can see, exercise it for real: run the app, hit the endpoint, run the CLI.
- **For UI, script it; don't click it.** Live browser control by the agent is slow, token-heavy and flaky. Write or extend a Playwright (or similar) E2E test that drives the flow, then run it. It's deterministic, costs no tokens to re-run, and stays in the repo as a regression test. Take screenshot, video and trace evidence from the test run. Use live agent-driven browsing only for a quick exploratory look, or when a script isn't worth it yet.
- If the UI is hard to script (no stable selectors, no seed data, real services needed), that's a codebase gap. Add `data-testid`s, fixtures or fakes rather than working around it.
- Test without burning tokens or real money: prefer fakes, mocks, seeded data and recorded fixtures (for example a fake model provider that replays pre-baked events) over live paid services.
- If the change *can't* be verified, that's a codebase problem. Note it under "Gaps" and suggest the harness or check that would make it verifiable. Code that's hard to check makes a codebase that's hard to work in.

## 2. Self-review in a fresh context

Never hand over work no agent has reviewed. Run `/council` on the diff (1 Neon reviewer for routine changes, adding Opus as a second opinion only for risky ones). It handles triage and convergence, so the user never sees raw reviewer comments.

## 3. Bloat check

Review layers add code as well as remove it. A 50-line fix shouldn't come out of review as 800 lines.

- Re-read the final diff against the original goal. Drop anything added only to satisfy a non-blocking finding, along with speculative abstractions, defensive code for impossible cases, and unrelated cleanups.
- If the diff is more than about 2x what the goal needs, simplify before opening the PR.

## 4. Open the PR (or just commit, for solo projects)

These are one-person projects: if there's no reviewer or CI to wait on, a PR is optional. Commit to a branch with the same notes (what, how verified, risk, how to revert) in the commit message, and merge once the checks and council are clean. Open a PR when the repo has CI or bots worth running, or when the user wants a record. Use [pr-template.md](references/pr-template.md). It must say what changed and why, how it was verified (with evidence), impact, risk and how to revert. Describe the risk; don't tag specific people. Humans decide who looks.

Label agent-written comments as agent-written ("Agent review on behalf of <user>"). An agent's approval never stands in for a human's.

Always stop for the user (never auto-merge) when the change touches:
- paths listed in the repo's `.claude/sensitive-paths` (create it from the template if missing)
- auth, billing or payments, secrets, CI/CD workflow files, release or update logic, database migrations, or a public API or wire protocol
- an architectural pattern others will copy

## 5. After merge: you land it, you own it

- Make sure it's reversible: a feature flag for risky behavior, or a single-commit revert.
- If something escapes and breaks, run `/postmortem`. Owning a fix isn't blame; it means you have the most context.

## Improving the system: the fix ladder

When you or a reviewer hit the same kind of mistake again, fix it at the **highest** rung that can prevent it. Read [fix-ladder.md](references/fix-ladder.md). In short: fix the code or architecture first, then static checks, and only then written guidance. Don't keep piling on instructions.
