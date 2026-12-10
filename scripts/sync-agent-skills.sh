#!/usr/bin/env bash
# Copies the skills in skills/ and the agent in agents/ to the folders other agent tools read:
#   .opencode/skills/ and .opencode/agents/  (OpenCode)
#   .gemini/skills/   and .gemini/agents/    (Gemini CLI)
# skills/ and agents/ are the source of truth. Run this after editing either.
# agents/ uses Claude's file format. The OpenCode and Gemini CLI agent files are
# generated from it: same description and same instructions, different frontmatter.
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

rm -rf "$root/.opencode/agents" "$root/.gemini/agents"
mkdir -p "$root/.opencode/agents" "$root/.gemini/agents"
# Display color of the agent: Android green. Claude reads `color:` from the source file and only
# accepts named colors, so it gets `green`. OpenCode takes a hex color, so it gets Android's
# brand green, #3DDC84 (from Android's brand guidelines).
# Gemini CLI documents no color field, so none is written for it.
opencode_color="#3DDC84"
for src in "$root"/agents/*.md; do
  file="$(basename "$src")"
  name="${file%.md}"
  description="$(sed -n 's/^description: //p' "$src" | head -n 1)"
  body="$(awk 'c>=2{print} /^---$/{c++}' "$src")"

  {
    printf -- '---\n'
    printf 'description: %s\n' "$description"
    printf 'color: "%s"\n' "$opencode_color"
    printf 'mode: subagent\n'
    printf 'permissions:\n'
    printf '  - action: edit\n    resource: "*"\n    effect: deny\n'
    printf '  - action: skill\n    resource: "*"\n    effect: allow\n'
    printf -- '---\n%s\n' "$body"
  } > "$root/.opencode/agents/$file"

  {
    printf -- '---\n'
    printf 'name: %s\n' "$name"
    printf 'description: %s\n' "$description"
    printf 'kind: local\n'
    printf 'tools:\n  - read_file\n  - read_many_files\n  - grep_search\n  - run_shell_command\n'
    printf 'temperature: 0.2\n'
    printf -- '---\n%s\n' "$body"
  } > "$root/.gemini/agents/$file"

  echo "synced agent $name -> .opencode/agents, .gemini/agents"
done
