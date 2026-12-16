---
id: SAP-CC-LEVELS-001
title: Clean Core Levels A to D
domain: CC
type: module
difficulty: intermediate
priority: P0
prerequisites: []
related_topics:
  - SAP-CC-ATC-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CC-CHEATSHEET-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-ONPREM-001
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-VDM-001
  - SAP-BTP-EXTENSION-DECISION-001
  - SAP-INT-IDOC-RFC-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-ENH-CATALOGUE-001
  - SAP-MIG-PATHS-001
  - SAP-EA-NFR-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Level A on-stack: S/4HANA 2022 (ABAP Cloud). Level concept guidance: August 2025 extensibility guide."
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 8
tags: [clean-core, extensibility, levels, abap-cloud, classic-api, released-api, governance, three-tier-model]
aliases: [clean core level concept, Level A, Level B, Level C, Level D, clean core maturity model, 3-tier model successor]
sources: [SRC-CC-001, SRC-CC-002, SRC-CC-003, SRC-CC-004, SRC-CC-005, SRC-CC-006, SRC-CC-009, SRC-CC-010, SRC-CC-011, SRC-CC-012, SRC-CC-013, SRC-CC-014, SRC-CC-018]
---

# Clean Core Levels A to D

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate (the concept is simple; applying it to a grown system is advanced) |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - every RISE with SAP and private cloud project now speaks in levels; SAP's own dashboards report them (SRC-CC-007) |
| Future relevance | High - SAP positions the level concept as the frame for all ABAP extension work in private cloud and on-premise |
| Clean Core relevance | This is the definition of the levels themselves |
| Products and releases | S/4HANA on-premise and Cloud Private Edition (any release can be assessed; Level A on-stack needs 2022+); concepts also explain ECC readiness, public cloud and BTP ABAP environment |
| Deployment models | ECC (assessment only), on-premise, private cloud, public cloud (Level A only), BTP ABAP environment (Level A only) |

> **Release note:** SAP increasingly calls SAP S/4HANA Cloud Public Edition **SAP Cloud ERP** and SAP S/4HANA Cloud Private Edition **SAP Cloud ERP Private** in 2025-2026 material (SRC-CC-009, SRC-CC-010). This knowledge base uses the older, more specific names because most technical documentation still does. Product naming belongs in 36-Release-Compatibility and is volatile.

## 1. Executive summary

In August 2025 SAP replaced the binary "clean / not clean" view of the **3-tier extensibility model** with the **clean core level concept**: four levels, A to D, that grade each custom extension by how it touches SAP software (SRC-CC-001, SRC-CC-005).

| Level | SAP name (SRC-CC-009) | One-line meaning | Clean? |
| --- | --- | --- | --- |
| A | Extend with SAP Build | ABAP Cloud on-stack using released APIs, or side-by-side on SAP BTP | Clean |
| B | Leverage Classic APIs | Classic ABAP that uses only SAP-nominated classic APIs and recommended classic technologies | Clean (upgrade-stable in practice, without a formal contract) |
| C | Access Internal Objects | Classic ABAP that uses SAP internal (unclassified) objects | Conditionally clean, if changelog checks are run before every upgrade |
| D | Not Recommended Extensions | Modifications, implicit or explicit enhancements, write access to SAP tables, objects marked "no API" | Not clean; technical debt |

Three facts carry most of the weight:

1. **The level is a property of the extension's dependencies, not of its programming language alone.** A classic ABAP report can be Level B; an ABAP Cloud class is always Level A on-stack because the compiler will not let it use anything else.
2. **SAP decides the classification of SAP objects, not the developer.** The classification lives in the Cloudification Repository on GitHub (released APIs and classic APIs) and is evaluated by the ATC check *Usage of APIs* (SRC-CC-002, SRC-CC-003).
3. **The tier 2 wrapper idea survives.** Wrappers are still recommended, kept in dedicated packages, and governed. What changed is that tier 2 is no longer called a "layer" (SRC-CC-001, author reply).

## 2. Learning objectives

After this module you can:

- Define each of the four levels in SAP's terms and in your own words.
- Classify any SAP object usage in custom code into a level using the Cloudification Repository states.
- Explain what changed from the 3-tier model, and map old tier labels to levels.
- State which levels exist in ECC, S/4HANA on-premise, private cloud, public cloud and the BTP ABAP environment.
- Explain release contracts C0 to C4 and the three ABAP language versions, and how they relate to Level A.
- Explain why Level C is "conditionally clean" and what the changelog for SAP objects does.
- Defend a level classification for a real extension in a design review or interview.

## 3. Prerequisites

- Classic ABAP development experience (reports, BAdIs, user exits, function modules).
- Basic ABAP Cloud vocabulary: released API, ABAP Development Tools (ADT), RAP, CDS view entities.
- Helpful: you have seen ATC results in ADT.

## 4. Conceptual explanation

### 4.1 What "clean core" means

> **SAP official:** SAP describes a clean core system as one that is up to date, documented, unmodified, consistent, efficient, and whose custom extensions are decoupled from SAP source code (SRC-CC-009).

SAP defines five **clean core dimensions** (SRC-CC-010, SRC-CC-011, SRC-CC-015):

| Dimension | Goal | Where it is covered in this KB |
| --- | --- | --- |
| Processes | Stay close to SAP standard processes; extend only for differentiation | 19-Enterprise-Architecture |
| Extensions (extensibility) | Decouple custom code from SAP code | **This folder** |
| Data | Clean, governed, right-sized master and transactional data | 11-Data-Analytics, 17-Migration |
| Integrations | Standard, released APIs and events | 10-Integration |
| Operations | Governance, monitoring, regular upgrades | 15-DevOps |

The **level concept applies to the extensibility dimension**. When someone says "our system is 80 percent Level A", they are talking about custom objects, not about data quality or process fit.

### 4.2 Why SAP changed the model

The 3-tier model (2022-2025) described how ABAP Cloud and classic ABAP coexist in one system (SRC-CC-001):

- **Tier 1:** ABAP Cloud on-stack extensions and side-by-side extensions built with SAP Build on SAP BTP.
- **Tier 2:** a "cloud API enablement" area: custom wrappers around unreleased SAP objects, released for use by tier 1.
- **Tier 3:** classic ABAP extensions.

Only tier 1 (and tier 2 when it followed SAP recommendations) counted as clean. Tier 3 was "not clean". Governance used the ATC checks for **ABAP Cloud readiness**.

SAP's stated reasons for moving on (SRC-CC-001):

- The binary split was too restrictive for systems with large amounts of classic custom code.
- Some new requirements must still be built in classic ABAP, because the application area is not covered by released APIs or runs on SAP GUI-based frameworks.
- Many classic technologies (SAP's example is the ABAP List Viewer) are implementation-stable and carry little upgrade risk, so treating all classic code as equally "unclean" hid the real risks.

> **Expert judgment:** The old model mixed two questions: "which programming model?" and "how risky is the dependency?". The level concept answers the second question for classic code. ABAP Cloud remains the target for new work; the levels let you rank and pay down the risk in the classic code you already have.

### 4.3 The four levels in detail

#### Level A: Extend with SAP Build

> **SAP official:** Level A covers the cleanest extensions, built either on-stack with the ABAP Cloud development model or side-by-side with any SAP Build option on SAP BTP (ABAP Cloud, CAP, low-code and no-code) (SRC-CC-001, SRC-CC-009).

What qualifies:

| Kind | Examples |
| --- | --- |
| Key user extensibility | Custom fields, custom logic (BAdI implementations in ABAP for Key Users), custom CDS views app, custom business objects, UI adaptation |
| Developer extensibility (on-stack ABAP Cloud) | RAP business objects in your namespace, custom CDS view entities on released CDS views, implementations of released BAdIs, extensions of C0-released objects |
| Side-by-side | CAP or RAP apps on SAP BTP calling released remote APIs (C2) and events, SAP Build Apps, SAP Build Process Automation |

The rule underneath: only **released APIs** and **released extension points** are used, and on-stack code is written in the ABAP language version **ABAP for Cloud Development**, which makes the compiler enforce the rule (SRC-CC-012).

#### Level B: Leverage Classic APIs

> **SAP official:** Level B is reached by classic ABAP extensions that follow SAP recommendations for classic development technologies and use frameworks offered as **classic SAP APIs** (SRC-CC-001). Classic APIs are well defined, documented and generally upgrade-stable, but have no formal stability contract (SRC-CC-009).

SAP publishes the list of classic APIs as `objectClassifications_SAP.json` in the Cloudification Repository (SRC-CC-002, SRC-CC-003). Classifications cover function modules, classes and interfaces, CDS views and BO interfaces (behavior definitions) (SRC-CC-002). Familiar BAPIs belong here when they are classified as classic APIs. SAP Note 3578329 lists which classic **frameworks and technologies** sit at which level (SRC-CC-018).

Points that are easy to get wrong:

- **A component being Level B does not make every object in it a classic API.** An SAP developer explained that the ALV component is rated Level B and comes with nominated classic APIs; ALV internal objects that are not nominated are Level C (SRC-CC-002, comment by an SAP author).
- **DDIC types are not checked.** Data elements, domains, structures and table types used as types produce no ATC finding (SRC-CC-002). An SAP author confirmed that using a non-released DDIC type (for example `TYPE t001`) counts as Level B, and recommended using released types such as the CDS view `I_CompanyCode` where available (SRC-CC-001, comment).
- **IDocs, including IDoc extensions, are Level B** according to an SAP author's reply (SRC-CC-001, comment).
- Classic APIs marked as **transactional-consistent** can be called from RAP-based applications (SRC-CC-002).

#### Level C: Access Internal Objects

> **SAP official:** Level C contains classic extensions that cannot be Level B because they use arbitrary SAP internal objects. They are **conditionally clean** if dedicated checks are run before each upgrade, following the **changelog for SAP objects** approach (SRC-CC-001).

Typical Level C dependencies:

- Calling an SAP function module or class that is neither released nor classified as a classic API.
- **Reading** SAP database tables or DDIC table views directly with ABAP SQL (the ATC check reports a warning) (SRC-CC-002).
- Using an SAP object with Cloudification Repository state "not to be released" when no other entry exists for it (SRC-CC-001, author reply).
- SAP Query (SQVI and similar), which SAP Note 3578329 rates Level C (SRC-CC-001, author reply; SRC-CC-018).

The changelog for SAP objects lists SAP objects and sub-objects (methods, parameters, attributes, CDS fields) that changed incompatibly in a new release. It is downloaded with the Simplification Database and evaluated by the ATC check *Usage of APIs*. The first version covers deletions for upgrades from S/4HANA 2023 to 2025 (SRC-CC-006). Details are in [ATC clean core governance](02-atc-clean-core-governance.md).

#### Level D: Not Recommended Extensions

> **SAP official:** Level D is not clean core. It includes severe violations of SAP development recommendations: modifications, use of SAP objects marked not recommended, and not recommended extension technologies such as implicit enhancements (SRC-CC-001). SAP also lists direct write access to SAP tables here (SRC-CC-009).

Typical Level D findings:

| Pattern | ATC signal (SRC-CC-002) |
| --- | --- |
| Modification of SAP source code (SPAU-relevant) | *Search for customer modifications* |
| Implicit **and explicit** enhancement points and sections | *Allowed SAP enhancement technologies* (an SAP author confirmed both implicit and explicit enhancements are Level D, SRC-CC-001) |
| `INSERT`, `UPDATE`, `MODIFY`, `DELETE` on SAP tables | *Usage of APIs*: error |
| Use of an object classified "no API" | *Usage of APIs*: error with successor, if one exists |

> **Release note:** Some classic user exits are physically modifications of SAP includes (for example the sales order user-exit includes of `SAPMV45A`). SAP Note 3589866 treats such SD user exits as acceptable, and SAP Note 3679781 lets these technical modifications be excluded from the clean core ATC check (SRC-CC-001, author replies; SRC-CC-022). Without that note, the check reports them as modifications. Code added to such an exit through an implicit enhancement is still Level D.

### 4.4 Classification rules for SAP objects

The Cloudification Repository assigns states to SAP objects. The mapping to levels, confirmed by an SAP author for the general case (SRC-CC-001 comments; SRC-CC-002):

| Cloudification Repository state | Level of custom code that uses it | ATC *Usage of APIs* result |
| --- | --- | --- |
| Released | A (in ABAP Cloud), no finding in classic | No finding |
| Deprecated | A, but switch to the successor | Finding for deprecation (verify message type in your release) |
| Classic API | B | Information |
| Not classified (internal) | C | Warning |
| Not to be released, with no other entry | C | Warning |
| No API | D | Error, with successor where provided |
| SAP table or DDIC table view: read | C | Warning |
| SAP table or DDIC table view: write | D | Error |
| DDIC types (data element, domain, structure, table type) | Not evaluated; treated as B | No finding |

> **SAP official:** "everything which is not level A, B or D is level C" (author reply, SRC-CC-001).

> **Unverified:** The exact ATC message for deprecated objects under the *Usage of APIs* check was not visible in the sources read. Check the check documentation in ADT.

**How a whole object gets its level.** An extension's level is the **worst** level of any dependency it has. One table write makes the class Level D, even if 99 other statements are Level A. This "weakest link" rule is how the RISE with SAP Methodology dashboard's Clean Core Share is built from ATC findings (SRC-CC-007; the aggregation rule itself is **expert judgment** consistent with that description).

### 4.5 Released APIs, release contracts and language versions

Level A depends on **released APIs**. A released API is an SAP object with a **release contract** that SAP commits not to break incompatibly. The ABAP Keyword Documentation names five contracts (SRC-CC-013):

| Contract | Name | Used for |
| --- | --- | --- |
| C0 | Extend | Adding fields or behavior at defined extension options (for example extending a released CDS view or RAP BO) |
| C1 | Use System-Internally | Using the object from code in another ABAP language version in the same system (for example ABAP Cloud code calling it) |
| C2 | Use as Remote API | Exposing the object as a stable remote interface (OData, SOAP) |
| C3 | Manage Configuration Content | Configuration tables used by business configuration tools |
| C4 | Use in ABAP-Managed Database Procedures | Objects used from AMDP methods; stricter than C1, no later changes |

ABAP **language versions** control what the compiler permits (SRC-CC-012):

| Language version | Used for | Level |
| --- | --- | --- |
| ABAP for Cloud Development | Developer extensibility, BTP ABAP environment | Level A only (compiler enforced) |
| ABAP for Key Users | Key user custom logic | Level A only |
| Standard ABAP | Classic ABAP | Level B, C or D depending on dependencies |

> **Technical restriction:** In SAP BTP ABAP environment and S/4HANA Cloud Public Edition, ABAP Cloud is the only development model. In S/4HANA on-premise and Cloud Private Edition, ABAP Cloud coexists with classic ABAP (SRC-CC-012). ABAP Cloud on-stack is available in S/4HANA on-premise from release 2022 and is not downported (SRC-CC-014).

### 4.6 Mapping old tier labels to levels

| 3-tier label | Level concept equivalent | Comment |
| --- | --- | --- |
| Tier 1 on-stack (ABAP Cloud) | Level A | Unchanged |
| Tier 1 side-by-side (SAP BTP) | Level A | Unchanged |
| Tier 1 key user extensibility | Level A | Unchanged |
| Tier 2 wrapper | The wrapper itself: B, C or D depending on what it wraps. Its ABAP Cloud consumers: A | SAP keeps the wrapper pattern and recommends separate packages (SRC-CC-001 author reply) |
| Tier 3 using classic APIs | Level B | Newly recognised as clean |
| Tier 3 using internal objects | Level C | Newly "conditionally clean" |
| Tier 3 with modifications, enhancement points, table writes | Level D | Still not clean |

> **SAP official:** No special transition is needed. As before, ABAP Cloud objects go in packages of a software component with language version *ABAP for Cloud Development*, and classic developments, including custom wrappers, go in `HOME` or an existing software component with *Standard ABAP* (SRC-CC-001, author reply).

### 4.7 Differences by deployment model

| Concept | ECC | S/4HANA on-premise | S/4HANA Cloud Private Edition | S/4HANA Cloud Public Edition | SAP BTP ABAP environment |
| --- | --- | --- | --- | --- | --- |
| ABAP Cloud on-stack (Level A) | Not available | From 2022 | From 2022 | Only option | Only option |
| Key user extensibility | No (Fiori key user apps are S/4HANA) | Yes | Yes | Yes | Not applicable |
| Side-by-side on BTP (Level A) | Yes, through remote APIs (classic APIs such as BAPIs and IDocs, so the ERP-side endpoint is classic) | Yes | Yes | Yes | Is the platform |
| Classic ABAP (Levels B-D) | All custom code is classic | Coexists | Coexists | Not possible | Not possible |
| Modifications (Level D) | Possible | Possible | Possible (contract and operations impact) | Not possible | Not possible |
| Level concept used for | Readiness assessment before conversion (`ABAP_CLEAN_CORE_READINESS` from ATC on BTP, SRC-CC-002) | Governance and assessment | Governance, assessment, RISE dashboard KPIs (SRC-CC-007) | Not needed: everything is A by construction | Not needed: everything is A by construction |
| Changelog for Level C | Not applicable | From 2023 to 2025 upgrade (SRC-CC-006) | Same | Not applicable | Not applicable |

> **SAP official:** One SAP author notes that the clean core concept, in the sense of governing source-level customization, applies to Cloud ERP Private, because the public edition cannot be customized in its source code, only extended (SRC-CC-009).

> **Recommended practice:** On releases below 2022, prepare for Level A by using RAP, CDS and ADT where available, recommended classic extension techniques and classic APIs (SRC-CC-001, author reply).

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    subgraph SAP["SAP-owned"]
      CR["Cloudification Repository<br/>released + classic API JSON"]
      CL["Changelog for SAP objects<br/>(Simplification DB)"]
      N["SAP Note 3578329<br/>technology levels"]
    end
    subgraph Sys["Your S/4HANA system"]
      CC["Custom code"]
      ATC["ATC check<br/>Usage of APIs"]
      ENH["ATC check<br/>Allowed enhancement tech"]
      MOD["ATC check<br/>Customer modifications"]
    end
    CR --> ATC
    CL --> ATC
    CC --> ATC
    CC --> ENH
    CC --> MOD
    ATC --> F["Findings: none / info / warning / error"]
    ENH --> F
    MOD --> F
    F --> L["Level A / B / C / D per object"]
    N -.guides.-> L
```

How the pieces fit:

1. **SAP classifies.** Released state and contracts come from the objects' API state in the system and from `objectReleaseInfo*.json`; classic API nominations come from `objectClassifications_SAP.json` (SRC-CC-003).
2. **ATC measures.** The *Usage of APIs* check reads the classification and reports each usage with a severity (SRC-CC-002).
3. **You govern.** Severity maps to a level; exemptions record accepted Level C or D usages; the baseline hides legacy findings so new code is judged strictly.
4. **You report.** Results can be imported into the RISE with SAP Methodology dashboard (Clean Core Share, Technical Debt Score) (SRC-CC-007).

> **Technical restriction:** The analysis runs entirely in the customer system. SAP states that no customer data is sent to GitHub during the check (SRC-CC-002).

## 6. Business use cases

| Situation | How levels help |
| --- | --- |
| RISE with SAP contract and transformation planning | A shared vocabulary between business, IT and SAP for the extension portfolio |
| Upgrade planning | Level C objects are the ones to test against the changelog; Level D objects need SPAU/SPDD work and regression tests |
| Budgeting technical debt | Count of Level D objects and Technical Debt Score trend become management KPIs (SRC-CC-007) |
| Vendor and partner selection | Require partners to deliver Level A or B; Level C only with exemption |
| Retail rollout | A new store format needs new purchasing logic; levels decide whether it is a key user BAdI (A), a classic BAdI (B) or an enhancement point (D) |

## 7. Technical use cases

- Design review: assign a target level to each new object before it is built.
- Code review: reject merges that lower the level of an existing object (for example adding a table write to a Level B class).
- Upgrade: run ATC with the changelog on all Level C objects before the upgrade project starts.
- AI-assisted coding: instruct coding agents to prefer released APIs and report the expected level of generated code (see 18-AI-Engineering).

## 8. Step-by-step: classifying an extension

1. **List dependencies.** In ADT run ATC with a clean core variant on the object, or read the code and list every SAP object it calls, reads, writes or enhances.
2. **Look up each SAP object.** ADT shows the API state of an object (released, deprecated) in its properties; the Cloudification Repository viewer shows classic API and "no API" classifications (SRC-CC-002, SRC-CC-003).
3. **Apply the table in section 4.4** to each dependency.
4. **Check the technique.** Modification or enhancement point/section means Level D regardless of the API usages.
5. **Take the worst level** as the object's level.
6. **Record** the level, the deciding dependency and the remediation option (released successor, classic API, wrapper, redesign) in your technical debt register.

## 9. Code examples

Each example reads purchase order items for a vendor. The business logic is identical; only the dependencies change.

### 9.1 Level D: direct write to an SAP table

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom object: `ZCL_PO_FLAG_LEGACY` |
| Required released APIs | None |
| Clean Core | Level D: `UPDATE` on SAP table `EKPO` is an error in *Usage of APIs* |
| Known limitations | Bypasses the purchase order business logic, change documents and locks |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_po_flag_legacy DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS block_items IMPORTING iv_ebeln TYPE ebeln.
ENDCLASS.

CLASS zcl_po_flag_legacy IMPLEMENTATION.
  METHOD block_items.
    " Anti-pattern: writes SAP's table directly (Level D)
    UPDATE ekpo SET loekz = 'S' WHERE ebeln = @iv_ebeln.
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Level C: direct read of SAP tables

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom object: `ZCL_PO_READ_LEGACY` |
| Required released APIs | None |
| Clean Core | Level C: reading `EKKO`/`EKPO` is a warning in *Usage of APIs* |
| Known limitations | Breaks if SAP changes the table layout; no authorization check |
| Verification | Illustrative or pseudocode |

```abap
METHOD get_open_items.
  " Reads SAP tables directly: Level C (conditionally clean, needs changelog checks)
  SELECT p~ebeln, p~ebelp, p~matnr, p~menge
    FROM ekko AS k
    INNER JOIN ekpo AS p ON p~ebeln = k~ebeln
    WHERE k~lifnr = @iv_supplier
      AND p~loekz = @space
    INTO TABLE @rt_items.
ENDMETHOD.
```

### 9.3 Level A: ABAP Cloud with released CDS views

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud), also public cloud |
| Target release | 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object: `ZCL_PO_READ_CLOUD` |
| Required released APIs | `I_PurchaseOrderAPI01`, `I_PurchaseOrderItemAPI01` (verify C1 release and field names in your system) |
| Clean Core | Level A: only released CDS views in ABAP Cloud |
| Known limitations | Field names of the released views must be checked in ADT; the access control of the released views applies |
| Verification | Requires target-system verification |

```abap
CLASS zcl_po_read_cloud DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_item,
             purchase_order      TYPE c LENGTH 10,
             purchase_order_item TYPE n LENGTH 5,
             material            TYPE c LENGTH 40,
           END OF ty_item,
           tt_item TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.
    METHODS get_open_items
      IMPORTING iv_supplier     TYPE c
      RETURNING VALUE(rt_items) TYPE tt_item.
ENDCLASS.

CLASS zcl_po_read_cloud IMPLEMENTATION.
  METHOD get_open_items.
    " Released CDS views only; names and fields: verify in ADT (API State tab)
    SELECT item~PurchaseOrder     AS purchase_order,
           item~PurchaseOrderItem AS purchase_order_item,
           item~Material          AS material
      FROM I_PurchaseOrderItemAPI01 AS item
      INNER JOIN I_PurchaseOrderAPI01 AS hdr
        ON hdr~PurchaseOrder = item~PurchaseOrder
      WHERE hdr~Supplier = @iv_supplier
      INTO CORRESPONDING FIELDS OF TABLE @rt_items.
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

- 9.1 and 9.2 compile in classic ABAP on any release. ATC with the clean core checks would rate them D and C. 9.1 is never acceptable: it bypasses SAP business logic, locks and change documents; use the purchase order business object (BAPI as classic API, or the released RAP BO interface where available) instead.
- 9.3 compiles only if every object is released for ABAP Cloud. The compiler, not a reviewer, guarantees Level A. The access controls of the released views are evaluated, unlike the direct table read in 9.2.
- The types in 9.3 are declared locally to avoid depending on DDIC types whose release state is unknown. In a real system prefer released data elements where they exist.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    S["Custom object"] --> T{"Modification or enhancement<br/>point/section?"}
    T -- yes --> D["Level D"]
    T -- no --> W{"Writes SAP table or<br/>uses 'no API' object?"}
    W -- yes --> D
    W -- no --> I{"Uses internal object or<br/>reads SAP table?"}
    I -- yes --> C["Level C<br/>(changelog checks)"]
    I -- no --> K{"Uses classic API or<br/>classic framework?"}
    K -- yes --> B["Level B"]
    K -- no --> V{"ABAP Cloud or SAP BTP?"}
    V -- yes --> A["Level A"]
    V -- no --> B2["Classic ABAP with released APIs only:<br/>treat as Level B (see 13)"]
```

## 12. Best practices

> **Recommended practice:** "BTP-first" and highest-possible level remain SAP's core recommendation (SRC-CC-009). Build new extensions at Level A unless a documented gap forces a lower level.

1. Decide the target level **before** design, and record why a lower level is accepted.
2. Use **key user tools** for simple field extensions; SAP recommends this explicitly (SRC-CC-014).
3. Prefer **classic APIs** over internal objects in classic code: it moves code from C to B at little cost.
4. Keep wrappers in dedicated packages so they can be counted and retired (SRC-CC-001).
5. Run the clean core ATC checks in blocking mode in development systems (see [ATC governance](02-atc-clean-core-governance.md)).
6. Track the level per object over time, not only the total.

## 13. Common mistakes

| Mistake | Correction |
| --- | --- |
| "Classic ABAP is Level D." | Classic ABAP can be B or C. D is about specific techniques. |
| "Wrapping an internal object makes it Level A." | Only the ABAP Cloud consumers of the wrapper are Level A. The wrapper keeps the level of what it wraps (SRC-CC-001 author reply). See [wrapper pattern](04-wrapper-pattern.md). |
| "Explicit enhancement points are fine, only implicit ones are bad." | An SAP author states both are not recommended and belong to Level D (SRC-CC-001). Use BAdIs. |
| "Classic ABAP that uses only released APIs is Level A." | Level A on-stack means ABAP Cloud. SAP describes B to D as the levels for classic ABAP. **Expert judgment:** report such code as B unless your dashboard or SAP guidance for your release says otherwise. |
| Assuming a whole component is Level B | Only nominated classic APIs of the component are B (SRC-CC-002, author comment). |
| Treating Level C as "done" | Level C is conditional: the changelog check must run before every upgrade. |

## 14. Anti-patterns

- **Level laundering:** wrapping a table write in a "Z" function module, then calling it from ABAP Cloud and reporting Level A. The table write is still Level D and still breaks on upgrade.
- **Mass exemption:** exempting every Level C finding to reach a dashboard target. The baseline exists for legacy code; exemptions should be specific, justified and time-bound.
- **Copying SAP objects** (for example copying an SAP function group into Z) to avoid an internal-object finding. The copy no longer gets SAP fixes and silently drifts from the data model.

## 15. Performance considerations

- Released CDS views often join more than a hand-written table read. Measure with SQL trace before assuming a problem; push filters into the `WHERE` clause so the database can prune.
- When a released view is genuinely too slow for a mass process, document the conflict and see the "performance" tree in [decision trees](03-clean-core-decision-trees.md). Do not silently fall back to table reads.

## 16. Security considerations

- Released CDS views carry access controls (DCL). Direct table reads (Level C) bypass them; add explicit `AUTHORITY-CHECK` if you must keep such code.
- Table writes (Level D) bypass application authorizations, change documents and locks; this is an audit risk as well as an upgrade risk.

## 17. Testing strategies

- Unit-test wrappers and business logic with ABAP Unit; isolate SAP dependencies behind interfaces so they can be replaced by test doubles.
- For Level C objects, keep a regression test that runs after every upgrade and every support package.
- Use ATC results as a test gate in the transport release (blocking Priority 1 and 2) (SRC-CC-002).

## 18. Debugging and troubleshooting

| Symptom | Likely cause |
| --- | --- |
| ATC reports "usage of internal API" for an object you thought was classic | It is not in `objectClassifications_SAP.json`, or the check reads an outdated file; open the Cloudification Repository viewer (SRC-CC-003) |
| Key user objects produce findings | Install SAP Note 3593439 and its prerequisite (SRC-CC-023) |
| SD user exits reported as modifications | See SAP Notes 3589866 and 3679781 (SRC-CC-022) |
| Released object shows a deprecation finding | SAP deprecated it; plan to move to the successor shown in ADT |

## 19. Alternatives and trade-offs

| Option | Level | Effort | Upgrade risk | When it is right |
| --- | --- | --- | --- | --- |
| Use SAP standard | n/a | Lowest | None | Requirement is not differentiating |
| Key user extensibility | A | Low | Lowest | Fields, simple logic, UI adaptation |
| Developer extensibility (ABAP Cloud) | A | Medium | Low | Business logic with released APIs |
| Side-by-side on BTP | A | Medium-high | Low | Decoupled apps, different lifecycle, external users |
| Classic ABAP with classic APIs | B | Medium | Low-medium | Released API gap, classic UI needed |
| Classic ABAP with internal objects | C | Medium | Medium, needs changelog checks | No classic API exists; documented exemption |
| Modification or enhancement point | D | Low now, high later | High | Only as a time-boxed exception with a remediation plan |

## 20. Real-world enterprise scenarios

1. **Retailer, generic articles.** A custom report lists variants of generic articles with open purchase quantities. Original: SELECTs on `MARA` and `EKPO` (Level C). Target: custom CDS view entity on released product and purchase order views, exposed as a Fiori elements list (Level A). Gap: if no released view exposes the generic-to-variant relationship in your release, keep a documented Level C read in a wrapper until SAP releases one. (Which released view covers variant relationships: **requires verification** in your release.)
2. **Purchasing BAdI.** Price validation in the purchase order runs in classic BAdI `ME_PROCESS_PO_CUST`. If the implementation only uses the BAdI's own interface and classic APIs, it is Level B; if it also reads internal tables, Level C.
3. **Interface layer.** An inbound IDoc for supplier confirmations with a custom segment: Level B (SRC-CC-001 author reply). A custom RFC function module called by a middleware that updates `EKET` directly: Level D.

## 21. Hands-on exercises

1. Pick five Z objects from a system you know. Classify each by reading the code, then compare with ATC results.
2. Open the Cloudification Repository viewer and find the classification of three BAPIs you use.
3. Rewrite the Level C example 9.2 in ABAP Cloud in a trial system and record which released views you used.
4. Write a one-page "level policy" for a team: which levels are allowed for new code and who approves exceptions.

## 22. Exercises with reference solutions

**Exercise 1.** A class implements the released BAdI of a key user custom logic scenario in ABAP for Key Users. It also calls a Z function module that reads `MARC`. What level is the class?

*Solution:* The class itself is Level A: ABAP for Key Users can only call released objects, so it cannot call the Z function module unless that module is released for this use, which a classic Z function module normally is not. If a wrapper was released for it, the class is A and the wrapper is C (table read).

**Exercise 2.** A classic report uses `CL_SALV_TABLE` for output and reads data only from released CDS views. Level?

*Solution:* Level B, assuming `CL_SALV_TABLE` is nominated as a classic API in your Cloudification Repository version (check in the viewer). Released views add no finding; the classic ALV API adds an information message.

**Exercise 3.** Your team still has packages named `Z_TIER2_*`. Must you rename them?

*Solution:* No. SAP says no technical transition is needed (SRC-CC-001). Keep them as wrapper packages and update documentation to the level vocabulary.

**Exercise 4.** A custom enhancement implementation adds code in an explicit enhancement section of an SAP program. Level?

*Solution:* Level D (SRC-CC-001 author reply). Look for a BAdI or a released extension point.

## 23. Interview questions and answers

1. **What are the clean core levels?** A: ABAP Cloud or SAP BTP with released APIs. B: classic ABAP with classic APIs. C: classic ABAP using internal SAP objects, conditionally clean with changelog checks. D: modifications, enhancement points, table writes, "no API" objects.
2. **Why did SAP replace the 3-tier model?** Its binary split was too strict for brownfield systems with lots of classic code, some needs still require classic ABAP, and many classic technologies are stable in practice (SRC-CC-001).
3. **Is tier 2 gone?** As a named layer, yes. Wrappers remain recommended and should be kept in separate packages.
4. **Who decides if an SAP object is a classic API?** SAP, via `objectClassifications_SAP.json` in the Cloudification Repository, used by the *Usage of APIs* check.
5. **What makes Level C conditional?** Pre-upgrade checks using the changelog for SAP objects, which lists incompatible changes to SAP objects.
6. **How does ATC severity relate to levels?** No finding: released; info: classic API (B); warning: internal object or table read (C); error: "no API", table write (D). Modifications and not allowed enhancement technologies come from separate checks.
7. **Can public cloud have Level B code?** No. Only ABAP Cloud and side-by-side are possible there.
8. **What is release contract C1?** "Use System-Internally": stable use from another language version in the same system, the basis for ABAP Cloud consumption.
9. **Is a BAPI Level A?** Only if it is released for ABAP Cloud. Most BAPIs are classic APIs (Level B) when SAP has nominated them.
10. **A partner add-on calls an internal SAP function module. What can the partner do?** Request a released API through SAP's influence channels, use a classic API if one exists, or provide its own classic API classifications for its namespace (SAP Note 3630552 path, SRC-CC-019).
11. **Does a non-released DDIC structure used as a type lower the level?** It is treated as Level B; use released types where possible (SRC-CC-001 author reply).
12. **How would you present clean core status to management?** Clean Core Share (distribution A-D) and Technical Debt Score trend in the RISE with SAP Methodology dashboard, plus count of open exemptions (SRC-CC-007).

## 24. Mastery checklist

- [ ] I can state the four levels with SAP's names.
- [ ] I can map every Cloudification Repository state to a level.
- [ ] I can explain the weakest-link rule for an object's level.
- [ ] I can explain C0 to C4 and the three language versions.
- [ ] I can map tier labels to levels without saying "tier 2 is gone".
- [ ] I can explain why wrapping does not clean the wrapped dependency.
- [ ] I can describe level availability per deployment model.

## 25. Related topics

- [ATC clean core governance](02-atc-clean-core-governance.md) (SAP-CC-ATC-001)
- [Clean core decision trees](03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [Wrapper pattern](04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [Brownfield remediation](05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [Clean core cheat sheet](06-clean-core-cheat-sheet.md) (SAP-CC-CHEATSHEET-001)

## 26. Official documentation and references

- SRC-CC-004 ABAP Extensibility Guide (SAP), chapter 5 for classic ABAP, classic APIs and ATC.
- SRC-CC-005 Clean core extensibility white paper (chapter 3.3.3 explains the levels, per an SAP reply in SRC-CC-007).
- SRC-CC-001 and SRC-CC-009: SAP-authored summaries of the level concept.
- SRC-CC-002: ATC recommendations; SRC-CC-006: changelog for SAP objects.
- SRC-CC-003: Cloudification Repository and viewer.
- SRC-CC-013: release contracts (ABAP Keyword Documentation).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for level definitions, names and ATC severities; Medium for edge cases taken from SAP authors' comment replies.
- Verified against: SRC-CC-001, SRC-CC-002, SRC-CC-006, SRC-CC-009, SRC-CC-012, SRC-CC-013, SRC-CC-014.
- Not verified: the ABAP Extensibility Guide PDF and the white paper were not retrieved directly (SRC-CC-004, SRC-CC-005); SAP Note contents are restricted; exact deprecation message in *Usage of APIs*; field names of `I_PurchaseOrderAPI01` and `I_PurchaseOrderItemAPI01` in example 9.3; whether classic ABAP using only released APIs is reported as A or B in every SAP tool.
