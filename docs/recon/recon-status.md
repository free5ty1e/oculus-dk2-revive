# DK2 Revive — recon status (living file)

## Corpus download state (archive.org)
| Demo | Item | Size | Status |
|---|---|---|---|
| Aaaaculus! | aaaaa-aaaaa-aaaaa-aaaaa-culus | 376 MB zip | ✅ downloaded + cataloged — see catalog-aaaculus.md |
| Tuscany 0.4.3.1 | ovr_unity_0.4.3.1_demo_win | ? | pending |
| Dreadhalls RT8 v1.5 | dreadhalls-rt-8-v-1-5 | ? | pending |
| Don't Let Go (RT 7/8) | dont-let-go-rt-7-or-8 | ? | pending |
| SightLine v1.5 | SightLineChair15 | ? | pending |
| Proton Pulse KS | proton-pulse-kick-starter-win-v-1-1-build | ? | pending |
| SAO VR demo | sword-art-online-vr-demo | ? | pending |

## Export catalog
(filled by `tools/catalog.sh` / REA once downloads complete — objdump -p on each
LibOVR.dll: symbol set, ordinals, machine type 32/64-bit, D3D imports)

## Open questions
- Aaaaculus!: LibOVR version + direct-vs-extended? (recon will answer)
- Which demos ship 64-bit builds? (Unity 5-era ones)

## Aaaaculus! recon findings (2026-12-10, catalog-aaaculus.md)

- **LibOVR 0.4.4**, statically linked inside `OculusPlugin.dll` (32-bit, i386)
- Unity 4 + **Steamworks** present (steam_api.dll, SteamworksManaged.dll)
- TWO executables: `Awesome_DirectToRift.exe` (LibOVR path) + `Awesome.exe`
  (imports HID.DLL, OPENGL32, WINHTTP — likely non-VR/extended fallback)
- Plugin render paths: **D3D9Ex** (OVRDirect3DCreate9Ex) + OpenGL + DXGI —
  NOT D3D11 as first assumed; shim must cover D3D9Ex texture interop
- **Extended mode present** (`ovrHmd_AttachToWindow`, Hmd_AttachToWindow_1)
- Export surface (44 named exports): OVR_GetHMD, OVR_GetDistortionCaps,
  OVR_GetRenderPose, OVR_GamepadController_*, OVRCreateDXGIFactory1/2,
  OVR_Destroy, OVR_ForceSymmetricProj + the ovrHmd_* set (BeginFrame/EndFrame/
  ConfigureTracking/ConfigureRendering/GetEyePoses/CreateDistortionMesh/
  DismissHSWDisplay/AttachToWindow/CreateDebug/Detect/...)
- Shim implication: for Unity-4-era demos the drop-in target is
  **OculusPlugin.dll** (smaller, stabler surface than raw LibOVR); its exports
  wrap LibOVR 0.4.4 internally.
