# Load private variables first
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# OpenSSL error with awscli
export CRYPTOGRAPHY_OPENSSL_NO_LEGACY=1

# System tools
## Mise (https://mise.jdx.dev/getting-started.html)
eval "$(~/.local/bin/mise activate zsh)"

# language, tool specific vars
## Elixir
export ELIXIR_ERL_OPTIONS="-kernel shell_history enabled"

# Postgres
export DYLD_LIBRARY_PATH=$DYLD_LIBRARY_PATH:/Applications/Postgres.app/Contents/Versions/latest/lib

# zinit: https://github.com/zdharma-continuum/zinit?tab=readme-ov-file#plugins-and-snippets
## Set the directory to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

## Download zinit if not already downloaded
if [ ! -d $ZINIT_HOME ]; then
    mkdir -p "$(dirname $ZINIT_HOME)"
    git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

## Source/load zinit
source "${ZINIT_HOME}/zinit.zsh"

# Plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

# Snippets
## a complete list of oh-my-zsh plugins: https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins
zinit snippet OMZP::git
zinit snippet OMZP::eza

# Load completions
autoload -Uz compinit && compinit
zinit cdreplay -q

# Oh-My-Posh Prompt customization
if [ "$TERM_PROGRAM" != "Apple_Terminal" ]; then
  eval "$(oh-my-posh init zsh --config $HOME/.config/ohmyposh/base.toml)"
fi

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':copmletion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'

# Keybindings
bindkey '^f' autosuggest-accept
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward

# History
HISTSIZE=10000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Shell integrations
eval "$(fzf --zsh)"
## zoxide (https://github.com/ajeetdsouza/zoxide#configuration)
eval "$(zoxide init zsh)"
eval "$(/opt/homebrew/bin/brew shellenv)"

# Aliases
# ccmg = personal account (token overrides the shared keychain, so it can run
# alongside ccvp). Generate once with `claude setup-token` (log in as personal)
# and save the printed token to ~/.claude-mg/.token (kept out of git).
alias ccmg='CLAUDE_CONFIG_DIR=~/.claude-mg CLAUDE_CODE_OAUTH_TOKEN="$(cat ~/.claude-mg/.token 2>/dev/null)" claude'
alias ccvp="claude"  # VibrantPlanet team account (uses login keychain)
alias gbd="git branch --merged | grep -v \* | xargs git branch -D"
alias tree="eza -aT --git-ignore"

# bun
## bun completions
[ -s "/Users/mitchellgritts/.bun/_bun" ] && source "/Users/mitchellgritts/.bun/_bun"

export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
