---
id: SAP-CDS-VDM-001
title: Virtual Data Model (VDM) and released CDS views
domain: CDS
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ASSOCIATIONS-001
related_topics:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ANNOTATIONS-001
  - SAP-CDS-DCL-001
  - SAP-CDS-CDC-001
  - SAP-CDS-ANALYTICS-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CC-LEVELS-001
  - SAP-DATA-EMBEDDED-001
  - SAP-DATA-REPLICATION-001
  - SAP-RETAIL-ARTICLE-001
  - SAP-SCM-PROCESSES-001
  - SAP-MIG-REMEDIATION-001
  - SAP-REPL-CATALOGUE-001
  - SAP-PATTERN-DATA-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "VDM since S/4HANA 1511; C1 release of CDS views for ABAP Cloud on-stack from S/4HANA 2022; C0 extension of view entities: release per object (verify)"
clean_core_status: level_a
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 8
tags: [cds, vdm, virtual-data-model, released-api, c1-contract, c0-contract, extension-include, interface-view, consumption-view, clean-core]
aliases: [virtual data model, I_ views, C_ views, released CDS views, stability contract C1, extension include view, E_ view]
sources: [SRC-CDS-012, SRC-CDS-001, SRC-CDS-013, SRC-CLOUD-016, SRC-CC-003]
---

# Virtual Data Model (VDM) and released CDS views

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - every Clean Core and ABAP Cloud project starts by finding the right released view |
| Future relevance | High - released VDM views replace direct table access as the default read path |
| Clean Core relevance | Level A - consuming released (C1) views and extending C0-released views are the Level A read and extend paths |
| Products and releases | S/4HANA 1511 onwards; release contracts relevant from 2022 for on-stack ABAP Cloud |
| Deployment models | On-premise, private cloud, public cloud |

## 1. Executive summary

The Virtual Data Model (VDM) is SAP's layered set of CDS views on top of S/4HANA tables. It gives business
names to technical fields (`Supplier` instead of `LIFNR`), models relations as associations and is the
basis for SAP Fiori apps, analytics, APIs and extraction.

For you as a developer moving from on-premise classic ABAP to ABAP Cloud, VDM matters for three reasons:

1. **Released VDM views are the public read API of S/4HANA.** In ABAP for Cloud Development you can read
   only views released with the C1 contract (use in ABAP Cloud). `EKPO` is not released; its documented
   successor is `I_PurchaseOrderItemAPI01` (see [released APIs](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)).
2. **The naming tells you the layer and intended use.** `I_` interface, `C_` consumption, `R_` restricted
   reuse, `P_` private, `A_` remote API, `E_` extension include, `X_` view extend, and more.
3. **Extension follows contracts too.** You extend released views only where SAP released them for
   extension (C0) and through extension include views.

> **SAP official:** The S/4HANA documentation defines VDM layers and view types, naming conventions and
> stability contracts C0 (extend), C1 (system-internal use) and C2 (remote API use) (SRC-CDS-012).

## 2. Learning objectives

1. Name the VDM layers and the prefix and suffix conventions.
2. Explain the stability contracts and what each allows.
3. Find a released view for a table or business object with ADT and the Cloudification Repository.
4. Extend a C0-released view with a custom field, and explain extension include views.
5. Decide when to wrap a released view in your own view entity.

## 3. Prerequisites

- [CDS view entities](01-cds-view-entities.md) and [associations](02-associations-and-path-expressions.md).
- [Clean Core levels](../03-Clean-Core/01-clean-core-levels.md) for the governance context.

## 4. Conceptual explanation

### 4.1 Layers and view types

| Layer / type | Role | Typical content |
| --- | --- | --- |
| Basic interface view | One business entity, close to one table | Business field names, associations, semantics |
| Composite interface view | Combines basic views for reuse | Joins, calculations, cubes for analytics |
| Restricted reuse view (`R_`) | Reuse inside a defined scope, for example a RAP BO | Transactional models |
| Consumption view (`C_`) | One app or one query | UI annotations, parameters, analytical queries |
| Private view (`P_`) | Technical helper inside SAP's stack | Never use it; no contract |
| Remote API view (`A_`) | Exposed through an OData API | Stable field names for external use |
| Extension include view (`E_`) | Anchor for custom fields | Key plus extension fields |

### 4.2 Naming conventions (SRC-CDS-012)

| Prefix | Meaning |
| --- | --- |
| `I_` | Basic or composite interface view |
| `C_` | Consumption view |
| `R_` | Basic or composite restricted reuse view |
| `P_` | Private view |
| `A_` | Remote API view |
| `X_` | View extend |
| `E_` | Extension include view |
| `F_` | Derivation function |
| `D_` | Abstract entity |

| Suffix | Meaning |
| --- | --- |
| `Query`, `Qry`, `Q` | Analytical query |
| `Cube`, `C` | Analytical cube |
| `Text`, `Txt`, `T` | Text view |
| `TP` | Transactional processing (RAP) |
| `VH`, `StdVH` | Value help |

Element names use upper camel case and end with a representation term such as `Identifier`, `Code`,
`Indicator`, `Amount`, `Quantity`, `Date`, `Time`, `DateTime`, `Duration` or `Text`. That is why the
supplier field is `Supplier` and its name is `SupplierName`.

> **Recommended practice:** Use the same conventions in custom views with a `Z` prefix (`ZI_`, `ZC_`,
> `ZR_`). Reviewers and other developers then read your layer immediately.

### 4.3 Stability contracts

| Contract | Meaning for consumers | Typical use |
| --- | --- | --- |
| C0 | Extend at released extension points | Add custom fields to an SAP view or its extension include |
| C1 | Use in the same system (key user tools and/or ABAP Cloud development) | `SELECT` in ABAP Cloud, data source in your view entity |
| C2 | Use as a remote API | OData APIs (`A_` views and API services) |
| C4 | Use in AMDP | Call SAP AMDP from your AMDP (mentioned in the SAP cheat sheets) |

A C1 release can be given for key user extensibility (for example the *Custom CDS Views* app), for
developer extensibility (ABAP for Cloud Development), or both. ADT shows this on the *API State* tab and in
the *Released Objects* tree, where cloud-usable objects appear under use in cloud development.

### 4.4 Deprecation and successors

A released view can be deprecated. It then stays usable but ATC reports its use, and SAP names a successor
view. Deprecated views are decommissioned only after a long period. Your process: monitor ATC findings,
switch to the successor, test.

### 4.5 Extension include views and view extends

SAP prepares many released views for extension. The typical pattern:

1. An `E_` extension include view selects the key of the business object's table and is released for
   extension (C0).
2. Custom fields (from key user *Custom Fields* or developer extensions of the table) are added to the
   `E_` view.
3. SAP's interface and consumption views reach the `E_` view through an association, so an extension
   (`EXTEND VIEW ENTITY ... WITH { ... }`) can add the custom field through that association.

Rules for `EXTEND VIEW ENTITY` from the keyword documentation (SRC-CDS-001):

- The view must allow it: `@AbapCatalog.viewEnhancementCategory` is `#PROJECTION_LIST` (default), plus
  `#GROUP_BY` for aggregating views and `#UNION` for views with set operators; `#NONE` forbids extension.
  `@AbapCatalog.extensibility.extensible` must not be false.
- Extensions can add elements, expressions and associations (not to-parent).
- Extensions cannot add parameters, key fields, `ROOT`, header annotations or inner joins, and cannot be
  extended themselves.
- Projection view extensions can add virtual elements, localized fields and redirected associations.

> **SAP official:** For a C0 release of a CDS entity, the mandatory extensibility annotations must be set
> and its data sources must be released under C0 or C1 (SRC-CLOUD-016, as summarized in
> SAP-CLOUD-RELEASED-APIS-001).

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  T[(Tables: EKKO, EKPO, MARA ...)] --> B[Basic interface views I_]
  B --> CP[Composite interface views I_ / cubes]
  B --> R[Restricted reuse views R_ - RAP BOs]
  CP --> C[Consumption views C_ - apps and queries]
  R --> C
  B --> A[Remote API views A_ / API services]
  E[Extension include views E_] -. association .-> B
  Z1[Your ZI_ view entity] --> B
  Z1 --> Z2[Your ZC_ projection]
  P[Private views P_] -. internal only .-> CP
```

Release information is stored per object in the system and also published for public and private cloud
in SAP's Cloudification Repository on GitHub (SRC-CC-003). The ATC check *Usage of APIs* reads it to
classify your code.

## 6. Business use cases

- Read purchase orders, suppliers and articles in an ABAP Cloud extension without touching tables.
- Build a retail assortment report on `I_Product` and related released product views.
- Feed SAP Datasphere with SAP-delivered extraction-enabled views instead of custom ones.
- Add a custom field "sustainability score" to purchase order items and expose it in apps and APIs.

## 7. Technical use cases

- Replace direct `SELECT` on `EKKO`/`EKPO`/`MARA` during a Clean Core remediation.
- Wrap a released view in a `ZI_` view entity to isolate your code from future successor changes.
- Use released views as data sources for analytical cubes.

## 8. Step-by-step implementation

**Find a released view**

1. Start from the table you know (`EKPO`). Open it in ADT and look at its *API State*: it shows "not
   released" and, where SAP maintains it, a successor.
2. Or open the Cloudification Repository viewer or JSON files and search for the table; read the successor
   list (see [released APIs](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)).
3. Open the successor view; check its *API State* tab for C1 with use in cloud development.
4. Check fields and associations in the source; use *Data Preview*.
5. If the view lacks a field, check related released views (texts, plant data) or its extension options.

**Extend a released view with a custom field**

1. Check that the view (or its `E_` view) is released for extension (C0).
2. Make sure the field exists in the persistence (key user custom field, or a developer extension of the
   extension include structure; release-dependent).
3. Create `EXTEND VIEW ENTITY` on the `E_` view to add the field, then on the interface view through the
   extension association, as the release documentation for that object describes.
4. Activate and check ATC; test data preview.

## 9. Code examples

### 9.1 Wrapping released views in your own interface view

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, S/4HANA Cloud |
| Target release | 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object `ZI_PurOrdItemWrapEx` |
| Required released APIs | `I_PurchaseOrderItemAPI01`, `I_PurchaseOrderAPI01`, `I_Supplier` (successors listed in the Cloudification Repository; element names to be checked) |
| Clean Core | Level A |
| Known limitations | Element names such as `SupplierName` and `PurchasingOrganization` are assumptions |
| Verification | Requires target-system verification |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PO item wrapper on released views (example)'
@Metadata.allowExtensions: true
define view entity ZI_PurOrdItemWrapEx
  as select from I_PurchaseOrderItemAPI01 as Item
  association of many to one I_PurchaseOrderAPI01 as _Header
    on _Header.PurchaseOrder = Item.PurchaseOrder
  association of many to one I_Supplier           as _Supplier
    on _Supplier.Supplier = $projection.Supplier
{
  key Item.PurchaseOrder,
  key Item.PurchaseOrderItem,
      _Header.Supplier,
      _Header.PurchasingOrganization,
      Item.Material,
      Item.Plant,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      Item.OrderQuantity,
      Item.PurchaseOrderQuantityUnit,
      _Header,
      _Supplier
}
```

### 9.2 Extending a released view through its extension include

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, S/4HANA Cloud |
| Target release | Depends on the C0 release of the views involved |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom objects `ZX_PurOrdItemExtEx`; custom field `ZZ1_SUSTSCORE` (example) |
| Required released APIs | A C0-released purchase order item view and its `E_` extension include view (names to be checked in your system) |
| Clean Core | Level A if all views are C0 released |
| Known limitations | View and association names are placeholders; the real names and the exact extension path differ per business object |
| Verification | Illustrative or pseudocode |

```sql
extend view entity I_SomeReleasedPOItemView with
{
  _Extension.ZZ1_SUSTSCORE as ZZ1_SustainabilityScore
}
```

The placeholder `I_SomeReleasedPOItemView` stands for the C0-released view, and `_Extension` for its
association to the extension include view. Look up both in the *API State* tab and the view source before
writing the extension. The `ZZ1_` prefix is what key user custom fields typically use; developer extension
fields use your namespace (for example `ZZ`).

### 9.3 Reading a released view in ABAP Cloud

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, S/4HANA Cloud |
| Target release | 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object `ZI_PurOrdItemWrapEx` |
| Required released APIs | Those of 9.1 |
| Clean Core | Level A |
| Known limitations | Element names as in 9.1 |
| Verification | Requires target-system verification |

```abap
SELECT FROM zi_purorditemwrapex
  FIELDS purchaseorder, purchaseorderitem, supplier,
         \_supplier-suppliername AS supplier_name,
         orderquantity, purchaseorderquantityunit
  WHERE plant = @lv_store
  INTO TABLE @DATA(lt_items)
  UP TO 500 ROWS.
```

## 10. Explanation of the code

- **9.1** isolates your code from SAP's names: other Z objects use `ZI_PurOrdItemWrapEx`. If SAP deprecates
  a source view, only the wrapper changes. `@Metadata.allowExtensions: true` lets later apps add UI
  annotations without touching it.
- **9.2** shows the shape of a C0 extension. It is deliberately a placeholder because each business object
  has its own extension include view and association names.
- **9.3** uses the wrapper and follows an association with an ABAP SQL path expression.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  Need[Need data from EKPO] --> API{EKPO released?}
  API -- no --> Succ[Successor: I_PurchaseOrderItemAPI01]
  Succ --> C1{C1 for cloud development?}
  C1 -- yes --> Wrap[Wrap in ZI_ view entity]
  C1 -- no --> Alt[Other released view, remote API, or Level B wrapper]
  Wrap --> Field{All fields available?}
  Field -- no --> Ext[C0 extension or extension include]
  Field -- yes --> Use[Use in ABAP Cloud]
```

## 12. Best practices

> **Recommended practice:** Read through released interface views (`I_`), not consumption views (`C_`).
> `C_` views are shaped for one app and many are not released for reuse.

- Never use `P_` views; they have no contract.
- Wrap released views in your own `ZI_` view entities so that your code depends on your names.
- Check the API state for the specific contract (C1 for cloud development, not only key user use).
- Watch ATC for deprecation findings and plan successor switches.
- Name custom views with VDM conventions and representation terms.

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| Using a `C_` view as data source in custom logic | Breaks when SAP changes the app; often not released |
| Assuming every `I_` view is released | ATC error in ABAP Cloud |
| Checking only "released for key user apps" | Not usable in ABAP for Cloud Development |
| Extending a view not released for C0 | Upgrade risk; ATC finding |
| Copying an SAP view to add a field | Lose SAP fixes; maintenance burden |

## 14. Anti-patterns

- **Shadow VDM:** a full custom copy of SAP's purchasing VDM built on tables "because it is faster". It
  doubles maintenance and is Level C.
- **Chaining consumption views:** building `ZC_` on SAP `C_` on SAP `C_`.
- **Ignoring successors:** keeping a deprecated view until it is decommissioned.

## 15. Performance considerations

- VDM views are deep stacks. A simple `I_` view can expand to many joins in the generated SQL when you use
  many path expressions. Request only the elements you need; SAP HANA prunes unused to-one joins.
- Some `I_` views include calculations (for example conversions or text joins) that you do not need. A
  narrower released view (basic rather than composite) may be faster.
- Check `@ObjectModel.usageType` of SAP views: `sizeCategory` and `serviceQuality` tell you what SAP
  designed the view for.
- Analyse with the SQL trace and PlanViz (see
  [SQL analysis](../07-HANA-Performance/02-sql-performance-analysis.md)).

## 16. Security considerations

- Released SAP views come with SAP DCL roles. When you wrap them, add your own role, usually inheriting
  conditions from the SAP entity (see [access control](04-access-control.md)).
- Some released views are flagged as needing privileged access or have `#NOT_REQUIRED`; check before you
  expose them in apps.

## 17. Testing strategies

- Test wrappers with CDS test doubles that double the released views.
- After each upgrade, run ATC and a smoke test that reads every wrapper.
- For extensions, test that custom fields show in all intended consumers (UI, API, extraction).

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| ATC "usage of not released API" | API state of the data source; successor |
| Field missing in released view | Related released views, extension include, request to SAP |
| Extension activation error | `viewEnhancementCategory`, `extensible`, C0 release, forbidden constructs |
| Data differs from table read | Released view may filter (for example deleted items) or convert |

## 19. Alternatives and trade-offs

| Option | When | Level |
| --- | --- | --- |
| Released `I_` view (C1) | Default | A |
| Remote API (`A_` / OData, C2) | Side-by-side extension on BTP | A |
| Level B wrapper over classic API | No released view and classic API exists | B |
| Direct table read | No alternative, on-premise only | C |

## 20. Real-world enterprise scenarios

**Clean Core remediation for purchasing reports.** A retailer has 40 reports reading `EKKO`/`EKPO`
directly. The team maps each to successors from the Cloudification Repository, creates three wrapper
views (`ZI_` for header, item, schedule line), and switches reports one by one. Fields not available in
released views (two custom `EKPO` append fields) are added through the C0 extension path.

**Supplier master in an IBP feed.** The extraction view for supplier attributes moves from `LFA1` to
`I_Supplier`. The field names change, so the IBP mapping is updated together with the view.

## 21. Hands-on exercises

1. For tables `EKKO`, `EKPO`, `MARA`, `MARC` and `LFA1`, find the successor views and check their API state
   in your system.
2. Build 9.1 and compare its result with a direct table read for 100 purchase orders.
3. Find a purchase order item view that is released for C0 extension and identify its extension include.

## 22. Exercises with reference solutions

**Exercise 1.** What does the prefix `R_` mean, and may you use such a view? *Solution:* restricted
reuse view. Use it only if it is released for your use (check API state); many are internal to SAP's
RAP BOs.

**Exercise 2.** A view is released "for key user apps" only. Can you use it in ABAP for Cloud Development?
*Solution:* no. You need the C1 release for use in cloud development.

**Exercise 3.** Why wrap a released view instead of using it directly everywhere? *Solution:* isolation
from successor changes, one place for DCL and annotations, your naming.

## 23. Interview questions and answers

1. **What is the VDM?** SAP's layered CDS data model on S/4HANA tables with business names, associations
   and annotations.
2. **What do `I_`, `C_`, `R_`, `P_`, `A_` and `E_` mean?** Interface, consumption, restricted reuse,
   private, remote API, extension include view.
3. **What is the C1 contract?** Release for system-internal use, for key user and/or developer
   extensibility.
4. **What is C0?** Release for extension at defined extension points.
5. **What is C2?** Release for remote API use.
6. **How do you find a released view for `EKPO`?** ADT API state and successor, Cloudification
   Repository; the successor listed there is `I_PurchaseOrderItemAPI01`.
7. **Can you use a deprecated view?** Yes, with ATC findings; switch to the successor.
8. **What can an `EXTEND VIEW ENTITY` add?** Elements, expressions and associations; not keys,
   parameters, header annotations or inner joins.
9. **What does `viewEnhancementCategory #UNION` mean?** The view uses a set operator and may still be
   extended (all branches); the name is a known misnomer as it covers any set operator.
10. **Why not use `C_` views as data sources?** They serve one app, are often unreleased and change.
11. **How does a custom field reach SAP's views?** Through the extension include view and its association
    from the released views.
12. **What is the representation term rule?** Field names end with a term such as `Amount`, `Date`,
    `Code`, `Indicator`.

## 24. Mastery checklist

- [ ] I can read any VDM view name and tell its layer and purpose.
- [ ] I can find the released successor of any table I use.
- [ ] I can check C0, C1 and C2 release state in ADT.
- [ ] I can extend a C0-released view correctly.
- [ ] I wrap released views and secure the wrappers.

## 25. Related topics

- [CDS view entities](01-cds-view-entities.md)
- [Annotations](03-annotations.md)
- [Access control](04-access-control.md)
- [Extraction and CDC](06-cds-extraction-and-cdc.md)
- [Analytical models](07-analytical-cds-models.md)
- [Released APIs and release contracts](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)
- [Clean Core levels](../03-Clean-Core/01-clean-core-levels.md)

## 26. Official documentation and references

- SAP Help: Virtual Data Model and CDS Views in SAP S/4HANA (SRC-CDS-012).
- ABAP keyword documentation: `EXTEND VIEW ENTITY` (SRC-CDS-001).
- C0 developer extensibility for CDS data models (SRC-CLOUD-016).
- SAP Cloudification Repository (SRC-CC-003).
- ABAP cheat sheet on CDS view entities (SRC-CDS-013).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for prefixes, suffixes, contracts and extension rules; Medium for the extension include
  mechanism in detail (varies per business object).
- Verified against: SRC-CDS-012, SRC-CDS-001, SRC-CDS-013; successor names taken from the
  Cloudification Repository as reported in SAP-CLOUD-RELEASED-APIS-001.
- Not verified: element names of `I_PurchaseOrderItemAPI01`, `I_PurchaseOrderAPI01`, `I_Supplier`; the
  names of C0-released purchase order views and their extension include views; whether every element used
  in SAP DCL conditions is exposed by the views. No code was executed, syntax-checked or activated.
