---
id: SAP-ABAP-SQL-001
title: Modern ABAP SQL - expressions, joins, CTEs, window functions and performance
domain: ABAP
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-ABAP-SYNTAX-001
related_topics:
  - SAP-ABAP-SYNTAX-001
  - SAP-ABAP-UNIT-001
  - SAP-ABAP-CLEAN-001
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-SEC-CODING-001
  - SAP-MIG-REMEDIATION-001
  - SAP-REPL-CATALOGUE-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "7.40 SP08 for comma lists and @ host variables; 7.50+ for host expressions; 7.51+ CTE; 7.54+ window expressions"
clean_core_status: context_dependent
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 12
tags: [abap-sql, open-sql, cte, window-functions, joins, aggregates, case, host-expressions, cds, strict-mode, performance, hana]
aliases: [Open SQL, new Open SQL, ABAP SQL 7.5x]
sources: [SRC-ABAP-002, SRC-ABAP-009, SRC-ABAP-010, SRC-ABAP-011, SRC-CLOUD-003, SRC-CLOUD-004]
---

# Modern ABAP SQL - expressions, joins, CTEs, window functions and performance

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 12 hours |
| Market relevance | Very high - every S/4HANA developer writes ABAP SQL daily. |
| Future relevance | High - CDS views carry most modelling, but ABAP SQL remains the way ABAP code reads them. |
| Clean Core relevance | High: reading SAP tables directly is Level B-D; reading released CDS views is Level A (see [SAP-CLOUD-RELEASED-APIS-001](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)). |
| Products and releases | 7.40 SP08 onwards; features up to current BTP |
| Deployment models | All S/4HANA and BTP ABAP |

## 1. Executive summary

Open SQL was renamed **ABAP SQL** when SAP HANA became the only supported
primary database of AS ABAP (SRC-ABAP-010). Since 7.40 SP08 it has grown
from a thin database abstraction into a rich SQL dialect: SQL expressions,
`CASE`, string and date functions, aggregates with `HAVING`, all join types,
`UNION`/`INTERSECT`/`EXCEPT`, **common table expressions** (`WITH`, 7.51),
**window expressions** (`OVER`, 7.54), **host expressions** `@( ... )` (7.50)
and internal tables as data sources (`FROM @itab`, 7.52).

The practical rule on HANA: **push computation down** (filter, aggregate,
join in the database) and transfer only what you need. In ABAP Cloud, read
**released CDS views** instead of SAP tables; ABAP SQL syntax is the same,
the data source changes.

## 2. Learning objectives

- Write ABAP SQL in modern syntax (comma lists, `@` escape, `FIELDS`,
  inline targets).
- Use joins, aggregates, `CASE`, `COALESCE` and SQL functions.
- Use CTEs and window expressions for analytical reads.
- Use host expressions and internal tables as data sources.
- Read CDS views (with parameters and associations) from ABAP SQL.
- Explain strict mode and why new syntax triggers it.
- Apply HANA-oriented performance rules.

## 3. Prerequisites

- [SAP-ABAP-SYNTAX-001](01-modern-abap-syntax.md).
- Basic SQL knowledge.

## 4. Conceptual explanation

### 4.1 Modern syntax basics

| Legacy | Modern |
| --- | --- |
| `SELECT a b c FROM t INTO TABLE lt WHERE x = lv_x.` | `SELECT a, b, c FROM t WHERE x = @x INTO TABLE @DATA(rows).` |
| `SELECT SINGLE * FROM t INTO ls WHERE ...` | `SELECT SINGLE FROM t FIELDS a, b WHERE ... INTO @DATA(row).` |
| `INTO CORRESPONDING FIELDS OF TABLE lt` | Same, but prefer explicit field lists with aliases (`AS`) |
| `FOR ALL ENTRIES IN lt` | Often replaceable by a join, a subquery or `FROM @itab` |
| `UP TO 1 ROWS` + `ENDSELECT` | `SELECT SINGLE` or `UP TO 1 ROWS` with `INTO TABLE` |

Key rules of the new syntax: comma-separated lists, host variables escaped
with `@`, `INTO` at the end (after `WHERE`, `GROUP BY`, `ORDER BY`).

### 4.2 Strict mode

ABAP SQL has several **strict modes** tied to releases. When a statement uses
a feature introduced in release X, the syntax check applies the strict rules
of release X to that statement, for example mandatory `@` escapes and comma
lists, `INTO` at the end, and lossless conversion checks for literals
(SRC-ABAP-010 lists the strict mode for each release). Consequence: adding
one new function to an old-style statement can turn previously accepted parts
of the statement into syntax errors - rewrite the whole statement in modern
syntax.

### 4.3 Expressions and functions

- Arithmetic, `CAST`, string functions (`CONCAT`, `SUBSTRING`, `UPPER`,
  `LPAD`, `REPLACE`), `COALESCE`, `CASE` (simple and searched), date and
  timestamp functions (`DATS_DAYS_BETWEEN`, `TSTMP_CURRENT_UTCTIMESTAMP` and
  others; availability by release in SRC-ABAP-010).
- Aggregates: `COUNT`, `SUM`, `MIN`, `MAX`, `AVG`, `STRING_AGG`; with
  `GROUP BY`, `HAVING`, `GROUPING SETS`.
- Set operators: `UNION [ALL|DISTINCT]`, `INTERSECT`, `EXCEPT`.

### 4.4 Common table expressions (CTE)

`WITH +name AS ( SELECT ... ) SELECT ... FROM +name` defines named
subqueries used in the main query. Names start with `+`. Useful to split
complex reads into readable steps executed in one database round trip.

### 4.5 Window expressions

`aggregate_or_window_function( ... ) OVER( PARTITION BY ... ORDER BY ...
[ROWS BETWEEN ...] )` computes values over a window of rows without
collapsing them (unlike `GROUP BY`). Window functions include ranking
functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`), `LEAD`/`LAG` (7.54), and
`FIRST_VALUE`, `LAST_VALUE`, `NTILE` plus optional frame specification (7.55)
per SRC-ABAP-010. Without a frame, the default frame with `ORDER BY` is
`BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` (SRC-ABAP-002).

### 4.6 Host expressions and internal tables as data source

- `WHERE posting_date >= @( cl_abap_context_info=>get_system_date( ) - 30 )`
  evaluates an ABAP expression once before the statement.
- `SELECT ... FROM @itab AS it` uses an internal table as data source and can
  be joined with database tables. Since 7.57 the ABAP SQL in-memory engine
  can process some such statements in ABAP instead of sending the table to
  the database (SRC-ABAP-010 mentions in-memory engine support for `ORDER BY`
  in 7.57).

### 4.7 Selecting from CDS views

- CDS views are selected like tables: `SELECT FROM i_purchaseorderitemapi01
  FIELDS ...`.
- Parameters: `FROM zi_view( p_date = @date )`.
- Associations: path expressions `\_Supplier-SupplierName` in the field list
  when the association is exposed.
- **CDS access control** is applied implicitly when a CDS role exists;
  `WITH PRIVILEGED ACCESS` bypasses it and must be justified.

### 4.8 Clean Core view of ABAP SQL

| Data source | Clean Core (ABAP Cloud) |
| --- | --- |
| Own Z tables and Z CDS views | Allowed |
| Released SAP CDS views (C1) | Allowed (Level A) |
| SAP tables (EKKO, MARA ...) | Not allowed in ABAP for Cloud Development; Level B-D in classic code depending on classification |
| Non-released SAP CDS views | Not allowed in ABAP Cloud |

## 5. Internal working and architecture

- The ABAP SQL interface converts statements into native SQL for SAP HANA,
  handles client handling (automatic `MANDT`/client filter), table buffering,
  and CDS access control.
- Table buffering is bypassed by many modern features (joins, aggregates,
  certain expressions); on HANA, buffering is still useful for small, rarely
  changed customising tables.
- `FOR ALL ENTRIES` is translated into chunked `IN` or `OR` lists by the
  database interface; empty driver tables select everything.
- CTEs and window expressions are executed fully in HANA.

## 6. Business use cases

- Open purchase order value per supplier in the last 90 days, with ranking of
  top suppliers - one statement with aggregation and `RANK`.
- Detect the latest price change per material with `LAG`.
- Stock overview combining a released stock view with own Z tables.

## 7. Technical use cases

- Replace nested `SELECT` loops (`SELECT` inside `LOOP`) with joins.
- Replace `FOR ALL ENTRIES` with `FROM @itab` joins where release allows.
- Pagination with `UP TO n ROWS OFFSET m` for APIs.

## 8. Step-by-step implementation

1. Write the read in plain SQL terms first: sources, joins, filters, result.
2. Check data source release state (released CDS view available?).
3. Write the ABAP SQL with explicit field list and aliases.
4. Test with SQL console in ADT (*Run SQL Console* on a data preview) where
   available.
5. Analyse performance with SQL trace (ST05) or ABAP profiler; check for
   full scans and large result sets.

## 9. Code examples

### Example 1: legacy vs modern - open PO items per supplier

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | Legacy part: any; modern part: 2022+ (ABAP Cloud) |
| ABAP language version | Legacy: Standard ABAP; modern: ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | None custom |
| Required released APIs | `I_PURCHASEORDERITEMAPI01`, `I_PURCHASEORDERAPI01` (released, successors of EKPO/EKKO per SRC-CLOUD-004) |
| Clean Core | Legacy part: direct table access (not ABAP Cloud). Modern part: Level A |
| Known limitations | CDS field names (`PurchaseOrder`, `Supplier`, `NetPriceAmount`, `OrderQuantity`, `PurchasingDocumentDeletionCode`, `DocumentCurrency`) are assumed and require verification in your system's view definition. |
| Verification | Requires target-system verification |

```abap
" ---------- Legacy: two SELECTs and FOR ALL ENTRIES ----------
SELECT ebeln lifnr FROM ekko INTO TABLE lt_ekko WHERE bsart = 'NB'.
IF lt_ekko IS NOT INITIAL.
  SELECT ebeln ebelp netpr menge FROM ekpo INTO TABLE lt_ekpo
    FOR ALL ENTRIES IN lt_ekko
    WHERE ebeln = lt_ekko-ebeln AND loekz = space.
ENDIF.
" ... then LOOP and READ TABLE to sum per supplier in ABAP

" ---------- Modern: one statement, aggregation in the database ----------
SELECT FROM i_purchaseorderitemapi01 AS item
         INNER JOIN i_purchaseorderapi01 AS po
           ON po~purchaseorder = item~purchaseorder
       FIELDS po~supplier,
              item~documentcurrency,
              SUM( item~netpriceamount * item~orderquantity ) AS open_value,
              COUNT( * )                                      AS item_count
       WHERE item~purchasingdocumentdeletioncode = @space
       GROUP BY po~supplier, item~documentcurrency
       HAVING SUM( item~netpriceamount * item~orderquantity ) > 1000
       ORDER BY open_value DESCENDING
       INTO TABLE @DATA(open_by_supplier).
```

> **Unverified:** Multiplying an amount by a quantity in SQL may require a
> `CAST` to a decimal type depending on the field types; the syntax check
> will tell you. Netting by price unit is ignored for simplicity.

### Example 2: CTE with window function (top 3 items per supplier)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment (with own tables) |
| Target release | 7.54+ (window functions), 7.51+ (CTE) |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All S/4HANA and BTP |
| Required objects | Example custom table `ZPUR_ORDER_ITEM` (fields `order_id`, `item_no`, `supplier`, `amount`, `currency`) |
| Required released APIs | None |
| Clean Core | Level A (own table) |
| Known limitations | `ROW_NUMBER` availability and exact syntax per release must be checked in SRC-ABAP-011. |
| Verification | Documentation-verified but unexecuted |

```abap
WITH
  +ranked AS (
    SELECT supplier, order_id, item_no, amount, currency,
           ROW_NUMBER( ) OVER( PARTITION BY supplier
                               ORDER BY amount DESCENDING ) AS rn
      FROM zpur_order_item )
SELECT supplier, order_id, item_no, amount, currency, rn
  FROM +ranked
  WHERE rn <= 3
  ORDER BY supplier, rn
  INTO TABLE @DATA(top_items).
```

### Example 3: running total and previous value

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP 7.54+ |
| Target release | 7.54+ |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Example custom table `ZPUR_PRICE_HIST` (fields `material`, `valid_from`, `price`) |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | `LAG` signature should be checked in SRC-ABAP-011 for your release. |
| Verification | Documentation-verified but unexecuted |

```abap
SELECT FROM zpur_price_hist
  FIELDS material, valid_from, price,
         LAG( price ) OVER( PARTITION BY material ORDER BY valid_from ) AS previous_price,
         AVG( price AS DEC( 15,2 ) ) OVER( PARTITION BY material ORDER BY valid_from
                                           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW ) AS avg_last_3
  ORDER BY material, valid_from
  INTO TABLE @DATA(price_history).
```

### Example 4: CASE, COALESCE, host expression and internal table as data source

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA 2022+, BTP |
| Target release | 7.52+ (`FROM @itab`), 7.50+ (host expressions) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom table `ZPUR_ORDER_ITEM`; local type `ty_supplier_filter` |
| Required released APIs | `CL_ABAP_CONTEXT_INFO` (released per SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | Field `created_on` is a placeholder; joining a large internal table can transfer it to the database. |
| Verification | Documentation-verified but unexecuted |

```abap
TYPES: BEGIN OF ty_supplier_filter,
         supplier TYPE c LENGTH 10,
       END OF ty_supplier_filter.
DATA suppliers TYPE SORTED TABLE OF ty_supplier_filter WITH UNIQUE KEY supplier.
suppliers = VALUE #( ( supplier = '0000100001' ) ( supplier = '0000100002' ) ).

SELECT FROM zpur_order_item AS item
         INNER JOIN @suppliers AS sel ON sel~supplier = item~supplier
       FIELDS item~order_id,
              item~supplier,
              CASE WHEN item~amount >= 10000 THEN 'HIGH'
                   WHEN item~amount >= 1000  THEN 'MEDIUM'
                   ELSE 'LOW' END                    AS value_band,
              COALESCE( item~currency, 'EUR' )       AS currency
       WHERE item~created_on >= @( cl_abap_context_info=>get_system_date( ) - 90 )
       INTO TABLE @DATA(recent_items)
       UP TO 500 ROWS.
```

### Example 5: CDS view with parameter and association path

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP |
| Target release | 7.50+ |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Example custom CDS view `ZI_PUR_OPEN_ITEM` with parameter `P_KeyDate` and exposed association `_Supplier` (to a supplier view with element `SupplierName`) |
| Required released APIs | Depends on how the custom view is built (for example on `I_PURCHASEORDERITEMAPI01` and `I_SUPPLIER`) |
| Clean Core | Level A if the custom view uses only released sources |
| Known limitations | Placeholder objects; names illustrate syntax only. |
| Verification | Illustrative or pseudocode |

```abap
SELECT FROM zi_pur_open_item( p_keydate = @( cl_abap_context_info=>get_system_date( ) ) )
  FIELDS PurchaseOrder,
         PurchaseOrderItem,
         \_Supplier-SupplierName AS supplier_name
  WHERE Plant = @plant
  INTO TABLE @DATA(open_items).
```

## 10. Explanation of the code

- Example 1 moves the join, filter and aggregation into HANA; the legacy
  version transfers all items and aggregates in ABAP.
- Example 2: the CTE `+ranked` computes a row number per supplier; the main
  query filters to the top three. `GROUP BY` could not keep individual rows.
- Example 3: `LAG` returns the previous row's value in the partition; the
  framed `AVG` gives a moving average over three rows.
- Example 4: `CASE` classifies in the database; the host expression computes
  the date in ABAP once; the internal table acts as a filter.
- Example 5: CDS parameters and association paths keep the ABAP side simple
  and put the model in CDS.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  A[ABAP SQL statement] --> B[ABAP SQL interface<br/>client handling, buffering, CDS access control]
  B --> C[Native SQL for SAP HANA]
  C --> D[(HANA: joins, CTEs, windows, aggregates)]
  D --> E[Result set - only requested columns/rows]
  E --> F[ABAP internal table]
```

## 12. Best practices

- Select only needed columns; never `SELECT *` in productive code reading
  wide tables or views.
- Filter and aggregate in the database; avoid `SELECT` in loops.
- Use released CDS views for SAP data in new code; build own CDS views for
  reusable models.
- Use `UP TO n ROWS` and `OFFSET` for paging; always with `ORDER BY` for
  deterministic results.
- Check `IS INITIAL` of the driver table before `FOR ALL ENTRIES`.
- Prefer explicit aliases (`AS`) for result fields used in ABAP structures.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| `FOR ALL ENTRIES` with empty driver table | Reads the whole table | Check `IS NOT INITIAL` first |
| Mixing old and new syntax | Strict mode errors | Rewrite the statement completely |
| `SELECT SINGLE` without full key | Arbitrary row returned | Use full key or `ORDER BY` with `UP TO 1 ROWS` |
| `INTO CORRESPONDING FIELDS` with renamed fields | Silent empty fields | Use aliases |
| Reading SAP tables in ABAP Cloud | Syntax error | Released CDS view or wrapper |
| Pagination without `ORDER BY` | Duplicates or missing rows between pages | Add stable ordering |

## 14. Anti-patterns

- "SELECT everything, filter in LOOP".
- Re-implementing joins with nested loops over internal tables.
- `WITH PRIVILEGED ACCESS` used to "fix" missing authorisations.

## 15. Performance considerations

- On HANA, column store favours reading few columns; field lists matter more
  than on row databases.
- Push down: joins, aggregates, `CASE`, CTEs, window functions run in HANA
  (SRC-ABAP-009).
- Index use: HANA has fewer secondary indexes than traditional databases;
  selective `WHERE` on key or indexed fields still matters for large tables.
- Avoid repeated identical reads; buffer results in ABAP or use table
  buffering for small customising tables.
- Large result sets: use `PACKAGE SIZE` with `SELECT ... ENDSELECT` or cursors
  to limit memory.
- Analyse with ST05 SQL trace, ADT ABAP profiler and SQL Monitor (SQLM) in
  on-premise systems.

## 16. Security considerations

- Use host variables, never string concatenation of user input in dynamic
  `WHERE` clauses; if dynamic SQL is needed, validate with
  `CL_ABAP_DYN_PRG` (released per SRC-CLOUD-004).
- Respect CDS access control; document every `WITH PRIVILEGED ACCESS`.
- Client handling: `USING CLIENT` is not allowed in ABAP for Cloud
  Development (SRC-CLOUD-003 via [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)).

## 17. Testing strategies

- Use the ABAP SQL test double framework (`CL_OSQL_TEST_ENVIRONMENT`) for
  tables and `CL_CDS_TEST_ENVIRONMENT` for CDS views; see
  [SAP-ABAP-UNIT-001](04-abap-unit-and-test-doubles.md).
- Test boundary data: no rows, many rows, `NULL` values from outer joins.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Syntax error after adding one function | Strict mode; rewrite statement in new syntax |
| Unexpected empty result | Client, CDS access control, `INNER` vs `LEFT OUTER` join |
| Slow statement | ST05 trace, explain plan, missing `WHERE` restriction |
| Different results than SE16 | Access control or CDS view logic; check the view definition |

## 19. Alternatives and trade-offs

| Need | ABAP SQL | Alternative |
| --- | --- | --- |
| Reusable data model | Possible with CTEs | CDS view (preferred) |
| Very complex procedural logic in DB | Limited | AMDP (SQLScript) - use sparingly; released objects for AMDP need contract C4 |
| Analytical queries for users | Possible | CDS analytical queries / embedded analytics |

## 20. Real-world enterprise scenarios

> **Expert judgment:** In conversion projects, the most valuable SQL
> refactoring is usually not new syntax but removing `SELECT` in loops and
> unnecessary `FOR ALL ENTRIES`. Use SQL Monitor data from production to pick
> the statements that matter.

## 21. Hands-on exercises

1. Rewrite a legacy two-step `FOR ALL ENTRIES` read into one join.
2. Write a CTE that computes total value per supplier and then lists only
   suppliers above the average.
3. Use `LAG` to compute the price difference between consecutive price
   records.
4. Implement paging over a custom table with `ORDER BY`, `UP TO` and
   `OFFSET`.

## 22. Exercises with reference solutions

**Exercise 2:**

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.51+ (CTE) |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Example custom table `ZPUR_ORDER_ITEM` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | `CROSS JOIN` availability depends on release; an alternative is a scalar subquery. |
| Verification | Documentation-verified but unexecuted |

```abap
WITH
  +totals AS ( SELECT supplier, SUM( amount ) AS total
                 FROM zpur_order_item GROUP BY supplier ),
  +avg_total AS ( SELECT AVG( total AS DEC( 23,2 ) ) AS avg_total FROM +totals )
SELECT t~supplier, t~total
  FROM +totals AS t CROSS JOIN +avg_total AS a
  WHERE t~total > a~avg_total
  INTO TABLE @DATA(above_average).
```

**Exercise 4:** `SELECT ... ORDER BY order_id, item_no INTO TABLE @DATA(page)
UP TO @page_size ROWS OFFSET @offset.`

## 23. Interview questions and answers

1. **Why was Open SQL renamed ABAP SQL?** HANA became the only supported
   primary database, and the language gained HANA-oriented features
   (SRC-ABAP-010).
2. **What is strict mode?** Release-specific stricter syntax rules applied
   when a statement uses newer features.
3. **CTE vs subquery?** A CTE names a subquery for reuse and readability
   within one statement.
4. **Window function vs GROUP BY?** Window functions keep rows and add
   computed columns; `GROUP BY` collapses rows.
5. **What is a host expression?** `@( abap_expression )` evaluated before the
   statement and passed as a value.
6. **Risks of FOR ALL ENTRIES?** Empty driver table reads all rows;
   duplicates are removed; performance with large driver tables.
7. **How do you read SAP purchase orders in ABAP Cloud?** Through released
   CDS views such as `I_PurchaseOrderAPI01` and `I_PurchaseOrderItemAPI01`
   or the RAP BO `I_PurchaseOrderTP_2`.
8. **What does `WITH PRIVILEGED ACCESS` do?** Bypasses CDS access control.
9. **How do you test code containing SELECTs?** ABAP SQL / CDS test double
   frameworks.
10. **Which release introduced window expressions?** 7.54 (Standard ABAP).

## 24. Mastery checklist

- [ ] I write all new statements in modern syntax.
- [ ] I can write CTEs and window functions.
- [ ] I can replace FOR ALL ENTRIES patterns where sensible.
- [ ] I read SAP data via released CDS views in ABAP Cloud code.
- [ ] I can analyse a slow statement with a trace.

## 25. Related topics

- [SAP-ABAP-SYNTAX-001](01-modern-abap-syntax.md)
- [SAP-ABAP-UNIT-001](04-abap-unit-and-test-doubles.md)
- [SAP-ABAP-CLEAN-001](05-clean-abap.md)
- [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)
- [SAP-CLOUD-RELEASED-APIS-001](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)

## 26. Official documentation and references

- SRC-ABAP-002 ABAP SQL cheat sheet
- SRC-ABAP-009 Performance notes
- SRC-ABAP-010 Release news (feature by release, strict modes)
- SRC-ABAP-011 ABAP Keyword Documentation
- SRC-CLOUD-004 Cloudification Repository (successor views)

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for syntax features and release mapping; medium for CDS field names in Example 1.
- Verified against: SRC-ABAP-002, SRC-ABAP-010, SRC-CLOUD-004
- Not verified: CDS element names of released purchasing views; exact signatures of `ROW_NUMBER` and `LAG` per release; code not executed.
