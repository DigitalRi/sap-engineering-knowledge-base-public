---
id: SAP-HANA-CDS-PERF-001
title: CDS performance - stacking, joins, parameters, calculations and buffering
domain: HANA
type: module
difficulty: expert
priority: P0
prerequisites:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ASSOCIATIONS-001
  - SAP-HANA-SQL-ANALYSIS-001
related_topics:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ASSOCIATIONS-001
  - SAP-CDS-DCL-001
  - SAP-CDS-CDC-001
  - SAP-HANA-PUSHDOWN-001
  - SAP-HANA-SQL-ANALYSIS-001
  - SAP-DATA-EMBEDDED-001
  - SAP-RETAIL-ARTICLE-001
  - SAP-ENH-TRACES-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "View entity buffering from 7.55 era (verify); delegated and propagated buffers: 8.16"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 10
tags: [hana, cds, performance, view-stacking, join-pruning, cardinality, filter-pushdown, calculated-fields, buffering, planviz]
aliases: [CDS performance, slow CDS view, view stacking, CDS buffering, entity buffer, join pruning]
sources: [SRC-HANA-001, SRC-CDS-003, SRC-CDS-004, SRC-CDS-002, SRC-HANA-006, SRC-HANA-007, SRC-HANA-008]
---

# CDS performance - stacking, joins, parameters, calculations and buffering

| Attribute | Value |
| --- | --- |
| Difficulty | Expert |
| Estimated effort | 10 hours (at 10 h/week: 1 week) |
| Market relevance | High - slow CDS-based Fiori apps and extractions are frequent escalations |
| Future relevance | High - more logic moves into CDS with ABAP Cloud and RAP |
| Clean Core relevance | Not applicable - performance techniques apply at every level; avoid Level C shortcuts as a "performance fix" |
| Products and releases | All CDS releases; buffering options depend on release |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

A CDS view does not run by itself. ABAP SQL, an OData request or the analytic engine sends a statement on
the top view; SAP HANA expands the whole stack into one plan and optimizes it. Performance therefore
depends on whether the optimizer can:

1. **Push filters down** to the base tables early.
2. **Prune joins** that the consumer does not need (requires correct to-one cardinality).
3. **Avoid expensive calculations** on large intermediate results.
4. **Avoid row explosion** from to-many joins.

The most common causes of slow CDS views, in order of how often they appear in practice (expert judgment):
calculations used in filters or join conditions, to-many paths in list views, very deep stacks with
redundant joins, wide authorizations producing heavy DCL predicates, conversions (currency, unit) on
large sets, and `UNION` instead of `UNION ALL`.

SAP's performance team reported one case that summarizes the most important lesson: a calculated field in
a CDS join condition blocked filter pushdown and caused a full scan of about 64 million rows instead of
about 15 thousand. Removing it from the join and calculating in ABAP cut HANA execution from about 1
second to 57 ms and a batch from 194 seconds to 2.6 seconds (SRC-HANA-001, reported by SAP author).

## 2. Learning objectives

1. Explain how a view stack becomes one SQL plan.
2. Identify modelling patterns that block filter pushdown or join pruning.
3. Use parameters, filters and narrow views correctly.
4. Configure view entity buffering within its restrictions.
5. Analyse a slow CDS view systematically with ADT, SQL trace and PlanViz.

## 3. Prerequisites

- [CDS view entities](../05-CDS/01-cds-view-entities.md), [associations](../05-CDS/02-associations-and-path-expressions.md).
- [SQL performance analysis](02-sql-performance-analysis.md).

## 4. Conceptual explanation

### 4.1 View stacking

VDM stacks can be ten or more levels deep. Depth alone is not the problem; the optimizer merges views.
Problems arise when a layer contains something the optimizer cannot move across: aggregation, `DISTINCT`,
`UNION`, window logic, certain calculated expressions, or outer joins with filter conditions on the
optional side.

### 4.2 Join pruning and cardinality

A left outer to-one join whose target fields are not requested can be removed. That only works when the
cardinality is declared correctly and the join is left outer. Inner joins cannot be pruned (they can
remove rows), and to-many joins cannot be pruned (they can add rows). A wrong cardinality makes results
depend on the requested fields (SRC-CDS-003).

### 4.3 Filter pushdown

A filter on a top-level element can be pushed to the base table only if the element maps to a base column
through operations the optimizer can invert or pass through. Typical blockers:

- the filtered element is a calculation (`concat`, `case`, `cast` with conversion, arithmetic),
- the filter is applied above an aggregation on a non-grouped field,
- the filter targets the optional side of an outer join,
- the element is the result of a currency or unit conversion.

### 4.4 Parameters versus filters

Parameters force the consumer to provide a value and can be placed deep in the stack, for example in a
`WHERE` on the base table or in a function. They are useful for key dates and for inputs to functions
(conversion date, target currency). Ordinary filters are better for optional selections because the
consumer decides. Parameters prevent buffering of the view entity (SRC-CDS-004).

### 4.5 Calculated fields

Calculations are cheap on small results and expensive on large intermediate results, especially when they
are used to join or filter. Rules of thumb (expert judgment):

- Never join on a calculated field over large tables; persist the value or restructure the model.
- Keep calculations in the top layers, after filters have reduced the data.
- Conversions (`currency_conversion`, `unit_conversion`) on detailed rows are expensive; aggregate first
  when the business logic allows it.

### 4.6 Buffering view entities (SRC-CDS-004)

- Allow buffering in the view with `@AbapCatalog.entityBuffer.definitionAllowed: true`.
- Define the buffer in a separate object (`define view entity buffer on ...`), one buffer type per layer.
- Restrictions: data sources only DDIC tables or buffer-allowed view entities; at least one key field with
  total key length up to 900 bytes and no LOB keys; no parameters; no time-dependent calculations; no
  session variables except the client; no data aging tables; not extended; not combined with a propagated
  buffer.
- Buffering applies only to ABAP SQL access.
- 8.16 adds delegated buffers (`TYPE DELEGATED`) and propagated buffers
  (`@AbapCatalog.entityBuffer.propagationAllowed` plus `propagate view entity buffer on ...`) (SRC-CDS-002).

Buffering suits small, rarely changing data such as customizing and value help content, not purchasing
documents.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  Q[Consumer: SELECT Supplier, NetAmount FROM ZC_ WHERE Plant = '1000'] --> M[SAP HANA: merge view stack]
  M --> P1[Prune unused to-one joins]
  P1 --> P2[Push Plant filter down to EKPO]
  P2 --> X{Blocked?}
  X -- calculated join key / aggregation / outer side filter --> Full[Large intermediate result, full scans]
  X -- no --> Small[Selective access, small joins]
```

The plan you see in PlanViz is the merged result. A view that looks simple at the top can hide twenty joins
from lower layers. ADT's dependency analyzer and *Show SQL CREATE Statement* help to reveal the stack.

## 6. Business use cases

- Purchasing Fiori list on PO items with supplier, article and plant texts.
- Retail article overview with generic and variant articles and stock.
- CDC extraction view re-read by keys during peak changes.

## 7. Technical use cases

- Reviewing new views before go-live with expected volumes from `@ObjectModel.usageType.sizeCategory`.
- Root-cause analysis of a slow RAP list report.
- Choosing between a view, a buffered view, and ABAP post-processing.

## 8. Step-by-step implementation

**Analysing a slow CDS view**

1. Reproduce with the consumer's real request (same fields, filters, user).
2. Trace (ST05 or ADT SQL trace) and confirm the time is in the database.
3. Open the plan (PlanViz or SQL Analyzer). Find the operator with the highest time and the largest
   intermediate result.
4. Map that operator back to a view layer (dependency analyzer).
5. Check: is the filter reaching the base table? Is a join executed that the consumer does not need? Is
   there a to-many join? Is a calculation executed on many rows?
6. Change the model (cardinality, join type, move calculation, add a narrower view) or the consumer
   (fewer fields, mandatory filter).
7. Re-measure with the same request.

## 9. Code examples

### 9.1 Calculated join key (before)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_PurOrdItemEx`, `zsupp_rating` (custom table keyed by supplier and year), `ZI_PoWithRatingSlowEx` |
| Required released APIs | None |
| Clean Core | Level C through sources |
| Known limitations | Anti-pattern shown deliberately |
| Verification | Illustrative or pseudocode |

```sql
define view entity ZI_PoWithRatingSlowEx
  as select from ZI_PurOrdItemEx as Item
    inner join   ekko as Head on Head.ebeln = Item.PurchaseOrder
    left outer join zsupp_rating as R
      on  R.supplier = Item.Supplier
      and R.rating_year = substring( cast( Head.bedat as abap.char(8) ), 1, 4 )
{
  key Item.PurchaseOrder,
  key Item.PurchaseOrderItem,
      Item.Supplier,
      Item.Plant,
      R.score as SupplierScore
}
```

### 9.2 Persisted or pre-computed key (after)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `zsupp_rating_d` (rating with valid_from and valid_to dates), `ZI_PoWithRatingEx` |
| Required released APIs | None |
| Clean Core | Level C through sources |
| Known limitations | Requires changing the rating table design to date intervals |
| Verification | Illustrative or pseudocode |

```sql
define view entity ZI_PoWithRatingEx
  as select from ZI_PurOrdItemEx as Item
    inner join   ekko as Head on Head.ebeln = Item.PurchaseOrder
  association of many to one zsupp_rating_d as _Rating
    on  _Rating.supplier   =  $projection.Supplier
    and _Rating.valid_from <= $projection.DocumentDate
    and _Rating.valid_to   >= $projection.DocumentDate
{
  key Item.PurchaseOrder,
  key Item.PurchaseOrderItem,
      Item.Supplier,
      Item.Plant,
      Head.bedat as DocumentDate,
      _Rating
}
```

Consumers that need the score follow `_Rating.score`; others pay nothing. The join compares stored columns,
so filters on plant and supplier can be pushed down. Whether the date-range condition is efficient depends
on data volume; measure.

### 9.3 Aggregate before converting

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_PurOrdItemEx`, `ZI_PoValueByPlantEx`, `ZI_PoValueByPlantEurEx` |
| Required released APIs | None |
| Clean Core | Level C through sources |
| Known limitations | Converting aggregated amounts uses one exchange rate date for all documents; check with the business that this is acceptable |
| Verification | Illustrative or pseudocode |

```sql
define view entity ZI_PoValueByPlantEx
  as select from ZI_PurOrdItemEx
{
  key Plant,
  key DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      sum( NetAmount ) as NetAmount
}
group by Plant, DocumentCurrency
```

```sql
define view entity ZI_PoValueByPlantEurEx
  with parameters p_date : abap.dats
  as select from ZI_PoValueByPlantEx
{
  key Plant,
  key DocumentCurrency,
      @Semantics.amount.currencyCode: 'TargetCurrency'
      currency_conversion( amount             => NetAmount,
                           source_currency    => DocumentCurrency,
                           target_currency    => cast( 'EUR' as abap.cuky ),
                           exchange_rate_date => $parameters.p_date,
                           client             => $session.client ) as NetAmountEur,
      cast( 'EUR' as abap.cuky ) as TargetCurrency
}
```

### 9.4 Buffered value help view

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | Release with view entity buffering (verify) |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom objects `zseason_te` or a DDIC table, `ZI_SeasonVHEx`, its buffer definition |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Buffer definition object syntax shown in outline; table entity as source requires 8.16 and must itself allow buffering |
| Verification | Illustrative or pseudocode (rules from SRC-CDS-004) |

```sql
@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.entityBuffer.definitionAllowed: true
@EndUserText.label: 'Season value help (example)'
define view entity ZI_SeasonVHEx
  as select from zseason_te
{
  key season_year as SeasonYear,
  key season_code as SeasonCode,
      season_name as SeasonName
}
```

```sql
define view entity buffer on ZI_SeasonVHEx
  layer customer
  type full
```

## 10. Explanation of the code

- **9.1** joins on a value calculated from a date. SAP HANA has to compute it for many rows and cannot use
  it to restrict either side early. This is the pattern SAP's team reported.
- **9.2** compares stored columns and turns the rating into an association that is joined only when
  requested.
- **9.3** aggregates to plant and currency first, then converts few rows. Note the semantic change: one
  exchange rate date for all documents.
- **9.4** buffers a small, rarely changing view. The view fulfils the restrictions: no parameters, no
  session variables, keys present.

> **Unverified:** The exact buffer definition syntax in 9.4 (keywords `layer` and `type`) is an outline
> based on the keyword documentation summary; check the ABENCDS view entity buffer page of your release.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  S[Slow CDS-based request] --> T[Trace: DB time dominant?]
  T -- no --> A[ABAP or UI issue]
  T -- yes --> P[Plan: biggest operator]
  P --> C1{Large scan before filter?}
  C1 -- yes --> F[Calculated filter or join key; outer-side filter; aggregation order]
  P --> C2{Join not needed by consumer?}
  C2 -- yes --> K[Wrong cardinality or inner join; expose instead of path]
  P --> C3{Row count grows?}
  C3 -- yes --> M[To-many path; DISTINCT/UNION; fix grain]
  P --> C4{DCL predicate heavy?}
  C4 -- yes --> D[Long IN list; path in DCL; authorizations]
  P --> C5{Conversion on many rows?}
  C5 -- yes --> V[Aggregate first or convert in target]
```

## 12. Best practices

> **Recommended practice:** Design for pushdown: join and filter on stored key columns, keep calculations
> late and small, declare correct to-one cardinalities, and expose associations instead of selecting
> through them.

- Request only needed fields from consumers (Fiori `$select`, ABAP SQL field lists).
- Use `UNION ALL` unless duplicates must be removed.
- Avoid `DISTINCT` as a fix for duplicates; fix the grain.
- Give large views mandatory filters in consumption (for example a required plant or period).
- Set `@ObjectModel.usageType` honestly and review views with `#L` or larger size categories.
- Buffer only small, stable data.

## 13. Common mistakes

| Mistake | Symptom |
| --- | --- |
| Calculated join key | Full scans, slow regardless of filters |
| Inner join where left outer would allow pruning | Joins always executed |
| To-many path in list view | Duplicate rows, more data |
| Conversion on detailed rows | Long HANA execution |
| Filter on outer-join optional side in top view | Filter not pushed, or semantics turn into inner join |
| Parameters for optional selections | Consumers forced to pass values; no buffering |
| Buffering a transactional view | Stale data, invalidation overhead |

## 14. Anti-patterns

- **One view for every consumer:** the widest consumer defines the cost for all.
- **Fixing duplicates with DISTINCT:** hides a grain error and costs a sort.
- **Moving everything to ABAP after one slow view:** throws away pushdown; fix the model instead, except
  for targeted cases like SAP's reported calculated join field.

## 15. Performance considerations

- This whole module is about performance; the key levers are cardinality, filter pushdown, calculation
  placement, grain and authorization predicates.
- DCL conditions are part of every statement; test with realistic users (see
  [access control](../05-CDS/04-access-control.md)).
- CDC extraction re-reads views by key; a view that is fast for list requests can still be slow per key if
  keys are calculated (see [extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md)).

## 16. Security considerations

- Never remove DCL or switch to privileged access to make a view faster without a security decision.
- Buffered data is read without database round trips, but DCL still applies to ABAP SQL access of the
  view; verify behaviour for your release before buffering protected data.

## 17. Testing strategies

- Performance test each important consumer request (field list, filters) with production-like volume.
- Keep a baseline (trace and plan) per view version; compare after changes.
- Include users with narrow and wide authorizations.

## 18. Debugging and troubleshooting

| Symptom | Check in plan | Typical fix |
| --- | --- | --- |
| Full table scan on large table | Filter not applied at scan | Remove calculation from filter path; add stored field |
| Many joins for few fields | Joins not pruned | Cardinality to-one, left outer, expose association |
| Row count grows after join | To-many join | Change grain or aggregate |
| High time in calculation operator | Expression on many rows | Move calculation after aggregation or to ABAP for small results |
| Slow only for some users | Large DCL predicate | Authorization design |

## 19. Alternatives and trade-offs

| Option | When |
| --- | --- |
| Better CDS model | Default fix |
| Narrow consumer-specific view | Wide reuse view too heavy for one consumer |
| Buffering | Small, stable data read often |
| Calculation in ABAP after a selective read | Calculation blocks pushdown and result set is small (SAP-reported case) |
| Table function | Logic CDS cannot express efficiently; measure |
| Persisted pre-calculation | Value needed in joins and filters at high volume |

## 20. Real-world enterprise scenarios

**SAP-reported calculated join field.** As summarized in section 1: a calculated field in a join condition
blocked filter pushdown; moving the calculation to ABAP after a selective read gave large gains
(SRC-HANA-001).

**Retail article overview.** A list of generic articles also displayed "number of variants" through a
to-many path aggregated in the same view as twenty text paths. The plan showed the aggregation forcing all
text joins on the full article set. Splitting into an aggregating view (variant count per generic article)
joined to the list view through a to-one association reduced the work to the displayed page.

**Purchasing list with currency conversion.** Converting each PO item to EUR for a total took most of the
HANA time. Aggregating per document currency first (9.3) and converting the totals reduced the conversion
calls from hundreds of thousands to a few dozen, with an agreed change in exchange rate date semantics.

## 21. Hands-on exercises

1. Build 9.1 and 9.2 with test data and compare plans.
2. Take a slow view in your system and follow the troubleshooting flowchart; document each step.
3. Buffer a small customizing view and measure repeated reads with the SQL trace (table buffer trace).

## 22. Exercises with reference solutions

**Exercise 1.** Why does an inner join block pruning? *Solution:* it can remove rows, so the optimizer must
execute it even if no target field is requested.

**Exercise 2.** A view has `UNION` of two disjoint sources. What do you change? *Solution:* `UNION ALL`;
`UNION` removes duplicates with extra sorting.

**Exercise 3.** Can a view with parameters be buffered? *Solution:* no; parameters are a restriction for
view entity buffering.

## 23. Interview questions and answers

1. **How does SAP HANA execute a CDS stack?** It merges the views into one plan and optimizes it as a whole.
2. **What enables join pruning?** Left outer joins with correct to-one cardinality whose target fields are
   not requested.
3. **What blocks filter pushdown?** Calculations, aggregation order, outer-join optional side, conversions.
4. **Why are calculated join keys bad?** Computed for many rows; prevent early filtering; can cause full
   scans (SAP-reported 64 million rows case).
5. **Parameters or filters?** Parameters for mandatory inputs like key dates or conversion inputs; filters
   for optional selections.
6. **When to buffer a view entity?** Small, stable, frequently read data; within the restrictions.
7. **What changed in 8.16 for buffering?** Delegated and propagated buffers.
8. **How do you find the expensive layer?** Map the costly plan operator back to a view with the dependency
   analyzer.
9. **Why not use DISTINCT to fix duplicates?** It hides a grain error and costs a sort.
10. **How do authorizations influence performance?** DCL predicates join the WHERE clause; long IN lists or
    paths in DCL slow queries.
11. **What tools reveal the full stack?** ADT dependency analyzer, Show SQL CREATE Statement, PlanViz.

## 24. Mastery checklist

- [ ] I can read a merged plan and map it to view layers.
- [ ] I can name and fix the six common causes of slow CDS views.
- [ ] I can apply buffering within its restrictions.
- [ ] I test with realistic consumers, users and volumes.

## 25. Related topics

- [CDS view entities](../05-CDS/01-cds-view-entities.md)
- [Associations](../05-CDS/02-associations-and-path-expressions.md)
- [Access control](../05-CDS/04-access-control.md)
- [Extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md)
- [Code pushdown](01-code-pushdown.md)
- [SQL analysis](02-sql-performance-analysis.md)

## 26. Official documentation and references

- SAP performance analysis overview (SRC-HANA-001).
- Cardinality (SRC-CDS-003) and view entity buffering (SRC-CDS-004).
- 8.16 news (SRC-CDS-002).
- Tools for performance analysis (SRC-HANA-006); PlanViz and CDS query analysis blogs (SRC-HANA-007,
  SRC-HANA-008).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for buffering restrictions, cardinality effects and the SAP-reported case; Medium for
  the ranking of common causes (expert judgment).
- Verified against: SRC-HANA-001, SRC-CDS-003, SRC-CDS-004, SRC-CDS-002.
- Not verified: buffer definition syntax details; DCL behaviour for buffered views; minimum release of view
  entity buffering; plan behaviour of the date-range association in 9.2. Figures are SAP-reported, not
  measured here. No code was executed, syntax-checked or activated.
