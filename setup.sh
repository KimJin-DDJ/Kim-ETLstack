#!/usr/bin/env bash
# Installs (or removes) the Kim-ETLstack skills for an AI coding agent.
# Copies each folder in ./skills into the skills directory and replaces {{KIT_ROOT}} in the
# copied Markdown with this kit's absolute path. Changes nothing else.
# Usage: ./setup.sh [--skills-dir DIR] [--uninstall]
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="${HOME}/.claude/skills"
UNINSTALL=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --skills-dir) SKILLS_DIR="$2"; shift 2 ;;
    --uninstall) UNINSTALL=1; shift ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

for dir in "$KIT_ROOT"/skills/*/; do
  name="$(basename "$dir")"
  [[ -f "$dir/SKILL.md" ]] || continue
  target="$SKILLS_DIR/$name"
  if [[ $UNINSTALL -eq 1 ]]; then
    [[ -d "$target" ]] && rm -rf "$target" && echo "removed  $name"
    continue
  fi
  mkdir -p "$SKILLS_DIR"
  rm -rf "$target"
  cp -R "$dir" "$target"
  find "$target" -name '*.md' -print0 | while IFS= read -r -d '' f; do
    tmp="$(mktemp)"; sed "s|{{KIT_ROOT}}|$KIT_ROOT|g" "$f" > "$tmp" && mv "$tmp" "$f"
  done
  echo "installed $name"
done
[[ $UNINSTALL -eq 1 ]] || { echo "Kit root: $KIT_ROOT"; echo "Done. Start your agent in a project folder and run /etl-start."; }
