# Changelog

All notable changes to this project are listed here, newest first. The project follows [semantic versioning](https://semver.org). The version lives in `.claude-plugin/plugin.json`.

## 2.0.0

The output format of every review changed so a person can read it quickly. This is a major version because the format is something people and tools may rely on. The checks, the severity names (Blocking, Important, Suggestion), the confidence labels (Confirmed, Likely), the cap of about 15 findings, and the rule that the skills only comment are all unchanged.

- **The verdict and the counts come first.** The old "Summary:" line at the end is gone; the answer to "does anything block merge?" is now the first thing you read.
- **Findings are numbered in one sequence** across Blocking, Important, and Suggestions, so you can say "fix 3 and 4". A section with no findings is left out.
- **Each finding is short:** a bold title in plain words, a short location (file name and line, not the full path), the confidence, one or two sentences on why it matters, and a fix in one or two lines. The labelled lines `Why it matters:`, `Evidence:`, `What users or the runtime will experience:`, and `How it can be abused:` are replaced by that one sentence.
- **The context is short:** the inferred architecture profile is 3 to 5 bullets, and "what the app protects" is one line.
- "Not shown" is one compact line per finding. "What looks good" is one optional line.
- All five skills use the same layout, and the agent returns the combined one. The agent file is unchanged.
- If you parse reviews, the old `[Blocking] [Confirmed] path:LINE - title` lines and the final `Summary:` line no longer exist.
- Evals: the test project was re-run through the reviewer agent with the new format (see `evals/results/2.0.0.md`), and the scoring line for format in `evals/expected.md` was updated.

## 1.1.0

- `scripts/install-skills.sh` now supports `--tool claude`, for people who use Claude without the plugin. At user scope it installs the skills into `~/.claude/skills/` and the agent into `~/.claude/agents/`; at project scope, into `.claude/` of the project. The agent file comes from the Claude-format source in `agents/`.
- The script sets the skills and agents folders explicitly for every tool and scope (OpenCode, Gemini CLI, Claude; user and project) instead of deriving the agents folder from the skills folder. Where the files go is unchanged for OpenCode and Gemini CLI. A trailing slash in `--project-dir` is now ignored.
- `--agent-only` installs only the `droidlens-reviewer` agent, for any tool and scope. It can't be combined with `--no-agent`.
- README: a table of where each tool and scope installs, the no-plugin Claude steps, and how they update.
- Skills and the agent are unchanged.

## 1.0.2

- The reviewer agent now has a display color, Android green, so it is easy to spot in the task list and transcript: `color: green` for Claude (which only accepts named colors) and `#3DDC84`, the green from Android's brand guidelines, for OpenCode. Gemini CLI documents no color field, so none is set there. Nothing about what the agent or the skills do has changed.

## 1.0.1

- The GitHub repository was renamed from `android-review-plugin` to `droidlens`. The plugin manifest (`homepage`, `repository`), the README clone, `marketplace add`, and copy commands, and `AGENTS.md` now use the new address. Nothing about the skills or the agent changed. The old address redirects.

## 1.0.0

- **Renamed everything with a `droidlens-` prefix**, so the skills are easy to find and don't clash with other Android skills. The plugin is now `droidlens` (was `android-review-plugin`). Skills: `android-pr-review` is `droidlens-pr-review`, `android-architecture-review` is `droidlens-architecture`, `android-compose-ui-review` is `droidlens-compose-ui`, `android-perf-memory-review` is `droidlens-perf-memory`, `android-security-review` is `droidlens-security`. The agent `android-pr-reviewer` is `droidlens-reviewer`. Older entries below keep the names they had at the time.
- This is a major version because names people may have installed or typed have changed. What the skills check and the output format are unchanged. The README has the steps to switch (Claude, OpenCode, Gemini CLI).
- New project icon, `assets/droidlens.svg`, shown at the top of the README.
- The README structure list now includes the security skill.
- `AGENTS.md`: skill names must start with `droidlens-`.
- The GitHub repository is still named `android-review-plugin`; links and clone commands keep that name until it is renamed.

## 0.5.0

- New skill `android-security-review`: secrets, plaintext token storage, cleartext or unverified network traffic, weak cryptography, exported components, intent and deep link handling, WebView settings, SQL built from strings, and release build flags. It judges each issue by who can reach it, never prints a real secret, and says plainly that it is a code read, not a security audit.
- `android-pr-review` now runs the security review when the change touches the manifest, networking, storage, WebView, intents, authentication, or build types, and settles severity disagreements about exposure by the security review.
- `android-pr-review` checks the tests: it learns how the team tests and reports one finding when new or changed logic has no test while its siblings do. It also names the pre-merge checks listed in AGENTS.md or the README and says whether it ran them.
- Performance and memory review: flags a swallowed `CancellationException`, hardcoded dispatchers when the team injects them, and shared mutable state written from several coroutines.
- Architecture review: flags two owners of the same data, one-off events that replay, large navigation arguments, state lost on process death, and code that throws where the team returns typed results.
- The finding cap is raised from about 12 to about 15, for the specialist reviews and the combined review, because four reviews and a test check now share it. The combined review still never drops a Blocking finding.
- The reviewer agent now mentions security in its description and body.
- Evals: the fixture gains planted security, cancellation, and one-off event issues, with decoys (the launcher activity, a fake test token). `expected.md` is updated and the run notes were in `evals/results/0.5.0.md` (since removed from the repository; see Git history at tag `version/0.5.0`).

## 0.4.0

- New agent `android-pr-reviewer`: a read-only reviewer that finds what changed, learns the team's rules, runs `android-pr-review`, and returns one combined review. It supports re-reviews that skip findings already fixed, answered, or muted. Shipped for Claude (`agents/`), OpenCode (`.opencode/agents/`), and Gemini CLI (`.gemini/agents/`).
- `scripts/sync-agent-skills.sh` now also generates the OpenCode and Gemini CLI agent files from the Claude-format source.
- `scripts/install-skills.sh` installs the agent along with the skills; `--no-agent` skips it.

## 0.3.0

- New skill `android-pr-review`: runs the three specialist reviews and returns one combined, ranked review with counts and a merge verdict.
- All review skills now say how to scope a review (diff first, pre-existing problems kept separate), require verifying a finding before reporting it (search for usages, find the owner, know the dispatcher), mark confidence (Confirmed or Likely), skip test sources, and say "No findings" instead of inventing issues.
- Architecture review: check usages before flagging a public type, treat public mutable state and UI-to-repository parameters as violations, compare the module graph before and after.
- Compose review: reason about decorative versus informative images, check compiler versions for stability assumptions, and flag `remember` without keys.
- Performance and memory review: notes that `viewModelScope` and `lifecycleScope` run on the main dispatcher, and flags loops with no exit.
- Performance and memory review: a definite leak (Activity, Context or View kept too long, receiver or listener never unregistered) is always Blocking; an unbounded cache is Important.
- Combined review never drops a Blocking finding when it trims to about 12; it drops Suggestions first, then Likely Important ones.
- Confidence is now calibrated: Confirmed only when the whole problem is visible in code that was read; anything that depends on unseen build config, other modules, callers or runtime data is Likely.
- Combined review ranks within a severity by confidence, then by impact on users or the runtime, and settles severity disagreements by the skill that owns the topic. A broken UI convention such as a hardcoded color is Important, not Blocking.
- Combined review: every finding uses the same fields, and findings dropped to stay near 12 are listed one line each under "Not shown" so the summary counts match what is listed.
- Compose review: a missing `key` on a lazy list whose items can change is Important.
- The specialist reviews now allow up to about 12 findings (was about 8); the combined review keeps about 12 in total.
- Added `evals/`: a small test project with planted issues and decoys, expected findings, and the first run results.

## 0.2.0

- Added OpenCode and Gemini CLI support: copies of the skills in `.opencode/skills/` and `.gemini/skills/`, kept in step with `skills/` by `scripts/sync-agent-skills.sh`.
- Added `scripts/install-skills.sh` to install or update the skills for OpenCode or Gemini CLI at user or project level.
- README now covers all three tools, project-level and user-level installs, updating, and detailed usage.
- Added `AGENTS.md` (with `CLAUDE.md` linking to it) and this changelog.

## 0.1.0

- First release: Claude plugin with three skills, `android-architecture-review`, `android-compose-ui-review`, and `android-perf-memory-review`.
