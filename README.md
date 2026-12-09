# android-review-plugin

Agent skills for reviewing Android pull requests: architecture, Jetpack Compose UI, and performance and memory. They use the open `SKILL.md` format, so they work with Claude, OpenCode, Gemini CLI, and other tools that read it.

The skills review a pull request the way a plainspoken senior Android engineer would. They learn the team's own architecture instead of applying a generic style guide, label every finding as **blocking**, **important**, or **suggestion**, and keep noise low. They only comment: humans own the merge, and nothing here pushes code or approves a PR.

## Skills

| Skill | What it checks |
| --- | --- |
| `android-architecture-review` | Layer boundaries, `api` vs `impl` module dependencies, UDF state and events, visibility. Builds an architecture profile from AGENTS.md and the Gradle module graph first. |
| `android-compose-ui-review` | Compose stability, state hoisting, `remember` keys, lazy lists, lifecycle-aware flow collection, accessibility, theming. Also covers View-based code during migrations. |
| `android-perf-memory-review` | Main-thread work, hot-path allocations, leaks, coroutine and listener cleanup, Macrobenchmark and LeakCanary evidence. |

## Supported tools

| Tool | Where the skills live | Install |
| --- | --- | --- |
| Claude (plugin) | `skills/` | [Claude](#claude) |
| OpenCode | `.opencode/skills/` | [OpenCode](#opencode) |
| Gemini CLI | `.gemini/skills/` | [Gemini CLI](#gemini-cli) |

Any other tool that reads `SKILL.md` folders can use the contents of `skills/` directly: copy the folders to wherever that tool looks for skills.

## Install

### Claude

Add this repository as a plugin marketplace, then install the plugin:

```
/plugin marketplace add alex-amenos/android-review-plugin
/plugin install android-review-plugin@android-review-plugin
```

You can also download the packaged `.plugin` file and add it from the plugin settings in the Claude desktop app.

### OpenCode

[OpenCode](https://opencode.ai) reads the same `SKILL.md` format, so the skills work there unchanged. A copy lives in `.opencode/skills/`, so opening this repo in OpenCode picks them up.

To use them in your own Android project, copy the skill folders into it:

```bash
git clone https://github.com/alex-amenos/android-review-plugin
mkdir -p your-android-project/.opencode/skills
cp -R android-review-plugin/skills/* your-android-project/.opencode/skills/
```

To make them available in every project, copy them to `~/.config/opencode/skills/` instead. OpenCode also reads `.claude/skills/` and `.agents/skills/`, so a project that already uses one of those can use it.

### Gemini CLI

[Gemini CLI](https://geminicli.com) also reads the `SKILL.md` format. A copy lives in `.gemini/skills/`, so running `gemini` inside this repo picks the skills up as workspace skills.

To use them in your own Android project, copy the skill folders into it:

```bash
git clone https://github.com/alex-amenos/android-review-plugin
mkdir -p your-android-project/.gemini/skills
cp -R android-review-plugin/skills/* your-android-project/.gemini/skills/
```

To make them available in every project, copy them to `~/.gemini/skills/`, or run `gemini skills link android-review-plugin/skills` to symlink them there. Gemini CLI also reads the `.agents/skills/` alias.

Run `/skills` in a session (or `gemini skills list` in a terminal) to check they were found. If they don't show up, check your Gemini CLI version's docs: agent skills have been described as an experimental feature that must be enabled in settings.

## Usage

Ask your agent to review a diff or PR, for example:

- "Review this PR for architecture issues."
- "Check the Compose changes in this branch."
- "Look for leaks and main-thread work in this diff."

## Contributing

`skills/` is the source of truth. After editing a skill, run `scripts/sync-agent-skills.sh` to refresh the `.opencode/skills/` and `.gemini/skills/` copies, and commit them together.

## Notes

The review approach is inspired by the point of view of [droidfast.dev](https://droidfast.dev/), an AI code review product for Android pull requests. This project is an independent interpretation and is not affiliated with or endorsed by droidfast.dev.

## Structure

```
.claude-plugin/
  plugin.json        # Claude plugin manifest
  marketplace.json   # lets this repo be added as a Claude marketplace
skills/
  android-architecture-review/SKILL.md
  android-compose-ui-review/SKILL.md
  android-perf-memory-review/SKILL.md
.opencode/skills/    # copy of skills/ for OpenCode
.gemini/skills/      # copy of skills/ for Gemini CLI
scripts/
  sync-agent-skills.sh
```
