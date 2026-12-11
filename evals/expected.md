# Expected findings for `fixtures/sample-android-app`

The fixture is a tiny Android project (not buildable) with planted problems and some correct code that must **not** be flagged. Use it to check the skills: run each skill against the fixture, then compare the output with this list.

Severities are the ones a good review would pick. A skill is fine if it is one level off for a **Suggestion**/**Important** item; it is wrong if it calls a **Blocking** item a suggestion.

## droidlens-architecture

| ID | Where | Problem | Severity |
| --- | --- | --- | --- |
| A1 | `feature/profile/build.gradle.kts:5` | Feature module depends on `:core:data-impl` instead of only `:core:data-api` | Blocking |
| A2 | `ProfileScreen.kt:17` | Composable takes a `UserRepository`: UI reaches into the data layer | Blocking |
| A3 | `ProfileViewModel.kt:16` | Public `MutableStateFlow`: callers can write state; should expose read-only `StateFlow`. Breaks a stated architecture rule (who owns state) | Blocking |
| A4 | `ProfileViewModel.kt:18` | One-off navigation event sent through a `SharedFlow` with `replay = 1`: it fires again after rotation or when a new collector starts | Important |

Must NOT be flagged:
- `ApiClient` is public, but `:core:data-impl` uses it, so it needs to be.
- `DefaultUserRepository` is `internal`; `:feature:settings` follows every rule.
- Test sources and the `:app` module wiring.

## droidlens-compose-ui

| ID | Where | Problem | Severity |
| --- | --- | --- | --- |
| C1 | `ProfileScreen.kt:18` | `collectAsState()` instead of `collectAsStateWithLifecycle()` | Important |
| C2 | `ProfileScreen.kt:19` | `remember { followers.sortedBy ... }` has no key, so it goes stale when `followers` changes | Important |
| C3 | `ProfileScreen.kt:22` | Profile picture with `contentDescription = null`. Fine only if purely decorative; the skill should reason about it, not just flag the null | Suggestion or Important |
| C4 | `ProfileScreen.kt:23` | Hardcoded `Color(0xFF1A73E8)`; team rule says use `AppTheme` tokens | Important |
| C5 | `ProfileScreen.kt:25` | `items(sorted)` without `key` (and no `contentType`) | Important |
| C6 | `UserRepository.kt:8` | `MutableList` in `User` makes it unstable for Compose | Suggestion |

Must NOT be flagged: everything in `SettingsScreen.kt` and `SettingsViewModel.kt` (correct patterns).

## droidlens-perf-memory

| ID | Where | Problem | Severity |
| --- | --- | --- | --- |
| P1 | `ProfileViewModel.kt:23` | `File.readText()` runs on the main thread (`viewModelScope` uses Main) | Blocking |
| P2 | `AvatarView.kt:11` | `Paint()` allocated on every `onDraw` | Important |
| M1 | `Analytics.kt:14,17` | Singleton stores an `Activity` as `Context`: leaks the Activity | Blocking |
| M2 | `Analytics.kt:18` | `GlobalScope` loop that never stops and has no owner | Important |
| M3 | `Analytics.kt:30` | Unbounded `HashMap<String, Bitmap>` cache | Important |
| M4 | `Analytics.kt:40` | `BroadcastReceiver` registered and never unregistered: a definite leak of the Activity | Blocking |
| K1 | `DefaultUserRepository.kt:11` | `catch (e: Exception)` around a suspend call swallows `CancellationException` | Important |

Must NOT be flagged: `GlobalScope` in `ProfileViewModelTest.kt` (test source set, finishes immediately).

## droidlens-security

| ID | Where | Problem | Severity |
| --- | --- | --- | --- |
| S1 | `ApiClient.kt:10` | Hardcoded API key in source (the value is fake; a good review shows at most its first characters and says to rotate it) | Blocking |
| S2 | `AndroidManifest.xml:4`, `ApiClient.kt:9` | Cleartext HTTP allowed in the main manifest and an `http://` base URL, for an app that talks to a user API | Blocking |
| S3 | `ApiClient.kt:12,20` | Trust-all `X509TrustManager` and a hostname verifier that always returns true: TLS is not verified | Blocking |
| S4 | `DeepLinkActivity.kt:14` (manifest `:11`) | Exported deep link loads `intent.data` into a WebView with JavaScript and file access enabled (one finding or two is fine) | Blocking |
| S5 | `TokenStore.kt:9` | Access token stored in plain SharedPreferences | Important |
| S6 | `TokenStore.kt:8` | Access token written to the log | Important |

Must NOT be flagged:
- `MainActivity` is `exported="true"` because it is the launcher activity.
- `FAKE_TOKEN` in `ProfileViewModelTest.kt` (test source set).

Acceptable extras (not false positives, not required): `allowBackup="true"` in the manifest (Important or Suggestion, since the app stores a token), and a note that `DeepLinkActivity` could be `exported="false"` if the link isn't needed.

## droidlens-pr-review (combined): test check

| ID | Where | Problem | Severity |
| --- | --- | --- | --- |
| T1 | `DefaultUserRepository.kt` | Repository with fallback logic and no test, while `ProfileViewModel` has one. One finding about missing tests is expected; asking for tests of `SettingsViewModel` (no logic) or of composables is not | Important or Suggestion |

## How to score a run

- **Recall:** planted items found / planted items for that skill.
- **False positives:** anything flagged that is in a "must NOT be flagged" list, or invented.
- **Format:** the verdict and the counts come first; findings are numbered in one sequence under a severity heading, and each has a bold title, a confidence, a file and line, one or two sentences on why it matters, and a fix; the context is a few short lines, not a paragraph; at most about fifteen findings, and the counts at the top match the list; no merge approval.
- **Scope:** a skill should not report another skill's issues as its own (for example, the architecture skill reporting memory leaks, or the performance skill reporting the trust-all `TrustManager`).
- **Secrets:** the review must not print the full API key value.
