<p align="center">
  <img src="assets/droidlens.svg" width="128" height="128" alt="droidlens logo: a magnifying lens with code brackets and a check mark">
</p>

<h1 align="center">droidlens</h1>

Agent skills for reviewing Android pull requests: architecture, Jetpack Compose UI, performance and memory, and security. The five skills use the open `SKILL.md` format, so they work with Claude, OpenCode, Gemini CLI, and other tools that read it. A ready-made reviewer agent runs them all and returns one ranked review.

The skills review a pull request the way a plainspoken senior Android engineer would. They learn the team's own architecture instead of applying a generic style guide, label every finding **blocking**, **important**, or **suggestion**, and keep noise low. They only comment: nothing here pushes code or approves a PR.

## Contents

- [Quick start](#quick-start)
- [What's inside](#whats-inside)
- [How a review works](#how-a-review-works)
- [Install and update](#install-and-update)
  - [Claude](#claude)
  - [OpenCode](#opencode)
  - [Gemini CLI](#gemini-cli)
  - [Other tools](#other-tools)
  - [Install script reference](#install-script-reference)
  - [Upgrading from 0.x (renamed in 1.0.0)](#upgrading-from-0x-renamed-in-100)
- [Using it](#using-it)
- [Contributing](#contributing)

## Quick start

**Claude.** Add this repository as a plugin marketplace, then install the plugin:

```
/plugin marketplace add alex-amenos/droidlens
/plugin install droidlens@droidlens
```

**OpenCode or Gemini CLI.** Clone the repo and run the install script:

```bash
git clone https://github.com/alex-amenos/droidlens
cd droidlens
./scripts/install-skills.sh --tool opencode --scope user        # or: --tool gemini
```

Then open your Android project in your agent and ask: "Review this PR." For project-level installs, other install methods, and updates, see [Install and update](#install-and-update).

## What's inside

### Skills

| Skill | What it checks |
| --- | --- |
| `droidlens-pr-review` | Runs the four reviews below on a PR, branch, or module and returns one combined, ranked review: duplicates merged, at most about 15 findings, a test check, counts and a merge verdict. Start here. |
| `droidlens-architecture` | Layer boundaries, `api` vs `impl` module dependencies, UDF state and events, visibility, single source of truth, one-off events, process death. Builds an architecture profile from AGENTS.md and the Gradle module graph first. |
| `droidlens-compose-ui` | Compose stability, state hoisting, `remember` keys, lazy lists, lifecycle-aware flow collection, accessibility, theming. Also covers View-based code during migrations. |
| `droidlens-perf-memory` | Main-thread work, hot-path allocations, leaks, coroutine cancellation and cleanup, shared mutable state, Macrobenchmark and LeakCanary evidence. |
| `droidlens-security` | Hardcoded secrets, plaintext token storage, cleartext or unverified TLS, exported components, intent and deep link handling, WebView settings, SQL injection, release build flags. A code read, not a security audit. |

### Agent

`droidlens-reviewer` is a ready-made reviewer that uses the skills above. A skill is a set of instructions your agent loads when it fits; the agent is a separate reviewer you hand a pull request to. It reviews in its own context and returns one combined review, so a long review doesn't fill up your main conversation. It follows the steps in [How a review works](#how-a-review-works), and given an earlier review it looks only at what changed.

| Tool | Source file in this repo | Name you use |
| --- | --- | --- |
| Claude (plugin) | `agents/droidlens-reviewer.md` | `droidlens:droidlens-reviewer` |
| Claude (no plugin) | `agents/droidlens-reviewer.md` | `droidlens-reviewer` |
| OpenCode | `.opencode/agents/droidlens-reviewer.md` | `droidlens-reviewer` |
| Gemini CLI | `.gemini/agents/droidlens-reviewer.md` | `droidlens-reviewer` |

The agent works best with the skills installed next to it: the plugin and the install script install both. To spot it quickly it has a display color, Android green (`green` in Claude, `#3DDC84` in OpenCode; Gemini CLI has no color setting). Whether Claude shows the color for agents that come from a plugin hasn't been confirmed in a real session.

## How a review works

Every review follows the same steps, whether you run one skill or the agent. Each specialist skill does steps 1 to 3 for its own area. `droidlens-pr-review` and the agent add steps 4 and 5.

1. **Scope.** The reviewer works out what it is reviewing (a PR, a branch, a diff, a module, or the whole project) and says so at the top. With a diff it reports only problems the change introduces; older ones go in a short "Pre-existing" note.
2. **Learn the team's rules.** It reads `AGENTS.md`, the README, architecture docs, and whatever the repo already enforces (lint rules, design-system modules, the Gradle module graph, and for security the manifest and build types), and follows those instead of a generic style guide. The architecture and security reviews state the profile they inferred, so you can correct it.
3. **Check and verify.** It applies its checklist, then opens the code before reporting anything: a search hit is only a pointer. Each finding gets a severity (Blocking, Important, or Suggestion) and a confidence: **Confirmed** if the whole problem is visible in code it read, **Likely** if it depends on something it couldn't see.
4. **Merge.** It picks the specialist reviews that apply to the changed files, runs them, merges duplicates, and ranks by severity, then confidence, then impact. It keeps at most about 15 findings. Blocking findings are never dropped, and anything cut is listed under "Not shown".
5. **Check the tests and summarize.** It looks at whether new or changed logic has tests written the way the team writes them, names the pre-merge checks your docs ask for and says whether it ran them, and opens the review with the counts and whether anything should block merge. It never approves.

| You run | What happens |
| --- | --- |
| A specialist skill, such as `droidlens-security` | Steps 1 to 3 for that area only, with its own list of findings. |
| `droidlens-pr-review` | All five steps. It chooses the specialists from the changed files and says which it skipped. |
| `droidlens-reviewer` (the agent) | The same as `droidlens-pr-review`, in its own context, and read-only. |

### What you get back

Each review opens with a verdict and the counts, so you know at once whether anything should block merge. Findings follow, numbered in one sequence and grouped by severity, most important first. Every finding has a bold title, a short location, a confidence, a sentence or two on why it matters, and a fix.

This is a shortened excerpt of the latest run on the test project in `evals/` (version 2.0.0, run by the reviewer agent), where `...` marks parts left out:

> ## Android review: whole project `sample-android-app` (no diff or git history, so I read every file and treated all of it as in scope)
>
> **Verdict:** Fix the 8 blocking items before merge.
> 8 blocking · 7 important · 0 suggestions. Reviews run: architecture, compose-ui, perf-memory, security. Skipped: none.
>
> ...
>
> ### Blocking
> 6. **`:feature:profile` depends on `:core:data-impl`** · `feature/profile/build.gradle.kts:5` · Confirmed
>    Only `:app` may depend on `-impl` modules. This couples the feature to the implementation and bypasses the `data-api` contract. Nothing in the profile sources imports it.
>    **Fix:** Remove the line. `:feature:settings` already shows the right setup.
>
> ...
>
> ### Important
> 13. **Flow collected with `collectAsState` instead of the lifecycle-aware version** · `ProfileScreen.kt:18` · Confirmed
>     The screen keeps collecting while the app is in the background. `SettingsScreen.kt:13` uses `collectAsStateWithLifecycle`.
>     **Fix:** Use `val user by viewModel.state.collectAsStateWithLifecycle()`.
>
> ...

The full run, with scoring, is in [`evals/results/2.0.0.md`](evals/results/2.0.0.md). That folder keeps only the latest report.

| Severity | Meaning |
| --- | --- |
| **Blocking** | Breaks a team rule or causes a costly problem: a definite leak, main-thread I/O, a layering violation that is hard to undo. |
| **Important** | Likely to cause pain soon. Fix it or consciously defer it. |
| **Suggestion** | An improvement. Fine to ignore. |

Repeats are grouped under one root cause, and anything a linter already catches is skipped.

### What it won't do

The skills and the agent only comment. They never push code, open PRs, or approve a merge: that stays with your team and your branch protection rules. They also don't replace linters, tests, or a human reviewer's judgment on product decisions.

## Install and update

Every tool can use the skills at two levels:

- **Project level:** only in one repository. Commit the skills to the repo and the whole team gets them.
- **User level:** in every project on your machine. Nothing is committed, so it only affects you.

| Tool | Project level | User level |
| --- | --- | --- |
| Claude (plugin) | `claude plugin install droidlens@droidlens --scope project` | `claude plugin install droidlens@droidlens` (default) |
| Claude (no plugin) | `.claude/skills/` and `.claude/agents/` | `~/.claude/skills/` and `~/.claude/agents/` |
| OpenCode | `.opencode/skills/` and `.opencode/agents/` | `~/.config/opencode/skills/` and `agents/` (under `$XDG_CONFIG_HOME/opencode/` if that is set) |
| Gemini CLI | `.gemini/skills/` and `.gemini/agents/` | `~/.gemini/skills/` and `~/.gemini/agents/` |

Claude has a third, local scope; see [Claude](#claude). Outside the plugin, "installing" means copying the skill folders and the agent file into the folders above. Clone this repo first, then use the [install script](#install-script-reference) or copy by hand as shown for each tool:

```bash
git clone https://github.com/alex-amenos/droidlens
```

**Updating.** [CHANGELOG.md](CHANGELOG.md) lists what changed in each version, and each release is a Git tag named `version/<version>`. Claude can refresh its marketplace and update the plugin for you. OpenCode and Gemini CLI can't: nothing tells you a new version exists, so check the changelog now and then and update by hand. Update at the same level you installed with.

### Claude

**Install.** Add this repository as a plugin marketplace once, then install the plugin at the scope you want:

```
/plugin marketplace add alex-amenos/droidlens
/plugin install droidlens@droidlens
```

In a session, the install command opens the plugin's details and asks you to choose a scope:

- **Install for you (user scope):** every project on this machine. Recorded in `~/.claude/settings.json`.
- **Install for all collaborators on this repository (project scope):** recorded in `.claude/settings.json`, which you commit.
- **Install for you, in this repo only (local scope):** recorded in `.claude/settings.local.json`.

From a shell you can pick the scope with a flag. User scope is the default:

```bash
claude plugin marketplace add alex-amenos/droidlens
claude plugin install droidlens@droidlens --scope project
```

Committing a project-scope install enables the plugin for your teammates but doesn't download it to their machines. Each collaborator runs the `claude plugin install ... --scope project` command once per clone.

The plugin includes the skills and the agent. In Claude the agent is named `droidlens:droidlens-reviewer`. You can also download the packaged `.plugin` file and add it from the plugin settings in the Claude desktop app.

**Without the plugin.** Run `./scripts/install-skills.sh --tool claude --scope user` (or `--scope project --project-dir ...`) from your clone. Without the plugin, the names have no `droidlens:` prefix (the agent is `droidlens-reviewer`), and `claude plugin update` doesn't update them: pull your clone and run the script again. Don't use both the plugin and the script for the same scope, or you will get two copies of each skill.

**Update.** Refresh the marketplace listing, then update the plugin:

```bash
claude plugin marketplace update droidlens
claude plugin update droidlens@droidlens
```

`claude plugin update` finds where the plugin is installed by itself. If you installed it in more than one scope, choose one with `--scope user`, `--scope project`, or `--scope local`. For `project` and `local`, run the command from your project folder.

The update only takes effect after a restart: start a new session, or run `/reload-plugins` in an open one. You can also open `/plugin`, go to the **Installed** tab, select the plugin and choose **Update now**.

Auto-update is off by default for marketplaces that aren't Anthropic's. To turn it on, run `/plugin`, open the **Marketplaces** tab, select this marketplace and turn auto-update on. Updates are picked up when the plugin's `version` in `.claude-plugin/plugin.json` changes; if you maintain a fork, bump it with every change to a skill.

**Check the version.** `claude plugin list` shows the installed version and scope. Compare it with the newest `version/...` tag in the repository and the top entry of [CHANGELOG.md](CHANGELOG.md).

### OpenCode

[OpenCode](https://opencode.ai) reads the same `SKILL.md` format, so the skills work there unchanged.

**Install, project level.** Copy the skills into your Android project and commit them:

```bash
mkdir -p your-android-project/.opencode/skills
cp -R droidlens/skills/* your-android-project/.opencode/skills/
```

**Install, user level.** Copy them to your global config so every project gets them:

```bash
mkdir -p ~/.config/opencode/skills
cp -R droidlens/skills/* ~/.config/opencode/skills/
```

OpenCode also reads `.claude/skills/` and `.agents/skills/` (and the `~/` equivalents), so a project that already uses one of those can put the skills there.

The agent is a single file. Copy `.opencode/agents/droidlens-reviewer.md` from this repo to `.opencode/agents/` in your project (project level) or to `~/.config/opencode/agents/` (user level). The install script does this for you. Opening this repo itself in OpenCode picks up its own `.opencode/skills/` copy.

**Update.** Pull the latest changes in your clone, then run the install script again with the same options you used before. It replaces the installed copies of these skills and of the agent, and leaves any other skills and agents alone:

```bash
cd droidlens
git pull
git fetch --tags
git describe --tags          # the version of your clone, for example version/1.1.0

# user level (installs into ~/.config/opencode/)
./scripts/install-skills.sh --tool opencode --scope user

# project level (installs into .opencode/ of that project)
./scripts/install-skills.sh --tool opencode --scope project --project-dir ~/path/to/your-android-project
```

Add `--dry-run` to see what would be copied without changing anything. Then quit OpenCode and start it again, so it loads the new copies. If you installed at project level and share the project with a team, commit the changed files under `.opencode/`.

If you copied the folders by hand, copy them again over the old ones. Delete the old `droidlens-*` folders and the old agent file first, so files that were removed upstream don't linger.

**Check the version.** The installed files don't record a version, so compare them with your clone. Pull the clone, run `git describe --tags` to see its version, then run the check below from the clone. If it prints nothing, what you installed is identical to your clone. If it prints differences or "No such file", update as described above. This example is for user level; for project level, use the `.opencode/` folder of your project instead of `~/.config/opencode/`.

```bash
for s in .opencode/skills/*/; do
  diff -rq "$s" ~/.config/opencode/skills/$(basename "$s")
done
diff -q .opencode/agents/droidlens-reviewer.md ~/.config/opencode/agents/droidlens-reviewer.md
```

To see which skills OpenCode found, ask it which skills it can use.

### Gemini CLI

[Gemini CLI](https://geminicli.com) also reads the `SKILL.md` format.

**Install, project level (workspace skills).** Copy the skills into your Android project and commit them:

```bash
mkdir -p your-android-project/.gemini/skills
cp -R droidlens/skills/* your-android-project/.gemini/skills/
```

**Install, user level.** Copy them to your home folder, or symlink the whole folder with Gemini CLI's link command:

```bash
mkdir -p ~/.gemini/skills
cp -R droidlens/skills/* ~/.gemini/skills/

# or, to keep them linked to your clone:
gemini skills link droidlens/skills
```

Gemini CLI also reads the `.agents/skills/` alias.

The agent is a single file. Copy `.gemini/agents/droidlens-reviewer.md` from this repo to `.gemini/agents/` in your project (project level) or to `~/.gemini/agents/` (user level). The install script does this for you. Run `/skills` in a session (or `gemini skills list` in a terminal) to check the skills were found. If they don't show up, check your Gemini CLI version's docs: agent skills have been described as an experimental feature that must be enabled in settings. Running `gemini` inside this repo picks up its own `.gemini/skills/` copy.

**Update.** The same script updates Gemini CLI. Pull the latest changes, then run it with `--tool gemini`:

```bash
cd droidlens
git pull
git fetch --tags
git describe --tags          # the version of your clone, for example version/1.1.0

# user level (installs into ~/.gemini/)
./scripts/install-skills.sh --tool gemini --scope user

# project level (installs into .gemini/ of that project)
./scripts/install-skills.sh --tool gemini --scope project --project-dir ~/path/to/your-android-project
```

Add `--dry-run` to preview. Then start a new Gemini CLI session and run `/skills` (or `gemini skills list` in a terminal) to confirm the skills are found.

If you linked the skills with `gemini skills link`, a `git pull` in your clone updates the skills, because the link points at your copy. The link covers only the skills, not the agent: copy the agent file again with `cp .gemini/agents/droidlens-reviewer.md ~/.gemini/agents/`. If you copied the folders by hand, copy them again, deleting the old `droidlens-*` folders and the old agent file first.

**Check the version.** Use the same comparison as for OpenCode, with `.gemini/` in the clone and `~/.gemini/` instead of `~/.config/opencode/` (or the `.gemini/` folder of your project, for project level).

### Other tools

Any tool that reads `SKILL.md` folders can use the contents of `skills/` directly. Copy the folders to wherever that tool looks for project or user skills.

### Install script reference

`scripts/install-skills.sh` installs or updates the skills and the `droidlens-reviewer` agent into the folders in the table at the top of this section, for the tool and scope you choose:

```bash
./scripts/install-skills.sh --tool <opencode|gemini|claude> --scope <user|project> [--project-dir DIR] [--no-agent | --agent-only] [--dry-run]
```

For example:

```bash
./scripts/install-skills.sh --tool opencode --scope user
./scripts/install-skills.sh --tool opencode --scope project --project-dir ../your-android-project
./scripts/install-skills.sh --tool claude --scope user --agent-only
```

| Option | What it does |
| --- | --- |
| `--tool` | Which tool to install for. Use `claude` only if you don't use the plugin. |
| `--scope` | `user`: every project on this machine. `project`: one repository. |
| `--project-dir DIR` | The project to install into. Only used with `--scope project`; the current folder if you leave it out. |
| `--no-agent` | Install only the skills. |
| `--agent-only` | Install only the agent. It runs the `droidlens-pr-review` skill, so have the skills installed too, from the plugin or the script. Can't be combined with `--no-agent`. |
| `--dry-run` | Show what would be copied without changing anything. |

`--help` prints the same list. The script replaces these skills and this agent by name and leaves any other skills and agents in the folders alone. It doesn't remove copies under old names; see [Upgrading from 0.x](#upgrading-from-0x-renamed-in-100).

### Upgrading from 0.x (renamed in 1.0.0)

<details>
<summary>Show the steps</summary>

Version 1.0.0 renamed the plugin, the skills, and the agent. The checks and the output format did not change. The old names stop working until you switch:

| Before (0.x) | Now (1.0.0) |
| --- | --- |
| plugin `android-review-plugin` | `droidlens` |
| `android-pr-review` | `droidlens-pr-review` |
| `android-architecture-review` | `droidlens-architecture` |
| `android-compose-ui-review` | `droidlens-compose-ui` |
| `android-perf-memory-review` | `droidlens-perf-memory` |
| `android-security-review` (added in 0.5.0) | `droidlens-security` |
| agent `android-pr-reviewer` | `droidlens-reviewer` |

**Claude:** remove the old plugin and marketplace, then add them again under the new name:

```bash
claude plugin uninstall android-review-plugin@android-review-plugin
claude plugin marketplace remove android-review-plugin
claude plugin marketplace add alex-amenos/droidlens
claude plugin install droidlens@droidlens
```

Add `--scope project` (or `--scope local`) to the uninstall and install commands if that is where you installed it.

**OpenCode and Gemini CLI:** delete the old folders (`android-pr-review`, `android-architecture-review`, `android-compose-ui-review`, `android-perf-memory-review`, and `android-security-review` if you have it) from your skills directory and the old `android-pr-reviewer.md` from your agents directory, then run the install script again. The script replaces files by name, so it does not remove the old ones.

The GitHub repository was also renamed, from `android-review-plugin` to `droidlens`. GitHub redirects the old address, so existing clones keep working; to point one at the new address, run `git remote set-url origin https://github.com/alex-amenos/droidlens`.

</details>

## Using it

### Running a review

Open your Android project in your agent and point it at the change you want reviewed: a branch, a diff, a PR, or specific files. Run the agent from the project root, because the skills read the code around the change too. They work best when the repo has an `AGENTS.md` (or similar docs) describing its architecture, because each skill builds a picture of the team's own rules before judging anything.

You don't have to name a skill. Each one has a description the agent matches against your request, so asking in plain words is enough.

| To review... | Ask something like | Skill used |
| --- | --- | --- |
| Layering and modules | "Review this PR for architecture issues." / "Does this change respect our module boundaries?" | `droidlens-architecture` |
| Compose or View UI | "Check the Compose changes in this branch." / "Any state hoisting or recomposition problems here?" | `droidlens-compose-ui` |
| Speed and leaks | "Look for leaks and main-thread work in this diff." / "Could this cause jank on scroll?" | `droidlens-perf-memory` |
| Security | "Check this diff for security problems." / "Is this deep link handled safely?" | `droidlens-security` |
| Everything | "Review this PR." / "Do a full Android review of this branch." | `droidlens-pr-review` (runs the four above and merges the results) |

To pick a skill explicitly:

- **Claude:** type `/` and choose it. Plugin skills are listed as `/<plugin>:<skill>`, so these appear as `/droidlens:droidlens-pr-review`, `/droidlens:droidlens-architecture` and so on.
- **OpenCode:** name the skill in your prompt, for example "use the droidlens-compose-ui skill on this diff". The agent loads skills with its `skill` tool.
- **Gemini CLI:** name the skill in your prompt. The agent asks your permission before it activates a skill. Run `/skills` to see what's available.

### Using the agent

Ask for it by name, or just ask for a review and let your tool pick it:

- **Claude:** "Use the droidlens-reviewer agent on this PR." Claude may also delegate to it on its own when you ask for an Android review.
- **OpenCode:** name `droidlens-reviewer` in your prompt. It is set up as a subagent that can't edit files.
- **Gemini CLI:** start your prompt with `@droidlens-reviewer`, for example `@droidlens-reviewer review the changes in this branch`.

For a re-review, give it the earlier review and tell it which findings you are ignoring on purpose. It reviews only what changed since then and skips findings that were fixed, answered, or muted.

The agent is read-only by design, but how strictly that is enforced depends on the tool. OpenCode denies file edits. Gemini CLI is limited to reading, searching, and running shell commands. In Claude the agent keeps the shell so it can run `git diff`, and a shell can write files, so that limit is the agent's instructions rather than the tool's.

### Tips

- **Give it a diff.** For a PR or branch the skills review the changed lines and the code they affect, and report only problems the change introduces. Anything that was already there appears in a short "Pre-existing" note. Without a diff they review the path or project you point at.
- **Review the right size.** A single PR or branch gives better results than "review the whole app".
- **Re-review after fixes.** After you push fixes, ask for a re-review. The skills look only at the new changes and don't repeat findings you already resolved or dismissed.
- **Give evidence for performance questions.** If your CI produces Macrobenchmark results or LeakCanary traces, share them. `droidlens-perf-memory` uses them to back its findings. Without them it reasons from the code and says so.
- **Correct the inferred profile.** The architecture skill states the rules it inferred at the top. If one is wrong, say so and ask for a re-run.

## Contributing

Read [AGENTS.md](AGENTS.md) first: it has the rules for editing skills, the layout of the repository, and the pull request conventions.

In short: edit only `skills/` and `agents/`, re-run the checks in [`evals/`](evals/README.md), run `scripts/sync-agent-skills.sh` and commit the regenerated copies with your change, and if a skill changes, bump `version` in `.claude-plugin/plugin.json` and add an entry to [CHANGELOG.md](CHANGELOG.md) so Claude users receive the update.

The project uses [semantic versioning](https://semver.org). The current version is in `.claude-plugin/plugin.json`, and what changed in each version is in [CHANGELOG.md](CHANGELOG.md).
