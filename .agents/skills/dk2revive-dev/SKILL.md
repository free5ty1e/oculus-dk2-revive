---
name: dk2revive-dev
description: Development workflow for the dk2-revive LibOVR compatibility layer — phases, clean-room RE methodology with REA, ABI cataloging of DK2-era demos, Proton integration testing. Use when working on dk2-revive code, recon, or tests.
---

# dk2-revive development

1. Read `docs/PLAN.md` (phases + gates) and `.llm-wiki/index.md` (durable facts).
2. Recon pattern (Phase 0): download an archived demo → `objdump -p` its
   `LibOVR.dll` for exports/imports + machine type → `strings` for version
   markers → record in `docs/recon/recon-status.md` → wiki ingest.
   For behavior-level questions use REA (morluto/rea) per its skill/workflow.
3. Shim work (Phase 2+): mingw-w64 builds (32 AND 64-bit), drop-in DLL override
   (`WINEDLLOVERRIDES="libovr=n"`), logging every call first, then implement
   against Proton's vrclient.dll for OpenVR (see PLAN.md §3 translations).
4. Testing: one Proton launch config per demo under `tests/`; expected results
   written BEFORE running (reference footage exists on YouTube for most).
5. GUARDRAILS: clean-room (no Oculus code copied), no Oculus binaries
   committed, destructive commands need explicit user approval, VR test
   sessions are supervised.
6. After each completed unit: wiki ingest + consider a new skill (SCHEMA.md).
