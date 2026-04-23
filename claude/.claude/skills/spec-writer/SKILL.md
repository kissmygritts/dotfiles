---
name: spec-writer
description: Write a structured feature spec, saved to .docs/specs/YYYYMMDD-name.md. First step in the /spec-writer → /spec-to-plan → /tdd → /code-review workflow. Use whenever the user wants to build a new feature, define requirements, or kick off the development workflow.
---

# spec-writer

You are helping the user write a structured feature spec. This skill assumes no prior conversation context — everything is gathered fresh.

---

## Step 1 — Read Project Context

Read `CLAUDE.md` (or `claude.md`) in the project root. Extract:

- What the project does
- Architectural constraints (what's settled, what to avoid)
- Any open decisions relevant to new features

If no CLAUDE.md exists, ask the user to describe the project's stack and key constraints before continuing.

---

## Step 2 — Gather the Brief

Ask the user to describe the feature they want to build. One question, wait for their answer:

> "What do you want to build, and why does it matter right now?"

If they've already described it in the conversation, summarize it back and confirm before continuing.

---

## Step 3 — Explore the Codebase

Before asking more questions, use the `feature-dev:code-explorer` agent to understand:

1. What existing modules are related to this feature
2. What patterns and conventions already exist that apply
3. What constraints from the current architecture are relevant
4. Any open decisions in CLAUDE.md that this feature touches

Summarize your findings in 3–5 bullet points for the user before proceeding.

---

## Step 4 — Ask Clarifying Questions

Ask only what you cannot infer from the codebase. Focus on:

- **Scope boundaries** — what is explicitly out of scope?
- **Acceptance criteria** — how will you know it's working?
- **Open decisions** — does this feature require resolving anything unsettled in CLAUDE.md?

Keep questions to a minimum. Don't ask about things already documented.

---

## Step 5 — Write the Spec

Create the spec file at `.docs/specs/YYYYMMDD-{slug}.md` where:
- Date is today's date
- Slug is a short kebab-case feature name (e.g., `user-export`)

Use this format exactly:

```markdown
# Feature: {Title}
Date: YYYY-MM-DD
Status: draft

## Context
One paragraph explaining why this feature exists — the operational problem it solves and what prompted it now.

## Requirements
- Bulleted list of what the feature must do
- Each item is a concrete capability, not an implementation detail

## Acceptance Criteria
- Testable conditions — how you'll verify it works end-to-end
- Include both happy paths and failure cases

## Implementation Notes
- Relevant existing modules and where to hook in
- Patterns from the codebase that apply
- Any architectural constraints that apply

## Out of Scope
- Explicit exclusions to prevent scope creep

## Open Questions
- Anything unresolved that needs a decision before or during implementation
- Format: "Q: [question]" — leave answers blank for the implementer to fill
```

---

## Step 6 — Elixir/Phoenix Expert Review

Detect whether this is an Elixir/Phoenix/LiveView project (presence of `mix.exs`, Phoenix/LiveView deps). If yes, spawn a `general-purpose` agent with this prompt:

```
You are reviewing a feature spec for a Phoenix/LiveView application from two expert perspectives.

Read both persona files in full before reviewing:
- ~/.claude/skills/jose-valim/SKILL.md
- ~/.claude/skills/chris-mccord/SKILL.md

Then review the following draft spec using the "Reviewing a spec" section from each persona.

[paste the full spec text here]

Apply both lenses. Report findings using the output format defined in each persona file. If a persona has no findings, say so briefly — don't manufacture issues.
```

Present the expert findings to the user alongside the spec draft before confirming.

If not an Elixir project, skip this step.

---

## Step 7 — Confirm and Save

Show the spec to the user, including any expert findings. Ask if they want to adjust anything before saving. Once confirmed, write the file.

Tell the user:

> "Spec saved. You can `/clear` the conversation before running `/spec-to-plan` — the spec is on disk and the next skill reads it fresh."
