# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/). This repo lives at
`~/.dotfiles`, and each top-level directory (`ohmyposh`, `zed`, `zsh`, `claude`, ...)
is a stow "package" whose internal structure mirrors `$HOME`.

## Layout

```
~/.dotfiles/
  ohmyposh/
    .config/
      ohmyposh/
        base.toml
        default.toml
```

Stowing `ohmyposh` symlinks `~/.config/ohmyposh` -> `~/.dotfiles/ohmyposh/.config/ohmyposh`.

## Adopting an existing config (e.g. `~/.config/ohmyposh`)

Move the real files from `~/.config` into the dotfiles repo under a package
directory, then let stow symlink them back.

```shell
# 1. Create the package directory mirroring the path under $HOME
mkdir -p ~/.dotfiles/ohmyposh/.config

# 2. Move the real config into the repo
mv ~/.config/ohmyposh ~/.dotfiles/ohmyposh/.config/ohmyposh

# 3. Symlink it back into place
cd ~/.dotfiles
stow ohmyposh
```

`stow ohmyposh` walks `ohmyposh/` and, for every file/dir it finds, creates the
equivalent symlink at `~/<relative path>` — so `ohmyposh/.config/ohmyposh` becomes
`~/.config/ohmyposh -> ~/.dotfiles/ohmyposh/.config/ohmyposh`.

If `~/.config/ohmyposh` still exists (not yet moved) when you run `stow`, it will
refuse and report a conflict — that's why the `mv` has to happen first.

## Common commands

Run these from `~/.dotfiles`:

```shell
stow <package>            # symlink a package into $HOME
stow -D <package>         # remove (unstow) a package's symlinks
stow -R <package>         # restow (unstow then stow) — use after moving files within a package
stow -n -v <package>      # dry run, verbose — see what stow would do without doing it
stow */                   # stow every package
```

## Adding a new package

1. `mkdir -p ~/.dotfiles/<name>/<path/mirroring/home>`
2. Move the real file(s) there with `mv`.
3. `cd ~/.dotfiles && stow <name>`
4. Commit.

## Notes

- `.stow-local-ignore` excludes `README.md`, `.git`, `.gitignore`, backup/template
  files, etc. from being treated as stowable content.
- If stow reports a conflict, it means a real (non-symlink) file already exists at
  the target path — move or remove it before retrying.
