---
id: SAP-CAREER-DATA-001
title: "Job postings sample: data dictionary"
domain: CAREER
type: reference
difficulty: foundation
priority: n/a
related_topics:
  - SAP-CAREER-METHOD-001
  - SAP-CAREER-DEMAND-001
deployment_models: [NOT_APPLICABLE]
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
tags: [career, job-market, dataset, csv, data-dictionary]
aliases: [job postings CSV, market sample data]
sources: [SRC-MKT-014, SRC-MKT-015, SRC-MKT-016, SRC-MKT-017]
---

# Job postings sample: data dictionary

This folder holds the documented sample of SAP technical job postings used by the
career and market research documents, and the script that summarises it.

| File | What it is |
| --- | --- |
| `job-postings-sample.csv` | 194 unique, in-scope SAP technical postings seen on 2026-12-15 |
| `analyse_sample.py` | Reads the CSV and prints the Markdown tables used in [02-skill-demand-analysis.md](../02-skill-demand-analysis.md). Run from the repository root: `python3 20-Career-Market-Research/data/analyse_sample.py` |

How the sample was collected, filtered and de-duplicated is described in
[01-research-method.md](../01-research-method.md). Read the limitations there before
quoting any number from this file.

## Columns

The first twelve columns are the ones the research plan asked for. The last five were
added to make bias visible.

| Column | Meaning |
| --- | --- |
| `sample_id` | Stable row ID, `JP-001` to `JP-194`. Not a posting ID. |
| `date_seen` | Date the posting was returned by the search tool (2026-12-15 for every row). |
| `country` | Country of the job location. A posting open to several countries is labelled `Remote (multi-country: ...)`. |
| `city_or_remote` | City as written in the posting, or `Remote`. |
| `role_title` | Title as written (original language kept). |
| `seniority` | Derived from the title: `trainee`, `junior`, `mid / unspecified`, `senior`, `lead`, `architect`. Most postings do not state a level in the title, so `mid / unspecified` is a catch-all, not a finding. |
| `employer_type` | `end-user` (company running SAP for itself), `consultancy` (SAP partner, system integrator or IT services firm), `product company` (SAP software vendor or ISV), `unknown` (recruitment agency, staffing firm, or advertiser not identifiable). Individual recruiters are never named. |
| `skills_mentioned` | Semicolon list of normalised skill labels found by keyword rules in the title and the text the tool returned. See the skill labels below. |
| `salary_listed` | Salary or rate exactly as listed (or as normalised by the job board), blank if none. |
| `currency` | ISO currency code of `salary_listed`, blank if none. |
| `source_domain` | Host name of the posting URL. |
| `source_url` | Posting URL returned by the search tool. Postings expire; a dead link does not mean the row was invented. |
| `posted_date` | Posting date reported by the job board (2026-10-16 to 2026-12-15). |
| `role_family` | Derived role group used in the analysis (for example ABAP developer, BTP / CAP developer, Technical architect). |
| `remote_flag` | `yes` if the board or the text marked the job as remote; hybrid is `no`. |
| `employment_type` | As reported by the board (full time, contract, freelance and so on); not normalised. |
| `description_coverage` | How much text the skill rules could read: `description` (full description), `snippet` (search snippet), `transcribed_summary` (short summary of the description recorded during collection), `title_or_snippet`, `title_only`. |

## Skill labels

`ABAP Cloud`, `RAP`, `CDS`, `AMDP`, `ABAP OO`, `Modern ABAP syntax`, `BTP`, `CAP`,
`Fiori/UI5`, `OData`, `Clean Core`, `S/4HANA`, `S/4HANA migration`, `HANA`,
`Integration Suite`, `PI/PO`, `IDoc/BAPI/RFC`, `Enhancements/BAdI`, `Forms`,
`Workflow/BRF+`, `Events/Event Mesh`, `AI`, `ABAP Unit/testing`, `ATC/code review`,
`DevOps/Git/gCTS`, `Performance tuning`, `Java/Node.js/JS`, `IBP`, `Retail`,
`EWM/TM/logistics`, `FI/CO`, `SD/MM`, `HCM/SuccessFactors`, `IS-U/Utilities`,
`Security/authorisations`, `SAP Build`, `Certification`, `German language`,
`Dutch language`, `Security clearance/citizenship`.

A label means the posting mentions the topic at least once. It does not say whether
the skill is mandatory or preferred: the keyword rules cannot tell the two apart
reliably, so that split is discussed qualitatively in the demand analysis.

## Rules for changing this file

- Never add a row that a search tool or a page did not actually return.
- Keep `sample_id` values stable; append new rows with new IDs and a new `date_seen`.
- Do not add company names as a column. Employer identity stays in the URL only.
