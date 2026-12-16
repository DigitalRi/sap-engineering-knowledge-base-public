---
id: SAP-CDS-ANALYTICS-001
title: Analytical CDS models - cubes, dimensions, queries and hierarchies
domain: CDS
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ASSOCIATIONS-001
  - SAP-CDS-ANNOTATIONS-001
related_topics:
  - SAP-CDS-ASSOCIATIONS-001
  - SAP-CDS-ANNOTATIONS-001
  - SAP-CDS-VDM-001
  - SAP-CDS-CDC-001
  - SAP-DATA-DATASPHERE-001
  - SAP-DATA-EMBEDDED-001
  - SAP-DATA-REPLICATION-001
  - SAP-DATA-SAC-001
  - SAP-PATTERN-DATA-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Analytical projection views: BTP ABAP environment 2111; on S/4HANA on-premise check the keyword documentation of your release (documented in 8.16)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 8
tags: [cds, analytics, cube, dimension, analytical-query, analytical-projection-view, hierarchy, embedded-analytics, sac, ina]
aliases: [analytical CDS view, CDS cube, CDS query, analytical query, transient view entity, provider contract analytical_query, embedded analytics]
sources: [SRC-CDS-006, SRC-CDS-008, SRC-CDS-015, SRC-CDS-012, SRC-CDS-001]
---

# Analytical CDS models - cubes, dimensions, queries and hierarchies

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | Medium to high - embedded analytics in S/4HANA and SAP Analytics Cloud live connections |
| Future relevance | High for analytical projection views; older `@Analytics.query` views remain for existing content |
| Clean Core relevance | Context dependent - custom queries on released cubes are Level A |
| Products and releases | S/4HANA embedded analytics; analytical projection views in newer releases |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

S/4HANA embedded analytics runs analytical queries directly on CDS models through the analytic engine
(the same engine BW uses). The model has three parts:

- **Dimensions** (`@Analytics.dataCategory: #DIMENSION`): master data with a representative key, texts and
  attributes.
- **Cubes** (`#CUBE`) or facts (`#FACT`): transactional data with measures and foreign key associations
  to dimensions.
- **Queries:** the consumable layer with rows, columns, filters, restricted and calculated measures.

Queries were long modelled as CDS views with `@Analytics.query: true`. SAP introduced **analytical projection
views** (`define transient view entity ... provider contract analytical_query as projection on <cube>`) as
the new query model, first in the BTP ABAP environment (2111) and documented in the current keyword
documentation (SRC-CDS-006, SRC-CDS-015). They create no SQL view, so ABAP SQL cannot read them; only the
analytic engine (through the InA protocol, for example from SAP Analytics Cloud or Fiori analytical apps)
consumes them.

## 2. Learning objectives

1. Model a dimension with text and a cube with measures and foreign keys.
2. Write an analytical projection view with axes, restricted measures and currency conversion.
3. Explain the difference between `@Analytics.query` views and analytical projection views.
4. Model a parent-child hierarchy for analytics.
5. Secure and test analytical models.

## 3. Prerequisites

- [View entities](01-cds-view-entities.md), [associations](02-associations-and-path-expressions.md),
  [annotations](03-annotations.md).
- Basic analytics concepts (measures, characteristics, aggregation).

## 4. Conceptual explanation

### 4.1 Data categories

| Category | Meaning (SRC-CDS-008) |
| --- | --- |
| `#DIMENSION` | Master data; attributes of a key |
| `#FACT` | Transactional data, centre of a star schema; usually not queried directly |
| `#CUBE` | Like fact but can include dimension attributes; the data source of queries |
| `#AGGREGATIONLEVEL` | Projection on a cube for planning (write-back) |

### 4.2 Measures and aggregation

Measures carry `@Aggregation.default` (`#SUM`, `#MIN`, `#MAX`, `#COUNT_DISTINCT` and others; `#FORMULA` in
queries). Amounts and quantities need semantics references so the engine can aggregate per currency and
unit.

### 4.3 Foreign keys and texts

Each characteristic in a cube that has master data gets `@ObjectModel.foreignKey.association` pointing to
the dimension. The dimension sets `@ObjectModel.representativeKey` and texts through
`@ObjectModel.text.element` or `.text.association`. The analytic engine then shows keys, texts and
navigation attributes without extra modelling.

### 4.4 Analytical projection views (SRC-CDS-006, SRC-CDS-015)

```text
define transient view entity Name
  provider contract analytical_query
  [with parameters ...]
  as projection on CubeOrDimension
{ ... }
```

Key properties:

- The base must be a cube (`#CUBE`) or a dimension.
- `@AccessControl.authorizationCheck: #NOT_ALLOWED` on the query; the DCL of the cube applies.
- No SQL view, no key fields, associations cannot be exposed; not usable in ABAP SQL or as a data source.
- `@AnalyticsDetails.query.axis: #ROWS | #COLUMNS | #FREE` places elements.
- Restricted measures: `case when <dimension condition> then <measure> end` with exactly one `WHEN` and no
  `ELSE`.
- Calculated measures with `@Aggregation.default: #FORMULA`.
- Currency conversion with `currency_conversion( ... client => $session.client ... )`, typed literals,
  `$projection` references, localized texts.
- The default provider contract of projection views is `transactional_query`; analytical queries must
  state `analytical_query`.

### 4.5 Older query views

Many SAP-delivered `C_...Q` queries use `@Analytics.query: true` on a view selecting from a cube. They keep
working. For new custom queries on releases that support analytical projection views, SAP's blog presents
the projection views as the new model (SRC-CDS-015).

### 4.6 Hierarchies

Two related concepts:

- **CDS hierarchies** (`DEFINE HIERARCHY`): a CDS entity that evaluates a parent-child relation of a source
  view through a to-parent-like association, with start condition and sibling order. Usable in ABAP SQL.
- **Analytical hierarchies:** hierarchy views annotated for the analytic engine (for example a parent-child
  hierarchy of merchandise categories or cost centres) and linked to a dimension.

> **Unverified:** The exact `DEFINE HIERARCHY` syntax and the hierarchy annotations for the analytic engine
> were not reread for this module. The example in 9.4 is illustrative; check the keyword documentation and
> the analytics annotation reference before use.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  SAC[SAP Analytics Cloud / Fiori analytical app] -- InA --> AE[Analytic engine in ABAP]
  AE --> Q[Analytical projection view - transient]
  Q --> Cube[Cube view entity]
  Cube --> D1[Dimension: Supplier]
  Cube --> D2[Dimension: Article]
  D2 --> H[Hierarchy: merchandise category]
  AE -- generated SQL --> HANA[(SAP HANA)]
  DCL[DCL of cube] --> AE
```

The analytic engine reads the query metadata, builds SQL on the cube and dimensions, pushes aggregation to
SAP HANA, and applies formulas, restricted measures, currency conversion and hierarchy logic. Some
operations (for example certain exception aggregations or formulas) run in the engine rather than in the
database, which matters for performance.

## 6. Business use cases

- Purchasing volume by supplier, merchandise category and month.
- STO volume between distribution centres and stores.
- Sell-through by season and generic article (Fashion).
- Open order value with currency conversion to group currency.

## 7. Technical use cases

- Live SAP Analytics Cloud connection to S/4HANA without data replication.
- KPI tiles and analytical list pages in Fiori.
- Planning with aggregation levels and write-back (advanced).

## 8. Step-by-step implementation

1. Find released SAP cubes and dimensions for your area first.
2. If needed, build dimension views (`#DIMENSION`) with texts.
3. Build or reuse a cube (`#CUBE`) with measures and foreign key associations.
4. Add a DCL role to the cube.
5. Create the analytical projection view; place elements on axes; add restricted measures.
6. Create a service definition and an InA-capable service binding as documented for your release, or use
   the query in a Fiori analytical app (verify binding type).
7. Test in the data preview for analytical queries in ADT, then in SAP Analytics Cloud.

## 9. Code examples

### 9.1 Supplier dimension

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Table `LFA1`; example custom object `ZI_SupplierDimEx` |
| Required released APIs | None (use `I_Supplier` in ABAP Cloud) |
| Clean Core | Level C |
| Known limitations | No time dependency |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Supplier dimension (example)'
@Analytics.dataCategory: #DIMENSION
@ObjectModel.representativeKey: 'Supplier'
define view entity ZI_SupplierDimEx
  as select from lfa1
{
      @ObjectModel.text.element: [ 'SupplierName' ]
  key lifnr as Supplier,
      @Semantics.text: true
      name1 as SupplierName,
      land1 as Country
}
```

### 9.2 Purchasing volume cube

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_PurOrdItemEx`, `ZI_SupplierDimEx`, `ZI_PlantEx`, `ZI_PurVolumeCubeEx` |
| Required released APIs | None |
| Clean Core | Level C through sources |
| Known limitations | No date dimension; add document date for time analysis |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Purchasing volume cube (example)'
@Analytics.dataCategory: #CUBE
define view entity ZI_PurVolumeCubeEx
  as select from ZI_PurOrdItemEx
  association of many to one ZI_SupplierDimEx as _Supplier on _Supplier.Supplier = $projection.Supplier
  association of many to one ZI_PlantEx       as _Plant    on _Plant.Plant       = $projection.Plant
{
  key PurchaseOrder,
  key PurchaseOrderItem,
      @ObjectModel.foreignKey.association: '_Supplier'
      Supplier,
      @ObjectModel.foreignKey.association: '_Plant'
      Plant,
      SupplyingPlant,
      PurchaseOrderType,
      Material,
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      OrderQuantity,
      OrderQuantityUnit,
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      NetAmount,
      DocumentCurrency,
      _Supplier,
      _Plant
}
```

### 9.3 Analytical projection view with a restricted measure

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | Release with analytical projection views (BTP 2111+; on-premise verify) |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | All ABAP deployment models where available |
| Required objects | Example custom objects `ZI_PurVolumeCubeEx`, `ZC_PurVolumeQryEx` |
| Required released APIs | None |
| Clean Core | Level A if the cube is custom-on-released; here Level C through the cube |
| Known limitations | `UB` as STO type is an example value |
| Verification | Documentation-verified but unexecuted (structure from SRC-CDS-006, SRC-CDS-015) |

```sql
@AccessControl.authorizationCheck: #NOT_ALLOWED
@EndUserText.label: 'Purchasing volume query (example)'
define transient view entity ZC_PurVolumeQryEx
  provider contract analytical_query
  as projection on ZI_PurVolumeCubeEx
{
  @AnalyticsDetails.query.axis: #ROWS
  Supplier,
  @AnalyticsDetails.query.axis: #ROWS
  Plant,
  @AnalyticsDetails.query.axis: #FREE
  PurchaseOrderType,
  @AnalyticsDetails.query.axis: #COLUMNS
  NetAmount,
  @AnalyticsDetails.query.axis: #COLUMNS
  OrderQuantity,
  @AnalyticsDetails.query.axis: #COLUMNS
  @EndUserText.label: 'STO quantity'
  case when PurchaseOrderType = 'UB' then OrderQuantity end as StoQuantity
}
```

### 9.4 Merchandise category hierarchy (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail |
| Target release | Release with CDS hierarchies (verify) |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_MerchCatNodeEx` (with `Node`, `ParentNode`, association `_Parent`), `ZH_MerchCatEx` |
| Required released APIs | None |
| Clean Core | Level C or A depending on source |
| Known limitations | Syntax not verified; retail merchandise category hierarchies are stored in SAP-specific tables that must be checked |
| Verification | Illustrative or pseudocode |

```sql
define hierarchy ZH_MerchCatEx
  as parent child hierarchy(
    source ZI_MerchCatNodeEx
    child to parent association _Parent
    start where ParentNode is initial
    siblings order by Node
  )
{
  Node,
  ParentNode,
  $node.hierarchy_level as HierarchyLevel
}
```

## 10. Explanation of the code

- **9.1** gives the analytic engine a key with text. `representativeKey` tells it which key represents the
  entity.
- **9.2** marks measures with `@Aggregation.default: #SUM` and links characteristics to dimensions.
  Dimension attributes (supplier country) are reachable through `_Supplier` without being cube fields.
- **9.3** is a transient query. The restricted measure has exactly one `WHEN` and no `ELSE`, as required.
  Access control comes from the cube.
- **9.4** shows the general shape of a parent-child hierarchy; treat it as a sketch.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
erDiagram
  PURCHASING_CUBE }o--|| SUPPLIER_DIM : "_Supplier"
  PURCHASING_CUBE }o--|| PLANT_DIM : "_Plant"
  PURCHASING_CUBE }o--|| ARTICLE_DIM : "_Article"
  ARTICLE_DIM }o--|| MERCH_CATEGORY_HIER : "hierarchy"
  SUPPLIER_DIM ||--o{ SUPPLIER_TEXT : "text"
```

## 12. Best practices

> **Recommended practice:** Reuse SAP's released cubes and dimensions and build only custom queries on
> top. Custom cubes are justified when SAP has no cube for your data (for example custom tables).

- Keep cubes at the lowest needed grain; let the engine aggregate.
- Put texts and attributes in dimensions, not in cubes.
- Secure the cube with DCL; queries inherit it.
- Name queries with the `Query`/`Qry` suffix and cubes with `Cube`.
- Prefer analytical projection views for new queries where your release supports them.

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| Missing `@Aggregation.default` | Field treated as characteristic |
| Missing currency or unit reference | Wrong aggregation across currencies |
| Restricted measure with `ELSE` or two `WHEN` | Syntax error in analytical projection views |
| Reading the transient query with ABAP SQL | Not possible; no SQL view |
| Texts joined into the cube | Larger cube, language issues |

## 14. Anti-patterns

- **Reporting on transactional projection views:** list reports are not analytics; aggregation and
  navigation suffer.
- **Huge calculated measures in SQL:** prefer engine formulas or pre-calculated persisted values for heavy
  logic.
- **One query per user request:** design reusable queries with free characteristics.

## 15. Performance considerations

- Queries on very large cubes need restrictive default filters (for example a mandatory period).
- Some formulas and exception aggregations run in the analytic engine after reading detailed data;
  monitor data volume transferred from SAP HANA.
- `@Analytics.settings.maxProcessingEffort` documents expected effort for large InfoProviders
  (SRC-CDS-008).
- Analyse with the SQL trace and the analytic engine's own traces; see
  [CDS performance](../07-HANA-Performance/04-cds-performance.md).

## 16. Security considerations

- The analytical projection view has `#NOT_ALLOWED`; protection is the cube's DCL.
- Dimension views also need DCL if they expose sensitive master data through value helps.
- Data shown in SAP Analytics Cloud live connections stays under S/4HANA authorizations; replicated
  models do not.

## 17. Testing strategies

- Unit test cube logic with CDS test doubles (the cube is a normal view entity).
- Test queries in the ADT analytical data preview with restricted users.
- Compare totals with an independent ABAP SQL aggregation on the cube.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Text not shown | `@ObjectModel.text.*` on dimension, foreign key association on cube |
| Measure shows `*` or mixed values | Different currencies or units aggregated; add conversion or unit in drilldown |
| Query not visible in SAC | Service exposure, InA binding, authorization |
| Empty result | DCL on cube; mandatory filters |

## 19. Alternatives and trade-offs

| Option | Use |
| --- | --- |
| Embedded analytics (this module) | Operational reporting on live S/4HANA data |
| SAP Datasphere / Business Data Cloud | Cross-system, historical, large volume; needs extraction ([CDC](06-cds-extraction-and-cdc.md)) |
| BW/4HANA | Existing BW landscapes |
| ALV / list reports | Operational lists without analytics |

## 20. Real-world enterprise scenarios

**Buyer cockpit.** Buyers analyse PO volume by supplier and merchandise category for the current season.
SAP's released purchasing cube covered most needs; a custom analytical projection view added a restricted
measure for STO volume and a season filter. No data replication was needed.

**Season sell-through in Fashion.** Sales data volume was too high for live queries over multiple seasons.
The team kept the current season in embedded analytics and moved history to Datasphere through CDC-enabled
views.

## 21. Hands-on exercises

1. Build 9.1 to 9.3 and run the query in the analytical data preview.
2. Add a restricted measure for one supplier country using the dimension attribute through `_Supplier`
   (check whether path expressions are allowed there in your release).
3. Find SAP's released purchasing cube and query in your system and compare with your model.

## 22. Exercises with reference solutions

**Exercise 1.** Why does `SELECT * FROM zc_purvolumeqryex` fail? *Solution:* analytical projection views are
transient; no SQL view exists; only the analytic engine can consume them.

**Exercise 2.** Write a restricted measure for net amount of plant `1000`. *Solution:*
`case when Plant = '1000' then NetAmount end as NetAmountPlant1000`, on the column axis.

**Exercise 3.** Where is authorization defined for the query? *Solution:* in the DCL of the cube; the
query has `#NOT_ALLOWED`.

## 23. Interview questions and answers

1. **What are the analytical data categories?** Dimension, fact, cube, aggregation level.
2. **What is an analytical projection view?** A transient projection with provider contract
   `analytical_query` on a cube or dimension, consumed by the analytic engine.
3. **Can ABAP SQL read it?** No.
4. **How is a restricted measure written?** `case when <condition> then <measure> end` with one `WHEN` and
   no `ELSE`.
5. **Where does authorization come from?** From the cube's DCL.
6. **What links a cube to a dimension?** A foreign key association with
   `@ObjectModel.foreignKey.association`.
7. **What does `representativeKey` do?** Names the key element that represents the dimension.
8. **How is currency conversion done in a query?** With `currency_conversion` and `client => $session.client`.
9. **When do you replicate instead of using embedded analytics?** Cross-system, long history, very high
   volume, or heavy transformations.
10. **What protocol does SAP Analytics Cloud use for live queries?** InA.

## 24. Mastery checklist

- [ ] I can build a dimension, a cube and a query.
- [ ] I can write restricted and calculated measures.
- [ ] I can explain transient query views.
- [ ] I can secure an analytical model.

## 25. Related topics

- [Associations](02-associations-and-path-expressions.md)
- [Annotations](03-annotations.md)
- [VDM and released views](05-vdm-and-released-cds-views.md)
- [Extraction and CDC](06-cds-extraction-and-cdc.md)

## 26. Official documentation and references

- ABAP keyword documentation: analytical projection views and provider contracts (SRC-CDS-006),
  CDS hierarchies (SRC-CDS-001).
- Analytics annotations (SRC-CDS-008).
- SAP blog on analytical projection views (SRC-CDS-015).
- VDM naming conventions (SRC-CDS-012).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for data categories and analytical projection view rules; Medium for cube and
  dimension annotation patterns; Low for hierarchy syntax.
- Verified against: SRC-CDS-006, SRC-CDS-008, SRC-CDS-015.
- Not verified: `DEFINE HIERARCHY` syntax and analytics hierarchy annotations; on-premise minimum release
  of analytical projection views; service binding type for InA exposure; path expressions in restricted
  measures. No code was executed, syntax-checked or activated.
