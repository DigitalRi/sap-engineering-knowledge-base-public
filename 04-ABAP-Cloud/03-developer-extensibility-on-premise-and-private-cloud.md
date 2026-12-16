---
id: SAP-CLOUD-ONPREM-001
title: Developer extensibility (ABAP Cloud) on S/4HANA on-premise and Private Edition
domain: CLOUD
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
related_topics:
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-CLOUD-TOOLING-001
  - SAP-ABAP-OO-001
  - SAP-ABAP-CLEAN-001
  - SAP-CC-LEVELS-001
  - SAP-CC-WRAPPER-001
  - SAP-BTP-EXTENSION-DECISION-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-ENH-CATALOGUE-001
  - SAP-SEC-AUTH-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "S/4HANA 2022"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 8
tags: [developer-extensibility, embedded-steampunk, software-component, language-version, package, transport, landscape, s4hana-2023, s4hana-2025, wrapper]
aliases: [Embedded Steampunk on-premise, on-stack developer extensibility, ABAP Cloud on-premise, software component language version]
sources: [SRC-CLOUD-002, SRC-CLOUD-004, SRC-CLOUD-005, SRC-CLOUD-010, SRC-CLOUD-013, SRC-CLOUD-014, SRC-CC-001, SRC-CC-002]
---

# Developer extensibility (ABAP Cloud) on S/4HANA on-premise and Private Edition

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced (system set-up and governance decisions) |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - most S/4HANA customers run on-premise or Private Edition (RISE) and must combine existing classic code with new ABAP Cloud code. |
| Future relevance | High - Clean Core governance and RISE contracts push teams toward this hybrid model. |
| Clean Core relevance | Context dependent: ABAP Cloud packages are Level A; classic packages in the same system are Level B to D. |
| Products and releases | S/4HANA 2022, 2023, 2025 on-premise and Cloud Private Edition; landscape section also covers Public Edition |
| Deployment models | On-premise, private cloud (public cloud for comparison) |

## 1. Executive summary

From S/4HANA 2022, on-premise and Private Edition systems support ABAP Cloud
next to classic ABAP in the same system (SRC-CLOUD-002). The language version
is an attribute of each repository object; in practice you control it at the
level of the **software component** and its **structure package**, so that
everything created below that package is ABAP for Cloud Development
(SRC-CLOUD-005).

A practical set-up for a 2023 or 2025 on-premise team therefore has:

- one or more software components with language version *ABAP for Cloud
  Development* for new Level A development;
- the existing `HOME`/`LOCAL`-type classic packages (Standard ABAP) for
  legacy code and for small, governed Level B wrappers;
- developer roles that restrict who may create Standard ABAP objects
  (authorization object `S_ABPLNGVS`, SRC-CLOUD-005);
- ATC with Clean Core checks in every transport release (SRC-CC-002);
- the normal DEV-QAS-PRD landscape and transport system (CTS).

The Public Edition has a different landscape model (2-system or 3-system
landscape with a development tenant). Knowing both helps when a customer runs
Public Edition for subsidiaries and on-premise for headquarters.

## 2. Learning objectives

- Explain how language versions are assigned through software components,
  structure packages, packages and objects.
- Set up an ABAP Cloud software component in a 2022+ on-premise system.
- Design a package hierarchy that separates Level A code, Level B wrappers and
  legacy code.
- Describe transport and landscape options on-premise and in Public Edition.
- Define rules for mixing classic and ABAP Cloud code in one system.

## 3. Prerequisites

- [SAP-CLOUD-MODEL-001](01-abap-cloud-development-model.md) and
  [SAP-CLOUD-RELEASED-APIS-001](02-released-apis-and-release-contracts.md).
- Experience with packages, transport requests and SE80/ADT.

## 4. Conceptual explanation

### 4.1 The language version hierarchy

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  SWC["Software component<br/>(e.g. ZCLOUD_PUR, language version: ABAP for Cloud Development)"]
  SP["Structure package ZPUR_CLOUD"]
  DP1["Development package ZPUR_CLOUD_PO_CHECK"]
  DP2["Development package ZPUR_CLOUD_WORKLIST"]
  O1["Objects: ABAP for Cloud Development (fixed)"]
  HOME["Software component HOME / existing Z packages<br/>(Standard ABAP)"]
  O2["Objects: Standard ABAP (default), can be switched per object"]
  SWC --> SP --> DP1 --> O1
  SP --> DP2 --> O1
  HOME --> O2
```

According to SAP's on-premise guidance (SRC-CLOUD-005):

- The language version is set per object, so Standard ABAP and ABAP for Cloud
  Development objects coexist in one system.
- A separate software component is needed to group cloud-ready development.
  It is created with report `RSMAINTAIN_SWCOMPONENTS` (on ABAP Platform 7.56
  and lower: `RSCTS_CVERS`), with language version *ABAP for Cloud*.
- A **structure package** assigned to that component makes all packages and
  objects below it default to ABAP for Cloud Development, with no option to
  switch.
- Objects outside it default to Standard ABAP and can be switched
  individually.
- Authorization object `S_ABPLNGVS` (field `ABP_LNG_VS`) in developer roles
  next to `S_DEVELOP` restricts which language versions a developer may use.

> **Release note:** ABAP Platform 7.56 corresponds to S/4HANA 2021 and 7.57 to
> 2022; the report name differs by release as stated above. Exact menu paths
> and screen fields must be checked in your release's set-up documentation
> ("developer extensibility" set-up in the S/4HANA product documentation).

### 4.2 Visibility rules between components

| Caller (language version) | Callee | Allowed? |
| --- | --- | --- |
| Standard ABAP | Any object (SAP or custom, any version) | Yes |
| ABAP for Cloud Development | SAP object released for cloud development | Yes |
| ABAP for Cloud Development | SAP object not released | No (syntax error) |
| ABAP for Cloud Development | Own object in the same software component | Yes |
| ABAP for Cloud Development | Own Standard ABAP wrapper (other component) | Only if the wrapper is released with C1 for cloud development |

> **Unverified:** whether an ABAP for Cloud Development object can use an
> unreleased custom object in *another* ABAP Cloud software component without
> a C1 release differs in descriptions; test it in your release before
> designing cross-component dependencies. Releasing shared reuse objects
> with C1 is safe in all cases.

### 4.3 Package design for a hybrid system

| Package (example custom objects) | Software component | Language version | Content | Clean Core level |
| --- | --- | --- | --- | --- |
| `ZPUR_CLOUD` (structure) | `ZCLOUD_PUR` | ABAP for Cloud Development | New RAP apps, BAdI implementations of released BAdIs, CDS views on released views | A |
| `ZPUR_WRAP` | `HOME` (or own Standard component) | Standard ABAP | Thin wrappers around classic APIs, released with C1 | B (or C if wrapping unclassified objects) |
| `ZPUR_LEGACY` | `HOME` | Standard ABAP | Existing classic code, maintained only | B to D |
| `ZREUSE_CLOUD` | `ZCLOUD_REUSE` | ABAP for Cloud Development | Logging, utilities, shared constants; released C1 if used across components | A |

> **Recommended practice:** Keep wrappers in their own package with their own
> owner and ATC exemption process. SAP's August 2025 extensibility guidance
> treats wrappers of classic APIs as Level B and expects them to be documented
> and governed (SRC-CC-001).

### 4.4 Landscapes and transport

**On-premise and Private Edition.** The usual three-system landscape
(development, quality, production) with the Change and Transport System
applies unchanged. ABAP Cloud objects are transported in normal workbench
requests. gCTS and abapGit are optional additions (see
[SAP-CLOUD-TOOLING-001](05-abap-cloud-tooling.md)).

**S/4HANA Cloud Public Edition** (for comparison, SRC-CLOUD-013,
SRC-CLOUD-014):

| Landscape | Systems | Where developer extensibility happens |
| --- | --- | --- |
| 2-system landscape | Quality, Production | Developer extensibility is not described for this landscape in the SAP Learning course; key user extensibility and configuration are done in Quality. |
| 3-system landscape (since 2208) | Development, Test, Production | In the **development tenant** of the development system (role `SAP_BR_DEVELOPER`, ADT). Key user extensibility and configuration happen in the **customizing tenant**. An optional parallel customizing tenant exists. |

Development objects in the development system are client-independent, so the
customizing tenant sees them, but there is no transport between the two
tenants; both feed the Test system and then Production (SRC-CLOUD-014).

> **Unverified:** Client numbers often quoted for the two tenants (080 and 100)
> could not be confirmed in the sources read; check the landscape
> documentation of your tenant.

### 4.5 Rules for mixing classic and ABAP Cloud code

1. **New code defaults to ABAP Cloud.** A Standard ABAP object needs a reason
   recorded in the design (missing API, classic UI requirement, performance
   exception).
2. **Classic code may call ABAP Cloud code freely**, for example a legacy
   report reusing a new released-API-based service class. This is a good way
   to migrate step by step.
3. **ABAP Cloud code never calls legacy code directly.** It goes through a
   released C1 wrapper interface.
4. **Wrappers are thin.** No business logic; one classic API per wrapper
   method; typed with released or own types; no `COMMIT WORK` inside.
5. **Transactional consistency.** When an ABAP Cloud RAP BO calls a wrapper
   during the save sequence, the wrapped classic API must be suitable for the
   RAP LUW. The classic API list marks candidates with the label
   `transactional-consistent` (SRC-CLOUD-004).
6. **No new modifications or implicit enhancements** (Level D). Existing ones
   are inventoried and reduced.
7. **ATC gates.** Run the Clean Core variant at transport release; on S/4HANA
   2025 FPS01 and higher the predefined variant `ABAP_CLEAN_CORE_DEVELOPMENT`
   exists, and for 2023 SAP describes an SAP Note path (SRC-CC-002).

## 5. Internal working and architecture

```mermaid
sequenceDiagram
  participant Dev as Developer (ADT)
  participant SYS as DEV system 2023/2025
  participant ATC as ATC (local or central on BTP)
  participant CTS as CTS
  Dev->>SYS: create object in ZPUR_CLOUD_* package
  SYS-->>Dev: language version = ABAP for Cloud Development (from SWC)
  Dev->>SYS: activate
  SYS-->>Dev: syntax check against API states
  Dev->>ATC: run Clean Core variant
  ATC-->>Dev: findings classified A-D
  Dev->>CTS: release transport (ATC gate)
  CTS->>CTS: import QAS, PRD
```

## 6. Business use cases

- A retail customer on S/4HANA 2023 wants a Fiori app for buyers to review
  open purchase order items for seasonal fashion articles. New app in
  `ZPUR_CLOUD`; data from released views; a classic size-grid helper that has
  no released equivalent is wrapped in `ZPUR_WRAP`.
- A supply chain team adds a validation that blocks purchase order items for
  discontinued variants, implemented in a released purchasing BAdI
  (`MM_PUR_S4_PO_CHECK_ALL_ITEMS` or a related BAdI of enhancement spot
  `ES_MMPUR_PROCESS_PO_CLOUD`; released per SRC-CLOUD-004).

## 7. Technical use cases

- Migrating a classic user-exit implementation to a released BAdI.
- Sharing a logging utility between classic and cloud code (cloud utility,
  classic callers).
- Running ATC centrally on BTP against on-premise systems.

## 8. Step-by-step implementation

1. **Check prerequisites.** Release 2022 or higher; ADT installed; SAP Notes
   required by the set-up guide of your release applied (search the product
   documentation for "developer extensibility" set-up; note numbers vary by
   release).
2. **Create the software component** with `RSMAINTAIN_SWCOMPONENTS`
   (2022+), name for example `ZCLOUD_PUR`, language version ABAP for Cloud
   (SRC-CLOUD-005).
3. **Create a structure package** `ZPUR_CLOUD` in ADT, assign the component
   and transport layer.
4. **Create development packages** below it.
5. **Adjust roles**: add `S_ABPLNGVS` with the permitted language versions.
   For most developers: ABAP for Cloud Development only; a small group may
   create Standard ABAP wrappers.
6. **Configure ATC**: Clean Core checks; transport release check active.
7. **Create the wrapper package** in Standard ABAP and an approval workflow
   for wrappers.
8. **Pilot** one small scenario end to end, then publish team guidelines.

## 9. Code examples

### Example 1: Level B wrapper with a released interface

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise / Private Edition |
| Target release | 2022 or higher |
| ABAP language version | Interface: Standard ABAP, released C1 for cloud development. Class: Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects: `ZIF_PUR_ARTICLE_SIZES`, `ZCL_PUR_ARTICLE_SIZES` |
| Required released APIs | None in the wrapper; it wraps a classic object of your choice |
| Clean Core | Level B if the wrapped object is a classic API; Level C if it is not classified |
| Known limitations | `ZFM_GET_VARIANT_SIZES` is a placeholder for a classic API; no SAP object of that name is implied. Choose a real classic API using `objectClassifications_SAP.json`. |
| Verification | Illustrative or pseudocode |

```abap
" Interface - release this object with contract C1, 'Use in Cloud Development'
INTERFACE zif_pur_article_sizes PUBLIC.
  TYPES: BEGIN OF ty_size,
           variant TYPE c LENGTH 40,
           size    TYPE c LENGTH 18,
         END OF ty_size,
         ty_sizes TYPE STANDARD TABLE OF ty_size WITH EMPTY KEY.

  METHODS get_sizes
    IMPORTING generic_article TYPE c   " typed with own or released types only
    RETURNING VALUE(result)   TYPE ty_sizes
    RAISING   zcx_pur_wrapper_error.
ENDINTERFACE.

" Implementation - Standard ABAP, package ZPUR_WRAP
CLASS zcl_pur_article_sizes DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    INTERFACES zif_pur_article_sizes.
    CLASS-METHODS create RETURNING VALUE(result) TYPE REF TO zif_pur_article_sizes.
ENDCLASS.

CLASS zcl_pur_article_sizes IMPLEMENTATION.
  METHOD create.
    result = NEW zcl_pur_article_sizes( ).
  ENDMETHOD.

  METHOD zif_pur_article_sizes~get_sizes.
    " Placeholder for a classic API call - no COMMIT WORK, no UI, no business logic
    CALL FUNCTION 'ZFM_GET_VARIANT_SIZES'   " example placeholder
      EXPORTING
        iv_generic_article = generic_article
      TABLES
        et_sizes           = result
      EXCEPTIONS
        not_found          = 1
        OTHERS             = 2.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_pur_wrapper_error( ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

The factory method `create` should also be reachable from ABAP Cloud; release
`ZCL_PUR_ARTICLE_SIZES` (only the factory and interface usage) with C1, or
provide a separate released factory class. Exception class
`ZCX_PUR_WRAPPER_ERROR` (example custom object) must be released too.

### Example 2: ABAP Cloud consumer

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise / Private Edition |
| Target release | 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects from Example 1, released C1 |
| Required released APIs | `CL_BALI_LOG`, `CL_BALI_FREE_TEXT_SETTER` (released per SRC-CLOUD-004) - shown as a comment only |
| Clean Core | Level A for this class; overall solution Level B because of the wrapper |
| Known limitations | Logging code omitted for brevity. |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_pur_size_check DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING sizes TYPE REF TO zif_pur_article_sizes OPTIONAL.
    METHODS has_size
      IMPORTING generic_article TYPE c
                size            TYPE c
      RETURNING VALUE(result)   TYPE abap_bool.
  PRIVATE SECTION.
    DATA sizes TYPE REF TO zif_pur_article_sizes.
ENDCLASS.

CLASS zcl_pur_size_check IMPLEMENTATION.
  METHOD constructor.
    " Constructor injection keeps the class testable without the wrapper
    me->sizes = COND #( WHEN sizes IS BOUND THEN sizes
                        ELSE zcl_pur_article_sizes=>create( ) ).
  ENDMETHOD.

  METHOD has_size.
    TRY.
        result = xsdbool( line_exists(
                   sizes->get_sizes( generic_article )[ size = size ] ) ).
      CATCH zcx_pur_wrapper_error.
        result = abap_false.   " log with CL_BALI_LOG in real code
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

- The interface is the contract that ABAP Cloud code sees. It contains only
  own types, so the classic world does not leak in.
- The implementation lives in Standard ABAP and is the only place that
  touches the classic object. When SAP releases a proper API, you replace the
  implementation without touching consumers.
- The consumer uses constructor injection, which also makes it unit-testable
  with a test double of the interface (see
  [SAP-ABAP-OO-001](../02-Modern-ABAP/03-object-oriented-abap.md)).

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph A["ABAP for Cloud Development (Level A)"]
    RAP[RAP BO / service class]
    CHK[zcl_pur_size_check]
  end
  subgraph B["Standard ABAP (Level B wrapper)"]
    IF[[zif_pur_article_sizes C1]]
    IMPL[zcl_pur_article_sizes]
  end
  subgraph SAP["SAP standard"]
    REL[(Released APIs)]
    CLA[(Classic API)]
  end
  RAP --> REL
  CHK --> IF
  IF -.implemented by.-> IMPL
  IMPL --> CLA
  LEG[Legacy report Standard ABAP] --> CHK
```

## 12. Best practices

- One structure package per software component; keep the number of ABAP
  Cloud components small (by domain, not by project).
- Name wrappers after the business capability, not after the BAPI.
- Keep a wrapper register (object, wrapped API, level, owner, review date).
- Run ATC centrally on BTP if you have several systems (SRC-CC-002).
- Use ADT for everything, including classic objects, so developers build one
  habit.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Creating ABAP Cloud packages under `HOME` and switching objects manually | Inconsistent versions, easy to bypass | Use a dedicated software component and structure package |
| Giving all developers Standard ABAP rights | New classic code keeps growing | Restrict with `S_ABPLNGVS` |
| Fat wrappers with business logic | Logic stuck in Level B | Keep logic in ABAP Cloud, wrap only the API call |
| `COMMIT WORK` inside wrappers | Breaks RAP LUW | Leave LUW control to caller |
| Forgetting to release the exception class of a wrapper | Syntax error in consumer | Release all types and exceptions in the signature |

## 14. Anti-patterns

- A single "ZCL_UTILITIES" wrapper with dozens of unrelated static methods.
- Converting working classic code to ABAP Cloud with no business reason; SAP
  advises assessing whether conversion is worth it (SRC-CLOUD-005).

## 15. Performance considerations

- Wrappers add a method call, not a network hop; the cost is negligible.
- Replacing table reads with released views can change execution plans;
  compare SQL traces for high-volume jobs before and after.

## 16. Security considerations

- `S_ABPLNGVS` is part of the security concept, not only of governance.
- Wrappers of classic APIs may bypass checks the API did internally only via
  SAP GUI flows; add `AUTHORITY-CHECK` in the wrapper where the API does not
  check.
- Treat C1 release of a wrapper as publishing an API inside your system:
  review who may call it.

## 17. Testing strategies

- Unit-test ABAP Cloud consumers with test doubles of wrapper interfaces.
- Integration-test wrappers in Standard ABAP with real data in QAS.
- After each S/4HANA upgrade, rerun wrapper tests first: Level B and C are
  where upgrade breaks happen.

## 18. Debugging and troubleshooting

| Problem | Cause | Resolution |
| --- | --- | --- |
| Package cannot be assigned to the new component | Transport layer or component settings | Recheck component creation and transport layer |
| ADT does not offer ABAP for Cloud Development | Release below 2022 or set-up incomplete | Check release and set-up notes |
| Consumer cannot see wrapper | Wrapper not released C1 | Release interface, class factory and exception |
| ATC shows Level C for the wrapper | Wrapped object not a classic API | Find a classic API, or document Level C with changelog monitoring |

## 19. Alternatives and trade-offs

| Option | When it fits |
| --- | --- |
| Hybrid system (this module) | Existing on-premise/Private Edition with significant classic code |
| Side-by-side BTP ABAP environment | Separate lifecycle or multi-system extension ([SAP-CLOUD-BTP-ABAP-001](04-btp-abap-environment.md)) |
| Staying classic with ATC Level B as target | Short remaining system lifetime; no budget for change |

## 20. Real-world enterprise scenarios

> **Expert judgment:** For a 2023 on-premise team with heavy Retail and
> Fashion Management code (generic and variant articles), a realistic first
> year is: set up one ABAP Cloud component for purchasing and one for reuse;
> build all new apps there; inventory the top 20 classic objects used by
> custom code (often `MARA`, `MARC`, `EKPO`, `WRF_*` article tables) and map
> them to successors; create wrappers only where no successor exists. Expect
> retail-specific objects to have fewer released successors than core
> purchasing objects; verify each in the Cloudification Repository.

## 21. Hands-on exercises

1. In an authorised S/4HANA on-premise or Private Edition sandbox matching
   the target release, create a software component with language version
   ABAP for Cloud and a structure package; create a class and confirm its
   language version. If you lack a matching system, treat this as a design
   exercise. The local trial image was retired (SRC-CLOUD-010); the BTP ABAP
   trial does not verify this on-stack setup.
2. Write a Standard ABAP wrapper around a classic API of your choice, release
   its interface with C1 and call it from an ABAP Cloud class.
3. Draft a one-page team rule set based on section 4.5.

## 22. Exercises with reference solutions

**Exercise 1 key points.** Use `RSMAINTAIN_SWCOMPONENTS` (2022 or higher),
create a structure package and assign the component. Objects under it show
*ABAP for Cloud Development* without an option to change (SRC-CLOUD-005).

**Exercise 2 key points.** Interface, factory, exception class all released
C1 with *Use in Cloud Development*; consumer compiles; ATC classifies the
wrapper implementation as Level B (classic API) or Level C.

**Exercise 3 sample rules.** New code ABAP Cloud by default; wrappers thin
and registered; no `COMMIT WORK` in wrappers; ATC gate at release; quarterly
review of the wrapper register against new SAP releases.

## 23. Interview questions and answers

1. **From which release can on-premise use ABAP Cloud?** 2022 (SRC-CLOUD-002).
2. **How do you make sure a package is always ABAP Cloud?** Put it under a
   structure package of a software component whose language version is ABAP
   for Cloud (SRC-CLOUD-005).
3. **Which report creates such a software component?**
   `RSMAINTAIN_SWCOMPONENTS`; on 7.56 and lower `RSCTS_CVERS` (SRC-CLOUD-005).
4. **How do you stop developers creating new classic objects?** Authorization
   object `S_ABPLNGVS` in developer roles.
5. **Can classic code call ABAP Cloud code?** Yes, Standard ABAP may use any
   object.
6. **Can ABAP Cloud code call classic code?** Only through objects released
   for cloud development, such as a C1-released wrapper.
7. **What is the difference between the 2-system and 3-system landscape in
   Public Edition?** 3SL adds a development system with a development tenant
   for ABAP developer extensibility (SRC-CLOUD-013).
8. **Why no `COMMIT WORK` in wrappers?** The caller, often a RAP BO, owns the
   LUW; a commit inside breaks transactional consistency.
9. **Which ATC variant exists for Clean Core development on 2025?**
   `ABAP_CLEAN_CORE_DEVELOPMENT` from 2025 FPS01 (SRC-CC-002).
10. **How would you migrate an `ME_PROCESS_PO_CUST` implementation?** Map each
    method's logic to BAdIs in `ES_MMPUR_PROCESS_PO_CLOUD`, implement them in
    an ABAP Cloud package, deactivate the classic implementation after tests.

## 24. Mastery checklist

- [ ] I can create an ABAP Cloud software component and structure package.
- [ ] I can draw the package design of a hybrid system.
- [ ] I can explain caller/callee visibility rules.
- [ ] I can write and release a thin wrapper correctly.
- [ ] I can describe both Public Edition landscapes.

## 25. Related topics

- [SAP-CLOUD-MODEL-001](01-abap-cloud-development-model.md)
- [SAP-CLOUD-RELEASED-APIS-001](02-released-apis-and-release-contracts.md)
- [SAP-CLOUD-BTP-ABAP-001](04-btp-abap-environment.md)
- [SAP-CLOUD-TOOLING-001](05-abap-cloud-tooling.md)
- [SAP-ABAP-OO-001](../02-Modern-ABAP/03-object-oriented-abap.md)
- [SAP-ABAP-CLEAN-001](../02-Modern-ABAP/05-clean-abap.md)
- [SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md)
- [SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)

## 26. Official documentation and references

- SRC-CLOUD-005 Developer extensibility in parallel to classic extensibility
- SRC-CLOUD-002 ABAP Cloud FAQ
- SRC-CLOUD-013, SRC-CLOUD-014 Public Edition landscapes
- SRC-CLOUD-004 Cloudification Repository (labels, BAdIs)
- SRC-CC-001, SRC-CC-002 Clean Core guide and ATC governance

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. Set-up steps come from an SAP Community post from 2023 (SRC-CLOUD-005) and should be checked against the set-up documentation of your release.
- Verified against: SRC-CLOUD-002, SRC-CLOUD-004, SRC-CLOUD-005, SRC-CLOUD-010, SRC-CLOUD-013, SRC-CLOUD-014, SRC-CC-002
- Not verified: cross-component visibility between two ABAP Cloud software components; Public Edition tenant client numbers; SAP Note numbers needed for set-up per release.
