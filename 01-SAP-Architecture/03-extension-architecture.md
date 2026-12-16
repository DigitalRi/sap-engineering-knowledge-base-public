---
id: SAP-ARCH-EXTENSIONS-001
title: "S/4HANA extension architecture: key-user, on-stack developer, side-by-side and classic extensibility, mapped to Clean Core Levels A-D"
domain: ARCH
type: module
difficulty: advanced
priority: P0
prerequisites: [SAP-ARCH-DEPLOYMENT-001]
related_topics:
  - SAP-ARCH-DEPLOYMENT-001
  - SAP-ARCH-RELEASES-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-REL-MATRIX-001
  - SAP-RADAR-OVERVIEW-001
  - SAP-CC-LEVELS-001
  - SAP-BTP-EXTENSION-DECISION-001
  - SAP-INT-OVERVIEW-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-INT-EVENTS-001
  - SAP-RETAIL-LANDSCAPE-001
  - SAP-ENH-CATALOGUE-001
  - SAP-DEVOPS-BTP-CAP-001
  - SAP-SEC-BTP-001
  - SAP-EA-FRAMEWORKS-001
  - SAP-PATTERN-EXTENSION-001
deployment_models: [ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY, BTP_KYMA]
minimum_release: "SAP S/4HANA 2022 for on-stack developer extensibility (ABAP Cloud); any release for classic extensibility"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 12
tags: [architecture, extensibility, clean-core, abap-cloud, key-user, developer-extensibility, side-by-side, classic-extensibility, badi, cds-extension, rap]
aliases: [extension options, in-app extensibility, on-stack extensibility, embedded steampunk, side-by-side extensibility, 3-tier model, tier 2 wrapper]
sources: [SRC-CC-001, SRC-CC-002, SRC-CC-003, SRC-CC-004, SRC-CC-005, SRC-REL-001, SRC-REL-002, SRC-REL-004, SRC-REL-006, SRC-ARCH-006, SRC-ARCH-010, SRC-AI-002]
---

# S/4HANA extension architecture and Clean Core levels

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 12 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | High - "clean core", "ABAP Cloud" and "side-by-side" appear in most current S/4HANA developer and architect job descriptions (judgment; see 20-Career-Market-Research for the sample) |
| Future relevance | High - extension design decides upgrade cost for the next decade |
| Clean Core relevance | Core topic - each extension style maps to Levels A-D |
| Products and releases | S/4HANA 2022+ (ABAP Cloud on-stack), 2023/2025 with clean core ATC checks; Public Edition; SAP Business AI Platform (formerly BTP); ECC for classic only |
| Deployment models | All |

> **Cross-reference:** The detailed definition and governance of Clean Core Levels A-D is
> owned by the Clean Core folder (SAP-CC-LEVELS-001). This module explains the extension
> *architecture* and maps it to the levels; it does not redefine them.

## 1. Executive summary

SAP offers four families of extension techniques for S/4HANA:

| Family | Where code runs | Typical tools | Who builds it | Clean core level |
| --- | --- | --- | --- | --- |
| **Key-user (in-app) extensibility** | Inside S/4HANA | Custom Fields, Custom Logic, Custom Business Objects, Custom CDS Views apps | Key users / functional consultants | A |
| **On-stack developer extensibility** | Inside S/4HANA, ABAP Cloud language version | ADT (Eclipse or VS Code), RAP, CDS view entities, released BAdIs and APIs | Developers | A |
| **Side-by-side extensibility** | On SAP Business AI Platform (formerly BTP), outside S/4HANA | ABAP environment, CAP, SAP Build, Integration Suite, events | Developers, citizen developers | A (if it uses released remote APIs) |
| **Classic extensibility** | Inside S/4HANA (on-premise / Private Edition) or ECC, Standard ABAP | SE80/ADT, classic BAdIs, user exits, enhancement framework, modifications | Developers | B, C or D depending on what is used |

> **SAP official:** Level A covers extensions built on-stack with the ABAP Cloud
> development model or side-by-side with SAP Build on SAP BTP (ABAP Cloud, CAP or
> low-code/no-code). Levels B to D cover classic ABAP: Level B complies with SAP
> recommendations and uses classic APIs; Level C uses SAP internal objects and is
> conditionally clean if changelog checks are done before upgrades; Level D is not clean
> core (modifications, not-recommended objects, implicit enhancements). (SRC-CC-001)

> **SAP official:** In August 2025 SAP replaced the 3-tier extensibility model with this
> level concept. The extensibility model is now "ABAP Cloud development (level A) and
> classic ABAP development (levels B, C and D)" (SRC-REL-001, SRC-CC-001). Custom wrappers
> (former tier 2) remain a recommended pattern in Standard ABAP packages but are no longer
> a separate layer (SAP author comment in SRC-CC-001).

The architect's job is to push each requirement to the highest feasible level, record why
when it cannot be Level A, and keep the lower-level code governed with ATC
(SRC-CC-002).

## 2. Learning objectives

1. Describe the four extension families, their runtime location and toolset.
2. Map each technique to Clean Core Levels A-D and to deployment-model availability.
3. Choose between on-stack and side-by-side with explicit criteria.
4. Use the "released API first, classic API second, wrapper third" decision path.
5. Explain how ATC clean core checks and the Cloudification Repository support the
   classification.
6. Implement examples of a BAdI implementation in ABAP Cloud, a CDS view entity
   extension, and a side-by-side outbound HTTP call.
7. Explain what changed from the 3-tier model and why.

## 3. Prerequisites

- [Deployment models](01-deployment-models.md).
- CDS view entities, BAdIs and enhancement framework basics.
- Recommended in parallel: the Clean Core folder (03-Clean-Core) and ABAP Cloud folder
  (04-ABAP-Cloud).

## 4. Conceptual explanation

### 4.1 Key-user extensibility

Key-user extensibility uses Fiori apps inside S/4HANA to add custom fields (and propagate
them to UIs, APIs, reports and forms), custom logic in predefined extension points
(restricted ABAP for key users), custom business objects and custom CDS views based on
released views. In ABAP Platform 2025 SAP added generation of a Fiori elements app for a
custom business object and key-user behavior extensions for SAP-provided RAP business
objects (SRC-REL-001).

Strengths: no developer needed, upgrade-safe, fast. Limits: only the extension points SAP
exposes; restricted language; testing and transport via adaptation transport
organizer / software collections rather than classic transports.

### 4.2 On-stack developer extensibility (ABAP Cloud in S/4HANA)

Developers use ADT and the ABAP Cloud development model inside the S/4HANA system:
packages in a software component with ABAP language version *ABAP for Cloud
Development*, released local APIs (C1 contract), released extension points (BAdIs, CDS
and RAP extension points with C0 contract), RAP and CDS view entities. The compiler and
ATC reject use of unreleased SAP objects.

> **SAP official:** ABAP Cloud is offered on SAP BTP and in all S/4HANA editions: public
> and private cloud and on-premise; it comprises public SAP APIs and extension points, the
> cloud-optimized ABAP language, ADT, CDS and RAP, and is SAP's recommended development
> model for new extensions (SRC-REL-002).

> **Release note:** On-premise and Private Edition support on-stack ABAP Cloud from
> S/4HANA 2022. On lower releases SAP recommends preparing with RAP, CDS and ADT where
> available and using recommended classic techniques (SAP author reply in SRC-CC-001).

Also called "embedded Steampunk" in older SAP material.

### 4.3 Side-by-side extensibility

Code runs on SAP Business AI Platform (renamed from SAP BTP in 2026, SRC-ARCH-010) and
talks to S/4HANA through released remote APIs (OData, SOAP, RFC-enabled released APIs)
and business events. Runtimes:

- **ABAP environment**: ABAP Cloud, RAP, own database. Good for ABAP teams.
- **CAP on Cloud Foundry or Kyma**: Node.js or Java with CDS (CAP CDS, not ABAP CDS).
- **SAP Build** (Apps, Process Automation, Work Zone): low-code and workflow.
- **Integration Suite**: iFlows, API management, event mesh.

Strengths: decoupled lifecycle, scale independently, can serve several back ends (two-tier
ERP, non-SAP systems). Costs: network latency, data replication or remote calls, second
runtime to operate, separate authorization concept, licensing.

### 4.4 Classic extensibility (Standard ABAP)

Everything an ECC developer knows: customer exits, classic and new BAdIs, explicit and
implicit enhancements, appends, custom Z tables, reports, function modules, modifications.
Available in on-premise and Private Edition (and ECC); not in Public Edition or the ABAP
environment.

Under the level concept, classic code is graded rather than banned:

| What the classic code uses | Level | Condition |
| --- | --- | --- |
| Classic APIs (SAP-recommended, listed in the Cloudification Repository's `objectClassifications_SAP.json`), recommended enhancement technologies | B | Follows SAP recommendations (SRC-CC-001, SRC-CC-002, SRC-CC-003) |
| SAP internal objects that are not classified as APIs | C | Conditionally clean if changelog checks run before each upgrade (SRC-CC-001) |
| Modifications, implicit enhancements, objects classified "no API", not-recommended technologies | D | Not clean core (SRC-CC-001) |

### 4.5 Mapping families to levels and deployment models

| Technique | Level | Public Edition | Private Edition / on-premise (2022+) | ABAP environment | ECC |
| --- | --- | --- | --- | --- | --- |
| Custom fields (key user) | A | Yes | Yes | n/a | No |
| Custom logic (key user) | A | Yes | Yes | n/a | No |
| Custom business objects / custom CDS views (key user) | A | Yes | Yes | n/a | No |
| Released BAdI implemented in ABAP Cloud | A | Yes | Yes | n/a | No |
| CDS / RAP extension of C0-released SAP objects | A | Yes | Yes | n/a | No |
| Custom RAP BO on released CDS views | A | Yes | Yes | Yes (own data) | No |
| Side-by-side app using released remote APIs | A | Yes | Yes | Yes | Yes (with ECC APIs, but ECC has no clean core levels) |
| Classic BAdI / user exit following SAP recommendations, classic APIs (e.g. BAPIs) | B | No | Yes | No | Yes |
| Custom wrapper in Standard ABAP, released for ABAP Cloud callers | B or C (depends on what it wraps) | No | Yes | No | No |
| Classic code reading SAP internal tables or calling unclassified function modules | C | No | Yes | No | Yes |
| Modification, implicit enhancement | D | No | Yes (avoid) | No | Yes |

Sources: SRC-CC-001, SRC-CC-002, SRC-REL-001, SRC-REL-002. The availability of individual
features by release is tracked in the
[release compatibility matrix](../36-Release-Compatibility/01-release-compatibility-matrix.md).

> **Unverified:** "Custom wrapper = Level B or C" is this module's reading of SRC-CC-001:
> the wrapper is classic code, so its level follows what it uses. Confirm against the
> current ABAP extensibility guide (SRC-CC-004) chapter 5.

### 4.6 Decision path (on-stack)

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    R[Requirement] --> K{Key-user tool covers it?}
    K -- Yes --> KA[Key-user extensibility - Level A]
    K -- No --> RA{Released API or extension point exists?}
    RA -- Yes --> DA[ABAP Cloud developer extensibility - Level A]
    RA -- No --> SB{Better decoupled? other systems, own lifecycle}
    SB -- Yes --> SBS[Side-by-side with released remote APIs - Level A]
    SB -- No --> PUB{Public Edition?}
    PUB -- Yes --> INF[Request API via Customer Influence, redesign]
    PUB -- No --> CA{Classic API exists?}
    CA -- Yes --> LB[Classic ABAP or wrapper using classic API - Level B]
    CA -- No --> LC[Classic code using internal objects - Level C plus changelog checks]
    LC --> MOD{Only a modification would work?}
    MOD -- Yes --> LD[Level D - exemption, plan removal]
```

### 4.7 What happened to the 3-tier model

| 3-tier term | Level-concept equivalent | Note |
| --- | --- | --- |
| Tier 1 (ABAP Cloud on-stack, SAP Build side-by-side) | Level A | Unchanged in substance |
| Tier 2 (custom wrappers for missing released APIs) | Classic ABAP, graded B or C | Wrapper packages still recommended for structure; no longer a "layer" (SRC-CC-001) |
| Tier 3 (classic ABAP) | Levels B, C, D | Now graded instead of "not clean" |

> **Recommended practice:** Keep existing tier-based package structures; there is no
> technical migration. New ABAP Cloud objects go into software components with ABAP for
> Cloud Development; classic objects including wrappers go into Standard ABAP packages
> (SAP author reply in SRC-CC-001).

## 5. Internal working and architecture

### 5.1 How the system enforces ABAP Cloud

- **Language version** is set per software component / package. *ABAP for Cloud
  Development* restricts statements (no SAP GUI, no direct DB access to SAP tables) and
  allows only released objects.
- **Release contracts:** C0 (extend), C1 (use in ABAP Cloud), C2 (remote API), C3 (manage
  configuration content), shown in ADT's *API State*. The ABAP Cloud folder covers them
  in detail.
- **ATC** checks usage of APIs and allowed enhancement technologies; the clean core
  category and the `ABAP_CLEAN_CORE_DEVELOPMENT` variant exist in the ABAP environment and
  in S/4HANA 2025 FPS01 and higher; S/4HANA 2023 gets the checks through SAP Note 3565942
  (SRC-CC-002; note number as referenced there).
- **Cloudification Repository** on GitHub publishes released APIs and classic API
  classifications as JSON, which the ATC check *Usage of APIs* consumes (SRC-CC-003).

### 5.2 Architecture views

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    subgraph S4[S/4HANA system]
        STD[SAP standard code and data]
        REL[Released APIs and extension points C0 C1]
        KU[Key-user extensions]
        AC[ABAP Cloud custom code]
        CL[Classic custom code Standard ABAP]
        STD --- REL
        KU --> REL
        AC --> REL
        CL --> STD
    end
    subgraph BAIP[SAP Business AI Platform]
        ENV[ABAP environment]
        CAP[CAP apps]
        BUILD[SAP Build]
        IS[Integration Suite]
    end
    ENV -- released remote APIs, events --> REL
    CAP -- OData, events --> REL
    BUILD --> IS
    IS --> REL
```

The key property: Level A code only touches the `REL` box. Classic code may touch `STD`
directly, which is why it needs grading and governance.

### 5.3 Sequence: side-by-side extension with an event

```mermaid
sequenceDiagram
    participant S4 as S/4HANA
    participant EM as Event broker (Integration Suite)
    participant APP as Side-by-side app (ABAP environment or CAP)
    participant API as Released OData API in S/4HANA
    S4->>EM: Business event (e.g. purchase order changed)
    EM->>APP: Deliver event
    APP->>API: GET details via released API
    API-->>APP: Data
    APP->>APP: Apply custom logic, store own data
    APP->>API: Optional write-back via released API
```

## 6. Business use cases

| Use case | Recommended family | Why |
| --- | --- | --- |
| Extra field "season code" on purchase order item, visible in Fiori and API | Key user (custom field) | Standard extension point, no code |
| Validation on generic article creation in Retail | Released BAdI in ABAP Cloud if available; else classic BAdI (Level B) | Must run synchronously in the transaction |
| Supplier portal for many suppliers | Side-by-side (SAP Build or CAP) | External users, separate scaling and security |
| Custom IBP data extraction view with CDC | On-stack CDS view entity on released views (Level A) if released bases exist; otherwise classic CDS on internal views (Level C) | Needs DB proximity; level depends on base views |
| Replace an old ALV report used by planners | RAP app in ABAP Cloud (on-stack) | Fiori UI, released APIs |
| Change standard pricing logic deep in SD | Released extension point if any; otherwise classic user exit (possibly Level B per SAP classification); never a modification if avoidable | Upgrade cost |

## 7. Technical use cases

- Wrapping an unreleased function module in a Standard ABAP class with C1 release for
  your own ABAP Cloud code (custom wrapper).
- Extending an SAP RAP BO with behavior extensions and determinations (C0 extension
  points).
- Exposing a custom CDS view entity as OData V4 for a side-by-side app.
- Consuming S/4HANA business events in the ABAP environment.

## 8. Step-by-step implementation

**A. On-stack ABAP Cloud extension in Private Edition (2023 or 2025)**

1. Create (or use) a software component with ABAP language version *ABAP for Cloud
   Development* and a structure package; create development packages below.
2. In ADT, browse *Released Objects* or use the Cloudification Repository viewer to find
   the released BAdI, CDS view or API.
3. Create the implementation (BAdI enhancement implementation, CDS extension, RAP BO).
4. Run ATC with the clean core variant locally or through central ATC on the ABAP
   environment (SRC-CC-002).
5. Write ABAP Unit tests with test doubles for released APIs where possible.
6. Transport through the normal landscape.

**B. Side-by-side on the ABAP environment**

1. Create a communication scenario in the ABAP environment and the corresponding
   communication arrangement for the S/4HANA system (or a destination with Cloud Connector
   for on-premise).
2. In S/4HANA, set up the communication arrangement for the released API scenario.
3. Build the RAP app in the ABAP environment; call S/4HANA via the HTTP client and the
   communication arrangement (Example 3), or generate a service consumption model.
4. Subscribe to business events if the app must react to changes.
5. Deploy with the ABAP environment's software component lifecycle.

**C. Classic extension in Private Edition (when Level A is not feasible)**

1. Document why no released API or extension point fits.
2. Look up the classic API classification in the Cloudification Repository.
3. Implement in a Standard ABAP package; prefer explicit enhancement technologies.
4. Run ATC clean core checks; request exemption with reason for any Level C or D finding.
5. Register the used SAP objects for changelog checks before upgrades (Level C).

## 9. Code examples

All examples use example custom objects (Z namespace) and synthetic data. None was
executed.

**Example 1: implementing a BAdI in ABAP Cloud (structure)**

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (2022+), S/4HANA Cloud Public Edition |
| Target release | 2023 or higher; current Public Edition |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom objects: ZCL_ARTICLE_CHECK_IMPL; enhancement implementation created in ADT |
| Required released APIs | A released BAdI definition. The interface name `ZIF_EX_ARTICLE_CHECK` below is a placeholder standing for the BAdI interface you find in the Released Objects tree; SAP's real interface names follow the `IF_EX_...` or application-specific pattern and must be looked up |
| Clean Core | Level A if the BAdI is released (C0) and only released APIs are used inside |
| Known limitations | Placeholder interface; method signature depends on the real BAdI |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_article_check_impl DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_badi_interface.        " marker interface of every BAdI implementation
    INTERFACES zif_ex_article_check.     " placeholder for the released BAdI interface
ENDCLASS.

CLASS zcl_article_check_impl IMPLEMENTATION.
  METHOD zif_ex_article_check~check.
    " Example rule: season code is mandatory for fashion articles.
    IF article-category = 'FASHION' AND article-season IS INITIAL.
      APPEND VALUE #( severity = 'E'
                      text     = |Season code is required for fashion articles| )
             TO messages.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

**Example 2: extending a CDS view entity with an association field**

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA 2023+, Public Edition, ABAP environment |
| Target release | 2023 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects: ZI_ARTICLESEASON (base view entity exposing association `_Season`), ZE_ARTICLESEASON_EXT |
| Required released APIs | For SAP views: the base view must be released for extension (C0). Here a custom base view is used |
| Clean Core | Level A |
| Known limitations | Base view must expose the association; extension of SAP views is allowed only where SAP releases them for extension |
| Verification | Illustrative or pseudocode |

```sql
// Extension of a custom CDS view entity: adds the season description
extend view entity ZI_ArticleSeason with
{
  _Season.SeasonDescription as SeasonDescription
}
```

**Example 3: side-by-side outbound HTTP call from the ABAP environment using a
communication arrangement**

| Attribute | Value |
| --- | --- |
| SAP product | SAP Business AI Platform, ABAP environment (also ABAP Cloud in S/4HANA) |
| Target release | Current cloud release |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects: communication scenario Z_ARTICLE_COMM_SCENARIO with outbound service Z_ARTICLE_API_REST; class ZCL_ARTICLE_REMOTE_READER |
| Required released APIs | CL_HTTP_DESTINATION_PROVIDER, CL_WEB_HTTP_CLIENT_MANAGER, IF_WEB_HTTP_CLIENT, IF_WEB_HTTP_RESPONSE (verify method signatures in your release) |
| Clean Core | Level A (released APIs only; remote target is a released API of S/4HANA) |
| Known limitations | No retry, paging or JSON mapping shown; error handling minimal |
| Verification | Requires target-system verification |

```abap
CLASS zcl_article_remote_reader DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS read_article
      IMPORTING article_id  TYPE string
      RETURNING VALUE(json) TYPE string
      RAISING   cx_http_dest_provider_error
                cx_web_http_client_error.
ENDCLASS.

CLASS zcl_article_remote_reader IMPLEMENTATION.
  METHOD read_article.
    " Destination comes from the communication arrangement, not from hard-coded URLs
    DATA(destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                          comm_scenario = 'Z_ARTICLE_COMM_SCENARIO'
                          service_id    = 'Z_ARTICLE_API_REST' ).
    DATA(client) = cl_web_http_client_manager=>create_by_http_destination( destination ).
    DATA(request) = client->get_http_request( ).
    request->set_uri_path( |/Article('{ article_id }')| ).
    DATA(response) = client->execute( if_web_http_client=>get ).
    json = response->get_text( ).
    client->close( ).
  ENDMETHOD.
ENDCLASS.
```

**Example 4: classic extension using a classic API (Level B candidate)**

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise / Private Edition; also ECC |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, ECC |
| Required objects | Example custom object: ZCL_PO_READER_CLASSIC |
| Required released APIs | BAPI_PO_GETDETAIL1 (a BAPI; check its classification as classic API in the Cloudification Repository for your release) |
| Clean Core | Level B if the BAPI is classified as classic API; otherwise lower |
| Known limitations | Only header data read; error handling reduced to RETURN table check |
| Verification | Requires target-system verification |

```abap
CLASS zcl_po_reader_classic DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS get_supplier
      IMPORTING po_number       TYPE ebeln
      RETURNING VALUE(supplier) TYPE elifn.
ENDCLASS.

CLASS zcl_po_reader_classic IMPLEMENTATION.
  METHOD get_supplier.
    DATA header TYPE bapimepoheader.
    DATA return TYPE STANDARD TABLE OF bapiret2 WITH EMPTY KEY.

    CALL FUNCTION 'BAPI_PO_GETDETAIL1'
      EXPORTING
        purchaseorder = po_number
      IMPORTING
        poheader      = header
      TABLES
        return        = return.

    IF NOT line_exists( return[ type = 'E' ] ).
      supplier = header-vendor.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

- **Example 1:** In ABAP Cloud, a BAdI implementation is a class implementing the BAdI
  interface plus the marker interface `IF_BADI_INTERFACE`, attached to an enhancement
  implementation created in ADT. Inside, only released APIs may be used; the compiler
  enforces it. Find the real BAdI and its method signature in ADT's Released Objects.
- **Example 2:** `EXTEND VIEW ENTITY` adds elements to a view entity without touching
  it. For SAP views, only views released for extension can be extended; the base view
  must expose what you need (for example an association or an extension include).
- **Example 3:** In ABAP Cloud you never hard-code hosts or credentials. The communication
  arrangement binds a communication scenario and service to a communication system,
  which carries URL and authentication. This is the standard side-by-side pattern for
  calling released S/4HANA APIs.
- **Example 4:** Classic code calling a BAPI. Whether this counts as Level B depends on
  the BAPI's classification in SAP's classic API list (SRC-CC-003). In the ABAP for Cloud
  Development language version this call would not compile unless SAP had released it
  for ABAP Cloud.

## 11. Diagrams

```mermaid
%%{init: {"quadrantChart": {"chartWidth": 720, "chartHeight": 520, "pointLabelFontSize": 13}}}%%
quadrantChart
    title Extension options: coupling vs upgrade safety
    x-axis Low upgrade safety --> High upgrade safety
    y-axis Loose coupling --> Tight coupling
    quadrant-1 On-stack clean
    quadrant-2 Risky and tight
    quadrant-3 Rare
    quadrant-4 Decoupled clean
    Modification: [0.08, 0.95]
    Implicit enhancement: [0.15, 0.9]
    Classic internal objects: [0.35, 0.85]
    Classic API: [0.6, 0.8]
    ABAP Cloud on-stack: [0.85, 0.75]
    Key user: [0.9, 0.7]
    Side-by-side events: [0.9, 0.15]
    Side-by-side remote API: [0.85, 0.3]
```

## 12. Best practices

- **Released first.** Always search released APIs and extension points first; use the
  Cloudification Repository viewer and ADT's API state.
- **ABAP Cloud for all new on-stack code** in 2022+ systems, even in Private Edition
  (SRC-REL-001).
- **Wrappers in dedicated packages** with clear ownership, documented reason, and a
  removal plan when SAP releases a successor (SRC-CC-001).
- **Central ATC** on the ABAP environment with the clean core checks, blocking mode for
  priority 1 and 2 findings in development (SRC-CC-002).
- **Prefer events over polling** for side-by-side.
- **Do not over-use side-by-side:** synchronous checks inside a transaction belong
  on-stack.

## 13. Common mistakes

1. Believing that Private Edition requires all code to be Level A. It does not; levels B
   and C are acceptable with governance.
2. Labelling all classic code "Level D". Most classic BAdIs and user exits are B or C.
3. Building a wrapper for an object that already has a released successor.
4. Using key-user custom logic for complex logic that needs unit tests and versioning.
5. Ignoring the authorization model when moving logic side-by-side.
6. Copying SAP internal CDS views into Z views to "avoid" internal usage; the copy still
   depends on internal tables (Level C or worse).

## 14. Anti-patterns

- **Wrapper explosion:** hundreds of thin wrappers around internal objects, giving
  ABAP Cloud a "clean" facade over Level C code with no plan to retire them.
- **Side-by-side for everything:** latency, duplication and cost without benefit.
- **Exemption by default:** approving ATC exemptions without reason or expiry.
- **Hidden modification:** implicit enhancements at the start of SAP methods to replace
  standard logic (Level D).

## 15. Performance considerations

- On-stack ABAP Cloud and CDS run close to the data; side-by-side requires careful API
  design (filtering, paging, `$select`) and caching.
- Wrapper layers add call overhead mostly negligible compared to DB time; measure with
  ABAP traces.
- For extraction-heavy use cases (planning integration), on-stack CDS views with
  delta mechanisms or Business Data Cloud data products are usually more efficient than
  repeated API calls (judgment).

## 16. Security considerations

- ABAP Cloud enforces authorization checks through CDS access control and RAP
  authorization; classic code must call `AUTHORITY-CHECK` explicitly.
- Side-by-side apps need principal propagation or technical users with least privilege
  defined in communication arrangements.
- Key-user tools respect business roles; restrict who can create custom logic.

## 17. Testing strategies

| Family | Test approach |
| --- | --- |
| Key user | Functional tests in Fiori; test in Q before transport |
| On-stack ABAP Cloud | ABAP Unit with test doubles (CDS Test Double Framework, `CL_ABAP_TESTDOUBLE`), RAP EML tests |
| Side-by-side | Unit tests in the runtime, contract tests against released API specs, integration tests with mocks |
| Classic | ABAP Unit where possible, regression after upgrades; changelog checks for Level C |

## 18. Debugging and troubleshooting

| Symptom | Cause | Action |
| --- | --- | --- |
| "Use of object X is not permitted (not released)" | ABAP Cloud package uses unreleased object | Find released successor; otherwise wrapper in Standard ABAP |
| BAdI implementation not called | Filter values, inactive implementation, wrong enhancement spot | Check in ADT; debug BAdI call with breakpoint on `GET BADI` / `CALL BADI` in SAP code (read-only) |
| Side-by-side call returns 401/403 | Communication user roles, certificate, scenario not assigned | Check communication arrangement and roles |
| ATC reports Level C for code using a BAPI | BAPI not classified as classic API in your version of the classification | Update Cloudification Repository data / notes; check successor |

## 19. Alternatives and trade-offs

| Decision | Option A | Option B | Choose A when |
| --- | --- | --- | --- |
| Synchronous validation | On-stack released BAdI | Side-by-side via API | Must run within the SAP LUW |
| New UI for planners | RAP on-stack | CAP side-by-side | Data and logic are in S/4HANA, ABAP team |
| Missing API | Wrapper (classic) | Wait / request API | Business need now and wrapper is maintainable |
| Integration logic | Integration Suite | Custom ABAP | Many systems, mappings, monitoring needed |

## 20. Real-world enterprise scenarios

1. **Retail article master enhancement after conversion:** 300 classic enhancements
   found. Classification via central ATC: most are classic BAdIs and user exits (B/C),
   a few implicit enhancements (D). Plan: remove D before go-live, convert reports to RAP
   apps over two years, register Level C objects for changelog checks.
2. **IBP integration:** custom CDS extraction views rebuilt on released CDS views where
   available (Level A), keeping a small number of internal-view-based views at Level C
   with documented reasons.
3. **Supplier collaboration:** side-by-side CAP app on SAP Business AI Platform,
   consuming purchase order events and released APIs, so the S/4 core stays clean.

## 21. Hands-on exercises

1. In an ABAP trial system, find three released BAdIs in the Released Objects tree and
   note their extension points.
2. Write Example 2 against a custom base view of your own and activate it in a trial.
3. Take ten classic enhancements from your project (anonymised) and classify each by
   Level A-D with a one-line reason.
4. Design a side-by-side variant of one on-stack requirement and compare effort.

## 22. Exercises with reference solutions

**Exercise A.** Classify: an implicit enhancement at the start of an SAP method that skips
standard logic.
*Solution:* Level D (implicit enhancements are named as Level D in SRC-CC-001).

**Exercise B.** Classify: an ABAP Cloud RAP app in Private Edition 2025 that reads
released CDS views and calls a custom wrapper class (Standard ABAP, C1-released) around
an unclassified function module.
*Solution:* The RAP app itself is Level A code, but it depends on a wrapper whose
implementation uses an internal object, so the wrapper is Level C and needs changelog
checks. Overall the extension is only as clean as its lowest component; document the
wrapper and track a successor API.

**Exercise C.** A Public Edition customer asks for a custom field on supplier invoice items
that must appear in an existing Fiori app and an OData API. Which technique?
*Solution:* Key-user Custom Fields app with UI and API enablement (Level A). Developer
extensibility only if logic beyond field enablement is needed.

## 23. Interview questions and answers

1. **Q: Name the four extension families.**
   A: Key-user (in-app), on-stack developer (ABAP Cloud), side-by-side (SAP Business AI
   Platform), classic (Standard ABAP).
2. **Q: Which levels are reachable with classic ABAP?**
   A: B, C, D. Level A is reserved for ABAP Cloud on-stack and side-by-side
   (SRC-CC-001).
3. **Q: What replaced the 3-tier model and why?**
   A: The clean core level concept (A-D), because a binary clean/not-clean split did not
   help customers prioritise remediation of classic code (SRC-CC-001).
4. **Q: Is a custom wrapper still recommended?**
   A: Yes, as a pattern in Standard ABAP packages for missing released APIs; it is no
   longer a separate tier (SRC-CC-001).
5. **Q: When do you choose side-by-side over on-stack?**
   A: When the extension has its own lifecycle, serves several systems or external users,
   or must scale independently; not for synchronous checks inside the SAP LUW.
6. **Q: How does the system prevent ABAP Cloud code from using unreleased objects?**
   A: The ABAP for Cloud Development language version, enforced by the compiler and ATC.
7. **Q: What is the Cloudification Repository?**
   A: SAP's GitHub repository with machine-readable lists of released APIs and classic
   API classifications, used by the ATC *Usage of APIs* check (SRC-CC-003).
8. **Q: Which ATC variant supports clean core and where is it available?**
   A: `ABAP_CLEAN_CORE_DEVELOPMENT`, available in the ABAP environment (central ATC) and
   S/4HANA 2025 FPS01+; S/4HANA 2023 adds the checks via SAP Note 3565942 (SRC-CC-002).
9. **Q: Since which on-premise release can you use ABAP Cloud on-stack?**
   A: S/4HANA 2022.
10. **Q: What is Level C and what does it require?**
    A: Classic code using SAP internal objects; conditionally clean if changelog checks are
    done before release upgrades (SRC-CC-001).
11. **Q: What did ABAP Platform 2025 add for key users?**
    A: Fiori elements app generation for custom business objects, key-user behavior
    extensions for SAP RAP BOs, and an extension field wizard on the developer side
    (SRC-REL-001).
12. **Q: How do you call an S/4HANA API from the ABAP environment without hard-coded
    URLs?**
    A: Through a communication arrangement and `CL_HTTP_DESTINATION_PROVIDER` with the web
    HTTP client (Example 3).

## 24. Mastery checklist

- [ ] I can draw the extension architecture from memory.
- [ ] I can classify any enhancement into Level A-D and explain why.
- [ ] I can explain the old 3-tier terms in the new model.
- [ ] I can implement a BAdI and a CDS extension in ABAP Cloud.
- [ ] I can design a side-by-side extension with events and released APIs.
- [ ] I can set up (or specify) central ATC with the clean core variant.

## 25. Related topics

- [Deployment models](01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001)
- [Release strategy](02-release-strategy.md) (SAP-ARCH-RELEASES-001)
- [Landscape overview](04-landscape-overview.md) (SAP-ARCH-LANDSCAPE-001)
- [Release compatibility matrix](../36-Release-Compatibility/01-release-compatibility-matrix.md) (SAP-REL-MATRIX-001)
- [Technology radar](../35-Technology-Radar/01-technology-radar.md) (SAP-RADAR-OVERVIEW-001)
- Clean Core levels A-D: SAP-CC-LEVELS-001 (03-Clean-Core)

## 26. Official documentation and references

| Source ID | Title |
| --- | --- |
| SRC-CC-001 | ABAP extensibility guide - clean core (August 2025 update) |
| SRC-CC-002 | ATC recommendations for clean core governance |
| SRC-CC-003 | Cloudification Repository |
| SRC-CC-004 | ABAP Extensibility Guide (SAP document) |
| SRC-CC-005 | Clean core extensibility white paper |
| SRC-REL-001 / 002 | ABAP Platform 2025 / 2023 |
| SRC-REL-004 | ABAP Platform roadmap overview (ABAP Cloud scope per product) |

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for level definitions and the family/level mapping (SAP-authored
  sources); medium for availability of individual key-user features by release.
- Verified against: SRC-CC-001, SRC-CC-002, SRC-REL-001, SRC-REL-002.
- Not verified: wrapper level grading (see callout); exact method signatures in Examples 1
  and 3; classification of `BAPI_PO_GETDETAIL1` in the current classic API list.
- Code: no example executed or syntax-checked.
