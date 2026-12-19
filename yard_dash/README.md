# Yard Dash — by TrueReality Games

A Jamaican-flavored endless runner for Android, built with Flutter + Flame
(based on the Flutter Casual Games Toolkit `templates/endless_runner`).

Dash through a colorful yard and market street, jump the crates, coconuts and
fruit baskets, and grab as many mangoes as you can.

- **Package id:** `com.truerealitygames.yarddash`
- **App label:** Yard Dash

## Gameplay

- Tap anywhere **above** the runner to jump in that direction.
- Collect **mangoes**. Reach a level's mango target to clear it and unlock the
  next level.
- Hit an obstacle and the run is over ("Bumped!") — run again or pick a level.
- **High score** = most mangoes in one run, saved on the device and shown on
  the main menu, in-game and on the end-of-run dialogs.

| # | Level           | Target      | Notes                         |
|---|-----------------|-------------|-------------------------------|
| 1 | Front Yard      | 5 mangoes   | slow, no tall crate stacks    |
| 2 | Lane Way        | 8 mangoes   | faster                        |
| 3 | Market Street   | 12 mangoes  | tall crate stacks appear      |
| 4 | Coronation Rush | 16 mangoes  | faster, more obstacles        |
| 5 | Mango Season    | endless     | no finish line — chase scores |

## Monetization — where to swap IDs

All IDs are Google's official **TEST** IDs right now. Swap them in **one**
place before release: **`lib/config.dart`** — the AdMob **App ID**
(`admobAppId`, the one containing `~`), the banner and interstitial ad unit
IDs, the interstitial frequency cap, and the in-app product id (`remove_ads`).
`android/app/build.gradle.kts` reads `admobAppId` out of `lib/config.dart` at
build time and injects it into `AndroidManifest.xml`.

Then in Google Play Console create a **one-time (non-consumable) in-app
product** with id `remove_ads`.

- Banner ads: main menu and level select (`lib/ads/banner_ad_widget.dart`).
- Interstitial: only between runs, at most once every 3 finished runs, never
  within 90 s of the last one, never in the first 2 runs of a session
  (`lib/ads/ads_controller.dart`).
- Remove ads: Settings → "Remove ads" / "Restore purchases"
  (`lib/in_app_purchase/purchase_controller.dart`).

> Consent: the app calls Google's User Messaging Platform on start-up. Create
> a GDPR message in AdMob → Privacy & messaging before going live so EEA/UK
> users see the consent form.

## Build

```bash
flutter pub get
flutter analyze
flutter build appbundle --release  # .aab for Google Play
flutter build apk --release        # signed APK for sideload testing
```

Release signing reads `android/key.properties` (or the file named by env var
`YARD_DASH_KEY_PROPERTIES`) with keys `storePassword`, `keyPassword`,
`keyAlias`, `storeFile`. Keystores and `key.properties` are git-ignored and
must never be committed. Without that file, release builds fall back to debug
signing and cannot be uploaded to Google Play.

Version comes from `pubspec.yaml` (`version: 1.0.0+1` → versionName 1.0.0,
versionCode 1). targetSdk/compileSdk = 36.

## Privacy

See [PRIVACY.md](PRIVACY.md). Host it on a public URL (e.g. GitHub Pages or a
Google Site) and paste that URL into Play Console → App content → Privacy
policy.

## Credits

Based on the Flutter `endless_runner` template (BSD-3, The Flutter Authors).
Font: Press Start 2P (OFL). Music/SFX: see `assets/music/CREDITS.TXT` and
`assets/sfx/README.md`. Sprites and scenery recolored/redrawn for Yard Dash.
