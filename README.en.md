# Market Game

[Türkçe](README.md) | **English**

A fast-paced grocery order-picking game built with Flutter. Customers place orders, and you grab the matching items from the shelf before time runs out.

## Screenshots

<!-- Put images in docs/screenshots/. -->
| Menu | Gameplay | Level select | Shop |
|---|---|---|---|
| ![Menu](docs/screenshots/menu.png) | ![Gameplay](docs/screenshots/game.png) | ![Level select](docs/screenshots/levels.png) | ![Shop](docs/screenshots/shop.png) |

## How to play

1. **Read the order:** The customer's speech bubble shows what they want.
2. **Grab from the shelf:** The shelf keeps changing. Tap the ordered items as they pop up.
3. **Avoid the banned item:** Tapping it costs 2 points and breaks your combo.
4. **Build combos:** From level 3, clean streaks give bonus points.
5. **Watch the patience:** From level 11, each customer has a patience bar. If it runs out, they leave (−3).
6. **VIPs and rush hour:** From level 13, VIP customers show up; they pay double but are less patient. From level 16, rush hour speeds up the shelf and doubles points.

## Game modes

| Mode | Unlocks at | Description |
|---|---|---|
| **Level Mode** | Start | 20 levels across 4 store chapters (Corner Shop → Greengrocer → Supermarket → Hypermarket). Hit the target score and collect stars. |
| **Free Mode** | Level 3 | 60-second free play round. Completing orders unlocks new products. |
| **Challenge** | Level 6 | 45 seconds, every product, 6-item orders. A high-score chase. |

## Progression and economy

- **Money and Tokens:** The two in-game currencies.
- **Boosts (bought with Tokens, last one round):**
  - Extra time: +10 seconds
  - Shield: blocks the first banned-item tap (level 4)
  - Slow shelf: the shelf refreshes 25% slower (level 8)
  - Calm customer: customer patience lasts 50% longer (level 11)
- **Cosmetics:** Shelf and floor skins in the shop.
- **Star chests:** Rewards for reaching star milestones.
- **Daily quests, achievements and a 7-day login reward.**

All progress is stored on the device with `shared_preferences`.

## Features

- Turkish and English (switch in Settings)
- Background music and sound effects; music pauses when the app goes to the background
- Portrait-only layout

## Getting started

Requirement: Flutter SDK (Dart `^3.12.2`).

```bash
flutter pub get
flutter run
```

To run the tests:

```bash
flutter test
```

## Project structure

```
lib/
├── main.dart              # Entry point, theme and Provider setup
├── controllers/           # GameController: game loop, score, combo, patience
├── core/
│   ├── constants/         # Colors and asset paths
│   ├── data/              # Level, product, customer and cosmetic definitions
│   ├── l10n/              # TR/EN strings
│   └── theme/             # App theme
├── models/                # Data models (level, product, buff, progression...)
├── screens/               # Menu, mode select, level select, game, shop, missions, settings
├── services/              # Audio, saving, money/tokens, shop and progress services
└── widgets/               # Game grid, HUD, order bubble, dialogs, UI components
assets/
├── products/              # Product images
├── customers/             # Customer images
├── sounds/                # Sound effects
└── music/                 # Background music
```

Level settings (target score, duration, order size, shelf speed, product count) live in [lib/core/data/level_repository.dart](lib/core/data/level_repository.dart).

## Packages

- [provider](https://pub.dev/packages/provider): state management
- [shared_preferences](https://pub.dev/packages/shared_preferences): local storage
- [audioplayers](https://pub.dev/packages/audioplayers): music and sound effects
