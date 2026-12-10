# dk2-revive — LibOVR 0.4–0.8 compatibility layer for modern Linux VR

**Play the Oculus DK2-era again — on open hardware, on an open VR stack.**

DK2-era Windows VR demos (Aaaaculus!, Tuscany, Dreadhalls RT8, Don't Let Go!,
the Unity 4 experimental wave) died with the Oculus PC SDK. This project builds
a clean-room reimplementation of the **LibOVR 0.4–0.8 DLL ABI** as a drop-in
`LibOVR.dll` that runs **inside Proton** and translates everything to OpenVR —
which on Linux means: native **SteamVR → SteamVR-OpenHMD driver → OpenHMD →
your DK2** (HMD + IR tracking camera), all open source, all on an AMD iGPU
tested on the BC-250 (Cyan Skillfish, ~6 TFLOPS — these demos ran on a GTX 580).

```
DK2 app (Unity/native, D3D11/D3D9, 32/64-bit)
   └─> our LibOVR.dll shim (mingw-w64 PE, in the Proton prefix)
         ├─ device/tracking ──> vrclient.dll (Proton's OpenVR translation)
         │                       └─> native SteamVR (Linux)
         │                             └─> SteamVR-OpenHMD ─> OpenHMD ─> DK2
         └─> frame submit ──> IVRCompositor::Submit(eye textures)
                               (D3D11 textures interop'd to Vulkan via vkd3d-proton;
                                SteamVR's compositor does timewarp + distortion)
```

The architectural gift: we translate **into** OpenVR, so SteamVR's compositor
does the timewarp and lens distortion — the hardest real-time math is delegated.

## Status

**Planning / early recon.** The full design lives in [docs/PLAN.md](docs/PLAN.md)
(architecture, API generation table 0.4.x vs 0.5–0.8, phases 0–8 with go/no-go
gates, risks, legal/clean-room hygiene). See also:
- `docs/recon/recon-status.md` — demo corpus download + export-catalog state
- The demo corpus itself is archived on archive.org (links in PLAN.md §5)

## Roadmap

| Phase | Work | Gate |
|---|---|---|
| 0 | Corpus recon: export/import catalogs of every demo's `LibOVR.dll` | version matrix for ≥6 demos |
| 1 | Collect archived official SDK headers (0.4.3/0.5/0.6/0.7/0.8) | header set committed |
| 2 | Skeleton shim (mingw-w64, 32+64-bit): logs all calls, fake DK2 device desc | Tuscany initializes |
| 3 | Tracking: poses via vrclient/OpenVR, prediction mapping | head-look works |
| 4 | Direct-mode `EndFrame` → `IVRCompositor::Submit` | first real VR image |
| 5 | Fidelity vs archived reference footage | playable without nausea |
| 6 | Corpus sweep (Aaaaculus, Dreadhalls, Don't Let Go, SAO, Proton Pulse) | ≥3 demos playable |
| 7 | Extended-mode research (fake display under Wine) | research verdict |
| 8 | Publish, document, demo videos | public |

## Guardrails (project rules)

- **Clean-room**: no Oculus code or binaries redistributed; ABI from public SDK
  headers + behavior evidence. RE artifacts are notes, not copied code.
- Heavy GPU testing = supervised sessions only (this project was born on a box
  that wedged once — see the BC-250 wiki).
- Storage backups and destructive operations belong to the human, not the agent.

## Related

- [bc250-linux-gaming-server](https://github.com/free5ty1e/bc250-linux-gaming-server) —
  the machine this was born on: config-as-code for the BC-250 (Fedora, Radmin
  VPN headless, Minecraft Bedrock, local AI, VR stack).
- [Revive](https://github.com/LibreVR/Revive) — the Windows Oculus-1.x→OpenVR
  shim that proved this pattern (archived).
- [OpenHMD](https://github.com/OpenHMD/OpenHMD) ·
  [SteamVR-OpenHMD](https://github.com/ChristophHaag/SteamVR-OpenHMD) ·
  [Monado](https://monado.freedesktop.org/) ·
  [XRizer](https://github.com/Nowan/Ivorium) — the modern stack we build on.

## License

MIT — see [LICENSE](LICENSE).
