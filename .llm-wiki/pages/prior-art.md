---
updated: 2026-12-10
tags: [prior-art, revive, xrizer, monado, openhmd]
---
# Prior art & the modern stack

- **Revive** (LibreVR/Revive, Windows, archived): translated Oculus PC SDK **1.x**
  API → OpenVR as a drop-in DLL. Proof that a LibOVR API shim + compositor
  delegation works, including per-app fixes. We extend the idea to the **0.4-0.8
  DK2 SDKs** and to **Linux/Proton**.
- **XRizer** (Nowan/Ivorium): OpenVR → OpenXR translation on Linux — same
  translation-layer philosophy, opposite direction; useful reference for API
  mapping discipline and test methodology.
- **OpenHMD** (unmaintained 2026): its **DK2 driver is the proven classic**
  (orientation + positional via camera). Bundled as a submodule by
  SteamVR-OpenHMD.
- **SteamVR-OpenHMD** (ChristophHaag, active): SteamVR driver plugin for OpenHMD;
  `register.sh`/`unregister.sh` wire it into SteamVR (backs up vrsettings).
- **Monado** (OpenXR): no DK2 driver found — fallback only.
- **xr-hardware** (Monado utilities): maintained udev rules covering the DK2
  HMD + camera — install for non-root USB access.

## The living reference rig
The owner's **i7-4790K + GTX 580** machine (Win7-era, 16 GB DDR3) is the DK2's
**original habitat** and the project's fidelity baseline: it still runs the
real LibOVR 0.4-0.8 runtime and the archived demos natively. Historical Elite
VR baseline: 60-75 fps low ("ran perfectly well" — owner). Modern Elite is
Win10+-only (Steam dropped Win7 in 2024), so the old rig serves demos +
reference behavior, not current titles. Anchors: GTX 580 = 1.58 TFLOPS /
192 GB/s; 4790K 7z mt1 ≈ 5,000-5,300 MIPS (published typical) vs BC-250
measured 3,256.

**Owner decision (2026-12-11): the old rig stays OFF the network.** Windows 7
is unpatched since 2020 (networking it is a real risk), and the drive has 10+
years powered down (bit-rot assessment needed before any use). It gets set up
only if dk2-revive hits a wall that demands native-runtime reference behavior —
and then offline-first (local disks, no LAN), with a fresh OS drive considered.
