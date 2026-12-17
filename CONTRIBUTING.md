# Development cycle (dk2-revive)

## Branching & PRs
- `main` is protected by convention: **no direct commits**.
- Branch names: `feature/<topic>`, `bugfix/<topic>`, `recon/<demo-name>`,
  `docs/<topic>`. Open PRs at
  https://github.com/free5ty1e/oculus-dk2-revive/compare and follow CI.
- PR checklist: clean-room rules honored, wiki ingested, recon catalogs
  updated, no binaries tracked.

## Loop
1. Pick work from `docs/PLAN.md` phase table (respect the go/no-go gates).
2. Branch per feature (`phase2-skeleton`, `recon-aaaculus`, ...).
3. Evidence-first: every ABI claim gets a note in `.llm-wiki/pages/` citing its
   source (header file, PE dump, observed trace).
4. Tests: each demo in `tests/` gets an expected-call-trace + a launch config.
   A phase gate passes only when its test runs clean under Proton.
5. Commit granularly with descriptive messages; docs and code in the same
   commit when they change together.
6. After completing a unit: wiki ingest + skill-consideration (see
   .llm-wiki/SCHEMA.md) — then push.

## Clean-room rules
- Write from public SDK headers + behavioral observation. No decompilation
  output may be copied into source. Document the evidence trail instead.
- Never commit Oculus binaries (`.dll`/`.exe` are gitignored); demos live in
  the tester's local `tests/downloads/` (gitignored).

## Tooling
- REA (morluto/rea) for binary analysis — setup requires owner approval
  (`npx rea-agents setup`), then PE/Ghidra workflows per its skill.
- objdump/winedump for quick export/import catalogs (see tools/ when added).
