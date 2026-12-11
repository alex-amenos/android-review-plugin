# AGENTS.md

Instructions for AI coding agents (and humans) working in this repository. `CLAUDE.md` is a symlink to this file, so every tool reads the same rules.

## What this repo is

The project is called **droidlens**. Every skill and the agent start with `droidlens-`, so they are easy to find and don't clash with other Android skills. The GitHub repository is `alex-amenos/droidlens` (renamed from `android-review-plugin`).

Agent skills, and a reviewer agent, for reviewing Android pull requests: architecture, Jetpack Compose UI, performance/memory, and security. The skills use the open `SKILL.md` format and ship for Claude (as a plugin), OpenCode, and Gemini CLI. There is no application code and no build step; the product is Markdown and a few shell scripts.

Write the skills in your own words. Don't copy text from other review guides, products, or websites, and don't present this project as affiliated with or endorsed by anyone else.

## Layout

```
.claude-plugin/plugin.json      Claude plugin manifest. Holds the project version.
.claude-plugin/marketplace.json Lets the repo be added as a Claude marketplace.
skills/<name>/SKILL.md          Source of truth for every skill.
agents/<name>.md                Source of truth for the reviewer agent, in Claude's format.
.opencode/skills/, .opencode/agents/   Generated from skills/ and agents/ for OpenCode. Do not edit.
.gemini/skills/, .gemini/agents/       Generated from skills/ and agents/ for Gemini CLI. Do not edit.
scripts/sync-agent-skills.sh    Regenerates the four folders above.
scripts/install-skills.sh       Installs or updates the skills and the agent for OpenCode, Gemini CLI, or Claude without the plugin.
assets/droidlens.svg            Project icon, used by the README.
evals/                          Test project with planted issues (fixtures/), expected findings, and run results.
CHANGELOG.md                    Release notes, newest first.
```

## Rules for changing skills

1. **Edit only `skills/` and `agents/`.** Then run `./scripts/sync-agent-skills.sh` and commit the regenerated copies in the same commit. Check for drift with:
   ```bash
   ./scripts/sync-agent-skills.sh && git diff --exit-code
   ```
2. **Frontmatter:** every `SKILL.md` needs `name` and `description`.
   - `name` must equal its folder name, match `^[a-z0-9]+(-[a-z0-9]+)*$`, and start with `droidlens-`.
   - `description` is 1 to 1024 characters and says when to use the skill, because the agent picks skills by it.
3. **Keep the skills tool-neutral.** Write instructions that work in any agent. Don't depend on Claude-only tools, slash commands, or MCP servers.
4. **Voice and behavior.** Skills are written for the agent, in the imperative. They must stay plainspoken, label each finding **Blocking**, **Important**, or **Suggestion**, limit noise, review against the team's own conventions, and only comment. They never push code, open PRs, or approve merges.
5. **Re-run the evals** after changing a skill: follow `evals/README.md`, compare with `evals/expected.md`, and save a new `evals/results/<version>.md`. Say in it whether the run was blind. Keep only the latest report: delete the older ones in `evals/results/` (they stay in Git history), and update the example and the link in the README's "What you get back" section from the new report. Update `expected.md` if you change the fixture.
6. **The agent** (`agents/droidlens-reviewer.md`) is the one place that uses tool-specific file formats. Edit only the Claude-format source: the sync script generates the OpenCode and Gemini CLI versions from its description and body, so keep the body free of tool-specific syntax and of `---` lines. Check the frontmatter formats against each tool's current docs before changing the script. The agent must stay read-only, never approve a merge, and defer to the `droidlens-pr-review` skill for the review itself. Its display color is `color:` in the source file (Claude, a named color) and the `opencode_color` constant in the sync script (OpenCode, hex); keep both on Android green. Gemini CLI has no color field.
7. **A new skill** needs its own folder under `skills/`, a row in the README skills table, an entry in `CHANGELOG.md`, and a sync run.

## Versioning

The project uses semantic versioning. The single source of truth is `version` in `.claude-plugin/plugin.json`. Do not add a version to `marketplace.json` or elsewhere, so the two can't disagree.

Claude users only receive updates when that version changes, so bump it whenever a skill or the plugin manifest changes:

- **Patch** (0.2.0 to 0.2.1): wording fixes and clarifications that don't change what a skill checks.
- **Minor** (0.2.0 to 0.3.0): a new skill or agent, new checks, or new supported tools or scripts.
- **Major** (0.x to 1.0.0): renamed or removed skills, or changed output formats people may rely on.

Each bump also needs a `CHANGELOG.md` entry dated in the release, under the new version. Docs-only changes (README, this file) don't need a bump. Changing the agent's behavior does.

**Tags.** Every released version gets a Git tag named `version/<version>`, where `<version>` is the value in `.claude-plugin/plugin.json` (for example `version/0.4.0`). Tag the commit on `main` that first contains that version, which is normally the merge commit of the PR that bumped it. After the release PR merges:

```bash
git fetch origin main
git tag -a version/X.Y.Z <merge-commit> -m "Release X.Y.Z"
git push origin version/X.Y.Z
```

Don't move or delete a published tag. If a release is wrong, bump the version and tag the fix.

## Documentation

- Keep the README accurate for all three tools. If you change an install path, a script option, or a skill's behavior, update the README in the same change.
- The README starts with a Contents list. If you add, rename, or remove a heading in the README, update that list in the same change, so its links still work.
- Don't claim something works unless it was run. Say what was tested and what wasn't, in PR descriptions and in the README.

## Scripts

- Shell scripts use `#!/usr/bin/env bash` with `set -euo pipefail`.
- Test script changes in temporary folders, not in your real home directory or projects: use a temp `HOME` and `--project-dir` pointing at a temp folder.

## Git and PRs

- Work on a branch and open a pull request to `main`. Don't push directly to `main`.
- Write commit messages that say what changed and why. One topic per PR.
- Never commit secrets, tokens, or personal data.
