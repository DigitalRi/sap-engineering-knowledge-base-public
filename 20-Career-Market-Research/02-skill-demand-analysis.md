---
id: SAP-CAREER-DEMAND-001
title: "SAP technical skill demand analysis (job postings sample, December 2026)"
domain: CAREER
type: report
difficulty: intermediate
priority: P1
related_topics:
  - SAP-CAREER-DATA-001
  - SAP-CAREER-METHOD-001
  - SAP-CAREER-SALARY-001
  - SAP-CAREER-COUNTRIES-001
  - SAP-CAREER-PATHS-001
  - SAP-CERT-ROADMAP-001
deployment_models: [NOT_APPLICABLE]
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 2
tags: [career, job-market, skill-demand, abap-cloud, rap, btp, clean-core, ai, s4hana-migration]
aliases: [skill demand, job market skills, what employers ask for]
sources: [SRC-MKT-005, SRC-MKT-014, SRC-MKT-015, SRC-MKT-016, SRC-MKT-017]
---

# SAP technical skill demand analysis (job postings sample, December 2026)

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 2 hours |
| Market relevance | High - direct evidence of what postings ask for |
| Future relevance | Medium - a snapshot; trends need repeated samples |
| Clean Core relevance | Shows how often clean core appears in hiring (19 percent of postings) |
| Products and releases | S/4HANA, SAP BTP, ABAP Cloud, RAP, CAP, Integration Suite |
| Deployment models | Not applicable |

> **Release note:** All counts come from 194 postings seen on 2026-12-15 (posted 2026-10-16 to 2026-12-15). Method and bias: [01-research-method.md](01-research-method.md). Data: [data/job-postings-sample.csv](data/job-postings-sample.csv). Tables were produced by `data/analyse_sample.py`.

## 1. Executive summary

- **S/4HANA (50 percent) and SAP BTP (42 percent) are the baseline** of the sample: half the postings name S/4HANA and four in ten name BTP. BTP + S/4HANA is the most frequent pair.
- **The classic ABAP toolkit is still asked for.** In the 88 full-description postings, 49 percent ask for at least one of IDoc/BAPI/RFC, enhancements/BAdIs, forms, PI/PO or workflow, while 40 percent mention ABAP Cloud, RAP or clean core. Most modern postings want both worlds.
- **RAP (21 percent) is named about three times as often as the phrase "ABAP Cloud" (7 percent).** Employers describe the new model through its concrete parts: RAP, CDS, OData, Fiori.
- **Clean core appears in 19 percent overall and 31 percent of architect and lead postings.** It is an architecture-level hiring topic more than a developer-level one.
- **AI is named in 12 percent**, concentrated in technical architect, BTP and dedicated SAP AI roles, mostly in Germany and the US. Joule, Joule Studio and AI agents appear by name in a few German and Indian postings.
- **Certification is rarely required** (6 percent of postings mention one).
- **Language is a hard filter** in German-speaking markets: German appears in 62 percent of German and 70 percent of Swiss postings; Dutch in 11 of 14 Dutch postings.
- **IBP and Retail are almost absent** (one posting each), so the learner's IBP and Retail and Fashion background is a niche differentiator rather than a volume skill.

## 2. Sample shape

| Market | Postings | Share |
| --- | --- | --- |
| India | 64 | 33% |
| United States | 38 | 20% |
| Germany | 37 | 19% |
| United Kingdom | 18 | 9% |
| Netherlands | 14 | 7% |
| Switzerland | 10 | 5% |
| Other / remote (Singapore 3, multi-country remote 1, Latin America 1, Colombia 1, Romania 1, Argentina 1) | 8 | 4% |
| United Arab Emirates | 5 | 3% |

| Role family | Postings | | Seniority from title | Postings |
| --- | --- | --- | --- | --- |
| ABAP developer | 76 | | mid / unspecified | 94 |
| Technical architect | 38 | | architect | 55 |
| BTP / CAP developer | 30 | | senior | 34 |
| Solution architect | 13 | | lead | 8 |
| Consultant (technical) | 10 | | junior | 2 |
| Integration developer | 8 | | trainee | 1 |
| Technical lead | 7 | | | |
| Fiori / UI5 developer | 5 | | | |
| SAP AI developer | 3 | | | |
| Enterprise architect | 3 | | | |
| Clean Core architect | 1 | | | |

Employer type: unknown (agency) 87, consultancy 70, end-user 33, product company 4. Remote flag: 42 postings (22 percent). Contract, temporary or freelance: about 30 postings (15 percent); 51 postings did not state an employment type.

## 3. Skills across all postings

Share = postings mentioning the skill at least once. Lower bounds, because 106 rows have partial text.

| Skill | All (n=194) | Full descriptions only (n=88) |
| --- | --- | --- |
| S/4HANA | 50% | 68% |
| BTP | 42% | 50% |
| Fiori/UI5 | 31% | 43% |
| OData | 28% | 45% |
| CDS | 23% | 30% |
| RAP | 21% | 23% |
| S/4HANA migration | 21% | 39% |
| IDoc/BAPI/RFC | 19% | 31% |
| Clean Core | 19% | 28% |
| ABAP OO | 18% | 23% |
| Integration Suite | 18% | 23% |
| German language | 16% | 20% |
| CAP | 15% | 24% |
| HANA | 15% | 24% |
| Performance tuning | 14% | 26% |
| Enhancements/BAdI | 14% | 25% |
| Security/authorisations | 13% | 24% |
| AI | 12% | 15% |
| Forms | 11% | 16% |
| Java/Node.js/JS | 11% | 17% |
| ATC/code review | 10% | 14% |
| DevOps/Git/gCTS | 10% | 16% |
| AMDP | 8% | n/a |
| ABAP Cloud (phrase) | 7% | n/a |
| Events/Event Mesh | 7% | n/a |
| ABAP Unit/testing | 6% | n/a |
| Certification | 6% | n/a |
| SAP Build | 4% | n/a |
| IBP | 1% | n/a |
| Retail | 1% | n/a |

`n/a`: below the top 25 in the full-description subset; not reported separately.

Reading the gap between the two columns: skills that sit deep in a description (migration, performance tuning, security, enhancements) roughly double when the full text is read. The top of the list does not change.

## 4. Skills by market

Share of each market's postings. Cells with fewer than 15 postings are examples, not shares.

| Skill | India (64) | US (38) | Germany (37) | UK (18) | NL (14) | CH (10) | UAE (5) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| S/4HANA | 47% | 39% | 57% | 56% | 36% | 70% | 80% |
| BTP | 50% | 13% | 51% | 44% | 43% | 50% | 60% |
| Fiori/UI5 | 31% | 11% | 27% | 17% | 71% | 50% | 80% |
| OData | 31% | 16% | 30% | 11% | 50% | 10% | 60% |
| CDS | 27% | 21% | 14% | 11% | 21% | 40% | 60% |
| RAP | 22% | 13% | 16% | 11% | 14% | 50% | 60% |
| S/4HANA migration | 17% | 34% | 30% | 17% | 0% | 0% | 20% |
| Clean Core | 11% | 18% | 19% | 28% | 36% | 10% | 40% |
| Integration Suite | 20% | 8% | 8% | 33% | 21% | 20% | 40% |
| CAP | 22% | 3% | 8% | 17% | 36% | 20% | 20% |
| AI | 8% | 18% | 19% | 6% | 7% | 20% | 0% |
| German language | 0% | 0% | 62% | 6% | 0% | 70% | 0% |

Postings mentioning ABAP Cloud, RAP or clean core: India 17 of 64, Germany 10 of 37, US 8 of 38, UK 5 of 18, Netherlands 6 of 14, Switzerland 5 of 10, UAE 3 of 5.

Observations (from the sample, not market-wide):

- **US postings are migration- and architecture-heavy and BTP-light** (BTP 13 percent, migration 34 percent). Many US rows are pay-transparent architect and consultancy bands.
- **India mirrors the global delivery mix**: BTP and CAP appear as often as in Europe, RAP and CDS slightly above the average.
- **The Netherlands leans to full-stack**: Fiori/UI5 71 percent, CAP 36 percent, Java/Node.js 50 percent.
- **Germany and Switzerland add language as a filter**, and Germany has the largest share of AI mentions together with the US.

## 5. Skills by role family

| Role family | n | Most mentioned skills (share of family) |
| --- | --- | --- |
| ABAP developer | 76 | S/4HANA 51%, ABAP OO 34%, Fiori/UI5 33%, CDS 32%, OData 29%, Enhancements/BAdI 26% |
| Technical architect | 38 | S/4HANA 61%, BTP 47%, S/4HANA migration 34%, Clean Core 29%, Security/authorisations 29%, Integration Suite 26% |
| BTP / CAP developer | 30 | BTP 93%, Fiori/UI5 60%, CAP 57%, OData 47%, S/4HANA 47%, Java/Node.js/JS 37% |
| Solution architect | 13 | BTP 54%, S/4HANA 54%, German language 38%, S/4HANA migration 38%, Clean Core 31% |
| Consultant (technical) | 10 | BTP 80%, Fiori/UI5 30%, Integration Suite 30% |
| Integration developer | 8 | BTP 75%, Integration Suite 75%, S/4HANA 50%, OData 38%, IDoc/BAPI/RFC 38% |
| Technical lead | 7 | BTP, Clean Core and RAP 29% each |

Within the 76 ABAP developer postings: RAP 18, enhancements/BAdI 20, IDoc/BAPI/RFC 17, forms 16, migration 13, ABAP Unit 11, clean core 8, ATC 8, AI 5, the phrase "ABAP Cloud" 4. **A typical ABAP developer posting in this sample still reads as "S/4HANA developer who can also do RAP and Fiori", not as "ABAP Cloud developer".**

Within the 62 architect and lead postings (technical, solution, enterprise, clean core architects and technical leads): S/4HANA 35, BTP 28, migration 21, clean core 19, Integration Suite 13, security 13, RAP 10, AI 9.

## 6. Premium and frequent combinations

| Pair | Postings |
| --- | --- |
| BTP + S/4HANA | 48 |
| Fiori/UI5 + S/4HANA | 39 |
| OData + S/4HANA | 37 |
| BTP + Fiori/UI5 | 37 |
| CDS + S/4HANA | 36 |
| Fiori/UI5 + OData | 36 |
| IDoc/BAPI/RFC + S/4HANA | 34 |
| BTP + Integration Suite | 32 |
| S/4HANA + S/4HANA migration | 32 |
| Clean Core + S/4HANA | 32 |
| CDS + RAP | 31 |

27 of the 42 postings that mention ABAP Cloud or RAP also mention BTP.

Postings with the highest listed pay in the sample combined S/4HANA development with **BTP Integration Suite** (US, USD 148.8k to 306.5k band), **AI** (US senior SAP AI developer, USD 172.5k to 325k band) or **architecture of S/4HANA transformations** (Germany, EUR 95k to 130k). See [03-salary-report.md](03-salary-report.md).

> **Expert judgment:** The combinations that look most valuable for an experienced on-premise ABAP developer are (1) RAP + CDS + clean core on S/4HANA, (2) the same plus BTP side-by-side (CAP or BTP ABAP environment) and Integration Suite, and (3) migration and custom-code remediation experience. These match both the frequency tables and the highest listed salaries, but the salary link rests on a handful of postings.

## 7. Mandatory versus preferred

The keyword rules cannot separate "must have" from "nice to have" reliably. Reading the 88 full descriptions gives a qualitative picture (expert judgment, not a count):

- Usually **mandatory**: years of ABAP on ECC or S/4HANA, ABAP OO, CDS, OData, enhancements and interfaces, and for architects S/4HANA transformation experience.
- Usually **preferred**: RAP, BTP, CAP, clean core, Integration Suite, SAP certification, AI tooling.
- Usually **mandatory where present**: German or Dutch, and security clearance or citizenship (6 postings: 4 US, 2 UK).

Experience expectations, where stated, cluster around 5 to 10 years for senior developers and 10 years or more for architects. This was read from descriptions and not tabulated; treat it as indicative.

## 8. Rising and declining skills

> **Expert judgment:** The labels below combine one snapshot with the UK trend data and SAP's direction; a single sample cannot prove a trend.

| Direction | Skills | Evidence |
| --- | --- | --- |
| Rising | RAP, clean core, BTP (ABAP environment, CAP, Integration Suite), AI and Joule, ATC-based governance | Present in 19 to 42 percent of postings; concentrated in architect roles and newer titles ("Joule developer", "BTP developer - Joule Studio and AI agents", "clean core architect"). UK SAP Developer ads rose from 11 to 51 over two years (SRC-MKT-005). |
| Stable, high volume | S/4HANA development, CDS, OData, Fiori/UI5, interfaces (IDoc, BAPI, RFC), enhancements | The bulk of developer postings |
| Stable, project-driven | S/4HANA migration and custom-code remediation | 21 percent overall, 39 percent of full descriptions; will fall as migrations finish (forecast) |
| Declining | PI/PO (5 percent), SAP Forms beyond Adobe forms, classic Workflow, ECC-only roles | Low shares; SAP's move to Integration Suite and clean core |

> **Forecast:** Roles most exposed to automation by AI coding assistants are routine report, form and interface development described only by tasks. Roles that benefit most are those that combine AI tooling with design responsibility: technical leads and architects who review generated code, govern clean core compliance and design extensions. This is a judgment, not a finding of the sample.

## 9. What this means for the learner

- The learner's existing strengths (CDS, BAdIs, performance tuning, purchasing and supply chain processes, S/4HANA) are present in 14 to 50 percent of postings and remain sellable.
- The fastest gains in visibility come from **RAP, clean core and BTP** (named often, especially in architect roles) and from **AI-assisted development** (named rarely but rising and well paid).
- **IBP and Retail and Fashion** knowledge is a differentiator for a small number of roles, not a volume skill; keep it as a specialism, not the headline.
- Certification is a weak hiring filter in this sample; the value case is in [../21-Certifications/01-certification-roadmap.md](../21-Certifications/01-certification-roadmap.md).

## Sources

Job postings: SRC-MKT-014 to SRC-MKT-017 (individual URLs in the CSV). UK co-occurrence trend: SRC-MKT-005.
