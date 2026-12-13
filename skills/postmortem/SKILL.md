---
name: postmortem
description: "When a bug escaped, a change was reverted, or agents repeat the same mistake twice: find which layer should have caught it, prove a regression check fails on the bad code, and fix at the highest rung of the Trust Pyramid. Also tunes review noise. Use for /postmortem, /correct, after a revert/incident, or when the user says 'this keeps happening'."
---

# Postmortem & Correct: the improvement loop

Every escaped bug or repeated agent mistake (≥2 occurrences) becomes an automated constraint so the next agent cannot repeat it. Assume future agents only see the files they open and copy the nearest pattern.

## 1. Recover first

Revert or disable the flag if users are affected, then investigate. Fix forward only when quick and safe.

## 2. Pin the root cause & mistake class

- Single incident: find the introducing change (`git log`, `git blame`, bisect) with `file:line` evidence.
- Repeated mistakes: scan recent commits, reverts, review comments, and `.claude/review-log.md`. Group recurring errors into classes (a class counts once it has happened twice).

## 3. Ask which layer should have caught it

Verification (user-style testing) → static checks & CI → council review → human review of a sensitive path → rollback speed. Pick the earliest layer that *could* have caught it and say why it didn't.

## 4. Make it measurable and prove it catches the bug (required)

Add a regression check or test and **verify it fails on the bad version and passes on the fix**. Store the case in `.claude/evals/` (or the test suite) with a one-line note: what broke, which commit, which layer missed it. This eval set is what future skill/model changes get tested against.

## 5. Fix at the highest rung (Trust Pyramid)

Use the fix ladder (`~/.t3/agent-home/skills/land/references/fix-ladder.md`):
1. **Eliminate with architecture:** give state one owner, hide internals so bad imports fail, delete legacy patterns agents might copy.
2. **Enforce with types, lints, or CI:** make invalid states unrepresentable; write lint errors that name the exact replacement. Run the same command locally and in CI.
3. **Test behavior:** add/fix behavioral tests or build the missing verification harness (fixtures, fake provider, E2E script).
4. **Prose last:** only for irreducible judgment calls. If a written rule was already violated twice with no enforcer, promote it to rung 1–3 and delete the prose once enforced.

## 6. Tune review noise (periodically, or when review feels noisy)

Read `.claude/review-log.md`:
- Findings repeatedly dismissed as noise → remove that check from the reviewer prompt / `REVIEW.md`.
- Findings repeatedly *fixed* → promote up the ladder (lint/type) so reviewers stop spending turns on it.
- Councils hitting the round cap → changes are too big, or reviewers are mining pre-existing code.

## Report

Short summary: what broke (or the mistake class + occurrences), root cause, earliest layer that missed it, regression check added (with proof it failed before the fix), and the rung chosen (plus why higher rungs couldn't cover it).
