---
id: SAP-CDS-ASSOCIATIONS-001
title: CDS associations, compositions and path expressions
domain: CDS
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-CDS-VIEW-ENTITIES-001
related_topics:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ANNOTATIONS-001
  - SAP-CDS-ANALYTICS-001
  - SAP-HANA-CDS-PERF-001
  - SAP-CAP-CDS-VS-ABAP-CDS-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Associations since ABAP 7.40 SP05; cardinality in words in view entities (release not confirmed, present in 8.16 documentation)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 8
tags: [cds, association, composition, path-expression, cardinality, join, to-parent, to-child, retail, generic-article]
aliases: [CDS association, path expression, to-many association, cardinality OF MANY TO ONE, composition]
sources: [SRC-CDS-001, SRC-CDS-003, SRC-CDS-013, SRC-HANA-001]
---

# CDS associations, compositions and path expressions

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - every VDM view and RAP business object is built from associations |
| Future relevance | High - stable concept, new syntax (cardinality in words) still being adopted |
| Clean Core relevance | Context dependent - associations to released views keep a model at Level A |
| Products and releases | All S/4HANA releases with CDS; view entity syntax from 7.55 |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

An association is a declared, named relationship from a CDS entity to a target entity. It becomes a join
only when someone follows it with a path expression. A composition is a special association that defines
a parent-child (containment) relationship for RAP business objects.

What matters at your level:

- **Cardinality is a contract with the optimizer.** SAP HANA uses it to drop joins it does not need. If
  the declared cardinality does not match the data, results are undefined, not just slow (SRC-CDS-003).
- **SAP now recommends cardinality in words**, for example `of many to one`, because it can improve query
  performance. Numeric `[0..1]` still works.
- **Path expressions to a to-many target multiply rows.** This is the most common cause of wrong totals
  in custom analytics.
- **Exposed associations cost nothing until used**, which is why VDM views expose many and join few.

## 2. Learning objectives

1. Declare associations with numeric and worded cardinality and explain source versus target cardinality.
2. Use path expressions in the element list, in `WHERE`, in filters and in ABAP SQL.
3. Predict the SQL join that a path expression produces and the effect on row counts.
4. Model compositions, to-parent associations and redirected associations in projections.
5. Model retail article structures (generic article and variants) and purchasing structures with
   associations.

## 3. Prerequisites

- [CDS view entities](01-cds-view-entities.md).
- SQL join semantics (inner, left outer, cardinality of a join).

## 4. Conceptual explanation

### 4.1 Association versus join

| Join | Association |
| --- | --- |
| Always executed when the view is read | Executed only when a path expression uses it |
| Fields must be selected in the view | Target fields are reachable by consumers without changing the view |
| Inner or left outer, chosen by you | Left outer by default; filters and attributes can change it |
| No metadata for frameworks | Frameworks use it (OData navigation, value help, text, foreign key) |

### 4.2 Cardinality

Two syntax forms exist (SRC-CDS-003):

- **In words (recommended):** `of {exact one | many | one} to {exact one | many | one}`. The first part is
  the source cardinality (how many source rows can point to one target row), the second the target
  cardinality.
- **Numeric:** `[min..max]` describes only the target. The source cardinality is implicitly many.

If you specify no cardinality, the default is many to one. The two forms cannot be mixed in one
association. The worded form is available in view entities, projection views, custom, abstract and table
entities, not in DDIC-based views.

| Meaning | Words | Numeric |
| --- | --- | --- |
| Item to header | `of many to exact one` (header always exists) or `of many to one` | `[1..1]` or `[0..1]` |
| Header to items | `of exact one to many` | `[0..*]` |
| Article to text in all languages | `of exact one to many` | `[0..*]` |
| Article to text in logon language (filtered) | `of exact one to one` | `[0..1]` |

> **SAP official:** Cardinality is descriptive, not prescriptive. It does not force a matching result set.
> A mismatch usually triggers a syntax check warning, and at runtime the result is undefined
> (SRC-CDS-003).

> **Technical restriction:** For to-child associations, the source cardinality must be `exact one` (or
> omitted, which then means exact one).

### 4.3 Exposure

Listing the association name (for example `_Supplier`) in the element list publishes it. Consumers (other
views, ABAP SQL, OData) can then follow it. Fields used in the `ON` condition must be present in the
element list of the source view, either directly or through `$projection`.

### 4.4 Path expressions

A path expression follows one or more associations: `_Header._Supplier.SupplierName`. Where it can appear:

- in the element list of a view (creates a join in this view),
- in `WHERE` and `HAVING` (to-one only),
- in the `ON` condition of another association (limited),
- in ABAP SQL with a backslash: `\_Header-Supplier`,
- with a filter in brackets: `_Text[ Language = $session.system_language ].ProductName`.

A filter can make a to-many association effectively to-one, which is how text associations are used.

### 4.5 Compositions

```text
composition [0..*] of ZI_SeasonArticleEx as _Article        (in the parent)
association to parent ZI_SeasonEx as _Season on ...          (in the child)
```

Compositions define the containment tree of a RAP business object: the root view entity declares
compositions to children, each child declares exactly one to-parent association. Deleting the parent in
RAP deletes children; locks and authorization are inherited along the tree. The RAP behaviour aspect is
covered in the RAP modules (planned ID SAP-RAP-OVERVIEW-001).

### 4.6 Redirection in projections

In a projection view, associations of the base view must be redirected to the projection of the target:
`_Article : redirected to composition child ZC_SeasonArticleEx`, `_Season : redirected to parent
ZC_SeasonEx`, or `redirected to ZC_X` for normal associations. Otherwise the service would expose the
non-projected base entity.

## 5. Internal working and architecture

When a path expression is used, the CDS compiler adds a join to the generated SQL. For an exposed but
unused association nothing is added. The declared cardinality is passed to SAP HANA as a join cardinality
hint (for example `MANY TO ONE`). SAP HANA can then remove a left outer to-one join when the query
requests no field from the target, because such a join cannot change the number of rows.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  Q[Consumer requests PurchaseOrder, NetAmount] --> V[View with path _Header.Supplier]
  V --> J{Is any target field requested?}
  J -- no, cardinality to-one --> P[HANA prunes the join]
  J -- yes --> L[Left outer many-to-one join executed]
  J -- cardinality wrong --> U[Undefined: row count can differ by field list]
```

The keyword documentation demonstrates this: with an incorrect default many-to-one cardinality on a
to-many relation, two `SELECT` statements on the same view return different numbers of rows depending on
which fields are requested (SRC-CDS-003). This is the clearest reason to always state cardinality.

> **SAP official:** If a path expression of a `to exact one` association is used with a filter condition,
> the join is rewritten to a `to one` join to avoid cardinality conflicts, with a syntax check warning.
> Setting the cardinality attribute `to exact one` in the path expression avoids the rewrite (SRC-CDS-003).

## 6. Business use cases

- **Retail article hierarchy:** generic article (configurable material, `MARA-ATTYP` generic) with its
  variants (`MARA-SATNR` points to the generic). A replenishment report needs variant-level stock and
  generic-level descriptions.
- **Purchasing:** purchase order item to header, supplier, material, plant and supplying plant (stock
  transport orders).
- **Texts:** article description in the user's language through a filtered text association.
- **Planning extraction:** a flat, one-row-per-key view for SAP IBP, built from many to-one paths.

## 7. Technical use cases

- OData navigation and `$expand` in RAP services.
- Value helps and foreign key relations (`@ObjectModel.foreignKey.association`).
- Text resolution (`@ObjectModel.text.association`).
- Analytical dimensions: a cube's foreign key association to a dimension view (see
  [analytical models](07-analytical-cds-models.md)).

## 8. Step-by-step implementation

1. Identify the relation and its true cardinality from the data model (keys and foreign keys).
2. Choose association (optional navigation) or join (always needed, may filter rows).
3. Declare the association with worded cardinality and an `ON` condition on key fields.
4. Expose it in the element list.
5. Use path expressions only for fields every consumer needs; leave the rest to consumers.
6. Check the generated SQL (*Show SQL CREATE Statement*) and look for unexpected to-many joins.
7. Test row counts with and without the path fields to detect wrong cardinality.

## 9. Code examples

### 9.1 Generic article and variants (on-premise, classic tables)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail / Fashion Management |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Table `MARA`, `MAKT`; example custom objects `ZI_ArticleEx`, `ZI_ArticleTextEx` |
| Required released APIs | None |
| Clean Core | Level C: reads SAP tables |
| Known limitations | `ATTYP` values '01' (generic) and '02' (variant) are the commonly used values; confirm them in your system with the domain values of `ATTYP` |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Retail article (example)'
define view entity ZI_ArticleEx
  as select from mara
  association of exact one to many ZI_ArticleEx     as _Variant
    on _Variant.GenericArticle = $projection.Article
  association of many to one       ZI_ArticleEx     as _GenericArticle
    on _GenericArticle.Article = $projection.GenericArticle
  association of exact one to many ZI_ArticleTextEx as _Text
    on _Text.Article = $projection.Article
{
  key matnr as Article,
      attyp as ArticleCategory,
      satnr as GenericArticle,
      matkl as MerchandiseCategory,
      meins as BaseUnit,
      _Variant,
      _GenericArticle,
      _Text
}
```

```sql
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Retail article text (example)'
@ObjectModel.dataCategory: #TEXT
define view entity ZI_ArticleTextEx
  as select from makt
{
  key matnr as Article,
      @Semantics.language: true
  key spras as Language,
      @Semantics.text: true
      maktx as ArticleName
}
```

### 9.2 Using the associations: variant list with generic text

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail / Fashion Management |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects from 9.1, `ZI_VariantOverviewEx` |
| Required released APIs | None |
| Clean Core | Level C (through 9.1) |
| Known limitations | Assumes '02' marks variants |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Variant with generic article text (example)'
define view entity ZI_VariantOverviewEx
  as select from ZI_ArticleEx as Variant
{
  key Variant.Article                       as VariantArticle,
      Variant.GenericArticle,
      Variant._Text[ Language = $session.system_language ].ArticleName
                                            as VariantName,
      Variant._GenericArticle._Text[ Language = $session.system_language ].ArticleName
                                            as GenericArticleName,
      Variant._GenericArticle.MerchandiseCategory
}
where Variant.ArticleCategory = '02'
```

The text path has `of exact one to many` cardinality but the language filter restricts it to one row per
article, so the row count stays one per variant. Remove the filter and the view returns one row per
variant and language.

### 9.3 Counting variants per generic article (to-many path in an aggregate)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail / Fashion Management |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects from 9.1, `ZI_GenericVariantCountEx` |
| Required released APIs | None |
| Clean Core | Level C (through 9.1) |
| Known limitations | The syntax check may warn about the to-many path; the warning is expected here because the aggregation is intended |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Variant count per generic article (example)'
define view entity ZI_GenericVariantCountEx
  as select from ZI_ArticleEx as Generic
{
  key Generic.Article                          as GenericArticle,
      count( distinct Generic._Variant.Article ) as NumberOfVariants
}
where Generic.ArticleCategory = '01'
group by Generic.Article
```

### 9.4 Stock transport order items with supplying and receiving plant

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_PurOrdItemEx` (module 01), `ZI_PlantEx`, `ZI_StoItemEx`; table `T001W` |
| Required released APIs | None |
| Clean Core | Level C |
| Known limitations | Identifies STOs by a filled supplying plant; document types (for example `UB`) differ per system |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Stock transport order item (example)'
define view entity ZI_StoItemEx
  as select from ZI_PurOrdItemEx as Item
  association of many to one ZI_PlantEx as _SupplyingPlant
    on _SupplyingPlant.Plant = $projection.SupplyingPlant
  association of many to one ZI_PlantEx as _ReceivingPlant
    on _ReceivingPlant.Plant = $projection.ReceivingPlant
{
  key Item.PurchaseOrder,
  key Item.PurchaseOrderItem,
      Item.SupplyingPlant,
      Item.Plant as ReceivingPlant,
      Item.Material,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      Item.OrderQuantity,
      Item.OrderQuantityUnit,
      _SupplyingPlant,
      _ReceivingPlant
}
where Item.SupplyingPlant <> ''
```

`ZI_PlantEx` is a simple example view on `T001W` with key `Plant`. Two associations to the same target
with different roles are normal; each gets its own alias and its own join when used.

### 9.5 Composition, to-parent and redirection

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 2020 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom objects `ZR_SeasonEx`, `ZR_SeasonArticleEx`, `ZC_SeasonEx`, `ZC_SeasonArticleEx`, table entity or table `zseason_art` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Behaviour definition not shown |
| Verification | Documentation-verified but unexecuted |

```sql
define root view entity ZR_SeasonEx
  as select from zseason_te
  composition [0..*] of ZR_SeasonArticleEx as _Article
{
  key season_year as SeasonYear,
  key season_code as SeasonCode,
      season_name as SeasonName,
      _Article
}

define view entity ZR_SeasonArticleEx
  as select from zseason_art
  association to parent ZR_SeasonEx as _Season
    on  $projection.SeasonYear = _Season.SeasonYear
    and $projection.SeasonCode = _Season.SeasonCode
{
  key season_year as SeasonYear,
  key season_code as SeasonCode,
  key article     as Article,
      _Season
}
```

```sql
define root view entity ZC_SeasonEx
  provider contract transactional_query
  as projection on ZR_SeasonEx
{
  key SeasonYear,
  key SeasonCode,
      SeasonName,
      _Article : redirected to composition child ZC_SeasonArticleEx
}
```

Each definition lives in its own data definition (DDLS); they are shown together for reading.

### 9.6 Path expressions in ABAP SQL

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom object `ZI_StoItemEx` |
| Required released APIs | None |
| Clean Core | Inherits the level of the view used |
| Known limitations | Requires `_SupplyingPlant` and `_ReceivingPlant` exposed with a `PlantName` element |
| Verification | Documentation-verified but unexecuted |

```abap
SELECT FROM zi_stoitemex
  FIELDS purchaseorder,
         purchaseorderitem,
         \_supplyingplant-plantname AS supplying_plant_name,
         \_receivingplant-plantname AS receiving_plant_name
  WHERE material = @lv_article
  INTO TABLE @DATA(lt_sto).
```

## 10. Explanation of the code

- **9.1** declares a self-association in both directions. `$projection.Article` refers to the element in
  this view's element list. The to-many `_Variant` has source cardinality `exact one` because each variant
  row belongs to exactly one generic article.
- **9.2** uses filtered text paths. `$session.system_language` is the logon language. Each filtered path
  becomes a separate left outer join on `MAKT`.
- **9.3** follows a to-many association inside an aggregate. Here the row multiplication is the point,
  and `count( distinct ... )` makes the result robust.
- **9.4** shows role-named associations to the same target. When the user hides the plant names, SAP HANA
  can prune both joins thanks to `to one`.
- **9.5** shows the containment pattern: composition in the parent, `association to parent` in the child,
  redirection in the projection.
- **9.6** shows the ABAP SQL backslash syntax for path expressions.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
erDiagram
  GENERIC_ARTICLE ||--o{ VARIANT : "has variants (SATNR)"
  GENERIC_ARTICLE ||--o{ ARTICLE_TEXT : "texts (MAKT)"
  VARIANT ||--o{ ARTICLE_TEXT : "texts (MAKT)"
  PO_HEADER ||--|{ PO_ITEM : "items (EBELN)"
  PO_ITEM }o--|| PLANT : "receiving plant (WERKS)"
  PO_ITEM }o--o| PLANT : "supplying plant (RESWK)"
  PO_ITEM ||--|{ SCHEDULE_LINE : "schedule lines (EKET)"
```

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  R[ZR_SeasonEx root] -- composition 0..* --> C[ZR_SeasonArticleEx child]
  C -- to parent --> R
  PR[ZC_SeasonEx projection] -- redirected to composition child --> PC[ZC_SeasonArticleEx]
  PR -. projection on .-> R
  PC -. projection on .-> C
```

## 12. Best practices

> **Recommended practice:** Declare cardinality in words on every association, and choose it from the
> data model (keys), not from what the current data happens to contain.

- Expose associations generously in interface views; use path expressions sparingly.
- Name associations with a leading underscore and a role name (`_SupplyingPlant`, not `_T001W`).
- Use a filtered text association plus `@ObjectModel.text.association` instead of a hard join to the text
  table, so UIs and analytics can pick the language.
- Avoid to-many paths in the element list of non-aggregating views.
- Keep `ON` conditions on key fields so the optimizer can use indexes and prune joins.

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| No cardinality on a header-to-item association | Default many-to-one is wrong; results depend on requested fields |
| Path to a to-many association in a list view | Duplicate rows, inflated totals |
| `ON` condition using a field not in the element list | Syntax error; add it or use the source alias |
| Forgetting redirection in a projection | Service exposes base entity; RAP checks fail |
| Text path without language filter | One row per language |
| Using `inner join` where data may be missing | Rows silently disappear (for example items without a supplier) |

## 14. Anti-patterns

- **Join everything, expose nothing:** every consumer pays for every join.
- **Cardinality copied from a template:** `[0..1]` pasted on every association, including to-many ones.
- **Using associations as filters by accident:** a path in `WHERE` on a to-many target is not allowed and
  workarounds that turn it into an inner join change semantics.
- **Deep path chains in consumption views:** `_A._B._C._D.Field` hides four joins in one line; flatten
  the reused part into an interface view.

## 15. Performance considerations

- Correct to-one cardinality enables join pruning; this is often the single biggest gain for wide VDM
  stacks (see [CDS performance](../07-HANA-Performance/04-cds-performance.md)).
- Each filtered path creates its own join. Two paths through the same association with the same filter
  are normally merged into one join; different filters give different joins.
- A calculated field in an association `ON` condition or join condition can stop filter pushdown. SAP's
  performance team reported a case where such a calculated join field caused a full scan of about 64
  million rows instead of about 15 thousand (SRC-HANA-001, reported by SAP author).
- To-many paths in analytics are expected but must be aggregated; in transactional lists they are a
  defect.

## 16. Security considerations

- DCL conditions can use path expressions (for example restrict items by the header's purchasing
  organization). The path is joined at runtime for every access, so keep it to-one and on keys.
- Do not assume that following an association in ABAP SQL also applies the DCL role of the target
  entity. Design the access condition on the entity that the user reads.

> **Unverified:** How DCL roles of association targets are evaluated for path expressions in ABAP SQL was
> not confirmed in the sources read. Test it with a restricted user before you rely on it.
- See [access control](04-access-control.md).

## 17. Testing strategies

- Row-count test: query the view once with only key fields and once with all path fields. The counts
  must be equal for to-one paths.
- Use the CDS test double framework with crafted data: a header with two items, an article with three
  variants and two languages.
- Include missing-target cases (variant whose generic article was deleted) to check left outer behaviour.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Totals too high | A to-many path in the element list; look for `MANY` in the generated SQL joins |
| Rows vary with field selection | Wrong cardinality |
| Syntax warning about cardinality | Compare declared cardinality with key definition of the target |
| Navigation missing in OData | Association not exposed or not redirected in projection |
| Slow query with many joins | Use SQL trace and PlanViz; see [SQL analysis](../07-HANA-Performance/02-sql-performance-analysis.md) |

## 19. Alternatives and trade-offs

| Option | Use when | Trade-off |
| --- | --- | --- |
| Association + path | Optional navigation, metadata needed | Join created per use |
| Join | Always needed, may restrict rows | Always executed |
| Separate view | Reused combination | One more layer |
| ABAP SQL join in code | One-off report | No reuse, no metadata |

## 20. Real-world enterprise scenarios

**Fashion replenishment cockpit.** Planners see generic articles with aggregated stock across sizes and
colours and drill down to variants. The interface layer exposes `_Variant`, `_Text` and stock
associations; an aggregating view sums variant stock per generic article; the list report uses the
generic view and navigates to variants through `_Variant`. A defect seen in practice: a developer added
`_Variant.Article` to the generic list, doubling rows per size and producing wrong totals.

**IBP extraction of stock transport orders.** A flat extraction view must deliver one row per STO item.
Every association in it must be to-one; supplying and receiving plant attributes are joined through
role-named associations, and schedule lines are delivered in a separate view so that the item view stays
one row per key. See [extraction and CDC](06-cds-extraction-and-cdc.md).

## 21. Hands-on exercises

1. Build 9.1 and 9.2 in a sandbox with article data and compare row counts with and without the language
   filter.
2. Change `_Variant` cardinality to `of many to one`, read the view with and without the variant field, and
   observe the warning and the results.
3. Add a schedule line association (`EKET`) to a PO item view and write a query that sums open quantity
   per item.

## 22. Exercises with reference solutions

**Exercise 1.** What is the source cardinality from purchase order header to items, and why?
*Solution:* `exact one`. Each item row belongs to exactly one header. Written as `of exact one to many`.

**Exercise 2.** A view shows 1,000 PO items, but adding `_ScheduleLine.DeliveryDate` gives 1,340 rows. Why?
*Solution:* schedule lines are to-many; the path creates a join that returns one row per schedule line.
Aggregate (for example `min( _ScheduleLine.DeliveryDate )`) or model schedule lines in their own view.

**Exercise 3.** Write the projection line that exposes a to-parent association.
*Solution:* `_Season : redirected to parent ZC_SeasonEx`.

## 23. Interview questions and answers

1. **What is the difference between an association and a join?** An association is a declared relation
   that becomes a join only when a path expression uses it; a join always runs.
2. **What is the default cardinality?** Many to one.
3. **Which cardinality syntax does SAP recommend?** The worded syntax (`of many to one`), which can improve
   query performance in some scenarios.
4. **What happens if cardinality is wrong?** Results are undefined and can vary with the requested fields;
   a syntax warning usually appears.
5. **How does SAP HANA use cardinality?** To prune left outer to-one joins whose target fields are not
   requested.
6. **What is a composition?** A containment association from parent to child in a RAP BO; the child has a
   to-parent association.
7. **What must happen to associations in a projection view?** They must be redirected to the projection
   of the target (`redirected to`, `redirected to composition child`, `redirected to parent`).
8. **How do you avoid duplicate rows from a text association?** Filter on language in the path or use a
   text association with `@ObjectModel.text.association` and let the consumer choose.
9. **How do you write a path expression in ABAP SQL?** With a backslash: `\_assoc-field`.
10. **Why expose rather than join?** Exposure is free until used, keeps the view narrow and gives
    frameworks navigation metadata.
11. **Can a to-many association be used in WHERE?** Not for a plain comparison; the documentation requires
    a to-one target (max cardinality 1 in numeric syntax) for associations used in a WHERE condition.
12. **What source cardinality must a to-child association have?** Exact one.

## 24. Mastery checklist

- [ ] I can state the cardinality of ten common SAP relations in words.
- [ ] I can predict whether a path expression changes the row count.
- [ ] I can model a composition tree with projections.
- [ ] I can explain join pruning to a performance analyst.
- [ ] I can model generic article to variant relations correctly.

## 25. Related topics

- [CDS view entities](01-cds-view-entities.md)
- [Annotations](03-annotations.md)
- [Analytical models](07-analytical-cds-models.md)
- [CDS performance](../07-HANA-Performance/04-cds-performance.md)

## 26. Official documentation and references

- ABAP keyword documentation: associations, path expressions, compositions (SRC-CDS-001); cardinality
  (SRC-CDS-003).
- SAP ABAP cheat sheet on CDS view entities (SRC-CDS-013).
- SAP performance analysis overview (SRC-HANA-001).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for cardinality syntax and semantics (read in full); Medium for composition and
  redirection syntax (from cheat sheet and documentation summaries); Low for retail field values.
- Verified against: SRC-CDS-003, SRC-CDS-013, SRC-CDS-001.
- Not verified: values of `MARA-ATTYP` for generic and variant articles; STO document types; DCL behaviour
  when following associations in ABAP SQL; release in which worded cardinality became available. No code
  was executed, syntax-checked or activated.
