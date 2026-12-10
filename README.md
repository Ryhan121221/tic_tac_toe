# Tic Tac Toe — Neon Edition

A polished Tic Tac Toe game built with Flutter, with an animated "neon arcade" UI.

## Features

- Animated aurora background with a moving gradient glow and dot grid.
- Typewriter status text (typing animation + blinking caret) for every turn.
- X and O are drawn with animated strokes (not just static text).
- Winning line is drawn across the board with a glow, spark, and particle burst.
- Cells have hover previews, tap squash, glow, and winning-cell highlighting.
- Animated scoreboard for X / draws / O, with pop animations on score changes.
- Board shake on a draw, and a gradient neon "New Round" button.
- Long-press the New Round button (or use "Reset Scores") to clear the scoreboard.

## Run

```bash
flutter pub get
flutter run -d chrome
```

Other devices: `flutter devices` then `flutter run -d <device-id>`.

## Test

```bash
flutter test
```
