---
id: SAP-CLOUD-MODEL-001
title: The ABAP Cloud development model
domain: CLOUD
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-ABAP-SYNTAX-001
related_topics:
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-ONPREM-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-CLOUD-TOOLING-001
  - SAP-ABAP-SYNTAX-001
  - SAP-ABAP-SQL-001
  - SAP-ABAP-UNIT-001
  - SAP-CC-LEVELS-001
  - SAP-CC-WRAPPER-001
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-MANAGED-001
  - SAP-RAP-EML-001
  - SAP-RAP-UNMANAGED-001
  - SAP-RAP-PROJECTS-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-ENH-DUMPS-LOGS-001
  - SAP-SEC-CODING-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "S/4HANA 2022 (on-premise and Private Edition); all releases of BTP ABAP environment; Public Edition 2208"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 8
tags: [abap-cloud, abap-for-cloud-development, language-version, released-api, rap, cds, clean-core, embedded-steampunk, steampunk]
aliases: [ABAP Cloud, ABAP for Cloud Development, cloud-ready ABAP, Embedded Steampunk, Steampunk, developer extensibility]
sources: [SRC-CLOUD-001, SRC-CLOUD-002, SRC-CLOUD-003, SRC-CLOUD-004, SRC-CLOUD-017, SRC-CC-001, SRC-CC-002, SRC-AI-001]
---

# The ABAP Cloud development model

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate (for an experienced classic ABAP developer) |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - every S/4HANA product line now names ABAP Cloud as the recommended model for new custom code; certification C_ABAPD is built on it (see SRC-CERT-001 in the certification domain). |
| Future relevance | High - SAP's AI tooling for ABAP (Joule for Developers, ADT MCP server) targets ABAP Cloud artefacts first (SRC-AI-001). |
| Clean Core relevance | Level A by definition: ABAP Cloud code uses only released APIs and released extension points. |
| Products and releases | SAP BTP ABAP environment (all releases), S/4HANA Cloud Public Edition (2208+), S/4HANA Cloud Private Edition and on-premise (2022+) |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

ABAP Cloud is SAP's development model for building extensions and applications
that stay stable across upgrades. It is not a new product and not a new
language. It is the same ABAP platform used with three restrictions:

1. **Language version.** Objects use the restricted language version
   *ABAP for Cloud Development*. Statements tied to SAP GUI, lists,
   dynpros, direct client handling, kernel access and similar classic
   features are not available.
2. **Released APIs only.** Code may use only SAP repository objects that SAP
   has released for ABAP Cloud under a release contract (C0 to C4). Most SAP
   database tables, function modules and classes are not released; released
   CDS views, RAP business object interfaces, BAdIs and library classes
   replace them.
3. **Modern tools and models.** Development happens in ABAP development tools
   (ADT, Eclipse or now VS Code). RAP is the transactional programming model,
   CDS is the data model, SAP Fiori is the UI.

ABAP Cloud started in the SAP BTP ABAP environment ("Steampunk") and is now
available in every S/4HANA edition. Inside an S/4HANA system the same model is
often called "Embedded Steampunk" or *developer extensibility*. In S/4HANA
Cloud Public Edition and the BTP ABAP environment, ABAP Cloud is mandatory. In
S/4HANA Cloud Private Edition and on-premise from release 2022 it is
recommended and can run side by side with classic ABAP in the same system
(SRC-CLOUD-002).

For an experienced on-premise developer the change is less about syntax and
more about **dependencies**: you stop reading `EKKO`, `MARA` and `MATDOC`
directly and start consuming `I_PurchaseOrderAPI01`, `I_Product` and
`I_MaterialDocumentHeader_2`; you stop implementing `ME_PROCESS_PO_CUST` and
start implementing released BAdIs such as `MM_PUR_S4_PO_MODIFY_ITEM`. Those
object names were checked against SAP's Cloudification Repository on
2026-12-15 (SRC-CLOUD-004).

## 2. Learning objectives

After this module you can:

- Define ABAP Cloud precisely and distinguish it from classic ABAP, Standard
  ABAP and "Steampunk".
- Explain the three ABAP language versions and how the language version is set
  per object, package and software component.
- Explain why released APIs and release contracts are the core of upgrade
  stability.
- List which products support ABAP Cloud, since which release, and whether it
  is mandatory there.
- Translate a classic piece of code (direct table read, function module call,
  `sy-datum`) into an ABAP Cloud equivalent.
- Position ABAP Cloud relative to the Clean Core levels A to D.

## 3. Prerequisites

- Modern ABAP syntax ([SAP-ABAP-SYNTAX-001](../02-Modern-ABAP/01-modern-abap-syntax.md)).
- Basic CDS view entity and RAP vocabulary (covered in the CDS and RAP folders).
- ADT for Eclipse installed (see [SAP-CLOUD-TOOLING-001](05-abap-cloud-tooling.md)).

## 4. Conceptual explanation

### 4.1 Terms that are often mixed up

| Term | What it means | Where it comes from |
| --- | --- | --- |
| ABAP Cloud | The development model: restricted language version + released APIs + ADT + RAP/CDS. | SAP programming model (SRC-CLOUD-003) |
| Classic ABAP | Everything else: unrestricted language, any SAP object, SAP GUI tools. | SRC-CLOUD-003 |
| ABAP for Cloud Development | The name of the restricted *language version* that ABAP Cloud uses. | ABAP Keyword Documentation |
| Standard ABAP | The unrestricted language version. | ABAP Keyword Documentation |
| ABAP for Key Users | Language version used by key user extensibility (for example custom logic in Fiori apps). | SRC-CLOUD-002 |
| Steampunk | Informal name of the SAP BTP ABAP environment. | SAP community usage |
| Embedded Steampunk | Informal name for ABAP Cloud inside an S/4HANA system (developer extensibility). | SAP community usage |
| Developer extensibility | SAP's name for ABAP Cloud development on-stack in S/4HANA. | Extensibility guide (SRC-CC-004) |
| Released API | A repository object with a release contract that allows its use in ABAP Cloud. | SRC-CLOUD-001 |

> **SAP official:** ABAP Cloud is "not simply a new name for Steampunk"; it
> started there and is now available in all S/4HANA editions (SRC-CLOUD-002).

### 4.2 The three restrictions in detail

**Restriction 1: the language version.** Every ABAP repository object carries
an *ABAP language version* attribute. The syntax check and the runtime enforce
it. In ABAP for Cloud Development:

- Executable programs (reports), dynpros, selection screens, classic lists
  (`WRITE`), and SAP GUI-related statements are not allowed.
- Obsolete statements are not allowed (`MOVE ... TO`, `DESCRIBE TABLE ...
  LINES`, `GET REFERENCE OF` is flagged; use `=`, `lines( )`, `REF #( )`).
- ABAP SQL client handling additions such as `USING CLIENT` are not allowed.
- System fields that depend on the application server's local time or
  environment, such as `sy-datum`, `sy-uzeit` and `sy-timlo`, should not be
  used; use `cl_abap_context_info` or `utclong_current( )` instead.
- Dynamic access to non-released objects compiles but fails at runtime.

These examples are taken from SAP's own demonstration code (SRC-CLOUD-003).
The authoritative list is in the ABAP Keyword Documentation under
*ABAP for Cloud Development*.

**Restriction 2: released APIs.** In ABAP for Cloud Development, the
compiler only lets you use SAP objects that are released for this language
version. Your own objects in your own software component are always visible to
each other. The details (C0 to C4, API state, successors) are in
[SAP-CLOUD-RELEASED-APIS-001](02-released-apis-and-release-contracts.md).

**Restriction 3: tools and models.** ADT is the supported IDE (ADT for
Eclipse, and since June 2026 a first version of ADT for VS Code, see
[SAP-CLOUD-TOOLING-001](05-abap-cloud-tooling.md)). SAP GUI transactions
such as SE80, SE24 or SE38 are not part of the model (SRC-CLOUD-003). RAP is
the transactional model, CDS the data model, Fiori elements or SAPUI5 the
UI, OData V4 or V2 the service protocol.

### 4.3 Where ABAP Cloud runs

| Product | ABAP Cloud available since | Mandatory? | Classic ABAP possible? | Upgrade rhythm |
| --- | --- | --- | --- | --- |
| SAP BTP ABAP environment | All releases | Yes | No | Quarterly |
| S/4HANA Cloud Public Edition | 2208 (new customers) | Yes | No (except key user tools) | Half-yearly |
| S/4HANA Cloud Private Edition | 2022 | No, recommended | Yes | Yearly / biennial |
| S/4HANA on-premise | 2022 | No, recommended | Yes | Customer-controlled |
| S/4HANA 2020 and 2021 | Not available (workaround: Standard ABAP + ATC cloud rules) | n/a | Yes | n/a |

Source: SRC-CLOUD-002. The FAQ states that ABAP Cloud content cannot be
downported below 2022, and that existing developer licences cover ABAP Cloud
in all S/4HANA editions at no additional cost.

> **Release note:** SAP has started to rename products. The Cloudification
> Repository now speaks of *SAP Cloud ERP* and *SAP Cloud ERP Private*
> (SRC-CLOUD-004), and SAP developer pages call the BTP service *SAP Business
> AI Platform, ABAP environment* (SRC-CLOUD-015). This knowledge base keeps the
> established names and lists the new ones as aliases. Check
> 36-Release-Compatibility for the current naming.

### 4.4 ABAP Cloud and the Clean Core levels

The Clean Core level concept (Levels A to D) replaced the earlier 3-tier
extensibility model in 2025 (SRC-CC-001; see SAP-CC-LEVELS-001 in
03-Clean-Core).

| Clean Core level | What the code uses | Relation to ABAP Cloud |
| --- | --- | --- |
| A | Released APIs and released extension points only | This is ABAP Cloud. Language version ABAP for Cloud Development guarantees it technically. |
| B | Classic APIs (SAP-classified, for example many BAPIs) | Not ABAP Cloud. Standard ABAP code, often a wrapper that a Level A consumer calls (SAP-CC-WRAPPER-001). |
| C | Internal objects that are not classified | Not ABAP Cloud. Needs the changelog for SAP objects to manage risk. |
| D | Modifications, implicit enhancements, no-API objects | Not ABAP Cloud; to be avoided. |

> **Expert judgment:** "ABAP Cloud" and "Level A" are the same target seen from
> two angles. ABAP Cloud is the *how* (language version, tools, models),
> Level A is the *governance result* (what the ATC "Usage of APIs" check
> reports). An on-premise team can produce Level A code without switching the
> language version, but only the language version makes the compiler enforce
> it.

### 4.5 Comparison with classic ABAP

| Aspect | Classic ABAP | ABAP Cloud |
| --- | --- | --- |
| Language version | Standard ABAP | ABAP for Cloud Development |
| Access to SAP objects | Any object, including tables and internal classes | Released APIs only |
| Data access | Direct `SELECT` on SAP tables (`EKKO`, `EKPO`, `MARA`) | `SELECT` on released CDS views (`I_PurchaseOrderAPI01`, `I_PurchaseOrderItemAPI01`, `I_Product`) |
| Write access to SAP data | BAPIs, function modules, direct updates (never recommended) | RAP business object interfaces via EML (for example `I_PurchaseOrderTP_2`) |
| Enhancements | User exits, classic BAdIs, implicit enhancements, modifications | Released BAdIs (for example `MM_PUR_S4_PO_MODIFY_ITEM`), C0 extension points |
| UI | Dynpro, ALV, Web Dynpro, Fiori | Fiori (RAP services) only |
| Programs | Reports, function groups, classes | Classes (with `if_oo_adt_classrun` for console runs), RAP, application jobs |
| Background processing | `SUBMIT`, `JOB_OPEN`/`JOB_CLOSE`, `CALL FUNCTION ... IN BACKGROUND TASK` | Application jobs (`CL_APJ_*`), background processing framework (`CL_BGMC_PROCESS_FACTORY`) |
| Logging | `BAL_*` function modules | `CL_BALI_LOG` and related classes |
| HTTP/remote | `CL_HTTP_CLIENT`, RFC destinations in SM59 | `CL_WEB_HTTP_CLIENT_MANAGER`, communication arrangements |
| Tools | SAP GUI and ADT | ADT only |
| Upgrade impact | Must be retested; SAP may change internal objects | SAP guarantees release contracts; impact limited to deprecations with successors |

All SAP object names in this table were found with state *released* (or, for
`ME_PROCESS_PO_CUST`, `EKKO`, `EKPO`, `MARA`, *notToBeReleased*) in
`objectReleaseInfo_PCELatest.json` on 2026-12-15 (SRC-CLOUD-004). Released
classes for logging, jobs, HTTP and background processing are listed in
SAP's released-classes cheat sheet (SRC-CLOUD-017).

## 5. Internal working and architecture

The ABAP Cloud rules are enforced by three mechanisms that work together.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  SWC[Software component<br/>language version attribute] --> PKG[Structure package / packages]
  PKG --> OBJ[Repository object<br/>ABAP language version]
  OBJ --> SC{Syntax check}
  API[(API state of SAP objects<br/>release contracts C0-C4)] --> SC
  SC -->|allowed| ACT[Activation]
  SC -->|not released / not allowed| ERR[Syntax error]
  ACT --> RT{Runtime checks}
  RT -->|dynamic access to non-released object| DUMP[Runtime error]
  ATC[ATC: Usage of APIs, Cloud readiness] -.governance.-> OBJ
```

1. **Language version on the object.** Set when the object is created. In
   ABAP Cloud-only products, every customer object gets ABAP for Cloud
   Development. In S/4HANA 2022+ on-premise and Private Edition the version
   can be controlled through the software component (see
   [SAP-CLOUD-ONPREM-001](03-developer-extensibility-on-premise-and-private-cloud.md)).
2. **API state of SAP objects.** SAP sets a release contract (C1 and so on)
   with a visibility for ABAP for Cloud Development. The syntax check reads
   this state; ADT shows it on the *API State* tab of the object's
   properties (SRC-CLOUD-003).
3. **Runtime checks.** Dynamic calls and dynamic `SELECT ... FROM (name)` are
   checked at runtime. The syntax check cannot see them, so you get a runtime
   error instead of a syntax error (SRC-CLOUD-003).
4. **ATC** adds governance on top: in classic systems the variant
   `ABAP_CLOUD_READINESS` reports what would fail under ABAP Cloud
   (SRC-CLOUD-003); the newer Clean Core checks and variant
   `ABAP_CLEAN_CORE_DEVELOPMENT` classify findings into Levels A to D
   (SRC-CC-002).

### 5.1 Building blocks of an ABAP Cloud application

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  UI[Fiori elements / SAPUI5] --> SB[Service binding OData V4]
  SB --> SD[Service definition]
  SD --> PROJ[CDS projection view + projection BDEF]
  PROJ --> BO[RAP BO: CDS view entities + BDEF + behavior pool]
  BO --> REL[Released SAP APIs<br/>I_* CDS views, RAP BO interfaces,<br/>released classes, BAdIs]
  BO --> TAB[Own database tables]
  BO --> LIB[Released libraries<br/>XCO, CL_BALI_*, CL_APJ_*]
```

- **CDS view entities** model data, including reads on released SAP views.
- **RAP** (behavior definition, behavior implementation, EML) handles
  transactional logic, locking, draft, validations, determinations and
  actions.
- **Released libraries** replace classic utilities: XCO (`XCO_CP` and the
  `XCO_CP_*` family) for strings, time, JSON, repository metadata; `CL_BALI_*`
  for application logs; `CL_APJ_*` for application jobs; `CL_SYSTEM_UUID` for
  UUIDs; `CL_NUMBERRANGE_RUNTIME` for number ranges (SRC-CLOUD-017,
  SRC-CLOUD-004).

## 6. Business use cases

- **Custom Fiori app over standard data.** A buyer worklist that shows open
  purchase order items with supplier and product attributes, built on
  `I_PurchaseOrderItemAPI01`, `I_Supplier` and `I_Product`.
- **Validation at save.** Reject a purchase order item for a blocked
  article-plant combination through a released purchasing BAdI.
- **Side-by-side application** in the BTP ABAP environment that keeps its own
  data and calls S/4HANA through released OData APIs.
- **Data extraction service** exposed from released CDS views (for example to
  a planning system), instead of custom function modules reading tables.

## 7. Technical use cases

- New custom code in an S/4HANA 2023 or 2025 on-premise system that must
  survive yearly upgrades with minimal retesting.
- Reusable libraries (logging, conversion helpers) that can move later to the
  BTP ABAP environment or Public Edition unchanged.
- Code that AI agents generate: ABAP Cloud's restricted surface makes
  generated code easier to verify with ATC (expert judgment).

## 8. Step-by-step implementation: your first ABAP Cloud class

1. In ADT, create an *ABAP Cloud Project* (BTP or Public Edition) or an *ABAP
   Project* (on-premise/Private Edition 2022+).
2. Create a package. On-premise, place it under a structure package whose
   software component has language version ABAP for Cloud Development, or set
   the language version on the package (see
   [SAP-CLOUD-ONPREM-001](03-developer-extensibility-on-premise-and-private-cloud.md)).
3. Create a class `ZCL_PO_OPEN_ITEMS` (example custom object). Check
   *Properties > General > ABAP Language Version*: it must read *ABAP for Cloud
   Development*.
4. Implement `if_oo_adt_classrun` so you can run it with F9.
5. Read from released CDS views only. Use *Ctrl+Shift+A* to open
   `I_PurchaseOrderItemAPI01` and check its *API State* tab.
6. Run ATC on the package with your team's Clean Core variant.

## 9. Code examples

### Example 1: classic versus ABAP Cloud data access

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (any edition) |
| Target release | Classic part: any S/4HANA release; cloud part: 2022 or higher |
| ABAP language version | Part A: Standard ABAP. Part B: ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | None besides the SAP objects named |
| Required released APIs | `I_PurchaseOrderItemAPI01`, `I_PurchaseOrderAPI01` (state *released* in SRC-CLOUD-004) |
| Clean Core | Part A: Level C/D (direct access to tables classified notToBeReleased). Part B: Level A |
| Known limitations | CDS field names written from documentation knowledge; confirm in ADT (F2 on the view). |
| Verification | Requires target-system verification |

```abap
" Part A - classic ABAP (Standard ABAP): direct table access
SELECT ekpo~ebeln, ekpo~ebelp, ekpo~matnr, ekpo~werks, ekpo~menge, ekpo~meins
  FROM ekko
  INNER JOIN ekpo ON ekpo~ebeln = ekko~ebeln
  WHERE ekko~bstyp = 'F'
    AND ekpo~loekz = @space
  INTO TABLE @DATA(classic_items)
  UP TO 100 ROWS.

" Part B - ABAP Cloud: released CDS views only
SELECT FROM i_purchaseorderitemapi01 AS item
  INNER JOIN i_purchaseorderapi01 AS hdr
    ON hdr~PurchaseOrder = item~PurchaseOrder
  FIELDS item~PurchaseOrder,
         item~PurchaseOrderItem,
         item~Material,
         item~Plant,
         item~OrderQuantity,
         item~PurchaseOrderQuantityUnit,
         hdr~Supplier
  WHERE item~PurchasingDocumentDeletionCode = @space
  ORDER BY item~PurchaseOrder, item~PurchaseOrderItem
  INTO TABLE @DATA(cloud_items)
  UP TO 100 ROWS.
```

### Example 2: a runnable ABAP Cloud class

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA 2022+ (any edition) or SAP BTP ABAP environment (without the purchasing view) |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object: class `ZCL_PO_OPEN_ITEMS` |
| Required released APIs | `IF_OO_ADT_CLASSRUN`, `CL_ABAP_CONTEXT_INFO`, `I_PurchaseOrderItemAPI01` (all *released* in SRC-CLOUD-004) |
| Clean Core | Level A: only released APIs, ABAP for Cloud Development |
| Known limitations | Authorization: released `I_*` views used in ABAP SQL may or may not carry access controls; check the view's DCL and add an explicit check where your design requires one. Field names require verification. |
| Verification | Requires target-system verification |

```abap
CLASS zcl_po_open_items DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    TYPES: BEGIN OF ty_item,
             purchase_order      TYPE i_purchaseorderitemapi01-PurchaseOrder,
             purchase_order_item TYPE i_purchaseorderitemapi01-PurchaseOrderItem,
             material            TYPE i_purchaseorderitemapi01-Material,
             plant               TYPE i_purchaseorderitemapi01-Plant,
           END OF ty_item,
           ty_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.

    METHODS get_open_items
      IMPORTING plant         TYPE i_purchaseorderitemapi01-Plant
      RETURNING VALUE(result) TYPE ty_items.
ENDCLASS.

CLASS zcl_po_open_items IMPLEMENTATION.

  METHOD get_open_items.
    SELECT FROM i_purchaseorderitemapi01
      FIELDS PurchaseOrder     AS purchase_order,
             PurchaseOrderItem AS purchase_order_item,
             Material          AS material,
             Plant             AS plant
      WHERE Plant = @plant
        AND PurchasingDocumentDeletionCode = @space
      INTO CORRESPONDING FIELDS OF TABLE @result
      UP TO 50 ROWS.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    " sy-datum is not used in ABAP Cloud; the context API is released
    DATA(today) = cl_abap_context_info=>get_system_date( ).
    out->write( |Open PO items on { today DATE = ISO }| ).

    DATA(items) = get_open_items( plant = '1010' ).   " example plant
    out->write( items ).
  ENDMETHOD.

ENDCLASS.
```

### Example 3: what the compiler rejects

| Attribute | Value |
| --- | --- |
| SAP product | Any ABAP Cloud product |
| Target release | S/4HANA 2022+ / BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All ABAP Cloud deployment models |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Illustrates statements that break Level A |
| Known limitations | Deliberately invalid code; it must not activate. |
| Verification | Illustrative or pseudocode (based on SAP's own example in SRC-CLOUD-003) |

```abap
" Each statement below is rejected or flagged in ABAP for Cloud Development
MOVE a TO b.                               " obsolete: use b = a.
DESCRIBE TABLE itab LINES DATA(n).         " invalid: use lines( itab )
WRITE 'hello'.                             " classic list statement
SELECT * FROM ekko INTO TABLE @DATA(t).    " EKKO is not released
DATA(d) = sy-datum.                        " use cl_abap_context_info / utclong_current( )
CALL FUNCTION 'BAPI_PO_CREATE1'.           " classic API, not released for ABAP Cloud
```

## 10. Explanation of the code

- Example 1 shows the dependency shift: the table join on `EKKO`/`EKPO`
  becomes a join of two released views. The Cloudification Repository lists
  `I_PURCHASEORDERAPI01` as the successor of `EKKO` and
  `I_PURCHASEORDERITEMAPI01` as the successor of `EKPO` (SRC-CLOUD-004). The
  view uses camel-case field names, so the target structure differs from the
  table's.
- Example 2 types its own structure with released view fields. Typing against
  a released API's components is safe because a C1 contract keeps released
  fields stable; SAP may add fields, which is why `INTO CORRESPONDING FIELDS`
  or explicit field lists are preferable to `SELECT *` into a fixed structure.
- `cl_abap_context_info=>get_system_date( )` is the released replacement for
  `sy-datum` in ABAP Cloud.
- Example 3: `BAPI_PO_CREATE1` is classified as a *classic API* in
  `objectClassifications_SAP.json` (SRC-CLOUD-004). Classic APIs are usable in
  Standard ABAP at Level B, not in ABAP Cloud; the ABAP Cloud way to create a
  purchase order is EML on the released RAP BO interface `I_PurchaseOrderTP_2`.

## 11. Diagrams

Decision flow for a new requirement:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  R[New requirement] --> K{Key user tools enough?}
  K -->|yes| KU[Key user extensibility]
  K -->|no| S{Needs SAP data/logic in-process?}
  S -->|no, loosely coupled| SBS[Side-by-side: BTP ABAP env or CAP]
  S -->|yes| A{Released API or extension point exists?}
  A -->|yes| DEV[ABAP Cloud on-stack - Level A]
  A -->|no| W{Classic API exists?}
  W -->|yes| WR[Wrapper in Standard ABAP - Level B,<br/>consumed from ABAP Cloud]
  W -->|no| INF[Request API via SAP Customer Influence;<br/>consider Level C with changelog]
```

## 12. Best practices

> **Recommended practice:** Start every new development in ABAP for Cloud
> Development, even in an on-premise system, and drop to Standard ABAP only for
> a documented reason (SRC-CLOUD-002, SRC-CC-001).

- Search for the successor of a table or function module before you write a
  wrapper; the Cloudification Repository lists successors for many objects.
- Keep wrappers small, separate and in Standard ABAP packages; let ABAP Cloud
  code call them through released (C1) wrapper interfaces.
- Do not type variables with SAP table types (`TYPE ekpo`); type them with
  released CDS view components or your own types.
- Use RAP for any write scenario; do not write to SAP tables.
- Run ATC with the Clean Core variant in every transport release.

## 13. Common mistakes

| Mistake | Why it hurts | Fix |
| --- | --- | --- |
| Treating ABAP Cloud as "just new syntax" | Inline declarations in Standard ABAP still read `EKPO` and stay Level C | Switch the language version; check API usage with ATC |
| Using `sy-datum` and `sy-uzeit` | Server-local time; flagged in ABAP Cloud | `cl_abap_context_info`, `utclong_current( )` |
| Dynamic `SELECT FROM (lv_table)` to "get around" the check | Compiles, fails at runtime | Use released views; validate names with `cl_abap_dyn_prg` |
| Expecting every BAPI to be usable | BAPIs are classic APIs at best | Use RAP BO interfaces or a Level B wrapper |
| Assuming released means "authorization-checked" | Many reads bypass DCL depending on view and usage | Check access controls and add `AUTHORITY-CHECK` against released objects where needed |

## 14. Anti-patterns

- **Wrapper explosion:** wrapping every needed SAP object instead of first
  looking for released successors.
- **Copying SAP code** into custom objects to avoid unreleased dependencies;
  the copy still depends on internal tables and no longer gets SAP fixes.
- **Big-bang conversion** of all classic code to ABAP Cloud. SAP's own
  guidance is to use ABAP Cloud for new work and convert existing code only
  where the benefit justifies it (SRC-CLOUD-005).

## 15. Performance considerations

- Released `I_*` views are often built on several layers of CDS views. Select
  only the fields you need and push filters into the `WHERE` clause.
- Prefer one set-based `SELECT` over loops with single reads; CDS view joins
  are executed in SAP HANA.
- Released views with `API01` in the name are designed for API use; analytic
  `C_*` views or deep hierarchies can be expensive. Check the execution plan
  (SQL trace or ADT SQL performance tools) for high-volume reads.

## 16. Security considerations

- ABAP Cloud restricts *which* objects you call, not *who* may call your
  code. You still need authorization design: RAP authorization control,
  CDS access controls (DCL) on your own views, and `AUTHORITY-CHECK` where
  required.
- Released CDS views used in ABAP SQL apply their access control only if one
  is defined and not disabled; verify each view in ADT.
- Outbound communication goes through communication arrangements, not freely
  defined destinations; this centralises credential handling.

## 17. Testing strategies

- ABAP Unit with the CDS test double framework and ABAP SQL test double
  framework isolates reads from released views; RAP BO test doubles isolate
  EML calls ([SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md)).
- Release contracts reduce upgrade regression scope, but the FAQ notes that
  on-premise and Private Edition still need regression tests after upgrades
  (SRC-CLOUD-002).

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Action |
| --- | --- | --- |
| Syntax error "... is not released" | SAP object not released for ABAP for Cloud Development | Look for successor in the API State tab or Cloudification Repository |
| Runtime error on dynamic access | Dynamic name points to a non-released object | Replace with static access or released object |
| Class cannot be switched to ABAP for Cloud Development | Package or software component enforces Standard, or object uses forbidden statements | Check package/SWC language version; fix statements first |
| ATC finding "Usage of APIs" in Standard ABAP code | Code uses classic or internal objects | Classify by level; decide wrapper or replacement |

## 19. Alternatives and trade-offs

| Option | Pros | Cons |
| --- | --- | --- |
| ABAP Cloud on-stack (Level A) | Upgrade-stable, local data access, RAP | Released API coverage may be incomplete for niche processes |
| Classic ABAP with classic APIs (Level B) | Covers more SAP functions | Upgrade risk moderate; not usable in Public Edition |
| Side-by-side on BTP ABAP environment | Decoupled lifecycle, scale separately | Remote calls, data replication, extra cost |
| CAP on BTP | Non-ABAP skills, Node.js/Java ecosystem | Different team skills; still needs released remote APIs |

## 20. Real-world enterprise scenarios

> **Expert judgment:** A typical S/4HANA 2023 on-premise retail customer has
> years of classic enhancements in purchasing (`ME_PROCESS_PO_CUST`
> implementations, user exits). A realistic path is: freeze new classic
> enhancements, build new validations in released BAdIs of enhancement spot
> `ES_MMPUR_PROCESS_PO_CLOUD` (released per SRC-CLOUD-004), migrate the old
> logic when it next needs a change, and track progress with the Clean Core
> ATC dashboard.

## 21. Hands-on exercises

1. In a trial system, open class `CL_ABAP_RANDOM_INT` and read its API State.
2. Create a class, set it to Standard ABAP, add the statements of Example 3,
   activate, then switch to ABAP for Cloud Development and record every error.
3. Run ATC variant `ABAP_CLOUD_READINESS` on a classic report of your choice
   (in a classic-enabled system) and categorise the findings.
4. Rewrite a classic `SELECT` on `MARA`/`MARC` using released successors.

## 22. Exercises with reference solutions

**Exercise A.** A colleague writes `DATA lv_date TYPE sy-datum. lv_date = sy-datum.` in an ABAP Cloud class. Fix it.

*Solution:* `DATA(today) = cl_abap_context_info=>get_system_date( ).` If a UTC
timestamp is needed, `DATA(now) = utclong_current( ).`

**Exercise B.** Which released views replace `MARA` and `MARC`?

*Solution:* The Cloudification Repository lists several successors per
table: for `MARA` among others `I_Product`, `I_ProductProcurement`,
`I_ProductSales`; for `MARC` among others `I_ProductPlantBasic`,
`I_ProductPlantProcurement`, `I_ProductSupplyPlanning` (SRC-CLOUD-004). Pick
the one that holds your fields.

**Exercise C.** Your on-premise system is S/4HANA 2021. Can you use ABAP for
Cloud Development for all objects?

*Solution:* No. ABAP Cloud as a complete model needs 2022. For 2020/2021 the
FAQ describes workarounds (Standard ABAP plus ATC cloud-readiness rules)
(SRC-CLOUD-002).

## 23. Interview questions and answers

1. **What is ABAP Cloud?** The development model that restricts ABAP to the
   language version ABAP for Cloud Development, released APIs only, ADT as
   tool and RAP/CDS as models, to make custom code upgrade-stable.
2. **Is ABAP Cloud a separate product or system?** No. It runs on the same ABAP
   platform; in S/4HANA it coexists with classic ABAP from 2022.
3. **What is the difference between ABAP Cloud and ABAP for Cloud
   Development?** The first is the model, the second the language version
   attribute that enforces part of it.
4. **Where is ABAP Cloud mandatory?** BTP ABAP environment and S/4HANA Cloud
   Public Edition.
5. **How does the compiler know whether an SAP object may be used?** From its
   API state: a release contract with visibility for ABAP for Cloud
   Development.
6. **Name three statements not allowed in ABAP Cloud.** `WRITE` (lists),
   `MOVE ... TO` (obsolete), `DESCRIBE TABLE ... LINES` (obsolete); also
   reports, dynpros and `USING CLIENT`.
7. **How do you create a purchase order in ABAP Cloud?** EML `MODIFY ENTITIES`
   on the released RAP BO interface `I_PurchaseOrderTP_2`, then let the RAP
   save sequence persist it; not `BAPI_PO_CREATE1`.
8. **What do you do when no released API exists?** Check successors and SAP
   roadmaps, request it via SAP Customer Influence, and if needed build a
   Level B wrapper around a classic API in Standard ABAP and release the
   wrapper for ABAP Cloud use (SRC-CLOUD-002, SRC-CC-001).
9. **How does ABAP Cloud relate to Clean Core Level A?** Level A means only
   released APIs and extension points; ABAP Cloud enforces exactly that.
10. **Is ABAP Cloud free on-premise?** The ABAP Cloud FAQ states that existing
    developer licences cover it in all S/4HANA editions (SRC-CLOUD-002).
11. **Why are reports not allowed?** They depend on SAP GUI and classic list
    processing; ABAP Cloud UIs are Fiori, and batch work uses application
    jobs.
12. **What replaces SM59 destinations?** Communication scenarios and
    communication arrangements, consumed through released HTTP client
    classes.

## 24. Mastery checklist

- [ ] I can explain ABAP Cloud in two sentences without using "Steampunk".
- [ ] I can find the language version of any object in ADT.
- [ ] I can find the successor of a classic table using two different tools.
- [ ] I can name the released replacements for logging, jobs, dates and UUIDs.
- [ ] I can explain why `BAPI_PO_CREATE1` is Level B and `I_PurchaseOrderTP_2` is Level A.
- [ ] I can state in which products and releases ABAP Cloud is mandatory.

## 25. Related topics

- [SAP-CLOUD-RELEASED-APIS-001](02-released-apis-and-release-contracts.md) Released APIs and release contracts
- [SAP-CLOUD-ONPREM-001](03-developer-extensibility-on-premise-and-private-cloud.md) Developer extensibility on-premise
- [SAP-CLOUD-BTP-ABAP-001](04-btp-abap-environment.md) BTP ABAP environment
- [SAP-CLOUD-TOOLING-001](05-abap-cloud-tooling.md) Tooling
- [SAP-ABAP-SYNTAX-001](../02-Modern-ABAP/01-modern-abap-syntax.md) Modern ABAP syntax
- [SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md)
- [SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)

## 26. Official documentation and references

- SRC-CLOUD-001 ABAP Keyword Documentation, release contracts
- SRC-CLOUD-002 ABAP Cloud FAQ
- SRC-CLOUD-003 SAP ABAP cheat sheet: ABAP for Cloud Development
- SRC-CLOUD-004 Cloudification Repository data files
- SRC-CLOUD-017 Released ABAP classes cheat sheet
- SRC-CC-001, SRC-CC-002 Clean Core extensibility and ATC governance

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for definitions, availability and object release states; Medium for CDS field names in examples.
- Verified against: SRC-CLOUD-001, SRC-CLOUD-002, SRC-CLOUD-003, SRC-CLOUD-004, SRC-CLOUD-017, SRC-CC-001, SRC-CC-002
- Not verified: exact field names of `I_PurchaseOrderItemAPI01` and `I_PurchaseOrderAPI01`; the complete list of forbidden statements (see ABAP Keyword Documentation); whether the product renames (SAP Cloud ERP, SAP Business AI Platform) are final in all SAP documentation.
