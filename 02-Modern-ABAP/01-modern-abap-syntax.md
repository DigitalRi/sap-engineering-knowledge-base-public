---
id: SAP-ABAP-SYNTAX-001
title: Modern ABAP syntax - expressions, inline declarations and internal table operations
domain: ABAP
type: module
difficulty: foundation
priority: P0
prerequisites: []
related_topics:
  - SAP-ABAP-SQL-001
  - SAP-ABAP-OO-001
  - SAP-ABAP-UNIT-001
  - SAP-ABAP-CLEAN-001
  - SAP-CLOUD-MODEL-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "SAP NetWeaver 7.40 (individual features later; see release table)"
clean_core_status: not_applicable
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 12
tags: [inline-declaration, constructor-expressions, value, new, conv, corresponding, reduce, filter, cond, switch, string-templates, table-expressions, for, let, final, abap-cloud]
aliases: [ABAP 7.40 syntax, ABAP 7.5x syntax, new ABAP syntax, expression-oriented ABAP]
sources: [SRC-ABAP-001, SRC-ABAP-009, SRC-ABAP-010, SRC-ABAP-011, SRC-CLOUD-003, SRC-CLOUD-017]
---

# Modern ABAP syntax - expressions, inline declarations and internal table operations

| Attribute | Value |
| --- | --- |
| Difficulty | Foundation |
| Estimated effort | 12 hours including exercises |
| Market relevance | Very high - expected in every S/4HANA interview and code review. |
| Future relevance | High - ABAP Cloud, RAP and generated code all use this style. |
| Clean Core relevance | Neutral: syntax does not change the Clean Core level, but ABAP for Cloud Development forbids several obsolete statements. |
| Products and releases | SAP NetWeaver 7.40 onwards; S/4HANA all releases; BTP ABAP environment |
| Deployment models | All |

## 1. Executive summary

Since SAP NetWeaver 7.40, ABAP has become an **expression-oriented**
language. Developers can declare variables where they are first used,
build values with **constructor operators** (`VALUE`, `NEW`, `CONV`,
`CORRESPONDING`, `REDUCE`, `FILTER`, `COND`, `SWITCH` and others), read
internal tables with **table expressions** (`itab[ key = value ]`), loop
inside expressions with **FOR**, and compose text with **string templates**.
The result is shorter code with fewer helper variables and fewer chances for
stale values.

This style is not optional in modern work: ABAP Cloud, RAP and SAP's own
examples use it, and ABAP for Cloud Development rejects a set of obsolete
statements (for example `MOVE ... TO`, `DESCRIBE TABLE ... LINES` in favour of
`lines( )`, `WRITE` lists). This module teaches each construct with a
legacy-versus-modern comparison and states the release where it became
available, verified against SAP's ABAP release news (SRC-ABAP-010).

## 2. Learning objectives

- Use inline declarations with `DATA( )` and `FINAL( )`.
- Build structures and tables with `VALUE`, objects and references with
  `NEW`, and converted values with `CONV`.
- Map structures and tables with `CORRESPONDING` including `MAPPING`,
  `EXCEPT`, `BASE` and lookup tables.
- Aggregate with `REDUCE` and filter with `FILTER`.
- Choose between `COND`, `SWITCH` and `IF`/`CASE`.
- Read tables with table expressions and handle missing lines.
- Write string templates with formatting options.
- Know which constructs are available in which release and which obsolete
  statements ABAP for Cloud Development rejects.

## 3. Prerequisites

- Basic ABAP: data types, internal tables, `LOOP`, `READ TABLE`, methods.
- A system on 7.40 SP08 or later for most examples; 7.57+ for `FINAL`.

## 4. Conceptual explanation

### 4.1 Release map (Standard ABAP / on-premise)

Verified against SRC-ABAP-010 (SAP's ABAP release news cheat sheet). ABAP
for Cloud Development in BTP and public cloud always has the newest features.

| Feature | First release (SAP_BASIS) |
| --- | --- |
| Inline declarations `DATA( )`, table expressions, constructor operators | 7.40 |
| `LET` expressions, meshes, `MOVE-CORRESPONDING` for internal tables | 7.40 SP05 |
| `FILTER`, iteration expressions (`FOR`), start value `BASE`, default for table expressions, inline declaration in `SELECT` target | 7.40 SP08 |
| Host expressions in ABAP SQL, test seams, `IS INSTANCE OF`, `CASE TYPE OF` | 7.50 |
| Enumerated types, common table expressions in ABAP SQL | 7.51 |
| Key specification for `FILTER`, internal tables as SQL data sources | 7.52 |
| Window expressions in ABAP SQL, type `utclong` | 7.54 |
| Calculation assignments in `REDUCE` | 7.55 |
| New additions for `CORRESPONDING` and `MOVE-CORRESPONDING`, alias names for secondary keys | 7.56 |
| Declaration operator `FINAL` (immutable inline variable) | 7.57 |
| `RETURN` with a value, `CORRESPONDING ... DEFAULT` | 7.58 |
| `IS [NOT] INITIAL` in `FILTER` WHERE, harmonised table expressions and `READ TABLE` | 8.16 |

S/4HANA mapping commonly used: 2021 = 7.56, 2022 = 7.57, 2023 = 7.58.

> **Unverified:** The mapping of S/4HANA 2025 to SAP_BASIS 8.16 is widely
> reported but was not confirmed against an SAP product availability matrix in
> this session.

### 4.2 Inline declarations

```abap
DATA(count) = lines( items ).          " type derived from right side
LOOP AT items INTO DATA(item).         " work area declared in place
LOOP AT items ASSIGNING FIELD-SYMBOL(<item>).
FINAL(max_items) = 100.                " cannot be changed later (7.57+)
```

The declared type is derived from the right-hand side or the statement.
Declarations are valid from the point of declaration to the end of the
method, not only inside the loop.

> **Recommended practice:** Use `FINAL( )` for values that should not change
> after initialisation, where the release allows it. It documents intent and
> lets the compiler catch accidental reassignment.

### 4.3 Constructor operators

| Operator | Builds | Typical use |
| --- | --- | --- |
| `VALUE` | Structures, internal tables, initial values | Test data, parameter tables, range tables |
| `NEW` | Data references and object instances | `NEW zcl_x( )` instead of `CREATE OBJECT` |
| `CONV` | Converted value of another type | Passing a value to a parameter with a different type |
| `CORRESPONDING` | Structure or table mapped by component names | Mapping between layers (DB/CDS -> API structure) |
| `REDUCE` | One value computed by iterating | Sums, concatenations, counts |
| `FILTER` | Subset of a table by key condition | Fast key-based filtering (sorted/hashed key needed) |
| `COND` | Value chosen by conditions | Replaces small `IF` blocks producing one value |
| `SWITCH` | Value chosen by one operand's value | Replaces small `CASE` blocks producing one value |
| `EXACT` | Lossless assignment (raises exception on loss) | Safe conversions |
| `REF` | Data reference | Replaces `GET REFERENCE OF` |
| `CAST` | Down cast of references | Type-safe casts in expressions |

`#` means "derive the type from the operand position". Use an explicit type
when the position has no type (for example, an inline declaration).

### 4.4 Table expressions

```abap
DATA(item) = items[ item_id = '0010' ].       " raises CX_SY_ITAB_LINE_NOT_FOUND if missing
DATA(first) = items[ 1 ].                      " index access
DATA(price) = VALUE #( items[ item_id = '0099' ]-price OPTIONAL ).   " initial if missing
DATA(price2) = VALUE #( items[ item_id = '0099' ]-price DEFAULT -1 ).
IF line_exists( items[ item_id = '0010' ] ). ... ENDIF.
```

> **Technical restriction:** A table expression on a missing line raises
> `CX_SY_ITAB_LINE_NOT_FOUND`, unlike `READ TABLE`, which only sets `sy-subrc`.
> Always use `OPTIONAL`, `DEFAULT`, `line_exists( )` or a `TRY` block when the
> line may be missing.

### 4.5 Iteration expressions: FOR and LET

`FOR` can be used inside `VALUE`, `NEW` and `REDUCE`. `LET` defines local
helper variables inside an expression.

```abap
DATA(ids) = VALUE string_table( FOR i IN items WHERE ( price > 100 ) ( i-item_id ) ).
DATA(squares) = VALUE int4_table( FOR n = 1 UNTIL n > 5 ( n * n ) ).
```

### 4.6 String templates

```abap
DATA(msg) = |Order { order_id ALPHA = OUT } has { lines( items ) } items, | &&
            |total { total NUMBER = USER } { currency }|.
DATA(iso) = |{ cl_abap_context_info=>get_system_date( ) DATE = ISO }|.
```

Formatting options include `ALPHA`, `DATE`, `TIME`, `TIMESTAMP`, `NUMBER`,
`WIDTH`, `ALIGN`, `PAD`, `CASE`, `DECIMALS`, `SIGN`, `CURRENCY`. Control
characters `\n` and `\t` are allowed inside templates.

### 4.7 Meshes (brief)

Meshes (7.40 SP05) combine several internal tables with associations between
them and allow navigation with mesh paths. They are rarely used in business
code; RAP and CDS associations cover most needs.

> **Unverified:** Whether meshes are permitted in ABAP for Cloud Development
> was not checked; consult the ABAP Keyword Documentation for ABAP Cloud
> (SRC-ABAP-011) before using them there.

### 4.8 What ABAP for Cloud Development rejects

The language version removes obsolete or unsafe statements. Examples
demonstrated in SAP's ABAP Cloud cheat sheet (SRC-CLOUD-003):

| Rejected or flagged | Modern replacement |
| --- | --- |
| `MOVE a TO b` | `b = a` |
| `DESCRIBE TABLE itab LINES n` | `n = lines( itab )` |
| `GET REFERENCE OF dobj INTO ref` | `ref = REF #( dobj )` |
| `WRITE`, `BREAK-POINT`, reports, dynpros | Console via `if_oo_adt_classrun`, ADT debugger, Fiori/RAP UIs |
| `sy-datum`, `sy-uzeit` | `cl_abap_context_info=>get_system_date( )` and `get_system_time( )` |
| `CL_SALV_TABLE`, `CL_GUI_*` | Fiori elements over RAP services |

Rejection is enforced by the compiler, not only by ATC.

## 5. Internal working and architecture

- Constructor expressions are compiled into the same kernel operations as the
  equivalent statements; they are not interpreted at runtime.
- `VALUE #( BASE itab ... )` copies the base table first; for large tables
  prefer `INSERT ... INTO TABLE` or `APPEND` inside a loop to avoid repeated
  copying.
- `FILTER` uses a sorted or hashed key (primary or secondary) and therefore
  avoids full scans; a standard table without a suitable key cannot be
  filtered with `FILTER`.
- `REDUCE` evaluates `INIT` once and then the `NEXT` assignments for each
  iteration.

## 6. Business use cases

- Building a list of purchase order items that exceed an approval threshold,
  with readable code that reviewers understand quickly.
- Mapping CDS view results to an API response structure with one
  `CORRESPONDING` instead of 30 manual assignments.

## 7. Technical use cases

- Preparing test data for ABAP Unit with `VALUE`.
- Building range tables for `SELECT ... WHERE field IN @range`.
- Building messages and log texts with string templates.

## 8. Step-by-step implementation

1. In ADT, create a class `ZCL_SYNTAX_LAB` implementing `if_oo_adt_classrun`.
2. Paste the examples from section 9 into `main` and run with F9.
3. Change data to trigger missing-line cases and observe exceptions.
4. Run ABAP Cleaner on a legacy-style copy and compare.

## 9. Code examples

Each example has its own metadata table. Example 1 metadata:

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.40 SP08 or later (exceptions noted inline) |
| ABAP language version | Standard ABAP and ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Local types only |
| Required released APIs | `IF_OO_ADT_CLASSRUN`, `CL_ABAP_CONTEXT_INFO` for the cloud-ready runner (released per SRC-CLOUD-004) |
| Clean Core | Level A (no SAP objects other than released ones) |
| Known limitations | `FINAL` requires 7.57+; calculation assignments in `REDUCE` require 7.55+. |
| Verification | Documentation-verified but unexecuted |

### Example 1: legacy vs modern - building and filtering a table

```abap
TYPES: BEGIN OF ty_item,
         item_id TYPE c LENGTH 4,
         product TYPE c LENGTH 10,
         price   TYPE p LENGTH 10 DECIMALS 2,
         status  TYPE c LENGTH 1,
       END OF ty_item,
       ty_items TYPE SORTED TABLE OF ty_item WITH UNIQUE KEY item_id
                WITH NON-UNIQUE SORTED KEY by_status COMPONENTS status.

" ---------- Legacy style ----------
DATA: lt_items TYPE ty_items,
      ls_item  TYPE ty_item,
      lt_open  TYPE ty_items,
      lv_total TYPE p LENGTH 12 DECIMALS 2.

ls_item-item_id = '0010'. ls_item-product = 'SHIRT'. ls_item-price = '19.99'. ls_item-status = 'O'.
INSERT ls_item INTO TABLE lt_items.
ls_item-item_id = '0020'. ls_item-product = 'JEANS'. ls_item-price = '49.90'. ls_item-status = 'C'.
INSERT ls_item INTO TABLE lt_items.

LOOP AT lt_items INTO ls_item WHERE status = 'O'.
  INSERT ls_item INTO TABLE lt_open.
  lv_total = lv_total + ls_item-price.
ENDLOOP.

" ---------- Modern style ----------
DATA(items) = VALUE ty_items(
  ( item_id = '0010' product = 'SHIRT' price = '19.99' status = 'O' )
  ( item_id = '0020' product = 'JEANS' price = '49.90' status = 'C' ) ).

DATA(open_items) = FILTER #( items USING KEY by_status WHERE status = 'O' ).

DATA(total) = REDUCE decfloat34( INIT sum = CONV decfloat34( 0 )
                                 FOR i IN open_items
                                 NEXT sum += i-price ).   " += requires 7.55+
```

### Example 2: CORRESPONDING with mapping and exclusion

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.40 SP05+ |
| ABAP language version | Standard ABAP and ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Local types only |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Fragment; assumes surrounding method context. |
| Verification | Documentation-verified but unexecuted |

```abap
TYPES: BEGIN OF ty_db_row,
         purchaseorder     TYPE c LENGTH 10,
         purchaseorderitem TYPE n LENGTH 5,
         material          TYPE c LENGTH 40,
         internal_note     TYPE string,
       END OF ty_db_row,
       BEGIN OF ty_api_row,
         order_id TYPE c LENGTH 10,
         item_no  TYPE n LENGTH 5,
         material TYPE c LENGTH 40,
       END OF ty_api_row,
       ty_db_rows  TYPE STANDARD TABLE OF ty_db_row WITH EMPTY KEY,
       ty_api_rows TYPE STANDARD TABLE OF ty_api_row WITH EMPTY KEY.

DATA(db_rows) = VALUE ty_db_rows( ( purchaseorder = '4500000001' purchaseorderitem = '00010'
                                    material = 'MAT-1' internal_note = 'do not expose' ) ).

DATA(api_rows) = CORRESPONDING ty_api_rows( db_rows
                   MAPPING order_id = purchaseorder
                           item_no  = purchaseorderitem
                   EXCEPT  internal_note ).
```

### Example 3: COND and SWITCH

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.40+ |
| ABAP language version | Standard ABAP and ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Variables `price`, `status` from surrounding code; placeholder exception class `ZCX_UNKNOWN_STATUS` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Fragment; `ZCX_UNKNOWN_STATUS` must exist. |
| Verification | Documentation-verified but unexecuted |

```abap
DATA(price_band) = COND string( WHEN price >= 100 THEN `premium`
                                WHEN price >= 30  THEN `standard`
                                ELSE `budget` ).

DATA(status_text) = SWITCH string( status
                                   WHEN 'O' THEN `open`
                                   WHEN 'C' THEN `closed`
                                   ELSE THROW zcx_unknown_status( ) ).
```

`THROW` inside `COND`/`SWITCH` raises a class-based exception; `ZCX_UNKNOWN_STATUS`
is a placeholder custom exception class.

### Example 4: table expressions with safe access

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.40 SP08+ (`OPTIONAL`) |
| ABAP language version | Standard ABAP and ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Variables from Example 1 |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Legacy part uses variables from Example 1 legacy section. |
| Verification | Documentation-verified but unexecuted |

```abap
" Legacy
READ TABLE lt_items INTO ls_item WITH TABLE KEY item_id = '0030'.
IF sy-subrc = 0.
  lv_price = ls_item-price.
ELSE.
  CLEAR lv_price.
ENDIF.

" Modern
DATA(price) = VALUE #( items[ item_id = '0030' ]-price OPTIONAL ).

" Modern with exception handling where a missing line is an error
TRY.
    DATA(must_exist) = items[ item_id = '0010' ].
  CATCH cx_sy_itab_line_not_found.
    " handle the error
ENDTRY.
```

### Example 5: range table and grouping

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.40 SP08+ |
| ABAP language version | Standard ABAP and ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Variables from Example 1 |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Fragment; `items` from Example 1. `DATA(cnt)` inside the loop is overwritten per group; real code would store it. |
| Verification | Documentation-verified but unexecuted |

```abap
TYPES ty_status TYPE c LENGTH 1.
DATA status_range TYPE RANGE OF ty_status.
status_range = VALUE #( sign = 'I' option = 'EQ' ( low = 'O' ) ( low = 'H' ) ).

" Count items per status with LOOP AT GROUP
LOOP AT items INTO DATA(row) GROUP BY row-status INTO DATA(grp).
  DATA(cnt) = REDUCE i( INIT c = 0 FOR m IN GROUP grp NEXT c = c + 1 ).
ENDLOOP.
```

### Example 6: FINAL and RETURN with value (newer releases)

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.58+ (`RETURN value`), 7.57+ (`FINAL`), current BTP |
| ABAP language version | Standard ABAP and ABAP for Cloud Development |
| Deployment model | S/4HANA 2023+, BTP |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Not available on older releases; do not use in code that must be downported. |
| Verification | Illustrative or pseudocode |

```abap
METHOD get_discount.   " RETURNING VALUE(result) TYPE decfloat34
  FINAL(threshold) = CONV decfloat34( 500 ).
  IF order_value < threshold.
    RETURN 0.
  ENDIF.
  RETURN order_value / 10.
ENDMETHOD.
```

## 10. Explanation of the code

- Example 1: `FILTER` uses the secondary sorted key `by_status`, so no full
  scan; `REDUCE` replaces the accumulator loop. The modern version has no
  helper work area and no `ls_`/`lv_` variables to go stale.
- Example 2: `MAPPING` handles different names; `EXCEPT` prevents copying a
  field that must not leave the layer. Matching names (`material`) are copied
  automatically.
- Example 3: `COND`/`SWITCH` give one value; use `IF`/`CASE` when several
  statements are needed per branch.
- Example 4: choose `OPTIONAL`/`DEFAULT` when a missing line is normal and
  `TRY ... CATCH` when it is an error.
- Example 5: `VALUE` with shared components (`sign`, `option`) before the row
  list avoids repetition.
- Example 6: `RETURN value` and `FINAL` reduce boilerplate in newer releases.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  Q{What do you need?} --> A[Build a structure/table] --> V[VALUE]
  Q --> B[Create object or data reference] --> N[NEW]
  Q --> C[Change type] --> CV[CONV / EXACT]
  Q --> D[Map by names] --> CO[CORRESPONDING]
  Q --> E[Aggregate to one value] --> R[REDUCE]
  Q --> F[Subset by key] --> FI[FILTER]
  Q --> G[Choose value by condition] --> CS[COND / SWITCH]
  Q --> H[Read one line] --> TE["Table expression itab[ ... ]"]
```

## 12. Best practices

- Prefer expressions when they make intent clearer; prefer statements when
  an expression becomes hard to read (deeply nested `REDUCE` or `COND`).
- Always handle missing lines in table expressions.
- Define secondary keys for frequent non-primary-key access and use them
  with `FILTER`, `LOOP ... USING KEY` and table expressions.
- Use explicit types for inline declarations of literals where the derived
  type would be surprising (for example `DATA(x) = 0` gives type `i`).
- Use `decfloat34` or a typed amount for sums of currency values, not `f`.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Table expression without missing-line handling | Short dump `CX_SY_ITAB_LINE_NOT_FOUND` | `OPTIONAL`, `DEFAULT`, `line_exists( )`, `TRY` |
| `DATA(text) = 'abc'` expecting a string | Type is `c LENGTH 3` | Use backquotes `` `abc` `` for string |
| `VALUE #( )` in a position without type | Syntax error | Give the type: `VALUE ty_items( ... )` |
| `FILTER` on a standard table without key | Syntax error | Add a sorted/hashed secondary key |
| Huge nested expressions | Unreadable, hard to debug | Split into named intermediate values |
| `CORRESPONDING` copying unintended fields with same name | Data leakage between layers | `EXCEPT` or explicit mapping |

## 14. Anti-patterns

- "Expression golf": cramming a whole algorithm into one statement.
- Using `REDUCE` for side effects (calling methods with side effects inside
  `NEXT`).
- Converting every `LOOP` to `FOR` even when the loop body has several
  statements.

## 15. Performance considerations

- `VALUE #( BASE itab ( ... ) )` in a loop copies the table each time;
  use `INSERT ... INTO TABLE` in loops (SRC-ABAP-009).
- Field-symbol loops (`ASSIGNING`) avoid copying lines; `INTO DATA( )` copies.
- Table expressions on standard tables without a key scan linearly, like
  `READ TABLE ... WITH KEY`.
- Sorted and hashed keys matter more than syntax choice.

## 16. Security considerations

- Use `EXCEPT` or explicit mapping in `CORRESPONDING` to avoid passing
  internal or personal fields to external interfaces.
- String templates do not escape content; when building SQL or HTML, use
  parameterised SQL (host variables) and proper escaping
  (`cl_abap_dyn_prg`, released per SRC-CLOUD-004).

## 17. Testing strategies

- Use `VALUE` to build test input and expected output in ABAP Unit; compare
  with `cl_abap_unit_assert=>assert_equals( act = ... exp = ... )`.
- Test the missing-line and boundary cases of table expressions explicitly.

## 18. Debugging and troubleshooting

- The ADT debugger shows the value of inline-declared variables after the
  declaring statement. For complex expressions, step into (F5) or split the
  expression temporarily.
- Short dumps (ST22 or ADT feed) for `CX_SY_ITAB_LINE_NOT_FOUND` and
  `CX_SY_CONVERSION_*` usually point to table expressions and `CONV`/`EXACT`.

## 19. Alternatives and trade-offs

| Modern construct | Classic alternative | When classic is acceptable |
| --- | --- | --- |
| `VALUE` | `APPEND` with work area | Inside loops with complex logic |
| `REDUCE` | `LOOP` with accumulator | When several values are computed together |
| `COND` | `IF ... ENDIF` | When branches do more than return a value |
| Table expression | `READ TABLE` | When you need `sy-tabix` and the line together, or `TRANSPORTING NO FIELDS` with binary search on standard tables |

## 20. Real-world enterprise scenarios

> **Expert judgment:** In a mixed team, agree on a minimum release and a short
> list of preferred constructs (for example: inline declarations, `VALUE`,
> `NEW`, table expressions with `OPTIONAL`, string templates) and let ABAP
> Cleaner enforce them. Debates about `REDUCE` versus `LOOP` are less
> important than consistent handling of missing lines.

## 21. Hands-on exercises

1. Convert a legacy method with `READ TABLE`, `APPEND`, `CONCATENATE` and
   `MOVE-CORRESPONDING` into modern syntax.
2. Build a range table of plants from a configuration table and use it in a
   `SELECT`.
3. Use `REDUCE` to produce a comma-separated list of item IDs.
4. Use `FILTER` with a secondary key to split items by status.

## 22. Exercises with reference solutions

**Exercise 3:**

```abap
DATA(id_list) = REDUCE string( INIT s = ``
                               FOR i IN items
                               NEXT s = COND #( WHEN s IS INITIAL THEN i-item_id
                                                ELSE |{ s }, { i-item_id }| ) ).
```

An alternative that many find clearer is `concat_lines_of( table = ids sep = `, ` )`
after building `ids` with `VALUE string_table( FOR ... )`.

**Exercise 4:**

```abap
DATA(open)   = FILTER #( items USING KEY by_status WHERE status = 'O' ).
DATA(closed) = FILTER #( items USING KEY by_status WHERE status = 'C' ).
```

## 23. Interview questions and answers

1. **What is the difference between `READ TABLE` and a table expression when
   the line is missing?** `READ TABLE` sets `sy-subrc = 4`; a table expression
   raises `CX_SY_ITAB_LINE_NOT_FOUND` unless `OPTIONAL` or `DEFAULT` is used.
2. **What does `#` mean in `VALUE #( )`?** The type is derived from the
   operand position.
3. **When can you use `FILTER`?** When the source table has a sorted or
   hashed key (primary or secondary) usable for the `WHERE` condition.
4. **`COND` vs `SWITCH`?** `COND` evaluates arbitrary conditions;
   `SWITCH` compares one operand against constant values.
5. **What does `BASE` do?** Uses an existing value as start value, so
   `VALUE #( BASE itab ( ... ) )` appends instead of replacing.
6. **Which release introduced `FINAL`?** 7.57 (S/4HANA 2022) in Standard ABAP.
7. **Name obsolete statements rejected in ABAP for Cloud Development.**
   `MOVE ... TO`, `DESCRIBE TABLE ... LINES`, `WRITE`, reports and dynpros,
   direct `sy-datum` use; `GET REFERENCE OF` is flagged in favour of `REF`.
8. **How do you create an object in modern syntax?** `DATA(o) = NEW zcl_x( )`
   or `o = NEW #( )` when the type is known.
9. **What is the risk of `CORRESPONDING`?** Silent copying of fields with the
   same name; use `MAPPING`/`EXCEPT`.
10. **What is `LET` for?** Local helper variables inside an expression.

## 24. Mastery checklist

- [ ] I can rewrite legacy table handling in modern syntax.
- [ ] I always handle missing lines in table expressions.
- [ ] I know when `FILTER` needs a key.
- [ ] I can explain the release in which each construct became available.
- [ ] I know which statements ABAP for Cloud Development rejects.

## 25. Related topics

- [SAP-ABAP-SQL-001](02-abap-sql.md)
- [SAP-ABAP-OO-001](03-object-oriented-abap.md)
- [SAP-ABAP-UNIT-001](04-abap-unit-and-test-doubles.md)
- [SAP-ABAP-CLEAN-001](05-clean-abap.md)
- [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)

## 26. Official documentation and references

- SRC-ABAP-001 Constructor expressions cheat sheet
- SRC-ABAP-010 ABAP release news cheat sheet
- SRC-ABAP-011 ABAP Keyword Documentation (ABAP Cloud)
- SRC-ABAP-009 Performance notes
- SRC-CLOUD-003 ABAP for Cloud Development cheat sheet

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for syntax and release mapping (SRC-ABAP-010); medium for the S/4HANA 2025 to 8.16 mapping.
- Verified against: SRC-ABAP-001, SRC-ABAP-010, SRC-CLOUD-003
- Not verified: code was not executed or syntax-checked in a system; meshes in ABAP Cloud; S/4HANA 2025 release mapping.
