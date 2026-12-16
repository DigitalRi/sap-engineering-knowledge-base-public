---
id: SAP-PROJ-RESEARCH-PLAN-001
title: Phase 1 research plan and scope validation
domain: PROJ
type: plan
difficulty: mixed
priority: n/a
related_topics: [SAP-PROJ-SPECIFICATION-001, SAP-PROJ-CONTINUATION-001]
deployment_models: [NOT_APPLICABLE]
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
tags: [research-plan, scope, methodology, governance]
aliases: [phase 1, scope validation]
sources: [SRC-CC-001, SRC-CC-002, SRC-AI-001]
---

# Phase 1 research plan and scope validation

Research date: **2026-12-15**. Author: AI research agent (Claude), working
for the repository owner. This plan validates the scope in the
[original specification](ORIGINAL-SPECIFICATION.md), records where the scope
had to be corrected or extended, and defines how each phase is researched,
written and verified.

## 1. Scope validation: what changed since the specification's assumptions

The specification is current in most areas. Five points needed correction
or emphasis after checking primary sources on the research date.

| # | Specification assumption | Finding on 2026-12-15 | Consequence for the knowledge base |
| --- | --- | --- | --- |
| 1 | "Three-tier extensibility model and its current relevance" | SAP evolved the 3-tier model into the **Clean Core level concept (Levels A, B, C, D)** for S/4HANA Cloud Private Edition and on-premise. The ABAP extensibility guide was updated in August 2025 to match. The 3-tier model is now historical context. (SRC-CC-001) | 03-Clean-Core is built around Levels A to D. Tier terminology is explained only as a mapping for older material. |
| 2 | Clean Core governance through "ABAP Cloud readiness" ATC checks | SAP now recommends new ATC checks in a *Clean Core* category (*Usage of APIs*, *Allowed Enhancement Technologies*, and others) and a predefined variant `ABAP_CLEAN_CORE_DEVELOPMENT` (BTP ABAP environment, S/4HANA 2025 FPS01+), with an SAP Note path for 2023. Central ATC on SAP BTP is SAP's recommended governance set-up. (SRC-CC-002) | Governance module and ATC set-up guide use the new checks; old readiness checks are documented as the Level A gate only. |
| 3 | AI tooling as an emerging area | **Joule for Developers, ABAP AI capabilities** announced agentic orchestration in Eclipse (ADT) and VS Code with an ABAP MCP server, availability for S/4HANA Cloud Private Edition 2021 and later, a commercial model based on AI Units, and support for third-party agents and LLMs, with general availability stated for June 2026. (SRC-AI-001) | 18-AI-Engineering covers SAP's agentic tooling as generally available (to be re-verified each quarter) and treats third-party agents with MCP as a first-class workflow. |
| 4 | ABAP Development Tools = Eclipse | SAP announced ABAP development tools for **Visual Studio Code** on the VS Code marketplace in 2026. (SRC-AI-001 links the announcement) | DevOps and tooling modules cover both IDEs; release availability goes to 36-Release-Compatibility. |
| 5 | Data and analytics stack | SAP Business Data Cloud is part of SAP's data strategy alongside Datasphere and BW. | 11-Data-Analytics explains positioning for an ABAP developer; volatile facts go to the radar. |

Additional topics added beyond the specification (the specification asks
to extend scope when gaps are found):

- **Changelog for SAP objects** as the mechanism behind Clean Core Level C.
- **Cloudification Repository** (`SAP/abap-atc-cr-cv-s4hc` on GitHub) as the
  machine-readable source of released and classic API classifications, and
  how to use it from agents.
- **ABAP for VS Code** and ADT tooling choices.
- **AI Units** commercial model, because it affects whether ABAP AI is usable
  in a given company.
- **Agentic custom code migration** in 17-Migration.

## 2. Constraints and honest limitations

| Constraint | Effect | Mitigation |
| --- | --- | --- |
| No SAP system access for the authors | No code can be executed or syntax-checked. | Every example carries a verification label; target-system checks are listed. Owner can promote labels after running examples in a trial system. |
| SAP Notes need an S-user | Note content cannot be read. | Cite a Note number only where an SAP-authored public source references it; mark `access: restricted`. |
| Some SAP pages block automated retrieval | Certain PDFs and pages could not be fetched. | Record `retrieval` status in the source registry; prefer the equivalent SAP Help page. |
| Job boards limit automated access | A sample of 100+ postings may not be reachable in one session. | Phase 3 documents the real sample size, dates, queries and deduplication; no market-wide claims from small samples. |
| Salary data is sparse and noisy | Ranges may be unreliable. | Use multiple published sources, show ranges with source and date, label confidence. |
| One research session cannot cover everything at depth | Risk of shallow content. | Phase order prioritises P0 domains (Clean Core, ABAP Cloud, CDS, RAP, modern ABAP). `PROJECT-STATUS.md` records exactly what remains. |

## 3. Source hierarchy

Sources are ranked as in the specification (1 = SAP Help Portal ... 16 =
open-source communities) and stored with `authority_rank` in
`metadata/sources/*.yaml`. A significant technical claim needs a rank 1 to 10
source, or an SAP-authored SAP Community post (rank 12) that is current. A
member-authored community post alone is not enough for a recommendation;
it can support an "observed in practice" statement.

## 4. Phase plan

| Phase | Output | Folders | Verification approach |
| --- | --- | --- | --- |
| 1 Research planning | This plan, repository foundation, schemas, validators, CI | 00-Project, metadata, scripts, .github | Validator passes |
| 2 Ecosystem research | Source registry, release compatibility, radar inputs | 34, 35, 36 | Primary sources, dated |
| 3 Job market | Market report with documented sample | 20 | Sample log, dedup rules |
| 4 Skills and prioritisation | Assessment, scoring model, skill matrix | 00-Assessment, metadata/skill-matrix.json | Published formula; evidence vs judgment split |
| 5 Modern ABAP and architecture | Modules | 01, 02 | ABAP Keyword Documentation |
| 6 Clean Core and ABAP Cloud | Modules, decision trees, governance | 03, 04 | SAP extensibility guide, SAP Help |
| 7 CDS, RAP, HANA | Modules, RAP projects | 05, 06, 07 | ABAP Keyword Docs (CDS), RAP Help |
| 8 BTP, CAP, integration | Modules | 08, 09, 10 | SAP Help, Discovery Center, Capire |
| 9 Functional and industry | IBP, Retail, Fashion track | 11, 12 | SAP Help, Learning |
| 10 Engineering, security, DevOps | Modules | 13, 14, 15, 16, 17 | SAP Help, Clean ABAP guide |
| 11 AI and enterprise architecture | Modules, prompt library | 18, 19, 29 | SAP Help, vendor docs |
| 12 Projects and cases | 10 projects, 20 case studies, code library | 23, 24, 30, 31 | Labels on every example |
| 13 Interviews and certifications | Question bank (300+), cert roadmap | 21, 22 | SAP Learning |
| 14 Learning roadmap | Weekly plans, tracker (Excel) | 33 | Effort sanity checks |
| 15 KB assembly | Indexes, glossary, cheat sheets, catalogue, matrices | root, 25, 26, 27, metadata | Index build |
| 16 QA | QUALITY-REPORT.md | root | Validator, link check, review checklist |
| 17 Packaging | Releases, ZIP, docs site | root | Release checklist |

## 5. Review responsibilities

The specification asks for independent review roles. Each domain is written
by one author agent and reviewed by a second pass with a checklist:

| Review role | Checklist focus |
| --- | --- |
| ABAP language correctness | Syntax matches ABAP Keyword Documentation for the stated release |
| Clean Core compliance | Level classification justified with the extensibility guide |
| CDS and RAP correctness | View entity vs DDIC view; BDEF syntax; draft rules |
| SAP architecture | LUW, locking, update task statements |
| BTP and integration | Service names current; security flows correct |
| Performance | No invented measurements; illustrative numbers labelled |
| Security | Authorization in every example; no secrets |
| Career and market | Sample sizes stated; dates on salaries |
| Documentation consistency | Template followed; links valid |
| KB integrity | IDs unique; indexes rebuilt |

## 6. Definition of done for a module

1. Front matter validates and `last_verified` reflects a real check.
2. Every significant claim has a source ID or a judgment callout.
3. Every code block has a metadata table with a verification category.
4. Exercises, interview questions and a mastery checklist exist.
5. Related topics are bidirectional.
6. The module is listed in its folder `README.md`.
