# Quality report

## Scope and baseline

This report covers the continuation for decision matrices, hands-on projects,
interview practice and documentation packaging. It is not a release
declaration or a claim that the entire repository was technically verified.

Baseline: GitHub `main` at `41de561c99166ba5d5a714301d33466523bfb325`.
The local validation input matched its exact Git tree; the shell did not have
credentials for a private Git clone, so the files were retrieved through the
authorized GitHub connection and verified by hash. The local validator
reported 178 documents, 418 sources, zero errors and zero warnings. Index,
configuration and freshness checks passed. The local MkDocs build passed with
five asset-routing warnings.

The baseline GitHub [quality run](https://github.com/DigitalRi/sap-engineering-knowledge-base/actions/runs/49585824350)
failed the Gitleaks job on three occurrences of a documented SAP CDS view name
in one historical commit. The continuation adds just those exact fingerprints
to `.gitleaksignore`; it does not disable scanning, exempt a rule, change the
replacement catalogue, or change `main`.

The first PR scan also exposed an independent CI setup issue: the read-only
workflow token could not list pull request commits (HTTP 403). The secrets
job now grants `pull-requests: read` only for that job, alongside the
existing `contents: read`. No write permissions are granted.

## Continuation checks

| Check | Result and limit |
| --- | --- |
| Repository validator | 223 documents, 421 sources, zero errors and zero warnings. Checks repository schemas, references and paths, not SAP activation. |
| Generated knowledge index and dependency graph | Rebuilt and checked for drift; 21 decision matrices, 12 projects and 300 unique interview IDs. |
| Agent configuration and freshness | Configurations match the canonical file; freshness check passed. A recent metadata date does not mean runtime certification. |
| Staged Gitleaks | v8.24.3 reports no new staged findings for the continuation commits. GitHub Actions checks the published PR separately. |
| Excel workbooks | Generated for 5, 10 and 15 hours and opened with openpyxl. Each has 52 weeks, 12 populated focus weeks, 133 indexed topics and all four expected sheets. The Skills sheet has no skill scores because that phase is pending. Desktop Excel rendering was not tested. |
| Local documentation build | MkDocs Material built successfully. The career CSV is now staged and copied into the local output; two pre-existing governance-link warnings remain. No site was published. |

## Broken links and access limits

The focused external pass requested every distinct source URL cited by the
new decision, project and interview material: 88 URLs at first pass (74 HTTP
200, 10 HTTP 403, four HTTP 404). The new pages now cite the reachable
alternatives from that pass; 74 distinct URLs remain. An HTTP 200 checks
reachability, not that every detail or section anchor is verified. HTTP 403
means inaccessible to this automated pass, not known broken. No login or
alternate route was used to bypass access controls. The existing registry and
older module references were deliberately preserved.

| Observation | Next action |
| --- | --- |
| HTTP 404: `SRC-EA-010`, SAP Application Extension Methodology lesson | Find the current course permalink; new rubric uses the reachable SAP architecture methodology source. |
| HTTP 404: `SRC-RETAIL-017`, Creating Products for Retail | Replace old references after checking the correct edition and lesson. New pages cite SAP's reachable generic-article lesson and target-system checks. |
| HTTP 404: `SRC-RETAIL-011`, OBP flexible data model lesson | Check the successor course. New pages cite reachable IBP configuration and integration sources without claiming feature parity. |
| HTTP 404: `SRC-DATA-005`, BDC foundation services/data products lesson | Update older references once the correct SAP Learning successor is verified. New extraction pages cite the reachable replication material. |
| HTTP 403: `SRC-AI-001`, `SRC-CC-001`, `SRC-CDS-009`, `SRC-DATA-001`, `SRC-DEVOPS-001`, `SRC-DEVOPS-002`, `SRC-ENH-006`, `SRC-HANA-001`, `SRC-INT-008`, `SRC-MIG-001` | Treat availability/content as unverified by this pass; the new pages use reachable sources. |
| Local site: `SECURITY.md` links to `.github/workflows/quality.yml` and `.github/pull_request_template.md`; the dot-prefixed `.gitignore` link is also not rewritten | Targets exist in the repository, but are outside the staged local-docs view. Use the repo copies until a governance-asset routing policy is agreed. |
| Local site: three career sample CSV links previously failed in the generated site | Fixed in the site staging script; the repository content was not changed. |

The other pre-existing external URLs were not exhaustively re-audited in
this phase. The root `INDEX.md`, machine-readable indexes and numbered landing
pages are navigation aids, not verification records.

## What is not verified or not done

- No SAP example was executed, activated or syntax-checked in a named SAP
  system. The labs are specifications with synthetic fixtures, not claims
  that the projects or their benchmarks have run. Edition/FPS, ABAP language,
  release contracts and authorizations must be checked before implementation.
- Matrix scores, workload sizes, acceptance thresholds and cost assumptions
  are examples. Verify CDC subscriber and join support, RAP draft and OData
  behavior, BTP region/entitlements, external API release and IBP integration
  route in the actual target.
- Job market evidence still lacks Malaysia, Thailand and Japan. This phase
  did not re-research rates, market rankings or certification weights.
- Full case studies, additional executable lab code, scored skill inventory,
  gap assessment, extended learning roadmaps, and release/ZIP packaging are
  out of scope for this continuation. No version tag or deployment was made.

## Copyable code evidence (2026-12-16 IST)

The code landing page, RAP project notes, Start Here and canonical agent
instructions now distinguish documentation, target syntax/activation and
actual runtime evidence. The pre-copy checklist requires exact release,
syntax dialect, standard identifier/signature and custom dependency
verification. No examples were altered, activated, or given a stronger
verification claim in this pass.

## Cross-edition and legacy follow-up (2026-12-16 IST)

- Updated agent guidance to fix the distinction between C1 key-user visibility,
  C3 configuration content and C4 AMDP use. Agent configs were regenerated
  from the canonical file. The evidence playbook and R/3/ECC guide do not
  change raw release matrix claims or imply upgraded target compatibility.
- Added ten synthetic cases and a visitor-facing Start Here path. Validated
  236 indexed documents and 435 registered sources, rendered local docs, and
  checked that the generated Start Here targets resolve. Two known
  governance-link warnings remain. No target SAP system or real phone was
  used to validate the exercises or site.
- A focused reachability pass on 35 source URLs initially returned 30 HTTP
  200 and five HTTP 403, with no HTTP 404. Removed four inaccessible inherited
  references from the new cases in favor of official alternatives without
  touching the earlier modules. SAP's official R/3 history was readable in
  search excerpts; the direct automated request returned 403. The independent
  SAP ERP enhancement-pack documentation corroborates the distinction between
  R/3 and ERP 6.0. Review raw URLs manually if link accessibility is critical.
- `research/cross-edition` is based on the verified PR #1 tip for this
  batch. The branch was locally validated and held outside a new PR to avoid
  an extra GitHub Actions run; no workflow/visibility policy was changed.
- Next priorities: close meaningful release evidence gaps, deepen classic
  operations (forms, batch, authorization, monitoring), finish the remaining
  cases, and assess material for an independently approved public release.

## Phase 3 continuation

### Baseline and scope

- Started from GitHub main at `7164e679fefc0a1c30f74d52335da4d1a07388a9`.
  The cloud shell could not authenticate a private clone. The authorized
  GitHub connection retrieved the files at that exact commit; all 339
  blob hashes and the full Git tree were matched before changes.
- Baseline: 237 documents, 436 sources, zero repository validation errors
  or warnings. Generated indexes, config consistency and freshness passed.
  The initial local docs build retained the two old governance warnings.
- Baseline GitHub history checks were green on main. The local exact-tree
  snapshot compressed history into a synthetic commit, so the three
  existing public-CDS-name false positives had different commit prefixes.
  The findings matched the already-ignored locations and rule; the
  snapshot-only scan mapped those fingerprints in a temporary local
  ignore file. No scanner, configuration or committed ignore was changed.
- Done in seven commits: troubleshooting (21 cases), six cheat sheets,
  three standalone ABAP exercises with seven unit-test cases, a 19-domain
  skills rubric and gap assessment, three longer roadmaps, 100 expanded
  Expert/Architect model answers, and final verification/packaging.

### Validation

| Check | Result and limit |
| --- | --- |
| Repository and generated indexes | 254 document records, 484 source entries, no validator errors/warnings; indexes, agent config and freshness checks passed. |
| Git checks and secret scan | Diff whitespace and local staged Gitleaks passed for all seven commits; range check covers all seven commits, not unrelated history. |
| Interview bank | Preserves 300 question IDs and prompts; exactly 100 Model answer lines changed, in the Expert and Architect sections only. |
| Tracker | Generated and reopened at 5, 10 and 15 hours/week. 52 weeks, 12 starter focuses, 150 topic rows, 19 skills and four sheets; skills formula, input validation and filter ranges checked. No desktop Excel recalc or visual check. |
| Local site | Rebuilt without the prior broken governance paths. The three links now point at the private GitHub source files rather than paths absent from site staging. No site was deployed. |
| Official-source reachability | Focused check of 132 distinct URLs cited by the Phase 3 content or inherited by its touched pages: 130 HTTP 200, 2 HTTP 403, no HTTP 404. This is reachability, not proof of SAP behavior, edition or page anchor. |

### Open issues and unverified items

- The two HTTP 403 SAP Community pages are
  [application logs for cloud application jobs](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/create-application-logs-and-attach-it-to-application-job-in-abap-cloud/ba-p/13574237)
  and [ATC recommendations for Clean Core](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130).
  Treat that direct response as restricted, not a broken URL or replacement
  for target-system verification. Refer to the earlier report sections for
  inherited 404s outside the Phase 3 audit.
- No SAP backend was available. The three new exercises were not
  syntax-checked, activated or run in SAP; their unit cases and console
  results are expected behavior, not verified outcomes. No real SAP
  incident or customer system was used. Edition, release, assigned roles,
  and runtime behavior still need checking on the target.
- Scoring weights and level anchors are editorial learning guidance, not
  market measurements. No market research was repeated; Malaysia, Thailand
  and Japan are still not in the sample. Validate the system-based roadmap
  exercises and workbook with a learner in a compatible sandbox.
- At least ten case studies, broader code coverage, open release/API claims,
  desktop Excel and mobile site review, and final release/ZIP packaging
  remain. No tag, publication or visibility change was made.

## Phase 4: v1.0 private review candidate

This is an untagged candidate for private review, not a release tag,
a GitHub Release, or an assertion that all SAP examples are proven.

### Baseline and changes

- Baseline: GitHub main at `6ab894c15f0f38170bcdcd871479ee3710abe3ba`, after PR #3
  merged. A shell clone could not authenticate; the authorized GitHub connection
  supplied 367 files, and every blob SHA and the entire Git tree matched before
  checks. Main's GitHub [quality](https://github.com/DigitalRi/sap-engineering-knowledge-base/actions/runs/49719688100)
  and [private docs build](https://github.com/DigitalRi/sap-engineering-knowledge-base/actions/runs/49719688184)
  passed; local baseline validated 254 records and 484 sources with no errors or
  warnings. Local Gitleaks used a temporary mapping for the same three already
  reviewed historic public-CDS false positives, because the snapshot commit
  has a different SHA. No ignore or workflow change is included.
- The 21 new template files cover all 22 forms listed in the specification:
  deployment and transport each have an independent form in one file.
  The original learning-module template remains. There are 20 synthetic cases,
  57 glossary terms, six self-contained ABAP exercises in all, and a release
  maintenance guide.
- Checked all 38 previously unverified release cells. Result: 22 available,
  seven partial, seven not available in the compared scope, two unverified.
  Reviewed all 15 explicitly open catalogue/API claims without upgrading
  broad or target-bound claims; the procurement screen BAdI is no longer
  presented as Level B without evidence. See the
  [cell-by-cell evidence record](36-Release-Compatibility/03-release-and-api-evidence-review.md).

### Checks and packaging

| Check | Evidence and limits |
| --- | --- |
| Repository | 288 document records, 565 source entries, zero strict validation errors/warnings; indexes, agent configs, freshness and Git whitespace checked. |
| Release matrix | Compared all 54 rows and 270 cells between Markdown and JSON; 38 former unknowns have individual dated reasons and source IDs. |
| Secret scanning | New staged changes scanned at each checkpoint; the local Gitleaks range covers the seven Phase 4 commits rather than unrelated history. |
| Source audit | 81 distinct new source URLs checked for direct reachability: 78 HTTP 200, 3 HTTP 403, 0 HTTP 404, 0 other or unavailable. A response code does not verify a claim or anchor. |
| Excel and site | Tracker variants generated and reopened at 5, 10 and 15 hours/week. MkDocs built privately in strict mode; targeted rendered links and search entries checked. No mobile or desktop Excel visual test. |
| Private ZIP | Tracked source snapshot plus generated site, three trackers, and a checksum manifest. No Git history, cache, environment credentials or personal progress workbooks. No public repository, release, ZIP or site published. |

### Outstanding verification

- Still unverified: SAP object changelog checks originating from S/4HANA 2025/FPS and
  delivery of general ABAP typed literals in ABAP environment 2611. SQL/CDS
  typed literals, roadmap targets and earlier upgrade directions are not substitutes.
- No SAP system was available. The three new examples and their eight intended
  unit tests, earlier examples, case procedures, and release-dependent API
  behavior are not activated or runtime tested. Rehearse the six small ABAP
  exercises and one full RAP workflow first in an approved sandbox.
- The older forms-learning source `SRC-REPL-013` returned HTTP 404 in a focused
  check. The new forms case cites different official material. Restricted or
  snippet-only sources keep their labels; use the source registry for provenance.
- Job-market coverage still lacks Malaysia, Thailand and Japan. The private
  ZIP contains the existing research data, not a cleared redistribution copy.
  The private preview does not waive the repository's separate publication review.
