# export plugins dir variable
export ZPLUGSDIR="$HOME/.local/share/zsh"
# Add local user bin to PATH
export PATH="$HOME/.local/bin:$PATH"
export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
export DOTFILES_DIR="$HOME/dotfiles"
# History settings
[[ ! -d "$ZSH_CACHE_DIR" ]] && mkdir -p "$ZSH_CACHE_DIR" || true
export HISTFILE="$ZSH_CACHE_DIR/.zsh_history"
HISTSIZE=10000
SAVEHIST=10200
setopt EXTENDED_HISTORY          # Write the history file in the ":start:elapsed;command" format.
setopt INC_APPEND_HISTORY        # Write to the history file immediately, not when the shell exits.
setopt SHARE_HISTORY             # Share history between all sessions.
setopt HIST_EXPIRE_DUPS_FIRST    # Expire duplicate entries first when trimming history.
setopt HIST_IGNORE_DUPS          # Don't record an entry that was just recorded again.
setopt HIST_IGNORE_ALL_DUPS      # Delete old recorded entry if new entry is a duplicate.
setopt HIST_FIND_NO_DUPS         # Do not display a line previously found.
#setopt HIST_IGNORE_SPACE         # Don't record an entry starting with a space.
setopt HIST_SAVE_NO_DUPS         # Don't write duplicate entries in the history file.
setopt HIST_REDUCE_BLANKS        # Remove superfluous blanks before recording entry.
setopt HIST_VERIFY               # Don't execute immediately upon history expansion.

#bindkey -r "^[H"
#bindkey -r "^[J"
#bindkey -r "^[K"
#bindkey -r "^[L"

typeset -U PATH path

# Source plugins
source "$ZDOTDIR/plugins.zsh"

# ===== Variables defined for certain plugins =====
# fzf settings. Uses sharkdp/fd for a faster alternative to `find`.
FZF_CTRL_T_COMMAND='fd --type f --hidden --exclude .git --exclude .cache'
FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='nvim'
else
  export EDITOR='nvim'
fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Source custom aliases
source "$ZDOTDIR/aliases.zsh" 2>/dev/null
source "$HOME/.aliases" 2>/dev/null

# ZSH functions path
fpath+=${XDG_CONFIG_HOME:-$HOME/.config}/zsh/.zsh_functions

# ============ Custom scripts configuration section ============
export PATH="$HOME/scripts:$PATH"

# ============ NodEnv configuration section ============
export PATH="$HOME/.nodenv/bin:$PATH"
eval "$(nodenv init -)"

# ============ Cargo configuration section =============
export PATH="$HOME/.cargo/bin:$PATH"

# ============ GO configuration section =============
export GOPATH="$HOME/go"
export PATH="$HOME/go/bin:$PATH"

# ============ Shell completions =============
# PNPM is a special case
[[ -f "$ZDOTDIR/completions/_pnpm.zsh" ]] && source "$ZDOTDIR/completions/_pnpm.zsh" || true
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

fpath+=$ZDOTDIR/completions
fpath+=$ZDOTDIR/completions/distrobox
autoload -U compinit
compinit

# Source fzf for zsh
[ -f $HOME/.fzf.zsh ] && source $HOME/.fzf.zsh

# Prompt: oh-my-posh. Init late so nothing overrides PROMPT afterwards.
# Edit ${XDG_CONFIG_HOME:-$HOME/.config}/oh-my-posh/config.json to customize.
if command -v oh-my-posh >/dev/null 2>&1; then
  # Export POSH_VPN (interface name) while a VPN interface has an IPv4
  # address; the prompt shows a lock for it. Must be registered before
  # oh-my-posh's own precmd so the value is fresh when the prompt renders.
  _posh_vpn_precmd() {
    local line
    POSH_VPN=
    for line in "${(@f)$(ip -4 -o addr show 2>/dev/null)}"; do
      [[ ${${(z)line}[2]} == (gpd|wg|*tun|tailscale)<-> ]] && { POSH_VPN=${${(z)line}[2]}; break }
    done
    export POSH_VPN
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _posh_vpn_precmd
  eval "$(oh-my-posh init zsh --config "${XDG_CONFIG_HOME:-$HOME/.config}/oh-my-posh/config.json")"
fi
export PATH=$PATH:$HOME/.spicetify

# opencode
export PATH=/home/andrei/.opencode/bin:$PATH

export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
# bun completions
[ -s "/home/andrei/.bun/_bun" ] && source "/home/andrei/.bun/_bun"

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
