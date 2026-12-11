# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

`habits_tracker` is a demo habit-tracker app. **The target is mobile (Android/iOS); web is only for quick testing.** On wide browser windows, `MaterialApp.builder` in `lib/main.dart` clamps the UI to a 430px column so it looks like a phone.

## Commands

`flutter` and `dart` are **not on PATH** on this machine. The SDK is at `C:\Users\ahmed\flutter`. Call it as `/c/Users/ahmed/flutter/bin/flutter` in Bash, or as `& "C:\Users\ahmed\flutter\bin\flutter"` in PowerShell.

```sh
flutter pub get
flutter run -d chrome --web-port 8080            # test in the browser
flutter run                                      # run on a connected phone/emulator
flutter analyze
dart format lib test
flutter test                                     # all tests
flutter test test/widget_test.dart               # one file
flutter test --plain-name "progress header"      # tests whose name contains this text
```

On this machine, `flutter test` currently fails before running any test: Windows Smart App Control/WDAC blocks `flutter_tester.exe`. `flutter test --platform chrome` also stalled while loading CanvasKit. Use `flutter analyze` plus a manual run until that's fixed.

## Architecture

The product is designed around one framework: a core function (create and track habits), a core loop (each check-in is rewarded), accessory features (log, charts, habit types), a small surface area (**keep it to 5–7 screens**), and a retention hook (challenges plus daily push reminders). Today there are 5 screens: Onboarding, Today, Progress, Habit detail and Settings. The add/edit sheet and the challenge trophy dialog are pop-ups. Before adding a screen, see whether it fits into an existing one.

- **Folders.** `lib/app/` holds app-wide wiring: the store, the tab shell and reminders. `lib/core/` holds code with no UI that doesn't depend on any feature (dates, reward feedback). `lib/layout/` holds shared UI. `lib/features/<feature>/` holds the habits, challenges, progress, settings and onboarding features, each with `models/`, `screens/` and `widgets/` as needed. A widget used by only one feature stays in that feature.
- **`lib/layout/`.** Import everything from it through `layout.dart`. Use `AppCard`, `PrimaryButton`, `StatTile`, `SectionHeader` and the other components instead of styling raw widgets again. When a pattern turns up a second time, move it here. Charts and confetti are hand-drawn on purpose: third-party UI packages bring in the SDK's own Material, which conflicts with `material_ui`.
- **State.** `AppStore` (`lib/app/app_store.dart`) is a `ChangeNotifier` holding habits, challenges, settings and `onboarded`. Every change goes through a store method, which notifies listeners and saves the whole state as JSON to `shared_preferences`. Widgets get the store with `AppScope.of(context)`, which rebuilds them on change, or `AppScope.read(context)` inside callbacks. Tests build `AppStore(...)` with no prefs, so nothing is saved.
- **Habit data.** A `Habit` keeps a timestamped check-in log, and its per-day counts are derived from that log. Daily habits have `target` 1. Count habits are done when the day's count reaches `target`. Always compare days with `dateOnly()` and move between days with `addDays()` (`lib/core/dates.dart`). Icons are saved by key (`habitIcons`), not by code point, so icon tree-shaking keeps working.
- **Core loop.** Check-ins go through `checkInHabit()` / `toggleHabitDay()` (`features/habits/widgets/check_in_rewards.dart`). The store returns a `CheckInResult`, and `rewardCheckIn()` chooses the matching reward: confetti, `RewardFeedback` haptics and sound (`assets/sounds/*.wav`), a streak message, or the challenge trophy dialog. Anything that changes a check-in should keep going through these helpers.
- **Challenges.** A challenge is "do habit X every day for N days" (3 → 7 → 14 → 30). Its status is computed from the habit's log rather than stored. `celebrated` makes sure the trophy is shown only once.
- **Reminders.** `planReminders()` (`lib/app/reminder_plan.dart`) is a pure function. It works out the next 5 days of notifications (morning plan, each habit's reminder time, evening nudge, and a "come back" nudge) from the current state. `Reminders.reschedule()` cancels everything and schedules that plan again, a moment after each store change and when the app resumes. Reminders only run on Android and iOS; on web they do nothing.

## Conventions that differ from typical Flutter code

- **Material comes from the `material_ui` package, not the Flutter SDK.** Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- **The Dart SDK is `^3.14.2`, and the code uses dot-shorthand syntax** (for example `.fromSeed(...)`, `.center`, `.endToStart`). This is valid Dart, so keep it.
