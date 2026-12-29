# Wiki log (append-only)

## [2026-12-10] create | wiki bootstrap
Seeded from the planning session: API generations, prior art, DK2 hardware,
corpus, host stack. Full design in docs/PLAN.md.

## [2026-12-10] policy | wiki + skill capture after every completed work unit
Owner directive: knowledge bases update after each completed unit of work that
yields durable knowledge; new validated capabilities become repo skills
(.agents/skills/). Applies to this repo and the BC-250 repo.
## [2026-12-14] milestone | PHASE 4 PASSED — DK2 tracking verified on the BC-250
openhmd_simple_example streams live rotation quaternions from the DK2 IMU
(owner-verified: values respond to headset movement — quat ≈ (0.014, 0.232,
0.011, 0.972) at rest, live deltas). position vec = 0 is expected without the
camera actively tracking. The no-root build recipe (pip meson + RPM-extracted
libusb/hidapi + CPATH/LIBRARY_PATH + pc libdir fixes to /lib64) is proven
end-to-end: udev uaccess rules → user-space USB → OpenHMD DK2 driver → live
data. Phase 4 gate CLEARED. Next: SteamVR install (Steam GUI login),
driver registration, HDMI connect, DRM-lease direct mode.
## [2026-12-14] milestone | DK2 OPENED in user space — full USB chain verified
openhmd_simple_example enumerates the real hardware: 'product: Rift (DK2)' +
'positional tracking: yes' capability. udev uaccess rules work as designed.
Position vec still zero — camera aiming/lighting (LED strip must face camera,
0.5-1.5 m) or deeper OpenHMD camera-path debugging later; NOT blocking (Elite
seated is rotation-dominant). SteamVR next: user GUI install (steamcmd
anonymous rejected), then driver registration, HDMI connect, DRM lease.
## [2026-12-17] finding | SteamVR vrmonitor SIGSEGV fully diagnosed — Qt 5.15.2 + OpenSSL 4 incompatibility
The vrmonitor UI binary crashes reproducibly (SIGSEGV, ~5-60 s after launch) in
QSslCertificate::fromPath/fromData (libQt5Network, Qt 5.15.2 from the Steam
Sniper runtime) — the SSL certificate parsing calls into the system OpenSSL
(Fedora 45 ships **OpenSSL 4.0.4**; Qt 5.15.2's incomplete OpenSSL 3/4 support
crashes in the cert-parse internals at libQt5Network+0x1003c1). The backtrace
is archived (docs/recon/vrmonitor-segv-backtrace.txt).

Workarounds attempted and failed: empty CA store (faster crash), dead proxy
(faster crash), LD_PRELOAD fromPath/fromData stubs (the internal calls are not
interposable — hidden visibility), the binary patch of fromPath/fromData
(the crash path bypasses them via the deeper internal call).

vrserver itself (the compositor + drivers + the DK2 panel) works: the panel
was DRIVEN (enabled/On) during the vrmonitor sessions. The blocker is only the
vrmonitor lifecycle (SteamVR exits when the monitor dies).

Remaining paths (next session):
1. The IPC-hold workaround: vrserver -waitformonitor + a minimal client holding
   the IPC control file (the monitor protocol needs REA reverse engineering —
   the REA use case from the plan).
2. The SteamVR GitHub issue: vrmonitor SIGSEGV in QSslCertificate with
   OpenSSL 4 (Fedora 45) — the upstream fix.
3. The LD_PRELOAD of a full patched libQt5Network copy (the internal-call
   visibility problem needs solving first).
4. The iMac reference rig validates the DK2 meanwhile.
## [2026-12-17] finding | IPC control-file protocol: vrserver announces with ASCII "WRYYY"
vrserver -waitformonitor -ipccontrolfilepath FILE writes the 5-byte literal
"WRYYY" to the control file and waits (~15-60 s timeout observed, variable).
The control file is a REGULAR file (not a socket).

Probes that FAILED to keep vrserver alive:
- Appending "WRYYY" back to the file (content became WRYYYWRYYY) — vrserver
  still exited in its timeout window. The protocol is probably fixed-offset/
  memory-mapped or length-prefixed, not append-based.

Observation constraints:
- strace is NOT installed on bc250a — live syscall capture of the monitor's
  file writes needs `sudo dnf install -y strace` (owner approval pending).
- The vrmonitor now crashes < 5 s after launch (the Qt cert-patch neutralized
  fromPath/fromData, but a second crash path exists via the QSslConfiguration
  constructor's default certificate loading), so userspace polling of the IPC
  file during a real monitor run keeps missing the window.

Next steps:
1. REA static analysis of vrmonitor/vrserver around the control-file
   open/read/write sites — find the message framing (offsets, lengths,
   expected reply magic). This is the REA use case from the plan.
2. Or: sudo dnf install strace, then strace -f -e trace=openat,read,write
   the real vrmonitor to capture the exact protocol exchange.
3. The binary patch lives in the bc250 repo (vr/patch-sniper-qt.sh,
   symbol-driven + reversible) and is captured by backup-repo-config.sh.
## [2026-12-20] finding | DK2 panel power + compositor-direct display path
The control box requires its AC adapter for the panel (USB = LED+EDID only).
The compositor does not need kwin — it leases the display directly. The kwin
config fight was the wrong problem; two hard wedges (parity-error signature)
banned all kwin/DRM surgery on the BC-250. HPD left dead at driver level;
power-cycle ritual pending. OpenHMD USB path verified healthy; the SteamVR
driver binds the HMD; vrcompositor exits instantly only because there is no
display to lease while HPD is wedged.

## [2026-12-20] tooling | patch-sniper-qt.sh + enable-dk2-output.sh + display-watch.sh
vrmonitor's Qt 5.15.2 + OpenSSL 4 cert-parse crash: symbol-driven binary patch
(readelf-resolved, reversible, no sudo) — vrmonitor survived full sessions
after. enable-dk2-output.sh: EDID-conditional kwin config patch with a
systemd-unit stop/start and 3-cycle retry (kept for reference; kwin surgery
now banned). display-watch.sh: DRM connector event logger.

## [2026-12-20] wiki | legacy double-bracket links → real markdown links (both repos)
The index/pages used name (markdown link) syntax that no renderer linkifies. Migrated to
standard markdown links; lint-wiki.py updated in both repos to validate the
new format (and to fail on any [[...]] regression).
## [2026-12-27] milestone | FIRST LIGHT — the DK2 panel displays (weston)
Weston (seatd + drm-backend) drives the non-desktop DK2 connector as a normal
output — the panel lit with the weston desktop at 1080x1920@75. kwin's
non-desktop exclusion is absolute (three config-fabrication attempts failed —
the edidHash matching is a dead end). The SteamVR compositor still exits:
weston 15 doesn't advertise the DRM lease manager, and weston's own enable is
cosmetic — DP-1 has NO valid encoder (drm_info Encoders {0}), so no modeset
is possible. Per-boot variance hypothesis: the Dec-17 compositor transiently
modeset the panel, so the encoder allocation is flaky — the reboot lottery
(drm_info Encoders check per boot) is the active experiment. Wiki + tools
updated (patch-kwin-config.sh, the weston/seatd recipe).
## [2026-12-29] finding | the DP-1 output is dead at the hardware level
The adapter-isolation test: the monitor direct on DisplayPort (no adapter) →
no signal. The GPU's DP-1 is dead for every sink/cable/adapter combination.
The AUX works; the main link, HPD, and encoder allocation are broken. The
parity wedges (Dec 20, Dec 29) are the prime suspect for the hardware-level
damage. The amdgpu module unload HANGS the system (banned). The remaining
software tests: the dcdebugmask boot param, a supervised module reload.
