---
id: SAP-RAP-UNMANAGED-001
title: Unmanaged RAP, unmanaged save and wrapping legacy BAPIs
domain: RAP
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-RAP-MANAGED-001
  - SAP-RAP-EML-001
related_topics:
  - SAP-RAP-ODATA-001
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-MANAGED-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-DRAFT-001
  - SAP-RAP-EML-001
  - SAP-RAP-PROJECTS-001
  - SAP-RAP-TESTING-001
  - SAP-CLOUD-MODEL-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-INT-IDOC-RFC-001
  - SAP-RETAIL-COOKBOOK-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
minimum_release: "S/4HANA 2022 or higher for the ABAP Cloud plus released-wrapper pattern (developer extensibility on-stack); unmanaged RAP itself is older"
clean_core_status: level_b
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 10
tags: [rap, unmanaged, unmanaged-save, legacy, bapi, wrapper, clean-core, level-b, bapi-pr-create, purchase-requisition, i-purchaserequisitiontp]
aliases: [unmanaged BO, managed with unmanaged save, BAPI wrapper, legacy wrapping, API enablement]
sources: [SRC-RAP-022, SRC-RAP-023, SRC-RAP-024, SRC-RAP-015, SRC-RAP-016, SRC-RAP-010, SRC-RAP-020, SRC-RAP-021, SRC-CC-001, SRC-CC-002]
---

# Unmanaged RAP, unmanaged save and wrapping legacy BAPIs

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 10 hours (at 10 h/week: 1 week) |
| Market relevance | High - on-premise and Private Cloud customers have decades of custom and SAP function modules; most early RAP projects there have to integrate them. |
| Future relevance | Medium to high - the wrapper pattern is a transition tool; SAP keeps releasing RAP BO interfaces that replace BAPIs, which moves solutions from Level B to Level A. |
| Clean Core relevance | Level B for solutions that call classic APIs through released wrappers; Level A after replacing the wrapper with a released API. |
| Products and releases | S/4HANA 2022+ on-premise and Private Cloud (wrappers need classic ABAP, which Public Cloud and BTP do not allow) |
| Deployment models | On-premise, private cloud |

## 1. Executive summary

Not every RAP business object can own its data the way a managed BO does.
On S/4HANA on-premise and Private Cloud you will often need to build a
modern Fiori app or API over **existing logic**: a custom order engine with
its own function modules, a BAPI such as `BAPI_PR_CREATE`, or an old
application whose checks you cannot rewrite.

RAP offers two ways to integrate such logic:

- **Managed with unmanaged save** - the framework still owns the
  transactional buffer, locks and draft; you write the data yourself in
  `save_modified`, typically by calling existing code.
- **Unmanaged** - you implement the buffer, read, lock and save yourself,
  usually by delegating to an existing API that already has a
  "set-check-save" structure.

In ABAP Cloud, the RAP BO must not call classic APIs directly. The
standard answer is a **wrapper**: a small piece of classic ABAP (Standard
ABAP language version) around the BAPI, exposed through an interface that
is **released for ABAP Cloud use** (C1). SAP's developers.sap.com tutorial
series on `BAPI_PR_CREATE` shows the complete path: build the wrapper
(SRC-RAP-022), integrate it into a shopping cart BO with unmanaged save
(SRC-RAP-023), and later replace it with the released BO interface
`I_PurchaseRequisitionTP` (SRC-RAP-024). This module follows that path,
explains the Clean Core consequences (Level B, then Level A) and adds the
fully unmanaged alternative.

## 2. Learning objectives

After this module you can:

- Decide between managed, managed with unmanaged save and unmanaged for an
  integration scenario.
- Build a wrapper around a BAPI following SAP's API enablement pattern
  (interface, shadow types, factory, C1 release).
- Integrate the wrapper into a RAP BO: test run in a validation, real
  posting in `save_modified`.
- Explain why update-task based BAPIs can run only in the late save, and
  why SAP's tutorial temporarily uses `strict ( 1 )`.
- Implement a fully unmanaged BO: create, update, delete, read, lock and
  saver methods with your own buffer.
- Plan the migration from a wrapper (Level B) to a released API (Level A).

## 3. Prerequisites

- [SAP-RAP-MANAGED-001](02-managed-business-objects.md) and
  [SAP-RAP-EML-001](05-eml.md).
- The Clean Core level model and the role of wrappers
  ([SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)).
- Experience with BAPIs, `BAPIRET2` and update tasks in classic ABAP.

## 4. Conceptual explanation

### 4.1 Which implementation type for legacy integration?

| Situation | Recommended type | Why |
| --- | --- | --- |
| Own tables, plus a call to legacy code on save (for example create an SAP document) | Managed with **additional** save | Framework persists your tables; `save_modified` additionally calls the legacy code |
| Persistence must go through legacy code (no direct table writes allowed or wanted) | Managed with **unmanaged** save | Framework buffer and draft; you persist through the legacy API in `save_modified` |
| Legacy API has its own buffer and must be called in the interaction phase for every change (set, check, save) | **Unmanaged** | You map RAP operations to the API's buffer functions and its save function |

> **SAP official:** SAP's tutorial chooses *unmanaged save* rather than
> *additional save* for the shopping cart because, in its words, additional
> save is meant for persisting data outside the BO in addition to the
> framework's persistence; in the tutorial the BAPI is the actual
> persistence of the purchase requisition (SRC-RAP-023).

> **Expert judgment:** In practice the choice between additional and
> unmanaged save is often about ownership of the *primary* data. If your
> custom tables are the system of record and the SAP document is a
> follow-up, additional save is cleaner. If the SAP document is the system
> of record, unmanaged save (or a released BO interface) is the honest
> design.

### 4.2 The wrapper pattern

SAP's API enablement tutorial (SRC-RAP-022) builds three objects in a
package with language version Standard ABAP:

1. **Wrapper interface** with **shadow types** - own types that mirror only
   the BAPI fields you need, so ABAP Cloud callers never depend on BAPI
   structures.
2. **Factory class** that creates the wrapper instance (and can receive an
   RFC destination for testing or remote use).
3. **Wrapper class** (`CREATE PRIVATE`, the factory as global friend) that
   implements the interface and calls the BAPI.

The interface and factory are then **released** for use in ABAP Cloud
(C1 contract, "use system-internally"), so that a RAP BO in an ABAP Cloud
software component can call them. ATC with the Clean Core checks (SRC-CC-002)
reports the wrapper as the one place where a classic API is used.

> **Recommended practice:** Keep wrappers thin and functional: one method
> per business operation, no business rules, no state. Business rules
> belong in the RAP BO, where they are visible and testable.

### 4.3 Where the BAPI may run

`BAPI_PR_CREATE` - like most posting BAPIs - writes through `CALL FUNCTION
... IN UPDATE TASK`. RAP allows update-task calls only in the late save
phase (SRC-RAP-015). SAP's tutorial therefore calls the BAPI:

- in a **validation** (early save) with `TESTRUN = abap_true`, mapping
  `BAPIRET2` errors to `failed` and `reported`, so the user sees errors
  while the transaction can still be corrected;
- in **`save_modified`** (late save) with `TESTRUN = abap_false` to post
  (SRC-RAP-023).

There is no `BAPI_TRANSACTION_COMMIT`: RAP commits.

> **Technical restriction:** SAP's tutorial switches the BDEF from
> `strict ( 2 )` to `strict ( 1 )` for this BO, because the BAPI performs
> authorization checks during `save_modified`, which under strict mode 2 in
> ABAP for Cloud Development would cause runtime errors. After replacing the
> wrapper with `I_PurchaseRequisitionTP`, the BO returns to strict mode 2
> (SRC-RAP-023, SRC-RAP-024).

### 4.4 Late-save failures

After the point of no return the BAPI should not fail for business reasons
- that is why the test run in the early save matters. If it still fails
(technical error, locking conflict in the SAP document), your options are
limited: log it and monitor, or use the late-save failure mechanism SAP
offers (`CL_ABAP_BEHAVIOR_SAVER_FAILED`, `sy-subrc = 8` for the consumer)
where available (SRC-RAP-015). Design the early save so that late failures
are rare.

### 4.5 Fully unmanaged BOs

In an unmanaged BO you implement every operation:

| Handler / saver method | Your job |
| --- | --- |
| `create`, `update`, `delete` (`FOR MODIFY`) | Validate input, call the legacy API's buffer functions or fill your own buffer, fill `mapped`/`failed`/`reported` |
| `read` (`FOR READ`) | Return data from your buffer, else from the database |
| `lock` (`FOR LOCK`) | Call the enqueue function (through a wrapper) |
| `rba_*` (read by association), `cba_*` (create by association) | Same for associations |
| `finalize`, `check_before_save` | Final derivations and checks on your buffer |
| `save` | Write your buffer (or call the legacy save function) |
| `cleanup`, `cleanup_finalize` | Clear your buffer |

The SAP flight reference scenario contains unmanaged variants that wrap
legacy function modules (SRC-RAP-020).

### 4.6 Clean Core view

| Stage | What the BO calls | Level (SRC-CC-001) |
| --- | --- | --- |
| Classic | RAP BO in Standard ABAP calls `BAPI_PR_CREATE` directly | Level B or C depending on the BAPI's classification - and the BO itself is not ABAP Cloud |
| Wrapper | ABAP Cloud BO calls a released wrapper around the BAPI | Level B (the wrapper uses a classic API) |
| Released API | ABAP Cloud BO calls `I_PurchaseRequisitionTP` with EML | Level A |

> **Expert judgment:** Treat every wrapper as technical debt with a planned
> exit. Record for each wrapper: the classic API it wraps, whether SAP has
> released a successor, and the trigger to migrate (release upgrade, new
> successor API). The ATC "Usage of APIs" check and SAP's Cloudification
> Repository (SRC-CC-003 in the Clean Core domain) help keep that list
> current.

## 5. Internal working and architecture

### 5.1 Managed with unmanaged save - flow

1. Interaction phase: framework buffer, locks, draft, your determinations
   and actions. The action `orderCart` only sets a status.
2. Early save: validation `checkRequisition` calls the wrapper in test
   mode for carts with status "ordered".
3. Late save: `save_modified` receives `create`, `update` and `delete`
   tables (with `%control` for updates) and must persist them itself - in
   the tutorial with `INSERT`/`UPDATE ... MAPPING FROM ENTITY` and
   `INDICATORS SET STRUCTURE %control` - and then calls the wrapper for real
   (SRC-RAP-023).

### 5.2 Unmanaged buffer design

A common design is a local class with static internal tables (created,
updated, deleted instances) used by all handler methods, plus a `cleanup`
that clears it. Static is necessary because the runtime instantiates
handler classes and you do not control their lifetime.

### 5.3 Replacing the wrapper (tutorial part 3)

The third tutorial replaces the wrapper call with EML against
`I_PurchaseRequisitionTP` (SRC-RAP-024):

- The action creates the requisition through EML in the interaction phase;
  because the released BO uses late numbering, only `%pid` is available and
  is stored in a static table.
- `save_modified` converts the `%pid` to the final number with `CONVERT
  KEY` and stores it.
- The test-run validation is no longer needed - the released BO runs its own
  validations in the same LUW.
- The BO returns to `strict ( 2 )`.
- Authorization defaults for the released API (authorization objects such
  as `M_BANF_BSA`, `M_BANF_EKG`, `M_BANF_EKO`) come from its API state
  information (SRC-RAP-024).

## 6. Business use cases

- Create purchase requisitions, sales orders or service notifications from
  custom Fiori apps where no released BO interface exists in your release.
- Modern UI for a custom order engine built in the 2000s that must stay the
  system of record.
- Retail: create or change articles through existing custom function
  modules while the full article maintenance API is not available as a
  released BO in your release.
- IBP or external planning integration: write planning results into SAP
  documents through BAPIs with a RAP API in front.

## 7. Technical use cases

- API enablement: wrappers around classic APIs released for ABAP Cloud.
- Incremental modernisation: RAP UI/API now, replace the persistence later.
- Unmanaged lock with existing enqueue objects shared with legacy
  transactions.

## 8. Step-by-step implementation

The purchase requisition path, condensed from SAP's tutorials
(SRC-RAP-022, SRC-RAP-023, SRC-RAP-024):

1. **Check for a released API first.** Search the released objects for a
   RAP BO interface (for purchase requisitions: `I_PurchaseRequisitionTP`).
   If it covers the need, skip to step 9.
2. **Wrapper package.** Create a package in a software component with
   Standard ABAP language version.
3. **Wrapper interface** with shadow types and one method per operation
   ([example](../30-Code-Examples/rap/zcl_pra_pr_wrapper.abap)).
4. **Factory and wrapper class.** The class calls the BAPI with a test-run
   parameter and maps `BAPIRET2` to the shadow message type. No commit.
5. **Release** the interface and factory for use in ABAP Cloud
   (API state, C1). Run ATC.
6. **RAP BO** in the ABAP Cloud software component: replace `persistent
   table` with `with unmanaged save`; add the action that sets the "ordered"
   status, a validation that calls the wrapper in test mode, and a saver
   with `save_modified`
   ([example](../30-Code-Examples/rap/zbp_r_pra_cart.locals_imp.abap)).
7. **Strict mode.** If the BAPI's authorization checks during save collide
   with strict mode 2, switch to `strict ( 1 )` as the tutorial does, and
   record why.
8. **Test** the app; check the created requisition in the standard
   transaction.
9. **Migrate** to the released BO interface when available: EML in the
   action, `CONVERT KEY` in `save_modified`, remove the test-run validation,
   back to `strict ( 2 )`, retire the wrapper.

## 9. Code examples

### 9.1 Wrapper interface and class (excerpt)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or Private Cloud |
| Target release | S/4HANA 2022+ |
| ABAP language version | Standard ABAP (wrapper); interface released for ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud |
| Required objects | `BAPI_PR_CREATE`, `BAPIMEREQHEADER`, `BAPIMEREQHEADERX`, `BAPIMEREQITEMIMP`, `BAPIMEREQITEMX`, `BAPIRET2` |
| Required released APIs | None - the wrapper is what gets released |
| Clean Core | Level B |
| Known limitations | BAPI parameter and field names from common usage; check in SE37. Full file linked. |
| Verification | Requires target-system verification |

```abap
INTERFACE zif_pra_pr_wrapper PUBLIC.
  TYPES:
    BEGIN OF ty_item,
      preq_item  TYPE n LENGTH 5,
      material   TYPE c LENGTH 40,
      plant      TYPE c LENGTH 4,
      pur_group  TYPE c LENGTH 3,
      quantity   TYPE p LENGTH 7 DECIMALS 3,
      unit       TYPE c LENGTH 3,
      deliv_date TYPE d,
    END OF ty_item,
    ty_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.
  " ... header and message shadow types
  METHODS create_requisition
    IMPORTING header          TYPE ty_header
              items           TYPE ty_items
              test_run        TYPE abap_bool DEFAULT abap_false
    EXPORTING requisition     TYPE ty_pr_number
    RETURNING VALUE(messages) TYPE ty_messages.
ENDINTERFACE.

METHOD zif_pra_pr_wrapper~create_requisition.
  " ... map shadow types to BAPI structures
  CALL FUNCTION 'BAPI_PR_CREATE'
    EXPORTING prheader  = pr_header
              prheaderx = pr_headerx
              testrun   = test_run
    IMPORTING number    = requisition
    TABLES    return    = return
              pritem    = pr_items
              pritemx   = pr_itemsx.
  " No BAPI_TRANSACTION_COMMIT: RAP owns the LUW.
  messages = VALUE #( FOR r IN return
                      ( type = r-type id = r-id number = r-number message = r-message ) ).
ENDMETHOD.
```

Full file: [`zcl_pra_pr_wrapper.abap`](../30-Code-Examples/rap/zcl_pra_pr_wrapper.abap).

### 9.2 Test run in a validation, posting in save_modified

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or Private Cloud |
| Target release | S/4HANA 2022+ |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud |
| Required objects | BO `ZR_PRA_Cart` with `with unmanaged save`, table `ZPRA_CART`, released wrapper |
| Required released APIs | `ZIF_PRA_PR_WRAPPER` (own C1 release), `CL_ABAP_BEHAVIOR_SAVER` |
| Clean Core | Level B (through the wrapper) |
| Known limitations | Excerpt; full file linked. Strict mode 1 as in SAP's tutorial. |
| Verification | Illustrative or pseudocode |

```abap
METHOD checkrequisition.                       " early save
  READ ENTITIES OF zr_pra_cart IN LOCAL MODE
    ENTITY Cart ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(carts).
  DELETE carts WHERE OverallStatus <> status_ordered.

  DATA(wrapper) = zcl_pra_pr_wrapper=>create_instance( ).
  LOOP AT carts INTO DATA(cart).
    DATA(messages) = wrapper->create_requisition(
                       header   = VALUE #( pr_type = 'NB' )
                       items    = to_wrapper_items( VALUE #( ( cart ) ) )
                       test_run = abap_true ).
    LOOP AT messages INTO DATA(message) WHERE type CA 'EAX'.
      APPEND VALUE #( %tky = cart-%tky ) TO failed-cart.
      APPEND VALUE #( %tky = cart-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = CONV #( message-message ) ) ) TO reported-cart.
    ENDLOOP.
  ENDLOOP.
ENDMETHOD.

METHOD save_modified.                          " late save
  " Unmanaged save: persist the BO's own data ...
  IF create-cart IS NOT INITIAL.
    DATA carts TYPE STANDARD TABLE OF zpra_cart WITH EMPTY KEY.
    carts = CORRESPONDING #( create-cart MAPPING FROM ENTITY ).
    INSERT zpra_cart FROM TABLE @carts.
  ENDIF.
  IF update-cart IS NOT INITIAL.
    UPDATE zpra_cart FROM TABLE @update-cart
      INDICATORS SET STRUCTURE %control MAPPING FROM ENTITY.
  ENDIF.
  " ... and post the requisition for ordered carts (test_run = abap_false)
ENDMETHOD.
```

Full file: [`zbp_r_pra_cart.locals_imp.abap`](../30-Code-Examples/rap/zbp_r_pra_cart.locals_imp.abap).

### 9.3 Fully unmanaged BO skeleton with own buffer

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or Private Cloud |
| Target release | S/4HANA 2022+ |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud |
| Required objects | Unmanaged BDEF for `ZR_LegacyOrder` (alias `Order`, key `OrderID`, external numbering), released wrapper `ZIF_LEGACY_ORDER_API` with methods `read`, `lock`, `save` (hypothetical) |
| Required released APIs | `CL_ABAP_BEHAVIOR_HANDLER`, `CL_ABAP_BEHAVIOR_SAVER`, own wrapper |
| Clean Core | Level B (wrapper) |
| Known limitations | Skeleton: no update merge logic, no messages, no association handling. Wrapper is hypothetical. |
| Verification | Illustrative or pseudocode |

```abap
" BDEF: unmanaged implementation in class zbp_r_legacyorder unique;
"       strict ( 2 );
"       define behavior for ZR_LegacyOrder alias Order
"       lock master authorization master ( instance ) etag master ChangedAt
"       { create; update; delete; field ( readonly : update ) OrderID; }

CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.
    TYPES tt_orders TYPE STANDARD TABLE OF zlegacy_order WITH EMPTY KEY.
    CLASS-DATA created TYPE tt_orders.
    CLASS-DATA updated TYPE tt_orders.
    CLASS-DATA deleted TYPE tt_orders.
ENDCLASS.

CLASS lhc_order DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS create FOR MODIFY IMPORTING entities FOR CREATE Order.
    METHODS update FOR MODIFY IMPORTING entities FOR UPDATE Order.
    METHODS delete FOR MODIFY IMPORTING keys FOR DELETE Order.
    METHODS read   FOR READ   IMPORTING keys FOR READ Order RESULT result.
    METHODS lock   FOR LOCK   IMPORTING keys FOR LOCK Order.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Order RESULT result.
ENDCLASS.

CLASS lhc_order IMPLEMENTATION.
  METHOD create.
    LOOP AT entities INTO DATA(entity).
      APPEND CORRESPONDING #( entity MAPPING FROM ENTITY ) TO lcl_buffer=>created.
      APPEND VALUE #( %cid = entity-%cid OrderID = entity-OrderID ) TO mapped-order.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    " Read current state, apply fields flagged in %control, keep in buffer.
    LOOP AT entities INTO DATA(entity).
      DATA(current) = zcl_legacy_order_factory=>get( )->read( entity-OrderID ).
      IF entity-%control-Description = if_abap_behv=>mk-on.
        current-description = entity-Description.
      ENDIF.
      APPEND current TO lcl_buffer=>updated.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(key).
      APPEND VALUE #( order_id = key-OrderID ) TO lcl_buffer=>deleted.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys INTO DATA(key).
      " buffer first, then the legacy read API
      DATA(order) = VALUE #( lcl_buffer=>updated[ order_id = key-OrderID ]
                      DEFAULT zcl_legacy_order_factory=>get( )->read( key-OrderID ) ).
      APPEND CORRESPONDING #( order MAPPING TO ENTITY ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
    LOOP AT keys INTO DATA(key).
      IF zcl_legacy_order_factory=>get( )->lock( key-OrderID ) = abap_false.
        APPEND VALUE #( OrderID = key-OrderID %fail-cause = if_abap_behv=>cause-locked )
          TO failed-order.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
    result = VALUE #( FOR k IN keys ( %tky = k-%tky
                                      %update = if_abap_behv=>auth-allowed
                                      %delete = if_abap_behv=>auth-allowed ) ).
  ENDMETHOD.
ENDCLASS.

CLASS lsc_order DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save    REDEFINITION.
    METHODS cleanup REDEFINITION.
ENDCLASS.

CLASS lsc_order IMPLEMENTATION.
  METHOD save.
    " Late save: hand the whole buffer to the legacy save (update task inside).
    zcl_legacy_order_factory=>get( )->save( created = lcl_buffer=>created
                                            updated = lcl_buffer=>updated
                                            deleted = lcl_buffer=>deleted ).
  ENDMETHOD.
  METHOD cleanup.
    CLEAR: lcl_buffer=>created, lcl_buffer=>updated, lcl_buffer=>deleted.
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

- **9.1**: The wrapper hides BAPI types behind shadow types, offers a test
  run and never commits. It is the only place with classic code.
- **9.2**: The validation turns BAPI errors into RAP messages while the user
  can still react; `save_modified` persists the BO's own table (unmanaged
  save means the framework does not) and then posts. `MAPPING FROM ENTITY`
  uses the BDEF's `mapping for` to convert entity fields to table fields;
  `INDICATORS SET STRUCTURE %control` updates only changed fields
  (SRC-RAP-023).
- **9.3**: In an unmanaged BO the buffer is yours. `create` must return
  `mapped` for every `%cid`; `read` must merge buffer and database; `lock`
  must report `failed` with a cause when locking fails; `cleanup` must clear
  the buffer, or the next transaction in the same session sees stale data.

## 11. Diagrams

### 11.1 Unmanaged save with BAPI wrapper

```mermaid
sequenceDiagram
  participant UI as Fiori app
  participant RT as RAP runtime
  participant BO as Cart handlers
  participant W as Released wrapper (Level B)
  participant BAPI as BAPI_PR_CREATE
  participant DB as Database
  UI->>RT: EXECUTE orderCart
  RT->>BO: set status ordered (buffer)
  Note over RT: Early save
  RT->>BO: validation checkRequisition
  BO->>W: create_requisition(test_run = true)
  W->>BAPI: TESTRUN = X
  BAPI-->>W: BAPIRET2
  W-->>BO: messages
  alt errors
    BO-->>RT: failed, reported
    RT-->>UI: error messages
  else ok
    Note over RT: Point of no return
    RT->>BO: save_modified
    BO->>DB: INSERT/UPDATE zpra_cart
    BO->>W: create_requisition(test_run = false)
    W->>BAPI: post (update task)
    RT->>DB: COMMIT WORK (runtime)
    RT-->>UI: success
  end
```

### 11.2 Migration path

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  A[Classic RAP BO calls BAPI directly<br/>not ABAP Cloud] --> B[ABAP Cloud BO + released wrapper<br/>Level B, strict 1 if needed]
  B --> C[ABAP Cloud BO + EML on I_PurchaseRequisitionTP<br/>Level A, strict 2]
  B -. ATC Usage of APIs tracks wrapper .-> C
```

## 12. Best practices

- Search for a released API before writing a wrapper.
- One wrapper per business operation; shadow types only with the fields you
  need.
- Provide a test-run path for every posting wrapper and call it in the
  early save.
- Never commit in wrappers; never call `BAPI_TRANSACTION_COMMIT` from RAP.
- Keep a wrapper register with migration triggers.
- In unmanaged BOs, implement `cleanup` and test two transactions in one
  session.
- Prefer managed with unmanaged save over fully unmanaged when the legacy
  logic can be called only at save time.

## 13. Common mistakes

- Calling the posting BAPI in an action or determination (interaction
  phase) - forbidden update-task call.
- Forgetting deletes in `save_modified` with unmanaged save.
- Using additional save for a BO whose persistence is really the SAP
  document - the framework then writes tables you do not need.
- Copying BAPI structures into the RAP BO's types - classic types leak into
  ABAP Cloud code and the release check fails.
- Assuming `BAPIRET2` type 'W' or 'I' messages are errors - map severities
  deliberately.

## 14. Anti-patterns

- **"Fat" wrappers** with business logic, caching or state.
- **Wrapping table access** (a wrapper that only does `SELECT` on SAP tables)
  when a released CDS view exists.
- **Permanent strict ( 1 )** without a documented reason and exit plan.
- **Unmanaged as default** because it feels like classic programming.

## 15. Performance considerations

- Test runs double BAPI calls (early and late save). For mass processing,
  measure; consider skipping the test run where the BAPI is very reliable
  and late failures are acceptable and monitored.
- BAPIs often process one document per call; batch carts into one
  requisition where the business allows it.
- Unmanaged `read` is called often (feature control, ETag checks); cache
  per transaction in your buffer.

## 16. Security considerations

- Wrappers run classic code with the user's authorizations; the BAPI's own
  authority checks still apply - this is the reason for the strict mode
  topic in section 4.3.
- Release wrappers only for the software components that need them (API
  state and visibility).
- Do not expose wrapper parameters that allow arbitrary data (for example
  free table names).

## 17. Testing strategies

- Unit-test the RAP BO with a test double for the wrapper interface (the
  factory makes injection possible).
- Integration-test the wrapper separately in the classic package with a
  test run against a development system.
- End-to-end test: Fiori preview, then verify the SAP document in the
  standard app.
- For unmanaged BOs: two transactions in one ABAP Unit test to prove
  `cleanup` works.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Runtime error "update task not allowed" | BAPI called outside the late save |
| Runtime error about authority checks in save (strict 2) | BAPI authorization checks during save - see section 4.3 |
| Requisition created twice | Action or determination called the posting path; or no idempotence check in `save_modified` |
| Data missing in own table | Unmanaged save does not persist automatically; check `save_modified` for create/update/delete |
| Stale data in the next request | Unmanaged `cleanup` does not clear the buffer |

## 19. Alternatives and trade-offs

| Option | Level | Effort | When |
| --- | --- | --- | --- |
| Released BO interface via EML | A | Low | Successor exists in your release |
| Released classic API via wrapper | B | Medium | No successor yet; BAPI is classified as classic API |
| Event-driven decoupling (custom event, handler posts) | A/B | Medium | Posting can be asynchronous |
| Side-by-side on BTP calling OData APIs | A | High | Logic should not run in the S/4HANA stack |

## 20. Real-world enterprise scenarios

- **Purchasing approval to requisition.** The PRA BO in this folder uses
  events and `I_PurchaseRequisitionTP` (Level A). A customer on an older
  release would use the wrapper path first.
- **Retail article listing.** Listing of variants in stores through classic
  function modules behind a wrapper; a RAP BO collects listing requests with
  draft and posts in `save_modified`.
- **Legacy pricing engine.** A custom pricing engine with its own buffer
  (set, check, save) becomes an unmanaged RAP BO; the Fiori app replaces an
  old dynpro transaction.

## 21. Hands-on exercises

1. Follow SAP's three `BAPI_PR_CREATE` tutorials (SRC-RAP-022 to SRC-RAP-024)
   in a development system and compare your result with the examples here.
2. Write a wrapper for another BAPI you know (for example a goods movement)
   with shadow types and a test run.
3. Implement the unmanaged skeleton in 9.3 against a custom table with a
   dummy legacy API class.
4. Run ATC with the Clean Core checks on your wrapper package and your RAP
   package and compare the findings.

## 22. Exercises with reference solutions

**Exercise 1.** Why is the BAPI called twice?

*Solution.* Once in test mode in the early save so that errors return to
the user while the transaction is still open; once for real in the late
save, the only phase where update-task calls are allowed (SRC-RAP-023).

**Exercise 2.** Your wrapper returns a requisition number in test mode.
Can you store it?

*Solution.* No. In test mode nothing is posted; numbers returned (if any)
are not final. Store the number only from the real call in the late save.

**Exercise 3.** When should you choose fully unmanaged over managed with
unmanaged save?

*Solution.* When the legacy logic must be called for every change in the
interaction phase (its own buffer, checks per change) and cannot be reduced
to a single save call.

**Exercise 4.** What changes when you migrate to `I_PurchaseRequisitionTP`?

*Solution.* EML in the action instead of the wrapper; `%pid` stored and
converted with `CONVERT KEY` in `save_modified`; test-run validation
removed; BDEF back to `strict ( 2 )`; wrapper retired; Clean Core level A
(SRC-RAP-024).

## 23. Interview questions and answers

1. **What is "managed with unmanaged save"?**
   Framework-managed buffer, locks and draft, but the developer persists the
   data in `save_modified`.
2. **When do you use an unmanaged BO?**
   When existing logic owns the buffer and must be driven per change.
3. **Why can't a posting BAPI run in an action?**
   It uses update-task function modules, allowed only in the late save.
4. **What is a wrapper in Clean Core terms?**
   Classic code around a classic API, released for ABAP Cloud use; it makes
   the solution Level B.
5. **What are shadow types?**
   Own types in the wrapper interface that hide the classic API's types from
   ABAP Cloud callers.
6. **Why does SAP's tutorial use strict mode 1?**
   The BAPI performs authorization checks during save, which strict mode 2
   does not allow in ABAP for Cloud Development.
7. **How do you report BAPI errors to the Fiori user?**
   Call the BAPI in test mode in a validation and map `BAPIRET2` to `failed`
   and `reported`.
8. **What does `INDICATORS SET STRUCTURE %control` do?**
   Updates only the table fields whose `%control` flag is set.
9. **What must `cleanup` do in an unmanaged BO?**
   Clear the custom buffer so later transactions start clean.
10. **What is the Level A alternative to the PR wrapper?**
    EML against the released BO interface `I_PurchaseRequisitionTP`.
11. **Where do you never call `BAPI_TRANSACTION_COMMIT` and why?**
    Anywhere inside RAP; RAP is the transaction owner and commits.

## 24. Mastery checklist

- [ ] I can choose between additional save, unmanaged save and unmanaged.
- [ ] I can build and release a wrapper with shadow types and a test run.
- [ ] I can integrate a BAPI correctly into the save sequence.
- [ ] I can implement a fully unmanaged BO with buffer and cleanup.
- [ ] I can plan and execute the migration from wrapper to released API.

## 25. Related topics

- [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md)
- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md)
- [SAP-RAP-MANAGED-001](02-managed-business-objects.md)
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md)
- [SAP-RAP-DRAFT-001](04-draft-handling.md)
- [SAP-RAP-EML-001](05-eml.md)
- [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md)
- [SAP-RAP-TESTING-001](10-rap-testing.md)
- [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)

## 26. Official documentation and references

- SRC-RAP-022 - developers.sap.com, Implement a wrapper for `BAPI_PR_CREATE`.
- SRC-RAP-023 - developers.sap.com, Integrate the wrapper into the shopping cart RAP BO.
- SRC-RAP-024 - developers.sap.com, Replace the wrapper with `I_PurchaseRequisitionTP`.
- SRC-RAP-015 - ABAP cheat sheet, ABAP EML (phases, save variants).
- SRC-RAP-016 - ABAP cheat sheet, RAP BDL.
- SRC-RAP-020 - ABAP Flight Reference Scenario (unmanaged variants).
- SRC-RAP-021 - RAP workshops, including RAP640 on extensions for S/4HANA Private Cloud and on-premise.
- SRC-CC-001, SRC-CC-002 - Clean Core levels and ATC governance.

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for the wrapper-to-released-API path (SAP tutorials read in full); medium for the unmanaged skeleton |
| Verified against | SRC-RAP-022, SRC-RAP-023, SRC-RAP-024, SRC-RAP-015 |
| Not verified | BAPI field names in the wrapper example; release availability of `I_PurchaseRequisitionTP` per on-premise release; `if_abap_behv=>cause-locked` constant name. No code was executed. |
