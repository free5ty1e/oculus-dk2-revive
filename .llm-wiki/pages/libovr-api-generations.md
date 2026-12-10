---
updated: 2026-12-10
tags: [libovr, abi, api-versions]
---
# LibOVR API generations (the compatibility surface)

(From public SDK headers + community documentation; verified against demo
binaries during Phase 0 recon.)

| Version era | Handles | Frame submit | Modes | Bits | Notes |
|---|---|---|---|---|---|
| 0.3.x | `ovrHmd` | manual (distortion mesh) | extended only | 32 | DK1 era |
| 0.4.x | `ovrHmd` | `ovrHmd_EndFrame` (SDK distortion+present) | extended + **direct** (0.4.2+) | 32 | DK2 flagship; Unity 4 integration; `ovrHmd_CreateSwapTextureSetD3D11/D3D9/OpenGL`; HSW warning `ovrHmd_DismissHSWDisplay`; latency tester |
| 0.5.x | `ovrSession` | `ovr_SubmitFrame` (layers) | direct (+extended deprecated) | 32/64 | renamed types; `ovrInitParams` |
| 0.6.x | `ovrSession` | `ovr_SubmitFrame` | direct only | 32/64 | extended removed; D3D9 dropped |
| 0.7–0.8 | `ovrSession` | `ovr_SubmitFrame` | direct only | 32/64 | OpenGL dropped (0.8); last DK2 SDKs |

Key structures: `ovrHmdDesc`/`ovrHmd_DK2` constants (1920×1080@75), `ovrFovPort`
(4 tangents), `ovrPosef`, `ovrTrackingState` (HeadPose.ThePose, CameraPose,
LeveledCameraPose), `ovrEyeRenderDesc` (Eye, FovPort, DistortedViewport,
PixelsPerTanAngleAtCenter, HmdToEyeViewOffset), `ovrFrameTiming` (prediction
fields). Phase 0 recon validates layouts against demo usage.

## Translation targets (OpenVR)
- FovPort ⇄ `IVRSystem::GetProjectionRaw`
- TrackingState ⇄ `GetDeviceToAbsoluteTrackingPose` (prediction: absTime → -nSecondsFromNow)
- EndFrame/SubmitFrame ⇄ `IVRCompositor::Submit(Eye, texture)` via Proton's
  vrclient.dll (vkd3d-proton gives the compositor the real Vulkan images)
- RecenterPose ⇄ `IVRSystem::ResetZeroPose`
- HSW: auto-dismiss no-op
