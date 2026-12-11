# Live Up

[![Build](https://github.com/pieterbesterza/live-up/actions/workflows/build.yml/badge.svg)](https://github.com/pieterbesterza/live-up/actions/workflows/build.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-5.0%2B-3DDC84?logo=android&logoColor=white)

Android fitness app that turns daily exercise into a levelling game. Pick your fitness level, get a challenge every day, complete it for XP, and keep your streak going.

**[Download the latest APK](https://github.com/pieterbesterza/live-up/releases/latest)**

| Onboarding | Home | Challenge | Level up |
|---|---|---|---|
| <img src="docs/screenshots/onboarding.png" width="200" alt="Pick a fitness level"> | <img src="docs/screenshots/home.png" width="200" alt="Home with level, XP and streak"> | <img src="docs/screenshots/challenge.png" width="200" alt="Daily challenge"> | <img src="docs/screenshots/level-up.png" width="200" alt="Level up dialog"> |

## Features

- Onboarding that places you in one of five fitness levels: Beginner, Intermediate, Advanced, Expert, Master
- 100 challenges, 20 per level, across cardio, strength and flexibility
- XP and 100 levels on a quadratic curve (`25 × N × (N − 1)` XP for level N), with higher rewards at higher fitness levels
- Daily streaks that reset if you miss a day
- Rank badge, XP bar and level-up dialog
- Progress saved on the device, no account needed

## Stack

Flutter and Dart, Provider for state, SharedPreferences for storage. Android release build with R8.

## Run it

Needs Flutter 3.41.

```bash
flutter pub get
flutter run
flutter test
```

CI runs `flutter analyze`, `flutter test` and a release APK build on every push. Tagged versions get the APK attached to the release.

## Layout

```
lib/
  data/        challenges and fitness level definitions
  models/      user profile (XP and level maths) and challenge models
  providers/   user state, streak and XP logic
  screens/     onboarding, home, challenge, settings
  widgets/     rank badge, XP bar
```

## History

Started in April 2026. The first version was built in a few days and pushed in three commits; CI, release builds and fixes since then are tracked here as pull requests.
