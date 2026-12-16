---
id: SAP-CAREER-METHOD-001
title: "Career and market research: method, sample and limitations"
domain: CAREER
type: report
difficulty: foundation
priority: P2
related_topics:
  - SAP-CAREER-DATA-001
  - SAP-CAREER-DEMAND-001
  - SAP-CAREER-SALARY-001
  - SAP-CAREER-COUNTRIES-001
  - SAP-CAREER-PATHS-001
deployment_models: [NOT_APPLICABLE]
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 1
tags: [career, job-market, research-method, sampling, bias, salary, exchange-rates]
aliases: [market research method, job sample method]
sources: [SRC-MKT-001, SRC-MKT-002, SRC-MKT-003, SRC-MKT-004, SRC-MKT-005, SRC-MKT-006, SRC-MKT-007, SRC-MKT-008, SRC-MKT-009, SRC-MKT-010, SRC-MKT-011, SRC-MKT-012, SRC-MKT-013, SRC-MKT-014, SRC-MKT-015, SRC-MKT-016, SRC-MKT-017]
---

# Career and market research: method, sample and limitations

| Attribute | Value |
| --- | --- |
| Difficulty | Foundation |
| Estimated effort | 1 hour to read; about 1 day to repeat the collection |
| Market relevance | High - every number in this folder depends on this method |
| Future relevance | Medium - the method is reusable; the numbers expire within months |
| Clean Core relevance | Not applicable |
| Products and releases | Not applicable |
| Deployment models | Not applicable |

> **Release note:** Collection date 2026-12-15. Job markets move quickly; treat every count and salary in this folder as a snapshot and repeat the collection at least quarterly.

## 1. Executive summary

The career documents in this folder rest on three evidence sets:

1. A **documented sample of 194 unique SAP technical job postings** seen on 2026-12-15 across India, Germany, the UK, the Netherlands, Switzerland, the UAE, the US, remote roles and Singapore. The data and its dictionary are in [data/README.md](data/README.md).
2. **Public salary sources**: IT Jobs Watch (UK advertised salaries and rates), the Eursap SAP Salary and Rate Guide 2026/2027 (recruiter guide for Germany, the Netherlands, Switzerland and the UK), StepStone (Germany), Payscale (India, UAE, Switzerland), plus salaries printed in the sampled postings.
3. **Exchange rates** from the European Central Bank reference rates of 2026-12-14, with the UAE dirham converted through its US-dollar peg.

The sample is large enough to show **which skills appear together and how markets differ in emphasis**. It is **not** a statistically representative picture of any national market, and it must not be quoted as one.

## 2. Job posting collection

### 2.1 Tool and window

Postings were collected with a job-search aggregation tool that queries indexes of LinkedIn, Indeed country sites, Glassdoor and employer applicant tracking systems (Workday, Workable, SmartRecruiters, Lever, join.com and others). Searches were limited to postings from the previous **60 days** (90 days for one low-volume query). Reported posting dates run from 2026-10-16 to 2026-12-15.

The tool's credit quota ran out on 2026-12-15 after the last batch, so no further queries were possible in this pass. Optional extra markets (Malaysia, Thailand, Japan) were therefore not sampled; Singapore has only three postings.

### 2.2 Queries

| Query | Locations |
| --- | --- |
| SAP ABAP developer | Germany, India, UK, Netherlands, Switzerland, UAE, US, remote |
| SAP RAP ABAP Cloud developer | India |
| SAP technical architect | India, US, UK, Germany |
| SAP BTP developer | Germany, India, UK, remote |
| SAP BTP | Switzerland |
| SAP solution architect S/4HANA | UAE |
| SAP developer | Netherlands |
| SAP Entwickler ABAP | Switzerland |
| SAP clean core architect | no location filter |
| SAP ABAP | Singapore |

The query list is itself a bias: it looks for ABAP, BTP and architect roles, so it will find those skills more often than a neutral query would.

### 2.3 Scope filter

A posting was kept only if its title named SAP or ABAP and the role was technical (development, technical consulting, technical or solution architecture, integration, technical lead). Removed:

- non-SAP roles that matched on words such as "Commerce Cloud", "ServiceNow" or "Sitecore";
- SAP Basis administration roles;
- purely functional roles (finance, logistics or HR process consultants without development);
- internships.

272 raw results gave **29 exclusions** and **49 duplicates**, leaving **194 rows**.

### 2.4 De-duplication

Syndicated listings were collapsed by normalised (employer, title) pairs and by URL. Special cases: one employer's posting syndicated three times was kept once; one multi-country remote posting listed for Germany, the UK, the Netherlands and Switzerland was kept once as `Remote (multi-country)`; several agency reposts of the same job were merged. Different jobs with the same title at the same employer in different cities may still have been merged; this undercounts large employers slightly.

### 2.5 Classification

- **Country** comes from the posting location. Remote postings keep their country where one was given.
- **Seniority** is derived from title words. 94 of 194 titles give no level, so seniority shares are weak.
- **Employer type**: recruitment agencies and staffing firms are `unknown` because the real employer is hidden (87 rows). SAP partners and IT services firms are `consultancy` (70). Companies running SAP for their own business are `end-user` (33). SAP software vendors are `product company` (4).
- **Skills** are found with keyword rules on the title plus the text the tool returned. Rules were checked against false positives (for example "platforms" is not "Forms", "Germany" is not the German language, "performance bonus" is not performance tuning).

### 2.6 How much text was read

| Coverage | Postings | Effect |
| --- | --- | --- |
| Full description | 88 | Skill counts reliable |
| Search snippet | 53 | Undercounts skills |
| Short summary recorded at collection | 43 | Undercounts minor skills |
| Title or snippet only | 10 | Mostly title skills only |

Because 106 rows have only partial text, **all skill shares are lower bounds**. The demand analysis therefore also reports the 88 full-description postings separately.

### 2.7 Status of the postings

Most rows were **not** confirmed on the employer's own career page. A listing can be closed, re-posted or a recruiter's speculative advert. Every row has its URL so it can be checked.

## 3. Salary collection

| Source | Type | What it measures | Confidence |
| --- | --- | --- | --- |
| IT Jobs Watch (SRC-MKT-003 to 005) | Advertised salaries and rates in UK job ads, rolling 6 months | Advertised base or day rate | Medium-high for the UK |
| Eursap guide 2026/2027 (SRC-MKT-006 to 009) | Recruiter salary and rate guide | Base salary bands and contractor day rates (what the contractor receives) | Medium; methodology not reviewed |
| StepStone (SRC-MKT-010) | Salary check from a German job board | Gross annual salary for the title | Medium; sample size not stated |
| Payscale (SRC-MKT-011 to 013) | Self-reported profiles | Base salary | India source remains in scope; UAE and Swiss URLs returned HTTP 410 on 2026-12-16 and are retained for historical provenance only |
| Postings in the sample (SRC-MKT-014 to 017) | Ranges printed by employers or boards | Advertised range, sometimes total pay | Low individually; useful as cross-checks |

Rules applied:

- **Base salary, total compensation and contract rates are kept apart.** Day and hourly rates are never annualised into salaries, because utilisation, holidays and costs differ.
- Ranges printed in US postings are often wide pay-transparency bands covering several levels; they are shown as listed, not as typical pay.
- Every figure carries a source ID and a confidence label. No figure was estimated where no source gave one.

## 4. Exchange rates

All conversions to Indian rupees use the **ECB euro reference rates for 2026-12-14** (SRC-MKT-001), fetched on 2026-12-15:

| Currency | Per EUR (ECB) | INR per 1 unit (derived) |
| --- | --- | --- |
| EUR | 1 | 99.15 |
| USD | 1.0754 | 92.19 |
| GBP | 0.83538 | 118.68 |
| CHF | 0.9306 | 106.54 |
| SGD | 1.3968 | 70.98 |
| AED | via USD peg 3.6725 (SRC-MKT-002) | 25.10 |

INR values are rounded to the nearest lakh (1 lakh = 100,000). Exchange-rate conversion says nothing about purchasing power, tax or cost of living; a higher INR figure abroad is not a higher standard of living by itself.

## 5. Known biases and limitations

1. **Query bias.** Queries asked for ABAP, BTP and architect roles, which inflates those skills and roles.
2. **Board bias.** LinkedIn (70) and Indeed (65) dominate. Indian portals such as Naukri, and Gulf portals, were not queried; a UAE salary portal needed JavaScript and could not be read. India and the UAE are therefore under-represented relative to their real SAP job volume.
3. **Agency noise.** 45 percent of rows have an unknown employer; some may be duplicates of each other that could not be detected.
4. **Small cells.** UAE (5), Switzerland (10), Netherlands (14) and the UK (18) are too small for percentages to mean much; read them as examples, not shares.
5. **Partial text.** See section 2.6. Skills that appear late in long descriptions (testing, ATC, Git) are most undercounted.
6. **Snapshot.** Two months of postings in late 2026; seasonality and the end-of-year hiring dip are not controlled.
7. **Salary sources disagree.** Recruiter guides tend to sit above job-board salary checks. Where they disagree, both are shown.
8. **No paid data.** No subscription salary surveys or SAP-published labour statistics were used.

> **Expert judgment:** Use the sample to answer "which skills does a credible SAP technical posting ask for, and how does that differ between markets" - not "how many SAP jobs exist" or "what is the average salary".

## 6. How to repeat the research

1. Re-run the query list in section 2.2 with the same 60-day window, and add Indian and Gulf portals if a tool can reach them.
2. Append rows to the CSV with new IDs and the new `date_seen`; keep the old rows.
3. Run `python3 20-Career-Market-Research/data/analyse_sample.py` and compare tables with the previous snapshot.
4. Refresh exchange rates from the ECB and record the reference date.
5. Re-read the salary sources and update the source registry fragment `metadata/sources/market.yaml`.

## Sources

SRC-MKT-001 to SRC-MKT-017 in `metadata/sources/market.yaml`.
