---
id: SAP-UPD-RELEASE-MAINTENANCE-001
title: Maintain SAP release evidence and knowledge base updates
domain: UPD
type: guide
difficulty: intermediate
priority: P1
prerequisites: [SAP-PROJ-CONTINUATION-001, SAP-REL-MATRIX-001]
deployment_models: [NOT_APPLICABLE]
minimum_release: not_applicable
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: volatile
tags: [release-notes, maintenance, review, evidence, compatibility]
aliases: [maintaining the repo, check SAP releases, release review]
sources: [SRC-UPD-001, SRC-UPD-002, SRC-UPD-003, SRC-CLOUD-004, SRC-EDITION-001]
---

# Maintain SAP release evidence and knowledge base updates

Maintain what readers can act on. A new editor version, a new backend feature,
and a new release state for an object are three different changes. Record
each separately. Do not bump verification dates as a substitute for review.

## What to watch and when

| When | Check | What deserves a repository update |
| --- | --- | --- |
| Weekly triage | SAP What's New, release notes and roadmaps; SAP Developer Center tutorials for discovery | A delivered change to an active example, supported API or extension choice; a source correction that changes what we teach. |
| At a release/FPS/SPS boundary | Exact product manual and comparison against the prior supported revision | Syntax, annotations, RAP bindings/draft, extraction or CDC, entitlement, deprecation and tooling changes. |
| Monthly | Editor releases and their supported backends; deployment/services and broken or gated sources | A genuine change in supported workflow, not routine editor patches or rewording. |
| Quarterly | Re-open unstable claims in the matrix, catalogue and radar; sample cross-edition evidence | Record remaining unknowns, reasons and next check; prioritize high-impact mismatches. |
| Before a release or visibility change | Review source rights, privacy, examples, links, trackers and the built site | Only distribute the exact reviewed package. Public visibility needs a separate decision. |

[SAP Developer Center](https://developers.sap.com/api-docs/) offers an
anonymous read-only MCP search surface for public tutorials (SRC-UPD-001).
Treat a hit as discovery: open the original tutorial and read the versioned
product documentation before promoting a claim. SAP Community or independent
explanations can help find edge cases; don't substitute them for the primary
source when deciding whether an API or release is supported. Send only public
search terms. No system IDs, customer data, code or credentials go to a search
or AI service.

## A repeatable review

1. Open the [release matrix](../36-Release-Compatibility/01-release-compatibility-matrix.md),
   [radar](../35-Technology-Radar/README.md) and current [status](../PROJECT-STATUS.md)
   before starting. Name the reader decision that would change.
2. Write down product, deployment, release and minimum FPS/SPS, backend versus
   client version, ABAP language and object/contract when relevant. A roadmap
   item may be recorded as planned; it is not proof of delivery. A cross-product
   page can explain syntax without establishing an edition's earliest release.
3. Find a versioned SAP Help or What's New page. Register source URL, access
   date, scope and retrieval level in the source fragment. Do not treat
   an HTTP 200, search snippet, AI comparison or a blog date as proof
   of availability. An access failure is not proof a feature is missing.
4. For APIs, use the [released API lookup](../27-Cheat-Sheets/05-released-api-lookup.md)
   and the exact Cloudification snapshot where applicable (SRC-CLOUD-004).
   Verify intended visibility, signatures and fields in ADT before telling
   readers to use them in their system. A current remote API listing does not
   establish local C1 release or business access.
5. Update matrix Markdown and JSON together, then the radar and affected
   modules if their decisions change. New public claims need a precise source;
   absent evidence stays `unverified`. A Phase 4 decision ledger can stay
   historical; use a new dated record instead of silently altering old results.
6. Keep three evidence levels distinct: verified documentation, syntax or
   activation on a named SAP release, and observed behavior. If a sandbox is
   unavailable, state which tests remain and what success would look like.
   See [pre-copy checks](../30-Code-Examples/01-target-verification.md).
7. Do a second-person review for high-risk changes, rerun the
   [local-first checks](../00-Project/CONTINUATION.md#local-first-validation),
   then open a narrow private PR. Keep indexes, changelog and status in sync.
   Never publish or tag just because a review job passed.

## Review record

| Field | Fill in |
| --- | --- |
| Claim and why it matters | What would a learner build differently if this changed? |
| Previously observed | Exact release/edition and old status; link the old KB record. |
| New source and scope | URL, access date, source ID, exact product/FPS, restriction and release state. |
| Decision | Update, narrow, defer, or retire; affected matrix and module IDs. |
| Target proof | Observed syntax, activation or runtime, separately; otherwise say what is not verified. |
| Owner and next check | A responsible reviewer and a review date or release trigger. |

**Synthetic review example:** A release note documents a new OData binding
type for the latest tooling and a named ABAP backend. Update the tooling entry
and the compatibility cell for that backend only. An older Private Edition
deployment doesn't inherit it just because the editor can show the option.
Record the older edition as requiring verification and test service publication
and a denied call separately once an authorized sandbox exists.

## Automated weekly source watcher

A free GitHub Actions workflow, `.github/workflows/source-watcher.yml`, runs
every Monday at 03:30 UTC and can be started by hand from the repository's
**Actions** tab (*Weekly source watcher*, *Run workflow*). It uses no AI and
no paid service, and it never edits content. It:

1. Fingerprints the few cited sources listed in `.github/source-watcher.json`
   and opens an issue when one changes: the Cloudification Repository, the ABAP release
   news and ABAP for Cloud Development cheat sheets, the SAP BTP ABAP
   environment concept page and the RAP100 sample. The first run only records
   a baseline.
2. In the first week of March, June, September and December, opens a
   checklist issue for the SAP What's New, roadmap and ABAP release-news pages
   under `manual_review`. Those help.sap.com pages return almost no text without
   JavaScript, so a free script
   cannot fingerprint them; a person or the AI update workflow reviews them by
   hand.
3. Checks a quarter of the source registry's links each week, so every link
   is checked once a month, and reports links that are gone (HTTP 404 or 410,
   or no such host). Blocked or rate-limited responses are not reported.
4. Reports sources whose `accessed` date is older than 365 days and documents
   past their review date (this replaces the former monthly freshness
   workflow).

Findings arrive as issues labelled `watcher`; a repeat finding adds a comment
to the open issue instead of a new one. Page fingerprints are kept in one
closed issue labelled `watcher-state`. A change issue means *look*, not *the
knowledge base is wrong*: review it with the steps above, then close it.
Keep the watch list short and limited to pages the knowledge base cites. If a
page is reported as unreadable (for example, it needs JavaScript), replace it
with a readable page that carries the same information or review it by hand.

## Optional AI update workflow

`.github/workflows/ai-update.yml` uses Claude, through the official
`anthropics/claude-code-action`, to work through open `watcher` issues and
propose documentation updates as one pull request. It uses the Anthropic API,
so each run costs money on the API key's account; the watcher above stays free.

- **Secret:** add an Anthropic API key as the repository secret
  `ANTHROPIC_API_KEY` (*Settings*, *Secrets and variables*, *Actions*). Without
  it the workflow skips with a warning and changes nothing.
- **When it runs:** at 04:00 UTC on 10 March, June, September and December, a
  few weeks after each quarterly SAP BTP ABAP environment release and after the
  watcher's quarterly checklist issue; when a maintainer adds the label
  `ai-update` to a `watcher` issue (that issue only); and by hand.
- **Run it by hand:** *Actions*, *AI update (opens a pull request for review)*,
  *Run workflow*. Leave the issue box blank for all open `watcher` issues, or
  enter one issue number.
- **What it does:** Claude reads `AGENTS.md` and this guide, checks each issue's
  sources, edits documents with cited sources and runs the repository checks.
  A second job puts the changes on a new `ai-update/<run id>` branch and opens
  one pull request with the check results; it opens a draft if a check fails.
- **What it cannot do:** the Claude job has read-only GitHub access and cannot
  push, comment, label, close or merge. The pull request job never pushes to
  `main`, never merges, never closes issues (closing keywords are turned into
  `Refs #N`) and refuses changes to `.github/` or the licence files. Claude is
  limited to 40 turns and the job to 45 minutes.
- **Reviewing:** treat the pull request like any other research change: check
  every claim against its source before merging, and close the `watcher` issues
  yourself once the change is merged. A pull request opened by the workflow's
  token does not start the quality checks by itself; its body carries the check
  results, and pushing any commit to the branch starts the normal checks.

## Sources

- [SAP Developer Center API and research tools](https://developers.sap.com/api-docs/) (SRC-UPD-001)
- [SAP ABAP Platform roadmap](https://help.sap.com/docs/abap-cross-product/roadmap-info/sap-btp-abap-environment-roadmap-information) (SRC-UPD-002)
- [ABAP development tools for VS Code: What's New](https://help.sap.com/docs/abap-cloud/abap-development-tools-for-visual-studio-code/what-s-new?locale=en-US&state=PRODUCTION&version=sap_cross_product_abap) (SRC-UPD-003)
- [SAP Cloudification Repository](https://github.com/SAP/abap-atc-cr-cv-s4hc) (SRC-CLOUD-004)
- [Finding Released APIs and Deprecated Objects](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/finding-released-apis-and-deprecated-objects) (SRC-EDITION-001)
