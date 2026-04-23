---
name: spec-to-plan
description: Turn a spec into a phased implementation plan using vertical slices (tracer bullets), saved to .docs/plans/YYYYMMDD-name.md. Second step in the /spec-writer → /spec-to-plan → /tdd → /code-review workflow.
---

# spec-to-plan

Turn a spec into a phased implementation plan using vertical slices (tracer bullets). This skill assumes no prior conversation context — provide the spec file path and it reads everything from disk.

---

## Step 1 — Read Project Context

Read `CLAUDE.md` in the project root. Extract:

- Stack and key architectural decisions
- Conventions that phases must follow
- Which reference skills or docs apply to which parts of the codebase

If no CLAUDE.md exists, ask the user to describe the stack and key constraints.

---

## Step 2 — Locate the Spec

Ask the user for the spec file path, or list `.docs/specs/` and ask which one to use. Read the file before proceeding. If no spec exists, tell the user to run `/spec-writer` first.

---

## Step 3 — Explore the Codebase

Use the `feature-dev:code-explorer` agent to understand:

1. Which existing modules the spec touches
2. Patterns already established that this feature must follow
3. Any open questions in the spec that codebase exploration can resolve

Summarize findings in 3–5 bullet points before drafting phases.

---

## Step 4 — Identify Durable Architectural Decisions

Before slicing into phases, identify decisions that are fixed across all phases:

- New or modified data structures and their fields
- New modules to create and where they live
- Any infrastructure changes (config, routing, etc.)
- Reference skills or docs that apply to specific phases

These go in the plan header so every phase can reference them.

---

## Step 5 — Draft Vertical Slices

Break the spec into **tracer bullet** phases. Each phase is a thin vertical slice that cuts through ALL relevant layers end-to-end — data model, business logic, UI, tests — not a horizontal layer slice.

<vertical-slice-rules>
- Each slice delivers a narrow but complete path through the full stack
- A completed phase is independently testable and demoable
- Prefer many thin slices over few thick ones
- Do NOT include specific function names or implementation details likely to change
- DO include: module names, data structure field names, route paths, config keys
- Keep phases ordered so each one builds on the last with minimal backtracking
</vertical-slice-rules>

---

## Step 6 — Elixir/Phoenix Expert Review

Detect whether this is an Elixir/Phoenix/LiveView project (presence of `mix.exs`, Phoenix/LiveView deps). If yes, spawn a `general-purpose` agent with this prompt:

```
You are reviewing a phased implementation plan for a Phoenix/LiveView application from two expert perspectives.

Read both persona files in full before reviewing:
- ~/.claude/skills/jose-valim/SKILL.md
- ~/.claude/skills/chris-mccord/SKILL.md

Then review the following draft plan — the Architectural Decisions section and the phase breakdown — using the "Reviewing a plan" section from each persona.

[paste the full plan text here]

Apply both lenses. Report findings using the output format defined in each persona file. If a persona has no findings, say so briefly — don't manufacture issues.
```

Present the expert findings to the user before the phase quiz. Incorporate any clear corrections into the draft before asking the user to confirm.

If not an Elixir project, skip this step.

---

## Step 7 — Quiz the User

Present the proposed breakdown as a numbered list. For each phase show:

- **Title**: short descriptive name
- **Covers**: which spec requirements this phase addresses

Ask the user:
- Does the granularity feel right? (too coarse / too fine)
- Should any phases be merged or split?

Iterate until approved.

---

## Step 8 — Write the Plan File

Write the plan to `.docs/plans/YYYYMMDD-{slug}.md` where:
- Date is today's date
- Slug matches the spec slug

Use this template:

```markdown
# Plan: <Feature Name>

**Date:** YYYY-MM-DD
**Source spec:** `.docs/specs/YYYYMMDD-{slug}.md`

---

## Architectural Decisions

Durable decisions that apply across all phases:

- **New structures**: ...
- **New modules**: ...
- **Modified structures**: ...
- **Infrastructure changes**: (none / describe)
- **Skills/docs to read**: list each reference and which phase numbers it applies to

---

## Phase 1: <Title>

**Covers:** <which spec requirements>
**Skills needed:** <!-- list reference docs/skills, or "none" -->
**Parallel group:** <!-- A, B, C... Phases sharing a group label can run in parallel. Omit if sequential. -->

### What to build

A concise description of this vertical slice end-to-end. Describe behavior, not layer-by-layer steps.

### Modules

- `Module.Name` — what changes or gets created

### Behaviors to test

Ordered list of discrete behaviors for the red→green loop. One test per behavior.

- Behavior 1
- Behavior 2

### Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2

---

## Phase 2: <Title>

**Covers:** <which spec requirements>
**Skills needed:** <!-- or "none" -->
**Parallel group:** <!-- omit if sequential -->

<!-- repeat -->
```

---

## Step 9 — Stop

After writing the file, tell the user:

> "Plan saved to `.docs/plans/YYYYMMDD-{slug}.md`. You can `/clear` the conversation before running `/tdd` — the plan is on disk and the next skill reads it fresh."

Do NOT proceed to writing tests or implementation code.
