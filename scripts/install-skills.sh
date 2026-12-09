#!/usr/bin/env bash
# Installs or updates the Android review skills, and the android-pr-reviewer agent, for OpenCode or Gemini CLI.
# Running it again replaces the installed copies, so it works as an updater too:
#   git pull && ./scripts/install-skills.sh --tool opencode --scope user
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: scripts/install-skills.sh --tool <opencode|gemini> --scope <user|project> [--project-dir DIR] [--no-agent] [--dry-run]

  --tool         Which agent tool to install the skills for.
  --scope        user:    install for every project on this machine.
                 project: install into one repository (default: current directory).
  --project-dir  Project to install into. Only used with --scope project.
  --no-agent     Install only the skills, not the android-pr-reviewer agent.
  --dry-run      Show what would be copied without changing anything.

Only the skills and the agent from this repository are replaced. Other skills
and agents in the destination folders are left alone.
USAGE
}

tool="" scope="" project_dir="$PWD" dry_run=0 with_agent=1
while [ $# -gt 0 ]; do
  case "$1" in
    --tool) tool="${2:-}"; shift 2 ;;
    --scope) scope="${2:-}"; shift 2 ;;
    --project-dir) project_dir="${2:-}"; shift 2 ;;
    --no-agent) with_agent=0; shift ;;
    --dry-run) dry_run=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

[ -n "$tool" ] && [ -n "$scope" ] || { usage >&2; exit 1; }

case "$tool:$scope" in
  opencode:user)    dest="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills" ;;
  opencode:project) dest="$project_dir/.opencode/skills" ;;
  gemini:user)      dest="$HOME/.gemini/skills" ;;
  gemini:project)   dest="$project_dir/.gemini/skills" ;;
  *) echo "Invalid --tool/--scope: $tool/$scope" >&2; usage >&2; exit 1 ;;
esac

root="$(cd "$(dirname "$0")/.." && pwd)"
[ "$scope" = "project" ] && [ ! -d "$project_dir" ] && { echo "Project directory not found: $project_dir" >&2; exit 1; }

echo "Installing into $dest"
[ "$dry_run" -eq 1 ] || mkdir -p "$dest"
for dir in "$root"/skills/*/; do
  name="$(basename "$dir")"
  if [ "$dry_run" -eq 1 ]; then
    echo "would install $name"
  else
    rm -rf "${dest:?}/$name"
    cp -R "$dir" "$dest/$name"
    echo "installed $name"
  fi
done

if [ "$with_agent" -eq 1 ]; then
  agents_dest="${dest%/skills}/agents"
  echo "Installing the agent into $agents_dest"
  [ "$dry_run" -eq 1 ] || mkdir -p "$agents_dest"
  for file in "$root/.$tool/agents/"*.md; do
    name="$(basename "$file")"
    if [ "$dry_run" -eq 1 ]; then
      echo "would install agent $name"
    else
      cp "$file" "$agents_dest/$name"
      echo "installed agent $name"
    fi
  done
fi
