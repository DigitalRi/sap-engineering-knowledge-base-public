# Changelog

All notable changes to this knowledge base are recorded here. The format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the
project uses semantic versioning for releases (see [ROADMAP.md](ROADMAP.md)).

## [Unreleased]

### Added

- Added a free weekly source watcher (`.github/workflows/source-watcher.yml`) and an optional AI update workflow (`.github/workflows/ai-update.yml`) that proposes reviewed pull requests from watcher issues.
- Added licences: CC BY 4.0 for content (`LICENSE`) and MIT for code (`LICENSE-CODE`), and a not-affiliated-with-SAP disclaimer in the README.

### Changed

- Rolled out the reader-first CDS layout pattern to all 288 indexed guide pages. Keep the same metadata in linked YAML files, and add quick navigation or move optional attributes down where it helps readers.

- Made `DigitalRi/sap-engineering-knowledge-base-public` the one working repository: agent instructions, project status and links point here, and links to runs in the earlier private repository are now plain text.
- Edited the project brief for publication: replaced the author's personal profile with a generic target reader profile and made first-person wording neutral.
- Removed "private repository" wording from the README, project status, security policy and roadmap.
- Updated Start Here and the tracker to connect the new references, roadmaps and personal skills gaps; added a tracker smoke test.

### Fixed

- Fixed clipped Mermaid labels by switching to native SVG text, and adjusted the quadrant and Gantt charts to keep their labels on the canvas. Added a browser audit for diagram regressions.

- Repaired four SAP source URLs and replaced obsolete local ABAP trial setup guidance with the retirement notice and release-scoped practice options. Marked two unavailable Payscale sources as historical rather than using them for current estimates.
- Added an authoring instruction to check relevant `watcher` issues and verify findings against primary sources before editing.

- Corrected the phase 16 tracker to count the existing radar and release matrix.

- Repaired three governance links that did not resolve from the generated docs.

- Granted only the Gitleaks job read access to pull request commits, so it
  can determine the range to scan in PR workflows.

- Suppressed three exact historical Gitleaks false positives for a public SAP
  CDS identifier. Secret scanning and all other findings remain enabled.

### Added

- Prepared the private v1.0 review package: final report, indexes, trackers, and an offline docs build.

- Reviewed the 38 outstanding release cells, documented 15 open catalogue/API claims, and synchronized both release matrices.

- Expanded the glossary and added three self-contained ABAP lessons with eight unexecuted unit cases.

- Added 10 synthetic decision and failure-recovery cases, reaching 20.

- Added the maintenance guide and evidence-review workflow for release and API changes.

- Added 21 reference-template files and filled synthetic examples; deployment and transport are separate forms in one file.

- Expanded all 100 Expert and Architect model answers without changing question IDs or prompts.

- Added three-, six- and twelve-month learning paths with monthly evidence gates and 5/10/15-hour budgets.

- Added a 0–5 competency rubric, gap ranking and a 19-domain editorial skill matrix.

- Added three self-contained ABAP class-run exercises with seven ABAP Unit cases, all unverified in SAP.

- Added six one-page references for ABAP Cloud syntax, CDS, RAP behavior, EML, released APIs and diagnostic tooling.

- Added the six-domain troubleshooting handbook with symptom-led diagnosis and recovery checks.

- Added a pre-copy compatibility and evidence checklist, explicit unactivated
  warnings, and an agent gate against presenting unverified SAP code as runnable.

- Expanded Start Here into reader paths; added a legacy R/3/ECC transition guide, a cross-edition evidence playbook, and ten synthetic case studies. Documented local-first QA and public-release gates; no visibility change.

- Corrected the agent-wide distinction between C1 key-user visibility, C3 configuration content and C4 AMDP use; regenerated the tool-specific instructions.

- Added a 12-week starter plan for the 5/10/15-hour Excel tracker, regenerated indexes, and recorded local site and link checks in QUALITY-REPORT.md.

- Added a 300-question interview bank across ten topics and five seniority levels, with model answers, scoring signals and a competency rubric.

- Added 12 graded hands-on projects with synthetic fixtures, acceptance criteria and portfolio evidence.

- Added 21 scenario-based technology and extension decision matrices with weighted trade-offs and target-system checks.

- Domain modules (drafts): BTP (7), CAP and full-stack (7) with a CAP sample,
  integration (7), data and analytics (6), IBP/Retail/Fashion (8),
  enhancements and debugging (6), migration (5), software engineering (5),
  DevOps (5), security (5), enterprise architecture (5), 16 architecture patterns.
- Replacement catalogue with 164 entries and api-replacement-index.json.
- 221 new sources.

- P0 modules (drafts, partially verified): Clean Core (6), ABAP Cloud (5),
  Modern ABAP (5), CDS (8), HANA performance (4), RAP (10) with 16 illustrative
  code files in 30-Code-Examples/rap.
- SAP architecture (4), release compatibility matrix (54 features), technology
  radar (52 entries) and their JSON files.
- Career and market research with a 194-posting sample, salary report and
  career paths; certification roadmap and practice environments.
- AI engineering (6 modules) and prompt library (36 prompts, agent skill templates).
- 188 new sources in the registry.

- Repository foundation: folder structure 00-37, authoring standard
  (CONTRIBUTING.md), agent operating rules (AGENTS.md) and generated tool
  files (CLAUDE.md, GEMINI.md, Copilot instructions, Cursor rules).
- JSON Schemas for front matter, sources and all machine-readable indexes.
- Validation and index scripts, docs site build script, Excel tracker
  generator, freshness report.
- GitHub Actions for quality checks, docs site build (artifact only) and a
  scheduled freshness review.
- Original specification, research plan, continuation guide and consumption
  guide.
- First registered sources on Clean Core Levels A-D, ATC clean core
  governance, Joule for Developers and the C_ABAPD certification.
