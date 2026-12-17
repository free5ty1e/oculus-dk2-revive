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
