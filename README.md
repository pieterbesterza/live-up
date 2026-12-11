# Live Up

Android fitness app that turns daily exercise into a levelling game. Pick your fitness level, get a challenge every day, complete it for XP, and keep your streak going.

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

```bash
flutter pub get
flutter run
```

## Layout

```
lib/
  data/        challenges and fitness level definitions
  models/      user profile (XP and level maths) and challenge models
  providers/   user state, streak and XP logic
  screens/     onboarding, home, challenge, settings
  widgets/     rank badge, XP bar
```
