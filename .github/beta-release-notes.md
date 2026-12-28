# lara {{VERSION}} Beta (jacobyz211 fork)

**Beta warning:** This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.

## New in {{VERSION}}

- Synced to Ping-2o/lara-f2 v1.1.2 (upstream latest release): real Terminus runtime merge, Tweak Loader v1.1.0a update (PR #200), PR batch #169/#171/#173/#174/#175/#176/#177/#179/#192, fast RemoteCall foreground resume, the critical Terminus runtime gates from v1.1.1, and the v1.1.2 MTE auto-resume/init-timeout, beta-hybrid Terminus gate, wide-VA sbx and dirtyZero 27 hotfixes.
- Kept the working iOS 27 iPad Dock port from Cyanide 2.0.9:
  - Finds the active SpringBoard window scene through the app delegate, scene manager, or connected scenes instead of the removed `mainWindowScene`.
  - Supports the iOS 27 factory name `createFloatingDockControllerIfSupportedForWindowScene:`.
  - Falls back to direct controller construction with `initWithWindowScene:homeScreenContextProvider:applicationController:`.
- Kept the App Switcher Grid already-on guard: applying it again after reopening the app no longer saves the grid method as the original, and it no longer conflicts with iPad Dock.
- Kept all upstream lara v1.1.2 features and tweaks enabled.
- Fixed the upstream build break on Xcode 26.6: the Terminus runtime now uses the iOS 27 kernel `HOST_VM_INFO64` word count (0x68 words / 0x1a0 bytes) instead of the smaller iPhoneOS 26.5 SDK struct size, so `terminus_bulk.m` and `terminus_ane_read.m` compile again.
- CI now prints full xcodebuild errors and keeps `build/xcodebuild.log` when the build fails.
- Added automatic unsigned arm64e IPA builds and versioned beta releases on every push to `main`.

## Known issue

- Axon Lite only ticks while lara stays in the foreground. When you leave lara to open Notification Center, lara shuts down its SpringBoard connection (a safety fix for force-quit reboots), so the Axon Lite bar can stay on screen but taps do nothing and notifications are not filtered. This build does not change that behavior yet.

## Build details

- Version: {{VERSION}}
- Build: {{BUILD}}
- Type: unsigned IPA (`arm64e`, entitlements embedded with ldid)
- Install: sideload with Feather, Sideloadly, or AltStore
- Base: lara-f2 v1.1.2

## Notes

- This build has not been tested on every device and iOS 27 build.
- iPad Dock and App Switcher Grid are SpringBoard session tweaks; respring or Clean Up restores the stock Dock and switcher.
- Please report bugs with a full lara log.
