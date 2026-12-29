# lara {{VERSION}} Beta (jacobyz211 fork)

**Beta warning:** This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.

## New in {{VERSION}}

- DirtyZero "Hide Dock Background": unchanged from 2.0.4.2 (the iOS 27 glass-view replacement that keeps Dock apps visible). Reported working on iPhone 18,3 / iOS 27.
- Pullover Lite (reworked):
  - The app list still opens from the edge swipe (left edge, or right edge in left-handed mode).
  - Tapping an app now asks lara's background helper to host that app's real scene in a small floating window over the current app. It no longer calls `openApplicationWithBundleID:`, which was what launched the app full screen and froze SpringBoard for a moment.
  - If the app is not running, Pullover Lite tries a background (suspended) launch only. It does not fall back to a full-screen launch. If iOS refuses the background launch, the app does not open in the floating window.
  - The floating window has a close button. The app list panel can be opened again to switch to another chosen app.
  - While Pullover Lite runs, lara keeps its SpringBoard connection alive in the background. Stop Pullover Lite before force-quitting lara.
  - The thin edge strip can block that edge swipe in apps while Pullover Lite is active.
  - **Not tested on a device.**
- Gravity Lite (Tweak Loader): replaced the iOS 27 snapshot / `UIDynamicAnimator` path with a light additive icon-layer dip animation. It no longer snapshots icons, hides the real icons, or runs UIKit dynamics, so it should stop the missing-icons, lag, freeze, and reboot issue. **Not tested on a device.**
- Cylinder (Tweak Loader): tuned between the old too-strong curve and the 2.0.4.2 no-op curve (`scale >= 0.94`, stronger rotation and perspective). **Not tested on a device.**
- App Switcher Grid: the stock `switcherStyle` implementation is now saved in SpringBoard memory, so Restore Stock Switcher still works after lara restarts. No change to the grid patch itself; the empty-grid report is not reproduced or fixed here.
- RemoteCall customizer Home Screen Grid: fixed the Dock model using the Home Screen row count. That put multiple rows into the Dock and made Dock icons overlap when you changed Home Screen columns/rows. The Dock now keeps its own one row and only takes the new column count.
- Version bump to 2.0.4.4 (build 56).

## Still not fixed / not confirmed

- Axon Lite: unchanged. Bar installs, but taps and notification grouping are still not fixed.
- Dynamic Stage Lite: unchanged. The stage engine and its snapshot path are still the same.
- Tweak Loader IconShapes: corner radius is still not applied in SpringBoard.
- App Switcher Grid: if the grid shows no app cards, tap Restore Stock Switcher, respring, then Enable Grid App Switcher again. The empty-grid cause is not known.
- Pullover Lite, Gravity Lite, and the Cylinder tune were built but not tested on a device in this release.

## Build details

- Version: {{VERSION}}
- Build: {{BUILD}}
- Type: unsigned IPA (`arm64e`, entitlements embedded with ldid)
- Install: sideload with Feather, Sideloadly, or AltStore
- Base: lara-f2 v2.0.4-terminus beta

## Notes

- This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.
- Source changes in this fork are kept in the commit log.
