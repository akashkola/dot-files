# Interactive zsh config. Managed from ~/dot-files (zsh/.zshrc).

# Per-machine tool choices, written by bootstrap.sh (not in the repo).
[[ -f ~/.zshrc.mise ]] && source ~/.zshrc.mise

# History: one file shared by all terminals, in the XDG state directory.
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
[[ -d ${HISTFILE:h} ]] || mkdir -p "${HISTFILE:h}"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS SHARE_HISTORY

setopt AUTO_CD INTERACTIVE_COMMENTS NO_BEEP

# Completion: cached dump, so startup stays fast.
autoload -Uz compinit
zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
[[ -d ${zcompdump:h} ]] || mkdir -p "${zcompdump:h}"
# Rebuild the completion dump once a day, so newly installed completions appear;
# otherwise reuse it (-C skips the check, which keeps startup fast).
if [[ -n $zcompdump(#qN.mh+24) ]]; then compinit -d "$zcompdump"; else compinit -C -d "$zcompdump"; fi
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Keys: Emacs-style line editing, and Up/Down search the history for what you typed.
bindkey -e
[[ -n ${terminfo[kcuu1]} ]] && bindkey "${terminfo[kcuu1]}" history-beginning-search-backward
[[ -n ${terminfo[kcud1]} ]] && bindkey "${terminfo[kcud1]}" history-beginning-search-forward

# Prompt: user@host, directory, and the git branch when inside a repo.
autoload -Uz vcs_info
zstyle ':vcs_info:git:*' formats ' (%b)'
precmd() { vcs_info }
setopt PROMPT_SUBST
PROMPT='%F{green}%n@%m%f %F{blue}%~%f%F{yellow}${vcs_info_msg_0_}%f
%# '

alias ls='ls --color=auto'
alias ll='ls -lah'
alias grep='grep --color=auto'
alias ..='cd ..'
alias g='git'

# mise: activates the pinned tools for this directory. Keep it last.
command -v mise >/dev/null && eval "$(mise activate zsh)"
