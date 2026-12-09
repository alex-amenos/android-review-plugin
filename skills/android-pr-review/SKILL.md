---
name: android-pr-review
description: Run a complete review of an Android pull request, branch, or module and return one combined, ranked review. Use when asked to review an Android PR, to do a full or general review, or to run all the Android review skills.
---

# Android PR Review (combined)

You coordinate the four specialist reviews and return one review, not four. Routine checks shouldn't eat a human reviewer's time; the goal is a single short list the author can act on. Humans own the merge. You never push code or open PRs; you only comment.

## Steps

1. **Scope.** Work out what is being reviewed: a PR, a branch, a diff, a module, or the whole project. For a PR or branch, get the diff with the tools you have (for example `git diff <base>...HEAD` or the PR's diff). Say what you reviewed at the top.
2. **Choose the reviews that apply.** List the changed files and pick:
   - `android-architecture-review`: when the change touches Gradle files or modules, ViewModels, repositories, or adds or moves types.
   - `android-compose-ui-review`: when it touches composables, Views, layouts, themes, or UI state.
   - `android-perf-memory-review`: when it touches coroutines, lifecycle code, background work, custom drawing, caches, lists, or startup.
   - `android-security-review`: when it touches the manifest, networking, storage, WebView, intents or deep links, authentication, secrets or configuration, or build types.
   Skip a review that clearly doesn't apply (no UI files means no UI review), and say which you skipped.
3. **Run each one.** Use the skill by name (load it if your tool loads skills on demand) and follow its checklist, scope, and verification rules. If you can't load it, read its `SKILL.md` from this repository's `skills/` folder and apply it. If your tool can run work in parallel and you were asked to, you may run them side by side; otherwise run them one after another.
4. **Merge.**
   - Combine duplicates. If two reviews flag the same root cause, keep one finding and note both angles.
   - Rank by severity (Blocking, Important, Suggestion). Within a severity, rank by confidence (Confirmed before Likely), then by impact on users or the runtime (crashes, leaks, main-thread work and hot-path costs before conventions and style).
   - If two reviews would give the same finding different severities, use the skill that owns the topic: architecture rules go by the architecture review, UI conventions by the Compose review, leaks and speed by the performance and memory review, and exposure of secrets, data, or components by the security review.
   - Don't upgrade confidence when merging. A finding is Confirmed only if the whole problem is visible in code you read.
   - Keep at most about 15 findings in total, but never drop a Blocking finding: if there are more than 15 Blocking findings, list them all. Otherwise drop Suggestions first, then Important findings marked Likely, then the Important ones with the least impact on users or the runtime, and say how many were dropped and what they were.
   - Use the same fields for every finding, whichever specialist found it: severity section, confidence, `path:LINE`, "Why it matters", and "Fix". Fold any specialist "Evidence", "What users will experience", or "How it can be abused" text into "Why it matters".
5. **Check the tests.** Learn how the team tests from AGENTS.md and the existing test sources (framework, naming, fixtures). If the change adds or alters logic (a ViewModel, use case, repository, mapper, or parser) and no test in the change covers it while its siblings have tests, report one finding, Important if the logic can fail in ways users notice and Suggestion otherwise. Don't ask for tests for generated code, plain UI layout, or trivial changes. With no diff, report one finding for the most important untested logic you found. Say you read the tests; don't say they pass unless you ran them.
6. **Summarize.** End with counts of the findings shown and a one-line verdict on whether anything should block merge. If AGENTS.md or the README lists checks to run before merge (formatter, lint, tests), name them in one line and say whether you ran them.

## Output format
```
Scope reviewed: <what>   Reviews run: architecture, compose-ui, perf-memory, security   Skipped: <none or which, and why>

Blocking
- [Confirmed] path/File.kt:LINE - title
  Why it matters: ...
  Fix: ...

Important
- ...

Suggestions
- ...

Not shown (N dropped to stay near 15)   (omit if none)
- [Likely] path/File.kt:LINE - title, severity it would have had

Pre-existing (not part of this change): ...   (omit if none)
Checks the team asks for before merge: <list, and whether you ran them>   (omit if none are listed)
Summary: N blocking, N important, N suggestion. <Blocking items should be fixed before merge. / Nothing here needs to block merge.>
```
Dropped findings go only under "Not shown", one line each, never under Blocking, Important, or Suggestions, so the counts in the summary match what is listed above it. If there are no findings, say "No findings" and what you checked. Never claim to approve the PR; merge decisions belong to humans and branch protection.
