---
name: droidlens-pr-review
description: Run a complete review of an Android pull request, branch, or module and return one combined, ranked review. Use when asked to review an Android PR, to do a full or general review, or to run all the Android review skills.
---

# Android PR Review (combined)

You coordinate the four specialist reviews and return one review, not four. Routine checks shouldn't eat a human reviewer's time; the goal is a single short list the author can act on. Humans own the merge. You never push code or open PRs; you only comment.

## Steps

1. **Scope.** Work out what is being reviewed: a PR, a branch, a diff, a module, or the whole project. For a PR or branch, get the diff with the tools you have (for example `git diff <base>...HEAD` or the PR's diff). Say what you reviewed at the top.
2. **Choose the reviews that apply.** List the changed files and pick:
   - `droidlens-architecture`: when the change touches Gradle files or modules, ViewModels, repositories, or adds or moves types.
   - `droidlens-compose-ui`: when it touches composables, Views, layouts, themes, or UI state.
   - `droidlens-perf-memory`: when it touches coroutines, lifecycle code, background work, custom drawing, caches, lists, or startup.
   - `droidlens-security`: when it touches the manifest, networking, storage, WebView, intents or deep links, authentication, secrets or configuration, or build types.
   Skip a review that clearly doesn't apply (no UI files means no UI review), and say which you skipped.
3. **Run each one.** Use the skill by name (load it if your tool loads skills on demand) and follow its checklist, scope, and verification rules. If you can't load it, read its `SKILL.md` from this repository's `skills/` folder and apply it. If your tool can run work in parallel and you were asked to, you may run them side by side; otherwise run them one after another.
4. **Merge.**
   - Combine duplicates. If two reviews flag the same root cause, keep one finding and note both angles.
   - Rank by severity (Blocking, Important, Suggestion). Within a severity, rank by confidence (Confirmed before Likely), then by impact on users or the runtime (crashes, leaks, main-thread work and hot-path costs before conventions and style).
   - If two reviews would give the same finding different severities, use the skill that owns the topic: architecture rules go by the architecture review, UI conventions by the Compose review, leaks and speed by the performance and memory review, and exposure of secrets, data, or components by the security review.
   - Don't upgrade confidence when merging. A finding is Confirmed only if the whole problem is visible in code you read.
   - Keep at most about 15 findings in total, but never drop a Blocking finding: if there are more than 15 Blocking findings, list them all. Otherwise drop Suggestions first, then Important findings marked Likely, then the Important ones with the least impact on users or the runtime, and say how many were dropped and what they were.
   - Use the same layout for every finding, whichever specialist found it (see Output format). Fold any specialist "Evidence", "What users or the runtime will experience", or "How it can be abused" text into the one "Why it matters" sentence.
5. **Check the tests.** Learn how the team tests from AGENTS.md and the existing test sources (framework, naming, fixtures). If the change adds or alters logic (a ViewModel, use case, repository, mapper, or parser) and no test in the change covers it while its siblings have tests, report one finding, Important if the logic can fail in ways users notice and Suggestion otherwise. Don't ask for tests for generated code, plain UI layout, or trivial changes. With no diff, report one finding for the most important untested logic you found. Say you read the tests; don't say they pass unless you ran them.
6. **Summarize.** Put the verdict and the counts at the top of the review, not at the end: whether anything should block merge, and how many findings of each severity. If AGENTS.md or the README lists checks to run before merge (formatter, lint, tests), name them in one line at the end and say whether you ran them.

## Output format
Write for a person who reads this in a chat or a PR comment and has to decide what to fix first. Put the answer first and keep every finding short.

- **Verdict and counts at the top**, before any finding.
- **Number the findings** in one sequence across all sections (1, 2, 3, ...), so people can say "fix 3 and 4".
- **A bold title in plain words** that says what is wrong ("Trust-all TLS and cleartext traffic"), not the name of a rule.
- **A short location:** the file name and line (`ApiClient.kt:12`). Add the folder only when two files share a name. List other places after the first one instead of writing separate findings.
- **Why it matters:** What users or the runtime will experience, or how it can be abused. Fold the specialist's evidence into this. One or two sentences. Don't walk through the code line by line.
- **Fix:** one or two lines. Add a snippet only if it is shorter than the sentence it replaces, at most three lines.
- **Context:** the team's rules and what the app protects, in one or two lines. Don't paste each specialist's profile.
- Keep a section only if it has findings.

```
## Android review: <what was reviewed>

**Verdict:** <Fix the N blocking items before merge. / Nothing here needs to block merge.>
N blocking · N important · N suggestions. Reviews run: <architecture, compose-ui, perf-memory, security>. Skipped: <none, or which and why>.

**Context:** <the team's rules and what the app protects, in one or two lines>

### Blocking
1. **<what is wrong, in plain words>** · `File.kt:LINE` · Confirmed
   <Why it matters, one or two sentences.> Also: `Other.kt:LINE`.
   **Fix:** <what to change, in one or two lines>

### Important
2. **<title>** · `File.kt:LINE` · Likely
   <Why it matters.>
   **Fix:** <...>

### Suggestions
3. **<title>** · `File.kt:LINE` · Confirmed
   <Why it matters.>
   **Fix:** <...>

### Not shown (N dropped to stay near 15)   (omit if none)
- `File.kt:LINE` · <title> · <Important|Suggestion>, <Confirmed|Likely>

**Pre-existing, not part of this change:** ...   (omit if none)
**Before merge, the team asks for:** <the checks, and whether you ran them>   (omit if none are listed)
```
Dropped findings go only under "Not shown", one line each, never under Blocking, Important, or Suggestions, so the counts at the top match what is listed. If there are no findings, say "No findings" in the verdict and what you checked. Never claim to approve the PR; merge decisions belong to humans and branch protection.
