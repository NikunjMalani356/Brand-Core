# Vayro game checklist

For every new game in the family (Math Solitaire, Number Match, Cross Math, Math Sort Tube...).
Tick items in the game's own PR or issue; this file is the master list.
Reference games: `math-solitaire-cards`, `Number-Match`.

## 1. Plan
- [ ] Compare 3-5 top competitors (store rating, reviews, monetization, what players complain about).
- [ ] Pick the twist that none of them has; write it as one promise for the store listing.
- [ ] Choose the name and the package ID `com.vayro.<name>` (same ID on Android and iOS).

## 2. Development
- [ ] Create the Flutter app from the Number Match layout (`lib/game`, `lib/screens`, `lib/services`, `lib/ui`).
- [ ] **Create the Firebase project `vayro-<name>`** (console or `firebase projects:create`).
  - [ ] Add the Android app and the iOS app with the package ID.
  - [ ] Run `flutterfire configure`; commit `firebase.json`, `.firebaserc`, `lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`.
  - [ ] Turn on Analytics and Remote Config; publish `remoteconfig.template.json` (one `data` JSON: `ads`, `privacy`, `terms`).
  - [ ] Firestore only if the game needs it (`firestore.rules`, `firestore.indexes.json`).
- [ ] Add `brand_core` as a git dependency (pin a tag, or a commit while testing).
- [ ] Use Brand-Core for the shared parts, do not copy them: `HomeShell` / `HomeLayout`, `DailyChallengesPage`, `showBrandSettings`, `PictureAlbumPage`, `BrandSplash`, `FamilyGamesCard`, `AdService`.
- [ ] Add the game to `familyGames` in Brand-Core, then bump the `brand_core` pin in the other games.
- [ ] Pre-built boards or levels ship in `assets/` and are checked by a validate tool (fair and solvable).
- [ ] Tests pass: rules, solver or fairness check, first-launch tutorial, one level through the UI, daily scoring.

## 3. Brand and store assets
- [ ] App icon in `assets/icon/`, then `dart run flutter_launcher_icons`; Play Store icon workflow.
- [ ] "Vayro Games" splash and first-launch Privacy / Terms dialog work (URLs in Remote Config).
- [ ] Privacy policy and Terms pages are live and the URLs are in Remote Config.
- [ ] Screenshots (phone, and tablet if offered) and a short video if time allows.
- [ ] Store listing text in `docs/store_listing.md` (short, long, promises).
- [ ] Content rating, Data safety (Play) and App Privacy (App Store) forms.

## 4. Ads and purchases
- [ ] Create the AdMob app and ad units (banner, interstitial, rewarded); replace TEST ids in `AndroidManifest.xml`, `Info.plist` and Remote Config `data.ads`.
- [ ] Ads only between games, no banner in play; check `AdPolicy`.
- [ ] Remove Ads in-app purchase created in Play Console and App Store Connect; restore purchases works.
- [ ] `app-ads.txt` on the developer website.
- [ ] Consent (UMP / ATT) flow tested.

## 5. Release setup
- [ ] Create the app `com.vayro.<name>` in Play Console and App Store Connect.
- [ ] Upload keystore; add repository secrets: `BRAND_CORE_TOKEN`, `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`, `SERVICE_ACCOUNT_JSON`, `APPSTORE_KEY_ID`, `APPSTORE_ISSUER_ID`, `APPSTORE_P8`.
- [ ] Run the "Android Release" (Play internal track) and "iOS Release" (TestFlight) workflows once.
- [ ] Link Google Analytics to the Firebase project and confirm events arrive.
- [ ] Add store links of the other family games in Settings.

## 6. Before going public
- [ ] Test on a real low-end Android phone and one iPhone (no crash, no ANR, fonts load, offline start works).
- [ ] Real ad ids live; check one ad of each type.
- [ ] Brand-Core version tag is on GitHub (tags are created on GitHub by hand, not from automation) and the game pins that tag.
- [ ] Version and build number bumped; release notes written.
- [ ] Roll out: internal, closed test (Play requires testers for new personal accounts), then production.

## 7. After launch
- [ ] Watch crash-free rate, retention day 1 / 7, ad revenue per user.
- [ ] Answer reviews; fix the top complaint first.
- [ ] Update `familyGames` links in all games once the store URLs exist.
