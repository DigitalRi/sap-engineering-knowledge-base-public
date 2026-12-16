---
id: SAP-PROJ-PUBLIC-RELEASE-READINESS-CHECKLIST-001
title: Public release readiness checklist
domain: PROJ
type: guide
difficulty: mixed
priority: P1
prerequisites:
- SAP-PROJ-CONTINUATION-001
deployment_models:
- NOT_APPLICABLE
minimum_release: requires_verification
clean_core_status: not_applicable
verification_status: expert_judgment
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- publication
- review
- provenance
sources: []
---

# Public release readiness checklist

## Publication is a separate decision

This is a readiness checklist, not consent to publish. Keep both the repository
and the generated docs site private until the owner approves a specific
reviewed revision and distribution plan.

## Checks before changing visibility

- **Review the exact release and Git history.** Inspect current files and
  reachable history for company/customer identifiers, API material, logs,
  generated exports, private URLs, author contact information, old attachments
  and secrets. A clean staged diff is not a full-history review. Verify
  privately before assuming a future visibility change is safe.
- **Review reuse rights and provenance.** Confirm that prose is original,
  links point to authorised public originals, and redistributed excerpts,
  diagrams, examples, and datasets are approved for publication. Do not
  redistribute SAP Notes, restricted PDFs, partner material, or proprietary
  code just because it was used as a reference. Review the 194-record
  job-posting sample separately; include only material approved for that
  release, or replace it with an appropriate aggregate or synthetic fixture.
- **Choose the public licence and contribution rules deliberately.** Ask the
  owner to approve the actual licence and clarify which content it covers.
  Credit SAP and other third-party marks without implying endorsement. This
  checklist does not establish redistribution rights.
- **Check visitor experience.** Test the README to Start Here path, local
  docs search, compact widths, keyboard navigation and beginner/legacy
  paths. Verify public link targets and search snippets don't reveal private
  material. Stage real mobile and keyboard checks before release; do not
  infer them from a successful static build.
- **Maintain evidence.** Verify release-bound claims, preserve illustrative
  labels, offer a correction/reporting path, and name the owner of future
  source checks.
- **Plan publication and rollback.** Review public workflow use, branches,
  artifacts, logs, contribution permissions and hosting target; use a new
  surfaced approval before changing GitHub visibility, publishing the site,
  or publishing any release/ZIP. A private preview or branch is not a launch.

## Practise or review these modules

- [Continuation guide for future sessions and agents](../00-Project/CONTINUATION.md) (SAP-PROJ-CONTINUATION-001)
