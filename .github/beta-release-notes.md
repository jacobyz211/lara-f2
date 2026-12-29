# lara {{VERSION}} Beta (jacobyz211 fork)

**Beta warning:** This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.

## New in {{VERSION}}

- dirtyZero "Hide Dock Background" (iOS 27):
  - Fixed the bug where hiding the Dock background also hid the Dock apps. iOS 27's `SBDockView` puts the Dock icons inside its glass view. The tweak now swaps that glass view for a plain `UIView`, moves the icons into it, and keeps iOS from painting the glass again on light/dark changes (same fix as Cyanide beta-5).
  - Removed `setBackgroundAlpha:` and the direct hide of the whole `backgroundView`. These were what made the entire Dock disappear and caused the `RemoteCall broken at objc_msgSend` error.
  - Applying "Visible" restores Apple's glass in the same SpringBoard session. iPad floating Dock still hides its platter and shadow.
- New: Pullover Lite (Home / SpringBoard / Lock Screen → Pullover Lite):
  - Swipe in from the side edge of the screen to pull over a panel with up to 4 chosen apps. Tap an app to open it.
  - Left-handed mode moves the panel and edge swipe to the right edge.
  - No bottom dot or handle. Stop removes both overlay windows; respring also removes them.
  - The edge strip is a small overlay and can block an edge swipe on that side while it is active.
- Tweak Loader Cylinder: softened the curve so icons keep their normal size and stay closer to the screen (less tiny / pushed away).
- App Switcher Grid: no code change. Its app cards should be checked again after the Dock fix, because the broken Dock hide ran in the same SpringBoard session.
- Kept the fork features: iPad Dock port, App Switcher Grid guard, Xcode 26.6 build fix, CI full error logs, and automatic versioned beta releases.
- Version bump to 2.0.4.2 (build 54).

## Not changed / still unconfirmed

- Axon Lite: the bar still installs but taps do nothing and notifications are not grouped on iOS 27 in the last test. No fix in this build; needs `[AXONLITE]` log lines or an on-device test.
- Dynamic Stage Lite: still the upstream Cyanide stage engine. The last test made the screen dim and become unresponsive; no fix in this build. Stop it before leaving lara and respring/reboot if it hangs.
- Tweak Loader IconShapes: corner radius is still not applied in SpringBoard; icon size and hide labels use the existing layout paths.
- Pullover Lite opens apps in the foreground. It does not host floating app windows like PulloverPro.
- Hide Dock Background, Pullover Lite, and the Cylinder change are built but not tested on a device in this release.

## Build details

- Version: {{VERSION}}
- Build: {{BUILD}}
- Type: unsigned IPA (`arm64e`, entitlements embedded with ldid)
- Install: sideload with Feather, Sideloadly, or AltStore
- Base: lara-f2 v2.0.4-terminus beta

## Notes

- This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.
- Source changes in this fork are kept in the commit log.
