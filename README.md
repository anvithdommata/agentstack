# Agent Stack

**Orchestration for ADEs ([T3 Code](https://github.com/pingdotgg/t3code)).** Agent Stack uses **token-powered parallelism** to run independent tasks side by side without burning through three $20/mo quotas. With **hand-picked models for each task**, Claude coordinates the work, Codex handles token-heavy implementation, and Gemini designs the architecture and reviews Codex's changes.

**Efficient handoffs** keep context small. Each pipeline gets a frozen architecture packet, works in an isolated Git worktree, and returns results and evidence through `outputSchema`.

For stateful or concurrent plans, Agent Stack applies **TLA+ verification methodologies** to check bounded models for invalid transitions and race conditions before coding starts—escalating to **Lean** proofs when core algorithms or invariants need mathematical verification across all input sizes—then gates merges on deterministic checks (lint, types, tests) and fresh-context review loops on a separate model, all under hard `300k`/`200k` context caps so long builds don't rot.

[![Core Spec](https://img.shields.io/badge/1._Core_Spec-agentstack.md-6366f1?style=flat-square)](./agentstack.md)
[![Interactive Board](https://img.shields.io/badge/Live_Demo-Interactive_Agent_Board-3b82f6?style=flat-square)](https://anvithdommata.github.io/agentstack/)
[![Providers](https://img.shields.io/badge/Providers-Claude_%7C_Codex_%7C_Antigravity-10b981?style=flat-square)](#roles--model-split)
[![Budget](https://img.shields.io/badge/Budget-3_%C3%97_%2420%2Fmo-f59e0b?style=flat-square)](#core-ideals--methodology)

> **Start with [`agentstack.md`](./agentstack.md)** — the single on-demand specification that drives the entire workflow. Load it in any T3 Code thread by saying **`use agent stack`**, **`use agentstack`**, or **`/agentstack`**.

<p align="center">
  <a href="https://anvithdommata.github.io/agentstack/">
    <img src="./assets/agent-board.png" alt="Agent Stack Interactive T3 Agent Board" width="100%" />
  </a>
</p>

*Click the board above to open the **[live interactive Agent Board](https://anvithdommata.github.io/agentstack/)** (click any of the 11 roles, adjust parallel pipelines, or step through the full lifecycle). Tier 1 (Main Thread) locks `PLAN.md`, `REQUIREMENTS.md`, and `ARCHITECTURE.md`; after a user-approved Parallelization Gate, Tier 2 spawns isolated git worktree pipelines grouped on T3 Code's Agent Board.*

---

## Core Ideals & Methodology

Built for an operator who **directs agents and evaluates evidence** instead of reading diffs line by line—without burning through consumer subscription limits:

- **Spend like 3 × $20/mo plans:** Route token-heavy work (specs, TLA+, non-UI code) to **Codex / Astra (`medium`)** where the 3× allowance goes furthest. Keep **Opus** out of bulk coding and search so its quota stays on judgment and coordination. No reflexive fan-out, no default review panels, and **never silently swap** if a model is unavailable or out of quota—ask first. On different plans (higher tiers like Max/Pro/Ultra, API keys, other cloud providers, or local models)? Hand [`setup/convertplans.md`](./setup/convertplans.md) to your agent to interview you about your setup and proportionally adapt the models, effort levels, review loops, and context caps.
- **Trust Pyramid (`Code & Architecture > Deterministic Checks > Verification > Prose`):** Prevent mistakes structurally before adding prompt rules. Lint, types, builds, and tests go green *before* spending AI review turns. Always-on global instructions stay tiny (a 16-line [`AGENTS.md`](./setup/AGENTS.md)); [`agentstack.md`](./agentstack.md) loads only on demand.
- **Evidence over code reading:** `"I implemented X"` is never a report. Workers prove behavior against the real runtime (test output, screenshots, CLI traces, or TLA+ counterexamples) and orchestrators summarize **what changed and why it matters** in plain language.
- **Cross-family review (never grade your own homework):** Implementer and reviewer are always different model families (`Astra` writes → `Neon High` audits in fresh context). Routine reviews cap at **2 rounds**; risky or >300-line diffs add an `Opus medium` second opinion (cap **3 rounds**).
- **Simplicity Ladder:** Trace the real code flow first, then stop at the first rung that holds: *1) YAGNI → 2) reuse existing repo code → 3) stdlib/native platform → 4) installed dependency → 5) minimum boring code*. Validate at trust boundaries, model states explicitly, and tag deliberate trade-offs with a one-line `shortcut:` comment naming ceiling and upgrade trigger.
- **Hard context caps (`≤300k` / `≤200k`):** Code lives in git, not chat history. Main Thread compacts right after architecture locks (**≤300k tokens**); spawned pipelines target **≤200k tokens** and send tight briefs + short evidence returns rather than file dumps or raw logs.
- **Human-gated improvement (zero autonomous drift):**
  - **`/postmortem`** — after an escaped bug or ≥2× repeated mistake: prove a regression check fails first, fix at the highest Trust Pyramid rung, log the eval.
  - **`/reflect`** — at project milestones: audits token/quota hotspots, model/effort fit, compaction timing, and review friction, then proposes concrete `agentstack.md` tweaks for approval.
  - **`/no-prose`** — periodically replaces enforceable prose with deterministic checks and prunes dead text.

---

## Roles & Model Split

Every slot below is a **flexible starting baseline**, not a rigid contract. Override models, effort levels, compaction limits, or stages in any thread at any time (`"use Opus for review"`, `"implement at high"`): Main Thread overrides propagate downstream, pipeline overrides stay local to that pipeline, and **temporary deviations never edit `agentstack.md`, `AGENTS.md`, or project `.md` files**.

| Tier | Role | Model & Effort | Why This Slot |
|---|---|---|---|
| **Tier 1 (Main)** | **Main Orchestrator** | `Claude Opus 5.5` (`high`) | Sustained judgment under ambiguity; plans, checks evidence, stays out of bulk work |
| **Tier 1 (Main)** | **Web Search** | `Claude Sonnet 5.5` (`low`) | Fast source gathering returning links and facts only—no opinions |
| **Tier 1 (Main)** | **Research** | `GPT-6.3 Astra` (`medium`)* | Synthesizes raw sources into options and trade-offs cheaply |
| **Tier 1 (Main)** | **Plan + Requirements** | `Claude Opus 5.5` (`medium`) | Interactive thought partner to lock `PLAN.md` + `REQUIREMENTS.md` |
| **Tier 1 (Main)** | **Architecture** | `Gemini 4 Neon` (`high`) | Macro system design & long cached context for `ARCHITECTURE.md` |
| **Tier 2 (Pipeline)** | **Mini-Orchestrator** | `Claude Opus 5.5` (`medium`) | Lean owner of one spawned worktree pipeline; drives design→ship and reports up |
| **Tier 2 (Pipeline)** | **Design + TLA+** | `GPT-6.3 Astra` (`medium`) | Per-component `<part>.md` specs + bounded TLA+ checks (≤3 actors, ≤3 fix rounds) when stateful |
| **Tier 2 (Pipeline)** | **Implementer** | `GPT-6.3 Astra` (`medium`) | Token-heavy non-UI coding on 3× Codex allowance *(UI uses `Neon high` or `Opus med`)* |
| **Tier 2 (Pipeline)** | **Reviewer (`/council`)** | `Gemini 4 Neon` (`high`) | Fresh-context cross-family diff audit *(+ `Opus med` 2nd opinion only if risky/>300 LOC)* |
| **Tier 2 (Pipeline)** | **Optimizer** | `Gemini 4 Neon` (`medium`) | Simplification & cleanup pass tagging `delete:`, `stdlib:`, `native:`, `yagni:`, `shrink:` |
| **Helper** | **Bulk Parsing** | `Claude Haiku 5.5` (`high`) | Cheap log/dataset scanning without burning flagship quota |

*\*Research can also run on `Claude Opus 5.5 (medium)` when using a second Claude account.*

---

## Why the Two-Tier Thread Process

Single-thread orchestration hits a wall on multi-part builds: context bloats, unrelated tasks pollute each other, and parallel workers collide on files. Flat agent swarms fail the other way: nobody owns shared contracts, so parallel branches silently diverge.

Splitting at the **Architecture boundary** solves both *(small tasks skip Tier 2 entirely and run in one thread with short-lived `delegate_task` workers)*:

1. **Main Thread owns Architecture & up:** Web search → Research → interactive `PLAN.md` + `REQUIREMENTS.md` → `ARCHITECTURE.md` (components, boundaries, shared contracts, feature sequence).
2. **Parallelization Gate (always asks first):** Before spawning anything, Main proposes the independent slices and **asks how many pipeline threads to spin up** (`0` extra threads, or `2–5+`). Chronologically dependent features stay inside the *same* pipeline rather than over-parallelizing.
3. **Spawned Worktree Pipelines own Design & down:** Each pipeline gets its own git branch/worktree and an `Opus medium` **Mini-Orchestrator** running the full inner loop: **Component Design (`<part>.md`, + TLA+ if concurrent/shared-state) → Implement → Review (`/council`) → Optimize**.
4. **Frozen handoffs & compact returns:** Main sends a frozen packet (`ARCHITECTURE.md`, that pipeline's slice of `REQUIREMENTS.md`, owned paths, branch, and `agentstack.md` pointer). Pipelines report back via a strict `outputSchema` (`status`, `summary`, `evidence`, `contractChangeNeeded`, `branch`)—never raw logs.
5. **Contract-change escalation:** If a pipeline hits a flaw in a shared interface from `ARCHITECTURE.md`, it pauses and escalates to Main so sibling pipelines never drift.
6. **Clean resets between features:** Pipelines use `freshContext: true` on `t3_thread_send` (or `/compact`) between sequential features to hold the **≤200k token** ceiling.

---

## Why T3 Code

T3 Code serves as the ADE (Agentic Development Environment) control plane that makes multi-provider orchestration practical without custom glue:

- **Cross-provider `delegate_task`:** An `Opus` orchestrator delegates directly to `codex` (`reasoningEffort`) and `antigravity` (`thought_level`) with native per-provider effort settings in one session.
- **Native Thread Groups & Agent Board:** `t3_thread_group`, `t3_thread_launch` (`notifyOnCompletion: true`), and `t3_thread_organize` keep Main and all pipeline threads visually grouped in the sidebar with automatic completion wakeups.
- **First-class worktree launches:** `workspaceStrategy: { type: "worktree" }` gives each Tier 2 pipeline an isolated git checkout and branch—no manual worktree scripting or file clobbering.
- **Structured `outputSchema` & `freshContext`:** Enforces concise, evidence-only worker returns and clean context resets between sequential pipeline features.
- **One synced `agent-home`:** [`setup/sync.ps1`](./setup/sync.ps1) links one [`AGENTS.md`](./setup/AGENTS.md), [`agentstack.md`](./agentstack.md), and shared `skills/` into Claude Code, Codex, Gemini CLI, and Antigravity at once.

---

## Repository Layout & Quick Start

```text
.
├── agentstack.md                  # #1 Core on-demand orchestration & coding spec (start here)
├── README.md                      # Architecture overview, methodology & setup
├── assets/
│   └── agent-board.png            # Preview of the interactive Agent Board
├── docs/
│   └── index.html                 # Live interactive Agent Board (GitHub Pages)
├── setup/
│   ├── AGENTS.md                  # Minimal always-on global pointer (16 lines)
│   ├── sync.ps1                   # Links agent-home into Claude, Codex, Gemini & Antigravity
│   └── convertplans.md            # Optional LLM prompt to adapt roles, efforts & caps to your plans/local models
└── skills/
    ├── agentstack/SKILL.md        # On-demand loader ("use agent stack" / /agentstack)
    ├── council/SKILL.md           # Cross-family review loop (Neon High + conditional Opus)
    ├── land/                      # Final verification, bloat check, fix-ladder & PR flow
    ├── no-prose/SKILL.md          # Prunes dead prose and promotes checks up the Trust Pyramid
    ├── postmortem/SKILL.md        # Regression-first loop for escaped bugs / ≥2× repeats
    └── reflect/SKILL.md           # Milestone audit of token spend, model fit & workflow friction
```

### Quick Start

1. **Clone the repo** and copy `agentstack.md`, `setup/AGENTS.md`, `setup/sync.ps1`, and `skills/` into `~/.t3/agent-home/`. Place both files from `setup/` directly at the root of that directory. **Discard `assets/`, `docs/`, and `README.md`** from your installation. They only support the repository and the live board. *(If you aren't on 3 × $20/mo plans, hand [`setup/convertplans.md`](./setup/convertplans.md) to your agent once to adapt your stack, then discard it too.)*
2. **Sync all providers (Windows PowerShell):**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File ~/.t3/agent-home/sync.ps1
   ```
   *(On macOS/Linux, symlink `~/.t3/agent-home/AGENTS.md` and `skills/*` into `~/.claude/`, `~/.codex/`, `~/.agents/skills/`, and `~/.gemini/`.)*
3. **Optional hardening:**
   - Auto-compact ceilings: set `CLAUDE_CODE_AUTO_COMPACT_WINDOW=300000` in `~/.claude/settings.json` and `model_auto_compact_token_limit = 200000` in `~/.codex/config.toml`.
   - TLA+ plan checks: place `tla2tools.jar` at `~/.t3/tools/tla2tools.jar` (requires Java 25).
4. **Activate in any T3 Code thread:** Type **`use agent stack`** or **`/agentstack`**.
