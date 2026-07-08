---
name: to-issue
description: Capture a single idea, enhancement, or decision from the current conversation as one GitHub issue in the current repo. Use mid-session when you've agreed on something worth tracking but can't implement now — to avoid losing the context.
---

# To Issue

Turn a single idea or decision from the current conversation into one GitHub issue.

## Process

### 1. Identify the idea

Use the idea passed as args. If no args, infer the most recent concrete idea, enhancement, or decision from the conversation that hasn't been captured yet. If it's ambiguous, ask the user to clarify in one sentence before proceeding.

### 2. Identify the repo

Run `git remote get-url origin` in the current working directory to find the GitHub repo. Parse the owner/repo from the URL. If it's not a GitHub remote or the directory isn't a git repo, ask the user which repo to use.

### 3. Draft the issue

Write a concise issue with:

- **Title**: short, action-oriented (≤ 72 chars)
- **Body**: what the idea is and why it matters — enough context to act on it cold without this conversation. Include any constraints, tradeoffs, or prior decisions that informed the idea.
- **Labels**: infer from the idea type (e.g. `enhancement`, `bug`, `question`) — only use labels likely to exist; omit if unsure.

Do NOT pad the body. The goal is preserved context, not a formal spec.

### 4. Confirm and create

Show the user the drafted title and body. If they approve or edit, create the issue:

```
gh issue create --repo <owner/repo> --title "..." --body "$(cat <<'EOF'
...
EOF
)"
```

Return the issue URL on completion.
