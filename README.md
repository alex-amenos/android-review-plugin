# android-review-plugin

Agent skills for reviewing Android pull requests: architecture, Jetpack Compose UI, performance and memory, and security. The five skills use the open `SKILL.md` format, so they work with Claude, OpenCode, Gemini CLI, and other tools that read it.

The skills review a pull request the way a plainspoken senior Android engineer would. They learn the team's own architecture instead of applying a generic style guide, label every finding as **blocking**, **important**, or **suggestion**, and keep noise low. They only comment: humans own the merge, and nothing here pushes code or approves a PR.

## Skills

| Skill | What it checks |
| --- | --- |
| `android-pr-review` | Runs the four reviews below on a PR, branch, or module and returns one combined, ranked review: duplicates merged, at most about 15 findings, a test check, counts and a merge verdict. Start here. |
| `android-architecture-review` | Layer boundaries, `api` vs `impl` module dependencies, UDF state and events, visibility, single source of truth, one-off events, process death. Builds an architecture profile from AGENTS.md and the Gradle module graph first. |
| `android-compose-ui-review` | Compose stability, state hoisting, `remember` keys, lazy lists, lifecycle-aware flow collection, accessibility, theming. Also covers View-based code during migrations. |
| `android-perf-memory-review` | Main-thread work, hot-path allocations, leaks, coroutine cancellation and cleanup, shared mutable state, Macrobenchmark and LeakCanary evidence. |
| `android-security-review` | Hardcoded secrets, plaintext token storage, cleartext or unverified TLS, exported components, intent and deep link handling, WebView settings, SQL injection, release build flags. A code read, not a security audit. |

## Agent

`android-pr-reviewer` is a ready-made reviewer agent that uses the skills above. Where a skill is a set of instructions your agent loads when it fits, the agent is a separate reviewer you hand a pull request to. It reviews in its own context and returns one combined review, so a long review doesn't fill up your main conversation.

It reviews the way [droidfast.dev](https://droidfast.dev/) describes its own approach, as an independent interpretation:

- **One review, not five.** It covers architecture, Compose UI, performance, memory, and security, and merges them into a single ranked list.
- **The team's rules first.** It learns your architecture from `AGENTS.md`, your docs, and the Gradle module graph before judging anything.
- **Ranked and quiet.** Findings are labeled Blocking, Important, or Suggestion, and noise is cut.
- **Incremental re-reviews.** Given an earlier review, it looks only at what changed and skips findings that were fixed, answered, or muted.
- **Humans own the merge.** It never approves, pushes code, or opens pull requests.

| Tool | Where the agent lives | Name |
| --- | --- | --- |
| Claude (plugin) | `agents/android-pr-reviewer.md` | `android-review-plugin:android-pr-reviewer` |
| OpenCode | `.opencode/agents/android-pr-reviewer.md` | `android-pr-reviewer` |
| Gemini CLI | `.gemini/agents/android-pr-reviewer.md` | `android-pr-reviewer` |

The agent works best with the skills installed next to it. Installing the plugin gives you both in Claude, and the install script below installs both for OpenCode and Gemini CLI.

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

You can copy the folders by hand, as shown in each section below, or let the install script do it. The script installs the skills and the `android-pr-reviewer` agent:

```bash
cd android-review-plugin
./scripts/install-skills.sh --tool opencode --scope user        # or: --tool gemini
./scripts/install-skills.sh --tool opencode --scope project --project-dir ../your-android-project
```

Add `--no-agent` to install only the skills, `--dry-run` to see what it would copy, and `--help` for all options.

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

The plugin includes the skills and the agent. In Claude the agent is named `android-review-plugin:android-pr-reviewer`. To use the agent without the plugin, copy `agents/android-pr-reviewer.md` into your project's `.claude/agents/` (project level) or `~/.claude/agents/` (user level), and install the skills too.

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

OpenCode also reads `.claude/skills/` and `.agents/skills/` (and the `~/` equivalents), so a project that already uses one of those can put the skills there.

The agent is a single file. Copy `.opencode/agents/android-pr-reviewer.md` from this repo to `.opencode/agents/` in your project (project level) or to `~/.config/opencode/agents/` (user level). The install script does this for you. Opening this repo itself in OpenCode picks up its own `.opencode/skills/` copy.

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

Gemini CLI also reads the `.agents/skills/` alias.

The agent is a single file. Copy `.gemini/agents/android-pr-reviewer.md` from this repo to `.gemini/agents/` in your project (project level) or to `~/.gemini/agents/` (user level). The install script does this for you. Run `/skills` in a session (or `gemini skills list` in a terminal) to check the skills were found. If they don't show up, check your Gemini CLI version's docs: agent skills have been described as an experimental feature that must be enabled in settings. Running `gemini` inside this repo picks up its own `.gemini/skills/` copy.

### Other tools

Any tool that reads `SKILL.md` folders can use the contents of `skills/` directly. Copy the folders to wherever that tool looks for project or user skills.

## Updating

Skills change over time, so update them from time to time. How depends on how you installed them.

### Claude

Refresh the marketplace listing, then update the plugin:

```bash
claude plugin marketplace update android-review-plugin
claude plugin update android-review-plugin@android-review-plugin
```

Then run `/reload-plugins` in an open session, or start a new one. You can also open `/plugin`, go to the **Installed** tab, select the plugin and choose **Update now**.

Auto-update is off by default for marketplaces that aren't Anthropic's. To turn it on, run `/plugin`, open the **Marketplaces** tab, select this marketplace and turn auto-update on.

Updates are picked up when the plugin's `version` in `.claude-plugin/plugin.json` changes. If you are maintaining a fork, bump it with every change to a skill.

### OpenCode and Gemini CLI

Pull the latest changes in your clone, then run the install script again with the same options you used before. It replaces the installed copies of these skills and of the agent, and leaves any other skills and agents alone:

```bash
cd android-review-plugin
git pull
./scripts/install-skills.sh --tool opencode --scope user
```

If you linked the skills with `gemini skills link`, a `git pull` in your clone is enough, because the link points at your copy.

If you copied the folders by hand, copy them again over the old ones. Delete the old folders first, so files that were removed upstream don't linger.

### Checking what you have

- **Claude:** `claude plugin list` shows the installed version and scope.
- **OpenCode:** the skills appear in the agent's list of available skills; ask it which skills it can use.
- **Gemini CLI:** run `/skills`, or `gemini skills list` in a terminal.

## Usage

### What you need

Open your Android project in your agent and point it at the change you want reviewed: a branch, a diff, a PR, or specific files. The skills read the code around the change too, so run the agent from the project root. They work best when the repo has an `AGENTS.md` (or similar docs) describing its architecture, because each skill builds a picture of the team's own rules before judging anything.

### Running a review

You don't have to name a skill. Each one has a description the agent matches against your request, so asking in plain words is enough.

| To review... | Ask something like | Skill used |
| --- | --- | --- |
| Layering and modules | "Review this PR for architecture issues." / "Does this change respect our module boundaries?" | `android-architecture-review` |
| Compose or View UI | "Check the Compose changes in this branch." / "Any state hoisting or recomposition problems here?" | `android-compose-ui-review` |
| Speed and leaks | "Look for leaks and main-thread work in this diff." / "Could this cause jank on scroll?" | `android-perf-memory-review` |
| Security | "Check this diff for security problems." / "Is this deep link handled safely?" | `android-security-review` |
| Everything | "Review this PR." / "Do a full Android review of this branch." | `android-pr-review` (runs the four above and merges the results) |

To pick a skill explicitly:

- **Claude:** type `/` and choose it. Plugin skills are listed as `/<plugin>:<skill>`, so these appear as `/android-review-plugin:android-pr-review`, `/android-review-plugin:android-architecture-review` and so on.
- **OpenCode:** name the skill in your prompt, for example "use the android-compose-ui-review skill on this diff". The agent loads skills with its `skill` tool.
- **Gemini CLI:** name the skill in your prompt. The agent asks your permission before it activates a skill. Run `/skills` to see what's available.

### Using the agent

Ask for it by name, or just ask for a review and let your tool pick it:

- **Claude:** "Use the android-pr-reviewer agent on this PR." Claude may also delegate to it on its own when you ask for an Android review.
- **OpenCode:** name `android-pr-reviewer` in your prompt. It is set up as a subagent that can't edit files.
- **Gemini CLI:** start your prompt with `@android-pr-reviewer`, for example `@android-pr-reviewer review the changes in this branch`.

For a re-review, give it the earlier review and tell it which findings you are ignoring on purpose. It reviews only what changed since then.

The agent is read-only by design, but how strictly that is enforced depends on the tool. OpenCode denies file edits. Gemini CLI is limited to reading, searching, and running shell commands. In Claude the agent keeps the shell so it can run `git diff`, and a shell can write files, so that limit is the agent's instructions rather than the tool's.

### What you get back

Each review returns a short list of findings, most important first. Every finding has a severity, a confidence (**Confirmed** if the reviewer saw the problem in the code, **Likely** if it depends on code it couldn't see), a location, a concrete reason, and a suggested fix. This example comes from the test project in `evals/`:

```
Scope reviewed: whole project (no diff available)   Reviews run: architecture, compose-ui, perf-memory   Skipped: none

Blocking
- [Confirmed] feature/profile/build.gradle.kts:5 - Feature module depends on :core:data-impl
  Why it matters: the team rule is that features use :core:data-api only; depending on the implementation couples the feature to it and defeats the api/impl split.
  Fix: remove the data-impl dependency; the app module wires the implementation.

Important
- [Confirmed] feature/profile/.../ProfileScreen.kt:19 - remember without a key
  Why it matters: the sorted list isn't recomputed when `followers` changes, so the screen shows stale data.
  Fix: remember(followers) { ... }.

Summary: 1 blocking, 1 important, 0 suggestions. Blocking items should be fixed before merge.
```

The full run, with scoring, is in [`evals/results/0.3.0.md`](evals/results/0.3.0.md).

| Severity | Meaning |
| --- | --- |
| **Blocking** | Breaks a team rule or causes a costly problem: a definite leak, main-thread I/O, a layering violation that is hard to undo. |
| **Important** | Likely to cause pain soon. Fix it or consciously defer it. |
| **Suggestion** | An improvement. Fine to ignore. |

The skills cap themselves at about fifteen findings, group repeats under one root cause, and skip anything a linter already catches.

### Tips

- **Give it a diff.** For a PR or branch the skills review the changed lines and the code they affect, and report only problems the change introduces. Anything that was already there appears in a short "Pre-existing" note. Without a diff they review the path or project you point at.
- **Review the right size.** A single PR or branch gives better results than "review the whole app".
- **Re-reviews:** after you push fixes, ask for a re-review. The skills look only at the new changes and don't repeat findings you already resolved or dismissed. Tell the agent which findings you're ignoring on purpose.
- **Give evidence for performance questions.** If your CI produces Macrobenchmark results or LeakCanary traces, share them. `android-perf-memory-review` uses them to back its findings. Without them it reasons from the code and says so.
- **Correct the inferred profile.** The architecture skill states the rules it inferred at the top. If one is wrong, say so and ask for a re-run.

### What the skills won't do

They only comment. They never push code, open PRs, or approve a merge: that stays with your team and your branch protection rules. They also don't replace linters, tests, or a human reviewer's judgment on product decisions.

## Contributing

Read [AGENTS.md](AGENTS.md) first: it has the rules for editing skills, the layout, and the pull request conventions.

In short: edit only `skills/`, re-run the checks in [`evals/`](evals/README.md), run `scripts/sync-agent-skills.sh` and commit the regenerated copies with your change, and if a skill changes, bump `version` in `.claude-plugin/plugin.json` and add an entry to [CHANGELOG.md](CHANGELOG.md) so Claude users receive the update.

## Versioning

The project uses [semantic versioning](https://semver.org). The current version is in `.claude-plugin/plugin.json`, and what changed in each version is in [CHANGELOG.md](CHANGELOG.md).

## Notes

The review approach is inspired by the point of view of [droidfast.dev](https://droidfast.dev/), an AI code review product for Android pull requests. This project is an independent interpretation and is not affiliated with or endorsed by droidfast.dev.

## Structure

```
AGENTS.md            # instructions for agents and contributors
CLAUDE.md            # symlink to AGENTS.md
CHANGELOG.md         # release notes
.claude-plugin/
  plugin.json        # Claude plugin manifest and project version
  marketplace.json   # lets this repo be added as a Claude marketplace
agents/
  android-pr-reviewer.md   # the reviewer agent, in Claude's format
skills/
  android-pr-review/SKILL.md
  android-architecture-review/SKILL.md
  android-compose-ui-review/SKILL.md
  android-perf-memory-review/SKILL.md
.opencode/skills/    # copy of skills/ for OpenCode
.opencode/agents/    # agent generated from agents/ for OpenCode
.gemini/skills/      # copy of skills/ for Gemini CLI
.gemini/agents/      # agent generated from agents/ for Gemini CLI
evals/               # test project with planted issues, expected findings, results
scripts/
  install-skills.sh      # install or update the skills and agent for OpenCode or Gemini CLI
  sync-agent-skills.sh   # refresh the in-repo copies after editing skills/ or agents/
```
