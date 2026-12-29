---
updated: 2026-12-29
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


## FIRST LIGHT + the encoder barrier (2026-12-27) — the display saga, final form
**The panel LIT for the first time**: a weston desktop rendered on the DK2 at
its native 1080x1920@75. The recipe:
1. Stop the desktop: `sudo systemctl stop plasmalogin` (kwin exits, releases
   DRM master; the DRM-device ACLs are revoked with it — restore with
   `sudo setfacl -m u:c:rw- /dev/dri/card1 /dev/dri/renderD128`)
2. Run **seatd** for device access: `sudo systemctl start seatd` +
   `sudo seatd -g c &` (libseat needs a seat: logind requires a seat session,
   which a headless box doesn't have — seatd fills that role)
3. `weston --backend=drm-backend.so` — **weston drives non-desktop connectors
   as normal outputs** (kwin EXCLUDES them entirely; config entries, hash
   matching, nothing forces kwin — three separate fabrication attempts failed)
4. The DK2 becomes a wl_output at the native mode → the panel shows the
   weston desktop

**The compositor still cannot start under weston**: the lease search returns
nil → `VRInitError_Compositor_CannotDRMLeaseDisplay`. Weston 15 does not
advertise `wp_drm_lease_device_v1` (verified via wayland-info).

**And weston's enable is cosmetic**: weston believes DP-1 is enabled but the
kernel says disabled/Off — the modeset failed silently. Root cause:
**DP-1 has no valid encoder** (`drm_info`: Encoders {0}, vs {1} on the
healthy DP-2). No encoder = no display pipeline: kwin correctly skips it,
weston's modeset fails, a lease has nothing to hand out. Correlates with the
amdgpu `Failed to clear hpd(rx)` init errors — the same init pass allocates
HPD + encoder resources.

**The per-boot variance hypothesis**: the Dec-17 compositor transiently
modeset the panel (1.7 s life, then exit — vrserver.previous.txt proves the
compositor ALWAYS failed; the panel light was never a stable session). So the
encoder allocation is FLAKY per boot → **the reboot lottery**: after each
boot check `drm_info` — if DP-1's Encoders show a non-zero id, weston's
output will work and the lease may too.

**Infra lessons (the cost of this saga)**:
- Steam's scout runtime SDL has NO kmsdrm driver (0 string refs; the host SDL
  has 5) — the compositor's SDL direct-mode can't use the DRM path from the
  runtime. LD_PRELOAD of the host SDL is scrubbed/mismatched (32-bit helpers
  error; the preload path is unreliable).
- The vrmonitor GUI crashes: SIGABRT (Qt-wayland vs weston 15), SIGFPE
  (Xvfb + kmsdrm-preload env). The monitor UI needs its own display (Xvfb)
  while the compositor owns the real one.
- The DRM-device ACLs are revoked by logind when the session stops — every
  headless DRM launch needs the setfacl first.
- The hpd(rx) errors are a CONSTANT (8 per boot since Dec-13, including the
  Dec-17 working boot) — not the regression; the encoder allocation is.

**Tools built**: vr/patch-kwin-config.sh (the unlock→patch→lock→restart
sequence with the chattr immutability against kwin's exit-save clobber),
vr/set-dk2-config.sh (the entry-add variant). The kwin path is DEAD (the
non-desktop exclusion is absolute); weston + seatd is the display stack.

## The DP-1 output is dead at the hardware level (2026-12-29) — the adapter exonerated
The decisive isolation test: the monitor connected DIRECTLY to the PC's
DisplayPort (no adapter) → standby, no signal, on every input. Combined with
the earlier HDMI-adapter failure, the DP-1 output is dead for EVERYTHING:
- The AUX channel works (EDID reads, detection state, the DDC link alive)
- The main link never trains (no signal on any sink, any adapter, any cable)
- The HPD interrupts are dead (replugs produce zero kernel events)
- The encoder allocation fails every boot (drm_info Encoders {0}; verified
  identical on kernels 7.3.8 AND 7.3.9 — the kernel-update theory eliminated)
- The non-desktop flag tracks the connector state (1 with the DK2, per the
  DPCD/sink identity) — a symptom, not the cause
- The full AC-unplug power drain does NOT clear it (the ritual tested twice)
- The wedges: two parity-error hard hangs (Dec 20, Dec 29 — the second from
  the amdgpu module unload attempt, which HUNG the system and is now BANNED:
  the amdgpu display teardown deadlocks on this broken state)

**Suspect: the GPU's DP-1 display pipeline hardware, damaged by the parity
wedges.** Everything driver-side has been exhausted. Remaining software
tests: the amdgpu.dcdebugmask boot param (the PSR/self-refresh disable), the
module reload (high hang risk). If both fail: the DK2 on this GPU requires
hardware repair or a different display path.

**Side note**: the physical mouse on the BC-250 moves the RDP session's
cursor — the krfb session grabs the local evdev inputs (a virtual-monitor
setup quirk, harmless).
