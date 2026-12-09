#!/usr/bin/env bash
# Copies the skills in skills/ to .opencode/skills/ so OpenCode can discover them.
# skills/ is the source of truth. Run this after editing any SKILL.md.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
rm -rf "$root/.opencode/skills"
mkdir -p "$root/.opencode/skills"
for dir in "$root"/skills/*/; do
  name="$(basename "$dir")"
  cp -R "$dir" "$root/.opencode/skills/$name"
  echo "synced $name"
done
