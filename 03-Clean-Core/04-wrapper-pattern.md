---
id: SAP-CC-WRAPPER-001
title: Wrapper pattern for non-released SAP APIs
domain: CC
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-CC-LEVELS-001
  - SAP-CC-ATC-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CC-CHEATSHEET-001
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-ONPREM-001
  - SAP-INT-IDOC-RFC-001
  - SAP-RETAIL-ARTICLE-001
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-SWE-DESIGN-001
  - SAP-SWE-REFACTOR-001
  - SAP-MIG-REMEDIATION-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
  - SAP-EA-ADR-001
  - SAP-REPL-CATALOGUE-001
  - SAP-REPL-SUCCESSORS-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-EXTENSION-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
minimum_release: "S/4HANA 2022 (ABAP Cloud on-stack consumers of released wrappers)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 8
tags: [clean-core, wrapper, tier-2, classic-api, release-contract, c1, abap-cloud, governance, technical-debt]
aliases: [tier 2 wrapper, cloud API enablement, custom wrapper, API wrapper, BAPI wrapper]
sources: [SRC-CC-001, SRC-CC-002, SRC-CC-003, SRC-CC-004, SRC-CC-006, SRC-CC-013, SRC-CC-014, SRC-CC-024, SRC-CC-025, SRC-CC-026]
---

# Wrapper pattern for non-released SAP APIs

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - almost every private cloud and on-premise ABAP Cloud project needs a handful of wrappers |
| Future relevance | Medium-High - the need shrinks as SAP releases more APIs; governance and retirement skills stay relevant |
| Clean Core relevance | Lets ABAP Cloud (Level A) code use classic (B) or internal (C) SAP functionality in a controlled way |
| Products and releases | S/4HANA on-premise and Cloud Private Edition 2022 and higher |
| Deployment models | On-premise, private cloud. Not possible in public cloud or BTP ABAP environment (no classic ABAP there) |

## 1. Executive summary

A **wrapper** is a small custom object, written in classic ABAP (*Standard ABAP*), that calls an SAP object which is not released for ABAP Cloud, and that **you** release (contract C1, *Use System-Internally*, with the option *Use in Cloud Development*) so ABAP Cloud code can call it (SRC-CC-024). In the 3-tier model this was "tier 2". The clean core level concept keeps the pattern and drops the "layer" label (SRC-CC-001).

The single most important rule:

> **SAP official:** ABAP Cloud code that uses the released parts of a wrapper is Level A. The parts of the wrapper that call a non-released SAP API directly are Level B, if that API is a nominated classic API (SRC-CC-001, author reply). By the general rule, they are Level C if the API is internal, and Level D if it is "no API" or a table write.

Wrapping does not clean anything. It **concentrates** the dependency in one place, makes it countable, testable and replaceable, and lets everything around it be built at Level A.

## 2. Learning objectives

- Decide when a wrapper is the right tool and when it is not.
- Design a wrapper with interface, implementation and factory, as in SAP's tutorial.
- Release a wrapper correctly and explain what the release does and does not guarantee.
- Classify each part of a wrapper and its consumers into levels.
- Govern wrappers: packages, register, ATC treatment, exemptions.
- Retire a wrapper when SAP releases an API.

## 3. Prerequisites

- [Clean Core Levels A to D](01-clean-core-levels.md) (SAP-CC-LEVELS-001), sections on release contracts and language versions.
- ABAP OO (interfaces, factories), BAPI calling conventions.
- Basic RAP (save sequence) for the transactional section.

## 4. Conceptual explanation

### 4.1 Why wrappers exist

ABAP Cloud code may only use released objects; the compiler enforces it. When the released API set does not cover a need, the developer has three choices: build classic code instead (Level B or C for the whole extension), wait for SAP, or wrap the missing piece and build the rest in ABAP Cloud. The wrapper keeps the non-released dependency in **one small classic object** and lets the bulk of the extension stay Level A.

> **SAP official:** SAP objects which are not released can be wrapped into a custom object that can then be released for cloud development; non-public SAP CDS views need to be wrapped and released by the customer to be used in ABAP Cloud (SRC-CC-014).

### 4.2 Where wrappers live

> **SAP official:** ABAP Cloud objects go in packages of a software component with language version *ABAP for Cloud Development*; classic developments **including custom wrappers** go in `HOME` or an existing software component with *Standard ABAP*. Keep wrappers in separate packages and govern their creation (SRC-CC-001, author replies).

Recommended package layout (example names):

| Package | Software component | Language version | Content |
| --- | --- | --- | --- |
| `Z_PUR_EXT` | ABAP Cloud component (for example `ZCLOUD`) | ABAP for Cloud Development | RAP BOs, CDS, logic (Level A) |
| `Z_WRAP_PURCHASING` | `HOME` | Standard ABAP | Wrappers for purchasing (B or C) |
| `Z_WRAP_RETAIL` | `HOME` | Standard ABAP | Wrappers for article master and retail functions |

### 4.3 Kinds of wrappers

| Kind | Wraps | Released as | Typical use |
| --- | --- | --- | --- |
| Class wrapper (interface + factory) | Function module, BAPI, classic class | Interface and factory with C1 for cloud development | Calling a BAPI from ABAP Cloud |
| CDS wrapper view | Internal CDS view or table | View with C1 for cloud development | Reading data missing from released views |
| RFC proxy wrapper | RFC-enabled function module | Generated interface and factory with C1 | Generated with SAP's sample generator (SRC-CC-026) |
| RAP wrapper | BAPI or classic logic behind a custom RAP BO | Custom BO used by ABAP Cloud | When the consumer needs transactional RAP semantics |

> **Release note:** SAP published an RFC proxy generator sample (`tier2-rfc-proxy`) for S/4HANA 2022 on-premise. The repository is archived and read-only; its README mentioned a planned ADT-based generator for a later release (SRC-CC-026). Check ADT in your release for a built-in wrapper generation wizard before using the sample. (Availability: **requires verification**.)

### 4.4 How a wrapper is released

Following SAP's purchase requisition tutorial (SRC-CC-024):

- The **interface** and the **factory class** get release contract **C1 (Use System-Internally)**, release state *Released*, with **Use in Cloud Development** checked.
- The **implementing class** that calls the BAPI is **not released**. Consumers only see the interface.
- Because `BAPI_PR_CREATE` is classified as a classic API, the tutorial needs no ATC exemption for the wrapper (SRC-CC-024). A wrapper over an internal object would need one.

> **Technical restriction:** Releasing an object is your promise to your own consumers, not SAP's promise to you. The C1 contract on a custom wrapper means the ABAP Cloud compiler accepts calls to it and ATC checks your own changes to its signature for compatibility; it says nothing about the stability of the SAP object inside.

### 4.5 Classifying a wrapper and its consumers

| Part | Calls | Level |
| --- | --- | --- |
| ABAP Cloud consumer | Only released objects, including your released wrapper interface | A |
| Wrapper implementation | Classic API (for example a nominated BAPI) | B |
| Wrapper implementation | Internal SAP function module, class or CDS view | C |
| Wrapper implementation | SAP table read | C |
| Wrapper implementation | SAP table write, "no API" object | D (do not build) |

How ATC sees it: the ABAP Cloud consumer passes the cloud checks. The wrapper is in Standard ABAP and is evaluated by *Usage of APIs* like any classic code (SRC-CC-002). The RISE dashboard's Clean Core Share therefore shows the consumer as A and the wrapper as B or C (SRC-CC-007 describes the per-object distribution; the per-part outcome is **expert judgment** consistent with SAP's statement above).

### 4.6 What wrappers must not do

- **Write SAP tables.** Use a BAPI, a RAP BO interface or another API that runs SAP's business logic.
- **Expose more than the consumer needs.** A wrapper that re-exports an entire BAPI signature makes replacement harder.
- **Hide business logic.** Logic belongs in the ABAP Cloud consumer, where it is Level A and testable; the wrapper translates and delegates only.
- **Commit on its own inside RAP.** See 4.7.

### 4.7 Transactional behaviour

> **SAP official:** Classic APIs classified as transactional-consistent can be used in the context of RAP-based applications (SRC-CC-002).

Rules of thumb (**recommended practice**, based on the RAP transactional model; see 06-RAP):

- If the wrapper is called from a RAP BO, call the wrapped API in the phase where the RAP model allows it (typically the late save phase for writes), and do not call `COMMIT WORK` or `BAPI_TRANSACTION_COMMIT` from the wrapper. The RAP framework ends the LUW.
- Prefer classic APIs flagged transactional-consistent. For others, check what the API does (update tasks, implicit commits, dialogs) before wrapping it for RAP.
- Use a test or simulation mode where the API offers one. `BAPI_PR_CREATE` has a `TESTRUN` parameter for validation mode (SRC-CC-024).

### 4.8 Governance and retirement

A wrapper is a deliberate, temporary dependency. Govern it like debt:

| Governance element | Content |
| --- | --- |
| Wrapper register | Wrapper name, wrapped SAP object, classification (classic or internal), level, consumers, owner, retirement trigger, influence request |
| Creation approval | Tech lead confirms no released API (INV-3) and records the search |
| ATC | Wrapper packages in the global clean core variant; exemptions for internal-object usage (C) |
| Changelog | Wrapper packages included in every changelog run before upgrades (SRC-CC-006) |
| Review | At every upgrade and every SAP API release wave: is there now a released successor? |
| KPI | Wrapper count and wrapper Level C count, trending down (see SAP-CC-ATC-001) |

**Retirement** follows SAP's own example: when SAP releases an API, replace the wrapper call in the consumer with the released API and delete the wrapper. In the purchase requisition tutorial the wrapper is replaced by the released RAP BO interface `I_PurchaseRequisitionTp` via EML, with late numbering and the released API's authorization objects maintained through SU22, SU24 and PFCG (SRC-CC-025).

> **SAP official:** "When SAP provides a released API, then it is recommended to use that one." (SRC-CC-025)

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
classDiagram
    class ZIF_PR_CREATE_WRAP {
      <<interface, released C1 cloud>>
      +create(header, items, testrun) result
    }
    class ZCL_PR_CREATE_WRAP_FACTORY {
      <<released C1 cloud>>
      +create_instance() ZIF_PR_CREATE_WRAP
    }
    class ZCL_PR_CREATE_WRAP {
      <<not released, Standard ABAP>>
      +create(header, items, testrun) result
    }
    class BAPI_PR_CREATE {
      <<SAP classic API>>
    }
    class ZBP_REPLENISHMENT {
      <<ABAP Cloud consumer, Level A>>
    }
    ZIF_PR_CREATE_WRAP <|.. ZCL_PR_CREATE_WRAP
    ZCL_PR_CREATE_WRAP_FACTORY ..> ZCL_PR_CREATE_WRAP : creates
    ZCL_PR_CREATE_WRAP ..> BAPI_PR_CREATE : calls
    ZBP_REPLENISHMENT ..> ZCL_PR_CREATE_WRAP_FACTORY : uses
    ZBP_REPLENISHMENT ..> ZIF_PR_CREATE_WRAP : uses
```

Why interface plus factory: the consumer depends only on the released interface, so the implementation can change (for example to call a released API later) without touching consumers, and unit tests can inject a test double.

## 6. Business use cases

- Retail replenishment app in ABAP Cloud must create purchase requisitions for articles and sites before a released RAP BO interface is available in the customer's release.
- A purchasing cockpit in ABAP Cloud needs vendor evaluation data that no released view exposes.
- A fashion season-close process needs a classic function for article status changes.

## 7. Technical use cases

- Expose one BAPI to ABAP Cloud.
- Expose one or two fields missing from a released view (see the narrow wrapper view in SAP-CC-DECISIONS-001, section 7).
- Provide a stable seam for unit testing classic dependencies.

## 8. Step-by-step implementation

1. **Confirm the gap.** Search for released APIs (ADT, Business Accelerator Hub). Record the search.
2. **Classify the target.** Look it up in the Cloudification Repository viewer: classic API, internal, or "no API" (SRC-CC-003). If "no API", stop and use the successor.
3. **Register the wrapper** with owner and retirement trigger.
4. **Create the package** in `HOME` (Standard ABAP) for wrappers.
5. **Design the interface** with only the fields the consumer needs. Prefer released types; where you must, define structures in the interface.
6. **Implement the class**: map input, call the SAP API, map messages into your own exception or message table.
7. **Create the factory** returning the interface.
8. **Release** the interface and factory with C1 and *Use in Cloud Development*; do not release the implementing class (SRC-CC-024).
9. **ATC**: run the clean core variant; request an exemption if the target is internal.
10. **Authorizations**: the consumer runs with the user's authorizations; check what authorization objects the wrapped API checks and document them (the tutorial defers authorization defaults to a later step, SRC-CC-024).
11. **Test** with ABAP Unit (test double through the interface) and an integration test in a test client.
12. **Document** in the register and link the exemption.

## 9. Code examples

All objects below are **example custom objects**. The BAPI parameter names are written from SAP's documented BAPI conventions and must be checked in SE37 in your system.

### 9.1 Released wrapper interface

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | 2022 or higher |
| ABAP language version | Standard ABAP (released with C1, Use in Cloud Development) |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects: `ZIF_PR_CREATE_WRAP`, `ZCX_PR_CREATE_WRAP` |
| Required released APIs | None in the interface itself |
| Clean Core | Interface carries no SAP dependency beyond DDIC types; treated as Level B (DDIC types not checked, SRC-CC-002) |
| Known limitations | DDIC types `bapimereqheader`, `bapimereqitemimp`, `banfn` follow SAP's tutorial; confirm they are usable from your ABAP Cloud consumer after release |
| Verification | Requires target-system verification |

```abap
INTERFACE zif_pr_create_wrap PUBLIC.
  TYPES:
    ty_header  TYPE bapimereqheader,
    ty_items   TYPE STANDARD TABLE OF bapimereqitemimp WITH EMPTY KEY,
    ty_number  TYPE banfn,
    BEGIN OF ty_message,
      type    TYPE c LENGTH 1,
      text    TYPE c LENGTH 220,
    END OF ty_message,
    ty_messages TYPE STANDARD TABLE OF ty_message WITH EMPTY KEY.

  "! Creates a purchase requisition through the classic BAPI.
  "! @parameter iv_test_run | Validation only, nothing is saved
  METHODS create
    IMPORTING is_header         TYPE ty_header
              it_items          TYPE ty_items
              iv_test_run       TYPE abap_boolean DEFAULT abap_true
    EXPORTING ev_number         TYPE ty_number
              et_messages       TYPE ty_messages
    RAISING   zcx_pr_create_wrap.
ENDINTERFACE.
```

### 9.2 Wrapper implementation (not released)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | 2022 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects: `ZCL_PR_CREATE_WRAP`, `ZIF_PR_CREATE_WRAP`, `ZCX_PR_CREATE_WRAP` |
| Required released APIs | None; calls `BAPI_PR_CREATE` (classified classic API according to SRC-CC-024; confirm in the Cloudification Repository viewer) |
| Clean Core | Level B (calls a classic API, no table access) |
| Known limitations | No COMMIT: the caller's LUW owner commits (RAP framework or a classic caller with `BAPI_TRANSACTION_COMMIT`). Parameter names (`prheader`, `prheaderx`, `testrun`, `number`, `return`, `pritem`, `pritemx`) must be verified in SE37. The X-structure handling is simplified. |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_pr_create_wrap DEFINITION PUBLIC FINAL CREATE PRIVATE
  GLOBAL FRIENDS zcl_pr_create_wrap_factory.
  PUBLIC SECTION.
    INTERFACES zif_pr_create_wrap.
ENDCLASS.

CLASS zcl_pr_create_wrap IMPLEMENTATION.
  METHOD zif_pr_create_wrap~create.
    DATA lt_return TYPE STANDARD TABLE OF bapiret2.
    DATA lt_items  TYPE STANDARD TABLE OF bapimereqitemimp.
    DATA lt_itemsx TYPE STANDARD TABLE OF bapimereqitemx.
    DATA ls_headx  TYPE bapimereqheaderx.

    lt_items = it_items.
    " Simplified: mark all supplied item fields as changed.
    " Real code must fill the X structures field by field.
    LOOP AT lt_items INTO DATA(ls_item).
      APPEND VALUE #( preq_item = ls_item-preq_item
                      material  = abap_true
                      plant     = abap_true
                      quantity  = abap_true ) TO lt_itemsx.
    ENDLOOP.
    ls_headx-pr_type = abap_true.

    CALL FUNCTION 'BAPI_PR_CREATE'
      EXPORTING
        prheader  = is_header
        prheaderx = ls_headx
        testrun   = iv_test_run
      IMPORTING
        number    = ev_number
      TABLES
        return    = lt_return
        pritem    = lt_items
        pritemx   = lt_itemsx.

    et_messages = VALUE #( FOR r IN lt_return ( type = r-type text = r-message ) ).

    IF line_exists( lt_return[ type = 'E' ] ) OR line_exists( lt_return[ type = 'A' ] ).
      RAISE EXCEPTION NEW zcx_pr_create_wrap( messages = et_messages ).
    ENDIF.
    " No COMMIT here on purpose: the LUW owner commits.
  ENDMETHOD.
ENDCLASS.
```

### 9.3 Released factory

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | 2022 or higher |
| ABAP language version | Standard ABAP (released with C1, Use in Cloud Development) |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects: `ZCL_PR_CREATE_WRAP_FACTORY`, `ZIF_PR_CREATE_WRAP`, `ZCL_PR_CREATE_WRAP` |
| Required released APIs | None |
| Clean Core | Level B (no SAP dependency beyond the wrapper) |
| Known limitations | Test injection via a static setter is one option; a test seam via `TEST-INJECTION` is another |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_pr_create_wrap_factory DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    CLASS-METHODS create_instance
      RETURNING VALUE(ro_wrap) TYPE REF TO zif_pr_create_wrap.
    "! For unit tests of consumers only
    CLASS-METHODS inject
      IMPORTING io_double TYPE REF TO zif_pr_create_wrap.
  PRIVATE SECTION.
    CLASS-DATA go_double TYPE REF TO zif_pr_create_wrap.
ENDCLASS.

CLASS zcl_pr_create_wrap_factory IMPLEMENTATION.
  METHOD create_instance.
    ro_wrap = COND #( WHEN go_double IS BOUND THEN go_double
                      ELSE NEW zcl_pr_create_wrap( ) ).
  ENDMETHOD.
  METHOD inject.
    go_double = io_double.
  ENDMETHOD.
ENDCLASS.
```

### 9.4 ABAP Cloud consumer (Level A)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects: `ZCL_REPLENISH_PROPOSAL` and the released wrapper objects above |
| Required released APIs | `ZIF_PR_CREATE_WRAP`, `ZCL_PR_CREATE_WRAP_FACTORY` (your own C1 releases) |
| Clean Core | Level A: uses only released objects |
| Known limitations | Shown as a plain class for clarity; in a RAP BO the call belongs in the save sequence and the framework commits; field names of the header and item structures must be verified |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_replenish_proposal DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS validate_proposal
      IMPORTING iv_article        TYPE c
                iv_site           TYPE c
                iv_quantity       TYPE p
      RETURNING VALUE(rv_ok)      TYPE abap_boolean.
ENDCLASS.

CLASS zcl_replenish_proposal IMPLEMENTATION.
  METHOD validate_proposal.
    DATA(lo_wrap) = zcl_pr_create_wrap_factory=>create_instance( ).

    DATA(ls_header) = VALUE zif_pr_create_wrap=>ty_header( pr_type = 'NB' ).
    DATA(lt_items) = VALUE zif_pr_create_wrap=>ty_items(
      ( preq_item = '00010' material = iv_article plant = iv_site quantity = iv_quantity ) ).

    TRY.
        lo_wrap->create( EXPORTING is_header   = ls_header
                                   it_items    = lt_items
                                   iv_test_run = abap_true   " validation only
                         IMPORTING et_messages = DATA(lt_messages) ).
        rv_ok = abap_true.
      CATCH zcx_pr_create_wrap.
        rv_ok = abap_false.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
```

### 9.5 Unit test of the consumer with a test double

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | 2022 or higher |
| ABAP language version | ABAP for Cloud Development (test class of the consumer) |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects above |
| Required released APIs | Your released wrapper interface and factory |
| Clean Core | Level A |
| Known limitations | The double ignores input; extend for real assertions |
| Verification | Illustrative or pseudocode |

```abap
CLASS ltd_wrap DEFINITION FOR TESTING.
  PUBLIC SECTION.
    INTERFACES zif_pr_create_wrap.
    DATA fail TYPE abap_boolean.
ENDCLASS.

CLASS ltd_wrap IMPLEMENTATION.
  METHOD zif_pr_create_wrap~create.
    IF fail = abap_true.
      RAISE EXCEPTION NEW zcx_pr_create_wrap( ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_replenish DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS rejects_on_bapi_error FOR TESTING.
ENDCLASS.

CLASS ltc_replenish IMPLEMENTATION.
  METHOD rejects_on_bapi_error.
    DATA(lo_double) = NEW ltd_wrap( ).
    lo_double->fail = abap_true.
    zcl_pr_create_wrap_factory=>inject( lo_double ).

    DATA(lv_ok) = NEW zcl_replenish_proposal( )->validate_proposal(
      iv_article = 'ART-0001' iv_site = 'S001' iv_quantity = 10 ).

    cl_abap_unit_assert=>assert_false( lv_ok ).
  ENDMETHOD.
ENDCLASS.
```

> **Unverified:** Whether the `inject` method should be part of the released factory, or kept out of the released surface with `TEST-INJECTION` or a friend relationship, depends on your team's testing conventions. Releasing a test-only method makes it callable by every ABAP Cloud consumer.

## 10. Explanation of the code

- **9.1** The interface is the only thing ABAP Cloud consumers see. It defines a narrow message type instead of exposing `BAPIRET2`, so the consumer does not depend on BAPI conventions.
- **9.2** The implementation maps inputs, calls the BAPI, maps messages and raises an exception on error. It does **not** commit: committing inside a wrapper breaks RAP and makes the wrapper unusable in a larger LUW. The X-structure handling is deliberately simplified and must be completed for real use.
- **9.3** The factory hides the implementation class (`CREATE PRIVATE` with `GLOBAL FRIENDS`) and allows test doubles.
- **9.4** The consumer uses `iv_test_run = abap_true` to validate only. Creating the document for real must happen where the LUW is owned: in the RAP save sequence (late save) or in a classic program that calls `BAPI_TRANSACTION_COMMIT`.
- **9.5** The consumer is tested without the BAPI, which keeps unit tests fast and independent of customizing.
- **Replacement path:** when the released RAP BO interface `I_PurchaseRequisitionTp` is available and fits (SRC-CC-025), only `ZCL_PR_CREATE_WRAP` changes (to use EML) or the consumer switches to EML directly; the interface protects the consumer during the switch.

## 11. Diagrams

Wrapper lifecycle:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
stateDiagram-v2
    [*] --> Requested: gap found
    Requested --> Rejected: released API exists
    Requested --> Approved: register + owner + trigger
    Approved --> Active: released C1 (cloud)
    Active --> Active: upgrade review, changelog check
    Active --> Replacing: SAP releases API
    Replacing --> Retired: consumers moved, wrapper deleted
    Retired --> [*]
```

## 12. Best practices

1. One wrapper per capability, not per SAP module.
2. Narrow interface: only fields the consumer needs; own message type.
3. No business logic in the wrapper.
4. No commit in the wrapper.
5. Separate wrapper packages in `HOME`; consistent naming such as `Z_WRAP_<area>` (SRC-CC-001 recommends separate packages).
6. Register every wrapper with a retirement trigger and influence request.
7. Unit-test consumers through the interface; integration-test the wrapper in a test client.
8. Check authorizations: the wrapped API's authority checks still run; document them for role design.

## 13. Common mistakes

| Mistake | Consequence | Correction |
| --- | --- | --- |
| Releasing the implementing class | Consumers bind to the implementation | Release interface and factory only (SRC-CC-024) |
| Wrapping a table write | Level D behind a Level A facade | Use a BAPI or RAP BO interface |
| Wrapping an object classified "no API" | Error in ATC, no future | Use the successor |
| Copying the full BAPI signature | Hard to replace later | Expose only needed fields |
| Reporting consumer level as the wrapper's level | Misleading dashboards | Report both; the wrapper keeps B or C |
| Not re-checking wrappers after upgrade | Missed successors, missed breakages | Changelog run plus register review |

## 14. Anti-patterns

- **The universal wrapper:** a generic class that takes a function module name and calls it dynamically. It defeats the release mechanism and ATC.
- **Wrapper as integration layer:** wrappers that call remote systems, map IDocs and hold logic. Split integration from API enablement.
- **Permanent "temporary" wrappers:** no trigger, no owner, no review.

## 15. Performance considerations

- Wrappers add a method call and mapping: negligible compared to the BAPI.
- Avoid calling a wrapper per row in a loop if the wrapped API supports mass input; expose a set-based method.
- For wrapper CDS views, filter early and expose only the needed columns, so consumers' queries stay efficient.

## 16. Security considerations

- Authority checks in the wrapped API still run with the user's authorizations. Document them for role design.
- Wrapper CDS views over tables need their own access control, because tables have none.
- Do not add a "skip authority check" flag to a wrapper interface.
- SAP's replacement tutorial shows that switching to a released API changes the relevant authorization objects, which must be maintained via SU22, SU24 and PFCG (SRC-CC-025).

## 17. Testing strategies

- **Unit:** consumers with test doubles via the interface (9.5).
- **Integration:** wrapper against the real API in a test client, using test or simulation modes where offered (`TESTRUN` for `BAPI_PR_CREATE`, SRC-CC-024).
- **Upgrade:** include wrapper packages in the changelog ATC run (SRC-CC-006) and run integration tests after every upgrade.

## 18. Debugging and troubleshooting

| Symptom | Likely cause |
| --- | --- |
| ABAP Cloud consumer: "object is not released" | Interface or factory not released with C1 and *Use in Cloud Development* |
| Consumer cannot use a type from the interface | Type refers to an object not usable in ABAP Cloud; define a local structure in the interface |
| Runtime error about commit in RAP | Wrapper or wrapped API commits; move the call or use a transactional-consistent API |
| ATC warning on the wrapper | Wrapped object is internal (Level C); request exemption, register |

## 19. Alternatives and trade-offs

| Option | Level | Effort | When better than a wrapper |
| --- | --- | --- | --- |
| Released API | A | Lowest | Always, when it exists |
| Classic ABAP extension without ABAP Cloud | B or C for everything | Low | Small, UI-heavy SAP GUI extensions where ABAP Cloud brings little |
| Side-by-side with released remote APIs | A | Medium | Logic can live outside S/4HANA |
| Wait for SAP | n/a | None | Non-urgent requirement and API announced |
| Wrapper | B/C wrapper, A consumer | Medium | Gap is small, consumer should be future-proof |

## 20. Real-world enterprise scenarios

1. **Retail replenishment (illustrative).** An ABAP Cloud app proposes requisitions per article and site. In release 2022 a wrapper over `BAPI_PR_CREATE` is used (Level B). After upgrade, the team checks whether `I_PurchaseRequisitionTp` covers their fields (SRC-CC-025) and retires the wrapper.
2. **Vendor rating view (illustrative).** A wrapper CDS view exposes two vendor evaluation fields missing from released views (Level C), with access control, exemption and influence request.
3. **Fashion article status (illustrative).** A classic function module that changes article status is internal; rather than wrapping a write, the team uses a classic API for the article master if one is nominated, and otherwise keeps the process in classic ABAP with an exception record.

## 21. Hands-on exercises

1. In a 2022+ trial system, build the interface, implementation and factory for any classic BAPI and release interface and factory.
2. Write the consumer in an ABAP Cloud package and confirm the compiler accepts it only after the release.
3. Write the wrapper register entry.
4. Plan the replacement of your wrapper with a released API (name the candidate API, or state none exists).

## 22. Exercises with reference solutions

**Exercise 1.** A colleague wraps `UPDATE` on an SAP table in a released method "to make it ABAP Cloud". Level?

*Solution:* Consumer Level A, wrapper Level D. The design is not acceptable; use a BAPI or RAP BO interface.

**Exercise 2.** Which objects of a wrapper get released?

*Solution:* The interface and the factory, with C1 and *Use in Cloud Development*; not the implementing class (SRC-CC-024).

**Exercise 3.** SAP releases a RAP BO interface for your wrapped process. What do you do?

*Solution:* Compare coverage, switch consumers to EML on the released interface (or change the wrapper implementation first, then remove the wrapper), maintain authorizations for the released API, delete the wrapper, update the register (SRC-CC-025).

## 23. Interview questions and answers

1. **What is a wrapper in clean core terms?** A classic custom object that calls a non-released SAP API and is released by the customer so ABAP Cloud code can use it.
2. **Does wrapping make code clean?** No. Consumers become Level A; the wrapper keeps the level of what it calls (B for classic APIs, C for internal objects).
3. **Is tier 2 still a thing?** The concept, yes; the name "layer", no. Keep wrappers in separate Standard ABAP packages (SRC-CC-001).
4. **Which release contract do you use?** C1, Use System-Internally, with Use in Cloud Development.
5. **Why interface plus factory?** Consumers depend on a stable interface; implementation can change; test doubles possible.
6. **Should a wrapper commit?** No; the LUW owner commits, which in RAP is the framework.
7. **When should you not build a wrapper?** When a released API exists, when the target is "no API", or when it would write SAP tables.
8. **How do you know a wrapped API is safe in RAP?** It is classified as a transactional-consistent classic API (SRC-CC-002), or you have analysed its behaviour.
9. **How do you track wrappers?** Register, package conventions, ATC findings, KPIs, review at each upgrade.
10. **What is SAP's sample for generating RFC wrappers?** The archived `tier2-rfc-proxy` repository in SAP-samples (SRC-CC-026).
11. **Who owns a wrapper?** A named technical owner and the consuming product team; never "the platform team" by default.
12. **How do you retire one?** Switch consumers to the released API, adjust authorizations, delete the wrapper and update the register.

## 24. Mastery checklist

- [ ] I can explain the level of each part of a wrapper.
- [ ] I can release a wrapper correctly.
- [ ] I can design a narrow wrapper interface with own messages.
- [ ] I can keep wrappers out of LUW control.
- [ ] I can run a wrapper register and retirement process.

## 25. Related topics

- [Clean Core Levels A to D](01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [ATC clean core governance](02-atc-clean-core-governance.md) (SAP-CC-ATC-001)
- [Clean core decision trees](03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [Brownfield remediation](05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [Clean core cheat sheet](06-clean-core-cheat-sheet.md) (SAP-CC-CHEATSHEET-001)

## 26. Official documentation and references

- SRC-CC-024 and SRC-CC-025: SAP Developers tutorials on creating and replacing a `BAPI_PR_CREATE` wrapper.
- SRC-CC-026: SAP-samples `tier2-rfc-proxy` (archived).
- SRC-CC-001: author replies on wrapper packages and wrapper levels.
- SRC-CC-014: ABAP Cloud FAQ on wrapping unreleased objects.
- SRC-CC-004: ABAP Extensibility Guide.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the classification rule and release approach; Medium for code details.
- Verified against: SRC-CC-001, SRC-CC-002, SRC-CC-024, SRC-CC-025, SRC-CC-026.
- Not verified: exact `BAPI_PR_CREATE` signature and field names (check SE37); whether the DDIC types used in the interface are consumable from ABAP Cloud in every release; availability of a built-in wrapper generator in ADT in current releases. No code was executed or syntax-checked.
