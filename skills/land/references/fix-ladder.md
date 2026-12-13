# The fix ladder

When an agent (or a human) keeps making the same mistake, fix it at the highest rung possible. Only move down a rung once you've tried the one above and it can't prevent the problem.

1. **The codebase itself.** Make the wrong thing hard to write. Use better architecture, clearer module boundaries, types that make invalid states impossible to represent, one obvious way to do each thing, and helpers that make the right path the easy path. Don't do this with comments scattered everywhere.
2. **Static analysis.** Lint rules, type checks, custom checks, tests and CI gates give the agent machine feedback when it gets something wrong. A test that fails beats a sentence it might ignore.
3. **Prose, as a last resort.** CLAUDE.md, AGENTS.md, a REVIEW.md, a skill. Use these only for what rungs 1 and 2 can't enforce.

## Rules for prose files

- Keep them short. CLAUDE.md says what the project is: stack, how to run and verify, conventions, goals and non-goals. Link to other docs instead of growing it.
- Update them mainly when **the repo changed and a line became untrue**. Don't do it reactively every time an agent annoys you. A guidance file that changes daily is a sign you're on the wrong rung.
- REVIEW.md (optional, per area) says what failure looks like there ("docs: it lies", "config: it misroutes"), which paths to skip, and that findings need file:line evidence.

## Mental model

Picture a very smart engineer on their first day. They've worked in thousands of codebases, never in this one, and will do tedious work forever without complaint. Make the repo easy for them to dive into blind. Fill the holes in the maze instead of handing them longer directions at the door.
