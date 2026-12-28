# lara {{VERSION}} Beta (jacobyz211 fork)

**Beta warning:** This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.

## New in {{VERSION}}

- Rebased on Ping-2o/lara-f2 v1.1.0a (upstream latest build), so it has all new lara features: Terminus runtime wiring, sealed templates, 18-template catalog, MTE ANE-direct fallback, vnode/VFS hardening, and the new system tweak menus.
- Ported the working iOS 27 iPad Dock from the Cyanide 2.0.9 fork:
  - Finds the active SpringBoard window scene through the app delegate, scene manager, or connected scenes instead of the removed `mainWindowScene`.
  - Supports the iOS 27 factory name `createFloatingDockControllerIfSupportedForWindowScene:`.
  - Falls back to direct controller construction with `initWithWindowScene:homeScreenContextProvider:applicationController:`.
- Ported the App Switcher Grid already-on guard from Cyanide Beta 3: applying it again after reopening the app no longer saves the grid method as the original, and it no longer conflicts with iPad Dock.
- Kept all lara v1.1.0a features and tweaks enabled.
- Added automatic unsigned arm64e IPA builds and versioned beta releases on every push to `main`.

## Build details

- Version: {{VERSION}}
- Build: {{BUILD}}
- Type: unsigned IPA (`arm64e`, entitlements embedded with ldid)
- Install: sideload with Feather, Sideloadly, or AltStore
- Base: lara-f2 v1.1.0a

## Notes

- This build has not been tested on every device and iOS 27 build.
- iPad Dock and App Switcher Grid are SpringBoard session tweaks; resepring or Clean Up restores the stock Dock and switcher.
- Please report bugs with a full lara log.
