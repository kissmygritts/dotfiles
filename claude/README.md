## Shared Skills

Skills in `.claude-shared/skills/` are shared across both accounts via per-skill
symlinks in `.claude/skills/` and `.claude-mg/skills/`. Account-specific skills
live as real directories in those same dirs.

After adding or removing a shared skill, run:

```shell
./link-shared-skills.sh
```

## Helpful Commands

```shell
# I ran this to copy the nuxt ui skill from a larger github repo
cd .claude/skills/nuxt-ui
curl -L https://api.github.com/repos/nuxt/ui/tarball/v4 | \
  tar -xz --strip=3 "*/skills/nuxt-ui"
```
