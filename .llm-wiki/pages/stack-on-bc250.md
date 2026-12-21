---
updated: 2026-12-20
tags: [bc250, steamvr, proton, elite, vivecraft]
---
# The host VR stack (BC-250)

- SteamVR (Linux, appid 250820) + SteamVR-OpenHMD driver + OpenHMD DK2.
- Elite Dangerous: **no native Linux client** — Windows version via **Proton**
  (ProtonDB gold, 1028 reports). VR toggled in-game. Install via Steam (Proton).
- Minecraft Java VR: **Vivecraft** (vivecraft.org) — needs a Java license;
  OpenVR → works with any SteamVR HMD. Friendliest first VR session.
- Display chain: BC-250 DP → DP-HDMI adapter → DK2 (see [dk2-hardware](dk2-hardware.md)).
- Performance baseline: ~6.1 TFLOPS iGPU; DK2-era demos ran on a GTX 580
  (1.58 TFLOPS) — GPU headroom ~4x; CPU single-thread is the limiter class.
- Guardrails: supervised sessions only; BC-250 wedge history (see the BC-250
  repo wiki: .llm-wiki/pages/gpu-compute.md).
- Automation lives in the BC-250 repo: `vr/` phase scripts + `vr/vr-wizard.sh`.


## The DK2 display saga (2026-12-17 → 12-20) — what we learned, in order
1. **kwin held DP-1 disabled** (stale Lenovo config: 2560x1440 CVT mode + its
   EDID hash, mismatched against the DK2's OVR EDID). kwin rewrites
   kwinoutputconfig.json from memory on output changes → live edits clobber.
2. **The compositor doesn't need kwin.** SteamVR's vrcompositor takes the
   display directly via DRM (DP-1 went enabled/On during Dec-17 SteamVR runs).
   The kwin fight was solving the wrong problem.
3. **The AC adapter was the real missing piece.** The DK2 control box needs
   external power for the PANEL; USB alone sustains the front LED + the EDID
   controller. Every successful modeset still showed black glass until the
   adapter was plugged in (2026-12-20).
4. **vrmonitor SIGSEGV fully diagnosed**: Qt 5.15.2 (Sniper runtime, bundled)
   + OpenSSL 4.0.4 (Fedora 45) → QSslCertificate::fromPath/fromData crash in
   libQt5Network's cert parsing. Backtrace: docs/recon/vrmonitor-segv-backtrace.txt.
   FIX shipped: `vr/patch-sniper-qt.sh` (bc250 repo) — symbol-driven,
   reversible binary stub of the three crash entry points; vrmonitor survived
   whole sessions afterwards. Workarounds that FAILED: empty CA store, dead
   proxy, LD_PRELOAD stubs (internal calls are hidden-visibility).
5. **The monitor IPC protocol**: vrserver announces on the control file with
   the literal 5-byte ASCII magic **`WRYYY`**; the file is a regular file, and
   appending the magic back does NOT attach a monitor (fixed-offset/length
   protocol — REA target). The control file disappears after handshake = a
   bootstrap token; the real channel is elsewhere.
6. **vrcompositor instant-exit** (Dec 20): the compositor process died 0.2 s
   into the session — it needs a DISPLAY to lease and kwin did not enumerate
   DP-1 at all (post-HPD-wedge). No enumeration → nothing to lease → "failed
   to connect to headset display".
7. **The wedge ban**: two hard system wedges (SSH included) came from kwin
   output surgery; DP-1 hotplug (HPD) was left dead at the driver level
   (physical replug = zero kernel events). Full power cycle is the only cure.
   All kwin/DRM manipulation on the BC-250 is BANNED (see the bc250 repo's
   wiki, gpu-compute page).
8. **Current state (2026-12-20 night)**: config clean (stale entry removed ✓),
   adapter powering the panel ✓, USB/OpenHMD path healthy ✓ (driver binds the
   HMD), vrmonitor patched ✓. Remaining: power-cycle the BC-250 to clear HPD,
   then launch SteamVR and watch the compositor lease the (now-powered) panel.
   Tools ready: `vr/enable-dk2-output.sh` (EDID-conditional config patch —
   use only if kwin ever needs DP-1 again), `vr/display-watch.sh` (DRM event
   logger), `vr/patch-sniper-qt.sh`.
