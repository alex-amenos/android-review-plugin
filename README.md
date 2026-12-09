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

Every tool can use the skills at two levels:

- **Project level:** only in one repository. Commit the skills to the repo and the whole team gets them.
- **User level:** in every project on your machine. Nothing is committed, so it only affects you.

| Level | Claude | OpenCode | Gemini CLI |
| --- | --- | --- | --- |
| Project | `claude plugin install ... --scope project` | `.opencode/skills/` | `.gemini/skills/` |
| User | `claude plugin install ...` (default) | `~/.config/opencode/skills/` | `~/.gemini/skills/` |

For OpenCode and Gemini CLI, "installing" means copying the skill folders into the right directory. Clone this repo first:

```bash
git clone https://github.com/alex-amenos/android-review-plugin
```

### Claude

Add this repository as a plugin marketplace once, then install the plugin at the scope you want.

```
/plugin marketplace add alex-amenos/android-review-plugin
/plugin install android-review-plugin@android-review-plugin
```

In a session, the install command opens the plugin's details and asks you to choose a scope:

- **Install for you (user scope):** every project on this machine. Recorded in `~/.claude/settings.json`.
- **Install for all collaborators on this repository (project scope):** recorded in `.claude/settings.json`, which you commit.
- **Install for you, in this repo only (local scope):** recorded in `.claude/settings.local.json`.

From a shell you can pick the scope with a flag. User scope is the default:

```bash
claude plugin marketplace add alex-amenos/android-review-plugin
claude plugin install android-review-plugin@android-review-plugin --scope project
```

Committing a project-scope install enables the plugin for your teammates but doesn't download it to their machines. Each collaborator runs the `claude plugin install ... --scope project` command once per clone.

You can also download the packaged `.plugin` file and add it from the plugin settings in the Claude desktop app.

### OpenCode

[OpenCode](https://opencode.ai) reads the same `SKILL.md` format, so the skills work there unchanged.

**Project level.** Copy the skills into your Android project and commit them:

```bash
mkdir -p your-android-project/.opencode/skills
cp -R android-review-plugin/skills/* your-android-project/.opencode/skills/
```

**User level.** Copy them to your global config so every project gets them:

```bash
mkdir -p ~/.config/opencode/skills
cp -R android-review-plugin/skills/* ~/.config/opencode/skills/
```

OpenCode also reads `.claude/skills/` and `.agents/skills/` (and the `~/` equivalents), so a project that already uses one of those can put the skills there. Opening this repo itself in OpenCode picks up its own `.opencode/skills/` copy.

### Gemini CLI

[Gemini CLI](https://geminicli.com) also reads the `SKILL.md` format.

**Project level (workspace skills).** Copy the skills into your Android project and commit them:

```bash
mkdir -p your-android-project/.gemini/skills
cp -R android-review-plugin/skills/* your-android-project/.gemini/skills/
```

**User level.** Copy them to your home folder, or symlink the whole folder with Gemini CLI's link command:

```bash
mkdir -p ~/.gemini/skills
cp -R android-review-plugin/skills/* ~/.gemini/skills/

# or, to keep them linked to your clone:
gemini skills link android-review-plugin/skills
```

Gemini CLI also reads the `.agents/skills/` alias. Run `/skills` in a session (or `gemini skills list` in a terminal) to check the skills were found. If they don't show up, check your Gemini CLI version's docs: agent skills have been described as an experimental feature that must be enabled in settings. Running `gemini` inside this repo picks up its own `.gemini/skills/` copy.

### Other tools

Any tool that reads `SKILL.md` folders can use the contents of `skills/` directly. Copy the folders to wherever that tool looks for project or user skills.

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
