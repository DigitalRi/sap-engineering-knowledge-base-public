---
id: SAP-CAP-CDS-VS-ABAP-CDS-001
title: "CAP CDS vs ABAP CDS: same name, different dialects"
domain: CAP
type: matrix
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CAP-OVERVIEW-001
related_topics:
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-HANA-SERVICE-001
  - SAP-CAP-RAP-DECISION-001
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ASSOCIATIONS-001
  - SAP-CDS-ANNOTATIONS-001
  - SAP-CDS-DCL-001
deployment_models:
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "CAP @sap/cds 10.x; ABAP CDS view entities as of S/4HANA 2020 or higher"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: stable
estimated_hours: 3
tags: [cds, cap-cds, abap-cds, cdl, cql, csn, view-entity, associations, compositions, aspects, annotations, access-control, hdi, comparison]
aliases: [CAP CDS vs ABAP CDS, CDS dialects, CDL vs DDL]
sources: [SRC-CAP-002, SRC-CAP-003, SRC-CAP-005, SRC-CAP-009, SRC-CAP-011]
---

# CAP CDS vs ABAP CDS: same name, different dialects

## 1. Summary

Both CAP and ABAP use **Core Data Services (CDS)**, and both share the same
ideas: declarative data models, associations instead of explicit joins,
annotations that drive UIs and services. But they are **different
implementations with different syntax, compilers and runtimes**. Code does not
move between them unchanged.

- **ABAP CDS** lives in the ABAP repository, is activated in an ABAP system,
  generates database views on HANA (or other databases) and is consumed by ABAP
  SQL, RAP and analytics. See
  [CDS view entities](../05-CDS/01-cds-view-entities.md).
- **CAP CDS** consists of plain text files in a Git repository, compiled by the
  CDS compiler (`@sap/cds` / cds-dk) into an internal model format (CSN), and from
  there into SQL/HDI artefacts, OData EDMX and other outputs (SRC-CAP-002,
  SRC-CAP-009).

> **Expert judgment:** Your ABAP CDS experience gives you a head start in CAP
> modelling (associations, path expressions, annotations, access control
> thinking). Expect a few days of adjusting to syntax differences and a
> different mental model: in CAP, CDS describes entities and services first, and
> the database is generated from it.

## 2. Comparison matrix

| Topic | ABAP CDS | CAP CDS |
| --- | --- | --- |
| Where it lives | ABAP repository object (DDLS), transported | `.cds` text files in Git |
| Compiler / activation | ABAP DDL activation in the system | CDS compiler in Node.js tooling (`cds compile`, `cds build`) |
| Main artefact types | Table entities / database tables (DDIC), view entities, abstract and custom entities, table functions, projection views | Entities (persisted), views/projections, types, aspects, services, actions, events |
| Role of the database | Views on top of tables defined in DDIC (or table entities) | Tables and views **generated** from entities (for HANA as HDI artefacts) |
| Definition style | `define view entity X as select from Y { ... }` | `entity X { key ID : UUID; ... }` and `entity V as projection on X { ... }` |
| Keys | `key` keyword on elements in the select list | `key` keyword on elements; aspect `cuid` for UUID keys |
| Associations | `association [0..1] to Y as _Y on ...`, exposed with underscore convention | `Association to Y` (managed, foreign key generated) or `on` condition (unmanaged) |
| Compositions | `composition [0..*] of Child` with `association to parent` in RAP models | `Composition of many Child on ...` or managed compositions of aspects |
| Reuse | Extensions (`extend view entity`), no generic aspects | **Aspects** (`cuid`, `managed`, own aspects) and `extend` |
| Types | DDIC data elements and built-in ABAP types | CDS built-in types (`String`, `Integer`, `Decimal`, `Date`, `UUID` ...) and custom types |
| Code lists / texts | Text tables, text associations, `@ObjectModel.text` | `CodeList` aspect, `localized` keyword generates text tables |
| Annotations | Many SAP annotation vocabularies (`@ObjectModel`, `@Analytics`, `@UI`, `@Consumption`, `@AccessControl`) | `@UI`, `@Common`, `@Capabilities` (OData vocabularies), plus CAP-specific ones (`@readonly`, `@mandatory`, `@assert.*`, `@restrict`, `@odata.draft.enabled`) |
| Access control | Separate DCL source (`define role`), checked by ABAP SQL | `@requires` / `@restrict` annotations in the model, enforced by CAP runtime (SRC-CAP-005) |
| Behaviour | Separate behavior definition (BDEF) and ABAP classes | Actions/functions in the service; handlers in JS/Java |
| Query language | ABAP SQL, CDS in ABAP | CQL (CAP's query language) in JS/Java, also as CDS views |
| Analytical features | Analytical queries, cubes, `@Analytics` | Basic aggregation (`@Aggregation`, `$apply` via OData); no ABAP-style analytical engine |
| Extensibility for customers | C0 release contracts, extension includes | `extend` in extension projects (SaaS extensibility with MTX) |
| Released APIs concept | Release contracts (C1, C2) on SAP objects | Not applicable; your own app's models |
| UI annotations location | Usually metadata extensions (DDLX) | Usually `app/**/annotations.cds` files |

## 3. Side-by-side syntax

### Example 1: simple entity and projection

| Attribute | Value |
| --- | --- |
| SAP product | ABAP CDS (left), CAP CDS (right) |
| Target release | S/4HANA 2022 or higher / BTP ABAP environment; CAP @sap/cds 10.x |
| ABAP language version | ABAP for Cloud Development (ABAP part) |
| Deployment model | S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT (ABAP); BTP_CLOUD_FOUNDRY (CAP) |
| Required objects | ABAP: database table `zscm_commit` (example); CAP: none |
| Required released APIs | None |
| Clean Core | Level A (ABAP part uses only own objects) |
| Known limitations | Simplified; ABAP part shows only a view entity, not the table definition |
| Verification | Illustrative or pseudocode |

ABAP CDS:

```abap
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Supplier commitment'
define view entity ZI_SCM_Commitment
  as select from zscm_commit
  association [0..1] to ZI_SCM_CommitStatus as _Status
    on $projection.StatusCode = _Status.StatusCode
{
  key commit_uuid   as CommitUUID,
      purchase_order as PurchaseOrder,
      supplier_id    as SupplierId,
      status_code    as StatusCode,
      _Status
}
```

CAP CDS:

```cds
using { cuid, managed } from '@sap/cds/common';

entity Commitments : cuid, managed {
  purchaseOrder : String(10);
  supplierId    : String(10);
  status        : Association to CommitmentStatus;   // managed association, FK status_code generated
}

entity OpenCommitments as projection on Commitments where status.code = 'O';
```

### Example 2: row-level access

| Attribute | Value |
| --- | --- |
| SAP product | ABAP CDS DCL (first block), CAP authorisation (second block) |
| Target release | As above |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | As above |
| Required objects | ABAP: authorisation object `ZSUPPLIER` with field `ZSUPPL_ID` (example, does not exist in SAP); CAP: user attribute `supplierId` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Simplified |
| Verification | Illustrative or pseudocode |

```abap
@EndUserText.label: 'Access to own commitments'
@MappingRole: true
define role ZI_SCM_Commitment {
  grant select on ZI_SCM_Commitment
    where ( SupplierId ) = aspect pfcg_auth( ZSUPPLIER, ZSUPPL_ID, ACTVT = '03' );
}
```

```cds
annotate CommitmentService.Commitments with @(restrict: [
  { grant: 'READ', to: 'Supplier', where: 'supplierId = $user.supplierId' }
]);
```

## 4. Mental model shifts for ABAP developers

1. **Model drives the database.** In CAP you rarely define tables separately;
   entities are the tables. Changes become HDI deployments (see
   [CAP with HANA Cloud](03-cap-service-with-hana-cloud.md)).
2. **No underscore convention needed.** CAP associations are named like normal
   elements; many teams still use readable names (`status`, `supplier`).
3. **Annotations are split differently.** UI annotations sit in `app/`;
   authorisation sits in `srv/` or the model; persistence options in `db/`.
4. **Behaviour is not a separate CDS artefact.** Actions are declared in the
   service and implemented in handlers.
5. **Foreign keys are generated** for managed associations (`status_code`),
   which you see in CSV file headers and SQL.
6. **No transport objects.** Git and CI/CD replace the ABAP transport system.

## 5. Common pitfalls

| Pitfall | Correction |
| --- | --- |
| Copying ABAP CDS syntax (`define view entity`) into `.cds` files | Use CAP CDL syntax (SRC-CAP-003) |
| Expecting `@ObjectModel` and `@Analytics` annotations to work in CAP | Use OData vocabulary annotations and CAP annotations |
| Writing DCL-like roles | Use `@restrict` |
| Expecting cardinality syntax `[0..*]` everywhere | Use `Association to many` / `Composition of many` |
| Forgetting the generated foreign key name in CSV data | Managed association `status` gives column `status_code` |

## 6. Interview questions and answers

1. **Is CAP CDS the same as ABAP CDS?** Same concepts, different dialects,
   compilers and runtimes; code is not portable without rewriting.
2. **Where does access control live in each?** ABAP: DCL roles; CAP: `@requires`
   / `@restrict` annotations enforced by the CAP runtime.
3. **What is CSN?** The compiled, JSON-like representation of CAP CDS models
   from which SQL, EDMX and other outputs are generated.
4. **How are tables created in CAP?** Generated from entities by `cds build` /
   `cds deploy` (for HANA as HDI artefacts) (SRC-CAP-009).
5. **What replaces metadata extensions in CAP?** `annotate` statements in
   separate `.cds` files, usually in `app/`.

## 7. Related topics

- [CAP overview](01-cap-overview.md) (SAP-CAP-OVERVIEW-001)
- [CAP service with HANA Cloud](03-cap-service-with-hana-cloud.md) (SAP-CAP-HANA-SERVICE-001)
- [CAP vs RAP decision](07-cap-vs-rap-decision.md) (SAP-CAP-RAP-DECISION-001)
- [CDS view entities](../05-CDS/01-cds-view-entities.md) (SAP-CDS-VIEW-ENTITIES-001)
- [Associations](../05-CDS/02-associations-and-path-expressions.md) (SAP-CDS-ASSOCIATIONS-001)
- [Annotations](../05-CDS/03-annotations.md) (SAP-CDS-ANNOTATIONS-001)
- [Access control](../05-CDS/04-access-control.md) (SAP-CDS-DCL-001)

## 8. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-high. CAP side checked against capire (SRC-CAP-002,
  SRC-CAP-003, SRC-CAP-005, SRC-CAP-009, SRC-CAP-011); ABAP side relies on the
  linked CDS modules of this knowledge base.
- Not verified: the ABAP DCL example uses an invented authorisation object for
  illustration; neither snippet was activated or compiled.
