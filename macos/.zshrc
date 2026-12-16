# ---------------------------------------------------------------------------
# Powerlevel10k instant prompt — keep at the top. Anything that needs console
# input (password prompts, [y/n] confirmations) must go above this block.
# ---------------------------------------------------------------------------
# shellcheck disable=SC2296,SC1090
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

ZSH_CONFIG="$HOME/.config/zsh"
BREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"

# Source a file only if it exists.
source_if() { [[ -r "$1" ]] && source "$1"; }
# True if a command is available.
has() { (( $+commands[$1] )); }

# --- Prompt ----------------------------------------------------------------
source "$BREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"
source_if "$HOME/.p10k.zsh"  # customize with `p10k configure`

# --- History ---------------------------------------------------------------
HISTFILE="$HOME/.zhistory"
HISTSIZE=10000
SAVEHIST=10000
setopt share_history hist_expire_dups_first hist_ignore_dups hist_verify

# --- Oh My Zsh -------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
export ZSH_COMPDUMP="$ZSH/cache/.zcompdump-$HOST"
plugins=(brew eza fzf git)  # fzf plugin loads fzf key bindings + completion
source "$ZSH_CONFIG/eza.options.sh"  # zstyles must be set before OMZ loads
source "$ZSH/oh-my-zsh.sh"

# --- Tools -----------------------------------------------------------------
has mise   && eval "$(mise activate zsh)"
has zoxide && eval "$(zoxide init zsh --cmd j)"
if has atuin; then
  export ATUIN_NOBIND="true"
  eval "$(atuin init zsh)"
  bindkey '^r' atuin-up-search-viins
fi

# --- Completions -----------------------------------------------------------
has omp && eval "$(omp completions zsh)"
source_if "$HOME/.bun/_bun"
source_if "$ZSH_CONFIG/branchlet.zsh"

# --- Aliases ---------------------------------------------------------------
source "$ZSH_CONFIG/aliases.sh"

# --- Hooks -----------------------------------------------------------------
# List directory contents after every cd.
autoload -Uz add-zsh-hook
auto_ls() { ls }
add-zsh-hook chpwd auto_ls

# --- Key bindings / widgets ------------------------------------------------
# Ctrl+X Ctrl+E: edit current command in $EDITOR.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Ctrl+X l: clear screen and scrollback, keep current buffer.
clear-screen-and-scrollback() {
  echoti civis >"$TTY"
  printf '%b' '\e[H\e[2J\e[3J' >"$TTY"
  echoti cnorm >"$TTY"
  zle redisplay
}
zle -N clear-screen-and-scrollback
bindkey '^Xl' clear-screen-and-scrollback

# --- Shell plugins (syntax-highlighting must be sourced last) ---------------
source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
