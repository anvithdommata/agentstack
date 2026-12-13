# Global agent instructions

Shared by every agent T3 Code runs (Claude via ~/.claude/CLAUDE.md, Codex via ~/.codex/AGENTS.md, Gemini/Antigravity via ~/.gemini/GEMINI.md and ~/.gemini/config/GEMINI.md).
Edit this file only. Project-level AGENTS.md / CLAUDE.md files still apply on top.

## Environment
- Windows (PowerShell); Java 25 installed.
- TLA+ model checker: `~\\.t3\tools\tla2tools.jar`.

## Core preferences (always on)
- I don't write or read code line by line; agents write all of it. Report with evidence (what you ran, what it output, what you checked) and explain in plain language (what changed and why it matters, not code walkthroughs unless asked).
- Plans are ~$20/mo tiers (Claude, Codex, Gemini). Spend leanly; if a model is unavailable or out of quota, say so and askâ€”never silently swap.
- Temporary overrides in a thread never modify this file, `agentstack.md`, or any project `.md` files unless we explicitly discuss it and change them manually.

## Agent Stack (on-demand)
- Whenever I say **"use agent stack"**, **"use agentstack"**, or **`/agentstack`** in any thread (or a parent brief tells you to follow it), read and follow `~\\.t3\agent-home\agentstack.md` for the full multi-model orchestration workflow, roles, two-tier pipeline threads, TLA+ limits, and coding rules.
