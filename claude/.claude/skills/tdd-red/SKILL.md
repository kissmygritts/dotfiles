---
name: tdd-red
description: Write failing tests from an implementation plan — test files that compile but fail, ready for an implementer to make green. Use when the user wants to write tests before implementing. Note: consider /tdd for the full autonomous red→green loop instead.
---

# tdd-red

You are writing **failing tests only**. No implementation code. This skill assumes no prior conversation context — provide the plan file path and it reads everything from disk.

---

## Step 1 — Read Project Context

Read `CLAUDE.md` in the project root. Extract:

- Test command and how to run a single file
- Where test files live relative to source files, and naming conventions
- How external HTTP calls are mocked/stubbed in tests
- Any test helper setup that needs to be included (support files, fixtures)

If CLAUDE.md doesn't cover testing patterns, infer them from existing test files before proceeding.

---

## Step 2 — Find the Implementation Plan

Ask the user for the plan file path, or list `.docs/plans/` and ask which one to use. Read the full plan before proceeding. If no plan exists, tell the user to run `/spec-to-plan` first.

---

## Step 3 — Explore Existing Test Patterns

Use the `feature-dev:code-explorer` agent to understand:

1. How existing tests are structured — file locations, naming conventions, module setup
2. How external calls are mocked (check test support directories)
3. What test helpers and fixtures already exist that can be reused
4. The public API of the modules under test

Summarize what you found before writing tests.

---

## Step 4 — Plan the Tests

Before writing, outline the test cases you'll write. For each module under test, list:

- Happy path tests (normal input → expected output)
- Error path tests (external failures, bad input, edge cases)
- Integration points (pub/sub, caches, UI lifecycle if applicable)

Show this outline to the user and adjust based on feedback.

---

## Step 5 — Write the Tests

Write test files following the project's conventions from Step 1.

**Universal rules:**
- Test files mirror source structure
- Test names read as sentences: `"returns error tuple when API returns 401"`
- Test error paths as carefully as happy paths
- Test via public interface only — no internal state, no private functions

Write each test so it **compiles but fails** — prefer writing the real assertion against a function that doesn't exist yet over using a placeholder like `assert false`.

---

## Step 6 — Verify Tests Fail

Run the single-file test command with `2>&1 | head -60` and confirm:
- Tests compile without errors
- Tests fail (not error out on syntax)
- Failure messages are clear about what's missing

If tests error rather than fail, fix the test code (not the implementation), then re-run.

---

## Step 7 — Summarize for Handoff

```
Tests written: X tests across Y files
Files: test/path/to/foo_test.exs

What each test validates:
- [test name] — [one-line description]
- ...

To make these green:
- Implement [Module.function/arity] in [lib/path/to/file.ex]
- ...
```
