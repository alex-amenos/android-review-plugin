#!/usr/bin/env bash
# Copies the skills in skills/ to the folders other agent tools read:
#   .opencode/skills/  (OpenCode)
#   .gemini/skills/    (Gemini CLI)
# skills/ is the source of truth. Run this after editing any SKILL.md.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
for target in .opencode/skills .gemini/skills; do
  rm -rf "$root/$target"
  mkdir -p "$root/$target"
  for dir in "$root"/skills/*/; do
    name="$(basename "$dir")"
    cp -R "$dir" "$root/$target/$name"
    echo "synced $name -> $target"
  done
done
