# Application integration acceptance

The widget lifecycle test exercises the real application shell, task editor, completion state, repository contract and a fresh ProviderScope after teardown. It intentionally uses an in-memory repository boundary and is not evidence of physical-device disk persistence. Native integration must cover real SQLite and notification delivery; browser acceptance must cover reload and storage errors.

Additional release gates: task edit/delete/undo, recurrence, focus pause/resume, locale changes, theme preference, cold startup, Android/iOS permission denial, keyboard-safe forms and accessibility.
