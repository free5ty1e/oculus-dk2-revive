---
updated: 2026-12-10
tags: [corpus, test-matrix, archive-org]
---
# Demo corpus (the test suite)

All archived on archive.org (links in docs/PLAN.md §5). Each demo = one ABI
variant + one integration test. Recon status: `docs/recon/recon-status.md`.

| Demo | Expected LibOVR | Bits | Role in the test matrix |
|---|---|---|---|
| Tuscany 0.4.3.1 | 0.4.3 | 32 | **primary integration test** (simple Unity scene, direct+extended) |
| Aaaaculus! | 0.4.x (Unity 4) | 32 | the motivation; 376 MB |
| Dreadhalls RT8 v1.5 | 0.8 | 32 | 0.8-layer path |
| Don't Let Go (RT 7/8) | 0.7/0.8 | 32 | second 0.8 test |
| Proton Pulse KS | 0.4-ish | 32 | D3D9 path if present |
| SAO VR demo | 0.4.x | 32 | variety |
| SightLine v1.3/1.5 + jam proto | 0.4-0.5 | 32 | version-spread |

Phase 0 recon fills: exact LibOVR version (PE version resource), direct vs
extended, D3D API (D3D11/D3D9), bitness — via objdump/REA on each LibOVR.dll.
