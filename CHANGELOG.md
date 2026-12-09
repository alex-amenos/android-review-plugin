# Changelog

All notable changes to this project are listed here, newest first. The project follows [semantic versioning](https://semver.org). The version lives in `.claude-plugin/plugin.json`.

## 0.2.0

- Added OpenCode and Gemini CLI support: copies of the skills in `.opencode/skills/` and `.gemini/skills/`, kept in step with `skills/` by `scripts/sync-agent-skills.sh`.
- Added `scripts/install-skills.sh` to install or update the skills for OpenCode or Gemini CLI at user or project level.
- README now covers all three tools, project-level and user-level installs, updating, and detailed usage.
- Added `AGENTS.md` (with `CLAUDE.md` linking to it) and this changelog.

## 0.1.0

- First release: Claude plugin with three skills, `android-architecture-review`, `android-compose-ui-review`, and `android-perf-memory-review`.
