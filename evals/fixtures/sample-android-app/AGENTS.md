# Sample app architecture (test fixture)

- MVVM with unidirectional data flow. ViewModels expose read-only `StateFlow`; the UI sends events up.
- UI (composables, Fragments) never touches repositories, DAOs or network clients. Only ViewModels talk to repositories.
- Feature modules depend on `:core:data-api`, never on `:core:data-impl`. Only `:app` may depend on `-impl` modules (for DI wiring).
- Default to `internal`. Make a type public only when another module uses it.
- Compose UI uses `AppTheme` tokens for colors and spacing. No hardcoded colors.
