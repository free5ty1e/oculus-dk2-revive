---
updated: 2026-12-10
tags: [dk2, hardware, display, tracking]
---
# DK2 hardware facts

- Panel: Samsung 5.84" 1920×1080 OLED, **75 Hz**, low persistence, physically
  **portrait** (rotation handled by driver distortion — as a dumb display it
  looks sideways).
- Video input: **HDMI** (DVI-D compatible). BC-250 has DisplayPort only →
  DP→HDMI adapter required (owner has one). Risk: adapter must carry
  1080p@75; if absent, 60 Hz works with more judder. Check
  `/sys/class/drm/*/modes` for 1080p75 once connected.
- Tracking: external **IR camera** (custom sensor, libusb — not UVC) + passive
  LEDs on the headset. 6DoF positional tracking on Linux via OpenHMD.
- USB: HMD control interface (HID) + camera — both need udev rules
  (xr-hardware) for non-root access.
- Latency: DK2 timewarp was the SDK's job; in our stack it is SteamVR's
  compositor's job (delegated by design — see [[libovr-api-generations]]).

## Test-host notes (BC-250)
- ~6.1 TFLOPS iGPU (24 RDNA1 CUs) — DK2-era demos are trivial GPU-wise.
- Demos are Windows 32-bit mostly → Proton; our shim builds 32+64-bit.
- Supervised sessions only (BC-250 GPU wedge history — see BC-250 wiki
  .llm-wiki/pages/gpu-compute.md).

## Living-room deployment (planned)
- BC-250 by the TV: DP-1 → TV (spectator mirror), DP-2 → DP-HDMI adapter →
  DK2 control box → headset; **active USB 3 extensions** for control box +
  camera (passive dies past ~3-5 m).
- Camera IR environment is the living-room hazard (lamps/TV/sunlight) — dim
  room, camera sightline to the seat.
- 80 W idle + VR load: ventilation + smart plug for "VR mode".
- Moonlight on the box also streams flat Mac games to the couch TV.
- Order: validate the headset on the iMac Windows reference rig first, then
  the living-room Linux stack (docs in the BC-250 repo, oculus-dk2-vr-on-bc250.md §8).

## Test-host display consideration (BC-250 single output)
The BC-250 wires ONE video output: monitor XOR DK2. Phase 4 (OpenHMD tracking
test) needs NO display (USB only). Phase 5-6 (SteamVR): DK2 takes the DP, and
the desktop continues via Plasma's krfb-virtualmonitor/RDP (kwin 6.8 supports
DRM leasing for the HMD connector). Full matrix: BC-250 repo,
docs/plans/bc250-single-output-dk2-display.md.
