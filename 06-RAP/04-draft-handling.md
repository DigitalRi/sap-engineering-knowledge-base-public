---
id: SAP-RAP-DRAFT-001
title: Draft handling in RAP
domain: RAP
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-RAP-MANAGED-001
  - SAP-RAP-BEHAVIOR-001
related_topics:
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-MANAGED-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-EML-001
  - SAP-RAP-ODATA-001
  - SAP-RAP-PROJECTS-001
  - SAP-RAP-TESTING-001
  - SAP-RAP-UNMANAGED-001
  - SAP-CAP-UI5-FIORI-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Draft for managed BOs with ABAP Platform 7.55 (S/4HANA 2020) according to the flight reference scenario branches - requires_verification; collaborative draft: requires_verification"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 8
tags: [rap, draft, draft-table, total-etag, activate, prepare, edit, discard, resume, collaborative-draft, state-messages]
aliases: [RAP draft, draft-enabled BO, collaborative draft, exclusive draft]
sources: [SRC-RAP-004, SRC-RAP-005, SRC-RAP-016, SRC-RAP-015, SRC-RAP-007, SRC-RAP-018, SRC-RAP-019]
---

# Draft handling in RAP

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - almost every transactional Fiori elements app built with RAP is draft-enabled. |
| Future relevance | High - SAP extends draft (collaborative draft, side effects) rather than replacing it. |
| Clean Core relevance | Level A - draft is a framework feature with no Clean Core impact of its own. |
| Products and releases | S/4HANA 2022+ (recommended), S/4HANA Cloud Public Edition, BTP ABAP environment |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

SAP Fiori apps are stateless: each OData request can hit a different
application server, and nothing survives in memory between requests. Yet
users expect to edit a complex object over many minutes, see derived values
immediately, get messages while they type, leave, and continue later -
perhaps on another device. **Draft** solves this. The RAP runtime keeps the
user's intermediate state in **draft tables** on the database. Every field
change is written to the draft; the active data is changed only when the
user saves, which RAP implements as the **Activate** draft action.

SAP Help lists the benefits: a stateless communication pattern with the
state stored in shadow tables, the ability to save and continue later, data
staging before it reaches the active tables, and switching devices
(SRC-RAP-004). Draft is available for managed, unmanaged and managed with
unmanaged save BOs and is always handled by the framework - you never write
to draft tables yourself (SRC-RAP-004).

This module explains the draft data model, the draft actions (`Edit`,
`Activate`, `Discard`, `Resume`, `Prepare`), how locking and ETags behave,
exclusive versus collaborative draft, what changes in your handler code
(`%tky`, `%is_draft`, state messages) and the documented restrictions.

## 2. Learning objectives

After this module you can:

- Enable draft for a managed BO and generate its draft tables.
- Explain the life cycle of a draft instance from `Edit` or create to
  `Activate` or `Discard`.
- Explain how locks and the total ETag protect active data while a draft
  exists.
- Write handler code that works for draft and active instances alike.
- Use `Prepare` and state messages so the user sees validation errors
  before saving.
- Work with drafts through EML.
- Explain exclusive and collaborative draft and the documented
  restrictions.

## 3. Prerequisites

- [SAP-RAP-MANAGED-001](02-managed-business-objects.md) - especially ETags
  and locking.
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md) - validations and
  state messages.

## 4. Conceptual explanation

### 4.1 Two worlds: active and draft

Every entity of a draft-enabled BO exists in two persistences:

| | Active instance | Draft instance |
| --- | --- | --- |
| Table | `persistent table` (for example `ZPRA_REQ`) | `draft table` (for example `ZPRA_REQ_D`) |
| Consistency | Consistent: all validations passed at save | May be inconsistent |
| `%is_draft` | `if_abap_behv=>mk-off` | `if_abap_behv=>mk-on` |
| Written by | Save sequence | Framework, on every change to the draft |
| Visible to | Everyone with read authorization | Owner (exclusive draft) or participants (collaborative draft) |

> **SAP official:** For one active instance there is at most one draft
> instance, and both have the same key values (SRC-RAP-004). This is why
> the key alone is not enough to identify an instance - you need `%tky`
> (key plus `%is_draft`).

### 4.2 Draft actions

| Action | BDEF | What it does |
| --- | --- | --- |
| `Edit` | `draft action Edit;` | Creates a draft copy of an active instance (and its composition tree) and locks the active instance |
| `Activate` | `draft action Activate optimized;` | Runs `Prepare`, then copies the draft to the active data through the normal save sequence and deletes the draft |
| `Discard` | `draft action Discard;` | Deletes the draft; the active instance is unchanged and the lock is released |
| `Resume` | `draft action Resume;` | Continues working on an existing draft whose exclusive lock has expired: re-acquires the lock and re-checks the ETag |
| `Prepare` | `draft determine action Prepare { validation ...; determination ...; }` | Executes the listed on-save validations and determinations on the draft; called by the UI before `Activate` and by `Activate` itself |

`Activate optimized` is SAP's recommended variant in newer releases - the
BDL cheat sheet uses it in its demo BDEF (SRC-RAP-016).

`Edit`, `Activate`, `Discard` and `Resume` can be declared `with
additional implementation` to add own logic around the framework's draft
handling (SRC-RAP-016).

### 4.3 Creating new instances in draft

A Fiori elements *Create* button creates a **new draft** directly (there is
no active instance yet). Determinations on modify run on the draft;
validations run at `Prepare`/`Activate`. When activated, the draft becomes
the first active version.

### 4.4 Locking and ETags with draft

- When `Edit` creates a draft, the framework sets an exclusive lock on the
  active root instance and keeps it for the draft owner.
- Draft locks are not held forever. If the user leaves, the exclusive lock
  eventually expires; another user can then edit the active instance.
- The **total ETag** (`total etag LastChangedAt` on the root) records the
  state of the active instance when the draft was created. On `Resume` and
  `Activate` the framework compares it with the current active state. If
  someone else changed the active data in the meantime, the old draft can
  no longer be activated (SRC-RAP-016).

> **Expert judgment:** The exact timeout values for draft lock expiry and
> draft deletion are system configuration and have not been verified here.
> Design apps so that users understand "your draft is outdated" messages
> rather than relying on specific timeouts.

### 4.5 Exclusive and collaborative draft

- **Exclusive draft** (default): one user owns the draft.
- **Collaborative draft**: several users work on the same draft. It is
  enabled with `with collaborative draft` in the BDEF header and a `draft
  action Share` that turns an exclusive draft into a collaborative one; it
  can span several BOs within a draft scope (SRC-RAP-005).

> **Unverified:** The minimum release for collaborative draft on-premise was
> not stated on the SAP Help page read for this module (SRC-RAP-005). Check
> the release notes of your system before planning it.

### 4.6 Documented restrictions

SAP Help lists restrictions for draft-enabled BOs, among them
(SRC-RAP-004):

- No create-by-association through associations that are not
  compositions for draft instances.
- No direct creates of child instances (children are created through their
  parent's composition).
- Administrative fields are not updated automatically in draft tables.
- Client-independent views are not supported.
- No associations from draft to active instances.

> **Recommended practice:** Read the restriction list of your release once
> before modelling; changing a non-draft BO to draft later can collide with
> these rules (for example a non-composition association you used for
> creation).

### 4.7 Draft and side effects

Because every change is a server round trip, the UI must know what to
re-read. Side effects (`field X affects field Y`) are the draft UI's
contract for this; SAP Help describes side effects primarily for draft
scenarios (SRC-RAP-007). Without them, derived fields look stale until the
user refreshes.

## 5. Internal working and architecture

### 5.1 Draft table structure

The draft table contains:

- all CDS elements of the entity, with field names equal to the CDS element
  names (not the active table field names);
- the include `sych_bdl_draft_admin_inc` as component `"%admin"` - draft
  owner, creation and change timestamps, draft UUID and similar
  administrative data (SRC-RAP-016);
- with late numbering: a draft UUID field used as key surrogate until the
  final key exists (SRC-RAP-016).

See [`zpra_tables.astabl`](../30-Code-Examples/rap/zpra_tables.astabl) for
`ZPRA_REQ_D`.

### 5.2 What happens on Activate

1. `Prepare` executes the validations and determinations listed in the
   determine action on the draft data.
2. If validations fail, `Activate` stops; messages are returned; the draft
   stays.
3. Otherwise the framework transfers the draft data into the transactional
   buffer as changes to the active instance (or as a create).
4. The normal save sequence runs on the active data: on-save
   determinations, validations, late save, your `save_modified`.
5. The draft is deleted.

You can detect this context with `CL_ABAP_BEHV_AUX=>get_current_context(
)`, which reports `draft_activate` (SRC-RAP-015).

### 5.3 Handler code that works for both worlds

- Always identify instances with `%tky`, never with `%key`.
- Read and modify with `WITH CORRESPONDING #( keys )`; `keys` contain
  `%is_draft` and EML keeps you in the right world.
- In factory actions, take `%is_draft` from `%param-%is_draft` so that a
  copy of a draft is a draft (pattern from RAP100, SRC-RAP-018).
- In feature control, decide explicitly whether an action is allowed on
  drafts (`%is_draft`).
- Never write draft tables directly.

### 5.4 Draft in EML

| Goal | EML |
| --- | --- |
| Create a draft | `CREATE` with `%is_draft = if_abap_behv=>mk-on` |
| Create an active instance directly | `CREATE` without `%is_draft` (or `mk-off`) - still runs validations on save |
| Edit an active instance | `EXECUTE Edit FROM VALUE #( ( %key = ... ) )` |
| Change the draft | `UPDATE` with `%tky` where `%is_draft = mk-on` |
| Activate | `EXECUTE Activate FROM VALUE #( ( %key = ... ) )` followed by `COMMIT ENTITIES` |
| Discard | `EXECUTE Discard FROM VALUE #( ( %key = ... ) )` followed by `COMMIT ENTITIES` |

> **Technical restriction:** EML draft actions change the draft tables and
> buffer; like every other EML change they need `COMMIT ENTITIES` to be
> persisted when called outside a RAP transaction (SRC-RAP-015).

## 6. Business use cases

- Complex objects edited over a long time: article enrichment with many
  attribute groups; supplier onboarding.
- Objects where users need immediate derived values (totals, prices,
  availability) while typing.
- Processes where users are interrupted (store managers, field staff on
  tablets) and continue later or on another device.
- Staging: data must not affect operational processes until explicitly
  saved.

## 7. Technical use cases

- Stateless Fiori elements object pages with editable tables.
- Preventing partial saves: everything is checked at activation.
- Collaborative editing of planning or configuration objects (collaborative
  draft).

## 8. Step-by-step implementation

1. Make sure the root has a total ETag field
   (`@Semantics.systemDateTime.lastChangedAt: true`) and every entity a local
   ETag field.
2. Add `with draft;` to the BDEF header.
3. Add `draft table zpra_req_d` (and per child) - use the ADT quick fix to
   generate the tables; review and activate them.
4. Add `total etag LastChangedAt` on the root.
5. Add `with draft;` to every composition association (`association _Item {
   create; with draft; }`) and parent association.
6. Add the draft actions `Edit`, `Activate optimized`, `Discard`, `Resume`
   and `draft determine action Prepare { ... }` listing all validations
   (including those of children, for example `validation Item~validateQuantity;`).
7. In the projection BDEF add `use draft;` and `use action Edit; ...` for
   every draft action.
8. Review all handler code for `%key` usage; switch to `%tky`.
9. Add `%state_area` handling to every validation.
10. Test in the Fiori preview: create, edit, leave, resume, discard,
    concurrent edit from a second user.

## 9. Code examples

### 9.1 Draft-relevant parts of the BDEF

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+ (as in the full example); BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | Draft tables `ZPRA_REQ_D`, `ZPRA_ITEM_D`; total ETag field `LastChangedAt` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Excerpt; full file linked. |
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
  association _Item { create ( features : instance ); with draft; }

  draft action Resume;
  draft action Edit;
  draft action Activate optimized;
  draft action Discard;
  draft determine action Prepare
  {
    validation validateCompanyCode;
    validation validateHasItems;
    validation Item~validateQuantity;
  }
}

define behavior for ZR_PRA_Item alias Item
persistent table zpra_item
draft table zpra_item_d
lock dependent by _Request
authorization dependent by _Request
{
  association _Request { with draft; }
}
```

Full file: [`zr_pra_request.asbdef`](../30-Code-Examples/rap/zr_pra_request.asbdef).

### 9.2 Draft table

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | Include `SYCH_BDL_DRAFT_ADMIN_INC` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Normally generated by ADT; shortened. |
| Verification | Illustrative or pseudocode |

```abap
define table zpra_req_d {
  key mandt          : mandt not null;
  key requestuuid    : sysuuid_x16 not null;
  requestid          : abap.numc(10);
  description        : abap.char(80);
  companycode        : abap.char(4);
  overallstatus      : abap.char(1);
  locallastchangedat : abp_locinst_lastchange_tstmpl;
  lastchangedat      : abp_lastchange_tstmpl;
  "%admin"           : include sych_bdl_draft_admin_inc;
}
```

### 9.3 Draft life cycle through EML

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | Draft-enabled BDEF `ZR_PRA_REQUEST` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Shows the mechanics; real consumers of a draft BO from ABAP usually work on active instances. Draft action key typing (`%key` versus `%tky`) to be checked in ADT. |
| Verification | Illustrative or pseudocode |

```abap
" 1) Create a NEW DRAFT (as the Fiori Create button does)
MODIFY ENTITIES OF zr_pra_request
  ENTITY Request
    CREATE FIELDS ( Description CompanyCode CurrencyCode )
    WITH VALUE #( ( %cid = 'D1' %is_draft = if_abap_behv=>mk-on
                    Description = 'Draft via EML' CompanyCode = '1010' CurrencyCode = 'EUR' ) )
  MAPPED DATA(mapped).
COMMIT ENTITIES.                       " persists the draft, not the active data

DATA(draft_key) = mapped-request[ 1 ]-%tky.     " %is_draft = mk-on

" 2) Change the draft
MODIFY ENTITIES OF zr_pra_request
  ENTITY Request
    UPDATE FIELDS ( Description )
    WITH VALUE #( ( %tky = draft_key Description = 'Draft via EML - changed' ) ).
COMMIT ENTITIES.

" 3) Activate: Prepare runs, then the save sequence on the active data
MODIFY ENTITIES OF zr_pra_request
  ENTITY Request
    EXECUTE Activate FROM VALUE #( ( %key = draft_key-%key ) )
  FAILED DATA(failed)
  REPORTED DATA(reported).

IF failed IS INITIAL.
  COMMIT ENTITIES.
ELSE.
  " Validation errors - the draft stays, read reported for messages
  ROLLBACK ENTITIES.
ENDIF.

" 4) Later: edit the active instance again
MODIFY ENTITIES OF zr_pra_request
  ENTITY Request
    EXECUTE Edit FROM VALUE #( ( %key = draft_key-%key ) ).
COMMIT ENTITIES.

" 5) ... and discard the new draft
MODIFY ENTITIES OF zr_pra_request
  ENTITY Request
    EXECUTE Discard FROM VALUE #( ( %key = draft_key-%key ) ).
COMMIT ENTITIES.
```

> **Unverified:** The PRA example's `validateHasItems` would reject the
> activation in step 3 because no item was created. Add a create-by-association
> to step 1 if you run this.

### 9.4 Draft-aware factory action (excerpt)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | `factory action copyRequest [1];` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Excerpt of `copyrequest`; full method in the linked file. |
| Verification | Illustrative or pseudocode |

```abap
LOOP AT keys INTO DATA(key).
  DATA(source) = requests[ KEY id %tky = key-%tky ].
  APPEND VALUE #( %cid         = key-%cid
                  %is_draft    = key-%param-%is_draft   " copy of draft stays draft
                  Description  = |Copy of { source-Description }|
                  CompanyCode  = source-CompanyCode
                  CurrencyCode = source-CurrencyCode
                  %control     = VALUE #( Description  = if_abap_behv=>mk-on
                                          CompanyCode  = if_abap_behv=>mk-on
                                          CurrencyCode = if_abap_behv=>mk-on ) )
    TO requests_cr.
ENDLOOP.
```

Full method: [`zbp_r_pra_request.locals_imp.abap`](../30-Code-Examples/rap/zbp_r_pra_request.locals_imp.abap).

## 10. Explanation of the code

- **9.1**: `with draft;` in the header, a draft table per entity, `total
  etag` on the root, `with draft` on the composition and parent
  associations, the five draft actions. `Prepare` lists validations of the
  root and the child (`Item~validateQuantity`) - forgetting the child's
  validations is a classic error, because then item errors appear only at
  activation, not during the Prepare round trip.
- **9.2**: CDS element names as field names; the `%admin` include.
- **9.3**: `%is_draft = mk-on` on create gives a draft; `COMMIT ENTITIES`
  writes the draft table. `Activate` and `Edit` take the key of the active
  instance. `failed` after `Activate` signals validation errors - the draft
  remains.
- **9.4**: a factory action decides the world of the new instance from
  `%param-%is_draft`, which the UI sets depending on whether the user was in
  edit mode.

## 11. Diagrams

### 11.1 Draft life cycle

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
stateDiagram-v2
  [*] --> NewDraft: Create (Fiori)
  Active --> EditDraft: Edit (lock active)
  NewDraft --> NewDraft: PATCH field (determinations on modify)
  EditDraft --> EditDraft: PATCH field (determinations on modify)
  NewDraft --> Active: Activate (Prepare ok, save sequence)
  EditDraft --> Active: Activate (Prepare ok, total ETag ok)
  NewDraft --> [*]: Discard
  EditDraft --> Active: Discard (unlock)
  EditDraft --> Expired: lock expires
  Expired --> EditDraft: Resume (lock again, total ETag ok)
  Expired --> Outdated: active data changed by others
  Outdated --> [*]: draft cannot be activated
```

### 11.2 Concurrent editing

```mermaid
sequenceDiagram
  participant U1 as User A
  participant U2 as User B
  participant RT as RAP runtime
  U1->>RT: Edit request 4711
  RT-->>U1: draft created, active instance locked
  U2->>RT: Edit request 4711
  RT-->>U2: error - locked by user A
  Note over U1: User A leaves, lock expires later
  U2->>RT: Edit request 4711
  RT-->>U2: draft for B, lock for B
  U2->>RT: Activate
  RT-->>U2: saved, LastChangedAt changes
  U1->>RT: Resume old draft
  RT-->>U1: error - total ETag differs, draft outdated
```

## 12. Best practices

- Decide on draft at the start; adding it later is a table, BDEF and code
  review exercise.
- List **all** validations (root and children) in `Prepare`.
- Use state messages (`%state_area`) in every validation.
- Use side effects for every derived field on the object page.
- Keep determinations on modify cheap: they run on every field change.
- Use `%tky` everywhere; search your behavior pool for `%key` during review.
- Decide per action whether it makes sense on drafts and implement feature
  control accordingly (PRA: approve only on active instances).

## 13. Common mistakes

- Forgetting `with draft` on the composition association: child creation
  fails in draft mode.
- Determinations that rely on admin fields (created by, changed at) on the
  draft - they are not updated there (SRC-RAP-004).
- Reading the active table with `SELECT` in a validation, so the draft
  values are ignored. Always read through EML.
- Using `%key` when both a draft and an active version exist - the wrong
  instance is changed or reported.
- Missing `use draft` or missing `use action Edit` etc. in the projection.

## 14. Anti-patterns

- **"Save button" logic in determinations on modify**: posting, numbering
  or notifications in on-modify determinations fire on every keystroke
  round trip.
- **Manual draft tables**: reading or writing draft tables directly with
  ABAP SQL. The framework owns them.
- **Draft for APIs**: a Web API binding normally works on active instances;
  forcing API consumers through Edit/Activate adds round trips and locks
  for no benefit.

## 15. Performance considerations

- Every field change in a draft UI is a request with a database write to
  the draft table and determinations on modify. Measure object pages with
  many fields and tables.
- Side effects that reload large entities (`affects entity _Item`) after
  every change are expensive; target fields.
- `Activate optimized` exists for a reason - prefer it in new BOs
  (SRC-RAP-016).
- Draft tables accumulate abandoned drafts until the framework's cleanup
  deletes them; monitor table sizes in high-volume apps.

## 16. Security considerations

- Draft data can contain sensitive input that has not passed validations.
  Treat draft tables like active tables for data protection purposes
  (retention, access).
- Read authorization (DCL) applies to draft data as well; SAP Help mentions
  draft query views with access control for this purpose (SRC-RAP-005).
- Approve-type actions should normally be disabled on drafts so a user
  cannot approve data that differs from what will be saved.

## 17. Testing strategies

- EML tests for the life cycle (create draft, change, activate, edit,
  discard) - section 9.3.
- Validation tests on drafts: activation must fail with `failed` filled and
  the draft must still exist.
- Concurrency test with two users in the Fiori preview: lock message, then
  outdated draft after another user's save.
- Factory action test from a draft and from an active instance.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| "Draft is outdated" | Another user saved the active instance; total ETag changed |
| Child cannot be created in edit mode | `with draft` missing on the composition association |
| Validation error appears only after Save, not on Prepare | Validation not listed in `Prepare` |
| Old error message stays | `%state_area` not cleared in the validation |
| Changed field not visible after change | Missing side effect |

## 19. Alternatives and trade-offs

| Option | When |
| --- | --- |
| Draft | Fiori elements transactional apps with object pages, long editing, derived values |
| Non-draft UI | Very simple list-based maintenance (inline edit of a few fields) or performance-critical mass maintenance |
| Non-draft API | Web APIs and EML consumers |
| Collaborative draft | Several users must edit the same object at the same time (check release) |

## 20. Real-world enterprise scenarios

- **Retail article enrichment.** Category managers edit 30+ attributes over
  several sessions; draft with state messages per attribute group and a
  completeness indicator updated through side effects.
- **Purchasing approval.** Requesters edit drafts; approvers act on active
  instances only.
- **Supply-chain exception cockpit.** Non-draft: planners execute actions on
  alerts; no long editing.

## 21. Hands-on exercises

1. Enable draft on a non-draft copy of the PRA BO and record every change
   you had to make.
2. Open the same request as two users; reproduce the lock message and the
   outdated draft.
3. Remove `Item~validateQuantity` from `Prepare` and observe when the error
   appears.
4. Implement `draft action Edit with additional implementation` that writes
   an application log entry - and decide whether that is a good idea.

## 22. Exercises with reference solutions

**Exercise 1.** Why does a draft BO need `%tky` and not only `%key`?

*Solution.* Active and draft instance share the same key values; only
`%is_draft` distinguishes them (SRC-RAP-004). `%tky` contains both.

**Exercise 2.** What does the total ETag protect against?

*Solution.* Activating or resuming a draft whose active instance was
changed by someone else after the draft was created.

**Exercise 3.** In exercise 4 above: is writing an application log in
`Edit` with additional implementation a good idea?

*Solution.* Usually not. `Edit` runs in the interaction phase; a log that
must be persisted needs a database write, which the phase forbids, and the
log would record edits that are later discarded. Log on save (late save) or
raise an event instead.

**Exercise 4.** A determination on modify reads `LocalLastChangedBy` to
decide something. Why does it behave strangely in draft?

*Solution.* Admin fields are not updated automatically in draft tables
(SRC-RAP-004), so the value is that of the active instance at edit time.

## 23. Interview questions and answers

1. **Why does Fiori need draft?**
   Because Fiori apps are stateless; draft stores intermediate state in
   draft tables so long editing, immediate derivations and resuming are
   possible.
2. **How many drafts can exist for one active instance?**
   At most one, with the same key.
3. **Which draft actions exist?**
   Edit, Activate, Discard, Resume and the determine action Prepare (plus
   Share for collaborative draft).
4. **What happens on Activate?**
   Prepare runs; if successful the draft data goes through the normal save
   sequence into the active tables and the draft is deleted.
5. **What is Resume for?**
   Continuing an existing draft after its exclusive lock expired: lock again
   and check the total ETag.
6. **Who writes the draft tables?**
   Only the framework, for all implementation types.
7. **What must the draft table contain?**
   All CDS elements, the `%admin` include and, with late numbering, a draft
   UUID.
8. **Exclusive versus collaborative draft?**
   One owner versus several users working on the same draft, enabled by
   `with collaborative draft` and `draft action Share`.
9. **Name two restrictions of draft BOs.**
   For example: admin fields not updated in drafts; no direct creates of
   child instances; no create-by-association over non-composition
   associations for drafts.
10. **Why must validations be listed in Prepare?**
    So the UI can run them before activation and show messages while the
    user is still editing.
11. **How do you create a draft with EML?**
    `CREATE` with `%is_draft = if_abap_behv=>mk-on`, then `COMMIT ENTITIES`.

## 24. Mastery checklist

- [ ] I can enable draft for an existing managed BO.
- [ ] I can explain the draft life cycle and locks.
- [ ] I can write `%tky`-safe handler code.
- [ ] I can design validations with state messages for draft.
- [ ] I can operate drafts through EML.
- [ ] I know the documented restrictions of draft BOs.

## 25. Related topics

- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md)
- [SAP-RAP-MANAGED-001](02-managed-business-objects.md)
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md)
- [SAP-RAP-EML-001](05-eml.md)
- [SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md)
- [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md)
- [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md)
- [SAP-RAP-TESTING-001](10-rap-testing.md)

## 26. Official documentation and references

- SRC-RAP-004 - SAP Help, Draft.
- SRC-RAP-005 - SAP Help, Collaborative Draft.
- SRC-RAP-016 - ABAP cheat sheet, RAP BDL (draft actions, total ETag, draft table).
- SRC-RAP-015 - ABAP cheat sheet, ABAP EML.
- SRC-RAP-007 - SAP Help, Side Effects.
- SRC-RAP-018, SRC-RAP-019 - RAP100 and RAP110 workshops.

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for concepts and restrictions (SAP Help read in full); medium for EML draft action details |
| Verified against | SRC-RAP-004, SRC-RAP-005, SRC-RAP-016 |
| Not verified | Minimum releases for draft and collaborative draft; lock expiry and draft cleanup timeouts; exact key typing of draft actions in EML. No code was executed. |
