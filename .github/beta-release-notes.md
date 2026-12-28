# lara {{VERSION}} Beta (jacobyz211 fork)

**Beta warning:** This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.

## New in {{VERSION}}

- Merged upstream lara `v2.0.4-terminus` (includes `v2.0.3-terminus`):
  - MTE `aned` panic fix for iPhone 18,3 / iOS 27.0.1 (24A446): on MTE hardware the default is now the MTE-safe socket carrier only, and the ANE engine `pipe_count` is patched so `aned` does not crash on ANE teardown. This targets the lag, freeze and reboot seen after running Dynamic Stage Lite on iPhone 18,3 / 24A446.
  - Hybrid smart port: 39-bit classic v1.1.3 batch path plus 42-bit/MTE path, with the audit 190 P0/P1 fixes (exact-write helpers, bounded cleanup, safer lifecycle resume).
  - Foreground resume now always runs off-main with generation checks.
  - Removed the dead legacy Duo overlay files (`terminus_remote_call.*`, `terminus_worker_io.*`).
- Dynamic Stage Lite:
  - Apply and Stop now hold lara's RemoteCall operation gate, so going inactive or to the background during install/stop can no longer destroy the RemoteCall session and Terminus carrier mid-call.
  - While Dynamic Stage Lite runs, lara keeps its SpringBoard RemoteCall and Terminus carrier alive in the background with a silent audio session (same method as Axon Lite / Cyanide Keep Alive), so the picker and floating windows keep working when you leave lara.
  - If the background hold is not active, the Stage Lite control loop is stopped before background teardown.
  - **Warning:** force-quitting lara while Dynamic Stage Lite runs keeps the exploit runtime active in the background; stop Dynamic Stage Lite before killing the app.
- dirtyZero "Hide Dock Background" on iOS 26/27:
  - The Dock background view on iOS 26/27 is not an `MTMaterialView` (Liquid Glass wraps it in `SBHomeScreenMaterialView`), so the previous SpringBoard Tools Dock material path found nothing.
  - Now hides `SBDockView.backgroundView` directly, sets `backgroundAlpha` to 0 (so SpringBoard's own fade still works), and hides the iPad floating Dock platter/shadow. Applying Visible / Color restores it.
  - If the Dock view cannot be found, the alert now shows the real reason instead of a false success.
- Kept the fork features: iPad Dock port, App Switcher Grid already-on guard, Axon Lite background hold, Xcode 26.6 build fix, CI full error logs, and automatic versioned beta releases.
- Version bump to 2.0.4.1 (build 53).

## Known limitation

- App Switcher Grid uses the same `switcherStyle` method swap as Cyanide. The grid layout and swipe animation are Apple's own iPad-style switcher on iPhone; lara does not change the swipe physics or the app snapshot/reload flash.

## Build details

- Version: {{VERSION}}
- Build: {{BUILD}}
- Type: unsigned IPA (`arm64e`, entitlements embedded with ldid)
- Install: sideload with Feather, Sideloadly, or AltStore
- Base: lara-f2 v2.0.4-terminus beta

## Notes

- This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.
- Source changes in this fork are kept in the commit log.
