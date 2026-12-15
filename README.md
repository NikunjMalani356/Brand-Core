# brand_core

Shared look and building blocks for the math-games brand family:
Math Solitaire, Math Sort Tube, Number Match and Cross Math.

## What's inside
| File | Contents |
|---|---|
| `src/theme.dart` | Palette `C`, game-surface tokens `K`, text styles `T` (Inter + Space Grotesk), `buildTheme()`, system bar styles |
| `src/widgets.dart` | `AppBackground`, `AppCard`, `PillButton`, `RoundTool`, `BlueIconButton`, `StarIcon`, `showAppDialog`, `DialogCard` |
| `src/effects.dart` | `Entrance`, `MatchBurst`, `Confetti`, `Pulse` |
| `src/remote_config_service.dart`, `src/connectivity_service.dart` | Firebase Remote Config (one `data` JSON) and a real internet check |
| `src/ads.dart` | `AdService` + `AdPolicy`: banner, rewarded, interstitial; Remote Config `isEnable` and ad unit ids |
| `src/banner_slot.dart` | `BannerSlot`: 320 × 50 banner pinned to the bottom of a screen |
| `src/family.dart` | `familyGames` list and `FamilyGamesCard` ("More math games from us") |
| `src/daily_page.dart` | `DailyChallengesPage`, `monthNames`, `prettyDate` |
| `src/album.dart` | `PictureAlbumPage` (Picture Reveal album) |
| `src/settings.dart` | `showBrandSettings` (settings and pause dialog) |
| `src/shell.dart` | `HomeShell` (2-3 tabs, tab bar, one banner) and `HomeLayout` (shared Main tab) |
| `src/splash.dart` | `BrandSplash` ("Vayro Games" text splash, then the app icon with the first-launch Privacy / Terms dialog), `TextSplash`, `IconSplash`, `ConsentCard`, `openLegalPage` (URLs from Remote Config `privacy` / `terms`) |

Game-specific code (boards, solvers, cards, deals) stays in each game.

## Use
```yaml
dependencies:
  brand_core:
    git:
      url: https://github.com/NikunjMalani356/brand-core.git
      ref: v0.2.0
```

```dart
import 'package:brand_core/brand_core.dart';
```

In widget tests set `T.useGoogleFonts = false` so no font download is attempted.

## Adding a game to the family
Add a `FamilyGame` to `familyGames` in `src/family.dart`, tag a new version, and bump
`ref` in each game.

## Planned
- Ads policy ("Ads only between games") and Remove Ads purchase
- Daily streak helper
