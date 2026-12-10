#!/usr/bin/env bash
# Installs or updates the droidlens skills, and the droidlens-reviewer agent, for OpenCode, Gemini CLI, or Claude (without the plugin).
# The skills and the agent go to the folders of the chosen tool and scope:
#   opencode: user ~/.config/opencode/{skills,agents}   project <dir>/.opencode/{skills,agents}
#   gemini:   user ~/.gemini/{skills,agents}            project <dir>/.gemini/{skills,agents}
#   claude:   user ~/.claude/{skills,agents}            project <dir>/.claude/{skills,agents}
# Running it again replaces the installed copies, so it works as an updater too:
#   git pull && ./scripts/install-skills.sh --tool opencode --scope user
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: scripts/install-skills.sh --tool <opencode|gemini|claude> --scope <user|project> [--project-dir DIR] [--no-agent | --agent-only] [--dry-run]

  --tool         Which agent tool to install for. Use claude only if you don't use the plugin.
  --scope        user:    install for every project on this machine.
                 project: install into one repository (default: current directory).
  --project-dir  Project to install into. Only used with --scope project.
  --no-agent     Install only the skills, not the droidlens-reviewer agent.
  --agent-only   Install only the droidlens-reviewer agent, not the skills. The agent runs the
                 droidlens-pr-review skill, so install the skills too (or the plugin).
  --dry-run      Show what would be copied without changing anything.

Only the skills and the agent from this repository are replaced. Other skills
and agents in the destination folders are left alone.
USAGE
}

tool="" scope="" project_dir="$PWD" dry_run=0 with_agent=1 with_skills=1
while [ $# -gt 0 ]; do
  case "$1" in
    --tool) tool="${2:-}"; shift 2 ;;
    --scope) scope="${2:-}"; shift 2 ;;
    --project-dir) project_dir="${2:-}"; shift 2 ;;
    --no-agent) with_agent=0; shift ;;
    --agent-only) with_skills=0; shift ;;
    --dry-run) dry_run=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

[ -n "$tool" ] && [ -n "$scope" ] || { usage >&2; exit 1; }
project_dir="${project_dir%/}"
[ "$with_agent" -eq 1 ] || [ "$with_skills" -eq 1 ] || { echo "--no-agent and --agent-only can't be used together: nothing would be installed." >&2; exit 1; }

root="$(cd "$(dirname "$0")/.." && pwd)"

# base = the folder that holds both skills/ and agents/ for this tool and scope.
case "$tool:$scope" in
  opencode:user)    base="${XDG_CONFIG_HOME:-$HOME/.config}/opencode" ;;
  opencode:project) base="$project_dir/.opencode" ;;
  gemini:user)      base="$HOME/.gemini" ;;
  gemini:project)   base="$project_dir/.gemini" ;;
  claude:user)      base="$HOME/.claude" ;;
  claude:project)   base="$project_dir/.claude" ;;
  *) echo "Invalid --tool/--scope: $tool/$scope" >&2; usage >&2; exit 1 ;;
esac
dest="$base/skills"
agents_dest="$base/agents"

# Where the agent file for this tool comes from: Claude's format is the source in agents/;
# the OpenCode and Gemini CLI versions are generated copies.
if [ "$tool" = "claude" ]; then agent_src="$root/agents"; else agent_src="$root/.$tool/agents"; fi
[ "$scope" = "project" ] && [ ! -d "$project_dir" ] && { echo "Project directory not found: $project_dir" >&2; exit 1; }

if [ "$with_skills" -eq 1 ]; then
  echo "Installing into $dest"
  [ "$dry_run" -eq 1 ] || mkdir -p "$dest"
fi
for dir in "$root"/skills/*/; do
  [ "$with_skills" -eq 1 ] || break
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
  echo "Installing the agent into $agents_dest"
  [ "$dry_run" -eq 1 ] || mkdir -p "$agents_dest"
  for file in "$agent_src/"*.md; do
    name="$(basename "$file")"
    if [ "$dry_run" -eq 1 ]; then
      echo "would install agent $name"
    else
      cp "$file" "$agents_dest/$name"
      echo "installed agent $name"
    fi
  done
fi
