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

## Step 3 — Detect Project Type

Before spawning subagents, check whether this is an Elixir/Phoenix/LiveView project:
- Look for `mix.exs`, `.ex`/`.exs` files, or Phoenix/LiveView deps in `mix.exs`

If Elixir/Phoenix/LiveView is detected, you will spawn **two** review subagents (Steps 3a and 3b). Otherwise spawn only the standard reviewer (Step 3a).

---

## Step 3a — Standard Review Subagent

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

## Code quality — be thorough and critical
Look for and report:
- Bugs, logic errors, incorrect assumptions
- Security vulnerabilities
- DRY violations: duplicated logic, repeated patterns that belong in a shared function or module
- Overly complex implementations where a simpler approach exists
- Dead code or unnecessary indirection
- Missing or incorrect error handling at system boundaries (user input, external APIs)
Do not filter to "high confidence only" — if something looks off, flag it.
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

## Step 3b — Expert Persona Review (Elixir/Phoenix/LiveView projects only)

Spawn a second `general-purpose` agent in parallel with Step 3a. Prompt it with:

```
You are reviewing Elixir/Phoenix/LiveView code from two expert perspectives.

Read both persona files in full before reviewing:
- ~/.claude/skills/jose-valim/SKILL.md
- ~/.claude/skills/chris-mccord/SKILL.md

Then run and review the diff:
git diff main...HEAD 2>&1 | head -500

Also read any changed source and test files in full where you need more context beyond the diff.

Apply the "Reviewing code" section from each persona. Report findings using the output format defined in each persona file. Be direct and opinionated — this is a peer review, not a rubber stamp. If a persona has no findings, say so briefly — don't manufacture issues.
```

---

## Step 4 — Report to User

Relay both reports in full. Present the standard review first, then the expert persona review (if it ran). If either verdict is **Needs changes** / **needs work**, list the blocking items explicitly so the user knows what to fix before merging.
