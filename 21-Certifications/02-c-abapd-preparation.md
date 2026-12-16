---
id: SAP-CERT-CABAPD-001
title: "Preparation plan: SAP Certified - Backend Developer - ABAP Cloud (C_ABAPD)"
domain: CERT
type: plan
difficulty: intermediate
priority: P1
related_topics:
  - SAP-CERT-ROADMAP-001
  - SAP-CERT-PRACTICE-001
  - SAP-CAREER-PATHS-001
deployment_models: [BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD, S4HANA_PRIVATE_CLOUD, S4HANA_ON_PREMISE]
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 100
tags: [certification, c-abapd, abap-cloud, rap, cds, joule-for-developers, study-plan, practical-exam]
aliases: [C_ABAPD preparation, ABAP Cloud certification study plan, backend developer ABAP Cloud exam]
sources: [SRC-CERT-001, SRC-CERT-002, SRC-CERT-003, SRC-CERT-005, SRC-CERT-007, SRC-CERT-008, SRC-CERT-009, SRC-CERT-010, SRC-CERT-013, SRC-CLOUD-010]
---

# Preparation plan: SAP Certified - Backend Developer - ABAP Cloud (C_ABAPD)

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate (SAP's label for the journey) |
| Estimated effort | About 100 hours: 67+ hours of listed course time plus practice (at 10 h/week: 10 to 12 weeks) |
| Market relevance | Medium-high - RAP is named in 21 percent of sampled postings |
| Future relevance | High - ABAP Cloud is SAP's development model for new extensions |
| Clean Core relevance | Level A development model; the journey includes a clean core extensibility course |
| Products and releases | SAP BTP ABAP environment; course content stated as equally suitable for SAP S/4HANA Cloud and SAP S/4HANA 2020 or later (SRC-CERT-002) |
| Deployment models | BTP ABAP environment, S/4HANA Cloud public and private, S/4HANA on-premise |

> **Release note:** The exam is marked **Beta Version** of the new practical format (SRC-CERT-002). Format, weights and scoring may change before or after your booking. Re-read the certification page (SRC-CERT-001) the week you book.

## 1. Exam facts (verified 2026-12-15)

| Item | Value | Source |
| --- | --- | --- |
| Official name | SAP Certified - Backend Developer - ABAP Cloud (Beta Version) | SRC-CERT-002 |
| Code | C_ABAPD | SRC-CERT-001 |
| Level | Intermediate | SRC-CERT-002 |
| Format | System-based practical exam, open-book, completed in your own Eclipse with the current ABAP Development Tools | SRC-CERT-001, SRC-CERT-005 |
| Duration | 3 hours | SRC-CERT-001 |
| Pass score | 67% | SRC-CERT-001 |
| Language | English | SRC-CERT-001 |
| Validates | Core ABAP, building applications with RAP, and use of Joule for developers (code generation, explanation, optimisation) | SRC-CERT-002 |
| Access | Learning Hub subscription with exam attempts, or purchased exam attempts; SAP Universal ID with secondary email; Technical Readiness Checklist | SRC-CERT-001, SRC-CERT-008, SRC-CERT-009 |
| Keeping it valid | Annual stay-certified assessment A_ABAPD_2610 (30 minutes, unlimited attempts, +12 months) | SRC-CERT-003 |

### Topic areas and weights

The certification page read through a fetch tool listed three topic areas (SRC-CERT-001):

| Topic area (as listed) | Weight (as listed) |
| --- | --- |
| Using ABAP and Building Data Models | 61% |
| Designing Effective Object-Oriented Code | 21-30% |
| Applying Basic Techniques and Concepts | 11-20% |

> **Unverified:** These weights did not appear in the main page content when scraped directly, and a single 61 percent value next to two ranges looks inconsistent. They may belong to the earlier multiple-choice version. Treat them as indicative and check the live page. The practical exam is task-based, so plan to cover every area rather than optimise by weight.

## 2. Official learning journey

"Acquiring Core ABAP Skills" (SRC-CERT-002) is SAP's recommended preparation. Its steps, in order:

| Step | Item | Listed time | Access |
| --- | --- | --- | --- |
| 1 | Course S4D400 Learning Basic ABAP Programming | 17 h+ | Free course on SAP Learning |
| 2 | Hands-on practice: Basic ABAP Programming | - | Practice system, needs registration and subscription |
| 3 | Course S4D401 Deepening Your ABAP Programming Knowledge (analysis and testing tools, performance, style, structure) | 23 h+ | Free course |
| 4 | Hands-on practice: Intermediate ABAP Programming | - | Practice system |
| 5 | Course S4D430 Building Data Models with the ABAP Dictionary and ABAP CDS (relationships, SQL logic, metadata, access control, extending data models) | 20 h+ | Free course |
| 6 | Hands-on practice: Data modelling in ABAP Dictionary and ABAP CDS | - | Practice system |
| 7 | Course S4D426 Practicing Clean Core Extensibility for SAP S/4HANA Cloud | 7 h+ | Free course |
| 8 | Certification exam | 3 h | Exam attempt |

The journey also offers expert-led "Get started" and "Get certified" live sessions and AI study tools (summaries, podcasts, mind maps) for subscribers. The courses are free to read on SAP Learning; the practice systems and live sessions need a subscription (SRC-CERT-007, SRC-CERT-008).

> **Unverified:** The journey page read on 2026-12-15 lists no separate RAP course, although the exam validates RAP. RAP may be covered inside the listed courses or in other SAP Learning content. Check the journey again when you start, and add RAP-specific material (SAP Developers tutorials, the RAP folder of this knowledge base) if it is still missing.

## 3. Ten-week plan for an experienced on-premise ABAP developer

> **Expert judgment:** The plan assumes about 10 hours a week, strong classic ABAP, CDS and performance experience, and little production RAP. Adjust: skip what you already do daily, but still do the exercises in a cloud system, because ABAP Cloud rules reject much familiar classic code.

| Week | Focus | Activities | Output |
| --- | --- | --- | --- |
| 0 | Set-up | Create the practice environment ([03-practice-environments.md](03-practice-environments.md)); install Eclipse and current ADT; check the Technical Readiness Checklist; confirm exam access route | Working ABAP Cloud project in ADT |
| 1 | ABAP Cloud basics (S4D400, skim) | Language version and released-API rules; classes as entry points; ABAP SQL in ABAP Cloud; note every classic habit that the cloud system rejects | Personal list of "not allowed in ABAP Cloud" items with the released alternative |
| 2 | Deepening (S4D401) | Testing and analysis tools in ADT, ABAP Unit, performance and code structure | ABAP Unit tests for one class; ATC run clean |
| 3 | OO design (S4D401) | Interfaces, inheritance, exceptions, design for testability | Small OO model with tests |
| 4 | Data modelling (S4D430, part 1) | Dictionary tables, CDS view entities, associations, SQL expressions in CDS | Data model for a small purchasing scenario |
| 5 | Data modelling (S4D430, part 2) | Annotations and metadata, access control for CDS, extending data models | Same model with access control and metadata |
| 6 | RAP core | Business object from the data model: behaviour definition and implementation, validations, determinations, actions; service definition and binding; Fiori elements preview | Working RAP application |
| 7 | RAP depth | Draft handling, authorisation in RAP, entity manipulation language (EML) from classes and tests | RAP application with tests |
| 8 | Clean core (S4D426) and Joule for developers | Extension options for S/4HANA Cloud; use Joule for developers (or another assistant if Joule is unavailable on your system) to generate, explain and optimise code, and review every suggestion | Rebuild of one of your classic extensions as a clean core design |
| 9 | Timed practice | Two or three self-set 3-hour tasks: build a small RAP app end to end from a written requirement, under time pressure, with open documentation | Timing notes, gaps list |
| 10 | Close gaps, book | Re-do weak areas; re-read the certification page for changes; book the exam | Exam booked |

**Total:** about 100 hours. Compress to 6 weeks if RAP is already used at work.

## 4. Practice systems

- **SAP Learning Hub practice systems** in the journey (subscription; the exam-attempts product includes 10 hours) are preconfigured for the course exercises (SRC-CERT-002, SRC-CERT-009).
- **SAP BTP ABAP environment trial** is the free alternative for ABAP Cloud and RAP practice (SRC-CERT-010).
- **Local ABAP Cloud Developer Trial:** retired on 2026-11-17 (SRC-CLOUD-010, SRC-CERT-013). Use an authorised, release-matched sandbox when the exercise requires on-stack behaviour.

Details, limits and dates: [03-practice-environments.md](03-practice-environments.md).

> **Unverified:** Whether Joule for developers is available in the free BTP trial was not checked. If it is not, practise the same review discipline with the AI assistant you have, and use the subscription practice systems for Joule itself.

## 5. Exam-day checklist

1. Eclipse and ABAP Development Tools updated to the current release the week before.
2. Readiness checklist passed on the same computer and network.
3. SAP Universal ID with secondary email working; exam attempt visible on the exam page.
4. Documentation bookmarks ready (open-book), including the ABAP keyword documentation.
5. Plan the 3 hours: read all tasks first, finish the data model and the business object skeleton early, then add behaviour.

## 6. After the exam

- Add the badge and a short write-up of a RAP project to your profile; postings value delivered work more than the certificate.
- Diary the stay-certified assessment; without a subscription the certificate cannot be renewed and the full exam must be retaken (SRC-CERT-008).

## Sources

SRC-CERT-001, SRC-CERT-002, SRC-CERT-003, SRC-CERT-005, SRC-CERT-007, SRC-CERT-008, SRC-CERT-009, SRC-CERT-010, SRC-CERT-013, SRC-CLOUD-010.
