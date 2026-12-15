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
