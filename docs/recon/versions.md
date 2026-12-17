# LibOVR version matrix (Phase 0 deliverable — updated as catalogs land)

| Demo | LibOVR | Bits | Render API | Mode(s) | Shim target | Catalog |
|---|---|---|---|---|---|---|
| Aaaaculus! | **0.4.4** (static in OculusPlugin.dll) | 32 | D3D9Ex + OpenGL + DXGI | direct (DirectToRift exe) + extended (AttachToWindow) | OculusPlugin.dll | [catalog](catalog-aaaculus.md) |
| Tuscany 0.4.3.1 | **0.4.3** (static in OculusPlugin.dll) | 32 | D3D9Ex/OpenGL/DXGI (same plugin family) | direct + extended | OculusPlugin.dll | [catalog](catalog-tuscany.md) |
| Dreadhalls RT8 | 0.8 (expected) | ? | D3D11 (expected) | direct | LibOVR.dll | item has no downloadable archive — alternate source hunt |
| Don't Let Go | 0.7/0.8-era (DLG_office1.3.exe) | 32 | ? | direct | Unity plugin | ✅ [catalog](catalog-dontletgo.md) |
| SightLine v1.5 | 0.4-0.5-era (SightLine.exe + DirectToRift.exe + OculusPlugin.dll) | 32 | ? | direct + extended | OculusPlugin.dll | ✅ [catalog](catalog-sightline-sao.md) |
| Proton Pulse KS | 0.4-ish (expected) | ? | ? | ? | ? | item has no downloadable archive — alternate source hunt |
| SAO VR demo v1.1 | 0.4.x-era (SAODemo_v1.1.exe + DirectToRift + OculusPlugin.dll) | 32 | ? | direct + extended | OculusPlugin.dll | ✅ [catalog](catalog-sightline-sao.md) |

## Emerging conclusions
1. **Unity 4 DK2 demos share one shim target**: `OculusPlugin.dll` (the Unity
   integration's plugin), statically containing LibOVR 0.4.x. Its export
   surface (44-ish `OVR_*` functions) is smaller and stabler than raw LibOVR.
2. Render path for the Unity-4 wave is **D3D9Ex** (+OpenGL+DXGI hooks) — the
   shim's swapchain interop must cover D3D9Ex under Wine (wined3d handles it;
   texture hand-off to the native compositor goes through vrclient/vkd3d).
3. Extended mode (`ovrHmd_AttachToWindow`) is present even in direct-era
   plugins — keep the fake-display research path alive.
4. 0.7/0.8 demos (Dreadhalls RT8, Don't Let Go) will exercise the
   `ovrSession`/`ovr_SubmitFrame`/layers generation — different shim variant.

## ABI surface captured so far (Aaaaculus/Tuscany plugin exports + markers)
`OVR_GetHMD`, `OVR_GetDistortionCaps`, `OVR_GetRenderPose`, `OVR_Destroy`,
`OVR_ForceSymmetricProj`, `OVRCreateDXGIFactory/1/2`, `OVRDirect3DCreate9Ex`,
`OVR_GamepadController_{Initialize,Update,Destroy,GetAxis,GetButton}`,
`ovr_GetTimeInSeconds`, `ovr_GetVersionString`, `ovrHmd_{Create,CreateDebug,
Detect,Destroy,AttachToWindow,ConfigureTracking,ConfigureRendering,
BeginFrame,EndFrame,BeginFrameTiming,EndFrameTiming,EndTiming,GetEyePose,
GetEyePoses,GetEyeTimewarpMatrices,GetTimewarpEyeMatrices,CreateDistortionMesh,
DestroyDistortionMesh,DismissHSWDisplay,GetBool,GetFloat,GetEnabledCaps}`
