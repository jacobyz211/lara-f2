# lara {{VERSION}} Beta (jacobyz211 fork)

**Beta warning:** This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.

## New in {{VERSION}}

- Merged upstream lara `v2.0.2-terminus` beta (experimental branch `terminus-only`):
  - Terminus core adapted from Cyanide beta-5 (same core family as Cyanide 2.0.9 / 2.0.25).
  - iPhone 18 (A19 Pro) wide-VA / MTE fixes (v2.0.1-terminus): fixes Initialize System failures and socket setup on iOS 27.0.1 builds like 24A446.
  - 20-second RemoteCall initialization watchdog.
  - Backgrounding now stops the Terminus runtime cleanly and foreground restores it over the cached context.
  - Kernelcache download UI was removed upstream in this branch.
- Dynamic Stage Lite / Stage Strip: ported the current Cyanide `stagestrip.m`, which adds the iOS 27 fixes missing from lara's older port:
  - App launch from the picker now falls back to `SBSLaunchApplicationWithIdentifier` on the main thread and to a foreground launch when the SpringBoard scene call fails.
  - Scene manager lookup now falls back to the app delegate / `UIApplication` connected scenes when `SBSceneManagerCoordinator` fails.
  - Faster `externalApplicationSceneHandlesForBundleIdentifiers:` scene lookup.
  - The picker cog now opens lara itself (`com.roooot.lara`) as the "self" app.
- dirtyZero "Hide Dock Background" on iOS 26/27:
  - Old file zeroing does not change the Liquid Glass Dock on iOS 26/27, so it now applies the SpringBoard Tools Dock material "Disabled" in SpringBoard memory (no respring needed; a respring restores the stock Dock).
  - Tweak range raised to iOS 26.9 (also shows on iOS 27).
  - Older iOS versions still use the original file zeroing.
- App Switcher Grid:
  - The Applying tab "Enable Grid App Switcher" button now uses the Cyanide port (`ch_appswitchergrid_apply` / `stop`) and binds the SpringBoard session first, same as the Cyanide Home view.
  - `[ASG]` debug log lines are now written to the lara log.
- Axon Lite background hold:
  - While Axon Lite runs, lara now keeps its SpringBoard RemoteCall and Terminus carrier alive in the background, including when Notification Center or Control Center makes the app inactive. The polling loop no longer gets torn down when you pull down Notification Center.
  - Uses a looping silent audio session (same method as Cyanide's DSKeepAlive) so iOS keeps lara running in the background.
  - Stopping Axon Lite restores the normal background teardown.
  - **Warning:** force-quitting lara while Axon Lite runs keeps the exploit runtime active in the background; stop Axon Lite before killing the app.
- Kept the fork features: iPad Dock port, App Switcher Grid already-on guard, Xcode 26.6 build fix (the new core already uses the iOS 27 `HOST_VM_INFO64` layout), CI full error logs, and automatic versioned beta releases.
- Version bump to 2.0.2.1 (build 51).

## Known issue

- App Switcher Grid: the port code and the Cyanide source are identical. If the grid still shows no apps on your device, check the lara log for `[ASG]` lines and share them. The new Terminus core may change this behavior.

## Build details

- Version: {{VERSION}}
- Build: {{BUILD}}
- Type: unsigned IPA (`arm64e`, entitlements embedded with ldid)
- Install: sideload with Feather, Sideloadly, or AltStore
- Base: lara-f2 v2.0.2-terminus beta

## Notes

- This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.
- Source changes in this fork are kept in the commit log.
