# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

`habits_tracker` is a demo habit-tracker app. **The target is mobile (Android/iOS); web is only for quick testing.** On wide browser windows, `MaterialApp.builder` in `lib/main.dart` clamps the UI to a 430px column so it looks like a phone.

## Commands

`flutter` is **not on PATH** on this machine. The SDK is at `C:\Users\ahmed\flutter` (use `/c/Users/ahmed/flutter/bin/flutter` in Bash).

```sh
flutter pub get
flutter run -d chrome --web-port 8080            # test in the browser
flutter run                                      # run on a connected phone/emulator
flutter analyze
flutter test                                     # all tests
flutter test test/widget_test.dart               # one file
flutter test --plain-name "progress header"      # tests whose name contains this text
```

On this machine, `flutter test` currently fails before running any test: Windows Smart App Control/WDAC blocks `flutter_tester.exe`. `flutter test --platform chrome` also stalled while loading CanvasKit. Use `flutter analyze` plus a manual run until that's fixed.

## Architecture

- State is in memory only, in `_HomeScreenState` (`lib/features/habits/screens/home_screen.dart`), and updated with `setState`. Data resets on restart, and `demoHabits()` in `lib/features/habits/models/habit.dart` seeds sample data. There is no persistence or state-management package yet.
- `Habit` stores completions as a `Set<DateTime>` of **date-only** values. Always go through `dateOnly()`, `isDoneOn()` and `toggle()`, because raw `DateTime.now()` values will never match the set. `currentStreak` counts back from today, or from yesterday if today isn't checked yet.
- `HabitCard` raises `onToggle(day)` for both the big "today" button and the 7-day dots, and the screen applies the change. The add-habit form is a modal bottom sheet (`showAddHabitSheet`) that returns a `Habit?`.

## Conventions that differ from typical Flutter code

- **Material comes from the `material_ui` package, not the Flutter SDK.** Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- **The Dart SDK is `^3.14.2`, and the code uses dot-shorthand syntax** (for example `.fromSeed(...)`, `.center`, `.endToStart`). This is valid Dart, so keep it.
