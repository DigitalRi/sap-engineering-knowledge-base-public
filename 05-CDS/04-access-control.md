---
id: SAP-CDS-DCL-001
title: CDS access control (DCL roles and PFCG aspects)
domain: CDS
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ANNOTATIONS-001
related_topics:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ANNOTATIONS-001
  - SAP-CDS-VDM-001
  - SAP-HANA-CDS-PERF-001
  - SAP-BTP-IDENTITY-SECURITY-001
  - SAP-CAP-CDS-VS-ABAP-CDS-001
  - SAP-DATA-EMBEDDED-001
  - SAP-SEC-AUTH-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "CDS access control since ABAP 7.40 SP10; DCL session variables and enumerated constants in literal conditions: 8.16"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 8
tags: [cds, dcl, access-control, authorization, pfcg, pfcg-auth, inheritance, security, row-level-security]
aliases: [CDS DCL, data control language, define role, aspect pfcg_auth, CDS authorization]
sources: [SRC-CDS-001, SRC-CDS-002, SRC-CDS-005, SRC-CDS-013, SRC-CDS-014]
---

# CDS access control (DCL roles and PFCG aspects)

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - every exposed CDS model needs row-level authorization |
| Future relevance | High - the only authorization mechanism for ABAP SQL reads of CDS entities in ABAP Cloud |
| Clean Core relevance | Context dependent - custom roles on custom views are Level A; SAP roles are inherited, not modified |
| Products and releases | ABAP 7.40 SP10 onwards; latest additions in 8.16 |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

CDS access control lets you declare, in a separate DCL source (`DEFINE ROLE`), which rows of a CDS entity a
user may read. ABAP SQL adds the resulting condition to every `SELECT` on that entity automatically. You
no longer write `AUTHORITY-CHECK` loops after reading data; the database returns only permitted rows.

Key facts for an experienced developer:

- Roles marked `@MappingRole: true` apply implicitly to every user. There is no assignment to users; the
  user's PFCG authorizations drive the result through `aspect pfcg_auth`.
- The entity's `@AccessControl.authorizationCheck` decides whether roles are enforced (`#CHECK`,
  `#MANDATORY`, `#NOT_REQUIRED`, `#NOT_ALLOWED`, `#PRIVILEGED_ONLY`).
- Access control applies to ABAP SQL. Native SQL, AMDP and direct database access do not apply it.
- Several roles on one entity are combined with OR by default; `COMBINATION MODE AND` changes that.
- Inheritance (`inheriting conditions from entity`) is how projections and consumption views reuse the
  conditions of the interface view.

## 2. Learning objectives

1. Write DCL roles with PFCG, literal and user conditions.
2. Explain how several roles and conditions combine.
3. Reuse conditions with inheritance and understand `REDEFINITION` and `SWITCHABLE`.
4. Analyse the performance cost of access conditions.
5. Test access control in unit tests and with real users.

## 3. Prerequisites

- [CDS view entities](01-cds-view-entities.md) and [annotations](03-annotations.md).
- PFCG roles and authorization objects (SU21, PFCG, SU53).

## 4. Conceptual explanation

### 4.1 The role statement

```text
@MappingRole: true
DEFINE ROLE role_name {
  GRANT SELECT ON entity WHERE condition [AND|OR condition ...];
}
```

One DCL source contains one role with one or more access rules. Each `GRANT SELECT ON` rule targets one
entity.

### 4.2 Condition types

| Condition | Example | Meaning |
| --- | --- | --- |
| PFCG condition | `( PurchasingOrganization ) = aspect pfcg_auth( M_BEST_EKO, EKORG, ACTVT = '03' )` | Row allowed if the user has the authorization object with matching field values |
| Literal condition | `PurchaseOrderType <> 'ZINT'` | Fixed comparison |
| User condition | `CreatedByUser = aspect user` | Compare with the current user name |
| Inherited | `inheriting conditions from entity ZI_X` | Reuse conditions of another entity's roles |
| Full access | `grant select on ZI_X;` with no `where` | All rows |

### 4.3 PFCG condition semantics (SRC-CDS-005)

`( element1, element2 ) = aspect pfcg_auth( auth_object, auth_field1, auth_field2, fixed_field = 'value' )`

- Elements on the left are mapped in order to the authorization fields listed after the object.
- Fields given as `field = 'value'` are fixed (typically `ACTVT = '03'` for display).
- If the user has several authorizations for the object, they are combined with OR. Within one
  authorization, the fields are combined with AND, and multiple values of one field with OR.
- `?=` instead of `=` also returns true when the element is null or initial.
- An empty element list `( ) = aspect pfcg_auth( ... )` only checks that a matching authorization exists;
  `NOT` is allowed only in that form.
- Values that cannot be compared with the element type make the condition false.
- In the update task the PFCG condition behaves as full authorization.
- `BYPASS WHEN` and `PFCG_MAPPING` handle special cases (bypassing for certain values, mapping element
  lists).

### 4.4 Combining several roles

- Default: conditions from different roles for the same entity are combined with OR. If any role grants
  full access (no condition), the user sees everything.
- `COMBINATION MODE OR | AND`: with AND, a role's condition is added to the others with AND. The full
  condition is (all OR roles combined) AND (all AND roles).
- `WITH OPTIONAL ELEMENTS ( ... DEFAULT TRUE|FALSE )`: allows a role to be used for entities that may not
  have every element; `DEFAULT FALSE` is the secure choice.
- `REDEFINITION`: in customer systems only, at most one per entity; replaces SAP's role for that entity. It
  can still use `INHERITING CONDITIONS FROM SUPER`.
- `SWITCHABLE`: lets a role be switched at runtime (with the DCL functions `SWITCH_RUNTIME_STATE` and
  `TOGGLE_RUNTIME_STATE`); requires `COMBINATION MODE` and cannot be combined with `REDEFINITION` or
  inheritance.

> **Technical restriction:** No DCL can be defined for abstract entities or custom entities. A custom
> entity's query class must check authorization itself.

### 4.5 Switching access control off

- Entity level: `@AccessControl.authorizationCheck: #NOT_ALLOWED` (roles are ignored).
- Statement level: ABAP SQL `SELECT ... FROM entity WITH PRIVILEGED ACCESS` skips access control for that
  statement.
- `#PRIVILEGED_ONLY` forces callers to use privileged access.

### 4.6 What 8.16 added

The ABAP 8.16 news lists session variables and enumerated constants as allowed right-hand sides in literal
conditions (SRC-CDS-002). That allows, for example, a condition on the system date without a helper view.

## 5. Internal working and architecture

When ABAP SQL reads an entity with `#CHECK` or `#MANDATORY`, the runtime:

1. Collects all roles for the entity (and inherited conditions).
2. Evaluates PFCG aspects against the user's buffered authorization values and turns them into SQL
   predicates (for example an IN list of allowed purchasing organizations).
3. Adds the combined predicate to the `WHERE` clause sent to SAP HANA.
4. If the user has no matching authorization, the predicate becomes false and no rows are returned. No
   exception is raised and SU53 is usually not the place where you see it.

```mermaid
sequenceDiagram
  participant App as ABAP program or RAP query
  participant SQL as ABAP SQL runtime
  participant ACM as Access control runtime
  participant Auth as User authorization buffer
  participant DB as SAP HANA
  App->>SQL: SELECT FROM ZI_PurOrdItemEx
  SQL->>ACM: Entity has #CHECK - get conditions
  ACM->>Auth: Values of M_BEST_EKO for user
  Auth-->>ACM: EKORG in (1000, 2000), ACTVT 03
  ACM-->>SQL: WHERE PurchasingOrganization IN ('1000','2000')
  SQL->>DB: SELECT ... WHERE ... AND ekorg IN (...)
  DB-->>App: Only permitted rows
```

## 6. Business use cases

- Buyers see purchase orders of their purchasing organizations only.
- Store managers see stock and sales of their own stores (plants or sites).
- Planners see articles of their merchandise categories only.
- HR-like data: users see only records they created (`aspect user`).

## 7. Technical use cases

- Securing RAP read access without code in the behaviour implementation.
- Securing analytical queries: the DCL of the cube applies to analytical projection views.
- Securing value helps that list sensitive master data.
- Making extraction views run unrestricted for technical extraction users (extraction typically reads
  with privileged access or with technical users; verify for your extraction path).

## 8. Step-by-step implementation

1. Decide the authorization object. Prefer the standard SAP object that the business already maintains in
   PFCG (for example the purchasing organization object for purchase orders).
2. Make sure the elements needed for the condition are in the view (or reachable by a to-one path).
3. Set `@AccessControl.authorizationCheck: #CHECK` on the entity.
4. Create the access control: *New > Other ABAP Repository Object > Core Data Services > Access Control*,
   template *Define Role with PFCG Aspect*.
5. Write the rule; activate.
6. For each projection or consumption view on top, create a role with `inheriting conditions from entity`.
7. Test with a user that has limited authorizations (and one with none).

## 9. Code examples

### 9.1 PFCG-based role for purchase order items

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_PurOrdItemEx` (with element `PurchasingOrganization`), role `ZI_PurOrdItemEx_Role` |
| Required released APIs | None |
| Clean Core | Level C if `M_BEST_EKO` is not released for your use; check the release state of the authorization object |
| Known limitations | Authorization object and field names must be checked in SU21 |
| Verification | Illustrative or pseudocode |

```sql
@EndUserText.label: 'Access to PO items by purchasing org (example)'
@MappingRole: true
define role ZI_PurOrdItemEx_Role {
  grant select on ZI_PurOrdItemEx
    where ( PurchasingOrganization ) =
          aspect pfcg_auth( M_BEST_EKO, EKORG, ACTVT = '03' );
}
```

### 9.2 Combining PFCG, literal and user conditions

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_StoItemEx` (with `ReceivingPlant`, `PurchaseOrderType`, `CreatedByUser`), role `ZI_StoItemEx_Role` |
| Required released APIs | None |
| Clean Core | Level C (through its source) |
| Known limitations | Element `CreatedByUser` is not in the earlier example; add it from `EKKO-ERNAM` |
| Verification | Illustrative or pseudocode |

```sql
@EndUserText.label: 'Access to STO items (example)'
@MappingRole: true
define role ZI_StoItemEx_Role {
  grant select on ZI_StoItemEx
    where ( ReceivingPlant ) = aspect pfcg_auth( M_BEST_WRK, WERKS, ACTVT = '03' )
      and PurchaseOrderType <> 'ZINT'
       or CreatedByUser = aspect user;
}
```

Operator precedence follows SQL (AND before OR). The rule reads: plant authorized and not an internal type,
or created by me. Use parentheses whenever you combine AND and OR, to make the intent explicit.

### 9.3 Inheritance in the consumption layer

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 2020 or higher |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom objects `ZC_PurOrdItemEx`, `ZI_PurOrdItemAnnEx`, role `ZC_PurOrdItemEx_Role` |
| Required released APIs | None |
| Clean Core | Level A for custom-on-custom |
| Known limitations | Inherited conditions need the same element names in both entities |
| Verification | Documentation-verified but unexecuted |

```sql
@EndUserText.label: 'Access to PO item app (example)'
@MappingRole: true
define role ZC_PurOrdItemEx_Role {
  grant select on ZC_PurOrdItemEx
    where inheriting conditions from entity ZI_PurOrdItemAnnEx;
}
```

### 9.4 Role on a view built on a released SAP view

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, S/4HANA Cloud |
| Target release | 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom objects `ZI_PurOrdItemCloudEx`, role `ZI_PurOrdItemCloudEx_Role` |
| Required released APIs | `I_PurchaseOrderItemAPI01` and its released access control (verify) |
| Clean Core | Level A |
| Known limitations | Whether SAP's role for the released view can be inherited depends on its release for this use |
| Verification | Requires target-system verification |

```sql
@EndUserText.label: 'Access to cloud PO items (example)'
@MappingRole: true
define role ZI_PurOrdItemCloudEx_Role {
  grant select on ZI_PurOrdItemCloudEx
    where inheriting conditions from entity I_PurchaseOrderItemAPI01;
}
```

> **Unverified:** Inheriting conditions from an SAP entity requires that the element names used in SAP's
> conditions exist in your view under the same names. Check the SAP role (open it in ADT from the released
> view) and keep those elements.

### 9.5 Testing with the CDS test double framework

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 7.52 or higher for the framework (verify) |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom objects `ZI_PurOrdItemAnnEx`, test class |
| Required released APIs | `CL_CDS_TEST_ENVIRONMENT`, `IF_CDS_TEST_ENVIRONMENT` |
| Clean Core | Level A (test code) |
| Known limitations | Access control handling in the test environment is not shown; see the callout |
| Verification | Illustrative or pseudocode |

```abap
CLASS ltc_po_item DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    CLASS-DATA go_env TYPE REF TO if_cds_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS returns_open_items FOR TESTING.
ENDCLASS.

CLASS ltc_po_item IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_cds_test_environment=>create( i_for_entity = 'ZI_PURORDITEMANNEX' ).
  ENDMETHOD.
  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.
  METHOD setup.
    go_env->clear_doubles( ).
  ENDMETHOD.
  METHOD returns_open_items.
    DATA lt_items TYPE STANDARD TABLE OF zi_purorditemex WITH EMPTY KEY.
    lt_items = VALUE #( ( purchaseorder = '4500000001' purchaseorderitem = '00010' ) ).
    go_env->insert_test_data( i_data = lt_items ).
    SELECT FROM zi_purorditemannex FIELDS purchaseorder INTO TABLE @DATA(lt_result).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_result ) ).
  ENDMETHOD.
ENDCLASS.
```

> **Unverified:** The CDS test double framework can switch access control on or off and supply test
> authorizations for DCL tests. The exact method names were not confirmed for this module. Look for the
> access control options of `IF_CDS_TEST_ENVIRONMENT` in your release before writing DCL unit tests.

## 10. Explanation of the code

- **9.1** maps the view element `PurchasingOrganization` to authorization field `EKORG` of the purchasing
  organization object and fixes `ACTVT` to display. A buyer authorized for two purchasing organizations
  gets an IN list of two values.
- **9.2** shows three condition types in one rule and why parentheses matter.
- **9.3** is the standard pattern for the consumption layer: inherit, never copy.
- **9.4** shows that the same pattern applies to released SAP views, with the caveat on element names.
- **9.5** doubles the data sources of the view under test; the view logic is tested against controlled
  rows, independent of the database content.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph Roles for ZI_PurOrdItemEx
    R1[Role A: PFCG on EKORG - OR mode]
    R2[Role B: user = creator - OR mode]
    R3[Role C: literal type <> ZINT - AND mode]
  end
  R1 --> OR((OR))
  R2 --> OR
  OR --> AND((AND))
  R3 --> AND
  AND --> W[Final WHERE added to ABAP SQL]
```

## 12. Best practices

> **Recommended practice:** Define the real conditions once, on the interface view, and inherit them in
> every view above. Copying conditions creates drift.

- Use standard SAP authorization objects that the security team already maintains; create Z objects only
  when no standard object fits.
- Set `#CHECK` on every view that a user or service can read, and document every `#NOT_REQUIRED`.
- Keep the elements used in conditions as stored fields, not expressions.
- Use explicit parentheses for mixed AND/OR conditions.
- Review roles in code review with the security team; DCL is security code.

## 13. Common mistakes

| Mistake | Result |
| --- | --- |
| `#CHECK` but no role | Syntax check warning; at runtime the behaviour depends on the setting, often all rows; with `#MANDATORY` an error |
| Role on the interface view only, projection has `#CHECK` and no inherited role | Projection may return all rows |
| Forgetting `ACTVT` | User with change-only or other activity sees data |
| Using `=` where initial values should pass | Rows with empty organization disappear; use `?=` deliberately |
| Expecting DCL in AMDP or native SQL | Not applied |
| Expecting SU53 to show missing DCL authorization | Missing rows, no error |

## 14. Anti-patterns

- **AUTHORITY-CHECK loops after SELECT on a protected view:** duplicate checks and slower programs.
- **Privileged access as a quick fix:** `WITH PRIVILEGED ACCESS` added because a test user saw no data.
- **One generic Z authorization object for all views:** security team loses the business meaning.
- **REDEFINITION of SAP roles** to widen access; it disconnects you from SAP's future changes.

## 15. Performance considerations

- Every condition becomes a predicate in each query. A PFCG condition on a key-like, indexed column is
  cheap; a condition on a calculated element can prevent filter pushdown.
- Users with very wide authorizations (for example hundreds of plants) produce long IN lists. Full
  authorization (`*`) is translated into no restriction, which is cheaper.
- A path expression in a condition adds a join to every query on the entity; keep it to-one.
- Inherited conditions across a deep view stack are evaluated once on the top entity, but the elements they
  reference must be reachable without heavy calculations.
- For analysis, compare the SQL trace of a full-authorized user and a restricted user. See
  [CDS performance](../07-HANA-Performance/04-cds-performance.md).

## 16. Security considerations

- Access control protects ABAP SQL reads only. Writes need RAP authorization (global and instance
  authorization in the behaviour definition) or explicit checks.
- `@AccessControl.authorizationCheck: #NOT_REQUIRED` on a view exposed in an OData service means all rows for
  everybody who has the service; treat it as a reviewed exception.
- Extraction: technical extraction users often need broad read access. Make sure extracted data is then
  protected in the target (Datasphere, BW, IBP), because CDS DCL does not travel with the data.
- Field-level protection is not what DCL does; hide or remove sensitive fields instead.

## 17. Testing strategies

- Unit tests with CDS test doubles for view logic (9.5), plus access control tests if your release
  supports test authorizations.
- Integration tests with three users: no authorization, partial, full.
- Regression test after any role change: row counts per user before and after.
- Include initial values (empty organization) in test data to see the effect of `=` versus `?=`.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| User sees no rows | PFCG values for the object; `ACTVT`; element values match authorization format (leading zeros) |
| User sees too many rows | Another role in OR mode grants more; full-access rule; `#NOT_ALLOWED` on entity |
| Different results in data preview and app | Data preview runs as the developer; the app user has other authorizations |
| Syntax warning about missing role | `#CHECK` without role; create role or justify `#NOT_REQUIRED` |

> **Unverified:** SAP offers tools to display the effective access conditions for an entity and a user
> (for example in ADT and in a transaction). Names and availability by release were not confirmed here.

## 19. Alternatives and trade-offs

| Approach | Strength | Weakness |
| --- | --- | --- |
| CDS DCL | Declarative, pushed down, applies to every ABAP SQL consumer | Read only; not for custom entities, AMDP |
| AUTHORITY-CHECK in ABAP | Any logic | Reads all rows first; easy to forget |
| RAP instance authorization | Covers modify operations | Not for plain reads |
| Separate restricted views | Simple | Duplication |

## 20. Real-world enterprise scenarios

**Retail store-level reporting.** Store managers must see only their sites. The interface view of daily
sales exposes `Plant`; the DCL maps it to the plant authorization object. The consumption view and the
analytical query inherit the condition. Central controllers get full plant authorization and see all
stores with no extra predicate.

**Purchasing cockpit for a buying group.** Buyers are authorized by purchasing organization and by
merchandise category. Two PFCG conditions in one rule (AND) express this. Performance testing showed long
IN lists for central buyers; the security team gave them `*` for merchandise category, which removed the
predicate.

## 21. Hands-on exercises

1. Write 9.1 for your own view and test it with two users with different purchasing organizations.
2. Add a consumption view and inherit the conditions.
3. Compare the SQL trace (ST05 or ADT SQL trace) of both users.

## 22. Exercises with reference solutions

**Exercise 1.** A projection view returns all rows for every user. The interface view has a role. Why?
*Solution:* roles are per entity. The projection needs its own role, typically with
`inheriting conditions from entity`.

**Exercise 2.** A role uses `( Plant ) = aspect pfcg_auth( ... )`. Rows with an empty plant must be visible
to everybody with any plant authorization. What do you change? *Solution:* use `?=`, which also returns true
for null or initial values.

**Exercise 3.** Two roles exist for an entity, both in default mode. One grants by plant, one grants by
creator. What does a user see? *Solution:* the union (OR) of both sets.

## 23. Interview questions and answers

1. **What does `@MappingRole: true` mean?** The role applies implicitly to all users; no user assignment.
2. **How are several roles on one entity combined?** OR by default; `COMBINATION MODE AND` adds a role's
   condition with AND.
3. **Does DCL apply to AMDP?** No, it applies to ABAP SQL access.
4. **How do you bypass DCL for one statement?** `WITH PRIVILEGED ACCESS` in ABAP SQL.
5. **What does `?=` do in a PFCG condition?** Also true when the element is null or initial.
6. **What happens in the update task?** PFCG conditions behave as full authorization.
7. **Can you define DCL on a custom entity?** No; check in the query class.
8. **What is `REDEFINITION`?** A customer-only role that replaces SAP's role for an entity; at most one.
9. **How do you reuse conditions in the consumption layer?** `inheriting conditions from entity`.
10. **Why might a user see no rows without any error?** The PFCG predicate is false because no matching
    authorization exists; DCL filters silently.
11. **What changed in 8.16 for DCL?** Session variables and enumerated constants are allowed on the
    right side of literal conditions.
12. **Does DCL protect extracted data in Datasphere?** No; protection must be rebuilt in the target.

## 24. Mastery checklist

- [ ] I can write PFCG, literal, user and inherited conditions.
- [ ] I can explain OR and AND combination of roles.
- [ ] I know where DCL does not apply (AMDP, native SQL, writes, custom entities).
- [ ] I can trace the SQL predicate generated for a user.
- [ ] I can design DCL for a three-layer view stack.

## 25. Related topics

- [CDS view entities](01-cds-view-entities.md)
- [Annotations](03-annotations.md)
- [VDM and released views](05-vdm-and-released-cds-views.md)
- [CDS performance](../07-HANA-Performance/04-cds-performance.md)

## 26. Official documentation and references

- ABAP keyword documentation, ABAP CDS access control (SRC-CDS-001) and PFCG conditions (SRC-CDS-005).
- News for 8.16 access control (SRC-CDS-002).
- ABAP cheat sheets on CDS and ABAP Unit (SRC-CDS-013, SRC-CDS-014).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for role syntax, PFCG semantics, combination modes and bypass options; Medium for user
  aspect syntax; Low for authorization object names used in examples.
- Verified against: SRC-CDS-001, SRC-CDS-002, SRC-CDS-005, SRC-CDS-013.
- Not verified: authorization objects `M_BEST_EKO`, `M_BEST_WRK` and their field names (check in SU21);
  DCL options of the CDS test double framework; tools that display effective conditions; behaviour of a
  `#CHECK` entity without any role in each release. No code was executed, syntax-checked or activated.
