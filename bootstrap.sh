#!/usr/bin/env bash
# Set up a machine from this repo. Safe to rerun.
# Pins: mise (here, via MISE_VERSION) and uv (mise/.config/mise/config.toml).
set -euo pipefail
cd "$(dirname "$0")"

# mise cannot pin its own version, so MISE_VERSION lives here. Keep it in step
# with the README. uv is pinned in mise/.config/mise/config.toml.
MISE_VERSION="v2026.12.20"

export PATH="$HOME/.local/bin:$PATH"

# Progress log: printed to the terminal and appended to a file, so a run can be
# checked later. step() starts a phase; log() reports a result within it.
LOG_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/dot-files/bootstrap.log"
mkdir -p "$(dirname "$LOG_FILE")"
log()  { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*" | tee -a "$LOG_FILE" >&2; }
step() { log "==> $*"; }
log "Bootstrap started: $(pwd) on $(hostname) as $(whoami)"
trap 'log "FAILED at line $LINENO: $BASH_COMMAND (exit $?)"' ERR

# Tool groups. The tool names must match the keys in mise/.config/mise/config.toml.
# Tools in a group that is not selected are disabled on this machine.
ALL_GROUPS="python typescript rust c"

group_tools() {
  case "$1" in
    python)     echo "aqua:astral-sh/ruff aqua:astral-sh/ty" ;;
    typescript) echo "aqua:biomejs/biome npm:typescript npm:typescript-language-server node" ;;
    rust)       echo "rust aqua:rust-lang/rust-analyzer" ;;
    c)          echo "github:clangd/clangd conda:clang-format" ;;
  esac
}

# Ask which groups this machine needs. Arrow keys move, x toggles, Enter confirms.
# Non-interactive runs (no terminal) install every group.
# BOOTSTRAP_GROUPS="python rust" skips the menu, for scripted setups.
GUM_PYTHON="python - ruff; ty"
GUM_TYPESCRIPT="typescript - biome; typescript-language-server; node"
GUM_RUST="rust - toolchain; rust-analyzer"
GUM_C="c - clangd; clang-format"

if [ -n "${BOOTSTRAP_GROUPS:-}" ]; then
  for g in $BOOTSTRAP_GROUPS; do
    case " $ALL_GROUPS " in
      *" $g "*) ;;
      *) log "Unknown group in BOOTSTRAP_GROUPS: $g (valid: $ALL_GROUPS)"; exit 1 ;;
    esac
  done
fi

choose_groups() {
  if [ -n "${BOOTSTRAP_GROUPS:-}" ]; then
    echo "$BOOTSTRAP_GROUPS"; return
  fi
  if [ ! -t 0 ]; then
    echo "$ALL_GROUPS"; return
  fi
  # gum is pinned in mise/.config/mise/config.toml. Install just gum, since the
  # other tools are not chosen yet.
  mise install aqua:charmbracelet/gum >/dev/null || { log "Could not install gum."; exit 1; }
  local picked
  gum_bin=$(mise which gum) || { log "gum is not available through mise."; exit 1; }
  picked=$("$gum_bin" choose --no-limit \
    --show-help \
    --header "Tool groups for this machine" \
    "$GUM_PYTHON" "$GUM_TYPESCRIPT" "$GUM_RUST" "$GUM_C") || { log "Cancelled."; exit 1; }
  # An empty selection would disable every group, so stop and say so.
  [ -n "$picked" ] || { log "No group was ticked. Rerun and press x on the groups you need, or set BOOTSTRAP_GROUPS."; exit 1; }
  # Each line starts with the group name; keep only that word.
  echo "$picked" | awk '{print $1}' | tr '\n' ' '
}

step "Checking prerequisites"
for tool in curl stow; do
  command -v "$tool" >/dev/null || { log "Install $tool first: sudo apt install $tool"; exit 1; }
done
log "Found curl and stow."
# Warn only: Emacs grammars need a C compiler (build-essential) and git.
for tool in cc git; do
  command -v "$tool" >/dev/null || log "Warning: $tool is not installed (sudo apt install build-essential git). Emacs grammars need it."
done

if ! command -v mise >/dev/null; then
  step "Installing mise $MISE_VERSION"
  curl -fsSL https://mise.run | MISE_VERSION="$MISE_VERSION" sh
  log "mise installed: $(mise --version)"
else
  log "mise already installed: $(mise --version)"
fi

# Link each package directory into $HOME (mise/ -> ~/.config/mise/, ...).
STOW_PACKAGES="mise zsh fonts emacs skills"
step "Checking for files that would conflict with the links"
if ! conflicts=$(stow --simulate --restow --no-folding --target="$HOME" $STOW_PACKAGES 2>&1); then
  log "These files already exist and are not links from this repo:"
  log "$conflicts"
  log "Back them up or move them aside (for example: mv ~/.zshrc ~/.zshrc.bak), then rerun."
  exit 1
fi
log "No conflicts."
step "Linking packages into $HOME: $STOW_PACKAGES"
stow --verbose=1 --restow --no-folding --target="$HOME" $STOW_PACKAGES 2>&1 \
  | sed 's/\x1b\[[0-9;]*[a-zA-Z]//g' | grep -v '^UNLINK' | while IFS= read -r line; do log "  $line"; done
log "Linked: $STOW_PACKAGES"

# Claude Code reads skills from ~/.claude/skills. Point it at the shared
# ~/.agents/skills, which Stow filled above. Leave a real folder alone.
# An empty real folder (Claude Code creates one) is replaced; one with files is left alone.
if [ -d "$HOME/.claude/skills" ] && [ ! -L "$HOME/.claude/skills" ] && [ -z "$(ls -A "$HOME/.claude/skills")" ]; then
  rmdir "$HOME/.claude/skills"
  log "Removed the empty ~/.claude/skills folder (Claude Code creates it) to replace it with a link."
fi
if [ -L "$HOME/.claude/skills" ] || [ ! -e "$HOME/.claude/skills" ]; then
  mkdir -p "$HOME/.claude"
  ln -sfn "$HOME/.agents/skills" "$HOME/.claude/skills"
  log "Linked ~/.claude/skills -> ~/.agents/skills"
  log "Skills available to Claude Code: $(ls "$HOME/.agents/skills" | paste -sd' ' -)"
else
  log "Warning: $HOME/.claude/skills is a real folder; skills not linked there."
fi
if command -v fc-cache >/dev/null; then
  fc-cache -f "$HOME/.local/share/fonts" >/dev/null
  log "Font cache refreshed: $(fc-list | grep -c -i iosevka || true) Iosevka faces visible."
fi

step "Choosing tool groups"
SELECTED=$(choose_groups)

# Build the list of tools to disable: every group that was not selected.
DISABLED=""
for group in $ALL_GROUPS; do
  case " $SELECTED " in
    *" $group "*) ;;
    *)
      for tool in $(group_tools "$group"); do
        DISABLED="${DISABLED:+$DISABLED,}$tool"
      done ;;
  esac
done

# Per-machine choice, kept out of the repo. zsh/.zshrc loads it.
if [ -n "$DISABLED" ]; then
  {
    echo "# Written by bootstrap.sh. Tools disabled on this machine."
    echo "export MISE_DISABLE_TOOLS=\"$DISABLED\""
  } > "$HOME/.zshrc.mise"
else
  rm -f "$HOME/.zshrc.mise"
fi

log "Selected groups: ${SELECTED:-none}"
if [ -n "$DISABLED" ]; then
  log "Disabled on this machine (written to ~/.zshrc.mise): $DISABLED"
else
  log "All groups enabled."
fi
step "Installing tools with mise"
MISE_DISABLE_TOOLS="$DISABLED" mise install 2>&1 \
  | tr '\r' '\n' | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g' | grep -v '^[[:space:]]*$' | tee -a "$LOG_FILE" >/dev/null
log "Tools are installed. mise output is in the log."

# Tree-sitter grammars for Emacs. Needs a C compiler and git (warned about above).
if command -v emacs >/dev/null; then
  step "Installing Emacs tree-sitter grammars (this can take a few minutes the first time)"
  treesit_el="$HOME/.emacs.d/lisp/init-treesit.el"
  emacs --batch -l "$treesit_el" --eval '(my/treesit-install-missing)' >>"$LOG_FILE" 2>&1 || true
  missing=$(emacs --batch -l "$treesit_el" --eval '(princ (my/treesit-missing))' 2>/dev/null)
  if [ "$missing" != "nil" ]; then
    log "Warning: these tree-sitter grammars did not install: $missing"
    log "Retry with: emacs --batch -l $treesit_el --eval '(my/treesit-install-missing)'"
  else
    log "All grammars are installed."
  fi
else
  log "Emacs is not installed, so grammars were skipped."
fi

# Login shell: a separate, optional step. It asks first, because chsh needs your
# password. Skipped when zsh is missing or when no terminal is attached.
setup_login_shell() {
  step "Login shell"
  local zsh_path
  zsh_path=$(command -v zsh || true)
  if [ -z "$zsh_path" ]; then
    log "zsh is not installed. Install it with: sudo apt install zsh"
    return 0
  fi
  if [ -n "${SHELL:-}" ] && [ "$(readlink -f "$SHELL")" = "$(readlink -f "$zsh_path")" ]; then
    log "zsh is already the login shell."
    return 0
  fi
  if [ ! -t 0 ]; then
    log "Login shell unchanged (not interactive). To set it later: chsh -s $zsh_path"
    return 0
  fi
  if ! grep -qx "$zsh_path" /etc/shells; then
    log "$zsh_path is not in /etc/shells, so chsh will refuse it. Add it with: echo $zsh_path | sudo tee -a /etc/shells"
    return 0
  fi
  local answer
  read -r -p "Set zsh ($zsh_path) as your login shell? [y/N] " answer
  case "$answer" in
    y|Y) chsh -s "$zsh_path" && log "Login shell set to $zsh_path." || log "chsh failed. To retry: chsh -s $zsh_path" ;;
    *)   log "Login shell unchanged. To set it later: chsh -s $zsh_path" ;;
  esac
}
setup_login_shell

log "Done in ${SECONDS}s. Full log: $LOG_FILE"
