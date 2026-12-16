---
id: SAP-ARCH-DEPLOYMENT-001
title: "SAP deployment models: S/4HANA on-premise, Private Edition (RISE), Public Edition (GROW), SAP Business AI Platform (formerly BTP) and ECC end of maintenance"
domain: ARCH
type: module
difficulty: intermediate
priority: P0
prerequisites: []
related_topics:
  - SAP-ARCH-RELEASES-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-REL-MATRIX-001
  - SAP-RADAR-OVERVIEW-001
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-MIG-PATHS-001
deployment_models: [ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY, BTP_KYMA]
minimum_release: "SAP ERP 6.0 EhP8; SAP S/4HANA 2023; S/4HANA Cloud Public Edition 2602"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 8
tags: [architecture, deployment, rise, grow, public-edition, private-edition, on-premise, btp, business-ai-platform, ecc, maintenance, extensibility]
aliases: [deployment options, RISE with SAP, GROW with SAP, SAP Cloud ERP, SAP Cloud ERP Private, ECC end of maintenance, 2027 deadline]
sources: [SRC-ARCH-001, SRC-ARCH-002, SRC-ARCH-003, SRC-ARCH-004, SRC-ARCH-005, SRC-ARCH-006, SRC-ARCH-007, SRC-ARCH-010, SRC-REL-001, SRC-REL-004, SRC-CC-001, SRC-CC-002, SRC-AI-002, SRC-RADAR-001, SRC-RADAR-002]
---

# SAP deployment models and ECC end of maintenance

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - every S/4HANA project starts by choosing a deployment model, and the ECC 2027/2030 deadlines drive most ABAP work in 2026-2030 |
| Future relevance | High - the deployment model decides which extension techniques you may use for the next decade |
| Clean Core relevance | Context dependent - Public Edition enforces Level A; Private Edition and on-premise allow Levels A-D with governance |
| Products and releases | SAP ERP 6.0 EhP6-8, SAP S/4HANA 2023/2025 (on-premise and Private Edition), S/4HANA Cloud Public Edition (2602, 2608), SAP Business AI Platform (formerly SAP BTP) |
| Deployment models | ECC, on-premise, private cloud, public cloud, BTP ABAP environment, BTP Cloud Foundry, Kyma |

> **Release note:** In 2026 SAP renamed SAP Business Technology Platform (BTP) to
> **SAP Business AI Platform**, and the *SAP BTP ABAP environment* became *SAP Business
> AI Platform, ABAP environment* (SRC-ARCH-010). Licences and features did not change.
> This knowledge base still uses the `BTP_*` codes in front matter for continuity, and
> the text says "BTP" where older documentation, job postings and certifications still do.

## 1. Executive summary

SAP sells its ERP in four shapes, and each shape fixes what an ABAP developer may do:

1. **SAP S/4HANA on-premise**: the customer (or a hoster) runs the system. Full ABAP
   power, including classic techniques and modifications. Releases every two years since
   2023, seven years of mainstream maintenance per release.
2. **SAP S/4HANA Cloud Private Edition**: the same software line as on-premise, run by SAP
   (or a hyperscaler on SAP's behalf) as part of **RISE with SAP**. Commercial packaging is
   now marketed as *SAP Cloud ERP Private*. Technically, you still have SAP GUI, classic
   ABAP and modifications, but SAP's clean core guidance and RISE governance push you
   towards ABAP Cloud.
3. **SAP S/4HANA Cloud Public Edition**: multi-tenant SaaS, sold mainly through **GROW
   with SAP** and marketed as *SAP Cloud ERP*. Two upgrades per year pushed by SAP.
   Only key-user extensibility, developer extensibility in ABAP Cloud, and side-by-side
   extensions are possible. No modifications, no classic ABAP.
4. **SAP Business AI Platform (formerly SAP BTP)**: not an ERP but the platform for
   side-by-side extensions, integration, data, AI and the ABAP environment (cloud ABAP
   with its own database, upgraded quarterly).

Behind all of this sits **SAP ERP 6.0 (ECC)**. SAP's statement as of 2026-12-15: mainstream
maintenance for SAP Business Suite 7 core applications ends **31 December 2027**,
optional extended maintenance runs to **31 December 2030** at a premium, and a
time-bound **Transition Option for SAP ERP** covers **2031-2033** only for systems that
moved to SAP ERP, private edition on SAP HANA before end of 2030 (SRC-ARCH-001,
SRC-ARCH-002). Third-party support exists beyond that, outside SAP.

For an experienced on-premise ABAP developer, the practical message is: the classic
skills stay valuable for brownfield conversions and Private Edition operations until the
early 2030s, but every new project will ask "can this be done in ABAP Cloud?" first.

## 2. Learning objectives

After this module you can:

1. Name the four deployment models and the commercial offers (RISE, GROW) attached to them.
2. Explain for each model who operates the system, who controls the upgrade timing,
   and which extension techniques are technically possible and which are allowed.
3. State the ECC maintenance dates and conditions as published by SAP, and separate them
   from third-party offers and forecasts.
4. Choose a deployment-appropriate extension approach for a requirement and justify it
   with Clean Core levels.
5. Explain why a Private Edition contract does not automatically mean "clean core".
6. Advise on a migration path for an ECC landscape with large custom code (Retail /
   Fashion, IBP integration) under the 2027/2030/2033 dates.

## 3. Prerequisites

- Working knowledge of SAP ERP / S/4HANA on-premise development (SE80 or ADT, CDS, BAdIs).
- Basic understanding of SAP transports and system landscapes (DEV, QAS, PRD).
- Recommended next: [Release strategy](02-release-strategy.md) and
  [Extension architecture](03-extension-architecture.md).

## 4. Conceptual explanation

### 4.1 Two axes: who runs it, and who owns the code line

A deployment model combines two decisions:

| Axis | Options | Consequence for developers |
| --- | --- | --- |
| Operations | Customer data centre, hyperscaler IaaS run by customer, SAP-managed private tenant, SAP-managed multi-tenant SaaS | Who patches, who upgrades, whether you get OS and DB access |
| Code line | S/4HANA "on-premise" code line (shared by on-premise and Private Edition) vs S/4HANA Cloud Public Edition code line vs BTP/ABAP environment code line | Which ABAP language versions, objects and extension points exist |

Private Edition and on-premise share one code line and one release calendar (2023,
2025, next planned 2027). Public Edition and the ABAP environment follow a cloud calendar
(Public Edition: February and August major releases; ABAP environment: quarterly
releases such as 2608, 2611) (SRC-ARCH-005, SRC-ARCH-006, SRC-REL-006).

### 4.2 The models in detail

#### SAP S/4HANA (on-premise)

- **Operated by:** the customer or a hosting partner, in its own data centre or on a
  hyperscaler under a customer licence.
- **Licence model:** perpetual licence plus maintenance (or, increasingly, subscription).
- **Release choice:** customer decides when to upgrade; must stay on a release in
  mainstream maintenance (seven years per release from 2023 onwards) (SRC-ARCH-004).
- **Database:** SAP HANA only. ABAP Platform 2023 and 2025 support only SAP HANA
  (SRC-REL-001, SRC-REL-002).
- **Extensibility:** everything technically possible, from ABAP Cloud developer
  extensibility (since S/4HANA 2022) to classic BAdIs, user exits, implicit enhancements
  and modifications. SAP's guidance classifies all of it with Clean Core Levels A-D
  (SRC-CC-001).

#### SAP S/4HANA Cloud Private Edition (RISE with SAP)

- **Operated by:** SAP, on SAP data centres or hyperscalers, as a single-tenant system.
  The customer has no OS or database administration access.
- **Commercial offer:** **RISE with SAP** bundles the Private Edition subscription with
  services and tools. SAP Learning now lists the package as *SAP Cloud ERP Private*
  (SRC-ARCH-007).
- **Release choice:** follows the on-premise calendar. A customer must perform at least
  one upgrade every seven years to stay in mainstream maintenance, and RISE entitles the
  customer to request one SAP-performed technical upgrade per year (SRC-ARCH-005).
- **Extensibility:** the same technical options as on-premise (SAP GUI, classic ABAP,
  modifications are possible), but RISE governance and SAP's clean core KPIs make them
  visible and costly. Joule for Developers ABAP AI is available for Private Edition
  2021-2025 (SRC-AI-002).
- **Migration path:** greenfield or brownfield (system conversion) (SRC-ARCH-007).

> **Expert judgment:** Private Edition is the destination for most large ECC customers
> with heavy custom code, including Retail and Fashion (generic and variant articles) and
> supply chain integration. It is "cloud" commercially, but for a developer it behaves
> like an on-premise system that someone else upgrades. Treat that as an opportunity:
> on-premise skills transfer, and the clean core pressure creates demand for people who
> can refactor classic code to Levels A and B.

#### SAP S/4HANA Cloud Public Edition (GROW with SAP)

- **Operated by:** SAP, multi-tenant SaaS.
- **Commercial offer:** **GROW with SAP**, aimed at new customers and fast greenfield
  implementations; marketed as *SAP Cloud ERP* (SRC-ARCH-007).
- **Release choice:** none. Two major releases per year (February and August), named
  `YYMM` (for example 2602, 2608) with feature delivery suffixes (for example 2408.2)
  (SRC-ARCH-006). SAP upgrades the test system first and production about three weeks
  later.
- **Extensibility:** key-user (in-app) tools, developer extensibility with ABAP Cloud
  using released APIs only, and side-by-side on SAP Business AI Platform. No SAP GUI
  development, no modifications, no classic ABAP. Everything you build is Level A by
  construction.
- **Landscape:** SAP provides the tenants; developer extensibility runs in a dedicated
  development tenant with its own transport mechanism.

#### SAP Business AI Platform (formerly SAP BTP)

- **Operated by:** SAP (platform as a service), on several hyperscalers.
- **Runtimes relevant to ABAP developers:**
  - **ABAP environment** (*SAP Business AI Platform, ABAP environment*): ABAP Cloud only,
    own HANA Cloud database, quarterly releases (for example 2508, 2511, 2608, 2611)
    (SRC-REL-005, SRC-REL-006). Also hosts the central ATC for clean core governance
    (SRC-CC-002) and the ABAP AI Hub that meters Joule for Developers (SRC-AI-002).
  - **Cloud Foundry** and **Kyma** runtimes: for CAP (Node.js or Java), UI5 apps,
    custom services.
- **Services:** Integration Suite, SAP Build, Business Data Cloud components, AI Core and
  generative AI hub, Joule Studio. See [Landscape overview](04-landscape-overview.md).
- **Extensibility role:** side-by-side extensions (Level A when they consume released
  APIs) for all S/4HANA editions and for ECC.

#### SAP ERP 6.0 (ECC)

- **Operated by:** customer or hoster; any supported database (AnyDB) or SAP HANA
  (*SAP Business Suite powered by SAP HANA*).
- **Extensibility:** classic only. No ABAP Cloud, no RAP, no CDS view entities (ECC 6.0
  EhP8 runs on SAP NetWeaver 7.50, which predates them). CDS DDIC-based views exist on
  7.50.
- **Maintenance:** see section 4.3.

### 4.3 ECC end of maintenance: SAP's statements (as of 2026-12-15)

> **SAP official:** Mainstream maintenance for SAP Business Suite 7 core applications
> (including SAP ERP 6.0, latest three enhancement packages) runs until the end of 2027.
> Optional extended maintenance is available for three years, from the beginning of 2028
> until the end of 2030, for a premium of two percentage points on the maintenance basis.
> After that, or without extended maintenance, customers fall into customer-specific
> maintenance. (SRC-ARCH-001; dates reconfirmed by SAP in October 2026, SRC-ARCH-002.)

> **SAP official:** The **Transition Option for SAP ERP** is a time-bound subscription
> offering for the largest and most complex Business Suite 7 landscapes whose move to SAP
> Cloud ERP is under way but may not finish by end of extended maintenance. It provides
> business continuity from 2031 through 2033. Eligible systems must move to **SAP ERP,
> private edition on SAP HANA before 31 December 2030**; further eligibility rules apply
> and Java-dependent capabilities are not supported. Product coverage is in SAP Note
> 3591251 (SRC-ARCH-002; note number as referenced there, access restricted).

> **SAP official:** SAP NetWeaver 7.5, which carries SAP Process Orchestration and many
> Java-based components, follows the same 2027 / 2030 dates (SRC-ARCH-012).

> **SAP official:** SAP commits to keeping at least one SAP S/4HANA release in
> maintenance until 2040 (SRC-ARCH-001, SRC-ARCH-003).

| Date | What happens | Source |
| --- | --- | --- |
| 31 Dec 2027 | End of mainstream maintenance, Business Suite 7 core / ERP 6.0 EhP6-8 (the "latest three" EhPs) | SRC-ARCH-001, SRC-ARCH-002 |
| 1 Jan 2028 - 31 Dec 2030 | Optional extended maintenance (+2 percentage points) | SRC-ARCH-001 |
| 31 Dec 2030 | Deadline to be on SAP ERP, private edition on SAP HANA to qualify for the Transition Option | SRC-ARCH-002 |
| 2031 - 2033 | Transition Option for SAP ERP (subscription, conditions apply) | SRC-ARCH-002 |
| After 2030 (without the option) | Customer-specific maintenance from SAP, or third-party support | SRC-ARCH-001, SRC-RADAR-002 |
| 2040 | At least one S/4HANA release still in maintenance | SRC-ARCH-001 |

> **Unverified:** The exact eligibility criteria of the Transition Option, its pricing
> and whether it covers specific industry solutions such as SAP Retail / IS-Retail add-ons
> were not visible in public sources. Check SAP Note 3591251 with an S-user.

> **Unverified:** The phrase "ECC 6.0 EhP6-8" is the common shorthand. SAP's page says
> "the latest three enhancement packages of SAP ERP 6.0"; older EhPs have different
> (earlier) dates. Verify your EhP level in the PAM.

**Options for an ECC customer** (summary; the migration module covers execution):

| Option | What it means | Developer impact |
| --- | --- | --- |
| System conversion (brownfield) to S/4HANA on-premise or Private Edition | Convert the existing system, keep history and custom code | Custom code remediation (simplification items, ATC S/4HANA readiness), then clean core improvement over time |
| New implementation (greenfield) on Private or Public Edition | Re-implement processes, migrate data | Rebuild extensions, ideally as Level A (ABAP Cloud or side-by-side) |
| Selective data transition | Partner-led, carve-outs, mixed history | Custom code largely rebuilt; data migration tooling |
| Extended maintenance to 2030 | Buy time, plan conversion | Keep ECC skills active; start ABAP Cloud learning anyway |
| SAP ERP, private edition + Transition Option to 2033 | Move ECC to SAP HANA in SAP-managed private edition before end of 2030 | HANA migration (AnyDB to HANA) code checks, then S/4 later |
| Third-party support | Leave SAP maintenance | No new SAP functionality, legal and tax updates via provider; strategic risk |

> **Forecast:** Through 2027-2030 the market will see a peak of brownfield conversions to
> Private Edition, followed by a long tail of "clean core remediation" work. Customers
> using the Transition Option will create a late wave of conversion projects in
> 2029-2033. Basis: SAP dates above plus independent commentary (SRC-RADAR-001); not an
> SAP statement.

## 5. Internal working and architecture

### 5.1 What actually differs technically

| Capability | On-premise | Private Edition | Public Edition | ABAP environment (SAP Business AI Platform) | ECC 6.0 EhP8 |
| --- | --- | --- | --- | --- | --- |
| Tenancy | Single | Single | Multi-tenant | Multi-tenant platform, own system per customer | Single |
| OS / DB access | Yes | No (SAP-managed) | No | No | Yes |
| SAP GUI development (SE38, SE80, SE11) | Yes | Yes | No | No | Yes |
| ABAP language versions | Standard ABAP, ABAP for Cloud Development, key user | Same as on-premise | ABAP for Cloud Development, key user | ABAP for Cloud Development | Standard ABAP only |
| Modifications of SAP objects | Possible (Level D) | Possible, governed (Level D) | Not possible | Not applicable | Possible |
| Upgrade timing | Customer | Customer within contract and 7-year rule | SAP (twice a year) | SAP (quarterly) | Customer (until end of maintenance) |
| Releases | 2023, 2025, next planned 2027 | Same | 2602, 2608, next planned 2702 | 2608, 2611, next planned 2702 | EhP8 is final |

Sources: SRC-ARCH-005, SRC-ARCH-006, SRC-REL-001, SRC-REL-003, SRC-REL-006, SRC-CC-001.

### 5.2 Decision flow

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A[Customer ERP decision] --> B{Existing SAP ERP with heavy custom code?}
    B -- Yes --> C{Need to keep history and processes?}
    C -- Yes --> D[System conversion to S/4HANA Private Edition RISE or on-premise]
    C -- No --> E[Greenfield or selective transition]
    B -- No --> F{Standard processes acceptable?}
    F -- Yes --> G[Public Edition GROW]
    F -- No --> E
    E --> H{Fit to standard high?}
    H -- Yes --> G
    H -- No --> D
    D --> I[Extensions: Levels A-D, aim for A and B]
    G --> J[Extensions: key user, ABAP Cloud, side-by-side only]
    I --> K[SAP Business AI Platform for side-by-side, integration, data, AI]
    J --> K
```

## 6. Business use cases

- **Fashion retailer on ECC with IS-Retail, generic and variant articles:** typically
  brownfield to Private Edition; the extensive article master and allocation enhancements
  need classification by clean core level first.
- **Mid-size subsidiary of a large group:** Public Edition as a two-tier ERP next to the
  group's Private Edition (SRC-ARCH-007).
- **Startup or carve-out:** greenfield Public Edition with GROW.
- **Planning integration (IBP):** independent of edition, but in Public Edition only
  released APIs and released CDS views with extraction capability are available; in
  Private Edition, classic extraction and CDC-based CDS extraction in custom views remain
  possible with governance.

## 7. Technical use cases

| Requirement | On-premise / Private Edition | Public Edition |
| --- | --- | --- |
| Add a field to purchase order item and its Fiori app | Key-user Custom Fields app or developer extensibility; classic append only if needed | Key-user Custom Fields app or developer extensibility |
| Custom validation on sales order save | Released BAdI in ABAP Cloud (Level A); otherwise classic BAdI or user exit (Level B/C) | Released BAdI in ABAP Cloud only |
| Custom delta extraction for planning | CDS view entity with released base views and CDC annotations; classic DDIC view if no released base | Released extraction views or Business Data Cloud data products |
| Batch report with ALV | Classic report (Level B/C) or RAP-based Fiori app with bgPF | RAP app plus application jobs |
| Change SAP standard code | Modification (Level D, avoid) | Impossible |

## 8. Step-by-step implementation: classifying a requirement by deployment model

1. **Identify the target edition** of the system (on-premise, Private, Public) and the
   release (for example 2023 FPS03, 2025 FPS02, Public 2608).
2. **Check whether a released API or extension point exists**: SAP Business Accelerator
   Hub, the Cloudification Repository viewer, or ADT's *Released Objects* tree. Released
   objects carry a C0/C1/C2/C3 release contract (handled in the Clean Core and ABAP Cloud
   folders).
3. **If released:** implement in ABAP Cloud (on-stack) or side-by-side. Level A.
4. **If not released and the system is Public Edition:** request an API through the SAP
   Customer Influence channel, use side-by-side with remote APIs, or redesign.
5. **If not released and the system is Private Edition or on-premise:** look for a
   *classic API* (Level B), then consider a custom wrapper in Standard ABAP that ABAP Cloud
   code can call, and only then lower levels with documented exemptions.
6. **Record the classification** in your design document and in ATC exemptions with a
   reason.
7. **Plan for the next upgrade:** on-premise / Private Edition can wait up to the release's
   maintenance end; Public Edition and the ABAP environment cannot.

## 9. Code examples

The deployment model is an architecture decision, not code. The two examples below make
the decision logic testable and show the one line of ABAP that differs most between
models: the language version of the package.

**Example 1: deployment-aware classification helper (Python, for an architecture
repository or a pre-check script)**

| Attribute | Value |
| --- | --- |
| SAP product | Not SAP runtime code: a helper for architects |
| Target release | Not applicable |
| ABAP language version | Not applicable |
| Deployment model | All |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Encodes the Level A-D rules summarised from SRC-CC-001 |
| Known limitations | Simplified: real classification needs ATC results and the Cloudification Repository |
| Verification | Illustrative or pseudocode |

```python
# Illustrative: map a planned extension technique to what each deployment model allows.
ALLOWED = {
    "public_edition": {"key_user", "abap_cloud_released_api", "side_by_side"},
    "private_edition": {"key_user", "abap_cloud_released_api", "side_by_side",
                        "classic_api", "classic_internal_object", "modification"},
    "on_premise": {"key_user", "abap_cloud_released_api", "side_by_side",
                   "classic_api", "classic_internal_object", "modification"},
    "ecc": {"classic_api", "classic_internal_object", "modification", "side_by_side"},
}
LEVEL = {  # clean core level per technique, summarised from SAP's level concept
    "key_user": "A", "abap_cloud_released_api": "A", "side_by_side": "A",
    "classic_api": "B", "classic_internal_object": "C", "modification": "D",
}

def assess(model: str, technique: str) -> str:
    if technique not in ALLOWED[model]:
        return f"{technique} is not possible in {model}"
    level = LEVEL[technique] if model != "ecc" else "n/a (ECC has no clean core levels)"
    return f"{technique} allowed in {model}; clean core level {level}"

print(assess("public_edition", "classic_api"))
print(assess("private_edition", "classic_api"))
```

**Example 2: ABAP Cloud code that runs unchanged in Public Edition, Private Edition,
on-premise 2022+ and the ABAP environment**

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (2022 or higher), S/4HANA Cloud Public Edition, SAP Business AI Platform ABAP environment |
| Target release | S/4HANA 2022 or higher; any current cloud release |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom object: ZCL_DEPLOYMENT_DEMO |
| Required released APIs | IF_OO_ADT_CLASSRUN, CL_ABAP_CONTEXT_INFO (verify release state in your system) |
| Clean Core | Level A (released APIs only, ABAP Cloud language version) |
| Known limitations | Console output only; intended for ADT "Run as ABAP Application" |
| Verification | Requires target-system verification |

```abap
CLASS zcl_deployment_demo DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_deployment_demo IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " Released context API instead of sy-datum / sy-uname (ABAP Cloud rules)
    DATA(today) = cl_abap_context_info=>get_system_date( ).
    DATA(user)  = cl_abap_context_info=>get_user_technical_name( ).
    out->write( |Runs in any ABAP Cloud environment. Date { today }, user { user }| ).
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

- Example 1 shows that the deployment model is a *filter* on techniques and the clean
  core level is a *grade* within what is allowed. Public Edition filters out everything
  below Level A; Private Edition and on-premise allow all levels but grade them.
- Example 2 compiles only in a package whose software component has the ABAP language
  version *ABAP for Cloud Development*. The same source runs in every ABAP Cloud
  environment because it uses only released APIs. In a classic package on-premise it would
  also compile, but the compiler would not protect you from using unreleased objects.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    subgraph OnPremLine[S/4HANA on-premise code line]
        OP[On-premise]
        PCE[Private Edition RISE]
    end
    subgraph CloudLine[Cloud code lines]
        PUB[Public Edition GROW]
        ABAPENV[ABAP environment]
    end
    ECC[ECC 6.0] -- conversion --> PCE
    ECC -- conversion --> OP
    ECC -- greenfield --> PUB
    OP <-- side-by-side --> BAIP[SAP Business AI Platform]
    PCE <-- side-by-side --> BAIP
    PUB <-- side-by-side --> BAIP
    ABAPENV --- BAIP
```

```mermaid
%%{init: {"gantt": {"useWidth": 900}}}%%
gantt
    title ECC and S/4HANA maintenance horizons
    dateFormat YYYY-MM-DD
    section ECC / Business Suite 7
    Mainstream maintenance        :done, 2020-01-01, 2027-12-31
    Extended maintenance optional :2028-01-01, 2030-12-31
    Transition Option (conditions):2031-01-01, 2033-12-31
    section S/4HANA
    S/4HANA 2023 mainstream (approximate) :2023-10-11, 2030-12-31
    S/4HANA 2025 mainstream (approximate) :2025-10-08, 2032-12-31
    S/4HANA maintenance commitment :2020-02-04, 2040-12-31
```

> **Unverified:** The end bars for S/4HANA 2023 and 2025 are derived from the
> seven-year rule (SRC-ARCH-004) and rounded to year-end. SAP publishes exact dates only
> in SAP Note 2900388 and the PAM (SRC-ARCH-003).

## 12. Best practices

- Decide the deployment model per system, not per company. Two-tier ERP mixes Private
  and Public Edition.
- On Private Edition, behave as if you were on Public Edition for new code (ABAP Cloud
  first) and use classic techniques only with a documented reason. This is SAP's own
  recommendation for new extensions (SRC-REL-001).
- Put central ATC with the clean core checks in place before the conversion, so the
  baseline is known (SRC-CC-002).
- Treat the ECC dates as planning constraints, not as targets: a conversion project for a
  heavily customised retail system typically needs more than two years end to end
  (expert judgment).
- Keep the deployment model in every design document and code review checklist.

## 13. Common mistakes

1. Assuming "RISE" means Public Edition. RISE is mostly Private Edition; GROW is Public
   Edition.
2. Assuming Private Edition forbids classic ABAP. It does not; it governs it.
3. Treating the 2033 Transition Option as general extended maintenance. It has
   conditions: SAP ERP, private edition on SAP HANA by end of 2030 (SRC-ARCH-002).
4. Planning Public Edition extensions with unreleased CDS views or tables. They are not
   accessible.
5. Ignoring that the ABAP environment upgrades quarterly: custom code there must survive
   SAP-driven upgrades, which is why it is restricted to released APIs.

## 14. Anti-patterns

- **"Lift and shift the Z-namespace":** converting ECC to Private Edition and moving all
  custom code unchanged, without classifying by clean core level. It works technically
  and blocks future upgrades.
- **"Public Edition with a shadow on-premise":** keeping a hidden classic system for
  logic that should have been side-by-side.
- **"BTP as a dumping ground":** moving everything side-by-side even when an on-stack
  released BAdI would be simpler, adding latency and integration cost.

## 15. Performance considerations

- On-stack extensions (in the same system) avoid network round trips; side-by-side
  extensions add latency and need caching or events.
- Public Edition and the ABAP environment run on shared infrastructure with resource
  limits; long-running reports need application jobs or bgPF rather than dialog work.
- Private Edition sizing is part of the RISE contract; performance tuning still needs
  ABAP and SQL skills, but without DB administrator access.

## 16. Security considerations

- In cloud editions, authorization for developers and communication users is managed
  with business roles, communication arrangements and identity services, not with
  classic PFCG profile building for everything.
- Private Edition customers do not get OS access; secrets for outbound calls belong in
  communication arrangements or destinations.
- Third-party support after 2030 means no SAP security patches for ECC (SRC-ARCH-001).

## 17. Testing strategies

- Public Edition: plan regression tests in the roughly three-week window between test
  and production tenant upgrades (SRC-ARCH-006).
- Private Edition and on-premise: test each FPS and release upgrade; automate with ABAP
  Unit and Fiori test tools.
- For conversions, run ATC with S/4HANA readiness and clean core checks on the ECC code
  base via remote ATC from the ABAP environment (SRC-CC-002).

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Check |
| --- | --- | --- |
| "Object is not released" syntax error in Private Edition | Package uses ABAP for Cloud Development | Software component language version; look for released successor |
| Extension works in DEV tenant of Public Edition but not after upgrade | Used a deprecated released API | ATC findings for deprecated objects; release notes for the new release |
| Cannot debug in production | Cloud editions restrict production debugging | Use logs (application log, ABAP Cross Trace) and reproduce in test |

## 19. Alternatives and trade-offs

| Choice | Advantage | Cost |
| --- | --- | --- |
| Public Edition | Lowest TCO, always current, enforced clean core | Fit-to-standard required, limited extensibility |
| Private Edition | Full flexibility, brownfield possible, SAP operates | Higher cost, customer still owns upgrades and custom code |
| On-premise | Full control including infrastructure | Customer operates everything; SAP's innovation (AI, some cloud services) increasingly cloud-first |
| Stay on ECC | No project now | Rising risk after 2027, hard stop for SAP maintenance after 2030 (2033 with conditions) |

> **Expert judgment:** On-premise S/4HANA remains supported, but SAP's newest
> capabilities (for example Joule for Developers on-premise is "subject to the special
> RISE with SAP contract conditions", SRC-AI-002) increasingly arrive through cloud
> contracts. Expect the gap between on-premise and Private Edition entitlements to widen.

## 20. Real-world enterprise scenarios

1. **Global fashion company, ECC with IS-Retail and 4,000 custom objects.** Plans
   brownfield to Private Edition 2025. Uses remote ATC from the ABAP environment with the
   clean core variant to classify code; finds that most variant-article enhancements are
   classic BAdIs and user exits (Levels B/C) and a minority are modifications (Level D).
   Plans to remove Level D before go-live and refactor reports to RAP gradually.
2. **Two-tier ERP:** headquarters on Private Edition; new distribution subsidiaries on
   Public Edition. Integration through Integration Suite and released APIs; shared
   side-by-side apps on the ABAP environment.
3. **Late converter:** ECC on a non-HANA database, cannot finish by 2030. Moves to SAP ERP,
   private edition on SAP HANA before end of 2030 to use the Transition Option, then
   converts to S/4HANA by 2033.

## 21. Hands-on exercises

1. For your current system, write down: edition, release, FPS or SP level, database,
   and the ABAP language versions in use.
2. Take five recent enhancement requests and classify each by deployment-model
   feasibility (Public / Private / on-premise) and clean core level.
3. Build a one-page timeline for an ECC customer from today to 2033 showing decision
   points.
4. Run Example 2 in an ABAP trial (BTP ABAP environment free tier or ABAP Cloud
   Developer Trial) and record the result. Update the verification label only if you
   actually ran it.

## 22. Exercises with reference solutions

**Exercise A.** A customer on ECC EhP8 with Oracle wants SAP maintenance until 2033.
What must happen and by when?

*Solution:* Mainstream ends end of 2027; buy extended maintenance for 2028-2030; move the
system to SAP ERP, private edition on SAP HANA before 31 Dec 2030 and meet the other
(unpublished) eligibility rules to use the Transition Option for 2031-2033
(SRC-ARCH-002). Note that the move implies an AnyDB-to-HANA migration and code checks for
database-specific code.

**Exercise B.** A Public Edition customer needs a validation on supplier invoices that
uses a field not exposed by any released API. Options?

*Solution:* (1) check for a released BAdI or key-user logic with the field; (2) add the
field through key-user or developer extensibility if it is a custom field; (3) request the
API via SAP Customer Influence; (4) implement side-by-side with a released remote API that
contains the data; (5) redesign the process. Modifying SAP or using unreleased objects is
not possible.

**Exercise C.** Is a classic user exit in Private Edition "not clean core"?

*Solution:* Not automatically. Under the level concept, classic extensions that follow
SAP's recommendations and use classic APIs can be Level B, extensions using unreleased
internal objects are Level C (conditionally clean with changelog checks), and Level D is
for modifications, implicit enhancements and non-recommended objects (SRC-CC-001). The
specific user exit must be classified with the ATC *Allowed Enhancement Technologies*
check (SRC-CC-002).

## 23. Interview questions and answers

1. **Q: What is the difference between RISE and GROW with SAP?**
   A: Both are commercial offers. RISE targets existing customers and is based mainly on
   S/4HANA Cloud Private Edition (greenfield or brownfield). GROW targets new customers and
   is based on Public Edition (greenfield, always latest release) (SRC-ARCH-007).
2. **Q: Can you write classic ABAP in Private Edition?**
   A: Yes. Private Edition shares the on-premise code line. SAP recommends ABAP Cloud for
   new extensions and governs classic code with clean core levels and ATC.
3. **Q: When does ECC mainstream maintenance end?**
   A: End of 2027 for Business Suite 7 core applications; optional extended maintenance
   to end of 2030; Transition Option 2031-2033 with conditions (SRC-ARCH-001,
   SRC-ARCH-002).
4. **Q: Why can Public Edition customers not modify SAP code?**
   A: It is multi-tenant SaaS upgraded by SAP twice a year; modifications would break
   upgrades for one tenant. Only released extension points are offered.
5. **Q: What is the ABAP environment and how does it relate to BTP?**
   A: A PaaS ABAP Cloud runtime with its own database. Since 2026 it is named SAP Business
   AI Platform, ABAP environment, after BTP was renamed (SRC-ARCH-010). It is used for
   side-by-side extensions and central ATC.
6. **Q: Name two technical differences between Private Edition and on-premise.**
   A: Who operates the system (SAP vs customer) and access to OS/DB. The code line,
   release calendar and ABAP capabilities are the same.
7. **Q: How often is Public Edition upgraded and how are releases named?**
   A: Two major releases per year, February and August, named YYMM, for example 2602 and
   2608, plus continuous feature deliveries (SRC-ARCH-006).
8. **Q: A customer wants to stay on-premise. Is that still a valid strategy?**
   A: Yes; S/4HANA on-premise is maintained (seven years per release; at least one
   release in maintenance to 2040). The trade-off is that some new AI and cloud
   capabilities are tied to cloud contracts.
9. **Q: What is the Transition Option for SAP ERP?**
   A: A time-bound subscription that extends business continuity for qualifying ECC
   landscapes to 2033, if they move to SAP ERP, private edition on SAP HANA before end of
   2030 (SRC-ARCH-002).
10. **Q: Which deployment model guarantees Level A extensions by construction?**
    A: Public Edition and the ABAP environment, because only ABAP Cloud and released APIs
    exist there.
11. **Q: How would you advise a retail customer with heavy custom code?**
    A: Brownfield to Private Edition with an early clean core classification via central
    ATC, removal of Level D before go-live, ABAP Cloud for all new work, and side-by-side
    for loosely coupled apps.
12. **Q: What happens to SAP Process Orchestration after 2027?**
    A: NetWeaver 7.5 follows the 2027/2030 dates (SRC-ARCH-012); SAP's direction is
    Integration Suite.

## 24. Mastery checklist

- [ ] I can explain the four deployment models in two minutes without notes.
- [ ] I can state the ECC dates (2027, 2030, 2033 with conditions) and cite SAP.
- [ ] I can classify a requirement by deployment feasibility and clean core level.
- [ ] I can explain why the BTP name changed and what did not change.
- [ ] I can map RISE and GROW to editions.
- [ ] I can explain the upgrade obligations of Public Edition, Private Edition and the
      ABAP environment.

## 25. Related topics

- [Release strategy](02-release-strategy.md) (SAP-ARCH-RELEASES-001)
- [Extension architecture](03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)
- [Landscape overview](04-landscape-overview.md) (SAP-ARCH-LANDSCAPE-001)
- [Release compatibility matrix](../36-Release-Compatibility/01-release-compatibility-matrix.md) (SAP-REL-MATRIX-001)
- [Technology radar](../35-Technology-Radar/01-technology-radar.md) (SAP-RADAR-OVERVIEW-001)
- Clean Core levels A-D: SAP-CC-LEVELS-001 (03-Clean-Core folder)

## 26. Official documentation and references

| Source ID | Title |
| --- | --- |
| SRC-ARCH-001 | Maintenance strategy for SAP Business Suite 7 and SAP S/4HANA |
| SRC-ARCH-002 | Planning Beyond 2030 (SAP News, Oct 2026) |
| SRC-ARCH-003 | SAP release and maintenance strategy |
| SRC-ARCH-004 | New SAP S/4HANA release and maintenance strategy (2022) |
| SRC-ARCH-005 / 006 | SAP Learning: release upgrades for Private and Public Edition |
| SRC-ARCH-007 | SAP Learning: differentiating GROW and RISE |
| SRC-ARCH-010 | SAP Business AI Platform, ABAP environment: new product name |
| SRC-REL-001 / 004 | ABAP Platform 2025; ABAP Platform roadmap overview |
| SRC-CC-001 / 002 | ABAP extensibility guide update; ATC clean core governance |
| SRC-AI-002 | Agentic ABAP Development FAQ |
| SRC-RADAR-001 / 002 | Independent commentary on 2033 option and third-party support |

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-high for dates (SAP primary sources, some read via stored copies);
  medium for edition capability tables (summarised from several SAP sources).
- Verified against: SRC-ARCH-001 to SRC-ARCH-007, SRC-ARCH-010, SRC-REL-001, SRC-CC-001,
  SRC-CC-002, SRC-AI-002.
- Not verified: Transition Option eligibility details and price; exact end dates of
  mainstream maintenance for S/4HANA 2023 and 2025 (PAM); whether "SAP Cloud ERP" and
  "SAP Cloud ERP Private" have fully replaced the edition names in contracts.
- Code: no example executed; labels as stated.
