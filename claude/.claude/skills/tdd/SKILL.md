---
name: tdd
description: Execute a full TDD red→green loop — one behavior at a time, phase by phase, using isolated subagents per phase to keep context lean. Supports resumption via a progress file. Third step in the /spec-writer → /spec-to-plan → /tdd → /code-review workflow.
---

# tdd

Full TDD loop. Reads the implementation plan, checks for a progress file to support resumption, then executes each phase in an isolated subagent. The main conversation only holds phase summaries — not test output and iteration history.

---

## Step 1 — Read Project Context

Read `CLAUDE.md` in the project root. Extract and note:

- **Test command**: how to run tests (e.g. `mix test`, `cargo test`, `npm test`)
- **Test file conventions**: where tests live, naming patterns
- **HTTP/external mocking approach**: what library or pattern the project uses for testing external calls
- **Return type conventions**: how functions signal success/failure
- **Key architectural rules**: constraints every phase must respect

If CLAUDE.md doesn't cover something (e.g. mocking approach), infer it from existing test files.

---

## Step 2 — Find the Plan

Look in `.docs/plans/`. If the user hasn't specified a file, list the directory and ask which one to use. Read the full plan before proceeding. If no plan exists, tell the user to run `/spec-to-plan` first.

---

## Step 3 — Check Progress

Look for a progress file at `.docs/plans/progress/{slug}.md` (matching the plan slug).

- **If it exists**: read it to determine which phases are already complete. Announce which phase you're resuming from.
- **If it doesn't exist**: create it now with this content:

```markdown
# TDD Progress: {Feature Name}

**Plan:** `.docs/plans/YYYYMMDD-{slug}.md`
**Started:** YYYY-MM-DD

```

Start from the first incomplete phase.

---

## Step 4 — Execute Phases via Subagents

For each incomplete phase (in plan order), spawn one `general-purpose` Agent. Do not start the next phase until the current one returns.

### Build the subagent prompt

Construct a self-contained prompt for the agent containing all of the following:

**1. Task framing**
```
You are implementing Phase {N}: {Title}.

Plan file: `.docs/plans/YYYYMMDD-{slug}.md`
Read Phase {N} from the plan to get the full description, modules, behaviors to test, and acceptance criteria.
```

**2. Reference skills** — include only skills listed under `Skills needed` for this specific phase. Pass the file path and instruct the agent to read it before writing any code touching that area. If the phase lists "none", omit this section entirely.

**3. Project conventions** — inline the conventions extracted from CLAUDE.md in Step 1. Do not ask the agent to re-read CLAUDE.md. Include at minimum:
- Test command and how to run a single test file
- Where test files live relative to source files
- How to mock/stub external HTTP calls
- Return type conventions for functions that can fail
- Any hard architectural rules (no certain libraries, required patterns, etc.)

**4. TDD loop**:
```
## TDD loop — execute for each behavior listed in the phase

For each behavior (in order):
1. Write one test verifying that behavior through the public interface only
2. Run the single-file test command, capturing output with: 2>&1 | head -60
   - Must FAIL (not error on compilation). If it errors, fix the test — not the implementation.
   - If it passes unexpectedly, the test is wrong — revise it.
3. Write the minimal implementation to make this one test pass. Do not anticipate future tests.
4. Run the single-file test command again (head -60) — must pass.
   - If it fails, diagnose and fix. Stop and report after 2 failed attempts.
5. Continue to next behavior.

After all behaviors pass:
- Run the full test suite, capturing output with: 2>&1 | head -80
- Full suite must be clean before this phase is considered complete.
- Commit all changed files with a concise single-line message describing what this phase implemented. Do not ask for confirmation — just commit.

Never refactor while red. Get to green first.
```

**5. Progress file update** — append a phase summary to `.docs/plans/progress/{slug}.md` when done:
```
## Phase N: {Title} — COMPLETE
Completed: YYYY-MM-DD
- Behaviors: N completed
- Tests: N tests in test/path/to_test.exs
- Changed: lib/path/to.ex, test/path/to_test.exs
- Deviations from plan: none / describe any

```

**6. Stop conditions** — stop and return immediately if:
- All behaviors for this phase are green ← normal path
- A cycle stays red after 2 fix attempts — describe the blocker clearly
- A plan assumption conflicts with the actual codebase — describe the conflict

### After each subagent returns

- **Complete**: verify the progress file was updated. Print the one-line phase summary. Continue to the next phase.
- **Blocked**: relay the blocker to the user and wait for guidance before spawning the next agent.

---

## Step 5 — Final Summary

When all phases are complete:

```
Phases completed: X / X
Full suite: passing

What was built:
- Phase 1: {Title} — {one-line summary from progress file}
- Phase 2: {Title} — {one-line summary from progress file}
...

Progress log: .docs/plans/progress/{slug}.md
```

Tell the user:

> "Run `/code-review` in a fresh conversation and pass it the spec and plan paths. The progress log has a full record of what was built."
