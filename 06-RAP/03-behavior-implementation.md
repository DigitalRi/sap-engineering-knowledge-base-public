---
id: SAP-RAP-BEHAVIOR-001
title: Behavior implementation - determinations, validations, actions, feature and authorization control
domain: RAP
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-RAP-MANAGED-001
related_topics:
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-MANAGED-001
  - SAP-RAP-DRAFT-001
  - SAP-RAP-EML-001
  - SAP-RAP-EVENTS-001
  - SAP-RAP-ODATA-001
  - SAP-RAP-PROJECTS-001
  - SAP-RAP-TESTING-001
  - SAP-RAP-UNMANAGED-001
  - SAP-SEC-AUTH-001
  - SAP-PATTERN-INTEGRATION-001
  - SAP-PATTERN-DATA-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "S/4HANA 2022+ for determinations, validations, actions and feature control; determine actions and side effects with S/4HANA 2023+ (RAP110 baseline); default functions: requires_verification"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 12
tags: [rap, determination, validation, action, factory-action, function, feature-control, authorization-control, side-effects, messages, determine-action, precheck]
aliases: [RAP behavior pool, RAP handler methods, dynamic feature control, instance authorization, RAP messages]
sources: [SRC-RAP-015, SRC-RAP-016, SRC-RAP-010, SRC-RAP-011, SRC-RAP-007, SRC-RAP-018, SRC-RAP-019, SRC-RAP-001]
---

# Behavior implementation - determinations, validations, actions, feature and authorization control

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 12 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | High - this is where RAP projects spend most of their effort and where interviews go deep. |
| Future relevance | High - the same handler patterns apply to extensions of SAP's own RAP BOs (RAP extensibility). |
| Clean Core relevance | Level A when the logic uses released APIs only. |
| Products and releases | S/4HANA 2022+ (2023+ for determine actions and side effects), S/4HANA Cloud Public Edition, BTP ABAP environment |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

The behavior definition declares *what* a business object can do; the
behavior pool implements *how*. This module covers every kind of behavior
you implement in a managed BO, with the PRA example from
[SAP-RAP-MANAGED-001](02-managed-business-objects.md):

| Behavior | BDEF keyword | Handler method kind | Runs in |
| --- | --- | --- | --- |
| Determination | `determination x on modify / on save` | `FOR DETERMINE ON MODIFY / ON SAVE` | Interaction phase / early save (finalize) |
| Validation | `validation x on save` | `FOR VALIDATE ON SAVE` | Early save (check before save) |
| Action | `action`, `static action`, `factory action`, `internal action` | `FOR MODIFY ... FOR ACTION` | Interaction phase |
| Function | `function`, `static function` | `FOR READ ... FOR FUNCTION` | Interaction phase (read-only) |
| Instance feature control | `features : instance` | `FOR INSTANCE FEATURES` | Interaction phase, also for UI rendering |
| Global feature control | `features : global` | `FOR GLOBAL FEATURES` | Interaction phase |
| Instance / global authorization | `authorization master ( global, instance )` | `FOR INSTANCE AUTHORIZATION` / `FOR GLOBAL AUTHORIZATION` | Interaction phase |
| Precheck | `( precheck )` on an operation | `FOR PRECHECK` | Before the operation enters the buffer |
| Determine action | `determine action x { ... }` | none - executes assigned determinations and validations | On request (UI or EML) |
| Side effects | `side effects { ... }` | none - metadata for the UI | Evaluated by the Fiori client |

Two rules apply to all of them:

1. **Every handler is mass-enabled.** It receives a table of keys and must
   process all of them.
2. **Communication goes through response parameters**: `mapped` (new keys),
   `failed` (which instances failed and why), `reported` (messages). There
   is no `sy-subrc` and no exception to the caller.

The complete implementation is in
[`zbp_r_pra_request.locals_imp.abap`](../30-Code-Examples/rap/zbp_r_pra_request.locals_imp.abap).

## 2. Learning objectives

After this module you can:

- Decide whether a rule is a determination, a validation, an action or
  feature control, and choose its trigger.
- Implement determinations and validations idempotently, including state
  messages for draft.
- Implement instance, static, factory and internal actions with parameters
  and results.
- Implement functions.
- Implement static, global and instance feature control.
- Implement global and instance authorization control and know how it
  relates to CDS access control.
- Raise messages with the correct target (`%element`, `%path`,
  `%state_area`) and severity.
- Declare side effects and determine actions for a Fiori elements UI.

## 3. Prerequisites

- [SAP-RAP-MANAGED-001](02-managed-business-objects.md) - the PRA BO and its BDEF.
- ABAP EML basics (`READ ENTITIES`, `MODIFY ENTITIES`); details in
  [SAP-RAP-EML-001](05-eml.md).

## 4. Conceptual explanation

### 4.1 Determinations

A determination computes values. It is triggered by operations (`create`,
`update`, `delete`) or by changes to listed fields (`field A, B`).

- **On modify** determinations run in the interaction phase, immediately
  after the triggering change. They are the right place for defaults and
  derived values that the user should see while editing (draft).
- **On save** determinations run in the early save phase (finalize). They
  are the right place for values that should be computed once, shortly
  before persistence - for example a semantic number.

> **SAP official:** The execution order of several determinations with the
> same trigger is not defined (SRC-RAP-016). Do not write determination B so
> that it depends on determination A having run first. If you need an
> order, call internal actions from one determination.

A determination cannot reject a change: it has `reported` but no `failed`.
If computing a value fails, report a message and let a validation stop the
save.

### 4.2 Validations

A validation checks consistency and can stop the save. Validations run only
**on save** (early save, check before save), triggered by `create`,
`update`, `delete` or listed fields. When a validation fills `failed`, the
whole save fails - all or nothing (SRC-RAP-016). In a draft scenario,
validations also run when the `Prepare` determine action is executed (see
[SAP-RAP-DRAFT-001](04-draft-handling.md)).

Because validations run again and again in draft mode, they must:

- clear their earlier messages (by appending an entry with only `%tky` and
  `%state_area` to `reported`);
- be **idempotent** - the same data must always give the same result;
- never change data.

### 4.3 Actions

An action is a non-standard modifying operation: *submit*, *approve*,
*copy*, *recalculate*.

| Variant | BDEF | Key input | Typical use |
| --- | --- | --- | --- |
| Instance action | `action submit result [1] $self;` | Instance keys | State changes |
| Action with parameter | `action approve parameter ZD_PRA_Decision ...` | Keys plus `%param` | Reason, comment, target date |
| Static action | `static action massClose;` | No instance (`%cid`, `%param`) | Operations not bound to an instance |
| Factory action | `factory action copyRequest [1];` | Source instance | Creating new instances (copy, create-from-template) |
| Static default factory action | `static default factory action ...` | No instance | Custom create dialog with parameters (SRC-RAP-019) |
| Internal action | `internal action recalcTotal;` | Instance keys | Reusable logic callable only from inside the BO |
| Repeatable action | `repeatable action ...` | Same key may appear several times in one request | Bulk operations on the same instance |

Options: `features : instance | global`, `precheck`, `authorization :
global | instance | update | none`, `lock : none` (SRC-RAP-016). Results:
`result [1] $self` returns the changed instance, `result [0..*] Entity` or
an abstract entity for arbitrary result structures.

> **Recommended practice:** Return `$self` from state-changing actions.
> Fiori elements then refreshes the instance without a separate read, and
> EML consumers get the new state immediately.

### 4.4 Functions

A function is a read-only operation with a result: *get statistics*,
*simulate price*, *check availability*. It cannot change the buffer. In
the behavior pool it is implemented as `FOR READ ... FOR FUNCTION`.

### 4.5 Feature control

Feature control decides whether an operation, action or field is
**available** in the current state:

| Kind | Declaration | Decided by | Example |
| --- | --- | --- | --- |
| Static | `field ( readonly ) X; field ( mandatory ) Y;` `internal create;` | BDEF only | Key fields read-only |
| Global | `create ( features : global );` | `FOR GLOBAL FEATURES` - no instance | Disable create outside business hours or when a switch is off |
| Instance | `update ( features : instance ); action ( features : instance ) approve ...; field ( features : instance ) Z;` | `FOR INSTANCE FEATURES` - per instance | Approve only when status is Submitted |

Field-level options: `readonly`, `readonly : update`, `mandatory`,
`mandatory : create`, `suppress` and `features : instance`
(SRC-RAP-016). Instance feature control for fields returns
`if_abap_behv=>fc-f-read_only`, `fc-f-mandatory`, `fc-f-unrestricted` and
similar values.

> **Technical restriction:** Feature control is exposed to the UI only in
> UI service bindings, but it is **enforced** for every consumer that does
> not use `IN LOCAL MODE` (SRC-RAP-006, SRC-RAP-015).

### 4.6 Authorization control

RAP separates read and change authorization:

- **Read**: CDS access control (DCL) on the view entities. The BO never
  returns rows the user may not see.
- **Change**: authorization control in the BDEF -
  `authorization master ( global | instance | global, instance | none )`
  on the root, `authorization dependent by _Assoc` on children, and
  per-operation overrides such as `create ( authorization : global )` or
  `delete ( authorization : update )` (SRC-RAP-016).

Global authorization answers "may this user do X at all?" without instance
data (for create, static actions). Instance authorization answers "may this
user do X on this instance?" and typically uses `AUTHORITY-CHECK` with a
field from the instance (company code, plant, purchasing group).

> **Recommended practice:** Implement global authorization even when you
> have instance authorization. It lets the UI hide the Create button and
> gives a fast "no" before instances are read.

### 4.7 Prechecks

`update ( precheck )` or `action ( precheck ) x` adds a handler `FOR
PRECHECK` that runs *before* the change reaches the transactional buffer.
Use it to reject input that must never enter the buffer, for example an
invalid combination that would make determinations fail. Prechecks are
skipped `IN LOCAL MODE` (SRC-RAP-015).

### 4.8 Messages

Messages go into `reported-<entity>` with `%msg` (an object implementing
`IF_ABAP_BEHV_MESSAGE`). Options:

- `new_message( id = 'ZPRA' number = '001' severity = ... v1 = ... )` -
  inherited from `CL_ABAP_BEHAVIOR_HANDLER`, uses a T100 message class.
- `new_message_with_text( severity = ... text = ... )` - free text,
  convenient for examples, but not translatable.
- An own exception class that implements `IF_ABAP_BEHV_MESSAGE` and
  `IF_T100_DYN_MSG`; SAP's RAP100 workshop uses this pattern (SRC-RAP-018).

Targets:

- `%element-<Field> = if_abap_behv=>mk-on` - the UI highlights the field.
- `%path` - for messages on child instances, the path to the root so that
  Fiori shows them in the right context.
- `%state_area` - groups **state messages** of a validation; in draft they
  stay attached to the instance until the validation clears them.
- Severity: error, warning, information, success (`if_abap_behv_message=>severity-...`).

> **Recommended practice:** Use a message class and `new_message( )` in
> production code. Free-text messages cannot be translated and cannot be
> searched by message number in support.

### 4.9 Side effects and determine actions

**Side effects** tell a Fiori elements UI what to reload after a change:
`field Quantity affects field _Request.TotalAmount;` makes the UI reload
the total when the quantity changes. Sources can be fields, actions,
determine actions, `$self` or events; targets can be fields (also `*` and
association paths), permissions (feature control results), entities and
messages (SRC-RAP-007). Projections must declare `use side effects;`.

**Determine actions** bundle determinations and validations that a
consumer can execute on demand - for example "check completeness" while
the user is still editing a draft. Only determinations and validations
**on save** can be assigned (SRC-RAP-016). `Prepare` is the draft-specific
determine action executed before activation.

## 5. Internal working and architecture

### 5.1 Handler method signatures

| Kind | Declaration pattern |
| --- | --- |
| Determination on modify | `METHODS m FOR DETERMINE ON MODIFY IMPORTING keys FOR Entity~det.` |
| Determination on save | `METHODS m FOR DETERMINE ON SAVE IMPORTING keys FOR Entity~det.` |
| Validation | `METHODS m FOR VALIDATE ON SAVE IMPORTING keys FOR Entity~val.` |
| Action | `METHODS m FOR MODIFY IMPORTING keys FOR ACTION Entity~act RESULT result.` |
| Function | `METHODS m FOR READ IMPORTING keys FOR FUNCTION Entity~fct RESULT result.` |
| Instance features | `METHODS m FOR INSTANCE FEATURES IMPORTING keys REQUEST requested_features FOR Entity RESULT result.` |
| Global features | `METHODS m FOR GLOBAL FEATURES IMPORTING REQUEST requested_features FOR Entity RESULT result.` |
| Instance authorization | `METHODS m FOR INSTANCE AUTHORIZATION IMPORTING keys REQUEST requested_authorizations FOR Entity RESULT result.` |
| Global authorization | `METHODS m FOR GLOBAL AUTHORIZATION IMPORTING REQUEST requested_authorizations FOR Entity RESULT result.` |
| Precheck | `METHODS m FOR PRECHECK IMPORTING entities FOR UPDATE Entity.` |

The response parameters `mapped`, `failed` and `reported` are implicit
changing parameters where the method kind allows them (SRC-RAP-015).

### 5.2 Component groups you use every day

| Component | Meaning |
| --- | --- |
| `%tky` | Transactional key: key fields plus `%is_draft` (and `%pid` with late numbering). Use it to identify instances in draft BOs. |
| `%key` | Key fields only |
| `%is_draft` | `if_abap_behv=>mk-on` for draft instances, `mk-off` for active ones |
| `%cid`, `%cid_ref` | Content ID of an instance created in the same request, and a reference to it |
| `%param` | Action parameter (input) or action result (output) |
| `%control` | Which fields are provided or requested (`if_abap_behv=>mk-on`) |
| `%msg`, `%element`, `%path`, `%state_area` | Message object and its targets |
| `%fail-cause` | Reason in `failed` (for example unauthorized, locked, not found) |

### 5.3 Sequence inside one request

```mermaid
sequenceDiagram
  participant C as Consumer
  participant RT as RAP runtime
  participant AU as Authorization / features
  participant PC as Precheck
  participant BUF as Buffer
  participant DM as Determinations on modify
  participant ACT as Action handler
  C->>RT: UPDATE field Quantity, EXECUTE submit
  RT->>AU: instance authorization (update, submit)
  RT->>AU: instance features (update, submit enabled?)
  RT->>PC: precheck (if declared)
  RT->>BUF: apply update
  RT->>DM: triggerTotal (field Quantity)
  DM->>BUF: EXECUTE recalcTotal IN LOCAL MODE
  RT->>ACT: submit
  ACT->>BUF: UPDATE OverallStatus IN LOCAL MODE
  ACT-->>RT: result $self
  RT-->>C: mapped / failed / reported, result
```

## 6. Business use cases

- **Status workflows**: actions for each transition, instance feature
  control to allow only valid transitions, events on final states.
- **Defaults**: requester, company code from user parameters, currency from
  company code - determinations on modify.
- **Completeness checks** for retail article enrichment: validations on
  save plus a determine action "check completeness" the category manager
  can trigger while editing.
- **Copy and template creation**: factory actions.
- **Simulation**: functions that compute a price or availability without
  changing data.

## 7. Technical use cases

- Internal actions as the single place for recalculation logic that
  several determinations need.
- Prechecks to protect expensive determinations from obviously invalid
  input.
- Functions as read APIs over computed data that does not fit a CDS view.
- Side effects to keep Fiori object pages consistent without full reloads.

## 8. Step-by-step implementation

1. Declare the behavior in the BDEF (determination, validation, action ...).
2. Use the ADT quick fix "Add missing method" to create the handler method
   declaration and an empty implementation.
3. In the implementation: read what you need with `READ ENTITIES ... IN
   LOCAL MODE` for all keys at once.
4. Compute or check.
5. Write with `MODIFY ENTITIES ... IN LOCAL MODE` (determinations, actions)
   or fill `failed` and `reported` (validations).
6. Map the responses of your internal EML calls to the method's own
   responses (`reported = CORRESPONDING #( DEEP update_reported )`).
7. Add the behavior to the projection BDEF (`use action ...`).
8. Add UI annotations for actions (`#FOR_ACTION`) and side effects.
9. Write unit tests (module 10).

## 9. Code examples

All examples belong to the PRA BO. The complete code with all methods is in
[`zbp_r_pra_request.locals_imp.abap`](../30-Code-Examples/rap/zbp_r_pra_request.locals_imp.abap).

### 9.1 Determination on modify - defaults

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | BDEF `ZR_PRA_REQUEST` (`determination setInitialValues on modify { create; }`) |
| Required released APIs | `CL_ABAP_CONTEXT_INFO` |
| Clean Core | Level A |
| Known limitations | None beyond the example scope |
| Verification | Illustrative or pseudocode |

```abap
METHOD setinitialvalues.
  READ ENTITIES OF zr_pra_request IN LOCAL MODE
    ENTITY Request
      FIELDS ( OverallStatus Requester ) WITH CORRESPONDING #( keys )
    RESULT DATA(requests).

  " Idempotent: only instances that have no status yet.
  DELETE requests WHERE OverallStatus IS NOT INITIAL.
  CHECK requests IS NOT INITIAL.

  DATA(user) = cl_abap_context_info=>get_user_technical_name( ).

  MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
    ENTITY Request
      UPDATE FIELDS ( OverallStatus Requester )
      WITH VALUE #( FOR r IN requests
                    ( %tky = r-%tky OverallStatus = status-open Requester = user ) )
    REPORTED DATA(update_reported).

  reported = CORRESPONDING #( DEEP update_reported ).
ENDMETHOD.
```

### 9.2 Validation with state messages

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | BDEF `validation validateCompanyCode on save { create; field CompanyCode; }` |
| Required released APIs | `I_CompanyCode` (release state: confirm in target system) |
| Clean Core | Level A |
| Known limitations | Free-text message for brevity; use a message class in production. |
| Verification | Illustrative or pseudocode |

```abap
METHOD validatecompanycode.
  READ ENTITIES OF zr_pra_request IN LOCAL MODE
    ENTITY Request
      FIELDS ( CompanyCode ) WITH CORRESPONDING #( keys )
    RESULT DATA(requests).

  IF requests IS NOT INITIAL.
    SELECT FROM I_CompanyCode
      FIELDS CompanyCode
      FOR ALL ENTRIES IN @requests
      WHERE CompanyCode = @requests-CompanyCode
      INTO TABLE @DATA(valid_codes).
  ENDIF.

  LOOP AT requests INTO DATA(request).
    " 1) Invalidate earlier state messages of this validation.
    APPEND VALUE #( %tky = request-%tky %state_area = 'VALIDATE_CC' ) TO reported-request.

    " 2) Check and report.
    IF request-CompanyCode IS INITIAL
       OR NOT line_exists( valid_codes[ CompanyCode = request-CompanyCode ] ).
      APPEND VALUE #( %tky = request-%tky ) TO failed-request.
      APPEND VALUE #( %tky                 = request-%tky
                      %state_area          = 'VALIDATE_CC'
                      %msg                 = new_message_with_text(
                                               severity = if_abap_behv_message=>severity-error
                                               text     = |Company code { request-CompanyCode } is not valid| )
                      %element-CompanyCode = if_abap_behv=>mk-on ) TO reported-request.
    ENDIF.
  ENDLOOP.
ENDMETHOD.
```

### 9.3 Action with parameter and input check

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | `action ( features : instance ) reject parameter ZD_PRA_Decision result [1] $self;`, abstract entity [`ZD_PRA_Decision`](../30-Code-Examples/rap/zd_pra_parameters.asddls) |
| Required released APIs | `CL_ABAP_CONTEXT_INFO` |
| Clean Core | Level A |
| Known limitations | Mandatory parameter check done in code; newer releases may offer declarative mandatory parameters - not verified. |
| Verification | Illustrative or pseudocode |

```abap
METHOD reject.
  DATA valid_keys LIKE keys.
  LOOP AT keys INTO DATA(key).
    IF key-%param-ApprovalComment IS INITIAL.
      APPEND VALUE #( %tky = key-%tky ) TO failed-request.
      APPEND VALUE #( %tky = key-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = 'Enter a reason for the rejection' ) ) TO reported-request.
    ELSE.
      APPEND key TO valid_keys.
    ENDIF.
  ENDLOOP.
  CHECK valid_keys IS NOT INITIAL.

  MODIFY ENTITIES OF zr_pra_request IN LOCAL MODE
    ENTITY Request
      UPDATE FIELDS ( OverallStatus Approver ApprovalComment )
      WITH VALUE #( FOR k IN valid_keys
                    ( %tky            = k-%tky
                      OverallStatus   = status-rejected
                      Approver        = cl_abap_context_info=>get_user_technical_name( )
                      ApprovalComment = k-%param-ApprovalComment ) ).

  READ ENTITIES OF zr_pra_request IN LOCAL MODE
    ENTITY Request ALL FIELDS WITH CORRESPONDING #( valid_keys )
    RESULT DATA(requests).
  result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).
ENDMETHOD.
```

### 9.4 Instance feature control

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | `features : instance` on update, delete, `_Item` create, actions and field `ApprovalComment` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | `%assoc-_Item` component name for create-by-association feature control: verify in ADT (code completion). |
| Verification | Illustrative or pseudocode |

```abap
METHOD get_instance_features.
  READ ENTITIES OF zr_pra_request IN LOCAL MODE
    ENTITY Request
      FIELDS ( OverallStatus ) WITH CORRESPONDING #( keys )
    RESULT DATA(requests)
    FAILED failed.

  result = VALUE #( FOR r IN requests
    LET is_open      = xsdbool( r-OverallStatus = status-open )
        is_submitted = xsdbool( r-OverallStatus = status-submitted )
        is_active    = xsdbool( r-%is_draft = if_abap_behv=>mk-off ) IN
    ( %tky                   = r-%tky
      %update                = COND #( WHEN is_open = abap_true
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
      %action-approve        = COND #( WHEN is_submitted = abap_true AND is_active = abap_true
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
      %field-ApprovalComment = COND #( WHEN is_submitted = abap_true
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only ) ) ).
ENDMETHOD.
```

### 9.5 Global feature control, static action, function, precheck

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | Requires target-system verification |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | BDEF additions shown in the comment; abstract entity `ZD_PRA_Stats` (not in the example files) |
| Required released APIs | `CL_ABAP_CONTEXT_INFO` |
| Clean Core | Level A |
| Known limitations | Not part of the PRA files; signatures follow the BDL and EML cheat sheets (SRC-RAP-015, SRC-RAP-016). Static function result typing and component names must be checked in ADT. |
| Verification | Illustrative or pseudocode |

```abap
" BDEF additions:
"   create ( features : global, authorization : global );
"   update ( features : instance, precheck );
"   static action ( authorization : global ) closeOldRequests parameter ZD_PRA_CloseParam;
"   static function getStatistics result [1] ZD_PRA_Stats;

METHODS get_global_features FOR GLOBAL FEATURES
  IMPORTING REQUEST requested_features FOR Request RESULT result.
METHODS precheck_update FOR PRECHECK
  IMPORTING entities FOR UPDATE Request.
METHODS closeoldrequests FOR MODIFY
  IMPORTING keys FOR ACTION Request~closeOldRequests.
METHODS getstatistics FOR READ
  IMPORTING keys FOR FUNCTION Request~getStatistics RESULT result.

METHOD get_global_features.
  " Example rule: no new requests on the last day of the fiscal year closing.
  DATA(today) = cl_abap_context_info=>get_system_date( ).
  result-%create = COND #( WHEN today+4(4) = '1231'
                           THEN if_abap_behv=>fc-o-disabled
                           ELSE if_abap_behv=>fc-o-enabled ).
ENDMETHOD.

METHOD precheck_update.
  " Reject before the buffer is touched: description must not be blanked.
  LOOP AT entities INTO DATA(entity)
       WHERE %control-Description = if_abap_behv=>mk-on AND Description IS INITIAL.
    APPEND VALUE #( %tky = entity-%tky ) TO failed-request.
    APPEND VALUE #( %tky = entity-%tky
                    %msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-error
                             text     = 'Description must not be empty' )
                    %element-Description = if_abap_behv=>mk-on ) TO reported-request.
  ENDLOOP.
ENDMETHOD.

METHOD closeoldrequests.
  " Static action: no instance keys; %cid and %param identify the call.
  DATA(param) = keys[ 1 ]-%param.
  " ... select open requests older than param-OlderThanDays and update them
  "     with MODIFY ENTITIES IN LOCAL MODE (set-based)
ENDMETHOD.

METHOD getstatistics.
  " Function: read-only. Compute and return; never MODIFY here.
  SELECT FROM zr_pra_request
    FIELDS COUNT( * ) AS OpenCount
    WHERE OverallStatus = 'O'
    INTO @DATA(open_count).
  result = VALUE #( FOR key IN keys ( %cid = key-%cid
                                      %param-OpenCount = open_count ) ).
ENDMETHOD.
```

### 9.6 Authorization control

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | Custom authorization objects `ZPRA_CC`, `ZPRA_APPR` (fields BUKRS, ACTVT) |
| Required released APIs | None (`AUTHORITY-CHECK` on own objects) |
| Clean Core | Level A |
| Known limitations | Activity values are examples. |
| Verification | Illustrative or pseudocode |

```abap
METHOD get_global_authorizations.
  IF requested_authorizations-%create = if_abap_behv=>mk-on.
    AUTHORITY-CHECK OBJECT 'ZPRA_CC' ID 'BUKRS' DUMMY ID 'ACTVT' FIELD '01'.
    result-%create = COND #( WHEN sy-subrc = 0
                             THEN if_abap_behv=>auth-allowed
                             ELSE if_abap_behv=>auth-unauthorized ).
  ENDIF.
ENDMETHOD.

METHOD get_instance_authorizations.
  READ ENTITIES OF zr_pra_request IN LOCAL MODE
    ENTITY Request FIELDS ( CompanyCode ) WITH CORRESPONDING #( keys )
    RESULT DATA(requests) FAILED failed.

  LOOP AT requests INTO DATA(request).
    AUTHORITY-CHECK OBJECT 'ZPRA_APPR'
      ID 'BUKRS' FIELD request-CompanyCode ID 'ACTVT' FIELD '16'.
    DATA(may_approve) = xsdbool( sy-subrc = 0 ).
    APPEND VALUE #( %tky            = request-%tky
                    %action-approve = COND #( WHEN may_approve = abap_true
                                              THEN if_abap_behv=>auth-allowed
                                              ELSE if_abap_behv=>auth-unauthorized ) )
      TO result.
  ENDLOOP.
ENDMETHOD.
```

### 9.7 Side effects and determine action in the BDEF

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+ (RAP110 baseline); BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | BDEF `ZR_PRA_REQUEST`; projection with `use side effects;` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | `checkCompleteness` is an additional determine action not contained in the example files. |
| Verification | Illustrative or pseudocode |

```abap
determine action checkCompleteness
{
  validation validateCompanyCode;
  validation validateHasItems;
  determination ( always ) setRequestId;   " always: run even if no trigger fired
}

side effects
{
  field CurrencyCode affects field TotalAmount;
  action submit affects field OverallStatus, permissions ( action approve, action reject );
  determine action checkCompleteness executed on field CompanyCode affects messages;
}
```

## 10. Explanation of the code

- **9.1** reads only the fields it needs, filters to instances that still
  need a default (idempotence) and writes once for all instances. The
  responses of the inner `MODIFY` are passed to the method's own
  `reported` with `CORRESPONDING #( DEEP ... )`.
- **9.2** shows the state-message pattern: first an "empty" entry with
  `%state_area` to remove old messages, then the new message in the same
  state area. `%element-CompanyCode` makes Fiori mark the field.
- **9.3** shows that an action can reject some keys (failed) and process
  others; the result contains only the processed instances.
- **9.4** combines operation, action and field control in one result line
  per instance. Approve is enabled only for active instances: approving a
  draft would make no business sense.
- **9.5**: global feature control has no keys; prechecks receive the
  *entities* (input), not keys; static actions identify calls by `%cid`;
  functions return results but must not modify.
- **9.6**: global authorization checks with `DUMMY` for the instance field;
  instance authorization reads the company code once for all keys.
- **9.7**: the determine action lets the UI run checks on demand; side
  effects tell the UI what to reload.

## 11. Diagrams

### 11.1 Choosing the right behavior

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  Q1{Does the rule change data?}
  Q1 -- no --> Q2{Does it reject data?}
  Q2 -- yes, on save --> VAL[Validation on save]
  Q2 -- yes, before buffer --> PRE[Precheck]
  Q2 -- no, it decides availability --> FC[Feature control]
  Q2 -- no, it returns information --> FUN[Function]
  Q1 -- yes --> Q3{Triggered by the user explicitly?}
  Q3 -- yes --> ACT[Action - instance, static or factory]
  Q3 -- no --> Q4{Must the user see the result while editing?}
  Q4 -- yes --> DOM[Determination on modify]
  Q4 -- no --> DOS[Determination on save]
  ACT --> AUTH[Add authorization and feature control]
```

### 11.2 Draft validation round trip with state messages

```mermaid
sequenceDiagram
  participant UI as Object page (draft)
  participant RT as RAP runtime
  participant V as validateCompanyCode
  UI->>RT: Save (Activate)
  RT->>V: Prepare - validation runs on draft
  V-->>RT: failed + reported (state area VALIDATE_CC)
  RT-->>UI: error on field CompanyCode, draft kept
  UI->>RT: PATCH CompanyCode = 1010
  UI->>RT: Save (Activate)
  RT->>V: validation runs again
  V-->>RT: empty state area entry - message removed
  RT-->>UI: activated
```

## 12. Best practices

- One handler class per entity; one method per behavior; shared logic in
  private helper methods or internal actions.
- Read once, write once per handler call. Never loop over keys with one
  `READ ENTITIES` per key.
- Always propagate responses of inner EML calls.
- Use `IN LOCAL MODE` inside the BO; never call your own BO without it from
  its behavior pool unless you deliberately want checks.
- Keep determinations on modify cheap; move expensive logic to on save.
- Give every validation its own `%state_area` named after the validation.
- Return `$self` from state-changing actions.
- Declare side effects for every derived field shown on the object page.

## 13. Common mistakes

- Validations that do not clear old state messages: errors stay on the
  draft after the user fixed them.
- Determinations that write unconditionally (no idempotence check): endless
  re-triggering or unnecessary changes in every draft round trip.
- Using `keys[ 1 ]` instead of looping: only the first instance is
  processed in mass operations.
- Reading without `IN LOCAL MODE` inside the BO: authorization or feature
  control unexpectedly blocks internal processing.
- Forgetting `use action` in the projection: the action works in EML but
  not in the app.
- Implementing authorization only in feature control (disabled button):
  API consumers can still execute the action.

## 14. Anti-patterns

- **Validation that fixes data.** A validation must not modify; derive in a
  determination and validate the result.
- **Action that commits.** Actions run in the interaction phase; posting to
  other systems belongs in the late save or in an event handler.
- **Global variables as cross-handler state.** Handler instances are
  created by the runtime; state belongs in the buffer (managed) or in a
  deliberate buffer class (unmanaged).
- **Messages without targets.** A message without `%tky`/`%element` cannot
  be shown at the right place; users get a generic popup.

## 15. Performance considerations

- Determinations and validations are called with all affected keys -
  benefit from it with set-based `SELECT` and table expressions on sorted or
  hashed tables.
- Feature control is called often (every object page rendering). Read only
  the fields you need; avoid remote calls there.
- `FOR ALL ENTRIES` with an empty driver table selects everything - always
  guard it.
- Use side effects instead of `$self affects field *` everywhere: targeted
  side effects reduce payload.

## 16. Security considerations

- Authorization control is mandatory for user-facing BOs; feature control
  is not a security mechanism.
- Messages must not reveal data the user is not authorized to read (for
  example names of approvers in other company codes).
- `PRIVILEGED` EML and `IN LOCAL MODE` skip checks; document every use in
  code review.

## 17. Testing strategies

- Unit-test each handler method in isolation with the transactional buffer
  double (module 10): arrange buffer content, call the method, assert
  `result`, `failed`, `reported`.
- Test validations with valid and invalid data and assert that state
  messages are cleared.
- Test feature control for each status.
- Test authorization control with a test user or a test double for
  authority checks - check what your release offers.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Action button always disabled | Instance feature control result, authorization result, `use action` in projection, UI annotation `dataAction` name |
| Determination never runs | Trigger fields match the field names in the BDEF; on-save determinations run only at save/activation |
| Message shown on wrong instance | `%tky` vs `%key` in draft; `%path` for child messages |
| Validation error stays after fix | `%state_area` not cleared |
| Endless loop / dump in determination | Determination changes its own trigger field unconditionally |

## 19. Alternatives and trade-offs

| Need | Option A | Option B |
| --- | --- | --- |
| Derived value visible while editing | Determination on modify | Virtual element in CDS (read-only, calculated on read) |
| Consistency check | Validation on save | Precheck (earlier, but not in local mode and no draft state messages) |
| Ordered multi-step logic | Internal actions called from one determination | Several determinations (no guaranteed order) |
| Expensive check on demand | Determine action | Function returning findings (no messages on fields) |

## 20. Real-world enterprise scenarios

- **Article enrichment completeness.** Validations per attribute group,
  bundled in a determine action "Check completeness"; side effects reload
  the completeness indicator.
- **Approval thresholds.** Instance authorization uses the requisition
  total and the approver's limit from a custom table; feature control
  hides Approve when the limit is exceeded, authorization control enforces
  it.
- **Exception cockpit.** Static action "Acknowledge all of my alerts";
  function "Simulate reallocation" returns proposals without changing data.

## 21. Hands-on exercises

1. Add a determination `defaultCurrency` that sets the currency from the
   company code when the company code changes (read `I_CompanyCode`).
2. Add a validation that rejects items with a net price of zero, with a
   message on the item that Fiori shows in the item table.
3. Add a static function `getMyOpenRequests` returning the count of open
   requests of the current user.
4. Add global feature control that disables create when a custom switch
   table says the process is frozen.
5. Replace all `new_message_with_text( )` calls by a message class `ZPRA`.

## 22. Exercises with reference solutions

**Exercise 1.** A determination on modify sets `TotalAmount` whenever
`Quantity` changes on an item. The determination is on the item entity but
must update the request. How?

*Solution.* Read the parent with `READ ENTITIES ... ENTITY Item BY
\_Request`, then call an internal action on the request (`EXECUTE
recalcTotal`) or update the request directly with `MODIFY ENTITIES ...
ENTITY Request UPDATE`, both `IN LOCAL MODE`. The example uses the internal
action so the total logic exists once.

**Exercise 2.** Why does `approve` check `%is_draft` in feature control?

*Solution.* Approval is a decision on the saved, consistent data. On a
draft the data may be incomplete and could still change; enabling approve
only on active instances avoids approving something different from what is
later saved.

**Exercise 3.** A validation must also run when an item is deleted. Where
do you declare it?

*Solution.* On the entity whose consistency is affected. If "a request
needs at least one item" is checked on the request, a delete of an item
must trigger it; declare an item validation with trigger `delete` that
checks the parent, or trigger the request validation through a
determination. Check in your release which triggers each entity supports.

**Exercise 4.** Name the difference between a precheck and a validation.

*Solution.* A precheck runs before the change enters the buffer (interaction
phase) and prevents it; it is skipped in local mode. A validation runs on
save, on the buffered state, can be bundled in determine actions and
produces draft state messages.

## 23. Interview questions and answers

1. **Determination on modify versus on save?**
   On modify runs immediately after the triggering change in the
   interaction phase; on save runs once in the early save (finalize).
2. **Can a determination reject a change?**
   No. It has no `failed` response; use a validation or precheck.
3. **Why must validations clear state messages?**
   In draft, messages persist with the instance; without clearing, fixed
   errors stay visible.
4. **What is a factory action?**
   An action that creates new instances, for example a copy; it returns the
   new keys through `mapped`.
5. **What is the difference between an action and a function?**
   Actions may change data and run with locks; functions are read-only.
6. **Static versus instance feature control?**
   Static is fixed in the BDEF (`readonly`, `mandatory`); instance feature
   control is computed per instance at runtime.
7. **Where is read authorization implemented in RAP?**
   In CDS access control (DCL) on the view entities.
8. **What does `%state_area` do?**
   Groups state messages of one validation so they can be replaced or
   removed together.
9. **What is `%path` used for?**
   It links a message on a child instance to its parent/root so the UI can
   show it in context.
10. **What does a determine action do?**
    It executes a set of on-save determinations and validations on request,
    for example `Prepare` before draft activation.
11. **What problem do side effects solve?**
    They tell a stateless Fiori UI which fields, permissions or entities to
    reload after a change, avoiding stale data and full reloads.
12. **Why use internal actions?**
    To have one implementation of logic that several determinations or
    actions need, callable only inside the BO.
13. **What is a precheck?**
    A handler that runs before a modify operation enters the buffer and can
    reject it.

## 24. Mastery checklist

- [ ] I can map a business rule to the correct behavior kind.
- [ ] I can implement mass-enabled determinations, validations and actions.
- [ ] I can write validations with state messages and field targets.
- [ ] I can implement static, global and instance feature control.
- [ ] I can implement global and instance authorization.
- [ ] I can declare side effects and determine actions.

## 25. Related topics

- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md)
- [SAP-RAP-MANAGED-001](02-managed-business-objects.md)
- [SAP-RAP-DRAFT-001](04-draft-handling.md)
- [SAP-RAP-EML-001](05-eml.md)
- [SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md)
- [SAP-RAP-EVENTS-001](07-business-events.md)
- [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md)
- [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md)
- [SAP-RAP-TESTING-001](10-rap-testing.md)

## 26. Official documentation and references

- SRC-RAP-016 - ABAP cheat sheet, RAP BDL (all behavior keywords).
- SRC-RAP-015 - ABAP cheat sheet, ABAP EML (handler signatures, component groups, local mode).
- SRC-RAP-007 - SAP Help, Side Effects.
- SRC-RAP-010, SRC-RAP-011 - ABAP Keyword Documentation.
- SRC-RAP-018, SRC-RAP-019 - RAP100 and RAP110 workshops.

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for concepts and BDEF syntax (SAP cheat sheets and help read in full); medium for handler code details |
| Verified against | SRC-RAP-015, SRC-RAP-016, SRC-RAP-007 |
| Not verified | Exact component names for association feature control (`%assoc-...`); default functions; declarative mandatory action parameters; minimum release of determine actions and side effects on-premise (taken from RAP110's 2023 requirement). No code was activated or executed. |
