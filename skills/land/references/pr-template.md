# PR template

```markdown
## What and why
<1–3 lines: the problem, and the change that solves it. For a bug fix, the root cause.>

## Verified
- `<command>` → <result>
- <manual/E2E check: what was run, what was observed; screenshot/recording link>
- Gaps: <what the checks would NOT catch, or "none known">

## Impact and risk
- Impact: <1–10>. Who and what is affected: <users, surfaces>
- Risk: <1–10>. <what could break, blast radius, any sensitive paths touched>
- Review needed: <none / quick look / careful read of X>. Describe the reason; don't tag people.

## How to revert
<revert this commit / turn off flag `x` / migration rollback steps>

## Council
<rounds run, blocking findings fixed, findings dismissed with reasons, pre-existing issues noted but out of scope>

---
_Agent-written on behalf of <user>._
```

`.claude/sensitive-paths` template (one glob per line; changes here always wait for the user):

```
.github/workflows/**
**/auth/**
**/billing/**
**/migrations/**
```
