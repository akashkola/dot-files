#!/usr/bin/env bash
# dotfiles -> ~/.agents/skills -> ~/.claude/skills
agents=~/.agents/skills
claude=~/.claude/skills
mkdir -p "$agents" "$claude"

link() {
  if [ -d "$2" ] && [ ! -L "$2" ]; then
    echo "skipping $2: it's a real directory, remove it first" >&2
    return
  fi
  ln -sfn "$1" "$2"
}

for skill in ~/dot-files/global-skills/*-skill; do
  name=$(basename "$skill" -skill)
  link "$skill" "$agents/$name"
  link "$agents/$name" "$claude/$name"
done
