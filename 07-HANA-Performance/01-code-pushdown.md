---
id: SAP-HANA-PUSHDOWN-001
title: Code pushdown on SAP HANA
domain: HANA
type: module
difficulty: intermediate
priority: P0
prerequisites: []
related_topics:
  - SAP-CDS-TABLE-FUNCTIONS-001
  - SAP-HANA-AMDP-001
  - SAP-HANA-CDS-PERF-001
  - SAP-HANA-SQL-ANALYSIS-001
  - SAP-CAP-HANA-SERVICE-001
  - SAP-DATA-DATASPHERE-001
  - SAP-EA-NFR-001
  - SAP-PATTERN-DATA-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "ABAP 7.40 SP05 for the new ABAP SQL syntax; most expressions from 7.50; check each feature for your release"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 8
tags: [hana, performance, code-pushdown, abap-sql, cds, amdp, for-all-entries, select-in-loop, column-store]
aliases: [code-to-data, code pushdown, ABAP SQL pushdown, HANA optimization of ABAP]
sources: [SRC-HANA-001, SRC-HANA-006, SRC-CDS-020, SRC-CDS-001]
---

# Code pushdown on SAP HANA

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - performance work in every S/4HANA project starts here |
| Future relevance | High - same principles apply in ABAP Cloud, where AMDP is restricted and CDS/ABAP SQL are the main tools |
| Clean Core relevance | Context dependent - pushdown through released CDS views and ABAP SQL is Level A; direct table access is Level C |
| Products and releases | S/4HANA all releases; ABAP SQL features vary by release |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

Code pushdown means moving data-intensive logic from the ABAP application server to SAP HANA: filter,
join, aggregate and calculate where the data is, and transfer only the result. The classic pattern
"select everything, then loop in ABAP" wastes network time and ABAP memory, and it ignores the strength of
SAP HANA's in-memory column store, which scans, aggregates and joins columns very efficiently.

The tools, from first choice to last:

1. **ABAP SQL** with expressions, joins, aggregates, subqueries and common table expressions.
2. **CDS view entities** for reusable models.
3. **CDS table functions and AMDP** when SQL cannot express the logic.

SAP's own guidance on AMDP is explicit: do not use AMDP if the same task can be achieved with ABAP SQL
(SRC-CDS-020).

Pushdown is not a goal in itself. A tight ABAP loop over a small, well-keyed internal table can be faster
than a complicated SQL statement. SAP's performance team describes a case where a `SELECT` in a loop with a
slow `READ TABLE` was fixed by one `FOR ALL ENTRIES` read plus a secondary sorted key, reducing runtime from
about 6 seconds to about 0.25 seconds (SRC-HANA-001, reported by SAP author). Measure first.

## 2. Learning objectives

1. Explain why pushdown helps on SAP HANA and when it does not.
2. Rewrite typical classic patterns (SELECT in LOOP, client-side aggregation, nested loops) with ABAP SQL.
3. Choose between ABAP SQL, CDS, table function and AMDP.
4. Recognize anti-patterns in code reviews.
5. Prove an improvement with measurements.

## 3. Prerequisites

- ABAP SQL basics; internal tables and keys.
- [CDS view entities](../05-CDS/01-cds-view-entities.md) is helpful.

## 4. Conceptual explanation

### 4.1 Where time goes

The SAP performance overview splits response time into ABAP processing, database network time and SAP
HANA execution time (SRC-HANA-001). Pushdown reduces the first two by sending less data and fewer
statements; it can increase the third. The net effect is what counts.

### 4.2 Principles

| Principle | Classic form | HANA-era form |
| --- | --- | --- |
| Keep result sets small | Use WHERE | Filter, aggregate and join in the database |
| Transfer little data | Avoid `SELECT *` | Select only needed columns; column store reads only those |
| Few round trips | No SELECT in loops | One set-based statement or a CDS view |
| Use indexes | Secondary indexes | Fewer needed on column store, but still relevant for selective row access and for row store tables |
| Avoid DB load | Logic in ABAP | Logic in the database where it is set-based |

### 4.3 ABAP SQL features to know

- Expressions in the field list: arithmetic, `CASE`, `CAST`, string functions, `COALESCE`.
- Aggregates with `GROUP BY` and `HAVING`.
- All join types, subqueries, `EXISTS`, `IN ( SELECT ... )`.
- Common table expressions: `WITH +name AS ( SELECT ... ) SELECT ... FROM +name`.
- `UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT` (release-dependent).
- Path expressions on CDS associations (`\_assoc-field`).
- Window expressions with `OVER( ... )` (release-dependent; verify).
- `INSERT ... FROM ( SELECT ... )` for set-based writes into your own tables.

> **Expert judgment:** Before writing AMDP, check the ABAP SQL documentation of your release. Many
> constructs that needed AMDP in 2016 (CTEs, set operators, more functions) are available in ABAP SQL now.

### 4.4 `FOR ALL ENTRIES` versus join

`FOR ALL ENTRIES` (FAE) sends packages of the driver table to the database and merges results in ABAP.
It is useful when the driver table comes from non-database logic. Rules: never with an empty driver table
(reads everything), remove duplicates first, and prefer a join or subquery when the driver data is in the
database anyway.

### 4.5 Row store and column store

S/4HANA application tables are mostly column store. Column store is efficient for scans, aggregations and
reading a few columns of many rows; it is less efficient for reading all columns of single rows. This is
why `SELECT *` is more expensive on column store than on a row database: each column is a separate
structure.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph Before[Data-to-code]
    A1[SELECT * FROM ekpo] --> A2[100k rows to ABAP]
    A2 --> A3[LOOP: SELECT SINGLE ekko per row]
    A3 --> A4[ABAP aggregation]
  end
  subgraph After[Code-to-data]
    B1[ABAP SQL: join, WHERE, GROUP BY] --> B2[SAP HANA column store]
    B2 --> B3[200 aggregated rows to ABAP]
  end
```

ABAP SQL is translated by the database interface into SAP HANA SQL. CDS views become SQL views and are
merged into the statement. The SAP HANA optimizer builds one plan for the whole statement, including
pruning unused joins and pushing filters down through views where semantics allow.

## 6. Business use cases

- Purchasing worklist with open quantities per item: one statement instead of item and schedule line
  loops.
- Store replenishment proposals summarizing sales per article and site.
- Retail article master checks across generic articles and variants.

## 7. Technical use cases

- Remediating custom code after an S/4HANA conversion (SAP's custom code checks flag patterns such as
  SELECT in loops).
- Making batch jobs fit into time windows.
- Preparing data for extraction without ABAP post-processing.

## 8. Step-by-step implementation

1. Measure the current runtime and split ABAP and database time (SAT or ABAP Profiler, SQL trace).
2. Identify the top statements by total time and number of executions.
3. Replace repeated single reads with set-based reads (join, subquery, FAE, or one read into a sorted or
   hashed table).
4. Move aggregation and filtering into SQL.
5. If the logic is reused, model a view entity.
6. Re-measure with the same data and parameters; keep the evidence.

## 9. Code examples

### 9.1 SELECT in LOOP (before)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Tables `EKKO`, `EKPO`; example custom report |
| Required released APIs | None |
| Clean Core | Level C (direct table reads) |
| Known limitations | Anti-pattern shown deliberately |
| Verification | Illustrative or pseudocode |

```abap
SELECT * FROM ekpo INTO TABLE @DATA(lt_ekpo)
  WHERE werks = @p_werks.

LOOP AT lt_ekpo INTO DATA(ls_ekpo).
  SELECT SINGLE lifnr, bsart FROM ekko
    WHERE ebeln = @ls_ekpo-ebeln
    INTO @DATA(ls_ekko).
  IF ls_ekko-bsart = 'NB'.
    lv_total = lv_total + ls_ekpo-netwr.
  ENDIF.
ENDLOOP.
```

### 9.2 Set-based ABAP SQL (after)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.50 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Tables `EKKO`, `EKPO` |
| Required released APIs | None |
| Clean Core | Level C; use released views for Level A (9.4) |
| Known limitations | Sums across currencies only if all documents share one currency; group by currency otherwise |
| Verification | Illustrative or pseudocode |

```abap
SELECT FROM ekpo AS item
  INNER JOIN ekko AS head ON head~ebeln = item~ebeln
  FIELDS head~waers,
         SUM( item~netwr ) AS total_net
  WHERE item~werks = @p_werks
    AND head~bsart = 'NB'
    AND item~loekz = @space
  GROUP BY head~waers
  INTO TABLE @DATA(lt_totals).
```

### 9.3 Common table expression for open quantities

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.51 or higher for CTEs (verify) |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Tables `EKPO`, `EKET` |
| Required released APIs | None |
| Clean Core | Level C |
| Known limitations | Ignores partial goods receipt reversals and under-delivery tolerances |
| Verification | Illustrative or pseudocode |

```abap
WITH
  +open_lines AS (
    SELECT FROM eket
      FIELDS ebeln, ebelp, SUM( menge - wemng ) AS open_qty
      WHERE eindt <= @p_date
      GROUP BY ebeln, ebelp
      HAVING SUM( menge - wemng ) > 0 )
  SELECT FROM +open_lines AS o
    INNER JOIN ekpo AS i ON i~ebeln = o~ebeln AND i~ebelp = o~ebelp
    FIELDS i~werks, i~matnr, SUM( o~open_qty ) AS open_qty
    WHERE i~loekz = @space
    GROUP BY i~werks, i~matnr
    INTO TABLE @DATA(lt_open).
```

### 9.4 The same logic in ABAP Cloud on a custom view entity

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, S/4HANA Cloud |
| Target release | 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom view `ZI_PurOrdItemWrapEx` (see the VDM module) |
| Required released APIs | Released purchase order views used by the wrapper |
| Clean Core | Level A |
| Known limitations | Element names depend on the released views |
| Verification | Requires target-system verification |

```abap
SELECT FROM zi_purorditemwrapex
  FIELDS plant, material,
         SUM( orderquantity ) AS ordered_qty,
         purchaseorderquantityunit
  WHERE plant = @lv_store
  GROUP BY plant, material, purchaseorderquantityunit
  INTO TABLE @DATA(lt_ordered).
```

### 9.5 When FOR ALL ENTRIES is right

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Table `MARA`; driver table from a file upload |
| Required released APIs | None |
| Clean Core | Level C |
| Known limitations | Driver data comes from outside the database, so a join is not possible |
| Verification | Illustrative or pseudocode |

```abap
TYPES: BEGIN OF ty_article,
         matnr TYPE mara-matnr,
         attyp TYPE mara-attyp,
         satnr TYPE mara-satnr,
         matkl TYPE mara-matkl,
       END OF ty_article.
DATA lt_mara TYPE SORTED TABLE OF ty_article WITH UNIQUE KEY matnr.

" lt_upload: articles from an uploaded file (not in the database)
SORT lt_upload BY matnr.
DELETE ADJACENT DUPLICATES FROM lt_upload COMPARING matnr.
IF lt_upload IS NOT INITIAL.
  SELECT matnr, attyp, satnr, matkl FROM mara
    FOR ALL ENTRIES IN @lt_upload
    WHERE matnr = @lt_upload-matnr
    INTO CORRESPONDING FIELDS OF TABLE @lt_mara.
ENDIF.
```

## 10. Explanation of the code

- **9.1** issues one database call per item and transfers all `EKPO` columns, then filters on header type
  in ABAP.
- **9.2** does join, filter and aggregation in one statement. Only one row per currency comes back.
- **9.3** uses a CTE to aggregate schedule lines first and join items afterwards; the result is open
  quantity per plant and material.
- **9.4** shows the ABAP Cloud form: the same idea on a custom view entity over released views.
- **9.5** shows correct FAE: deduplicated, never empty, driver from outside the database. The result goes
  into a sorted table, so later lookups use the key instead of a linear `READ TABLE`.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  L[Logic to implement] --> Q1{Set-based? filter/join/aggregate}
  Q1 -- yes --> Q2{Reused by several consumers?}
  Q2 -- yes --> CDS[CDS view entity]
  Q2 -- no --> SQL[ABAP SQL in code]
  Q1 -- no --> Q3{Expressible in SQLScript and needs DB?}
  Q3 -- yes --> AMDP[Table function / AMDP]
  Q3 -- no --> ABAP[ABAP with keyed internal tables]
```

## 12. Best practices

> **Recommended practice:** Measure before and after every pushdown change, with the same data volume.
> Record ABAP time, database time and number of statements.

- Select only needed columns. Avoid `SELECT *` on wide column store tables.
- Aggregate in the database when the result is much smaller than the input.
- Use sorted or hashed internal tables (or secondary keys) for lookups in ABAP.
- Prefer CDS views for logic that several programs need.
- In ABAP Cloud, use released views and your own view entities; AMDP is read-only there.

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| FAE with empty driver table | Reads the whole table |
| FAE without removing duplicates | Redundant packages |
| `SELECT SINGLE` in loops | Thousands of round trips |
| Aggregating in ABAP after reading all rows | High transfer and memory |
| Pushing everything into one huge SQL | Hard to maintain; optimizer may choose poor plans |
| Using AMDP for simple joins | Maintenance cost without benefit |

## 14. Anti-patterns

- **Database as file system:** reading full tables into memory to "be fast later".
- **Nested LOOPs over standard tables** with `WHERE` conditions instead of keyed access.
- **Pushdown by copy-paste of SAP logic** into SQL (for example pricing logic) that should use SAP APIs.

## 15. Performance considerations

- Pushdown can shift load from many application servers to one database. On busy systems, check database
  CPU and memory as well as response time.
- Very complex statements may exceed what the optimizer handles well; splitting into two simpler
  statements can be faster.
- Filters on calculated values (functions on columns) prevent index use and can prevent filter pushdown
  into views; SAP reported a case where a calculated field in a CDS join condition caused a full scan of
  about 64 million rows (SRC-HANA-001).
- See [SQL analysis](02-sql-performance-analysis.md) and [CDS performance](04-cds-performance.md).

## 16. Security considerations

- ABAP SQL on CDS views applies DCL; AMDP and native SQL do not.
- Pushing logic into AMDP can therefore bypass authorization unless the AMDP result is secured.
- Dynamic ABAP SQL must use whitelisting or escaping to avoid SQL injection.

## 17. Testing strategies

- Regression test results before and after a pushdown rewrite with identical input (row counts, sums).
- Use the ABAP SQL test double framework (`cl_osql_test_environment`) for unit tests of SQL logic and the
  CDS test double framework for views.
- Run performance tests with production-like volumes; small test data hides problems.

## 18. Debugging and troubleshooting

| Symptom | Tool |
| --- | --- |
| Many identical statements | SQL trace, statement summary |
| High ABAP time after SELECT | ABAP Profiler or SAT: internal table operations |
| High database time | SQL trace, explain plan, PlanViz |
| Production-only slowness | SQL Monitor (where available) |

## 19. Alternatives and trade-offs

| Technique | Strength | Weakness |
| --- | --- | --- |
| ABAP SQL | Simple, portable, DCL on CDS | Some constructs release-dependent |
| CDS view entity | Reuse, metadata, optimizer-friendly | Layering overhead if overused |
| Table function / AMDP | Full SQLScript | Restricted in ABAP Cloud, no DCL inside, harder to maintain |
| ABAP processing | Flexible, debuggable | Data transfer |

## 20. Real-world enterprise scenarios

**Replenishment batch for 1,500 stores.** A nightly job read all open purchase order items, then looped
with single reads for headers and schedule lines. Rewriting it with one join and aggregation per store
group reduced database calls from millions to thousands. The team kept the per-store processing in ABAP
because it called SAP APIs.

**SAP-reported example.** In SAP's performance overview, a report with `SELECT` in a loop and an inefficient
`READ TABLE` was fixed with `FOR ALL ENTRIES` and a secondary sorted key, from about 6 seconds to about 0.25
seconds (SRC-HANA-001). Lesson: the fix combined fewer round trips with better ABAP table access.

## 21. Hands-on exercises

1. Write 9.1 and 9.2 against a sandbox with realistic purchasing data and compare runtime with the SQL
   trace and ABAP Profiler.
2. Rewrite one of your own reports that uses `SELECT SINGLE` in a loop.
3. Implement 9.3 and validate open quantities against a reference report.

## 22. Exercises with reference solutions

**Exercise 1.** What happens with FAE when the driver table is empty? *Solution:* the WHERE condition on
the driver is ignored, so all rows matching the remaining conditions are read.

**Exercise 2.** A report reads 2 million rows to compute 50 totals. What do you change? *Solution:*
aggregate in SQL with `GROUP BY`; transfer 50 rows.

**Exercise 3.** When would you keep logic in ABAP? *Solution:* when it is not set-based, calls APIs per
object, or the data volume is small and keyed access is efficient.

## 23. Interview questions and answers

1. **What is code pushdown?** Executing data-intensive logic in the database to reduce data transfer and
   round trips.
2. **Name three pushdown techniques.** ABAP SQL with expressions and aggregates, CDS views, AMDP/table
   functions.
3. **When is AMDP justified?** When ABAP SQL and CDS cannot express the logic; SAP recommends ABAP SQL when
   it can do the job.
4. **Why is `SELECT *` worse on SAP HANA?** Column store reads each requested column separately; extra
   columns add cost and transfer.
5. **What are the FAE rules?** Non-empty driver, no duplicates, prefer joins when data is in the database.
6. **What does the SQL trace show you?** Statements, executions, records, durations, identical statements,
   and access to explain plan.
7. **Can pushdown make things slower?** Yes, with overly complex statements or when the database becomes
   the bottleneck.
8. **Does AMDP apply CDS access control?** No.
9. **How do you prove an improvement?** Before-and-after measurements with the same data, split into ABAP,
   network and database time.
10. **What changes in ABAP Cloud?** Released views only, AMDP read-only and client-safe; same principles.

## 24. Mastery checklist

- [ ] I can rewrite SELECT in LOOP patterns into set-based SQL.
- [ ] I can choose between ABAP SQL, CDS and AMDP.
- [ ] I use keyed internal tables for remaining ABAP logic.
- [ ] I always measure before and after.

## 25. Related topics

- [Table functions](../05-CDS/08-cds-table-functions.md)
- [AMDP](03-amdp.md)
- [SQL performance analysis](02-sql-performance-analysis.md)
- [CDS performance](04-cds-performance.md)

## 26. Official documentation and references

- SAP performance analysis overview (SRC-HANA-001).
- Tools for performance analysis (SRC-HANA-006).
- ABAP cheat sheet on AMDP (SRC-CDS-020).
- ABAP keyword documentation (SRC-CDS-001) for ABAP SQL features per release.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for principles and the SAP-reported examples; Medium for release availability of ABAP
  SQL features.
- Verified against: SRC-HANA-001, SRC-CDS-020, SRC-HANA-006.
- Not verified: minimum release of CTEs, window expressions and set operators in ABAP SQL; the code
  examples' behaviour on specific data. Runtime figures are SAP-reported, not measured here. No code was
  executed, syntax-checked or activated.
