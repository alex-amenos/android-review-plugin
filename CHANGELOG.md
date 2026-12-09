# Changelog

All notable changes to this project are listed here, newest first. The project follows [semantic versioning](https://semver.org). The version lives in `.claude-plugin/plugin.json`.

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
