# Runs for every zsh, including scripts. Keep it small.

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

# Skip the system-wide compinit, which would write ~/.zcompdump.
skip_global_compinit=1

export EDITOR="emacs -nw"

# ~/.local/bin holds mise and uv. Keep the list free of duplicates.
typeset -U path PATH
path=("$HOME/.local/bin" $path)
