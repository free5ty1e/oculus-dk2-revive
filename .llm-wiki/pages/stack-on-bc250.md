---
updated: 2026-12-10
tags: [bc250, steamvr, proton, elite, vivecraft]
---
# The host VR stack (BC-250)

- SteamVR (Linux, appid 250820) + SteamVR-OpenHMD driver + OpenHMD DK2.
- Elite Dangerous: **no native Linux client** — Windows version via **Proton**
  (ProtonDB gold, 1028 reports). VR toggled in-game. Install via Steam (Proton).
- Minecraft Java VR: **Vivecraft** (vivecraft.org) — needs a Java license;
  OpenVR → works with any SteamVR HMD. Friendliest first VR session.
- Display chain: BC-250 DP → DP-HDMI adapter → DK2 (see [[dk2-hardware]]).
- Performance baseline: ~6.1 TFLOPS iGPU; DK2-era demos ran on a GTX 580
  (1.58 TFLOPS) — GPU headroom ~4x; CPU single-thread is the limiter class.
- Guardrails: supervised sessions only; BC-250 wedge history (see the BC-250
  repo wiki: .llm-wiki/pages/gpu-compute.md).
- Automation lives in the BC-250 repo: `vr/` phase scripts + `vr/vr-wizard.sh`.
