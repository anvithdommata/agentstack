---
name: no-prose
description: "Audit unstructured agent-facing prose (AGENTS.md, CLAUDE.md, GEMINI.md, skills, specs), replace enforceable rules with code, types, lints, or tests, and prune bulky surviving text via budget-scaled blinded ablation. Invoke ONLY when explicitly requested by the user (e.g., '/no-prose' or 'use no-prose skill'). Never auto-trigger."
---

# No prose

Audit unstructured agent-facing text in scope, replace mechanically enforceable rules with executable code, types, lints, or tests, and keep only prose that earns its context window.

Scope defaults to the repository root, or to the files/directories the caller names.

## 1. Inventory and classify

List every unstructured agent-facing file in scope (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `skills/**`, `.agents/**`, `.cursor/**`, architecture/spec docs). Record each file's byte size and total bytes before edits.

Classify each individual claim (not just whole files) into one of four buckets:
1. **Restates code, types, scripts, or existing lints** — delete.
2. **Mechanically enforceable** — convert into a type, typed API, linter rule (whose error message points to the fix), or test, then delete the prose.
3. **Operational, security, or user-workflow guardrail** (e.g., model routing, approval gates, reporting preferences) — keep if concise. Never delete these just because they aren't a linter check, and never ablate personal workflow preferences with a code-diff eval.
4. **Irreducible coding judgment call** — candidate to keep only if concise and proven useful.

## 2. Enforce first and delete dead prose

1. Delete all claims in bucket 1.
2. Convert bucket 2 claims into real checks (types, lints, tests, CI). Verify each new check fails on a real violation, then delete the replaced prose completely—never leave duplicate prose beside a check.
3. Never delete an operational, runtime, or security rule based on a speculative sketch for code you didn't inspect or verify.
4. Shrink always-on root files (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`) to concise survivors. Move task-specific rules into on-demand skills or path-scoped rules instead of root files.

### Default stop gate (save quota)

Stop after Step 2 if:
- no bulky coding prose survives (e.g., remaining coding rules are under ~2,000 words / ~12 KB), or
- the only survivors are concise operational/security/workflow guardrails.

Report before/after byte sizes, what checks were added, and what was deleted. Only proceed to Step 3 when bulky coding docs/skills remain or the user explicitly asks for an ablation eval.

## 3. Budget-scaled blinded ablation eval (optional)

Run this only when surviving coding prose or skills are large enough to justify the token spend.

1. Pick **1 representative real task** from the repo (2 only if needed) with an objective rubric and automated probe/stress tests.
2. **Pre-register the prune rule** before running (e.g., drop the larger text set unless it beats the smaller set by at least 2 points with zero probe regressions).
3. Run fresh isolated replicates on clean commits/worktrees that differ **only** in the text under test, delegated to **Astra (`medium`)** (`codex` / `gpt-6.3-astra`):
   - **Default budget ($20 plans):** 2 conditions (`A: Current` vs `B: Minimal root only, 0 skills/extra docs`) × **1–2 replicates**.
   - Expand to a 3rd replicate or a middle `Domain-only` arm only if the first pair is a close tie or the user asks for a full 3×3 sweep.
4. **Audit raw transcripts** for actual file opens and leaks: distinguish files the agent actually opened from files merely sitting in the system prompt, and flag any read of git history, sibling branches, or other runs.
5. **Grade blinded diffs + built artifacts only** (strip branch names, SHAs, and notes) using automated probe tests plus **Neon (`medium`)** (`antigravity` / `gemini-4-neon`) as a separate judge model. Counterbalance order on pairwise comparisons.

## 4. Report, prune, and encode failures

1. Report the scorecard across conditions (scores/medians, probe pass rates, byte sizes before and after).
2. List every doc/skill never opened, any transcript leaks, and where extra text helped or hurt.
3. Delete every coding doc, rule, or skill that fails the pre-registered prune rule. Never rationalize keeping prose that missed the bar.
4. Convert every recurring failure mode seen across runs into a test, type, or lint—never new prose.
