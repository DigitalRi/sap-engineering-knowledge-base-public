---
id: SAP-RAP-OVERVIEW-001
title: RAP overview and architecture
domain: RAP
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-CLOUD-MODEL-001
related_topics:
  - SAP-RAP-MANAGED-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-DRAFT-001
  - SAP-RAP-EML-001
  - SAP-RAP-UNMANAGED-001
  - SAP-RAP-EVENTS-001
  - SAP-RAP-ODATA-001
  - SAP-RAP-PROJECTS-001
  - SAP-RAP-TESTING-001
  - SAP-CLOUD-MODEL-001
  - SAP-BTP-RUNTIMES-001
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-RAP-DECISION-001
  - SAP-ENH-DEBUGGER-001
  - SAP-ENH-DUMPS-LOGS-001
  - SAP-REPL-CATALOGUE-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "First managed RAP scenarios with ABAP Platform 7.54 (S/4HANA 1909); this module assumes S/4HANA 2022 or higher on-premise/Private Cloud, or BTP ABAP environment. Feature-by-release details: requires_verification"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 6
tags: [rap, business-object, bdef, behavior-pool, transactional-buffer, save-sequence, managed, unmanaged, architecture]
aliases: [ABAP RESTful Application Programming Model, RAP architecture, RAP runtime phases, RAP save sequence]
sources: [SRC-RAP-001, SRC-RAP-009, SRC-RAP-010, SRC-RAP-011, SRC-RAP-015, SRC-RAP-016, SRC-RAP-020, SRC-RAP-018, SRC-RAP-006, SRC-CC-001]
---

# RAP overview and architecture

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate (for an experienced classic ABAP developer) |
| Estimated effort | 6 hours (at 10 h/week: about 1 week) |
| Market relevance | High - RAP is the transactional model of ABAP Cloud, which SAP recommends for all new custom development in every S/4HANA edition and BTP (SRC-RAP-001). |
| Future relevance | High - released BO interfaces, business events and SAP's AI tooling for ABAP all build on RAP artefacts. |
| Clean Core relevance | Level A when built with ABAP for Cloud Development on released APIs; RAP is the main vehicle for Level A transactional extensions. |
| Products and releases | S/4HANA 2022+ on-premise and Private Cloud (recommended baseline), S/4HANA Cloud Public Edition, SAP BTP ABAP environment |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

The ABAP RESTful Application Programming Model (RAP) is SAP's programming
model for transactional applications and APIs on the ABAP platform. You
describe a **business object** (BO) declaratively - its data model in CDS, its
behavior in a behavior definition (BDEF) - and implement only the business
logic that the framework cannot derive. The RAP runtime then provides the
transactional buffer, the save sequence, locking, concurrency control
(ETags), draft handling, authorization and feature control hooks, and the
OData protocol layer for SAP Fiori and Web APIs.

For a classic ABAP developer the important mental shift is this: in RAP you
no longer own the transaction. You never write `COMMIT WORK`, you do not call
`ENQUEUE_*` function modules, and you do not decide when the database is
written. Your code runs inside well-defined phases that the RAP runtime
controls, and each phase has rules about what is allowed. Code that breaks
those rules - a database `UPDATE` in a validation, a BAPI that posts in the
interaction phase, a `COMMIT WORK` in a handler - is rejected by the
"controlled SAP LUW" checks at runtime or by the syntax check.

This module explains the architecture that every other RAP module builds on:

- the three parts of a BO (data model, behavior, business service) and the
  layers they are usually split into;
- the four implementation types: **managed**, **managed with additional
  save**, **managed with unmanaged save** and **unmanaged**;
- the **transactional buffer** and the **runtime phases**: interaction phase,
  early save (finalize, check before save), late save (adjust numbers, save,
  cleanup) and the point of no return;
- how a Fiori request travels through these phases, shown as Mermaid
  sequence diagrams.

## 2. Learning objectives

After this module you can:

- Name the three parts of a RAP business object and the repository objects
  that implement each part.
- Choose between managed, managed with additional save, managed with
  unmanaged save and unmanaged for a given requirement, and justify it.
- Explain what the transactional buffer is and who owns it in each
  implementation type.
- Draw the RAP save sequence from memory, mark the point of no return and
  say which saver methods run in which phase.
- State which operations (database writes, update tasks, RFC, commits,
  events) are allowed in which phase.
- Place RAP relative to BOPF, SEGW-based OData services and CAP.

## 3. Prerequisites

- The ABAP Cloud development model: language versions, released APIs, Clean
  Core levels ([SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)).
- CDS view entities: `define view entity`, associations, compositions,
  projections. The CDS folder of this knowledge base covers them; RAP
  modules assume you can read them.
- Modern ABAP syntax (inline declarations, constructor expressions such as
  `VALUE`, `CORRESPONDING`, `COND`, `FOR`).
- ADT (Eclipse or VS Code) installed and connected to a system with ABAP Cloud.

## 4. Conceptual explanation

### 4.1 What a RAP business object is

The ABAP Keyword Documentation defines a RAP BO by three parts
(SRC-RAP-009):

| Part | What it describes | Repository objects |
| --- | --- | --- |
| Data model | The structure of the BO as a **composition tree** of CDS entities: one root entity, optional child entities, leaf entities. | CDS view entities (`define root view entity`, `composition`, `association to parent`), database tables |
| Behavior | What can be done with each entity: operations (create, update, delete), actions, functions, determinations, validations, locking, ETags, numbering, draft, authorization, feature control, events. | Behavior definition (BDEF), behavior pool (ABP) = global class with local handler and saver classes |
| Business service | How the BO is exposed to consumers. | Service definition, service binding (OData V2/V4, UI or Web API, InA, SQL) |

> **SAP official:** The BDEF also generates **derived types** (for example
> `TABLE FOR CREATE`, `RESPONSE FOR FAILED`). These types are the contract
> between the consumer of a BO and its provider (SRC-RAP-009).

A consumer can be a Fiori elements app (through OData), an external system
(through a Web API), or other ABAP code (through ABAP EML - Entity
Manipulation Language). All three end up in the same behavior
implementation, which is why logic belongs in the BO and not in the UI or
in a report that calls the BO.

### 4.2 The usual layering

SAP's samples (for example the RAP100 and RAP110 workshops and the flight
reference scenario, SRC-RAP-018, SRC-RAP-020) use a layering that is now a
de facto standard:

| Layer | Typical prefix | Contents |
| --- | --- | --- |
| Database | `Z...` table | Active persistence; draft tables (`..._D`) when draft is used |
| Base BO (interface/restricted layer) | `ZR_` | Root and child view entities, base BDEF, behavior pool `ZBP_R_...` |
| BO interface (optional) | `ZI_` | Projection with `provider contract transactional_interface` and an interface BDEF - the stable, releasable API of the BO |
| Projection (consumption) | `ZC_` | Projection views with `provider contract transactional_query`, projection BDEF, metadata extensions with UI annotations |
| Service | `ZUI_`, `ZAPI_` | Service definition; service binding `..._O4` (OData V4) or `..._O2` |

> **Expert judgment:** The `R_`/`C_`/`I_` prefixes follow SAP's own virtual
> data model naming and the code SAP's RAP generator produces. They are a
> convention, not a technical requirement. Use them consistently across a
> team; an architect reviewing ten BOs gains a lot from predictable names.

The base BO contains *all* behavior. Projections only **select** what a
particular service exposes (`use create; use action approve;`) and can add
service-specific logic (augmentation, projection-specific actions). This lets
one BO serve several apps - for example a requester app that can create and
submit, and an approver app that can only approve or reject.

### 4.3 Implementation types

The BDEF header decides who implements the transactional buffer and who
writes to the database (SRC-RAP-011, SRC-RAP-015, SRC-RAP-016):

| Type | BDEF header (simplified) | Transactional buffer | Persistence | Typical use |
| --- | --- | --- | --- | --- |
| Managed | `managed implementation in class ZBP_X unique;` + `persistent table` per entity | Framework | Framework writes the persistent tables | Greenfield BO with own tables |
| Managed with additional save | `managed with additional save ...` | Framework | Framework writes the tables; your `save_modified` adds extra work (change documents, events, logs, writing to a second store) | Greenfield BO that must also raise events or update something outside the BO |
| Managed with unmanaged save | `managed with unmanaged save ...` or `with unmanaged save` instead of `persistent table` | Framework | **You** write the data in `save_modified`, typically by calling existing code | Framework buffer and draft, but persistence through legacy function modules or BAPIs |
| Unmanaged | `unmanaged implementation in class ZBP_X unique;` | **You** (handler methods for create, update, delete, read, lock) | You, in saver methods | Wrapping a complete existing application that already has its own buffer (for example a legacy API with its own "set-check-save" logic) |

> **SAP official:** In a managed BO, the framework owns the transactional
> buffer, and your behavior implementation must use ABAP EML to read from
> and write to it; you never touch the buffer directly (SRC-RAP-010).

> **SAP official:** Draft handling is available for all implementation
> types and is always handled by the framework (SRC-RAP-004). An unmanaged
> BO can therefore still offer a draft-enabled Fiori UI.

A rule of thumb that holds up in practice:

- New data, new tables: **managed** (plus additional save if you raise events).
- New UI or API over existing persistence logic that is reusable
  (BAPI, function module with update task): **managed with unmanaged save**.
- Existing logic that brings its own buffer and cannot be split into
  "interaction" and "save": **unmanaged**.

### 4.4 Draft and non-draft

A draft-enabled BO (`with draft;` in the header) stores intermediate,
possibly inconsistent user input in draft tables on the database, so a
stateless Fiori UI can keep editing across many requests and the user can
continue later or on another device (SRC-RAP-004). Non-draft BOs keep changes
only in the transactional buffer for the duration of one request - typical
for Web APIs and EML consumers. Draft is covered in
[SAP-RAP-DRAFT-001](04-draft-handling.md).

### 4.5 Strict mode

`strict ( 2 );` in the BDEF header switches on additional syntax checks that
SAP introduces over time (for example stricter authorization and
feature-control rules). The BDL cheat sheet recommends the newest strict
version for new BOs (SRC-RAP-016).

> **Technical restriction:** Strict mode can surface problems with legacy
> code. SAP's own tutorial on wrapping `BAPI_PR_CREATE` switches to
> `strict ( 1 )` because the BAPI performs authorization checks during the
> save phase, which strict mode 2 does not allow; after replacing the BAPI
> with the released BO interface the tutorial switches back to strict mode 2
> (SRC-RAP-023, SRC-RAP-024). See [SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md).

### 4.6 RAP and the Clean Core levels

RAP itself is neutral; what matters is what your BO uses:

| BO built with | Clean Core level (Aug 2025 extensibility guide, SRC-CC-001) |
| --- | --- |
| ABAP for Cloud Development, only released APIs (for example `I_PurchaseRequisitionTP`, `I_CompanyCode`) | Level A |
| ABAP for Cloud Development calling a **wrapper** that encapsulates a classic API such as a BAPI | The BO is Level A; the wrapper and therefore the solution as a whole is Level B |
| Standard ABAP (classic language version) reading SAP tables directly | Level C or D, depending on whether the objects used are classified |

> **Release note:** The older three-tier extensibility model (tier 1 cloud
> development, tier 2 wrappers, tier 3 classic) maps roughly to Levels A, B
> and C/D. This knowledge base uses the Level terminology throughout.

## 5. Internal working and architecture

### 5.1 The transactional buffer

Every RAP transaction - one OData change set, or the sequence of EML
statements between two `COMMIT ENTITIES` - works on a **transactional
buffer**: an in-memory image of all instances that were created, changed or
deleted, plus the keys of those that were locked. Reads inside the
transaction see the buffer, not only the database. Nothing reaches the
database until the save sequence runs.

- In a **managed** BO the framework owns the buffer. Handler methods read
  and change it only through EML (`READ ENTITIES ... IN LOCAL MODE`,
  `MODIFY ENTITIES ... IN LOCAL MODE`).
- In an **unmanaged** BO you implement the buffer yourself, usually as static
  attributes of a local class or by delegating to an existing API that has
  its own buffer.

### 5.2 Runtime phases

The runtime splits every transaction into phases. The ABAP EML cheat sheet
(SRC-RAP-015) describes the save sequence in detail; the summary is:

| Phase | Saver / handler methods | What happens | Can still fail and return to the user? |
| --- | --- | --- | --- |
| Interaction phase | Handler methods: create, update, delete, read, lock, actions, functions, determinations on modify, feature and authorization control | Changes are collected in the buffer | Yes |
| Early save: finalize | `finalize` (in managed BOs: determinations **on save** run here) | Last derivations before checks | Yes |
| Early save: check | `check_before_save` (in managed BOs: validations **on save**) | Consistency checks | Yes - if anything fails, `cleanup_finalize` runs and the transaction returns to the interaction phase |
| **Point of no return** | | | |
| Late save: adjust numbers | `adjust_numbers` (only with late numbering) | Final keys are drawn and mapped from preliminary IDs | Not as a business error |
| Late save: save | `save` (unmanaged) or `save_modified` (managed with additional or unmanaged save) | Database writes, update function modules, bgRFC, raising business events | Not as a business error |
| Late save: cleanup | `cleanup` | Buffer is cleared | - |

> **SAP official:** If the early save fails, `COMMIT ENTITIES` returns
> `sy-subrc = 4` and the failed and reported responses tell the consumer why.
> Failures in the late save are severe: SAP provides the base class
> `CL_ABAP_BEHAVIOR_SAVER_FAILED` for savers that can report late failures,
> in which case `sy-subrc = 8` and an explicit `ROLLBACK ENTITIES` is needed
> before the program can continue (SRC-RAP-015).

> **Unverified:** The availability of `CL_ABAP_BEHAVIOR_SAVER_FAILED` in
> every on-premise release has not been checked here. Confirm it in your
> system's ABAP Keyword Documentation before designing around it.

### 5.3 What is allowed where - the controlled SAP LUW

RAP is the **transaction owner**. The runtime enforces this with the
transactional phase checks of the "controlled SAP LUW". The rules from the
EML cheat sheet (SRC-RAP-015), condensed:

| Operation | Interaction phase | Early save | Late save |
| --- | --- | --- | --- |
| Database writes (`INSERT`, `UPDATE`, `MODIFY`, `DELETE`) | Not allowed | Not allowed | Allowed |
| `CALL FUNCTION ... IN UPDATE TASK` | Not allowed | Not allowed | Allowed |
| bgRFC | Not allowed | Not allowed | Allowed |
| Synchronous or asynchronous RFC | Allowed (reads) | Allowed (reads) | Not allowed |
| `COMMIT WORK`, `ROLLBACK WORK` | Not allowed | Not allowed | Not allowed |
| `COMMIT ENTITIES` | Not allowed inside behavior implementations | Not allowed | Not allowed |
| `RAISE ENTITY EVENT` | Not allowed | Not allowed | Allowed (recommended in `save` / `save_modified`) |
| Dynpro, `CALL TRANSACTION`, `SUBMIT`, `RAISE EXCEPTION` out of handler | Not allowed | Not allowed | Not allowed |

The class `CL_ABAP_TX` lets code outside RAP (for example a background job
or an event handler) set the transactional phase explicitly so the same
checks apply (SRC-RAP-013).

### 5.4 How an OData request reaches your code

A Fiori elements app sends OData requests; changing requests are grouped in
**change sets** inside a `$batch` request. The RAP runtime maps each change
set to one RAP transaction: it calls the interaction-phase handler methods
for every operation in the change set and then triggers the save sequence.
For a non-draft BO this means: one change set, one save. For a draft BO most
requests only change the draft tables, and the save sequence for the active
data runs when the user presses *Save* (the `Activate` draft action). See
section 11 for sequence diagrams.

### 5.5 Behavior pool anatomy

A behavior pool is a global ABAP class declared `FOR BEHAVIOR OF` the BDEF.
The global class itself stays empty; logic lives in local classes in the
class's local types include (SRC-RAP-010, SRC-RAP-015):

- **Handler classes** inherit from `CL_ABAP_BEHAVIOR_HANDLER` and contain
  methods declared `FOR MODIFY`, `FOR READ`, `FOR DETERMINE`, `FOR VALIDATE`,
  `FOR INSTANCE FEATURES`, `FOR GLOBAL AUTHORIZATION` and similar.
  Typically one handler class per entity.
- **Saver classes** inherit from `CL_ABAP_BEHAVIOR_SAVER` and redefine
  `finalize`, `check_before_save`, `adjust_numbers`, `save` or
  `save_modified`, `cleanup` and `cleanup_finalize` as needed.

> **SAP official:** Handler and saver classes are implicitly abstract and
> final; the runtime instantiates them, never your code (SRC-RAP-015).
> For unit tests SAP provides `CREATE OBJECT ... FOR TESTING` (see
> [SAP-RAP-TESTING-001](10-rap-testing.md)).

The BDEF header option `implementation in class ZBP_X unique` ties the BDEF
to its pool. A BO can have several behavior pools (one per entity is
possible), and `auxiliary class` declares helper classes that are allowed to
use the BO's derived types in the same privileged way (SRC-RAP-011).

## 6. Business use cases

- **Approval workflows** for purchase requisitions, price changes or master
  data requests: draft for editing, actions for submit/approve/reject,
  events to trigger follow-up processing.
- **Retail master data enrichment** - for example enriching generic and
  variant articles with marketing texts, attributes and listing data before
  they are handed to the standard article maintenance.
- **Exception cockpits** in supply chain: planners work on alerts (delivery
  delays, stock-outs, IBP forecast deviations), with actions such as
  "acknowledge", "reassign", "create stock transport order".
- **Web APIs** for third-party systems: the same BO behind an OData V4
  Web API service binding, without UI annotations.
- **Configuration and mapping tables** maintained by business users through
  a Fiori elements app instead of SM30.

All three enterprise projects in [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md)
are built on these patterns.

## 7. Technical use cases

- Replacing SEGW-based OData services and BOPF business objects in new
  development.
- Providing a released, upgrade-stable API (a BO interface) for other
  software components.
- Wrapping legacy BAPIs and function modules behind a modern transactional
  interface (managed with unmanaged save).
- Calling SAP's released BO interfaces (for example
  `I_PurchaseRequisitionTP`) from your own code through EML.
- Event-driven integration through RAP business events and SAP Event Mesh
  or Advanced Event Mesh.

## 8. Step-by-step implementation

This module is conceptual. The end-to-end build of a managed BO is in
[SAP-RAP-MANAGED-001](02-managed-business-objects.md). The order of work is
always the same:

1. Model the composition tree on paper: root, children, keys, numbering.
2. Create the database tables (active, later draft).
3. Create the base CDS view entities (root with `composition`, children with
   `association to parent`).
4. Create the base BDEF; choose implementation type, strict mode, draft,
   numbering, ETag, locking, authorization.
5. Generate the behavior pool (ADT quick fix) and implement the handler and
   saver methods.
6. Create projection views and the projection BDEF.
7. Add metadata extensions with UI annotations.
8. Create the service definition and service binding; publish; preview.
9. Write ABAP Unit tests for handler logic and EML-based integration tests.

> **Recommended practice:** ADT offers a wizard ("Generate ABAP Repository
> Objects", the RAP generator) that creates a complete managed, draft-enabled
> stack from a table. Use it to learn the shape of a correct BO, then
> compare its output with what you would have written yourself.

## 9. Code examples

### 9.1 Four BDEF headers

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | Root view entity `ZR_DEMO`, behavior pool `ZBP_R_DEMO` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Each header would be a separate BDEF; shown together for comparison. Position of the save options may differ by release. |
| Verification | Illustrative or pseudocode |

```abap
" (a) managed - framework buffer and framework persistence
managed implementation in class zbp_r_demo unique;
strict ( 2 );
define behavior for ZR_Demo alias Demo
persistent table zdemo
lock master
authorization master ( instance )
{ create; update; delete; }

" (b) managed with additional save - framework persistence + your save_modified
managed with additional save implementation in class zbp_r_demo unique;

" (c) managed with unmanaged save - framework buffer, YOU persist in save_modified
managed with unmanaged save implementation in class zbp_r_demo unique;

" (d) unmanaged - you implement buffer, read, lock and save
unmanaged implementation in class zbp_r_demo unique;
strict ( 2 );
define behavior for ZR_Demo alias Demo
lock master
authorization master ( instance )
{ create; update; delete; }
```

### 9.2 Saver class skeleton with all save-sequence methods

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | Unmanaged BDEF `ZR_DEMO` with late numbering |
| Required released APIs | `CL_ABAP_BEHAVIOR_SAVER`, `CL_ABAP_BEHV_AUX` |
| Clean Core | Level A |
| Known limitations | Empty method bodies; `adjust_numbers` exists only with late numbering. The `get_current_phase` signature is from the EML cheat sheet. |
| Verification | Illustrative or pseudocode |

```abap
CLASS lsc_zr_demo DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize          REDEFINITION.  " early save: last derivations
    METHODS check_before_save REDEFINITION.  " early save: consistency checks
    METHODS cleanup_finalize  REDEFINITION.  " early save failed: undo finalize
    METHODS adjust_numbers    REDEFINITION.  " late save: final keys (late numbering)
    METHODS save              REDEFINITION.  " late save: write to the database
    METHODS cleanup           REDEFINITION.  " late save: clear own buffer
ENDCLASS.

CLASS lsc_zr_demo IMPLEMENTATION.
  METHOD finalize.
  ENDMETHOD.
  METHOD check_before_save.
    " Fill failed/reported here to stop the save and return to the user.
  ENDMETHOD.
  METHOD cleanup_finalize.
  ENDMETHOD.
  METHOD adjust_numbers.
    " Map %pid/%tmp to final keys in the MAPPED response.
  ENDMETHOD.
  METHOD save.
    " Point of no return has passed: INSERT/UPDATE/DELETE, update tasks,
    " bgRFC and RAISE ENTITY EVENT are allowed here.
  ENDMETHOD.
  METHOD cleanup.
    " Unmanaged: clear the static buffer tables of the handler classes.
  ENDMETHOD.
ENDCLASS.
```

### 9.3 Asking the runtime where you are

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | Requires target-system verification |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | Any behavior pool |
| Required released APIs | `CL_ABAP_BEHV_AUX` |
| Clean Core | Level A |
| Known limitations | Parameter names follow the EML cheat sheet (SRC-RAP-015); verify the exact signature in ADT (F2 on the method). |
| Verification | Requires target-system verification |

```abap
" Useful in shared helper methods that are called from several handlers.
cl_abap_behv_aux=>get_current_context(
  IMPORTING in_local_mode   = DATA(in_local_mode)
            draft_activate  = DATA(in_draft_activate)
            privileged      = DATA(is_privileged) ).

IF in_draft_activate = abap_true.
  " for example: skip an expensive recalculation that Activate repeats anyway
ENDIF.
```

## 10. Explanation of the code

- **9.1** shows that the implementation type is purely a header decision;
  the entity body is the same. Switching later from managed to managed with
  unmanaged save is a small BDEF change but a large behavior change, because
  you take over persistence.
- **9.2** is the complete set of saver methods. In a managed BO you redefine
  only what you need: often nothing, sometimes `save_modified` (additional
  or unmanaged save) or `adjust_numbers` (late numbering). In an unmanaged
  BO `save` and `cleanup` are mandatory in practice.
- **9.3** is the escape hatch for shared code that behaves differently
  depending on context. Use it sparingly; if a method needs to ask where it
  runs, its responsibility is often too broad.

The complete running example of this knowledge base - a purchase
requisition approval BO - is in
[`30-Code-Examples/rap/`](../30-Code-Examples/rap/zr_pra_request.asbdef) and is
explained in modules 02 to 10.

## 11. Diagrams

### 11.1 Layers of a RAP application

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph Consumers
    FE[Fiori elements app]
    API[External system - Web API]
    EML[ABAP code - EML]
  end
  subgraph Service
    SB[Service binding OData V4 UI / Web API]
    SD[Service definition]
  end
  subgraph Projection
    PV[Projection views ZC_ + metadata extensions]
    PB[Projection BDEF]
  end
  subgraph BaseBO[Base business object]
    RV[Root and child view entities ZR_]
    BD[Base BDEF]
    ABP[Behavior pool ZBP_R_ - handlers and saver]
  end
  DB[(Active tables and draft tables)]
  FE --> SB
  API --> SB
  SB --> SD --> PV
  PV --> RV
  PB --> BD
  EML --> BD
  BD --> ABP
  RV --> DB
  ABP --> DB
```

### 11.2 Non-draft update through OData (one change set)

```mermaid
sequenceDiagram
  participant UI as Fiori / OData client
  participant RT as RAP runtime
  participant H as Handler methods
  participant B as Transactional buffer
  participant S as Saver
  participant DB as Database
  UI->>RT: $batch with change set (PATCH, POST action)
  RT->>H: instance authorization, feature control
  RT->>B: lock instance (lock master)
  RT->>B: apply update (managed)
  RT->>H: determinations on modify
  H->>B: MODIFY ENTITIES IN LOCAL MODE
  RT->>H: action handler
  Note over RT: Early save
  RT->>H: determinations on save (finalize)
  RT->>H: validations on save (check_before_save)
  alt validation failed
    RT-->>UI: error messages, nothing saved
  else all checks passed
    Note over RT: Point of no return
    RT->>S: adjust_numbers (late numbering only)
    RT->>DB: framework writes persistent tables (managed)
    RT->>S: save_modified (additional or unmanaged save)
    RT->>S: cleanup
    RT->>DB: COMMIT WORK (by the runtime)
    RT-->>UI: success, new ETag
  end
```

### 11.3 Draft-enabled editing (many requests, one activation)

```mermaid
sequenceDiagram
  participant UI as Fiori elements object page
  participant RT as RAP runtime
  participant D as Draft tables
  participant A as Active tables
  UI->>RT: Edit (draft action)
  RT->>A: lock active instance, check ETag
  RT->>D: copy active instance into draft
  loop each field change (PATCH on draft)
    UI->>RT: PATCH draft instance
    RT->>D: write draft, run determinations on modify
    RT-->>UI: side effects reload affected fields
  end
  UI->>RT: Save = Activate (draft action)
  RT->>RT: Prepare - validations and determinations on save on draft
  alt errors
    RT-->>UI: messages, draft stays
  else ok
    RT->>A: save sequence writes active data
    RT->>D: delete draft
    RT-->>UI: active instance
  end
```

## 12. Best practices

- Put **all** business rules in the base BO. A rule that lives only in the
  UI or in one projection will be bypassed by the next consumer.
- Choose the implementation type per BO deliberately and write the reason
  into the BDEF as a comment. Reviewers will ask.
- Use `strict ( 2 )` (or the newest strict version) for new BOs.
- Keep handler methods **set-based**: they receive tables of keys. Read
  everything you need once, process, write once.
- Use `IN LOCAL MODE` for EML on your own BO inside its behavior pool; it
  skips feature control and authorization checks that would otherwise block
  your own internal changes (SRC-RAP-015).
- Keep the global behavior pool class empty; put helper logic in local
  classes or in separate global classes declared as auxiliary classes.
- Add a BO interface (`ZI_`) as soon as another software component or team
  consumes your BO; it decouples consumers from the base BO's evolution.

## 13. Common mistakes

- Writing to the database in a determination or validation. It fails at
  runtime because the transactional phase forbids it.
- Calling `COMMIT WORK` or `BAPI_TRANSACTION_COMMIT` inside a handler or
  saver. RAP commits; your code must not.
- Treating handler methods as single-instance methods (`READ TABLE keys
  INDEX 1`). Mass operations from the UI or EML then process only one row.
- Expecting `sy-subrc` after `MODIFY ENTITIES`. EML reports through the
  `FAILED` and `REPORTED` responses, not `sy-subrc`.
- Forgetting that a validation runs again on every save that touches its
  trigger fields; validations must be idempotent and clear their old state
  messages (draft).

## 14. Anti-patterns

- **The "god handler"**: one local handler class with 3,000 lines for all
  entities. Split per entity and move reusable logic into helper classes.
- **UI-driven BO design**: one BO per Fiori screen. Model the business
  entity; expose it through several projections.
- **Unmanaged by default**: choosing unmanaged because it feels familiar
  (own buffer, own save). You then reimplement locking, buffering and
  draft-adjacent behavior that managed gives you for free.
- **Smuggling classic calls into ABAP Cloud code**: wrappers exist for this
  (Level B). Do not switch the BO's language version to Standard ABAP just to
  call one function module.

## 15. Performance considerations

- Handler methods are called once per operation and entity per request,
  with all affected instances. Design for tables of 1 to several thousand
  keys.
- Avoid `SELECT` in a loop inside handlers; read through EML once or use a
  single `SELECT ... FOR ALL ENTRIES` or a join with an internal table.
- Determinations on modify run on every relevant change in draft mode (every
  field change can be a round trip). Keep them cheap; move expensive checks
  to determinations or validations on save.
- Side effects limit what the UI reloads after a change; well-defined side
  effects reduce payload compared to full reloads (see
  [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md)).
- The draft table is a real database table: index it like any other if you
  select on it (for example in determine actions).

## 16. Security considerations

- Read access is controlled by **CDS access control** (DCL roles on the view
  entities); modify access by **authorization control** in the BDEF and its
  handler methods (SRC-RAP-016). Both are needed.
- `IN LOCAL MODE` and `PRIVILEGED` bypass checks. Use them only for
  internal follow-up changes, never to execute what the user asked for
  without checking whether the user may do it.
- Web API bindings expose the same behavior as UI bindings: there is no
  "the UI hides the button" protection. Authorization must be enforced in
  the BO.

## 17. Testing strategies

- Unit-test handler methods in isolation with the RAP BO test double
  framework (transactional buffer double) and SQL test doubles.
- Integration-test the whole BO with EML plus `COMMIT ENTITIES` in a test
  class, using SQL test doubles for the tables.
- Test the service through the Fiori elements preview and an OData client
  (for example the ADT service binding test or a REST client).

Details: [SAP-RAP-TESTING-001](10-rap-testing.md).

## 18. Debugging and troubleshooting

- Set breakpoints in handler methods; the call stack shows the RAP runtime
  frames and tells you which phase you are in.
- Use the ADT feed reader or the ABAP runtime error log (ST22 on-premise)
  for "controlled SAP LUW" violations - the short dump names the forbidden
  statement and the phase.
- For OData errors use the SAP Gateway error log (on-premise) and the
  browser developer tools; the `$batch` response contains the messages per
  change set.
- If behavior seems to be ignored, check the projection BDEF first: an
  action that is not `use`d in the projection does not exist for the service.

## 19. Alternatives and trade-offs

| Alternative | When it still makes sense | Trade-off versus RAP |
| --- | --- | --- |
| BOPF-based Fiori programming model | Maintaining existing BOPF objects in ECC or older S/4HANA releases | No new investment from SAP; not available in ABAP Cloud |
| SEGW (Gateway Service Builder) | Existing OData V2 services; releases without RAP | Manual DPC/MPC coding, no draft or transactional framework |
| SAP CAP (Node.js or Java) on BTP | Side-by-side apps with little ABAP dependency, non-ABAP teams | Different runtime and skills; remote access to S/4HANA data |
| Classic dynpro / Web Dynpro | Legacy maintenance only | Not Fiori, not cloud-ready |

> **Expert judgment:** For an experienced S/4HANA on-premise developer the
> strategic question is not "RAP or not" but "which implementation type and
> which Clean Core level". New transactional development on S/4HANA 2022+
> should start in RAP unless a hard constraint prevents it.

## 20. Real-world enterprise scenarios

- **Retail article enrichment.** Category managers enrich new generic
  articles and their variants before listing. A managed, draft-enabled BO
  holds the enrichment data in custom tables; a determine action checks
  completeness; an event triggers the hand-over to standard article
  maintenance. Level A if the hand-over uses a released API; Level B if it
  must call a classic function through a wrapper.
- **Purchasing approvals.** A requisition approval BO with draft,
  status-dependent feature control and business events; the approved event
  triggers creation of the standard purchase requisition through
  `I_PurchaseRequisitionTP`.
- **Supply-chain exception cockpit.** A non-draft BO over alert tables fed
  by a background job (for example from IBP or CDC-based delta extraction);
  planners work through alerts with actions; a Web API binding lets an
  external planning tool acknowledge alerts.

These are worked out in [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md).

## 21. Hands-on exercises

1. Install the RAP100 sample (SRC-RAP-018) or use the generator to create a
   managed, draft-enabled BO from a one-table data model. Identify every
   object of the layer table in section 4.2.
2. Set breakpoints in a determination on modify, a validation and (if
   present) `save_modified`. Change a field in the Fiori preview and press
   Save. Write down the order in which the breakpoints are reached.
3. Add an `UPDATE` statement on any custom table to a validation. Run the
   app and analyse the resulting runtime error.
4. Draw the save sequence from memory and compare it with section 5.2.

## 22. Exercises with reference solutions

**Exercise 1.** A team must build a Fiori app over custom tables that are
also updated by an existing function module `Z_ORDER_POST`, which uses
`CALL FUNCTION ... IN UPDATE TASK` and its own internal checks. The app must
support draft. Which implementation type do you choose?

*Solution.* Managed with unmanaged save. The framework provides buffer,
locking and draft; `save_modified` calls the existing function module in the
late save phase, where update-task calls are allowed. Unmanaged is not
needed because the function module has no interaction-phase buffer that the
UI must use. If `Z_ORDER_POST` is classic code and the BO is ABAP Cloud, the
call goes through a released wrapper (Level B).

**Exercise 2.** A validation must check a value against a remote system by
synchronous RFC. Is that allowed?

*Solution.* Validations run in the early save (`check_before_save`), where
synchronous RFC for reading is allowed; RFC is forbidden in the late save
(SRC-RAP-015). Consider the latency and availability impact on every save,
and prefer caching or an asynchronous design for high-volume BOs.

**Exercise 3.** `COMMIT ENTITIES` returns `sy-subrc = 4`. What happened and
what must the caller do?

*Solution.* The early save failed (a validation or `check_before_save` set
`failed`). The transaction is back in the interaction phase; the buffer
still holds the changes. The caller reads `failed`/`reported`, then either
corrects the data and commits again or discards with `ROLLBACK ENTITIES`.

**Exercise 4.** Name two things the managed framework does that you would
have to code yourself in an unmanaged BO.

*Solution.* Any two of: the transactional buffer for create, update, delete
and read; persistence to the tables; lock handling through the lock master;
ETag comparison; managed UUID numbering.

## 23. Interview questions and answers

1. **What are the three parts of a RAP business object?**
   Data model (CDS composition tree), behavior (BDEF and behavior pool) and
   business service (service definition and binding).
2. **What is the transactional buffer?**
   The in-memory state of all instances changed, created, deleted or locked
   in the current RAP transaction. Reads see it; it is persisted only in the
   late save phase.
3. **Who owns the buffer in managed and in unmanaged BOs?**
   Managed: the framework - you access it with EML. Unmanaged: your handler
   implementation.
4. **Explain the point of no return.**
   The boundary between early save (finalize, check before save) and late
   save (adjust numbers, save, cleanup). Before it, errors return the
   transaction to the user; after it, the data must be saved and failures
   are technical errors.
5. **Where may you call a BAPI that uses update-task function modules?**
   Only in the late save, in `save` or `save_modified`. A test run without
   posting can be done earlier, for example in a validation.
6. **What is the difference between "managed with additional save" and
   "managed with unmanaged save"?**
   With additional save, the framework still writes the persistent tables
   and your `save_modified` adds extra work. With unmanaged save, the
   framework writes nothing and your `save_modified` does all persistence.
7. **Why must handler methods be mass-enabled?**
   The runtime calls each handler once with all affected instances of a
   request; EML consumers and Fiori mass actions send many keys at once.
8. **What does `IN LOCAL MODE` do?**
   It executes EML on the BO's own behavior without feature control,
   authorization checks and prechecks, for internal follow-up changes.
9. **How do read and modify authorization differ in RAP?**
   Read authorization is enforced by CDS access control on the view
   entities; modify authorization by authorization control declared in the
   BDEF and implemented in handler methods.
10. **What does `COMMIT ENTITIES` do and where is it forbidden?**
    It triggers the save sequence and an implicit `COMMIT WORK`. It is
    forbidden inside behavior implementations and anywhere RAP is the
    transaction owner.
11. **Why would you add a BO interface layer?**
    To give consumers a stable, releasable contract that hides internal
    changes to the base BO, and to control what other components may do.
12. **How does RAP relate to Clean Core?**
    RAP built with ABAP for Cloud Development on released APIs is Level A;
    if it calls classic APIs through released wrappers the solution is
    Level B.

## 24. Mastery checklist

- [ ] I can list the repository objects of a RAP BO by layer.
- [ ] I can choose and justify an implementation type.
- [ ] I can draw the save sequence with all saver methods and the point of no return.
- [ ] I know which operations are allowed in which phase.
- [ ] I can explain why `COMMIT WORK` is forbidden in behavior implementations.
- [ ] I can explain the roles of DCL and authorization control.
- [ ] I can place RAP relative to BOPF, SEGW and CAP.

## 25. Related topics

- [SAP-RAP-MANAGED-001 - Managed business objects](02-managed-business-objects.md)
- [SAP-RAP-BEHAVIOR-001 - Behavior implementation](03-behavior-implementation.md)
- [SAP-RAP-DRAFT-001 - Draft handling](04-draft-handling.md)
- [SAP-RAP-EML-001 - Entity Manipulation Language](05-eml.md)
- [SAP-RAP-UNMANAGED-001 - Unmanaged BOs and legacy wrapping](06-unmanaged-and-legacy-wrapping.md)
- [SAP-RAP-EVENTS-001 - Business events](07-business-events.md)
- [SAP-RAP-ODATA-001 - OData V4 and Fiori elements](08-odata-v4-and-fiori-elements.md)
- [SAP-RAP-PROJECTS-001 - Enterprise RAP projects](09-rap-enterprise-projects.md)
- [SAP-RAP-TESTING-001 - Testing RAP BOs](10-rap-testing.md)
- [SAP-CLOUD-MODEL-001 - ABAP Cloud development model](../04-ABAP-Cloud/01-abap-cloud-development-model.md)

## 26. Official documentation and references

- SRC-RAP-001 - SAP Help, ABAP RESTful Application Programming Model (development guide).
- SRC-RAP-009 - ABAP Keyword Documentation, ABAP RAP Business Objects.
- SRC-RAP-010 - ABAP Keyword Documentation, ABAP for RAP Business Objects.
- SRC-RAP-011 - ABAP Keyword Documentation 8.16, BDEF header.
- SRC-RAP-015 - SAP-samples ABAP cheat sheet, ABAP EML (save sequence, phase rules).
- SRC-RAP-016 - SAP-samples ABAP cheat sheet, RAP BDL.
- SRC-RAP-018, SRC-RAP-020 - RAP100 workshop and flight reference scenario (GitHub).
- SRC-RAP-006 - SAP Help, Service Binding.
- SRC-CC-001 - ABAP Extensibility Guide (Clean Core Levels A-D).

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for architecture, phases and phase rules (keyword docs and SAP cheat sheets read in full); medium for release-specific details |
| Verified against | SRC-RAP-001, SRC-RAP-009, SRC-RAP-010, SRC-RAP-011, SRC-RAP-015, SRC-RAP-016 |
| Not verified | Minimum release per feature; availability of `CL_ABAP_BEHAVIOR_SAVER_FAILED` in every on-premise release; exact `CL_ABAP_BEHV_AUX` signature. No code was executed or syntax-checked. |
