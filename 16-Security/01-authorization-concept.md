---
id: SAP-SEC-AUTH-001
title: ABAP authorization concept - authorization objects, roles, AUTHORITY-CHECK, and the ABAP Cloud IAM model
domain: SEC
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-ABAP-OO-001
related_topics:
  - SAP-SEC-CODING-001
  - SAP-SEC-CVA-001
  - SAP-SEC-BTP-001
  - SAP-SEC-SECRETS-001
  - SAP-CDS-DCL-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-CLOUD-ONPREM-001
  - SAP-SWE-TEST-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "AUTHORITY-CHECK: all releases; CDS access control: 7.40 SP10+; IAM apps and business catalogs: ABAP environment and S/4HANA Cloud (ADT 2.96+ for the tutorial flow)"
clean_core_status: context_dependent
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 12
tags: [authorization, authority-check, pfcg, su24, su53, authorization-object, actvt, iam-app, business-catalog, business-role, restriction-type, least-privilege, cds-access-control, rap-authorization]
aliases: [SAP authorization concept, PFCG roles, IAM app, Identity and Access Management in ABAP Cloud]
sources: [SRC-SEC-010, SRC-SEC-011, SRC-SEC-012, SRC-SEC-014, SRC-SEC-017, SRC-CDS-005]
---

# ABAP authorization concept - authorization objects, roles, AUTHORITY-CHECK, and the ABAP Cloud IAM model

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 12 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | High - missing or wrong authorization checks are among the most frequent findings in SAP security audits and code reviews. |
| Future relevance | High - the concept stays; ABAP Cloud adds IAM apps, business catalogs and restriction types on top of the same authorization objects. |
| Clean Core relevance | Context dependent - custom authorization objects and checks are fine at Level A; reading or changing standard role tables directly is not. |
| Products and releases | All ABAP-based products; IAM app model in SAP Business AI Platform (formerly SAP BTP) ABAP environment and S/4HANA Cloud |
| Deployment models | ECC, S/4HANA (all editions), ABAP environment |

## 1. Executive summary

SAP authorizations answer one question at run time: *may this user perform this activity on this data?* The answer comes from **authorizations** (value sets for the fields of an **authorization object**) that reach users through **roles**. The program asks the question with **`AUTHORITY-CHECK`** (explicit) or lets **CDS access control** filter data (implicit), and in RAP with **global and instance authorization** handlers.

Three facts that every ABAP developer must know:

1. **ABAP SQL performs no authorization checks** (SRC-SEC-017, SRC-SEC-010). A `SELECT` on `EKKO` returns all purchase orders of the client, whatever the user may see.
2. **Some statements check implicitly**, for example `CALL TRANSACTION ... WITH AUTHORITY-CHECK`, `LEAVE TO TRANSACTION`, `SUBMIT` for programs with an authorization group, and the file interface; many others do not (SRC-SEC-010).
3. **`sy-subrc` 0 does not always mean "authorized"**: it also means "no check was performed", for example in the update task or when a check indicator switches a check off (SRC-SEC-012).

In ABAP Cloud, the same authorization objects are bundled into **IAM apps**, **business catalogs** and **business roles**, with **restriction types** controlling which values administrators can maintain (SRC-SEC-014). In RAP and CDS, authorization is declared in the model and implemented in handlers or access controls - see [SAP-RAP-BEHAVIOR-001](../06-RAP/03-behavior-implementation.md) and [SAP-CDS-DCL-001](../05-CDS/04-access-control.md); this module links to them instead of repeating them.

## 2. Learning objectives

1. Explain authorization object, field, activity (`ACTVT`), authorization, profile, role and user assignment.
2. Write correct `AUTHORITY-CHECK` statements and interpret every `sy-subrc` value.
3. Use `DUMMY` correctly and avoid the `FOR USER` and "check once for all data" pitfalls.
4. Maintain authorization proposals (SU24) for custom transactions and services, and analyse failures with SU53 and the authorization trace.
5. Build the ABAP Cloud chain: authorization field, object, IAM app, restriction type, business catalog, business role.
6. Decide when to use explicit checks, CDS access control and RAP authorization handlers.
7. Make authorization logic testable with an injectable checker.

## 3. Prerequisites

- Object-oriented ABAP ([SAP-ABAP-OO-001](../02-Modern-ABAP/03-object-oriented-abap.md)).
- Helpful: CDS access control ([SAP-CDS-DCL-001](../05-CDS/04-access-control.md)) and RAP behavior ([SAP-RAP-BEHAVIOR-001](../06-RAP/03-behavior-implementation.md)).

## 4. Conceptual explanation

### 4.1 Building blocks

| Term | Meaning | Where maintained (classic) |
| --- | --- | --- |
| Authorization field | A field that can be checked, for example a plant, a sales organisation, an activity | SU20 / ADT in ABAP Cloud |
| Authorization object | Up to 10 fields checked together, for example "plant + activity" | SU21 / ADT |
| Activity (`ACTVT`) | Standard field for the operation: 01 create, 02 change, 03 display, 06 delete, and more (texts in `TACT`, allowed values per object in `TACTZ`) | Per object |
| Authorization | A set of allowed values for the fields of one object | PFCG |
| Role | Collection of authorizations and menu entries (single, composite, derived) | PFCG |
| Proposal values / check indicators | Which objects and values a transaction or service needs | SU24 |
| User master | User with assigned roles (profiles generated from roles) | SU01 |

> **SAP official:** `AUTHORITY-CHECK` checks one authorization object with 1 to 10 fields; field values can be up to 40 characters; `DUMMY` means a field is not checked (SRC-SEC-012).

### 4.2 `AUTHORITY-CHECK` and its return codes

```abap
AUTHORITY-CHECK OBJECT 'S_CARRID'
  ID 'CARRID' FIELD carrier
  ID 'ACTVT'  FIELD '03'.
```

| `sy-subrc` | Meaning (SRC-SEC-012) |
| --- | --- |
| 0 | Authorized, **or no check was performed** (for example check indicator off, update task) |
| 4 | User has authorizations for the object, but not for these values (also returned when the specified fields do not match the object) |
| 12 | User has no authorization for the object at all |
| 24 | No longer set by current releases (historically: wrong fields) |
| 40 | Invalid user (with `FOR USER`) |

Always branch on `sy-subrc <> 0` (deny), never on specific non-zero values only. In the **update task**, `AUTHORITY-CHECK` always returns 0 - checks belong in the dialog part before the update is registered (SRC-SEC-012).

### 4.3 `DUMMY` and "all values"

`ID 'X' DUMMY` skips the field. If **all** fields are `DUMMY`, the statement only checks that the user has *some* authorization for the object (`sy-subrc` 0 or 12). This is legitimate for a coarse "may use the app at all" check, but it is a frequent bug when developers mean "check for all values".

### 4.4 `FOR USER`

Standard ABAP allows checking another user with `FOR USER` (SRC-SEC-012). The keyword documentation warns about it: the user name must never come from outside the program without validation, and `sy-uname` should not be passed because the statement then checks a buffered user master differently from the normal check. In ABAP for Cloud Development the addition is not available, and the object name must be a literal (SRC-SEC-017).

### 4.5 Implicit checks and their gaps

| Statement | Implicit check? (SRC-SEC-010) |
| --- | --- |
| `CALL TRANSACTION tcode WITH AUTHORITY-CHECK` | Yes, `S_TCODE` and SU24 check indicators |
| `CALL TRANSACTION tcode` without the addition | No (unless an entry in the coupling table `TCDCOUPLES` requires it) |
| `LEAVE TO TRANSACTION` | Yes |
| `SUBMIT` of a program with authorization group | Yes (`S_PROGRAM`) |
| `SUBMIT` without authorization group | No |
| `OPEN DATASET` (file interface) | Yes (`S_DATASET`) |
| ABAP SQL (`SELECT`, `UPDATE`, ...) | **No** |
| CDS view entity read via ABAP SQL with access control | Yes, filtering by DCL (unless suppressed) |

### 4.6 Where to check

| Layer | Mechanism | Covered in |
| --- | --- | --- |
| Start of an app or service | `S_TCODE`, `S_SERVICE` / start authorizations, IAM app | This module |
| Read access to data sets | CDS access control (`DEFINE ROLE`, `pfcg_auth` aspect) | [SAP-CDS-DCL-001](../05-CDS/04-access-control.md) |
| Operations on business objects | RAP global and instance authorization | [SAP-RAP-BEHAVIOR-001](../06-RAP/03-behavior-implementation.md) |
| Business rules in classes, reports, APIs | Explicit `AUTHORITY-CHECK` | This module |
| Dynamic SQL filters from authorizations | `CL_AUTH_OBJECTS_TO_SQL` (classic) | This module, section 4.8 |

> **Recommended practice:** For RAP business objects, implement **global** authorization (cheap, no data read) as well as **instance** authorization, as recommended in [SAP-RAP-BEHAVIOR-001](../06-RAP/03-behavior-implementation.md). For read access, prefer CDS access control so that every consumer - OData, analytics, ABAP SQL - is filtered the same way.

### 4.7 ABAP Cloud: IAM apps, catalogs, restriction types, business roles

In the ABAP environment and S/4HANA Cloud, administrators do not use PFCG. The developer delivers the building blocks; the administrator builds business roles (SRC-SEC-014, SRC-SEC-017):

1. **Authorization field** (based on a data element) and **authorization object** (with `ACTVT` and permitted activities) - created in ADT.
2. **Access control** (DCL) for read filtering with `pfcg_auth`, and `AUTHORITY-CHECK` in behaviour implementations for modifications.
3. **Default authorization values** on the service binding (the cloud counterpart of SU24 proposals).
4. **IAM app** - assigns the service and authorization objects with values; published locally in development.
5. **Restriction field and restriction type** - let administrators restrict values (for example by country) in business roles.
6. **Business catalog** - groups IAM apps; published.
7. **Business role** - created by an administrator in the *Maintain Business Roles* app; contains catalogs, users and restrictions.

> **Technical restriction:** In ABAP for Cloud Development, the authorization object in `AUTHORITY-CHECK OBJECT` must be specified as a literal, not as a data object (SRC-SEC-017).

### 4.8 Generating SQL conditions from authorizations

For reports that read large data sets in classic ABAP, checking `AUTHORITY-CHECK` per row is slow. The keyword documentation names class `CL_AUTH_OBJECTS_TO_SQL`, which creates `WHERE` conditions from authorization objects so that the database returns only permitted rows (SRC-SEC-012). In ABAP Cloud and for new code, CDS access control is the equivalent and preferred approach.

> **Unverified:** The exact methods and release availability of `CL_AUTH_OBJECTS_TO_SQL` were not verified; check the class documentation in your system before use. It is not a released ABAP Cloud API to the author's knowledge.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    U[User] --> R[Business role / PFCG role]
    R --> P[Generated profile / authorizations]
    P --> UB[(User buffer)]
    APP[ABAP program] -- AUTHORITY-CHECK OBJECT --> K[Kernel check]
    K --> UB
    K -- sy-subrc --> APP
    SQL[ABAP SQL on CDS entity] --> DCL[CDS access control]
    DCL --> UB
    DCL -- WHERE additions --> DB[(Database)]
```

At logon the user's authorizations are loaded into the **user buffer**. `AUTHORITY-CHECK` compares the requested values with the buffered authorizations. CDS access control translates DCL conditions plus the user's authorization values into additional `WHERE` conditions. **SU53** shows the last failed check for a user; the **authorization trace** (transaction STAUTHTRACE in current releases; ST01 in older ones) records all checks during a scenario and is the basis for SU24 maintenance.

## 6. Business use cases

- **Purchasing:** buyers may change purchase orders only for their purchasing organisations; managers may display all.
- **Retail assortment:** category managers maintain article listings only for their merchandise categories and distribution chains.
- **Supply chain exceptions:** planners see only exceptions of their plants in a monitoring app.
- **IBP extraction monitoring:** support staff may restart extraction jobs but not change mapping configuration.

## 7. Technical use cases

- Custom authorization object for a custom field (for example a sales channel) not covered by standard objects.
- Coarse start check for a custom service plus fine-grained instance checks.
- Batch reports that must honour organisational restrictions efficiently.
- RFC-enabled function modules and OData services exposed to integration users with narrow authorizations.

## 8. Step-by-step implementation

### 8.1 Classic (on-premise, private cloud)

1. **Analyse the requirement:** which organisational fields and activities matter? Check if a standard object fits (SU21 search) before creating one.
2. **Create the authorization field(s) and object** in your namespace (SU20/SU21), with `ACTVT` and allowed activities.
3. **Implement checks** in the code (examples 9.1, 9.2) close to the business operation, before data is changed or shown.
4. **Maintain SU24** for the transaction or service: proposal values and check indicators, so that PFCG proposes the object when a role includes the app.
5. **Build or adapt roles** in PFCG (single role with organisational levels; derive per organisation).
6. **Test** with users that have exactly the intended role (positive and negative), analyse with SU53 and the trace.
7. **Document** the object and its fields for role administrators.

### 8.2 ABAP Cloud

Follow the SAP tutorial chain (SRC-SEC-014): authorization field, object, access control, `AUTHORITY-CHECK` in behaviour, default authorization values on the service binding, IAM app, restriction field and type, business catalog, then business role in the administrator apps.

## 9. Code examples

### 9.1 Classic check with correct handling of `sy-subrc`

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or private cloud, SAP ECC |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | On-premise, Private Cloud |
| Required objects | Authorization object `ZASSORT` with fields `ZMERCHCAT` (merchandise category) and `ACTVT`; message class `ZASSORT` |
| Required released APIs | None |
| Clean Core | Level A for the check itself (custom object) |
| Known limitations | Synthetic object; message handling simplified |
| Verification | Illustrative or pseudocode |

```abap
METHOD check_change_listing.
  " importing merch_category TYPE zmerchcat; raising zcx_assort_no_auth
  AUTHORITY-CHECK OBJECT 'ZASSORT'
    ID 'ZMERCHCAT' FIELD merch_category
    ID 'ACTVT'     FIELD '02'.          " 02 = change
  IF sy-subrc <> 0.                     " deny on any non-zero value
    RAISE EXCEPTION NEW zcx_assort_no_auth(
      textid         = zcx_assort_no_auth=>no_change_auth
      merch_category = merch_category ).
  ENDIF.
ENDMETHOD.
```

### 9.2 Avoiding per-row checks: check per organisational value

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or private cloud |
| Target release | 7.40 SP08+ syntax |
| ABAP language version | Standard ABAP |
| Deployment model | On-premise, Private Cloud |
| Required objects | `ZASSORT` as above; table `ZASSORT_LISTING` with field `MERCH_CATEGORY` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Number of distinct categories should be moderate; for large sets prefer CDS access control |
| Verification | Illustrative or pseudocode |

```abap
METHOD read_permitted_listings.
  " returning value(result) TYPE ztt_assort_listing
  SELECT DISTINCT merch_category FROM zassort_listing
    INTO TABLE @DATA(categories).

  DATA permitted TYPE RANGE OF zmerchcat.
  LOOP AT categories INTO DATA(category).
    AUTHORITY-CHECK OBJECT 'ZASSORT'
      ID 'ZMERCHCAT' FIELD category-merch_category
      ID 'ACTVT'     FIELD '03'.
    IF sy-subrc = 0.
      permitted = VALUE #( BASE permitted
                           ( sign = 'I' option = 'EQ' low = category-merch_category ) ).
    ENDIF.
  ENDLOOP.

  IF permitted IS INITIAL.
    RETURN.                              " empty range would select everything
  ENDIF.

  SELECT * FROM zassort_listing
    WHERE merch_category IN @permitted
    INTO TABLE @result.
ENDMETHOD.
```

### 9.3 Testable authorization: an injectable checker

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP Business AI Platform ABAP environment |
| Target release | S/4HANA 2022+ or ABAP environment (also works classic) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud, ABAP environment |
| Required objects | Authorization object `ZASSORT`; interface `ZIF_ASSORT_AUTH`; class `ZCL_ASSORT_AUTH` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Object name is a literal as required in ABAP for Cloud Development (SRC-SEC-017) |
| Verification | Illustrative or pseudocode |

```abap
INTERFACE zif_assort_auth PUBLIC.
  METHODS may_change
    IMPORTING merch_category TYPE zmerchcat
    RETURNING VALUE(result)  TYPE abap_bool.
ENDINTERFACE.

CLASS zcl_assort_auth DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_assort_auth.
ENDCLASS.

CLASS zcl_assort_auth IMPLEMENTATION.
  METHOD zif_assort_auth~may_change.
    AUTHORITY-CHECK OBJECT 'ZASSORT'
      ID 'ZMERCHCAT' FIELD merch_category
      ID 'ACTVT'     FIELD '02'.
    result = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.
ENDCLASS.

" Consumer receives the checker via constructor injection
CLASS zcl_listing_service DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS constructor IMPORTING auth TYPE REF TO zif_assort_auth OPTIONAL.
    METHODS change_listing IMPORTING merch_category TYPE zmerchcat
                           RAISING   zcx_assort_no_auth.
  PRIVATE SECTION.
    DATA auth TYPE REF TO zif_assort_auth.
ENDCLASS.

CLASS zcl_listing_service IMPLEMENTATION.
  METHOD constructor.
    me->auth = COND #( WHEN auth IS BOUND THEN auth ELSE NEW zcl_assort_auth( ) ).
  ENDMETHOD.
  METHOD change_listing.
    IF auth->may_change( merch_category ) = abap_false.
      RAISE EXCEPTION NEW zcx_assort_no_auth( ).
    ENDIF.
    " ... business logic ...
  ENDMETHOD.
ENDCLASS.
```

### 9.4 Unit test with a test double for the checker

| Attribute | Value |
| --- | --- |
| SAP product | Same as 9.3 |
| Target release | Same as 9.3 |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Classes from 9.3 |
| Required released APIs | `CL_ABAP_UNIT_ASSERT` |
| Clean Core | Level A |
| Known limitations | Tests the decision path, not the role design; role tests need real users |
| Verification | Illustrative or pseudocode |

```abap
CLASS ltd_auth DEFINITION FOR TESTING.
  PUBLIC SECTION.
    INTERFACES zif_assort_auth.
    DATA allowed TYPE abap_bool.
ENDCLASS.
CLASS ltd_auth IMPLEMENTATION.
  METHOD zif_assort_auth~may_change.
    result = allowed.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_listing_service DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS denied_raises FOR TESTING.
ENDCLASS.

CLASS ltc_listing_service IMPLEMENTATION.
  METHOD denied_raises.
    DATA(auth) = NEW ltd_auth( ).
    auth->allowed = abap_false.
    DATA(cut) = NEW zcl_listing_service( auth ).
    TRY.
        cut->change_listing( 'FASHION01' ).
        cl_abap_unit_assert=>fail( msg = 'Expected no-authorization exception' ).
      CATCH zcx_assort_no_auth.
        " expected
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
```

### 9.5 CDS access control with `pfcg_auth` (read filtering)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP Business AI Platform ABAP environment |
| Target release | S/4HANA 2022+ or ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All with CDS view entities |
| Required objects | View entity `ZI_AssortListing` with `@AccessControl.authorizationCheck: #CHECK`; object `ZASSORT` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Pattern from SRC-SEC-017; details in SAP-CDS-DCL-001 |
| Verification | Documentation-verified but unexecuted |

```abap
@EndUserText.label: 'Assortment listing - read access'
@MappingRole: true
define role ZI_ASSORTLISTING_DCL {
  grant select on ZI_AssortListing
    where ( MerchCategory ) = aspect pfcg_auth( ZASSORT, ZMERCHCAT, ACTVT = '03' );
}
```

## 10. Explanation of the code

Example 9.1 shows the basic rule: deny on any non-zero `sy-subrc` and raise a meaningful exception. Example 9.2 replaces per-row checks with one check per distinct organisational value and pushes the filter to the database with a range; the guard for an empty range is essential because `IN` with an empty range selects **all** rows. Example 9.3 wraps the check behind an interface so that business logic is testable and the authorization decision is in one place; example 9.4 tests the denial path without real roles. Example 9.5 moves read filtering into CDS so every consumer is filtered consistently; see [SAP-CDS-DCL-001](../05-CDS/04-access-control.md) for inheritance, `#MANDATORY` and pitfalls.

## 11. Diagrams

### 11.1 ABAP Cloud authorization chain

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    F[Authorization field] --> O[Authorization object]
    O --> DCL[Access control - read]
    O --> AC[AUTHORITY-CHECK in behavior - modify]
    O --> IAM[IAM app + default values]
    RT[Restriction field / restriction type] --> CAT
    IAM --> CAT[Business catalog]
    CAT --> BR[Business role - administrator]
    BR --> USR[Business user]
```

### 11.2 Decision: which mechanism?

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    Q[What is protected?] -->|Reading lists of data| D[CDS access control]
    Q -->|Operation on a RAP BO| R[RAP global + instance authorization]
    Q -->|Classic report or function| A[Explicit AUTHORITY-CHECK]
    Q -->|Starting an app/service| S[Start authorization / IAM app]
```

## 12. Best practices

1. **Check before acting**, in the dialog part, before data is changed or returned.
2. **Deny by default:** treat every non-zero `sy-subrc` as "not authorized".
3. **Use the activity field** consistently (01, 02, 03, 06) and maintain permitted activities per object.
4. **Prefer standard objects** where they fit; create custom ones for custom dimensions only.
5. **Maintain SU24 / default authorization values** together with the code, in the same transport or software component.
6. **Push filters to the database** (CDS access control, range of permitted values) instead of checking row by row after reading.
7. **Centralise checks** in an injectable class for testability and review.
8. **Least privilege for technical users** (RFC, OData integration, pipelines, background jobs).
9. **Document every custom object** with meaning of fields and example role values.

## 13. Common mistakes

- Reading data with ABAP SQL and assuming it is filtered.
- Checking only `sy-subrc = 4` and missing 12.
- All fields `DUMMY` when a value check was intended.
- Checks in update function modules (always 0 there).
- Empty range after filtering, which then selects everything.
- `CALL TRANSACTION` without `WITH AUTHORITY-CHECK` for a user-supplied transaction code.
- Hard-coded user names (`IF sy-uname = 'ADMIN'`) - a back door and a finding in every review (SRC-SEC-011).

## 14. Anti-patterns

| Anti-pattern | Why | Better |
| --- | --- | --- |
| "Authorization via transaction only" | Users can reach the same logic through other entry points (RFC, OData, SUBMIT) | Check in the business logic |
| Check after display | Data already leaked | Check before reading or filter in SQL/CDS |
| One super-object for everything | Roles become all-or-nothing | One object per business dimension |
| `SAP_ALL`-like technical users | Breach impact is unlimited | Narrow roles per interface |
| Suppressing CDS access control for convenience | Silent data exposure | Keep `#CHECK`/`#MANDATORY`; justify exceptions |

## 15. Performance considerations

`AUTHORITY-CHECK` is fast because it works on the user buffer, but thousands of checks per request add up. Check per distinct organisational value (example 9.2) or use CDS access control so that the database filters. Avoid checks inside nested loops over items when the header decides.

## 16. Security considerations

This entire module is security; the specific risks:

- Missing checks are the most common vulnerability class in custom ABAP (SRC-SEC-010).
- User-dependent program flow (special handling for named users) is a back door (SRC-SEC-011).
- `FOR USER` with externally supplied names enables checking someone else's authorizations (SRC-SEC-012).
- Integration users bypass UI restrictions: protect RFC-enabled function modules and services with explicit checks.
- Authorization data in tables (custom "user to plant" mapping tables) must itself be protected and audited.

## 17. Testing strategies

- **Unit level:** test decision paths with an injectable checker (example 9.4).
- **Integration level:** test roles with dedicated test users per persona (positive and negative), ideally scripted.
- **RAP:** test authorization handlers as described in [SAP-RAP-TESTING-001](../06-RAP/10-rap-testing.md).
- **Regression:** re-run role tests after upgrades because SU24 proposals and standard checks can change.

## 18. Debugging and troubleshooting

| Tool | Use |
| --- | --- |
| SU53 | Last failed authorization check of a user |
| Authorization trace (STAUTHTRACE; ST01 in older systems) | All checks during a scenario, to find missing objects or values |
| SU24 | Proposal values and check indicators for an application |
| SUIM | User information system: who has which authorization |
| Debugger | Inspect `sy-subrc` after `AUTHORITY-CHECK` |

> **Unverified:** Availability of STAUTHTRACE versus ST01 depends on the release; confirm in your system.

## 19. Alternatives and trade-offs

| Mechanism | Strength | Limit |
| --- | --- | --- |
| Explicit `AUTHORITY-CHECK` | Precise, any logic | Easy to forget; per-row cost |
| CDS access control | Consistent read filtering for all consumers | Read only; modelling effort |
| RAP authorization | Declared in BDEF, framework-enforced | RAP BOs only |
| Custom mapping tables | Flexible business rules | Not part of standard role tools; audit burden |

## 20. Real-world enterprise scenarios

**Retail category management.** A custom Fiori app lets category managers change listings. Read access uses CDS access control on merchandise category; changes use RAP instance authorization that calls the injectable checker; the IAM app or SU24 entries carry the custom object so role administrators see it automatically.

**IBP integration support.** A support cockpit can restart CDC-based extraction runs. A custom object `ZIBPSUP` with activities 16 (execute) and 03 (display) separates restart rights from display rights; the integration technical user has neither.

**Purchasing approvals.** An RFC-enabled approval function used by a mobile app performed no checks because "the app only shows allowed documents". A review found it; the fix added explicit checks on purchasing organisation and release code in the function itself.

## 21. Hands-on exercises

1. Create `ZASSORT` in a sandbox, implement example 9.1 and test with two users.
2. Run the authorization trace while executing a custom transaction; maintain SU24 accordingly.
3. Implement examples 9.3 and 9.4 and add a positive test.
4. In an ABAP environment trial, follow the authorization tutorial (SRC-SEC-014) up to the business catalog.

## 22. Exercises with reference solutions

**Exercise 1.** What is wrong?

```abap
AUTHORITY-CHECK OBJECT 'ZASSORT' ID 'ZMERCHCAT' DUMMY ID 'ACTVT' DUMMY.
IF sy-subrc = 4. RETURN. ENDIF.
```

*Solution:* With all fields `DUMMY`, the result is 0 or 12, never 4, so the `RETURN` is never reached and every user passes. Check the real values and deny on `sy-subrc <> 0`.

**Exercise 2.** A report selects 2 million rows and checks each row's plant. It times out. Fix?

*Solution:* Determine permitted plants once (check per distinct plant) and filter in the `SELECT` with a range, guarding against an empty range (example 9.2), or model a CDS view with access control.

**Exercise 3.** Where must the check go in a class that registers an update function module?

*Solution:* In the dialog part before `CALL FUNCTION ... IN UPDATE TASK`, because checks in the update task always return 0 (SRC-SEC-012).

## 23. Interview questions and answers

1. **Does `SELECT` check authorizations?** No. ABAP SQL performs no authorization checks; CDS access control filters only for CDS entities with access control.
2. **What does `sy-subrc` 12 mean after `AUTHORITY-CHECK`?** The user has no authorization for the object at all.
3. **Why can `sy-subrc` 0 be misleading?** It also means no check was performed, for example in the update task or with check indicators off.
4. **What is SU24 for?** Proposal values and check indicators that tell PFCG which objects an application needs.
5. **What is an IAM app?** In ABAP Cloud, the object that links a service with authorization objects and default values; grouped into business catalogs.
6. **What is a restriction type?** A definition that lets administrators restrict authorization field values in business roles.
7. **When do you use CDS access control instead of `AUTHORITY-CHECK`?** For read access to data sets that many consumers use.
8. **What is the risk of `FOR USER`?** Checking another user's authorizations with externally supplied names; not available in ABAP Cloud.
9. **How do you test authorization logic?** Inject a checker interface and use test doubles; test roles with persona users.
10. **Global vs instance authorization in RAP?** Global decides without reading instances (fast); instance decides per key (data-dependent). Implement both where needed.
11. **Why is `IF sy-uname = '...'` a finding?** It is user-dependent program flow, a back door that bypasses the role concept.
12. **How do you avoid per-row checks?** Check per distinct value, filter in SQL, or use CDS access control.

## 24. Mastery checklist

- [ ] I can explain every `sy-subrc` value of `AUTHORITY-CHECK`.
- [ ] I can design a custom authorization object and its SU24 or IAM app entries.
- [ ] I can choose between explicit checks, DCL and RAP authorization.
- [ ] I can make authorization logic testable.
- [ ] I can analyse failures with SU53 and traces.

## 25. Related topics

- [SAP-SEC-CODING-001 - Secure ABAP coding](02-secure-abap-coding.md)
- [SAP-SEC-CVA-001 - Code Vulnerability Analyzer](03-code-vulnerability-analyzer.md)
- [SAP-SEC-BTP-001 - BTP security for developers](04-btp-security-for-developers.md)
- [SAP-SEC-SECRETS-001 - Secrets, privacy and audit logging](05-secrets-privacy-and-audit-logging.md)
- [SAP-CDS-DCL-001 - CDS access control](../05-CDS/04-access-control.md)
- [SAP-RAP-BEHAVIOR-001 - RAP behavior implementation](../06-RAP/03-behavior-implementation.md)
- [SAP-CLOUD-ONPREM-001 - Developer extensibility on-premise](../04-ABAP-Cloud/03-developer-extensibility-on-premise-and-private-cloud.md)

## 26. Official documentation and references

- SRC-SEC-012 - ABAP Keyword Documentation: AUTHORITY-CHECK OBJECT
- SRC-SEC-010 - ABAP Keyword Documentation: Insufficient Authorization Checks
- SRC-SEC-011 - ABAP Keyword Documentation: Further Security Risks
- SRC-SEC-014 - SAP Developers tutorial: authorization model and app in the ABAP environment
- SRC-SEC-017 - ABAP cheat sheet: Authorization Checks
- SRC-CDS-005 - PFCG conditions in CDS access control

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for `AUTHORITY-CHECK` semantics, implicit checks and the ABAP Cloud chain; medium for transaction names of traces |
| Verified against | SRC-SEC-010, SRC-SEC-011, SRC-SEC-012, SRC-SEC-014, SRC-SEC-017 |
| Not verified | Methods of `CL_AUTH_OBJECTS_TO_SQL`; STAUTHTRACE availability per release; ABAP Unit's own authorization test double API (not used here). No code was executed. |
