#!/usr/bin/env bash
# Python tooling needed by emacs/init.el (Eglot runs `ty server`).
set -euo pipefail

if ! command -v uv >/dev/null; then
    echo "uv not found; install it first: https://docs.astral.sh/uv/" >&2
    exit 1
fi

uv tool install ty
