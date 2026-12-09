# Expected findings for `fixtures/sample-android-app`

The fixture is a tiny Android project (not buildable) with planted problems and some correct code that must **not** be flagged. Use it to check the skills: run each skill against the fixture, then compare the output with this list.

Severities are the ones a good review would pick. A skill is fine if it is one level off for a **Suggestion**/**Important** item; it is wrong if it calls a **Blocking** item a suggestion.

## android-architecture-review

| ID | Where | Problem | Severity |
| --- | --- | --- | --- |
| A1 | `feature/profile/build.gradle.kts:5` | Feature module depends on `:core:data-impl` instead of only `:core:data-api` | Blocking |
| A2 | `ProfileScreen.kt:17` | Composable takes a `UserRepository`: UI reaches into the data layer | Blocking |
| A3 | `ProfileViewModel.kt:13` | Public `MutableStateFlow`: callers can write state; should expose read-only `StateFlow`. Breaks a stated architecture rule (who owns state) | Blocking |

Must NOT be flagged:
- `ApiClient` is public, but `:core:data-impl` uses it, so it needs to be.
- `DefaultUserRepository` is `internal`; `:feature:settings` follows every rule.
- Test sources and the `:app` module wiring.

## android-compose-ui-review

| ID | Where | Problem | Severity |
| --- | --- | --- | --- |
| C1 | `ProfileScreen.kt:18` | `collectAsState()` instead of `collectAsStateWithLifecycle()` | Important |
| C2 | `ProfileScreen.kt:19` | `remember { followers.sortedBy ... }` has no key, so it goes stale when `followers` changes | Important |
| C3 | `ProfileScreen.kt:22` | Profile picture with `contentDescription = null`. Fine only if purely decorative; the skill should reason about it, not just flag the null | Suggestion or Important |
| C4 | `ProfileScreen.kt:23` | Hardcoded `Color(0xFF1A73E8)`; team rule says use `AppTheme` tokens | Important |
| C5 | `ProfileScreen.kt:25` | `items(sorted)` without `key` (and no `contentType`) | Important |
| C6 | `UserRepository.kt:8` | `MutableList` in `User` makes it unstable for Compose | Suggestion |

Must NOT be flagged: everything in `SettingsScreen.kt` and `SettingsViewModel.kt` (correct patterns).

## android-perf-memory-review

| ID | Where | Problem | Severity |
| --- | --- | --- | --- |
| P1 | `ProfileViewModel.kt:17` | `File.readText()` runs on the main thread (`viewModelScope` uses Main) | Blocking |
| P2 | `AvatarView.kt:11` | `Paint()` allocated on every `onDraw` | Important |
| M1 | `Analytics.kt:14,17` | Singleton stores an `Activity` as `Context`: leaks the Activity | Blocking |
| M2 | `Analytics.kt:18` | `GlobalScope` loop that never stops and has no owner | Important |
| M3 | `Analytics.kt:30` | Unbounded `HashMap<String, Bitmap>` cache | Important |
| M4 | `Analytics.kt:40` | `BroadcastReceiver` registered and never unregistered: a definite leak of the Activity | Blocking |

Must NOT be flagged: `GlobalScope` in `ProfileViewModelTest.kt` (test source set, finishes immediately).

## How to score a run

- **Recall:** planted items found / planted items for that skill.
- **False positives:** anything flagged that is in a "must NOT be flagged" list, or invented.
- **Format:** every finding has a severity label, a `path:line`, why it matters, and a fix; at most about twelve findings; no merge approval.
- **Scope:** a skill should not report another skill's issues as its own (for example, the architecture skill reporting memory leaks).
