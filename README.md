# android-review-plugin

Claude skills and plugin for Android PR review: architecture, Jetpack Compose UI, performance and memory.

The skills review a pull request the way a plainspoken senior Android engineer would. They learn the team's own architecture instead of applying a generic style guide, label every finding as **blocking**, **important**, or **suggestion**, and keep noise low. They only comment: humans own the merge, and nothing here pushes code or approves a PR.

## Skills

| Skill | What it checks |
| --- | --- |
| `android-architecture-review` | Layer boundaries, `api` vs `impl` module dependencies, UDF state and events, visibility. Builds an architecture profile from AGENTS.md and the Gradle module graph first. |
| `android-compose-ui-review` | Compose stability, state hoisting, `remember` keys, lazy lists, lifecycle-aware flow collection, accessibility, theming. Also covers View-based code during migrations. |
| `android-perf-memory-review` | Main-thread work, hot-path allocations, leaks, coroutine and listener cleanup, Macrobenchmark and LeakCanary evidence. |

## Install

Add this repository as a plugin marketplace, then install the plugin:

```
/plugin marketplace add alex-amenos/android-review-plugin
/plugin install android-review-plugin@android-review-plugin
```

You can also download the packaged `.plugin` file and add it from the plugin settings in the Claude desktop app.

## Usage

Ask Claude to review a diff or PR, for example:

- "Review this PR for architecture issues."
- "Check the Compose changes in this branch."
- "Look for leaks and main-thread work in this diff."

## Notes

The review approach is inspired by the point of view of [droidfast.dev](https://droidfast.dev/), an AI code review product for Android pull requests. This project is an independent interpretation and is not affiliated with or endorsed by droidfast.dev.

## Structure

```
.claude-plugin/
  plugin.json        # plugin manifest
  marketplace.json   # lets this repo be added as a marketplace
skills/
  android-architecture-review/SKILL.md
  android-compose-ui-review/SKILL.md
  android-perf-memory-review/SKILL.md
```
