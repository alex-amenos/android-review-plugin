<p align="center">
  <img src="assets/droidlens.svg" width="128" height="128" alt="droidlens logo: a magnifying lens with code brackets and a check mark">
</p>

<h1 align="center">droidlens</h1>

Agent skills for reviewing Android pull requests: architecture, Jetpack Compose UI, performance and memory, and security. The five skills use the open `SKILL.md` format, so they work with Claude, OpenCode, Gemini CLI, and other tools that read it.

The skills review a pull request the way a plainspoken senior Android engineer would. The `droidlens-` prefix keeps them easy to find next to other Android skills. They learn the team's own architecture instead of applying a generic style guide, label every finding as **blocking**, **important**, or **suggestion**, and keep noise low. They only comment: humans own the merge, and nothing here pushes code or approves a PR.

## Contents

- [Skills](#skills)
- [Agent](#agent)
- [How a review works](#how-a-review-works)
- [Supported tools](#supported-tools)
- [Install](#install)
  - [Claude](#claude)
  - [OpenCode](#opencode)
  - [Gemini CLI](#gemini-cli)
  - [Other tools](#other-tools)
- [Updating](#updating)
  - [Claude](#claude-1)
  - [OpenCode](#opencode-1)
  - [Gemini CLI](#gemini-cli-1)
  - [Upgrading from 0.x (renamed in 1.0.0)](#upgrading-from-0x-renamed-in-100)
  - [Checking what you have](#checking-what-you-have)
- [Usage](#usage)
  - [What you need](#what-you-need)
  - [Running a review](#running-a-review)
  - [Using the agent](#using-the-agent)
  - [What you get back](#what-you-get-back)
  - [Tips](#tips)
  - [What the skills won't do](#what-the-skills-wont-do)
- [Contributing](#contributing)
- [Versioning](#versioning)
- [Structure](#structure)

## Skills

| Skill | What it checks |
| --- | --- |
| `droidlens-pr-review` | Runs the four reviews below on a PR, branch, or module and returns one combined, ranked review: duplicates merged, at most about 15 findings, a test check, counts and a merge verdict. Start here. |
| `droidlens-architecture` | Layer boundaries, `api` vs `impl` module dependencies, UDF state and events, visibility, single source of truth, one-off events, process death. Builds an architecture profile from AGENTS.md and the Gradle module graph first. |
| `droidlens-compose-ui` | Compose stability, state hoisting, `remember` keys, lazy lists, lifecycle-aware flow collection, accessibility, theming. Also covers View-based code during migrations. |
| `droidlens-perf-memory` | Main-thread work, hot-path allocations, leaks, coroutine cancellation and cleanup, shared mutable state, Macrobenchmark and LeakCanary evidence. |
| `droidlens-security` | Hardcoded secrets, plaintext token storage, cleartext or unverified TLS, exported components, intent and deep link handling, WebView settings, SQL injection, release build flags. A code read, not a security audit. |

## Agent

`droidlens-reviewer` is a ready-made reviewer agent that uses the skills above. Where a skill is a set of instructions your agent loads when it fits, the agent is a separate reviewer you hand a pull request to. It reviews in its own context and returns one combined review, so a long review doesn't fill up your main conversation.

It follows the steps in [How a review works](#how-a-review-works) and keeps these habits:

- **One review, not five.** It covers architecture, Compose UI, performance, memory, and security, and merges them into a single ranked list.
- **The team's rules first.** It learns your architecture from `AGENTS.md`, your docs, and the Gradle module graph before judging anything.
- **Ranked and quiet.** Findings are labeled Blocking, Important, or Suggestion, and noise is cut.
- **Incremental re-reviews.** Given an earlier review, it looks only at what changed and skips findings that were fixed, answered, or muted.
- **Humans own the merge.** It never approves, pushes code, or opens pull requests.

| Tool | Where the agent lives | Name |
| --- | --- | --- |
| Claude (plugin) | `agents/droidlens-reviewer.md` | `droidlens:droidlens-reviewer` |
| OpenCode | `.opencode/agents/droidlens-reviewer.md` | `droidlens-reviewer` |
| Gemini CLI | `.gemini/agents/droidlens-reviewer.md` | `droidlens-reviewer` |

To spot the agent quickly, it has a display color, Android green: `green` in Claude, which only accepts eight named colors, and `#3DDC84`, the green in Android's brand guidelines, in OpenCode. Gemini CLI's documentation lists no color setting, so the agent has none there. Claude's documentation doesn't say whether agents that come from a plugin honor `color`, and this hasn't been confirmed in a real session.

The agent works best with the skills installed next to it. Installing the plugin gives you both in Claude, and the install script below installs both for OpenCode and Gemini CLI.

## How a review works

Every review follows the same steps, whether you run one skill or the agent. Each specialist skill does steps 1 to 3 for its own area. `droidlens-pr-review` and the agent add steps 4 and 5.

1. **Scope.** The reviewer works out what it is reviewing (a PR, a branch, a diff, a module, or the whole project) and says so at the top. With a diff it reports only problems the change introduces; older ones go in a short "Pre-existing" note.
2. **Learn the team's rules.** It reads `AGENTS.md`, the README, architecture docs, and whatever the repo already enforces (lint rules, design-system modules, the Gradle module graph, and for security the manifest and build types), and follows those instead of a generic style guide. The architecture and security reviews state the profile they inferred, so you can correct it.
3. **Check and verify.** It applies its checklist, then opens the code before reporting anything: a search hit is only a pointer. Each finding gets a severity (Blocking, Important, or Suggestion) and a confidence: **Confirmed** if the whole problem is visible in code it read, **Likely** if it depends on something it couldn't see.
4. **Merge.** It picks the specialist reviews that apply to the changed files, runs them, merges duplicates, and ranks by severity, then confidence, then impact. It keeps at most about 15 findings. Blocking findings are never dropped, and anything cut is listed under "Not shown".
5. **Check the tests and summarize.** It looks at whether new or changed logic has tests written the way the team writes them, names the pre-merge checks your docs ask for and says whether it ran them, and ends with counts and whether anything should block merge. It never approves.

| You run | What happens |
| --- | --- |
| A specialist skill, such as `droidlens-security` | Steps 1 to 3 for that area only, with its own list of findings. |
| `droidlens-pr-review` | All five steps. It chooses the specialists from the changed files and says which it skipped. |
| `droidlens-reviewer` (the agent) | The same as `droidlens-pr-review`, in its own context. Given an earlier review, it looks only at what changed since then and skips findings that were fixed, answered, or muted. It is read-only. |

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

For OpenCode and Gemini CLI, "installing" means copying the skill folders and the agent file into the right directories. Claude users normally install the plugin instead, but the same script can also install without it. Clone this repo first:

```bash
git clone https://github.com/alex-amenos/droidlens
```

You can copy the folders by hand, as shown in each section below, or let the install script do it. The script installs the skills and the `droidlens-reviewer` agent, each into the folders that match the tool and the scope you choose:

```bash
cd droidlens
./scripts/install-skills.sh --tool opencode --scope user        # or: --tool gemini, --tool claude
./scripts/install-skills.sh --tool opencode --scope project --project-dir ../your-android-project
```

| Tool | `--scope user` | `--scope project` |
| --- | --- | --- |
| `opencode` | `~/.config/opencode/skills/` and `agents/` (or under `$XDG_CONFIG_HOME/opencode/` if that is set) | `.opencode/skills/` and `agents/` in the project |
| `gemini` | `~/.gemini/skills/` and `agents/` | `.gemini/skills/` and `agents/` in the project |
| `claude` (no plugin) | `~/.claude/skills/` and `agents/` | `.claude/skills/` and `agents/` in the project |

The project is the folder you pass with `--project-dir`, or the current folder if you leave it out. Add `--no-agent` to install only the skills, `--agent-only` to install only the agent (it runs the `droidlens-pr-review` skill, so have the skills installed too, from the plugin or the script), `--dry-run` to see what it would copy, and `--help` for all options.

### Claude

Add this repository as a plugin marketplace once, then install the plugin at the scope you want.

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

The plugin includes the skills and the agent. In Claude the agent is named `droidlens:droidlens-reviewer`.

**Without the plugin.** Run `./scripts/install-skills.sh --tool claude --scope user` (or `--scope project --project-dir ...`) from your clone. It copies the skills to `~/.claude/skills/` and the agent to `~/.claude/agents/`, or to `.claude/` in the project. Without the plugin, the names have no `droidlens:` prefix (the agent is `droidlens-reviewer`), and `claude plugin update` doesn't update them: pull your clone and run the script again. Don't use both the plugin and the script for the same scope, or you will get two copies of each skill.

You can also download the packaged `.plugin` file and add it from the plugin settings in the Claude desktop app.

### OpenCode

[OpenCode](https://opencode.ai) reads the same `SKILL.md` format, so the skills work there unchanged.

**Project level.** Copy the skills into your Android project and commit them:

```bash
mkdir -p your-android-project/.opencode/skills
cp -R droidlens/skills/* your-android-project/.opencode/skills/
```

**User level.** Copy them to your global config so every project gets them:

```bash
mkdir -p ~/.config/opencode/skills
cp -R droidlens/skills/* ~/.config/opencode/skills/
```

OpenCode also reads `.claude/skills/` and `.agents/skills/` (and the `~/` equivalents), so a project that already uses one of those can put the skills there.

The agent is a single file. Copy `.opencode/agents/droidlens-reviewer.md` from this repo to `.opencode/agents/` in your project (project level) or to `~/.config/opencode/agents/` (user level). The install script does this for you. Opening this repo itself in OpenCode picks up its own `.opencode/skills/` copy.

### Gemini CLI

[Gemini CLI](https://geminicli.com) also reads the `SKILL.md` format.

**Project level (workspace skills).** Copy the skills into your Android project and commit them:

```bash
mkdir -p your-android-project/.gemini/skills
cp -R droidlens/skills/* your-android-project/.gemini/skills/
```

**User level.** Copy them to your home folder, or symlink the whole folder with Gemini CLI's link command:

```bash
mkdir -p ~/.gemini/skills
cp -R droidlens/skills/* ~/.gemini/skills/

# or, to keep them linked to your clone:
gemini skills link droidlens/skills
```

Gemini CLI also reads the `.agents/skills/` alias.

The agent is a single file. Copy `.gemini/agents/droidlens-reviewer.md` from this repo to `.gemini/agents/` in your project (project level) or to `~/.gemini/agents/` (user level). The install script does this for you. Run `/skills` in a session (or `gemini skills list` in a terminal) to check the skills were found. If they don't show up, check your Gemini CLI version's docs: agent skills have been described as an experimental feature that must be enabled in settings. Running `gemini` inside this repo picks up its own `.gemini/skills/` copy.

### Other tools

Any tool that reads `SKILL.md` folders can use the contents of `skills/` directly. Copy the folders to wherever that tool looks for project or user skills.

## Updating

Skills and the agent change from time to time. [CHANGELOG.md](CHANGELOG.md) lists what changed in each version, and each release is a Git tag named `version/<version>`. Claude can refresh its marketplace and update the plugin for you. OpenCode and Gemini CLI can't: nothing tells you a new version exists, so check the changelog now and then and update by hand.

How you update depends on the tool and on where you installed: at user level (every project) or at project level (one repository). Use the same level you installed with.

### Claude

If you installed the plugin, refresh the marketplace listing, then update the plugin. (If you used `install-skills.sh --tool claude` instead, pull your clone and run the script again with the same options.)

```bash
claude plugin marketplace update droidlens
claude plugin update droidlens@droidlens
```

`claude plugin update` finds where the plugin is installed by itself. If you installed it in more than one scope, choose one with `--scope user`, `--scope project`, or `--scope local`. For `project` and `local`, run the command from your project folder.

The update only takes effect after a restart: start a new session, or run `/reload-plugins` in an open one. You can also open `/plugin`, go to the **Installed** tab, select the plugin and choose **Update now**. Confirm the result with `claude plugin list`, which shows the installed version.

Auto-update is off by default for marketplaces that aren't Anthropic's. To turn it on, run `/plugin`, open the **Marketplaces** tab, select this marketplace and turn auto-update on.

Updates are picked up when the plugin's `version` in `.claude-plugin/plugin.json` changes. If you are maintaining a fork, bump it with every change to a skill.

### OpenCode

Pull the latest changes in your clone, then run the install script again with the same options you used before. It replaces the installed copies of these skills and of the agent, and leaves any other skills and agents alone:

```bash
cd droidlens
git pull
git fetch --tags
git describe --tags          # the version of your clone, for example version/1.0.1

# user level (installs into ~/.config/opencode/)
./scripts/install-skills.sh --tool opencode --scope user

# project level (installs into .opencode/ of that project)
./scripts/install-skills.sh --tool opencode --scope project --project-dir ~/path/to/your-android-project
```

Add `--dry-run` to see what would be copied without changing anything. Then quit OpenCode and start it again, so it loads the new copies. If you installed at project level and share the project with a team, commit the changed files under `.opencode/`.

If you copied the folders by hand, copy them again over the old ones. Delete the old `droidlens-*` folders and the old agent file first, so files that were removed upstream don't linger.

### Gemini CLI

The same script updates Gemini CLI. Pull the latest changes, then run it with `--tool gemini`:

```bash
cd droidlens
git pull
git fetch --tags
git describe --tags          # the version of your clone, for example version/1.0.1

# user level (installs into ~/.gemini/)
./scripts/install-skills.sh --tool gemini --scope user

# project level (installs into .gemini/ of that project)
./scripts/install-skills.sh --tool gemini --scope project --project-dir ~/path/to/your-android-project
```

Add `--dry-run` to preview. Then start a new Gemini CLI session and run `/skills` (or `gemini skills list` in a terminal) to confirm the skills are found.

If you linked the skills with `gemini skills link`, a `git pull` in your clone updates the skills, because the link points at your copy. The link covers only the skills, not the agent: copy the agent file again with `cp .gemini/agents/droidlens-reviewer.md ~/.gemini/agents/`.

If you copied the folders by hand, copy them again, deleting the old `droidlens-*` folders and the old agent file first.

### Upgrading from 0.x (renamed in 1.0.0)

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

### Checking what you have

Compare what you have with the latest version, which is the newest `version/...` tag in the repository and the top entry of [CHANGELOG.md](CHANGELOG.md).

- **Claude:** `claude plugin list` shows the installed version and scope.
- **OpenCode and Gemini CLI:** the installed files don't record a version, so compare them with your clone. Pull the clone, run `git describe --tags` to see its version, then run the check below from the clone. If it prints nothing, what you installed is identical to your clone. If it prints differences or "No such file", update as described above. This example is for OpenCode at user level; for Gemini CLI, use `.gemini/` in the clone and `~/.gemini/` in place of `~/.config/opencode/`, and for project level use the `.opencode/` or `.gemini/` folder of your project.

```bash
for s in .opencode/skills/*/; do
  diff -rq "$s" ~/.config/opencode/skills/$(basename "$s")
done
diff -q .opencode/agents/droidlens-reviewer.md ~/.config/opencode/agents/droidlens-reviewer.md
```

- To see which skills your tool found: ask OpenCode which skills it can use, or run `/skills` in Gemini CLI (`gemini skills list` in a terminal).

## Usage

### What you need

Open your Android project in your agent and point it at the change you want reviewed: a branch, a diff, a PR, or specific files. The skills read the code around the change too, so run the agent from the project root. They work best when the repo has an `AGENTS.md` (or similar docs) describing its architecture, because each skill builds a picture of the team's own rules before judging anything.

### Running a review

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
- **Give evidence for performance questions.** If your CI produces Macrobenchmark results or LeakCanary traces, share them. `droidlens-perf-memory` uses them to back its findings. Without them it reasons from the code and says so.
- **Correct the inferred profile.** The architecture skill states the rules it inferred at the top. If one is wrong, say so and ask for a re-run.

### What the skills won't do

They only comment. They never push code, open PRs, or approve a merge: that stays with your team and your branch protection rules. They also don't replace linters, tests, or a human reviewer's judgment on product decisions.

## Contributing

Read [AGENTS.md](AGENTS.md) first: it has the rules for editing skills, the layout, and the pull request conventions.

In short: edit only `skills/`, re-run the checks in [`evals/`](evals/README.md), run `scripts/sync-agent-skills.sh` and commit the regenerated copies with your change, and if a skill changes, bump `version` in `.claude-plugin/plugin.json` and add an entry to [CHANGELOG.md](CHANGELOG.md) so Claude users receive the update.

## Versioning

The project uses [semantic versioning](https://semver.org). The current version is in `.claude-plugin/plugin.json`, and what changed in each version is in [CHANGELOG.md](CHANGELOG.md).

## Structure

```
AGENTS.md            # instructions for agents and contributors
CLAUDE.md            # symlink to AGENTS.md
CHANGELOG.md         # release notes
.claude-plugin/
  plugin.json        # Claude plugin manifest and project version
  marketplace.json   # lets this repo be added as a Claude marketplace
agents/
  droidlens-reviewer.md   # the reviewer agent, in Claude's format
skills/
  droidlens-pr-review/SKILL.md
  droidlens-architecture/SKILL.md
  droidlens-compose-ui/SKILL.md
  droidlens-perf-memory/SKILL.md
  droidlens-security/SKILL.md
assets/
  droidlens.svg      # project icon
.opencode/skills/    # copy of skills/ for OpenCode
.opencode/agents/    # agent generated from agents/ for OpenCode
.gemini/skills/      # copy of skills/ for Gemini CLI
.gemini/agents/      # agent generated from agents/ for Gemini CLI
evals/               # test project with planted issues, expected findings, results
scripts/
  install-skills.sh      # install or update the skills and agent for OpenCode or Gemini CLI
  sync-agent-skills.sh   # refresh the in-repo copies after editing skills/ or agents/
```
