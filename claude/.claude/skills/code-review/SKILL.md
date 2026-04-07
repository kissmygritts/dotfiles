---
name: code-review
description: Review implemented code against the spec, plan, and project conventions — checking correctness, convention compliance, and code quality. Final step in the /spec-writer → /spec-to-plan → /tdd → /code-review workflow. Run in a fresh conversation after /tdd.
---

# code-review

Reviews implemented code against the spec, plan, and project conventions. Run in a fresh conversation after `/tdd`. Separate from the implementation agent to avoid confirmation bias.

---

## Step 1 — Read Project Context

Read `CLAUDE.md` in the project root. Extract the conventions checklist that will be used in Step 2 — return type conventions, testing requirements, architectural rules, banned patterns, etc.

If no CLAUDE.md exists, ask the user to describe the key conventions before proceeding.

---

## Step 2 — Locate Spec and Plan

This skill assumes no prior conversation context. Ask the user for the spec and plan file paths, or list `.docs/specs/` and `.docs/plans/` and ask which feature is being reviewed. Read both files before proceeding.

Optionally read the progress log at `.docs/plans/progress/{slug}.md` if it exists — useful for understanding deviations from the original plan.

---

## Step 3 — Review via Subagent

Spawn a `feature-dev:code-reviewer` agent with a self-contained prompt containing:

**1. Files to read**
- Spec: `.docs/specs/YYYYMMDD-{slug}.md`
- Plan: `.docs/plans/YYYYMMDD-{slug}.md`
- Progress log (if exists): `.docs/plans/progress/{slug}.md`

**2. Diff command** — instruct the agent to run this and work from its output:
```
git diff main...HEAD 2>&1 | head -500
```
If the branch is main, use `git diff HEAD~1` or ask the user for the correct base commit.

**3. What to check** — inline the conventions from CLAUDE.md, then add:

```
## Correctness vs spec
Review each acceptance criterion from the spec:
- Is it met by the diff?
- Is anything from Requirements absent from the diff?
- Did anything from Out of Scope sneak in?
Flag each gap: MISSING (not addressed) / PARTIAL (incomplete) / DRIFT (not in spec)

## Convention compliance
Check the diff against the project conventions listed above.

## Code quality
Report only HIGH-CONFIDENCE issues: bugs, logic errors, security problems.
Skip style opinions, naming preferences, and speculative improvements.
Do not suggest features, abstractions, or error handling beyond what the spec requires.
```

**4. Required report format**:
```
## Correctness (vs spec)
- [MISSING | PARTIAL | DRIFT] description — file:line if applicable

## Convention violations
- description — file:line

## Code quality
- description — file:line

**Ready to merge** / **Needs changes** — list blocking items explicitly
```
If a section is clean, write `All clear.` — do not omit the section.

---

## Step 4 — Report to User

Relay the agent's report verbatim. If the verdict is **Needs changes**, list the blocking items explicitly so the user knows what to fix before merging.
