# Evals

A small, repeatable test for the review skills.

- `fixtures/sample-android-app/`: a tiny Android project with planted problems and correct decoy code. It has its own `AGENTS.md` so the skills can learn the team's rules.
- `expected.md`: what each skill should find, what it must not flag, and how to score a run.

## Run it

1. Open `fixtures/sample-android-app/` as the project root in your agent, with the skills installed.
2. Ask for each review in turn (`android-architecture-review`, `android-compose-ui-review`, `android-perf-memory-review`, `android-security-review`), for example "Review this project with `android-architecture-review`" (the fixture has no git history, so ask for the whole project).
3. Compare each answer with `expected.md` and note recall, false positives, and format problems.

The fixture is not meant to compile.
