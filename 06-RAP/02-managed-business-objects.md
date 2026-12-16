---
id: SAP-RAP-MANAGED-001
title: Building a managed RAP business object end to end
domain: RAP
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-RAP-OVERVIEW-001
  - SAP-CDS-VIEW-ENTITIES-001
related_topics:
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-DRAFT-001
  - SAP-RAP-EML-001
  - SAP-RAP-ODATA-001
  - SAP-RAP-PROJECTS-001
  - SAP-RAP-TESTING-001
  - SAP-RAP-UNMANAGED-001
  - SAP-CLOUD-MODEL-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "S/4HANA 2022 or higher on-premise/Private Cloud for the features used here (RAP100 baseline); 2023 or higher for side effects and events in the full example (RAP110 baseline)"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 10
tags: [rap, managed, business-object, numbering, late-numbering, early-numbering, etag, locking, projection, bdef]
aliases: [managed BO, managed RAP scenario, RAP numbering, RAP ETag, RAP locking]
sources: [SRC-RAP-009, SRC-RAP-010, SRC-RAP-011, SRC-RAP-015, SRC-RAP-016, SRC-RAP-018, SRC-RAP-019, SRC-RAP-020, SRC-RAP-004, SRC-RAP-006]
---

# Building a managed RAP business object end to end

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 10 hours (at 10 h/week: 1 week), including building the example |
| Market relevance | High - managed BOs are the default for new transactional development in ABAP Cloud and the core of SAP's RAP workshops. |
| Future relevance | High - the managed scenario is where SAP adds new RAP features first (events, side effects, collaborative draft). |
| Clean Core relevance | Level A - custom tables, CDS view entities and a behavior pool in ABAP for Cloud Development. |
| Products and releases | S/4HANA 2022+ (2023+ for the complete example), S/4HANA Cloud Public Edition, BTP ABAP environment |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

A managed business object is a RAP BO in which the framework owns the
transactional buffer and writes the database. You define the data model in
CDS, declare the behavior in the behavior definition (BDEF) and implement
only business logic in the behavior pool. This module builds a complete
managed BO - a **purchase requisition approval** (PRA) object with a header
and items - from the tables up to the OData V4 service, and goes deep on
the three technical decisions that every managed BO must make correctly:

1. **Numbering** - who assigns the key and when: external, managed UUID
   (internal early), unmanaged internal early, or late numbering.
2. **Concurrency control** - ETags: a local ETag per instance and, for
   draft, a total ETag on the root.
3. **Locking** - lock master on the root, lock dependent on children, and
   when you need an unmanaged lock.

All source files of the example are in
[`30-Code-Examples/rap/`](../30-Code-Examples/rap/zr_pra_request.asbdef) with
full metadata headers. They are illustrative and were not activated in an SAP
system. Modules 03 (behavior), 04 (draft), 07 (events) and 08 (UI) extend the
same example.

## 2. Learning objectives

After this module you can:

- Create the full stack of a managed, draft-enabled two-level BO in the
  right order.
- Write a correct composition tree in CDS (root with `composition`, child
  with `association to parent`).
- Choose a numbering strategy and implement each of the four variants.
- Configure ETag fields with the right `@Semantics` annotations and explain
  local versus total ETag.
- Configure locking for a composition tree and explain what the framework
  locks for you.
- Write a projection layer and a projection BDEF that exposes only part of
  the base behavior.

## 3. Prerequisites

- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md) - implementation
  types, transactional buffer, save sequence.
- [SAP-CDS-VIEW-ENTITIES-001](../05-CDS/01-cds-view-entities.md) - CDS view
  entities, associations and compositions.
- ADT with a package in a software component that uses ABAP for Cloud
  Development.

## 4. Conceptual explanation

### 4.1 The example: purchase requisition approval

Retail and wholesale companies often run an internal approval step before a
standard purchase requisition is created - for example store managers who
request shop fittings or consumables, approved by a regional manager. The
PRA object models that:

| Entity | CDS (base) | Table | Key | Key assignment |
| --- | --- | --- | --- | --- |
| Request (root) | `ZR_PRA_Request` | `ZPRA_REQ` | `RequestUUID` (16-byte UUID) | Managed UUID numbering |
| Item (child) | `ZR_PRA_Item` | `ZPRA_ITEM` | `ItemUUID` | Managed UUID numbering |

The semantic key `RequestID` (a 10-digit number) is assigned by a
determination on save from a number range, so users see a readable number
while the technical key is a UUID. Statuses: O (open), S (submitted),
A (approved), R (rejected).

### 4.2 Data model rules for RAP

- Exactly one **root** entity per BO (`define root view entity`).
- Parent-to-child: `composition [0..*] of Child as _Child` in the parent.
- Child-to-parent: `association to parent Parent as _Parent on ...` in the
  child. The ON condition must cover the parent's key.
- Grandchildren additionally need an association to the root (`association
  [1] to Root as _Root`) for locking and authorization delegation.
- Every field the framework writes (administrative fields, ETag fields)
  needs the matching `@Semantics` annotation so that the managed framework
  fills it automatically.

| Annotation | Field | Filled by the managed framework |
| --- | --- | --- |
| `@Semantics.user.createdBy: true` | LocalCreatedBy | On create |
| `@Semantics.systemDateTime.createdAt: true` | LocalCreatedAt | On create |
| `@Semantics.user.localInstanceLastChangedBy: true` | LocalLastChangedBy | On every change of the instance |
| `@Semantics.systemDateTime.localInstanceLastChangedAt: true` | LocalLastChangedAt | On every change of the instance - the **local ETag** |
| `@Semantics.systemDateTime.lastChangedAt: true` | LastChangedAt | On every change of the BO - the **total ETag** for draft |

> **SAP official:** The BDL cheat sheet states that the total ETag is
> mandatory for draft-enabled BOs and uses the `lastChangedAt` semantics,
> while the ETag master field uses `localInstanceLastChangedAt`; allowed
> types include `utclong`, `timestamp` and `timestampl` (SRC-RAP-016).

> **Technical restriction:** Admin fields are not updated automatically in
> draft tables (SRC-RAP-004). Do not rely on them in determinations that run
> on the draft.

### 4.3 Numbering

Numbering decides who sets the primary key and when (SRC-RAP-016):

| Variant | BDEF | When the key exists | Implemented by | Typical use |
| --- | --- | --- | --- | --- |
| External | (default; key field not read-only) | Consumer sends it with create | Consumer | Keys from another system, natural keys |
| Managed internal early | `field ( numbering : managed ) KeyField;` | On create | Framework (16-byte UUID) | Technical UUID keys - the default for new BOs |
| Unmanaged internal early | `early numbering` on the entity | On create | Handler method `FOR NUMBERING` | Semantic keys from a number range, known immediately |
| Late numbering | `late numbering` on the entity | Only in the late save (`adjust_numbers`) | Saver method `adjust_numbers` | Gap-free numbers, keys that must be drawn only when the save really happens (legal numbering, document numbers) |

Key points:

- Early numbering gives the consumer the final key in the `MAPPED`
  response of `MODIFY ENTITIES`; late numbering returns a **preliminary ID**
  (`%pid`, and for draft `%tmp`) that is converted to the final key only
  after the save, using `CONVERT KEY` inside a `COMMIT ENTITIES BEGIN ... END`
  block (SRC-RAP-015). The PRA object uses a UUID key plus a semantic number
  drawn in a determination on save, which combines easy consumption with
  readable numbers.
- Late numbering with draft needs a draft UUID field in the draft table so
  that draft instances have a key before the final number exists
  (SRC-RAP-016).
- SAP's RAP100 workshop uses unmanaged early numbering; RAP110 uses late
  numbering (SRC-RAP-018, SRC-RAP-019). Comparing the two is a good exercise.

> **Expert judgment:** Use managed UUID numbering unless a business rule
> requires something else. Semantic numbers from number ranges belong in a
> separate field. If the number must be gap-free (for example for
> fiscally relevant documents), use late numbering, because numbers drawn in
> the interaction phase are lost when the user discards the transaction.

### 4.4 ETags and optimistic concurrency

An ETag is a value that changes whenever the instance changes. OData
clients send the ETag they read with every change (`If-Match` header); if
the server's current ETag differs, the change is rejected because someone
else changed the instance in the meantime.

- `etag master Field` on an entity makes that field its ETag; with managed
  persistence the framework updates it automatically if it has the
  `localInstanceLastChangedAt` semantics.
- `etag dependent by _Parent` lets a child use the parent's ETag (any item
  change then changes the parent ETag check) - alternative to giving each
  child its own `etag master`.
- `total etag Field` on a draft-enabled root marks the field compared when
  a draft is **activated** or **resumed**: it detects whether the active
  instance changed since the draft was created (SRC-RAP-016). See
  [SAP-RAP-DRAFT-001](04-draft-handling.md).

### 4.5 Locking

RAP uses **pessimistic locks** on the active data during a modifying
transaction, implemented on the enqueue server:

- `lock master` on the root: the framework locks the root instance whenever
  the root or any of its children is modified.
- `lock dependent by _Parent` on children: locks are delegated to the
  lock master through the association.
- `lock master unmanaged`: you implement the lock yourself in a handler
  method `FOR LOCK` - for example to call an existing enqueue function in an
  unmanaged or managed-with-unmanaged-save scenario (SRC-RAP-016).

In draft scenarios the active instance is locked when the draft is created
(`Edit`) and the lock is held by the draft (exclusive draft) until
activation or discard, with an expiry configured by the framework.

EML consumers can lock explicitly with `SET LOCKS` (SRC-RAP-015), which is
rarely needed: modifying operations lock implicitly.

### 4.6 Projection layer

The projection views (`ZC_`) declare `provider contract
transactional_query`, redirect compositions (`redirected to composition
child`) and parents (`redirected to parent`), and add search and metadata
extension annotations. The projection BDEF starts with `projection;` and
lists exactly the operations and actions the service may use. `use etag`
reuses the base ETag. `use draft;` and `use side effects;` reuse the base
draft and side-effect definitions.

## 5. Internal working and architecture

### 5.1 What the managed framework does per operation

| Operation | Framework | Your code |
| --- | --- | --- |
| create | Assigns managed UUID, fills admin fields, inserts into buffer, locks root | Determinations on modify (defaults), feature/authorization control |
| update | Checks ETag, locks, applies changed fields (`%control`), updates admin fields | Determinations on modify, feature control (read-only fields) |
| delete | Locks, deletes instance and its composition children from buffer | Feature control (may delete?), authorization |
| read | Reads buffer, then database | Nothing |
| save | Writes all buffer changes to the persistent tables via `mapping for` | Determinations and validations on save, optional `save_modified` |

### 5.2 Field mapping

When CDS element names differ from table field names, the BDEF needs a
`mapping for <table>` block (`RequestUUID = request_uuid;`). With
`corresponding` only differing names are listed. Without a correct mapping
the framework cannot write the field, and the error is usually silent (the
field stays empty).

### 5.3 Objects and their activation order

1. Tables `ZPRA_REQ`, `ZPRA_ITEM`.
2. `ZR_PRA_Request` and `ZR_PRA_Item` - activate together (they reference
   each other).
3. Access control `ZR_PRA_REQUEST`.
4. BDEF `ZR_PRA_REQUEST` - first without `with draft`, then add draft and
   generate draft tables with the ADT quick fix.
5. Behavior pool `ZBP_R_PRA_REQUEST` - generate with the quick fix, then
   implement.
6. Projections `ZC_PRA_Request`, `ZC_PRA_Item`, metadata extension, projection
   BDEF.
7. Service definition, service binding (OData V4 - UI), publish.

## 6. Business use cases

- Internal requests and approvals (purchasing, IT, HR-adjacent requests that
  must not contain sensitive personal data in custom tables).
- Master data staging: enrichment records for articles, vendors or
  customers that are later handed over to standard maintenance.
- Custom configuration maintained by business users.
- Planning or exception work lists (often non-draft).

## 7. Technical use cases

- Greenfield BO on custom tables in ABAP Cloud (Level A).
- Base for a released BO interface consumed by other teams.
- Template for generators: SAP's RAP generator produces managed,
  draft-enabled BOs; understanding the managed scenario lets you review the
  generated code.

## 8. Step-by-step implementation

1. **Package.** Create package `ZPRA` in a software component with language
   version ABAP for Cloud Development.
2. **Tables.** Create `ZPRA_REQ` and `ZPRA_ITEM` as in
   [`zpra_tables.astabl`](../30-Code-Examples/rap/zpra_tables.astabl).
   Use `sysuuid_x16` for UUID keys and the `abp_*` data elements for admin
   fields. Activate.
3. **Root view entity.** Create `ZR_PRA_Request`
   ([source](../30-Code-Examples/rap/zr_pra_request.asddls)) with the
   composition to `_Item` and the `@Semantics` annotations of section 4.2.
4. **Child view entity.** Create `ZR_PRA_Item`
   ([source](../30-Code-Examples/rap/zr_pra_item.asddls)) with `association
   to parent`. Activate both entities together.
5. **Access control.** Create the DCL role
   ([source](../30-Code-Examples/rap/zr_pra_request.asdcls)); create the
   custom authorization object first.
6. **BDEF.** Right-click the root entity, *New Behavior Definition*, type
   managed. Edit it towards the final version
   ([source](../30-Code-Examples/rap/zr_pra_request.asbdef)): strict mode,
   persistent tables, mapping, numbering, ETag, lock, authorization,
   field characteristics.
7. **Behavior pool.** Use the quick fix on the `implementation in class`
   clause to create `ZBP_R_PRA_REQUEST`; ADT generates the global class
   ([source](../30-Code-Examples/rap/zbp_r_pra_request.abap)) and handler
   skeletons. Implement them
   ([source](../30-Code-Examples/rap/zbp_r_pra_request.locals_imp.abap)) -
   details in [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md).
8. **Draft.** Add `with draft;`, `draft table` per entity, `total etag`,
   draft actions and `draft determine action Prepare`; generate the draft
   tables with the quick fix. Details in [SAP-RAP-DRAFT-001](04-draft-handling.md).
9. **Projection.** Create `ZC_PRA_Request` and `ZC_PRA_Item`
   ([source](../30-Code-Examples/rap/zc_pra_request.asddls)), the metadata
   extension ([source](../30-Code-Examples/rap/zc_pra_request.asddlxs)) and the
   projection BDEF ([source](../30-Code-Examples/rap/zc_pra_request.asbdef)).
10. **Service.** Create service definition `ZUI_PRA_REQUEST` exposing
    `ZC_PRA_Request` and `ZC_PRA_Item`; create service binding
    `ZUI_PRA_REQUEST_O4` (OData V4 - UI); publish; open the Fiori elements
    preview. Details in [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md).
11. **Test.** Run the EML demo class
    ([source](../30-Code-Examples/rap/zcl_pra_eml_demo.abap)) and the unit
    tests ([source](../30-Code-Examples/rap/zbp_r_pra_request.testclasses.abap)).

## 9. Code examples

### 9.1 Base BDEF - the managed part

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+ (full example); BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | `ZR_PRA_Request`, `ZR_PRA_Item`, tables `ZPRA_REQ`, `ZPRA_ITEM`, draft tables, `ZBP_R_PRA_REQUEST` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Excerpt; actions, events, side effects and full mapping are in the linked file. |
| Verification | Illustrative or pseudocode |

```abap
managed with additional save with full data implementation in class zbp_r_pra_request unique;
strict ( 2 );
with draft;

define behavior for ZR_PRA_Request alias Request
persistent table zpra_req
draft table zpra_req_d
etag master LocalLastChangedAt
lock master
total etag LastChangedAt
authorization master ( global, instance )
{
  create ( authorization : global );
  update ( features : instance );
  delete ( features : instance );
  association _Item { create ( features : instance ); with draft; }

  field ( numbering : managed, readonly ) RequestUUID;
  field ( readonly ) RequestID, OverallStatus, TotalAmount, Approver, Requester,
                     LocalCreatedBy, LocalCreatedAt, LocalLastChangedBy,
                     LocalLastChangedAt, LastChangedAt;
  field ( mandatory ) Description, CompanyCode, CurrencyCode;

  determination setRequestId on save { create; }

  mapping for zpra_req
  {
    RequestUUID = request_uuid;
    RequestID   = request_id;
    " ... remaining fields, see the full file
  }
}

define behavior for ZR_PRA_Item alias Item
persistent table zpra_item
draft table zpra_item_d
etag master LocalLastChangedAt
lock dependent by _Request
authorization dependent by _Request
{
  update;
  delete;
  association _Request { with draft; }
  field ( numbering : managed, readonly ) ItemUUID;
  field ( readonly ) RequestUUID, ItemNo;
}
```

Full file: [`zr_pra_request.asbdef`](../30-Code-Examples/rap/zr_pra_request.asbdef).

### 9.2 Unmanaged internal early numbering

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | BDEF with `early numbering` on entity `Request` and key `RequestID`; number range object `ZPRA_REQ` |
| Required released APIs | `CL_NUMBERRANGE_RUNTIME` (release state: confirm in target system) |
| Clean Core | Level A |
| Known limitations | Alternative design to the UUID key of the main example; error handling shortened. Pattern follows RAP100 (SRC-RAP-018). |
| Verification | Illustrative or pseudocode |

```abap
" BDEF:  define behavior for ZR_PRA_Request alias Request ... early numbering
"        { field ( readonly ) RequestID; ... }

METHODS earlynumbering_create FOR NUMBERING
  IMPORTING entities FOR CREATE Request.

METHOD earlynumbering_create.
  " Instances that already have a key (for example from a copy) keep it.
  DATA(new_entities) = entities.
  DELETE new_entities WHERE RequestID IS NOT INITIAL.
  LOOP AT entities INTO DATA(with_key) WHERE RequestID IS NOT INITIAL.
    APPEND CORRESPONDING #( with_key ) TO mapped-request.
  ENDLOOP.
  CHECK new_entities IS NOT INITIAL.

  TRY.
      cl_numberrange_runtime=>number_get(
        EXPORTING nr_range_nr       = '01'
                  object            = 'ZPRA_REQ'
                  quantity          = CONV #( lines( new_entities ) )
        IMPORTING number            = DATA(last_number)
                  returned_quantity = DATA(returned_quantity) ).
    CATCH cx_number_ranges INTO DATA(error).
      LOOP AT new_entities INTO DATA(entity).
        APPEND VALUE #( %cid = entity-%cid %key = entity-%key ) TO failed-request.
        APPEND VALUE #( %cid = entity-%cid %key = entity-%key
                        %msg = error ) TO reported-request.
      ENDLOOP.
      RETURN.
  ENDTRY.

  DATA(next) = CONV i( last_number ) - CONV i( returned_quantity ).
  LOOP AT new_entities INTO entity.
    next += 1.
    " Map the consumer's content ID (%cid) to the new key.
    APPEND VALUE #( %cid      = entity-%cid
                    %is_draft = entity-%is_draft
                    RequestID = next ) TO mapped-request.
  ENDLOOP.
ENDMETHOD.
```

> **Unverified:** Assigning the exception object directly to `%msg` assumes
> that `CX_NUMBER_RANGES` implements `IF_ABAP_BEHV_MESSAGE`. If it does not
> in your release, wrap the text with `new_message_with_text( )` as in the
> main example.

### 9.3 Late numbering in the saver

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+ (RAP110 baseline); BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | BDEF with `late numbering` on the entity; draft table with draft UUID field if draft-enabled |
| Required released APIs | `CL_ABAP_BEHAVIOR_SAVER`, `CL_NUMBERRANGE_RUNTIME` |
| Clean Core | Level A |
| Known limitations | Shape of the `mapped` table in `adjust_numbers` (preliminary keys pre-filled by the framework) as described in SAP samples; verify against RAP110 (SRC-RAP-019). |
| Verification | Illustrative or pseudocode |

```abap
CLASS lsc_zr_pra_request DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS adjust_numbers REDEFINITION.
ENDCLASS.

CLASS lsc_zr_pra_request IMPLEMENTATION.
  METHOD adjust_numbers.
    " Late save, after the point of no return: draw final numbers now,
    " so discarded transactions never consume numbers.
    CHECK mapped-request IS NOT INITIAL.
    TRY.
        cl_numberrange_runtime=>number_get(
          EXPORTING nr_range_nr       = '01'
                    object            = 'ZPRA_REQ'
                    quantity          = CONV #( lines( mapped-request ) )
          IMPORTING number            = DATA(last_number)
                    returned_quantity = DATA(returned_quantity) ).
      CATCH cx_number_ranges.
        " No business error possible here - this must be monitored.
        RETURN.
    ENDTRY.

    DATA(next) = CONV i( last_number ) - CONV i( returned_quantity ).
    LOOP AT mapped-request ASSIGNING FIELD-SYMBOL(<request>).
      next += 1.
      <request>-RequestID = next.   " final key for the preliminary instance
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
```

### 9.4 Projection BDEF

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | `ZC_PRA_Request`, `ZC_PRA_Item`, base BDEF |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Excerpt; full file linked below. |
| Verification | Illustrative or pseudocode |

```abap
projection;
strict ( 2 );
use draft;
use side effects;

define behavior for ZC_PRA_Request alias Request
use etag
{
  use create;
  use update;
  use delete;
  use action submit;
  use action approve;
  use action reject;
  use action Edit;
  use action Activate;
  use action Discard;
  use action Resume;
  use action Prepare;
  use association _Item { create; with draft; }
}
```

Full file: [`zc_pra_request.asbdef`](../30-Code-Examples/rap/zc_pra_request.asbdef).

## 10. Explanation of the code

- **Header.** `managed with additional save with full data` keeps managed
  persistence and adds a `save_modified` for raising events (module 07);
  `with full data` passes all fields of changed instances to
  `save_modified`, not only changed ones (SRC-RAP-015). `strict ( 2 )`
  enables the newest checks. `with draft` enables draft handling.
- **`persistent table` / `draft table`.** Active and draft persistence. The
  draft table has CDS element names as field names plus the `%admin`
  include (see the tables file).
- **`etag master` / `total etag` / `lock master`.** Local ETag on every
  entity, total ETag on the root for draft, lock on the root.
- **`authorization master ( global, instance )`.** Global authorization
  decides `create` (no instance exists yet); instance authorization decides
  update, delete and actions per instance. Children delegate with
  `authorization dependent by _Request`.
- **`field ( numbering : managed, readonly )`.** Framework assigns UUIDs on
  create and consumers cannot set them.
- **`features : instance`.** Update, delete, create-by-association and some
  actions are enabled or disabled per instance in `get_instance_features`.
- **Early numbering (9.2).** The handler receives create requests with
  their content IDs (`%cid`) and must return one `mapped` entry per instance
  that maps `%cid` to the new key.
- **Late numbering (9.3).** The framework passes preliminary instances in
  `mapped`; `adjust_numbers` fills the final key. Consumers convert their
  `%pid` with `CONVERT KEY` after `COMMIT ENTITIES` (module 05).
- **Projection (9.4).** Only what is listed with `use` is available in the
  service. The approver app variant in module 09 omits `use create` and
  `use action submit`.

## 11. Diagrams

### 11.1 Composition tree and objects

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph Base[Base BO - ZR_]
    R[ZR_PRA_Request root] -- composition 0..* --> I[ZR_PRA_Item]
    I -- association to parent --> R
  end
  subgraph Proj[Projection - ZC_]
    CR[ZC_PRA_Request] -- redirected composition --> CI[ZC_PRA_Item]
  end
  CR -. projection on .-> R
  CI -. projection on .-> I
  R --- T1[(ZPRA_REQ / ZPRA_REQ_D)]
  I --- T2[(ZPRA_ITEM / ZPRA_ITEM_D)]
  BD[BDEF ZR_PRA_REQUEST] --> ABP[ZBP_R_PRA_REQUEST]
  PB[BDEF ZC_PRA_REQUEST] --> BD
```

### 11.2 Numbering variants over time

```mermaid
sequenceDiagram
  participant C as Consumer (EML or OData)
  participant RT as RAP runtime
  participant N as Numbering logic
  participant DB as Database
  C->>RT: CREATE (%cid = 'C1')
  alt managed UUID
    RT->>RT: generate UUID
    RT-->>C: MAPPED: C1 -> UUID (final)
  else unmanaged early numbering
    RT->>N: FOR NUMBERING handler
    N-->>RT: C1 -> RequestID 4711
    RT-->>C: MAPPED: C1 -> 4711 (final)
  else late numbering
    RT-->>C: MAPPED: C1 -> %pid (preliminary)
    C->>RT: COMMIT ENTITIES BEGIN
    RT->>N: adjust_numbers (late save)
    N-->>RT: %pid -> 4711
    RT->>DB: insert with 4711
    C->>RT: CONVERT KEY %pid -> 4711
    C->>RT: COMMIT ENTITIES END
  end
```

## 12. Best practices

- Use UUID keys with managed numbering; put semantic numbers in a separate,
  read-only field.
- Give every entity a local ETag field with `localInstanceLastChangedAt`
  semantics and the root a total ETag for draft - even if draft is not
  planned yet; adding it later means a table change.
- Always declare `mapping for` explicitly; do not rely on identical names.
- Keep the base BDEF complete and the projection minimal.
- Create the access control together with the view entity, not after
  go-live.
- Generate draft tables with the ADT quick fix, then review field types.

## 13. Common mistakes

- Missing `@Semantics` annotations on admin/ETag fields: the fields stay
  empty and the ETag never changes, which silently disables concurrency
  control.
- Child entity without `lock dependent` and `authorization dependent`: the
  BDEF does not activate, or locks are not taken on the root.
- Grandchild without association to the root: lock and authorization
  delegation fail.
- Using early numbering with number ranges for legal document numbers:
  numbers get lost on discard.
- Changing the CDS element names after the draft table was generated: the
  draft table no longer matches and activation errors follow.

## 14. Anti-patterns

- **Business logic in the projection layer** (augmentation for business
  rules). Augmentation is for UI convenience, not for rules every consumer
  must obey.
- **One BO per table** with no compositions, then "orchestrating" them from
  a report. If items cannot exist without their header, they are a
  composition child.
- **Read-only fields only in the UI** (`@UI` hidden or `@ObjectModel`
  read-only) instead of `field ( readonly )` in the BDEF: an API consumer
  can still change them.

## 15. Performance considerations

- UUID keys (16 bytes RAW) are efficient on SAP HANA; avoid character UUIDs.
- The managed framework writes only changed fields based on `%control`;
  avoid determinations that "touch" all fields of all instances.
- Index foreign key fields of child tables (`request_uuid`) - reads by
  association use them.
- Number range calls in `adjust_numbers` are one call per save; buffer the
  number range object appropriately (number range buffering settings) for
  high volumes - check whether gaps are acceptable first.

## 16. Security considerations

- DCL role on every view entity the service exposes; set
  `@AccessControl.authorizationCheck: #CHECK`.
- Global authorization for `create`, instance authorization for everything
  else. `authorization master ( none )` is acceptable only for technical
  BOs never exposed to users.
- Field characteristics (`readonly`, `mandatory`) are enforced by the
  framework for all consumers; use them instead of UI-only annotations.

## 17. Testing strategies

- EML-based integration test: create, update, commit, read back, check
  that admin and ETag fields are filled.
- ETag test: read an instance, change it with a second EML call, then try
  to update with the old ETag through OData; expect HTTP 412.
- Lock test: two sessions editing the same instance (draft `Edit`) - the
  second must get a lock message.
- Numbering test: create several instances in one `MODIFY` and check that
  the mapping of `%cid` to keys is complete and unique.

See [SAP-RAP-TESTING-001](10-rap-testing.md).

## 18. Debugging and troubleshooting

| Symptom | Likely cause |
| --- | --- |
| Field stays empty after save | Missing `mapping for` entry or field not in `%control` |
| ETag never changes | Missing `@Semantics.systemDateTime.localInstanceLastChangedAt` |
| "Instance is locked" for the same user | An earlier draft holds the lock; discard it or wait for expiry |
| BDEF does not activate after adding a child | Missing `lock dependent` / `authorization dependent` or missing association to parent |
| Create returns no key to the consumer | Early numbering handler did not fill `mapped` for every `%cid` |

## 19. Alternatives and trade-offs

| Choice | Pros | Cons |
| --- | --- | --- |
| Managed | Least code, all framework features | Persistence must be own tables (or additional save to reach others) |
| Managed with unmanaged save | Framework buffer, own persistence logic | You own the save, including deletes and partial updates |
| Unmanaged | Full control | Most code; you implement buffer, read, lock, save |

## 20. Real-world enterprise scenarios

- **Retail store requests.** Several hundred stores create requests daily;
  UUID keys and late-drawn semantic numbers avoid number range contention
  during the day.
- **Variant article enrichment.** A generic article (root) with variants
  (child) and variant-specific attributes (grandchild); grandchildren need
  the association to the root for lock and authorization delegation.
- **Supplier onboarding staging.** Late numbering, because the supplier
  number is assigned only when the request is finally saved.

## 21. Hands-on exercises

1. Build the PRA BO from the files in `30-Code-Examples/rap/` without
   draft first, then add draft.
2. Replace managed UUID numbering of the root by unmanaged early numbering
   (section 9.2) in a copy of the BO and compare the `MAPPED` responses.
3. Remove the `@Semantics.systemDateTime.localInstanceLastChangedAt`
   annotation and demonstrate that concurrent changes are no longer
   detected.
4. Create a second projection `ZC_PRA_Approval` that exposes only
   `approve` and `reject` and no create.

## 22. Exercises with reference solutions

**Exercise 1.** Why does the PRA object assign `RequestID` in a
determination on save instead of in a determination on modify?

*Solution.* A determination on modify runs in the interaction phase -
possibly many times in draft mode, and also for transactions that are later
discarded. Drawing a number there wastes numbers. On save the number is
drawn once, in the early save, shortly before persistence. (For guaranteed
gap-free numbers, late numbering in `adjust_numbers` is still safer,
because the early save can fail after the number was drawn.)

**Exercise 2.** A child entity uses `etag dependent by _Request`. What is
the effect on concurrency?

*Solution.* The child has no ETag of its own; the parent's ETag is checked
for changes to the child. Two users changing different items of the same
request then conflict, which is stricter but simpler.

**Exercise 3.** What must the draft table contain in addition to the
entity's fields?

*Solution.* The draft administrative include `sych_bdl_draft_admin_inc`
(component `%admin`) and, with late numbering, a draft UUID field
(SRC-RAP-016).

**Exercise 4.** A consumer creates a request with EML. With which
numbering variant does it know the final key directly after `MODIFY
ENTITIES`?

*Solution.* External, managed UUID and unmanaged early numbering. With
late numbering only a preliminary ID is known until the save.

## 23. Interview questions and answers

1. **What makes a BO "managed"?**
   The framework implements the transactional buffer and persistence; the
   developer implements only business logic.
2. **Which CDS keywords build a composition tree?**
   `define root view entity`, `composition [0..*] of` in the parent and
   `association to parent` in the child.
3. **List the four numbering variants.**
   External, managed internal early (UUID), unmanaged internal early
   (`FOR NUMBERING` handler), late numbering (`adjust_numbers`).
4. **Why is late numbering useful?**
   Keys are drawn only after the point of no return, so discarded or failed
   transactions do not consume numbers.
5. **What is `%pid`?**
   The preliminary ID of an instance with late numbering, used until the
   final key is known; converted with `CONVERT KEY`.
6. **Local versus total ETag?**
   Local ETag protects a single instance in OData change requests; total
   ETag on the root detects whether the active BO changed since a draft was
   created and is required for draft.
7. **What does `lock master` lock?**
   The root instance; children delegate their locks to it with `lock
   dependent by`.
8. **When would you use `lock master unmanaged`?**
   When locks must be set by your own logic, for example an existing
   enqueue function used by legacy code that also changes the data.
9. **What happens if a CDS element has no `mapping for` entry and its name
   differs from the table field?**
   The managed framework cannot persist it; the value is lost or activation
   reports an error, depending on the case.
10. **What does `provider contract transactional_query` declare?**
    That the projection view is used for a transactional service (UI or
    API) on top of a RAP BO.
11. **Why put `field ( readonly )` in the BDEF instead of in the UI?**
    The BDEF is enforced for every consumer (OData, EML); UI annotations are
    only hints for the UI.
12. **What do `authorization master ( global, instance )` and
    `create ( authorization : global )` mean together?**
    Create is checked globally (no instance yet); other operations and
    actions are checked per instance.

## 24. Mastery checklist

- [ ] I can build a two-level managed BO from tables to service without a generator.
- [ ] I can choose and implement each numbering variant.
- [ ] I can set up local and total ETags with the right annotations.
- [ ] I can configure locking and authorization delegation for children and grandchildren.
- [ ] I can write a projection that exposes a subset of the behavior.

## 25. Related topics

- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md)
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md)
- [SAP-RAP-DRAFT-001](04-draft-handling.md)
- [SAP-RAP-EML-001](05-eml.md)
- [SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md)
- [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md)
- [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md)
- [SAP-RAP-TESTING-001](10-rap-testing.md)
- [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)

## 26. Official documentation and references

- SRC-RAP-016 - ABAP cheat sheet, RAP BDL (numbering, ETag, locking, draft table requirements).
- SRC-RAP-015 - ABAP cheat sheet, ABAP EML (`%pid`, `CONVERT KEY`, `with full data`).
- SRC-RAP-011 - ABAP Keyword Documentation 8.16, BDEF header.
- SRC-RAP-009, SRC-RAP-010 - ABAP Keyword Documentation, RAP BOs and ABAP for RAP.
- SRC-RAP-018, SRC-RAP-019 - RAP100 and RAP110 workshops (early and late numbering).
- SRC-RAP-020 - ABAP Flight Reference Scenario.
- SRC-RAP-004 - SAP Help, Draft (admin fields in draft).
- SRC-RAP-006 - SAP Help, Service Binding.

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for BDEF concepts (numbering, ETag, lock) - taken from SAP's BDL cheat sheet and keyword docs; medium for the exact code, which was assembled from several sources |
| Verified against | SRC-RAP-011, SRC-RAP-015, SRC-RAP-016, SRC-RAP-018, SRC-RAP-019 |
| Not verified | Release state of `CL_NUMBERRANGE_RUNTIME` and `I_CompanyCode` in on-premise systems; exact shape of `mapped` in `adjust_numbers`; data element names `ABP_*`. No code was activated or executed. |
