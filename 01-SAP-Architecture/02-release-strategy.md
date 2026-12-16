---
id: SAP-ARCH-RELEASES-001
title: "SAP release strategy: S/4HANA releases and feature packs, Public Edition and ABAP environment cycles, and what they mean for developers"
domain: ARCH
type: module
difficulty: intermediate
priority: P0
prerequisites: [SAP-ARCH-DEPLOYMENT-001]
related_topics:
  - SAP-ARCH-DEPLOYMENT-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-REL-MATRIX-001
  - SAP-RADAR-OVERVIEW-001
  - SAP-DATA-BW-001
  - SAP-RETAIL-FUTURE-001
  - SAP-MIG-PATHS-001
  - SAP-MIG-CUSTOM-CODE-001
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT]
minimum_release: "SAP S/4HANA 2023; S/4HANA Cloud Public Edition 2602; ABAP environment 2611"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 6
tags: [architecture, release-strategy, feature-pack, fps, maintenance, public-edition, abap-environment, upgrade, roadmap]
aliases: [release cadence, FPS, feature package stack, 2-year release cycle, "2602", "2608", "2611", S/4HANA 2027]
sources: [SRC-ARCH-003, SRC-ARCH-004, SRC-ARCH-005, SRC-ARCH-006, SRC-ARCH-010, SRC-ARCH-011, SRC-REL-001, SRC-REL-002, SRC-REL-003, SRC-REL-004, SRC-REL-005, SRC-REL-006, SRC-CC-002]
---

# SAP release strategy and what it means for developers

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours (at 10 h/week: under 1 week) |
| Market relevance | High - every project plan, upgrade and feature availability question depends on it |
| Future relevance | High - the gap between cloud and on-premise feature timing shapes skills and architecture |
| Clean Core relevance | Context dependent - upgrade stability is the purpose of clean core |
| Products and releases | S/4HANA 2023, 2025 (next planned 2027); Public Edition 2602, 2608 (next planned 2702); ABAP environment 2608, 2611 (next planned 2702) |
| Deployment models | On-premise, Private Edition, Public Edition, ABAP environment |

## 1. Executive summary

SAP ships ABAP-based ERP features on three calendars:

| Product | Calendar (as of 2026-12-15) | Who decides the upgrade |
| --- | --- | --- |
| SAP S/4HANA on-premise and Cloud Private Edition | New release every **two years** since 2023 (2023, 2025, next planned **2027**). **Feature Pack Stacks (FPS)** every six months in the first two years. **Seven years** mainstream maintenance per release. | Customer (within maintenance; RISE allows one SAP-performed upgrade per year on request) |
| SAP S/4HANA Cloud Public Edition | **Two major releases per year** in February and August (2602, 2608; next planned 2702), plus continuous feature deliveries | SAP |
| SAP Business AI Platform, ABAP environment (formerly SAP BTP ABAP environment) | **Quarterly** releases (for example 2511, 2608, 2611; next planned 2702) plus hotfix collections | SAP |

Sources: SRC-ARCH-004, SRC-ARCH-005, SRC-ARCH-006, SRC-REL-003, SRC-REL-005, SRC-REL-006.

ABAP Cloud features usually appear first in the ABAP environment, then in Public Edition,
and arrive in on-premise and Private Edition with the next two-yearly release. SAP's own
roadmap shows this order explicitly, for example "CDS table entities - extended feature
scope": ABAP environment 2611, Public Edition 2702, S/4HANA and Private Edition 2027
(SRC-REL-003).

For a developer on S/4HANA on-premise this means: what you read about in a 2026 SAP
Community post may not reach your system until 2027 or later, and FPS do not normally
bring new kernel-level language features.

## 2. Learning objectives

1. Explain release, feature pack stack and support package stack for S/4HANA.
2. State the cadence and maintenance rule for S/4HANA from 2023 onwards.
3. Read Public Edition and ABAP environment release names and know how upgrades are
   scheduled.
4. Use SAP's ABAP roadmap to predict when a cloud feature reaches on-premise.
5. Plan development and test activities around FPS and upgrades.
6. Explain the impact of the cadence on clean core and custom code.

## 3. Prerequisites

- [Deployment models](01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001).
- Basic SPAM/SUM and transport concepts.

## 4. Conceptual explanation

### 4.1 Vocabulary

| Term | Meaning | Applies to |
| --- | --- | --- |
| Release | A "heavy-lift" version with data model changes; requires thorough testing and possibly adjustments and training (SRC-ARCH-003) | S/4HANA on-premise / Private Edition (2023, 2025, ...) |
| Feature Pack Stack (FPS) | Non-disruptive features on top of a release, every six months during the first two years (SRC-ARCH-004, SRC-ARCH-005) | S/4HANA on-premise / Private Edition |
| Support Pack Stack (SPS) | Corrections only, after the FPS phase | S/4HANA on-premise / Private Edition |
| Enhancement package | ECC-era concept. SAP does not plan enhancement packages for S/4HANA (SRC-ARCH-003) | ECC only |
| Major release YYMM | Public Edition release in February or August, for example 2608 | Public Edition |
| Feature delivery suffix | `2408.2` = August 2024 release plus two later feature deliveries (SRC-ARCH-006) | Public Edition |
| ABAP environment release YYMM | Quarterly release, for example 2611 GA on 14 Nov 2026 (SRC-REL-006) | ABAP environment |
| ABAP Platform | The technology layer (AS ABAP, ADT, components). ABAP Platform 2023 = SAP_BASIS 758; ABAP Platform 2025 = SAP_BASIS 816 (SRC-REL-001, SRC-REL-002) | On-premise / Private Edition |

### 4.2 S/4HANA on-premise and Private Edition

> **SAP official:** From SAP S/4HANA 2023, SAP moved to a two-year release cycle, with
> seven years of mainstream maintenance per release (previously five) and feature packs
> every six months in the first two years (SRC-ARCH-004, published 15 Sep 2022).

> **SAP official:** Private Edition follows the on-premise release cycle; customers must
> install at least one upgrade every seven years to stay in mainstream maintenance; under
> RISE with SAP customers may request one SAP-performed technical upgrade per year
> (SRC-ARCH-005).

> **SAP official:** SAP S/4HANA 2023 was released on 11 October 2023 on ABAP Platform 2023
> (SAP_BASIS 758) (SRC-REL-002). SAP S/4HANA 2025 and Private Edition 2025 were released on
> 8 October 2025 on ABAP Platform 2025 (SAP_BASIS 816). Releases 1610 to 2023 can be
> upgraded directly to 2025 (SRC-REL-001).

> **SAP official:** SAP's ABAP roadmap lists "SAP S/4HANA 2027" and "SAP S/4HANA Cloud
> Private Edition 2027" as the planned release for many features (SRC-REL-003). This
> confirms that the next release is planned for 2027. No GA date was found.

> **Forecast:** Following the 2023 (October) and 2025 (October) pattern, S/4HANA 2027 is
> likely in Q4 2027. This is an extrapolation, not an SAP date.

Release timeline with feature packs:

| Release | GA | FPS (published dates where verified) | Mainstream maintenance |
| --- | --- | --- | --- |
| S/4HANA 2022 | Oct 2022 (older five-year rule) | FPS01, FPS02 | Check PAM |
| S/4HANA 2023 | 11 Oct 2023 (SRC-REL-002) | FPS01-FPS03 published; later SPS only | Seven years from release; exact date in PAM / SAP Note 2900388 |
| S/4HANA 2025 | 8 Oct 2025 (SRC-REL-001) | FPS01 25 Feb 2026, FPS02 7 Oct 2026, FPS03 expected Q1 2027 (SRC-ARCH-011, independent) | Seven years from release; exact date in PAM |
| S/4HANA 2027 | Planned (SRC-REL-003) | Not announced | Not announced |

> **Unverified:** The FPS dates for 2025 come from an independent site (SRC-ARCH-011).
> SAP confirms FPS01 implicitly: SRC-CC-002 refers to "S/4HANA 2025 FPS01" and SRC-REL-001
> to "2025 FPS01" for SAP-managed client certificates. Check the exact dates in the
> SAP Support Portal.

> **Unverified:** SAP publishes maintenance end dates per release only in SAP Note
> 2900388 and the PAM (SRC-ARCH-003). Independent sites quote "end of 2032" for 2025; that
> is an estimate.

### 4.3 S/4HANA Cloud Public Edition

> **SAP official:** Public Edition has two major releases per year, in February and
> August. Between majors, smaller non-disruptive features are delivered continuously and
> can be activated early; features not activated are switched on with the next major
> release. Customers receive a notification about six weeks ahead; SAP upgrades the test
> system first and development and production about three weeks later (SRC-ARCH-006).

The current releases are 2602 (February 2026) and 2608 (August 2026). SAP's ABAP roadmap
names 2702 and 2708 as next planned releases (SRC-REL-003).

### 4.4 SAP Business AI Platform, ABAP environment

> **SAP official:** The ABAP environment (renamed from SAP BTP ABAP environment in 2026,
> SRC-ARCH-010) delivers releases such as 2511 (available 15 Nov 2025) and 2611 (GA 14 Nov
> 2026), each succeeding the release three months earlier (SRC-REL-005, SRC-REL-006).
> Major upgrade windows are announced in advance with a pre-upgrade option for testing.

The ABAP environment is SAP's fastest ABAP delivery vehicle. It also hosts central ATC, so
new clean core checks reach governance there first (SRC-CC-002).

### 4.5 How a feature travels

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    A[ABAP environment<br/>quarterly: 2611, 2702, 2705] --> B[Public Edition<br/>Feb and Aug: 2702, 2708]
    B --> C[S/4HANA and Private Edition<br/>every 2 years: 2027]
    C --> D[Feature packs FPS01..03<br/>mostly app and non-kernel features]
```

Examples from SAP's roadmap (SRC-REL-003), all planned, not delivered:

| Feature | ABAP environment | Public Edition | S/4HANA / Private Edition |
| --- | --- | --- | --- |
| CDS table entities - extended feature scope (aspects, secondary indexes, transport of content) | 2611 | 2702 | 2027 |
| Typed literals in ABAP | 2611 | 2702 | 2027 |
| Native boolean data type `B` | 2702 | 2702 | 2027 |
| CDS cell-based authorizations | 2702 | 2702 | 2027 |
| Extensibility for CDS table entities (C0 release) | 2705 | 2708 | 2027 |
| RAP change operations for data records | (already in 2511, SRC-REL-005) | not listed | 2027 |

> **Expert judgment:** On-premise developers should not expect kernel or language
> features in an FPS. ABAP language and CDS syntax changes have arrived with the yearly
> or two-yearly releases (ABAP Platform 2023 brought CDS simple types and scalar functions;
> 2025 brought CDS table entities). A community comment on SRC-REL-002 makes the same
> observation; SAP did not contradict it.

## 5. Internal working and architecture

- On-premise and Private Edition run the same ABAP Platform release (SAP_BASIS 758 for
  2023, 816 for 2025). A feature present in "ABAP Platform 2025" is present in both.
- Public Edition and the ABAP environment run continuously updated cloud code lines. The
  ABAP Keyword Documentation for each release flags which language elements are available
  in which environment (SRC-REL-009).
- Released APIs (C1 contract) are stable across releases; when SAP deprecates one, it
  remains available with a successor and ATC reports the usage. That is how cloud code
  survives forced upgrades.
- Classic custom code in on-premise / Private Edition is checked at upgrade time with
  SPAU/SPDD (modifications), ATC and, for Level C, the changelog for SAP objects approach
  (SRC-CC-001).

## 6. Business use cases

- **Upgrade planning:** a Private Edition customer on 2023 decides whether to upgrade to
  2025 now (to get CDS table entities and collaborative draft) or wait for 2027.
- **Feature-driven timing:** a retail customer needs a RAP feature delivered in Public
  Edition 2608; on-premise will get it only with 2027, so the team builds the app
  side-by-side on the ABAP environment in the meantime.
- **Regression budgeting:** a Public Edition customer schedules two regression cycles a
  year, each within the roughly three-week window.

## 7. Technical use cases

- Checking whether a syntax feature exists in your system before using it (ABAP
  Keyword Documentation for your release; ADT shows release-specific docs).
- Choosing the target release in code metadata tables (this knowledge base uses
  "Target release" in every code example).
- Building a multi-release product (partner add-on) that must compile on 2023 and 2025.

## 8. Step-by-step: deciding when a feature is usable for you

1. Find the feature in SAP's ABAP roadmap (SRC-REL-003) or the What's New viewer.
2. Note the planned release per product.
3. Find your system's release and FPS (System > Status, or ADT *Properties* of the
   project; SAP_BASIS component level).
4. If your release is lower: decide between waiting, upgrading, or a side-by-side
   alternative on the ABAP environment.
5. If you build a reusable component for several releases, code against the lowest
   release's feature set and add release-specific variants only behind interfaces.
6. Re-check before go-live: roadmap entries are plans and can move.

## 9. Code examples

**Example 1: reading the release compatibility matrix in this repository**

| Attribute | Value |
| --- | --- |
| SAP product | Not SAP runtime code: repository tooling |
| Target release | Not applicable |
| ABAP language version | Not applicable |
| Deployment model | All |
| Required objects | `metadata/release-compatibility.json` in this repository |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Reflects the matrix as last reviewed; does not query SAP |
| Verification | Illustrative or pseudocode |

```python
import json
from pathlib import Path

matrix = json.loads(Path("metadata/release-compatibility.json").read_text())
column = "s4_2023_op"  # your system: S/4HANA 2023 on-premise / Private Edition
for f in matrix["features"]:
    state = f["availability"].get(column, "unverified")
    if state != "available":
        print(f"{f['id']:<40} {state:<15} {f['feature']}")
```

**Example 2: a multi-release pattern - isolate a newer feature behind an interface**

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 2023 and 2025 (one code base for a reusable component) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects: ZIF_ARTICLE_STORE, ZCL_ARTICLE_STORE_DB |
| Required released APIs | None beyond ABAP SQL on own objects |
| Clean Core | Level A |
| Known limitations | Shows the structure only; persistence details omitted |
| Verification | Illustrative or pseudocode |

```abap
" Contract that callers use on every release
INTERFACE zif_article_store PUBLIC.
  TYPES: BEGIN OF ty_article,
           article_id TYPE c LENGTH 40,
           season     TYPE c LENGTH 4,
         END OF ty_article,
         tt_article TYPE STANDARD TABLE OF ty_article WITH EMPTY KEY.
  METHODS read_by_season
    IMPORTING season          TYPE ty_article-season
    RETURNING VALUE(articles) TYPE tt_article.
ENDINTERFACE.

" Implementation for 2023: reads a classic DDIC table ZARTICLE_SEASON.
" A 2025+ implementation could read a CDS table entity instead, without
" changing any caller. Choose the implementation via a factory.
CLASS zcl_article_store_db DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_article_store.
ENDCLASS.

CLASS zcl_article_store_db IMPLEMENTATION.
  METHOD zif_article_store~read_by_season.
    SELECT article_id, season
      FROM zarticle_season
      WHERE season = @season
      INTO CORRESPONDING FIELDS OF TABLE @articles.
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

- Example 1 lists every feature not marked available for your column, a quick way to
  answer "can I use X on 2023?" against the matrix in
  [36-Release-Compatibility](../36-Release-Compatibility/01-release-compatibility-matrix.md).
- Example 2 shows the design response to a two-year cadence: keep callers on a stable
  interface and swap the implementation when the system reaches the release that offers
  the newer persistence (CDS table entities from 2025, SRC-REL-001).

## 11. Diagrams

```mermaid
timeline
    title ABAP-based ERP release calendar (verified and planned)
    2023 : S/4HANA 2023 GA 11 Oct (2-year cycle starts)
    2025 : S/4HANA 2025 GA 8 Oct : ABAP environment 2502 2505 2508 2511
    2026 : 2025 FPS01 and FPS02 : Public Edition 2602 and 2608 : ABAP environment quarterly up to 2611
    2027 : Planned S/4HANA 2027 : Planned Public Edition 2702 2708 : Planned ABAP environment 2702 2705
```

## 12. Best practices

- Keep a release map per system (release, FPS, SPS) in your team wiki.
- Subscribe to the ABAP roadmap change log and the quarterly ABAP environment release
  posts.
- Test cloud-only features in a trial ABAP environment before they arrive on-premise.
- Use released APIs and ABAP Cloud for new code to make upgrades cheaper.
- Plan an upgrade at least every second release; skipping too far increases simplification
  and adaptation work.

## 13. Common mistakes

1. Expecting the newest RAP or CDS syntax in an FPS.
2. Reading a Public Edition "What's New" and assuming on-premise has it.
3. Treating roadmap entries as delivered features.
4. Forgetting that seven years of maintenance is per release, not per customer
   installation.
5. Planning Public Edition testing without the three-week window.

## 14. Anti-patterns

- **Release freezing:** staying on one release for the full seven years and then facing a
  huge jump.
- **Feature-flag sprawl in custom code** based on SY-SAPRL checks instead of interfaces.
- **Ignoring deprecations:** using APIs that ATC already reports as deprecated.

## 15. Performance considerations

- New releases often include optimisations (for example CDS cardinality syntax in 2023
  helps the optimizer, SRC-REL-002). Measure after upgrades; do not assume.
- Public Edition upgrades can change execution plans of custom CDS views; include
  performance tests in regression.

## 16. Security considerations

- Security features also follow the calendar: OAuth PKCE and TLS 1.3 support came with
  ABAP Platform 2025 (SRC-REL-001). Older releases rely on SPS for security fixes only.
- Staying in mainstream maintenance is a security requirement, not only a support one.

## 17. Testing strategies

- Automate ABAP Unit and API tests so each FPS or cloud upgrade can be regression-tested
  in days.
- In the ABAP environment, use the pre-upgrade option to test early.
- Keep a list of SAP objects used by Level C code and run changelog checks before each
  upgrade (SRC-CC-001).

## 18. Debugging and troubleshooting

| Symptom after upgrade | Check |
| --- | --- |
| Syntax error in custom code | Simplification items, deprecated objects, ATC findings |
| Fiori app behaves differently | RAP/Fiori elements release notes; cache reset |
| Changed results in custom CDS view | Changed base view or annotations; compare with changelog |

## 19. Alternatives and trade-offs

| Strategy | Pro | Con |
| --- | --- | --- |
| Upgrade every release (2 years) | Smaller jumps, newest features | Two-yearly test effort |
| Upgrade every second release (4 years) | Fewer projects | Bigger jumps; still within 7-year maintenance |
| Move to Public Edition | No upgrade projects | Twice-yearly forced upgrades; extension limits |
| Build side-by-side for new features | Cloud speed now | Integration effort, second runtime |

## 20. Real-world enterprise scenarios

1. A Private Edition retail customer on 2023 FPS02 wants CDS table entities for a new
   custom persistence. Options: upgrade to 2025, build in the ABAP environment, or use
   DDIC tables now and migrate later via an interface (Example 2).
2. A partner ships an add-on for 2023 and 2025. It compiles against 2023 features only and
   uses separate packages for 2025-only features, delivered in a separate software
   component version.

## 21. Hands-on exercises

1. Look up your system's SAP_BASIS release and map it to the S/4HANA release.
2. Pick three items from SAP's ABAP roadmap and write down when they reach your system.
3. Draft a two-release upgrade plan for a Private Edition customer on 2023.

## 22. Exercises with reference solutions

**Exercise A.** SAP_BASIS shows 816. Which S/4HANA release is it?
*Solution:* ABAP Platform 2025, so S/4HANA 2025 or Private Edition 2025 (SRC-REL-001).

**Exercise B.** A feature is planned for ABAP environment 2705, Public Edition 2708 and
S/4HANA 2027. Your on-premise system is on 2025. When can you use it?
*Solution:* After upgrading to S/4HANA 2027 (planned), not with a 2025 FPS. Until then,
side-by-side on the ABAP environment.

**Exercise C.** What does "2408.2" mean?
*Solution:* Public Edition August 2024 release plus the second subsequent feature delivery
(SRC-ARCH-006).

## 23. Interview questions and answers

1. **Q: What changed in SAP's S/4HANA release strategy with 2023?**
   A: Two-year release cycle, seven years of mainstream maintenance per release, feature
   packs every six months in the first two years (SRC-ARCH-004).
2. **Q: What is the difference between a release and an FPS?**
   A: A release can change data models and needs a full upgrade project; an FPS adds
   non-disruptive features on the same release (SRC-ARCH-003).
3. **Q: When was S/4HANA 2025 released and on which ABAP Platform?**
   A: 8 October 2025, ABAP Platform 2025, SAP_BASIS 816 (SRC-REL-001).
4. **Q: How often is Public Edition upgraded?**
   A: Twice a year, February and August, plus continuous feature deliveries (SRC-ARCH-006).
5. **Q: How often is the ABAP environment upgraded?**
   A: Quarterly, for example 2608 then 2611 (SRC-REL-006).
6. **Q: Why do ABAP Cloud features reach on-premise later?**
   A: On-premise and Private Edition only get language and platform changes with the
   two-yearly release; cloud products are released continuously.
7. **Q: Is there an enhancement package concept for S/4HANA?**
   A: No; SAP does not plan enhancement packages for S/4HANA (SRC-ARCH-003).
8. **Q: What does RISE add to upgrades?**
   A: The right to request one SAP-performed technical upgrade per year; functional
   testing remains the customer's job (SRC-ARCH-005).
9. **Q: How do you find out whether a CDS keyword exists in your release?**
   A: ABAP Keyword Documentation for that release, including the CDS feature tables per
   environment (SRC-REL-009), and ADT's release-specific F1 help.
10. **Q: What is the next S/4HANA release?**
    A: SAP's roadmap names 2027 as the planned release (SRC-REL-003). Timing within 2027
    is not announced.
11. **Q: How does the release cadence relate to clean core?**
    A: Clean core reduces adaptation effort per upgrade; with forced cloud upgrades it is
    mandatory, with two-yearly on-premise upgrades it is an economic choice.

## 24. Mastery checklist

- [ ] I can explain release, FPS and SPS.
- [ ] I know the GA dates of 2023 and 2025 and the planned 2027 release.
- [ ] I can decode 2608, 2611 and 2408.2.
- [ ] I can find a feature's planned release in SAP's ABAP roadmap.
- [ ] I can design code that works across two releases.

## 25. Related topics

- [Deployment models](01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001)
- [Extension architecture](03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)
- [Landscape overview](04-landscape-overview.md) (SAP-ARCH-LANDSCAPE-001)
- [Release compatibility matrix](../36-Release-Compatibility/01-release-compatibility-matrix.md) (SAP-REL-MATRIX-001)
- [Technology radar](../35-Technology-Radar/01-technology-radar.md) (SAP-RADAR-OVERVIEW-001)

## 26. Official documentation and references

| Source ID | Title |
| --- | --- |
| SRC-ARCH-003 | SAP release and maintenance strategy |
| SRC-ARCH-004 | New S/4HANA release and maintenance strategy (2022) |
| SRC-ARCH-005 / 006 | SAP Learning: release upgrades Private / Public Edition |
| SRC-REL-001 / 002 | ABAP Platform 2025 / 2023 landing pages |
| SRC-REL-003 / 004 | SAP Help: ABAP Platform roadmap |
| SRC-REL-005 / 006 | ABAP environment releases 2511 / 2611 |
| SRC-ARCH-011 | Independent FPS date summary (lower authority) |

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for cadence rules and GA dates of 2023/2025; medium for FPS dates
  (independent source); planned items are SAP plans, not commitments.
- Verified against: SRC-ARCH-003 to SRC-ARCH-006, SRC-REL-001 to SRC-REL-006.
- Not verified: exact maintenance end dates per release (PAM, Note 2900388); GA date of
  S/4HANA 2027; whether every 2611 roadmap item shipped in 2611.
- Code: no example executed.
