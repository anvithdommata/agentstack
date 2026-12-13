# Convert Agent Stack to Your Plans (`convertplans.md`)

Hand this file to your coding agent (e.g., *"Read `convertplans.md` and adapt Agent Stack to my plans"*) after cloning Agent Stack.

Your job as the agent is to **interview the user about their current subscriptions, APIs, and/or local models**, design a proportionally scaled version of the **Agent Stack** pipeline (preserving its two-tier architecture and verification discipline), get user sign-off on the proposed plan, and apply the updates cleanly across their local `~/.t3/agent-home/` files.

---

## Step 1 — Inspect & Interview (Ask Once, Concisely)

1. If running inside T3 Code, call `orchestrator_capabilities` first so you know the exact live `providerInstanceId`, `model`, and option keys (`effort`, `reasoningEffort`, `thought_level`, etc.) already connected.
2. Ask the user these 5 concise questions in one message:
   - **Cloud plans & accounts:** Which providers, plan tiers, and account counts do you have? *(e.g., Claude Free / Pro $20 / Max 5× $100 / Max 20× $200; Codex Plus $20 / Pro $200; Gemini/Antigravity Pro $20 / Ultra $250; or API-only / OpenRouter / Cursor / DeepSeek / Kimi / Grok / etc.)*
   - **Local models (optional):** Do you run local models (Ollama, LM Studio, vLLM, llama.cpp, MLX)? If yes: GPU/RAM, exact model IDs, and effective context window.
   - **Budget posture:** Stretch quotas leanly, balanced, or prioritize max quality/speed?
   - **ADE / Harness:** T3 Code, Claude Code, Codex CLI, OpenCode, or another harness?
   - **Primary workloads:** Mostly backend/systems, heavy UI/frontend, formal verification (TLA+/Lean), or large monorepos?

---

## Step 2 — Scale Proportionally (Preserve the Pipeline, Adapt the Knobs)

Keep the **two-tier Agent Stack structure** intact—**Tier 1 Main Thread** (Architecture & up → Parallelization Gate) and **Tier 2 Spawned Worktree Pipelines** (Component Design + TLA+ → Implement → Review → Optimize)—and scale **models, effort levels, context caps, review loops, and parallelism** proportionally using the matrix below.

### A. Cloud Subscription Tier Scaling

| Budget Band | Example Setup | Effort / Difficulty Scaling | Context Caps (Main / Pipeline) | Review & TLA+ Caps | Parallel Pipelines |
|---|---|---|---|---|---|
| **Ultra-Lean ($0–$20/mo)** | 1 paid plan or free/API-minimal | Keep Orchestrator `med`, Implementer `low`/`med`, Reviewer `med` (fresh context). Skip Optimizer on small diffs. | **≤180k / ≤120k** | 1 review round routine (2 risky). TLA+ only for critical concurrency (≤2 fix rounds). | 0–2 (prefer single-thread `delegate_task`) |
| **Baseline (~$60/mo — Default)** | 3 × $20/mo (Claude + Codex + Gemini) | Main Orch `high`, Mini Orch `med`, Plan+Req `med`, Arch `high`, Design/Impl/Research `med` (3× Codex), Review `high`, Optimize `med`, Search `low`, Bulk Parse `Haiku high`. | **≤300k / ≤200k** | Routine: 1 cross-family reviewer, cap **2 rounds**. Risky/>300 LOC: +2nd opinion, cap **3 rounds**. TLA+: ≤3 actors, ≤3 rounds. | 2–5 (user chooses at Gate) |
| **Mid-Tier ($100–$200/mo)** | e.g., Claude Max 5× + Codex Plus/Pro + Gemini Pro | Upgrade Plan+Req & Mini Orch to `high` on complex modules; allow Implementer/Design `high` on multi-file refactors; bump Architecture to `high`/`xhigh`. | **≤350k / ≤250k** | Routine: 1 cross-family `high` reviewer (cap 2–3). Risky: automatic 2-model panel (`high`), cap **3–4 rounds**. TLA+: ≤4 rounds. | 2–6 |
| **High / Pro ($200–$500+/mo or generous API)** | e.g., Claude Max 20× + Codex Pro + Gemini Ultra | Run Orchestrator, Architecture, Design, Complex Implementation, and Reviewer at `high` (reserve `xhigh` for gnarly debugging, macro-architecture, and risky security audits). | **≤400k / ≤300k** *(never uncap to 1M)* | Routine: 1 `high` cross-family reviewer (cap 3). Medium+/Risky: 2-model panel (`high`/`xhigh`), cap **4 rounds**. TLA+: ≤5 rounds; Lean escalation allowed on core invariants. | 3–8 |

### B. Mapping Non-Default Cloud Models (OpenRouter, DeepSeek, Kimi, Grok, API-Only, etc.)

Route by **role archetype**, not brand name:
1. **Main & Mini Orchestrator / Plan + Requirements:** Your strongest model at instruction-following, ambiguity handling, and plain-language communication.
2. **Architecture & Reviewer:** Your strongest long-context structural reasoner—**always from a different model family than the Implementer** whenever ≥2 families are available.
3. **Component Design, TLA+, & Implementer:** Your highest **throughput-per-dollar** agentic coding model (absorbs 60–75% of total token spend).
4. **Web Search & Bulk Parsing:** Fast, low-cost tier (never burn flagship quota on link fetching or log scanning).
5. **Single-provider users:** If the user only has one model family, warn them clearly that cross-family review is unavailable, and enforce **strict fresh-context reviews** (new subagent with zero author reasoning) + stronger deterministic checks to compensate.

### C. Integrating Local Models (Ollama, LM Studio, vLLM, llama.cpp, MLX)

Slot local models strictly by capability tier—never force a small local model into Main Orchestrator or Architecture where contract drift multiplies downstream errors:
- **Small local (7B–14B):** Bulk Parsing helper, log/test-output summarization, commit/PR draft formatting, trivial one-file edits.
- **Mid local coding models (24B–70B, e.g., Qwen-Coder, Devstral, DeepSeek distills):** Scoped Implementer for routine modules/tests, initial Component Design drafts, or a **free first-pass Reviewer** before escalating risky diffs to a cloud flagship.
- **Large / Frontier MoE local (100B+):** Full Implementer, Research synthesis, or an independent **Cross-Family Reviewer** paired against a cloud Implementer (zero marginal token cost + real model diversity).
- **Local context cap rule:** Cap local threads at **50–60% of the model's real KV-cache window** (e.g., 32k model → compact at ~18k; 128k model → compact at ~70k) to prevent KV-cache slowdown and attention collapse.

### D. Hard Invariants (Never Drop These)

Regardless of budget or model mix, always preserve:
1. **Context rot ceiling:** Even on unlimited plans or 1M-token models, **never uncap context to 1M**—keep Main ≤400k and Pipelines ≤300k (code lives in Git, not chat history).
2. **Deterministic checks before AI review:** Lint, types, builds, and tests pass first.
3. **Cross-family review whenever ≥2 model families exist** (never grade your own homework).
4. **Quota transparency:** If any model hits rate limits or goes unavailable, report and ask—never silently swap.
5. **Thread-level overrides stay temporary:** Deviations never rewrite `agentstack.md`, `AGENTS.md`, or project `.md` files unless explicitly approved.

---

## Step 3 — Present the Proposed Conversion & Wait for Approval

Before editing any file, show the user a concise **Before → After** table covering:
1. Every role's new `provider / model / option key & effort` (using exact IDs verified against their harness).
2. Updated **Main / Pipeline context caps** and recommended CLI auto-compact config values.
3. Updated **review round caps**, **TLA+/Lean thresholds**, and **parallel pipeline guidance**.
4. Any trade-offs (e.g., single-family review fallback or local KV-cache limits).

**Wait for explicit user approval before modifying files.**

---

## Step 4 — Apply Edits & Verify

Once approved, update only the applicable local config files:
1. **`~/.t3/agent-home/agentstack.md`** — update the Roles table, budget summary, context/compaction caps, TLA+ limits, and review gate rules.
2. **`~/.t3/agent-home/skills/council/SKILL.md`** and **`skills/land/SKILL.md`** — align default reviewer, second-opinion model, escalation threshold, and round caps.
3. **`~/.t3/agent-home/AGENTS.md`** — update the one-line plan summary if changed (keep `AGENTS.md` lean, under ~200 words).
4. **Auto-compact configs (if the user opts in):**
   - Claude Code (`~/.claude/settings.json`): set `env.CLAUDE_CODE_AUTO_COMPACT_WINDOW` to the new Main ceiling (e.g., `"300000"` or `"350000"`).
   - Codex (`~/.codex/config.toml`): set `model_auto_compact_token_limit` to the new Pipeline ceiling (e.g., `200000` or `250000`) with `model_auto_compact_token_limit_scope = "total"`.
5. **Sync & verify:** Re-run `powershell -NoProfile -ExecutionPolicy Bypass -File ~/.t3/agent-home/sync.ps1` (or verify symlinks on macOS/Linux), validate any edited JSON/TOML, and report what changed in plain language.

*(Keep `convertplans.md` out of always-on root instructions—run it only when your subscriptions, APIs, or local hardware change.)*
