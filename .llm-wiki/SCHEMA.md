# dk2-revive Wiki — Schema (for LLM agents)

Karpathy-pattern LLM wiki. This repo's raw sources: `docs/PLAN.md` (the design),
`docs/recon/` (corpus + REA reference), the archived demo corpus itself, and git
history. The wiki compiles them into durable, interlinked knowledge.

## Conventions
- **Clean-room**: never transcribe Oculus SDK code or redistribute binaries.
  ABI facts come from public SDK headers (archived) + observed behavior.
- Every page: frontmatter (`updated:`, `tags:`), `standard markdown links`, cited evidence.
- Facts marked (measured) / (unverified) / (from public docs).
- **Update policy**: after every completed unit of work that produced durable
  knowledge → ingest (update pages + index + log) and **consider capturing the
  capability as a repo skill** in `.agents/skills/` (installed to
  `~/.agents/skills/` for cross-repo use).

## Workflows
- **Ingest**: update page(s) → index.md → append `## [date] ingest | what` to log.md → commit (`wiki:` prefix).
- **Query**: index → pages → answer with citations → file valuable answers back.
- **Lint** (occasional): contradictions, stale claims, orphans, missing pages.

## Site/site-specific values
None (this repo is machine-independent by design). Test hardware facts live in
the BC-250 repo's wiki and are referenced, not copied.
