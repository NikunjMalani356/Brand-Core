## 0.14.0

* `DailyChallengesPage`: `coins` is optional (no chip), `resultLabel` / `resultIcon`
  for the solved-day button ("Play again"), and a `footer` under the Play button.
* `showBrandSettings`: `sections`, cards shown under the switch panel; the legal links wrap on narrow screens.
* `DialogCard` scrolls when its content is taller than the screen.

## 0.13.0

* `HomeLayout`: `leading` (instead of the coin chip, e.g. a streak chip),
  `pictureAspect` and `pictureMaxWidth` for games whose picture is not 5 : 3.2.

## 0.12.0

* `showBrandSettings` and `SettingToggle`: the settings / pause dialog every game
  copied. The game passes its switches, a How to play route and, if it has one,
  an `extras` row (e.g. Money cards).

## 0.11.0

* `DailyChallengesPage`: the Daily Challenge tab (month calendar, medals, streak,
  Play / Result button) every game had as its own copy. The game passes coins,
  streak, the first day, `isSolved`, `onPlay` and `onResult`.
* `monthNames` and `prettyDate`.

## 0.10.0

* `PictureAlbumPage`: the Picture Reveal album every game showed as its own copy.
  The game passes its picture counts, names and a picture builder.
* `RoundTool.labelColor` and `BlueIconButton.color`, so the games can drop their
  own copies of `widgets.dart` and `theme.dart` and use these.

## 0.9.0

* `HomeShell`: shared app shell with 2-3 tabs (`ShellTab`), `BrandTabBar` and one
  `BannerSlot` under it; back on another tab returns to the first.
* `HomeLayout`: shared Main tab (coins and icon buttons, Picture Reveal, game
  hero, main button and two secondary buttons). Games pass their own widgets.

## 0.8.0

* Launch splash shared by the games: `BrandSplash` plays `TextSplash`
  ("Vayro Games", Outfit font now bundled here) and then `IconSplash` (the app
  icon; on the first launch a `ConsentCard` with Privacy Policy / Terms links
  and a Continue button). The game saves the acceptance via `onAccept` and
  passes `needsConsent: false` afterwards.
* `openLegalPage(LegalPage.privacy | LegalPage.terms)`: opens the URL from the
  Remote Config `data` JSON in the browser (adds `url_launcher`).

## 0.7.0

* Services from Number Sums, no visuals: `AdsManager` (when to show interstitials,
  saved level count), `AnalyticsService` (ad revenue events), `Days`/`DayLog`
  (daily challenge and streak), `KeyValueStore` (`GetStorageStore`, `MemoryStore`).

## 0.6.0

* Ads and Remote Config now match Number Sums' improved copy: `ConsentService`
  (UMP + App Tracking), `AdService` paid events (`AdRevenue`, `onPaid`),
  `updatePolicy`, `rewardedLoaded` / `canOfferReward`, interstitial retry and
  `init(gatherConsent: ...)`. `RemoteConfigService` reads cached values offline
  (`section`), fetches once per run with a real time limit.
* `BannerSlot` stops requesting ads while ads are removed.
* New: rewarded interstitial (`AdPolicy.rewardedInterstitial`,
  `showRewardedInterstitial`, ad unit id from Remote Config key `rewardedInt`)
  and `RemoteConfigService.getUpdateInfo()` (soft/force update from `update_info`).

## 0.5.0

* `AdService`: rewarded interstitial (`AdPolicy.rewardedInterstitial`,
  `showRewardedInterstitial`); unit id from Remote Config key `rewardedInt`.
* `RemoteConfigService.getUpdateInfo()`: soft/force update rule from the
  `update_info` parameter (compares versions part by part, so 1.10.0 > 1.9.0).

## 0.4.0

* `CoinChip` and `BrandTabBar` (+ `BrandTab`): the coin chip and the bottom tab bar
  the family shares. Put `BannerSlot` under the tab bar in one shell so tabs
  never rebuild the ad.

## 0.3.0

* `RemoteConfigService` and `ConnectivityService` (one `data` JSON parameter).
* `AdService` with a per-game `AdPolicy` (banner / rewarded / interstitial rules),
  Remote Config `isEnable` and ad unit ids, retry, and an `onAdShown` hook.
* `BannerSlot`: 320 × 50 banner pinned to the bottom of a screen.

## 0.2.0

* Cross Math joins the family card.

## 0.1.0

* Brand theme (palette, text styles, `buildTheme`), shared widgets, effects
  (`Entrance`, `MatchBurst`, `Confetti`, `Pulse`) and the brand family card.
