# Agent guardrails & orientation (READ FIRST)

## HARD GUARDRAILS
1. **Clean-room**: never transcribe, decompile-into-copy, or redistribute Oculus
   SDK code or binaries. ABI knowledge comes from public SDK headers (archived),
   observed behavior, and published documentation. Record RE evidence as notes.
2. **Destructive commands** (deletions, overwrites, service stops) require
   explicit user approval in the current conversation — propose, don't act.
3. **GPU/VR test sessions are supervised by definition** (a human is in the
   headset) — but never launch sustained GPU load unattended.
4. Never commit real credentials, third-party machine names, or Oculus binaries.

## BRANCH POLICY (owner directive, 2026-12-10)
- **Never commit directly to `main`.** Work on a feature/bugfix branch
  (`feature/<topic>`, `bugfix/<topic>`, `recon/<topic>`, `docs/<topic>`),
  push it, and open a PR (https://github.com/free5ty1e/oculus-dk2-revive/compare).
- CI (GitHub Actions) validates docs, wiki links, binary-free tree, scripts,
  and (once present) builds the shim — PRs must be green before merge.
- If a commit accidentally lands on main: do NOT force-push on your own —
  branch from it, propose the reset to the owner, wait for approval.

## Orientation
- Design + phases: `docs/PLAN.md` (the spec — read it before proposing work)
- Durable knowledge: `.llm-wiki/index.md` (SCHEMA.md has the conventions)
- Dev workflow + REA toolchain: `.agents/skills/dk2revive-dev/SKILL.md`
- Update policy: after each completed work unit → wiki ingest + consider a new
  skill capture (see .llm-wiki/SCHEMA.md).
