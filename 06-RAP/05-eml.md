---
id: SAP-RAP-EML-001
title: ABAP Entity Manipulation Language (EML)
domain: RAP
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-RAP-MANAGED-001
related_topics:
  - SAP-RAP-ODATA-001
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-MANAGED-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-DRAFT-001
  - SAP-RAP-UNMANAGED-001
  - SAP-RAP-EVENTS-001
  - SAP-RAP-TESTING-001
  - SAP-RAP-PROJECTS-001
  - SAP-CLOUD-MODEL-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Core EML with ABAP Platform 7.54+; PRIVILEGED, GET PERMISSIONS and newer forms: requires_verification per release"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 10
tags: [rap, eml, read-entities, modify-entities, commit-entities, rollback-entities, local-mode, privileged, derived-types, deep-create, convert-key, released-bo-interface]
aliases: [Entity Manipulation Language, ABAP EML, READ ENTITIES, MODIFY ENTITIES, COMMIT ENTITIES]
sources: [SRC-RAP-015, SRC-RAP-012, SRC-RAP-010, SRC-RAP-009, SRC-RAP-024, SRC-RAP-013, SRC-RAP-018]
---

# ABAP Entity Manipulation Language (EML)

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 10 hours (at 10 h/week: 1 week) |
| Market relevance | High - EML is how ABAP code reads and changes RAP BOs, including SAP's released BO interfaces that replace BAPIs in ABAP Cloud. |
| Future relevance | High - every new SAP transactional API for ABAP Cloud is a RAP BO consumed through EML. |
| Clean Core relevance | Level A when used against your own BOs or SAP's released BO interfaces. |
| Products and releases | S/4HANA 2022+, S/4HANA Cloud Public Edition, BTP ABAP environment |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

ABAP EML (Entity Manipulation Language) is the part of the ABAP language
that operates on RAP business objects. It has three jobs:

1. **Inside a behavior pool**, EML is how handler methods read and change
   their own BO - usually `IN LOCAL MODE`.
2. **Outside RAP** (a class, a background job, an event handler, a test),
   EML is how you consume any RAP BO: create, update, delete, execute
   actions, read, and then persist with `COMMIT ENTITIES`.
3. **In ABAP Cloud**, EML against SAP's **released BO interfaces** (for
   example `I_PurchaseRequisitionTP`) replaces the BAPIs you used in classic
   ABAP. SAP's purchase requisition tutorial shows exactly that replacement
   (SRC-RAP-024).

The key statements are `READ ENTITIES`, `MODIFY ENTITIES`, `COMMIT
ENTITIES`, `ROLLBACK ENTITIES`, `SET LOCKS`, `GET PERMISSIONS` and `RAISE
ENTITY EVENT`. All of them work with **derived types** generated from the
BDEF - typed tables such as `TABLE FOR CREATE` and response structures such
as `RESPONSE FOR FAILED` (SRC-RAP-009). This module covers syntax forms,
component groups, response handling, commit variants including late
numbering, local and privileged mode, and the rules for consuming BOs from
outside RAP. The complete consumer example is
[`zcl_pra_eml_demo.abap`](../30-Code-Examples/rap/zcl_pra_eml_demo.abap).

## 2. Learning objectives

After this module you can:

- Write `READ ENTITIES` and `MODIFY ENTITIES` in short, long and dynamic
  form, including read-by-association and deep create.
- Use `%cid`, `%cid_ref`, `%tky`, `%control`, `%param` and `%target`
  correctly.
- Evaluate `mapped`, `failed` and `reported` (early and late) and react to
  `COMMIT ENTITIES` return codes.
- Handle late numbering on the consumer side with `CONVERT KEY`.
- Explain and use `IN LOCAL MODE`, `PRIVILEGED` and `AUGMENTING`.
- Consume a released SAP BO interface with EML inside a RAP transaction and
  outside one.

## 3. Prerequisites

- [SAP-RAP-MANAGED-001](02-managed-business-objects.md) - BO structure,
  numbering.
- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md) - transactional
  buffer and phases.
- Constructor expressions (`VALUE`, `CORRESPONDING`, `FOR`).

## 4. Conceptual explanation

### 4.1 Derived types

Every BDEF generates types you can use in declarations
(SRC-RAP-009, SRC-RAP-015):

| Derived type | Use |
| --- | --- |
| `TABLE FOR CREATE bdef\\Entity` | Input for create |
| `TABLE FOR CREATE bdef\\Entity\_Assoc` | Input for create-by-association |
| `TABLE FOR UPDATE bdef\\Entity` | Input for update |
| `TABLE FOR DELETE bdef\\Entity` | Input for delete |
| `TABLE FOR ACTION IMPORT bdef\\Entity~action` | Action input |
| `TABLE FOR ACTION RESULT bdef\\Entity~action` | Action result |
| `TABLE FOR READ IMPORT` / `TABLE FOR READ RESULT` | Read input and result |
| `TABLE FOR EVENT bdef~event` | Event payload |
| `RESPONSE FOR MAPPED [EARLY|LATE] bdef` | Mapped response |
| `RESPONSE FOR FAILED [EARLY|LATE] bdef` | Failed response |
| `RESPONSE FOR REPORTED [EARLY|LATE] bdef` | Reported response |

Early responses belong to the interaction phase; late responses to the
save sequence (for example `RESPONSE FOR REPORTED LATE` in tests of saver
methods - see [SAP-RAP-TESTING-001](10-rap-testing.md)).

### 4.2 Important component groups

| Component | Meaning |
| --- | --- |
| `%cid` | Content ID: a consumer-chosen string identifying an instance that is created in the same request |
| `%cid_ref` | Reference to a `%cid` - for example for create-by-association or actions on just-created instances |
| `%key`, `%tky` | Key, and transactional key (key + `%is_draft` + `%pid`) |
| `%pid`, `%tmp` | Preliminary ID and temporary key with late numbering |
| `%control` | Flags (`if_abap_behv=>mk-on`) for provided fields (modify) or requested fields (read) |
| `%data` | All data fields as a structure |
| `%param` | Action/function parameter (input) or result (output) |
| `%target` | Child instances in create-by-association |
| `%msg`, `%element`, `%fail-cause` | Message, field target, failure cause |

`AUTO FILL CID` lets the runtime generate content IDs; you then cannot
reference them yourself (SRC-RAP-015).

### 4.3 READ ENTITIES

Read always sees the transactional buffer first, then the database. Forms:

- **Long form**: `READ ENTITIES OF bdef ENTITY e1 ... ENTITY e2 ...` -
  several entities and reads in one statement.
- **Short form**: `READ ENTITY bdef\\Entity ...` - one entity.
- **Dynamic form**: `READ ENTITIES OPERATIONS op_tab ...` - entity and
  operation decided at runtime.

Field selection: `FIELDS ( a b c ) WITH keys`, `ALL FIELDS WITH keys` or
`FROM keys` (then `%control` in the input decides the fields). Read by
association: `ENTITY Request BY \_Item FIELDS ( ... ) WITH keys RESULT
items LINK links`. The `LINK` table maps source to target instances.

### 4.4 MODIFY ENTITIES

Operations: `CREATE`, `CREATE BY \_Assoc`, `UPDATE`, `DELETE`, `EXECUTE
action`. Field provisioning: `FIELDS ( ... ) WITH`, `SET FIELDS WITH`
(derives `%control` from non-initial values) or `FROM` (explicit
`%control`).

**Deep create** - a header with items in one statement - links children to
the parent with `%cid_ref` and puts children into `%target`.

### 4.5 Responses

| Response | Contains | Typical consumer reaction |
| --- | --- | --- |
| `MAPPED` | For each created instance: `%cid` to key (or `%pid` with late numbering) | Remember keys for later operations |
| `FAILED` | Instances that could not be processed, with `%fail-cause` | Stop, roll back or correct |
| `REPORTED` | Messages (`%msg`), optionally with `%element` and `%tky` | Show or log |

> **SAP official:** EML statements do not set `sy-subrc` for business
> errors; responses carry the result. `COMMIT ENTITIES` is the exception:
> `sy-subrc = 4` signals a failed early save; with late-save failure
> support, `sy-subrc = 8` signals a late failure that requires `ROLLBACK
> ENTITIES` (SRC-RAP-015).

### 4.6 COMMIT ENTITIES and ROLLBACK ENTITIES

`COMMIT ENTITIES` triggers the save sequence of all BOs changed in the
current transaction and implicitly executes `COMMIT WORK`
(SRC-RAP-015). Forms:

| Form | Syntax | Use |
| --- | --- | --- |
| Plain | `COMMIT ENTITIES.` | When you do not need save-sequence responses |
| Short with responses | `COMMIT ENTITIES RESPONSES FAILED f REPORTED r.` | Responses of all BOs in generic tables |
| Long | `COMMIT ENTITIES RESPONSE OF bdef FAILED f REPORTED r.` | Typed responses of one BO |
| Dynamic | `COMMIT ENTITIES RESPONSES OF dyn_tab.` | BOs decided at runtime |
| With key conversion | `COMMIT ENTITIES BEGIN ... CONVERT KEY OF bdef FROM pid TO key ... COMMIT ENTITIES END.` | Late numbering: get final keys |
| Simulation | `COMMIT ENTITIES IN SIMULATION MODE ...` | Run only the early save (checks) without saving |

> **Technical restriction:** `COMMIT ENTITIES` must not be used inside
> behavior implementations or wherever RAP is the transaction owner
> (handlers, savers, local event handlers). There RAP commits for you
> (SRC-RAP-015, SRC-RAP-013).

`COMMIT WORK` also triggers the save sequence, but errors then cause a
runtime error instead of responses - always prefer `COMMIT ENTITIES` in
consumer code (SRC-RAP-015). `ROLLBACK ENTITIES` discards the
transactional buffer (and has the effect of `ROLLBACK WORK`).

### 4.7 IN LOCAL MODE, PRIVILEGED, AUGMENTING

- **`IN LOCAL MODE`** - only allowed in the behavior pool of the BO itself.
  Skips feature control, authorization checks and prechecks for internal
  follow-up changes (SRC-RAP-015).
- **`PRIVILEGED`** - for consuming *another* BO without authorization
  checks, for example a technical update the user is not authorized for
  directly. Allowed only if that BO is defined `with privileged mode`.
  Forms: `MODIFY ENTITIES OF bdef PRIVILEGED ...`, `READ ENTITIES OF bdef
  PRIVILEGED ...`, also `FORWARDING PRIVILEGED` and with `GET PERMISSIONS`
  (SRC-RAP-012).
- **`AUGMENTING`** - in projection behavior implementations: enrich the
  request with additional changes (for example defaulting fields of a
  projection-specific UI) with `MODIFY AUGMENTING ENTITY ... RELATING TO
  ... BY ...` (SRC-RAP-015).

> **SAP official:** Inside a behavior implementation, EML on an external BO
> without `PRIVILEGED` or `FORWARDING PRIVILEGED` produces a syntax warning
> that can be suppressed with the pragma `##NO_PRIVILEGED` (SRC-RAP-012). The
> warning exists to make you decide consciously whether the user's own
> authorizations should apply.

### 4.8 Consumption contexts

| Context | Commit? | Notes |
| --- | --- | --- |
| Behavior pool of the same BO | Never | Use `IN LOCAL MODE` |
| Behavior pool of another BO (cross-BO) | Never | The calling BO's save sequence also saves the called BO; use `PRIVILEGED` consciously |
| Class run from ADT, report-like class, background job | Yes, `COMMIT ENTITIES` | You are the transaction owner |
| Local event handler | No `COMMIT ENTITIES`; call `cl_abap_tx=>save( )` before database changes | RAP is the transaction owner (SRC-RAP-013) |
| ABAP Unit test | `COMMIT ENTITIES` with test doubles, `ROLLBACK ENTITIES` in teardown | See module 10 |

## 5. Internal working and architecture

### 5.1 One transaction, many BOs

EML statements without a commit accumulate changes in the transactional
buffers of all touched BOs. `COMMIT ENTITIES` runs the save sequence of
each BO: all early saves first, and only if all succeed, the late saves.
This gives one logical unit of work across BOs - for example your PRA
request and SAP's purchase requisition in the same LUW.

### 5.2 Cross-BO calls from a behavior pool

SAP's purchase requisition tutorial (SRC-RAP-024) shows the pattern for
calling a released BO interface from your own BO:

1. In an action of your BO, call `MODIFY ENTITIES OF
   i_purchaserequisitiontp ... CREATE ... CREATE BY
   \_purchaserequisitionitem ...`. The released BO uses late numbering,
   so you only get `%pid` values in `mapped`.
2. Keep the `%pid` values in a static attribute of a local class.
3. In `save_modified` of your BO (late save) use `CONVERT KEY OF
   i_purchaserequisitiontp FROM pid TO DATA(key)` to get the final
   requisition number and store it in your own table.
4. You never commit; the RAP runtime commits both BOs.

This replaces the "wrapper around `BAPI_PR_CREATE`" approach and lets the BO
return to `strict ( 2 )` (SRC-RAP-024). See
[SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md).

### 5.3 Phase checks

Because EML runs inside the controlled SAP LUW, the same phase rules apply:
`MODIFY ENTITIES` in a validation is forbidden (validations must not
change data), and any EML modify in the late save is forbidden. A
read-only `READ ENTITIES` is allowed in all phases.

## 6. Business use cases

- Mass changes: a background class that closes all requests older than 90
  days through an action, so all business rules run.
- Integration inbound: an API class that receives data from a third-party
  system and creates BO instances through EML.
- Process automation: an event handler that creates a purchase requisition
  in SAP through `I_PurchaseRequisitionTP` when a custom request is
  approved.
- Data migration into custom RAP BOs with all validations.

## 7. Technical use cases

- Handler-internal reads and writes (`IN LOCAL MODE`).
- Unit and integration tests.
- Calling SAP released BO interfaces instead of BAPIs.
- Simulating saves (`IN SIMULATION MODE`) for check-only APIs.

## 8. Step-by-step implementation

1. Find the BO: your own BDEF, or a released BO interface (search
   `I_*TP` in the released objects of your system or SAP's API catalog).
2. Read its BDEF: entities, aliases, operations, actions, numbering,
   whether it has `with privileged mode`.
3. Declare input tables with derived types or inline with `VALUE #( )`.
4. Write `MODIFY ENTITIES` with `MAPPED`, `FAILED`, `REPORTED`.
5. Check `failed`; on errors log `reported` and `ROLLBACK ENTITIES`.
6. If you own the transaction: `COMMIT ENTITIES` with responses; check
   `sy-subrc`; on late numbering use the `BEGIN ... CONVERT KEY ... END`
   form.
7. Read back what you need.

## 9. Code examples

### 9.1 Deep create, commit and read back

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | BDEF `ZR_PRA_REQUEST` and its behavior pool |
| Required released APIs | `IF_OO_ADT_CLASSRUN` |
| Clean Core | Level A |
| Known limitations | Excerpt of the demo class; sample values may not exist in your system. |
| Verification | Illustrative or pseudocode |

```abap
MODIFY ENTITIES OF zr_pra_request
  ENTITY Request
    CREATE FIELDS ( Description CompanyCode CurrencyCode )
    WITH VALUE #( ( %cid = 'REQ_1' Description = 'Shelf labels for store 0042'
                    CompanyCode = '1010' CurrencyCode = 'EUR' ) )
    CREATE BY \_Item
    FIELDS ( Product Quantity OrderUnit NetPrice CurrencyCode )
    WITH VALUE #( ( %cid_ref = 'REQ_1'
                    %target  = VALUE #( ( %cid = 'ITM_1' Product = 'TG11' Quantity = 50
                                          OrderUnit = 'PC' NetPrice = '0.80'
                                          CurrencyCode = 'EUR' ) ) ) )
  MAPPED   DATA(mapped)
  FAILED   DATA(failed)
  REPORTED DATA(reported).

IF failed IS NOT INITIAL.
  ROLLBACK ENTITIES.
  RETURN.
ENDIF.

DATA(request_key) = mapped-request[ 1 ]-%tky.   " UUID known: managed early numbering

COMMIT ENTITIES
  RESPONSE OF zr_pra_request
    FAILED   DATA(commit_failed)
    REPORTED DATA(commit_reported).

IF sy-subrc <> 0.          " 4: early save failed (validation), 8: late failure
  ROLLBACK ENTITIES.
  RETURN.
ENDIF.

READ ENTITIES OF zr_pra_request
  ENTITY Request
    FIELDS ( RequestID OverallStatus TotalAmount ) WITH VALUE #( ( %tky = request_key ) )
  RESULT DATA(requests)
  ENTITY Request BY \_Item
    ALL FIELDS WITH VALUE #( ( %tky = request_key ) )
  RESULT DATA(items)
  LINK DATA(links).
```

Full class: [`zcl_pra_eml_demo.abap`](../30-Code-Examples/rap/zcl_pra_eml_demo.abap).

### 9.2 Action with result, delete, and the FROM form with %control

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | BDEF `ZR_PRA_REQUEST` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | `request_key` and `item_key` assumed from earlier statements. |
| Verification | Illustrative or pseudocode |

```abap
" Action with parameter and result
MODIFY ENTITIES OF zr_pra_request
  ENTITY Request
    EXECUTE approve
    FROM VALUE #( ( %tky = request_key %param-ApprovalComment = 'Budget ok' ) )
  RESULT DATA(approve_result)
  FAILED DATA(failed)
  REPORTED DATA(reported).

" Update with explicit %control (FROM form)
DATA updates TYPE TABLE FOR UPDATE zr_pra_request\\Item.
updates = VALUE #( ( %tky     = item_key
                     Quantity = 60
                     %control = VALUE #( Quantity = if_abap_behv=>mk-on ) ) ).

MODIFY ENTITIES OF zr_pra_request
  ENTITY Item UPDATE FROM updates
  ENTITY Item DELETE FROM VALUE #( ( %tky = other_item_key ) )
  FAILED failed
  REPORTED reported.

IF failed IS INITIAL.
  COMMIT ENTITIES RESPONSES FAILED DATA(c_failed) REPORTED DATA(c_reported).
ENDIF.
```

### 9.3 Late numbering on the consumer side

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | Requires target-system verification |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | A BO with late numbering (for example a variant of PRA as in module 02, section 9.3) |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Syntax of `CONVERT KEY` follows SRC-RAP-015 and SRC-RAP-024; the result type is the key structure of the entity. |
| Verification | Illustrative or pseudocode |

```abap
MODIFY ENTITIES OF zr_pra_request_ln
  ENTITY Request
    CREATE FIELDS ( Description ) WITH VALUE #( ( %cid = 'C1' Description = 'Late' ) )
  MAPPED DATA(mapped).

" Only a preliminary ID exists now
DATA(pid) = mapped-request[ 1 ]-%pid.

COMMIT ENTITIES BEGIN
  RESPONSE OF zr_pra_request_ln FAILED DATA(failed) REPORTED DATA(reported).

IF sy-subrc = 0.
  CONVERT KEY OF zr_pra_request_ln FROM pid TO DATA(final_key).
  " final_key-RequestID now holds the number drawn in adjust_numbers
ENDIF.

COMMIT ENTITIES END.
```

### 9.4 Consuming a released SAP BO interface inside your own BO

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or Private Cloud, S/4HANA Cloud Public Edition |
| Target release | S/4HANA 2022+ (released BO interface availability per release: verify) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud |
| Required objects | Own BO with action `createPurchRqn` and `with additional save` or `with unmanaged save`; static buffer class `lcl_pr_buffer` |
| Required released APIs | `I_PurchaseRequisitionTP` (released BO interface, late numbering) |
| Clean Core | Level A |
| Known limitations | Pattern from SAP's tutorial (SRC-RAP-024); field names of `I_PurchaseRequisitionTP` and its item entity must be checked in the target system's BDEF; authorization defaults come from the API's state (SRC-RAP-024). |
| Verification | Requires target-system verification |

```abap
" In the action handler (interaction phase):
MODIFY ENTITIES OF i_purchaserequisitiontp
  ENTITY purchaserequisition
    CREATE FIELDS ( purchaserequisitiontype )
    WITH VALUE #( ( %cid = 'PR1' purchaserequisitiontype = 'NB' ) )
    CREATE BY \_purchaserequisitionitem
    FIELDS ( material plant purchasinggroup requestedquantity baseunit )
    WITH VALUE #( ( %cid_ref = 'PR1'
                    %target  = VALUE #( ( %cid = 'PR1_I1'
                                          material = 'TG11' plant = '1010'
                                          purchasinggroup = '001'
                                          requestedquantity = 50 baseunit = 'PC' ) ) ) )
  MAPPED DATA(pr_mapped)
  FAILED DATA(pr_failed)
  REPORTED DATA(pr_reported).

" Released BO uses late numbering: remember the preliminary ID.
lcl_pr_buffer=>pids = VALUE #( BASE lcl_pr_buffer=>pids
  FOR m IN pr_mapped-purchaserequisition ( request_key = key-%tky-RequestUUID pid = m-%pid ) ).

" In save_modified of your saver (late save):
LOOP AT lcl_pr_buffer=>pids INTO DATA(entry).
  CONVERT KEY OF i_purchaserequisitiontp FROM entry-pid TO DATA(pr_key).
  " store pr_key-purchaserequisition in your own table
ENDLOOP.
```

### 9.5 Privileged access and local mode side by side

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | Requires target-system verification (PRIVILEGED) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | Own BO `ZR_PRA_REQUEST`; another BO `ZR_PRA_BUDGET` defined `with privileged mode` (hypothetical) |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | `ZR_PRA_BUDGET` is a hypothetical example BO. |
| Verification | Illustrative or pseudocode |

```abap
" Own BO, inside its behavior pool: no checks for internal follow-up changes
MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
  ENTITY Request UPDATE FIELDS ( TotalAmount ) WITH totals.

" Another BO: reserve budget even though the requester has no budget
" authorization - a conscious, documented decision.
MODIFY ENTITIES OF zr_pra_budget PRIVILEGED
  ENTITY Budget
    EXECUTE reserve FROM VALUE #( ( %key-BudgetID = budget_id
                                    %param-Amount = total ) )
  FAILED DATA(budget_failed)
  REPORTED DATA(budget_reported).
```

## 10. Explanation of the code

- **9.1**: `%cid` names the header, `%cid_ref` connects the items, `%target`
  holds the items. `mapped` gives the UUID immediately (managed early
  numbering). The long-form `COMMIT ENTITIES RESPONSE OF` returns typed
  responses for this BO. The read uses two `ENTITY` clauses in one
  statement and a `LINK` table.
- **9.2**: the `FROM` form needs `%control`; without it the update changes
  nothing. Several operations on different entities can be combined in one
  `MODIFY`.
- **9.3**: with late numbering only `%pid` is known; `CONVERT KEY` is valid
  only between `COMMIT ENTITIES BEGIN` and `END`, after the late save has
  assigned numbers.
- **9.4**: cross-BO EML in the interaction phase, key conversion in the late
  save - no commit in your code. This is the Clean Core Level A replacement
  for a BAPI wrapper.
- **9.5**: `IN LOCAL MODE` for your own BO; `PRIVILEGED` for another BO that
  allows it.

## 11. Diagrams

### 11.1 EML consumer transaction

```mermaid
sequenceDiagram
  participant P as Consumer class
  participant BO as PRA BO (buffer)
  participant PR as I_PurchaseRequisitionTP (buffer)
  participant RT as RAP runtime
  participant DB as Database
  P->>BO: MODIFY ENTITIES (create request + items)
  BO-->>P: MAPPED, FAILED, REPORTED
  P->>BO: MODIFY ENTITIES EXECUTE submit
  P->>RT: COMMIT ENTITIES
  RT->>BO: early save (determinations, validations)
  alt early save failed
    RT-->>P: sy-subrc = 4, FAILED/REPORTED
    P->>RT: ROLLBACK ENTITIES
  else ok
    RT->>BO: late save
    RT->>DB: write, COMMIT WORK
    RT-->>P: sy-subrc = 0
  end
```

### 11.2 Where which EML variant belongs

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A{Where does the code run?}
  A -- behavior pool of the same BO --> L[EML IN LOCAL MODE, no commit]
  A -- behavior pool, other BO --> X{Should the user's authorization apply?}
  X -- yes --> N[EML normal, pragma ##NO_PRIVILEGED documented]
  X -- no, technical follow-up --> PV[EML PRIVILEGED, BO must allow it]
  A -- class, job, API outside RAP --> C[EML + COMMIT ENTITIES with responses]
  A -- local event handler --> E[EML + cl_abap_tx=>save, no COMMIT ENTITIES]
  A -- ABAP Unit test --> T[EML + test doubles, ROLLBACK ENTITIES in teardown]
```

## 12. Best practices

- Always request `FAILED` and `REPORTED` and evaluate them.
- Use `COMMIT ENTITIES` (not `COMMIT WORK`) in consumer code and check
  `sy-subrc`.
- Prefer the long form with explicit entity aliases for readability.
- Use `FIELDS ( ... ) WITH` for clarity; use `FROM` with `%control` only when
  the field list is dynamic.
- Batch operations: one `MODIFY` with many instances is far cheaper than
  many `MODIFY` statements in a loop.
- Wrap EML calls to SAP's released BO interfaces in a small adapter class
  of your own so that API changes are absorbed in one place.

## 13. Common mistakes

- Ignoring `failed` after `MODIFY` and committing anyway - the commit then
  saves partial data or fails later with less information.
- `FROM` form without `%control` - nothing happens and no error is raised.
- `COMMIT ENTITIES` inside a handler or event handler - runtime error.
- Reusing the same `%cid` for two instances in one request.
- Expecting final keys after `MODIFY` on a late-numbering BO.
- Calling EML on another BO inside a validation to *change* it - forbidden.

## 14. Anti-patterns

- **EML in a loop** with one instance per statement.
- **Direct table updates to "speed up"** a RAP BO's data, bypassing
  determinations, validations, events and locks.
- **Blanket `PRIVILEGED`** to get around authorization errors during
  development.
- **Commit per instance** in mass processing: use packages of a sensible
  size (for example a few hundred instances per commit) instead of one
  commit per row or one huge commit.

## 15. Performance considerations

- EML reads go through the buffer and the CDS view; for large analytical
  reads use CDS/ABAP SQL directly (read-only), not EML.
- `ALL FIELDS` reads everything, including long text fields; select only
  needed fields in hot paths.
- Package mass changes; each `COMMIT ENTITIES` runs the full save sequence.
- Cross-BO transactions lock instances in every involved BO; keep them
  short.

## 16. Security considerations

- EML from outside the BO runs with the user's authorizations (authorization
  control and DCL) unless `PRIVILEGED` is used.
- `IN LOCAL MODE` is restricted to the BO's own behavior pool, so external
  code cannot bypass checks with it.
- Document every `PRIVILEGED` call and every `##NO_PRIVILEGED` pragma with a
  reason; they are review hot spots.

## 17. Testing strategies

- EML is the natural language of RAP integration tests: arrange data with
  `MODIFY`, act with `EXECUTE`, assert with `READ`.
- Use the mock EML API (`CL_BOTD_MOCKEMLAPI_BO_TEST_ENV`) to test consumer
  code without the real BO (module 10).
- Always `ROLLBACK ENTITIES` in `teardown`.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Nothing changed, no error | `%control` not set (FROM form) or wrong field list |
| `failed` with cause unauthorized | Authorization control or DCL; check user roles |
| `failed` with cause locked | Another session (or a draft) holds the lock |
| Runtime error at `COMMIT ENTITIES` | Called inside RAP; or a late-save failure without late-failure handling |
| Final key missing | Late numbering - use `COMMIT ENTITIES BEGIN ... CONVERT KEY ... END` |

## 19. Alternatives and trade-offs

| Need | EML | Alternative |
| --- | --- | --- |
| Change RAP BO data | Yes - only correct way | Direct SQL: bypasses all logic |
| Change classic SAP data (no released BO) | Not possible | Released classic API through a wrapper (Level B) |
| Read large volumes for reporting | Possible, slower | CDS view entities, ABAP SQL |
| Call from outside the system | No | OData Web API binding of the same BO |

## 20. Real-world enterprise scenarios

- **Approved request to SAP requisition.** The PRA approve event handler
  creates a purchase requisition through `I_PurchaseRequisitionTP`.
- **Store master data upload.** A class reads a CSV upload, creates
  enrichment BO instances in packages of 500 and commits each package with
  responses, logging failures per row.
- **IBP exception feed.** A background job reads delta records (for example
  from a CDC-based extraction) and creates or updates alert instances of the
  exception cockpit BO with EML so that status determinations run.

## 21. Hands-on exercises

1. Run the demo class and then extend it: create three requests in one
   `MODIFY` and evaluate `mapped` for each `%cid`.
2. Write a class that approves all submitted requests of company code 1010
   with one `EXECUTE approve`, committing in packages of 100.
3. Provoke a validation error and print all messages from `commit_reported`
   with their entity and key.
4. Look up `I_PurchaseRequisitionTP` in your system's released objects,
   read its BDEF and list its entities, actions and numbering.

## 22. Exercises with reference solutions

**Exercise 1.** You call `MODIFY ENTITIES ... UPDATE FROM updates` but the
data does not change and `failed` is empty. Why?

*Solution.* With the `FROM` form, `%control` decides which fields are
provided. If `%control` is initial, no field is updated.

**Exercise 2.** Where may a local event handler persist changes it makes
through EML?

*Solution.* It must not call `COMMIT ENTITIES`; it switches to the save
phase with `cl_abap_tx=>save( )` before database changes, and RAP commits
(SRC-RAP-013).

**Exercise 3.** `COMMIT ENTITIES` returns `sy-subrc = 4`. Is the buffer
empty?

*Solution.* No. The early save failed and the transaction returns to the
interaction phase; the buffer still contains the changes. Correct them or
`ROLLBACK ENTITIES`.

**Exercise 4.** Why does SAP's tutorial store `%pid` values in a static
buffer?

*Solution.* `I_PurchaseRequisitionTP` uses late numbering. The final number
is known only in the late save, where `save_modified` converts the stored
`%pid` values with `CONVERT KEY` (SRC-RAP-024).

## 23. Interview questions and answers

1. **What is EML?**
   The ABAP language part for reading and modifying RAP BOs and controlling
   their transactions.
2. **What are `%cid` and `%cid_ref`?**
   A consumer-assigned content ID for a new instance, and a reference to it
   in the same request (for example for child creation).
3. **Explain `mapped`, `failed`, `reported`.**
   New keys, failed instances with causes, and messages.
4. **Difference between `COMMIT ENTITIES` and `COMMIT WORK` for RAP?**
   Both trigger the save sequence; `COMMIT ENTITIES` returns responses and
   `sy-subrc`, `COMMIT WORK` dumps on save errors.
5. **When is `CONVERT KEY` needed?**
   With late numbering, to turn preliminary IDs into final keys between
   `COMMIT ENTITIES BEGIN` and `END`.
6. **What does `IN LOCAL MODE` skip?**
   Feature control, authorization checks and prechecks; only allowed inside
   the BO's own behavior pool.
7. **What is `PRIVILEGED` EML?**
   EML that skips authorization checks of another BO; only possible if that
   BO declares `with privileged mode`.
8. **What is a deep create?**
   Creating a parent and its children in one `MODIFY` using `%cid`,
   `%cid_ref` and `%target`.
9. **Can you use `COMMIT ENTITIES` in a validation?**
   No - never inside behavior implementations.
10. **How do you simulate a save?**
    `COMMIT ENTITIES IN SIMULATION MODE`, which runs only the early save.
11. **How does EML replace BAPIs in ABAP Cloud?**
    SAP releases RAP BO interfaces (for example `I_PurchaseRequisitionTP`)
    that you consume with EML instead of calling BAPIs.
12. **What does `LINK` return in a read by association?**
    A table mapping each source instance to its target instances.

## 24. Mastery checklist

- [ ] I can write all EML statements in long form without looking them up.
- [ ] I evaluate responses and commit return codes correctly.
- [ ] I handle late numbering with `CONVERT KEY`.
- [ ] I know when to use local mode, privileged mode and augmenting.
- [ ] I can consume a released SAP BO interface instead of a BAPI.

## 25. Related topics

- [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md)
- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md)
- [SAP-RAP-MANAGED-001](02-managed-business-objects.md)
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md)
- [SAP-RAP-DRAFT-001](04-draft-handling.md)
- [SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md)
- [SAP-RAP-EVENTS-001](07-business-events.md)
- [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md)
- [SAP-RAP-TESTING-001](10-rap-testing.md)
- [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)

## 26. Official documentation and references

- SRC-RAP-015 - ABAP cheat sheet, ABAP EML (read in full).
- SRC-RAP-012 - ABAP Keyword Documentation 8.16, ABAP EML PRIVILEGED.
- SRC-RAP-013 - ABAP Keyword Documentation 8.16, CL_ABAP_TX.
- SRC-RAP-009, SRC-RAP-010 - ABAP Keyword Documentation.
- SRC-RAP-024 - developers.sap.com, Replace wrapper by released API `I_PurchaseRequisitionTP`.
- SRC-RAP-018 - RAP100 workshop.

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for statement forms and rules (cheat sheet and keyword docs); medium for code assembled from them |
| Verified against | SRC-RAP-015, SRC-RAP-012, SRC-RAP-024 |
| Not verified | Field names of `I_PurchaseRequisitionTP` used in 9.4; exact dynamic EML type names; release availability of `PRIVILEGED` and `GET PERMISSIONS` on-premise. No code was executed. |
