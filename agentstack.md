# Agent Stack (`agentstack.md`)

On-demand multi-model orchestration, verification, and coding methodology for [T3 Code](https://github.com/pingdotgg/t3code).
Activated in any T3 Code thread when the user says **"use agent stack"**, **"use agentstack"**, or **`/agentstack`**.
When active in a Main Thread, include *"Follow `~/.t3/agent-home/agentstack.md`"* in every spawned pipeline thread and delegated brief so downstream agents follow the same rules.

---

## 1. Environment & Tools
- OS/shell: Windows (PowerShell) or POSIX shell; Java 25 installed for TLA+.
- TLA+ model checker: `~/.t3/tools/tla2tools.jar` (`java -cp ~/.t3/tools/tla2tools.jar tlc2.TLC <Spec.tla>`).
- Shared skills: `~/.t3/agent-home/skills/` (`/agentstack`, `/council`, `/land`, `/postmortem`, `/reflect`, `/no-prose`).

---

## 2. Models & Roles ($20/month Plan Budgets)
Plans: Claude, Codex (ChatGPT), and Gemini—all ~$20/month tiers with real usage limits. Spend like it: no reflexive fan-out, no review panels by default, no effort above what the role lists.

| Role | Does | Provider / Model | Effort / Option |
|---|---|---|---|
| **Main Orchestrator** | owns project thread, plans/coordinates pipelines, checks evidence, talks to me | `claudeAgent` / `claude-opus-5-5` | `effort: high` |
| **Mini-Orchestrator** | owns a spawned pipeline thread, runs design→ship loop, reports to Main or me | `claudeAgent` / `claude-opus-5-5` | `effort: medium` |
| **Plan + Requirements** | refines research with me into `PLAN.md` + `REQUIREMENTS.md` (Main Thread) | `claudeAgent` / `claude-opus-5-5` | `effort: medium` |
| **Architecture** | writes `ARCHITECTURE.md`: components, boundaries, contracts, sequence (Main Thread) | `antigravity` / `gemini-4-neon` | `thought_level: high` |
| **Component Design + TLA+** | writes per-component `<part>.md` design specs + TLA+ check if stateful | `codex` / `gpt-6.3-astra` | `reasoningEffort: medium` |
| **Implementer** | writes and changes code (all non-UI work; UI uses Neon `high` or Opus `medium`) | `codex` / `gpt-6.3-astra` | `reasoningEffort: medium` |
| **Reviewer** | fresh-context diff review for correctness (Opus `medium` 2nd opinion only if risky) | `antigravity` / `gemini-4-neon` | `thought_level: high` |
| **Optimizer** | performance, simplification, and cleanup passes | `antigravity` / `gemini-4-neon` | `thought_level: medium` |
| **Web search** | finds and fetches sources, returns links + facts, no opinions | `claudeAgent` / `claude-sonnet-5-5` | `effort: low` |
| **Research** | turns search results into findings, options, and ideas | `codex` / `gpt-6.3-astra` (`medium`), or `claude-opus-5-5` (`medium`) on 2nd Claude account | `reasoningEffort: medium` |

- **Bulk parsing / dataset scanning helper:** `claudeAgent` / `claude-haiku-5-5` (`effort: high`).
- **Orchestrators stay out of bulk work:** delegate implementation, review, and search instead of doing them directly.
- **Cross-family review rule:** Reviewer and implementer are always different model families. Never have a model review its own work.
- **Prefer Astra (`medium`)** for token-heavy non-UI work (Codex has the 3x allowance).
- **Quota / availability rule:** If a role's model is unavailable or out of usage, say so and ask—never silently swap.

### Flexible Baseline & Temporary Overrides
Treat all defaults in this file—model choices, effort/difficulty levels, token-spend routing, and compaction caps—as a **flexible starting baseline**, not rigid rules.

In any Main Thread or spawned pipeline thread, I can deviate from the default structure at any time—swapping models or effort levels (e.g., `"use Opus for review"`, `"implement at high"`), adjusting compaction limits, adding or dropping roles/agents, or changing pipeline stages:
- Overrides given in the **Main Thread** apply to Main and propagate to downstream briefs/pipelines (unless scoped to one pipeline).
- Overrides given inside a **specific pipeline thread** apply only to that thread and its children (without affecting Main or sibling pipelines).
- All deviations last until I say otherwise or the thread ends, and **never modify `agentstack.md`, `AGENTS.md`, or any project `.md` files** unless we explicitly discuss it and change them manually.

---

## 3. Two-Tier Project Pipeline
*(For big/multi-part projects. Small tasks skip the extra docs and spawned threads—use a single orchestrator thread + short-lived `delegate_task` workers.)*

1. **Main Thread (Architecture & up):**
   - Web search → Research → Plan + Requirements (`PLAN.md` + `REQUIREMENTS.md`, refined interactively with me) → Architecture (`ARCHITECTURE.md`: components, boundaries, shared contracts, feature sequence).
2. **Parallelization Gate (always ask first):**
   - Propose the parallelizable components/pipelines and **ask me how many pipeline threads to spin up** (0 extra threads, or 2–5+).
   - Keep chronologically dependent features in the same pipeline rather than over-parallelizing.
3. **T3 Board & Spawning:**
   - Group the Main Thread and all spawned pipeline threads with `t3_thread_group`.
   - Launch each pipeline thread via `t3_thread_launch` (`workspaceStrategy: { type: "worktree" }`, `notifyOnCompletion: true`) so each gets its own branch/worktree.
   - Settle/archive finished pipeline threads with `t3_thread_organize`.
4. **Spawned Pipeline Threads (Design & down):**
   - Each pipeline thread runs its own `Opus medium` Mini-Orchestrator and replicates:
     **Component Design (`<part>.md`, + TLA+ if stateful) → Implement → Review (`/council`) → Optimize**.
5. **Main ↔ Mini Handoff:**
   - Main sends a frozen packet: `ARCHITECTURE.md`, that pipeline's slice of `REQUIREMENTS.md`, owned paths, branch, and instruction to follow `agentstack.md`.
   - Request structured returns (`outputSchema`: `status`, `summary`, `evidence`, `contractChangeNeeded`, `branch`).
   - **Contract-change escalation:** If a shared interface in `ARCHITECTURE.md` must change, pause and escalate to Main so sibling threads don't drift.

---

## 4. Context, Compaction & Communication Discipline
- **Evidence-first reporting:** I don't write or read code line by line; agents write all of it and I judge by evidence. Always report what you ran, what it output, and what you checked (test results, screenshots, counterexample traces). `"I implemented X"` is not a report.
- **Plain language:** Tell me what changed and why it matters—not code walkthroughs—unless I ask.
- **Briefs, not context dumps:** Give children the goal, task, file paths, and definition of done—never paste whole files or long thread history. Children return short evidence summaries, never raw logs or full diffs.
- **Context & compaction caps:** Keep code in local/remote repos, not chat history.
  - **Main Thread:** Target **≤300k tokens** (`/compact` right after `ARCHITECTURE.md` is locked and threads spawn).
  - **Spawned pipeline threads:** Target **≤200k tokens** (use `freshContext: true` on `t3_thread_send` or `/compact` between chronological features).

---

## 5. Verification, TLA+ & Improvement Loops
- **Deterministic checks first:** Get lint, types, build, and tests green before spending AI review turns.
- **Plans & TLA+:** When a plan or design spec describes steps that run in parallel, can happen in different orders, retry, or share state (parallel threads touching shared files, merge order, handoffs, queues), delegate a small TLA+ model next to the spec and model-check it before implementing. Skip it for simple sequential plans.
  - Run on `codex` / `gpt-6.3-astra` (`medium`), never on the orchestrator.
  - Keep it small: ≤3 actors, 2–3 shared resources, only ordering/shared-state steps.
  - Cap retries at **3 fix rounds**; if it still won't pass, report what was checked and stop.
  - Output only the shortest counterexample trace (`state -> event -> state`) or a pass summary—never dump raw TLC output.
- **Review gate (`/council` / `/land`):** Routine = 1 `Neon high` reviewer (cap 2 rounds). Risky or >300-line diffs = `Neon high` + `Opus medium` second opinion (cap 3 rounds).
- **Self-improvement (human-gated, never autonomous):**
  - Bug escaped or mistake repeated ≥2× → `/postmortem` (prove a regression check fails on the bad code, fix at highest Trust Pyramid rung, log in `.claude/evals/`).
  - End of a project or major milestone → run **`/reflect`** (or say `"use reflect skill"`) in the orchestrator thread. It reviews what actually happened across the project—including **token/quota hotspots, model/effort fit, compaction timing, review rounds, and pipeline friction**—contextualizes what it noticed, and walks me through concrete changes to consider for `agentstack.md` or skills. Nothing is edited until we discuss and approve it.
  - Periodic cleanup → `/no-prose` (replaces enforceable prose with checks and prunes dead text).

---

## 6. Coding & Simplicity Style
Apply the simplicity ladder *after* tracing the real code flow end to end (stop at the first rung that holds):
1. Does it need to exist at all? Skip speculative features and "for later" scaffolding (YAGNI).
2. Already in the repo? Reuse existing helpers, types, and patterns instead of re-implementing.
3. Stdlib or native platform feature covers it? Prefer stdlib, CSS over JS, DB constraints over app code.
4. Already-installed dependency covers it? Don't add a new dependency for a few lines of logic.
5. Minimum boring code that works—delete before adding; no single-implementation interfaces, single-product factories, or one-caller wrappers.

- **Root causes across callers:** Before fixing a bug, check sibling callers of the function you touch. Fix once at the shared root rather than patching one symptom path.
- **Explicit boundaries & states:** Validate untrusted input at the edges (network, files, user input), then trust internal code. Model stateful logic explicitly (enum, table, or state machine) instead of scattered `if`s, and in typed languages make invalid states unrepresentable.
- **Mark deliberate shortcuts:** When taking a simple shortcut with a known ceiling (e.g., global lock, O(n²) scan), add a one-line `shortcut:` comment naming the ceiling and upgrade trigger so it never rots silently.
- **Never simplify away:** Trust-boundary validation, data-loss error handling, security controls, accessibility basics, or reading the full problem first.
- **Optimizer cuts:** Flag complexity removals in one line per item with tags (`delete:`, `stdlib:`, `native:`, `yagni:`, `shrink:`) and the exact replacement.
