# Hotel Reservation App — Aurelia Grand

[![CI](https://github.com/DayrillMuller/TMA3084_G02_103837_Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)](https://github.com/DayrillMuller/TMA3084_G02_103837_Hotel_Reservation_App/actions/workflows/ci.yml)

**TMA3084 Software Engineering Laboratory — Group 02 (Lab 06, Lesson 08)**  
Matrix Number: `103837`

## Overview

A two-screen Flutter Material 3 Hotel Reservation prototype built for Lab 06 Lesson 08, featuring a custom boutique Navy & Gold theme, live nightly rate estimation, interactive form validation, smooth UI animations, automated unit/widget tests, and GitHub Actions CI with a 60% minimum line-coverage gate.

## Features

- **Book a Room (`BookingFormPage`)**:
  - Validated `Guest name` and `Phone number` fields (`Form` + `TextFormField` + `validators.dart`)
  - Check-in date picker (`showDatePicker`) with custom validation feedback
  - Guest count `Slider` (1–6 guests) with animated pill badge
  - Room preference `SegmentedButton` (`Single`, `Double`, `Family`)
  - Buffet breakfast `SwitchListTile` (+RM 25 / guest) updating the live estimated nightly rate
  - Hotel policy `CheckboxListTile` with animated border/background confirmation
- **Choose Your Room (`RoomListPage`)**:
  - Gradient reservation summary header with check-in date, guest count, and breakfast chips
  - `ExpansionPanelList` pre-expanding the user's preferred room with a gold **Preferred** badge, nightly rate, description, and amenity chips
  - Floating confirmation `SnackBar` on valid submission

## Quality & CI

Run locally:

```bash
flutter pub get
flutter analyze
flutter test --coverage
```

GitHub Actions (`.github/workflows/ci.yml`) runs `flutter analyze`, `flutter test --coverage`, enforces a minimum **60%** line coverage gate, and uploads `coverage/lcov.info` as the `coverage-report` artifact.
