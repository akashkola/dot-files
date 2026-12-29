# dot-files

Personal configs for WSL (Ubuntu) with zsh and Windows Terminal.

## Layout

| Directory | Links to | Contents |
|---|---|---|
| `mise/` | `~/.config/mise/` | Tool versions (`config.toml`), pinned |
| `zsh/` | `~/` | `.zshenv` (PATH, XDG dirs), `.zshrc` (prompt, history, completion, mise) |
| `emacs/.emacs.d/` | `~/.emacs.d/` | Emacs 30 config: `init.el`, `early-init.el`, `lisp/` |
| `fonts/` | `~/.local/share/fonts/` | Iosevka Bold (`SGr-Iosevka-Bold.ttc`, 51 MB) |

Not yet written: `git/`.

## Requirements

- Ubuntu/WSL with `curl`, GNU Stow (`sudo apt install stow`) and a C compiler (`sudo apt install build-essential`). The C compiler is needed for Emacs grammars and Rust builds.
- Emacs 30 (`sudo apt install emacs`), and zsh (`sudo apt install zsh`) if you want zsh.

## New machine

```sh
git clone <this repo> ~/dot-files
cd ~/dot-files
./bootstrap.sh
```

`bootstrap.sh` does, in order:

1. Installs mise (pinned version) if missing.
2. Checks that the files it would link don't already exist. If a real file is in the way (for example `~/.zshrc`), it stops and lists them. Back them up, then rerun.
3. Links the packages with Stow (`--no-folding`, so only files are linked, never whole directories).
4. Shows a checklist (gum) for the tool groups this machine needs: Python, TypeScript/JavaScript, Rust, C. Arrow keys move, `x` toggles, Enter confirms. Unselected groups are disabled on this machine through `~/.zshrc.mise`, which is generated and not tracked.
5. Runs `mise install`.
6. Installs the missing Emacs tree-sitter grammars.
7. Offers to make zsh your login shell (asks first; `chsh` needs your password).

Options:
- `BOOTSTRAP_GROUPS="python rust" ./bootstrap.sh` skips the menu. Unknown names are rejected.
- Without a terminal, every group is installed and the menu is skipped.

## Updating tools

Edit the versions in `mise/.config/mise/config.toml`, then run `mise install`.

Pins:
- mise: `MISE_VERSION` in `bootstrap.sh`. To change it on one machine, run `mise self-update <version>`.
- uv, ruff, ty, biome, rust, rust-analyzer, clangd, clang-format, gum, gh, typescript, typescript-language-server: exact versions in `config.toml`.
- node: `node = "24"`, which is a major version, not an exact one.
- Emacs packages: not pinned. They come from GNU ELPA and MELPA at whatever version is current, so two machines can differ.
- Tree-sitter grammars: pinned to release tags in `emacs/.emacs.d/lisp/init-treesit.el`.

## Per-project settings

- C: clangd needs a `compile_commands.json` in the project root (Meson writes one in the build directory; for `make`, use `bear -- make`).
- C is formatted on save only in projects that have a `.clang-format`. Indentation defaults to BSD braces and 4 columns; `.editorconfig` overrides the width.
- Biome uses tabs when a project has no `biome.json`. Add one to a project to choose the style.
- Legacy projects that need other whitespace rules can override the defaults with a `.dir-locals.el` file in the project root, or an `.editorconfig` file (Emacs 30 reads it).
