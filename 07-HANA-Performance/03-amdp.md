---
id: SAP-HANA-AMDP-001
title: ABAP Managed Database Procedures (AMDP)
domain: HANA
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-HANA-PUSHDOWN-001
related_topics:
  - SAP-CDS-TABLE-FUNCTIONS-001
  - SAP-HANA-PUSHDOWN-001
  - SAP-HANA-SQL-ANALYSIS-001
  - SAP-ENH-DEBUGGER-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "AMDP since ABAP 7.40 SP05; AMDP functions for CDS table functions since 7.50; ABAP Cloud restrictions on S/4HANA 2022+ and BTP; EXPOSE METHOD in service definitions: 8.16"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 8
tags: [hana, amdp, sqlscript, database-procedure, table-function, debugging, abap-cloud, code-pushdown]
aliases: [AMDP, ABAP managed database procedure, BY DATABASE PROCEDURE, BY DATABASE FUNCTION, SQLScript in ABAP]
sources: [SRC-CDS-020, SRC-CDS-002, SRC-HANA-006, SRC-CDS-001]
---

# ABAP Managed Database Procedures (AMDP)

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | Medium - used in BW transformations, complex calculations and some S/4HANA custom code |
| Future relevance | Medium - still supported, restricted in ABAP Cloud; ABAP SQL and CDS cover more each release |
| Clean Core relevance | Context dependent - read-only, client-safe AMDP on released sources is allowed in ABAP Cloud |
| Products and releases | ABAP 7.40 SP05 onwards; cloud restrictions in ABAP for Cloud Development |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

AMDP lets you write SAP HANA SQLScript inside an ABAP class method. The ABAP runtime manages the database
object: it creates the procedure or function in SAP HANA on first call or activation, transports it as part
of the class, and handles versioning. There are two kinds:

- **AMDP procedures** (`BY DATABASE PROCEDURE`): called from ABAP like methods; can have several importing,
  exporting and changing table parameters passed by value.
- **AMDP functions** (`BY DATABASE FUNCTION`): table functions, mainly to implement CDS table functions
  (`FOR TABLE FUNCTION`), plus scalar functions in newer releases.

SAP's own recommendation: do not use AMDP when ABAP SQL can achieve the same (SRC-CDS-020). In ABAP Cloud,
AMDP is allowed only read-only, client-safe and with released or own data sources.

## 2. Learning objectives

1. Write AMDP procedures and functions with correct declarations.
2. Use SQLScript basics: table variables, set-based statements, window functions.
3. Debug AMDP in ADT.
4. Apply ABAP Cloud restrictions.
5. Decide when AMDP is appropriate.

## 3. Prerequisites

- [Code pushdown](01-code-pushdown.md).
- [CDS table functions](../05-CDS/08-cds-table-functions.md) for the function variant.
- SQL knowledge.

## 4. Conceptual explanation

### 4.1 Declaration rules (SRC-CDS-020)

- The class implements the marker interface `IF_AMDP_MARKER_HDB`.
- Procedure methods use only `IMPORTING`, `EXPORTING` and `CHANGING` parameters passed by `VALUE`, with
  elementary or table types; no `RETURNING`.
- Implementation:
  `METHOD m BY DATABASE PROCEDURE FOR HDB LANGUAGE SQLSCRIPT [OPTIONS READ-ONLY] USING obj1 obj2.`
- Every ABAP-managed database object used (tables, views, other AMDP methods) is listed in `USING`.
- Functions for CDS table functions: `CLASS-METHODS m FOR TABLE FUNCTION ddl` and
  `BY DATABASE FUNCTION`.

### 4.2 SQLScript essentials

| Element | Example |
| --- | --- |
| Table variable assignment | `lt_x = SELECT ... FROM ...;` |
| Reading a table variable | `SELECT ... FROM :lt_x` |
| Scalar parameter | `WHERE werks = :iv_plant` |
| Output parameter | `et_result = SELECT ... ;` |
| Window function | `ROW_NUMBER( ) OVER ( PARTITION BY a ORDER BY b DESC )` |
| Conditional logic | `IF ... THEN ... END IF;` |
| Dynamic filter | `APPLY_FILTER( :lt_x, :iv_where )` |

> **Expert judgment:** Write SQLScript declaratively: a chain of `SELECT` statements on table variables.
> Loops and cursors in SQLScript are slow and hard to optimize; they reproduce the ABAP problem in the
> database.

### 4.3 Client handling

Classic AMDP must filter the client explicitly (pass `sy-mandt` or use `SESSION_CONTEXT('CLIENT')`). In
ABAP Cloud, AMDP must be client-safe: `AMDP OPTIONS READ-ONLY CDS SESSION CLIENT DEPENDENT` (or `CLIENT
INDEPENDENT`) and access only client-safe objects (SRC-CDS-020).

### 4.4 ABAP Cloud restrictions

- Read-only.
- SQLScript only.
- Only released objects or own objects in `USING`.
- Client-safe declaration.
- SAP-delivered AMDP methods only if released with contract C4.

### 4.5 8.16 addition

The 8.16 news lists `EXPOSE METHOD` in service definitions for AMDP procedures (SRC-CDS-002). Check the
keyword documentation for the scenario and restrictions before using it.

## 5. Internal working and architecture

```mermaid
sequenceDiagram
  participant ABAP as ABAP program
  participant RT as AMDP runtime
  participant HANA as SAP HANA
  ABAP->>RT: CALL METHOD zcl_x=>calc( ... )
  RT->>HANA: Create or check procedure (first call or after change)
  RT->>HANA: CALL procedure with parameters
  HANA-->>RT: Result tables
  RT-->>ABAP: Exporting parameters filled
```

The database procedure lives in the ABAP schema and is generated from the method source. Transport moves
the ABAP class; the procedure is regenerated in the target system. CDS access control is not applied
inside AMDP.

## 6. Business use cases

- Allocation of incoming quantities to stores by ranking and cumulative sums.
- Forecast smoothing on sales history before sending to planning.
- Complex validity interval merging for retail prices or listings.

## 7. Technical use cases

- Implementing CDS table functions.
- BW transformations with AMDP routines (on BW systems).
- Replacing very slow multi-step ABAP processing where SQL alone cannot express the logic.

## 8. Step-by-step implementation

1. Prove that ABAP SQL and CDS cannot express the logic, or that they perform much worse.
2. Create a class with `IF_AMDP_MARKER_HDB`.
3. Declare the method with by-value parameters.
4. Implement with `BY DATABASE PROCEDURE FOR HDB LANGUAGE SQLSCRIPT OPTIONS READ-ONLY USING ...`.
5. Activate; write ABAP Unit tests with controlled data.
6. Debug with the AMDP debugger if results are wrong.
7. Measure with the SQL trace and the ABAP Profiler.

## 9. Code examples

### 9.1 AMDP procedure: cumulative allocation per store

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.50 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZCL_AllocationEx`, custom table `zstore_demand` (client, article, site, priority, demand_qty) |
| Required released APIs | None |
| Clean Core | Reads only custom objects; Standard ABAP with explicit client filter (not ABAP Cloud compliant as written) |
| Known limitations | Simplified allocation; no rounding to pack sizes |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_allocationex DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.
    TYPES: BEGIN OF ty_alloc,
             site      TYPE c LENGTH 4,
             alloc_qty TYPE p LENGTH 15 DECIMALS 3,
           END OF ty_alloc,
           tt_alloc TYPE STANDARD TABLE OF ty_alloc WITH EMPTY KEY.
    CLASS-METHODS allocate
      IMPORTING VALUE(iv_client)  TYPE mandt
                VALUE(iv_article) TYPE c
                VALUE(iv_avail)   TYPE p
      EXPORTING VALUE(et_alloc)   TYPE tt_alloc.
ENDCLASS.

CLASS zcl_allocationex IMPLEMENTATION.
  METHOD allocate BY DATABASE PROCEDURE FOR HDB LANGUAGE SQLSCRIPT
                  OPTIONS READ-ONLY USING zstore_demand.
    lt_ranked = SELECT site, demand_qty,
                       SUM( demand_qty ) OVER ( ORDER BY priority, site ) AS cum_qty
                  FROM zstore_demand
                 WHERE client  = :iv_client
                   AND article = :iv_article;
    et_alloc = SELECT site,
                      CASE WHEN cum_qty <= :iv_avail THEN demand_qty
                           WHEN cum_qty - demand_qty < :iv_avail
                                THEN :iv_avail - ( cum_qty - demand_qty )
                           ELSE 0 END AS alloc_qty
                 FROM :lt_ranked;
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Calling the procedure

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.50 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | `ZCL_AllocationEx` |
| Required released APIs | None |
| Clean Core | As 9.1 |
| Known limitations | Error handling for AMDP runtime exceptions omitted |
| Verification | Illustrative or pseudocode |

```abap
zcl_allocationex=>allocate(
  EXPORTING iv_client  = sy-mandt
            iv_article = lv_article
            iv_avail   = lv_available
  IMPORTING et_alloc   = DATA(lt_alloc) ).
```

### 9.3 Client-safe read-only AMDP for ABAP Cloud (declaration)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom objects `ZCL_AllocationCloudEx`, client-dependent custom view `ZI_StoreDemandEx` |
| Required released APIs | None (custom sources) |
| Clean Core | Level A |
| Known limitations | Implementation analogous to 9.1 without client parameter; option placement to verify |
| Verification | Illustrative or pseudocode (rules from SRC-CDS-020) |

```abap
CLASS zcl_allocationcloudex DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.
    TYPES tt_alloc TYPE zcl_allocationex=>tt_alloc.
    CLASS-METHODS allocate
      AMDP OPTIONS READ-ONLY CDS SESSION CLIENT DEPENDENT
      IMPORTING VALUE(iv_article) TYPE c
                VALUE(iv_avail)   TYPE p
      EXPORTING VALUE(et_alloc)   TYPE tt_alloc.
ENDCLASS.
```

## 10. Explanation of the code

- **9.1** computes a running sum with a window function and allocates available quantity by priority. The
  same logic in ABAP would need sorting and a loop; in SQL alone it may also be possible with window
  expressions, depending on the release, which you should check before choosing AMDP.
- **9.2** calls the AMDP like any static method.
- **9.3** shows the cloud declaration: no client parameter, client-safe option on the method, sources must
  be client-dependent CDS views or other client-safe objects.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  ABAPSQL[ABAP SQL / CDS] -->|cannot express| TF[AMDP function / CDS table function]
  ABAPSQL -->|cannot express, procedural, several outputs| PR[AMDP procedure]
  TF --> HANA[(SAP HANA)]
  PR --> HANA
  Cloud[ABAP Cloud] -. read-only, client-safe, released sources .-> TF
  Cloud -.-> PR
```

## 12. Best practices

> **Recommended practice:** Keep AMDP methods small, set-based and covered by unit tests. Document why AMDP
> was necessary.

- List all used objects in `USING`; avoid dynamic SQL inside AMDP where possible.
- Pass filters as parameters so the procedure reads little data.
- Prefer AMDP functions behind CDS table functions when the result is reused as a data source.
- Secure results: AMDP does not apply DCL.
- Keep SQLScript readable: one step per table variable with a clear name.

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| Missing client filter (classic) | Data of other clients |
| `RETURNING` parameter in a procedure | Not allowed |
| Pass by reference | Not allowed; use `VALUE( )` |
| Loops and cursors in SQLScript | Slow |
| Writes in ABAP Cloud AMDP | Not allowed (read-only) |
| Expecting DCL | Not applied |

## 14. Anti-patterns

- **AMDP as performance silver bullet:** rewriting simple joins in SQLScript.
- **Business logic in SQLScript that SAP APIs own** (pricing, availability checks).
- **Huge procedures** that nobody can debug.

## 15. Performance considerations

- The first call after a change may include creation of the database object.
- Parameters in table form are copied; keep them small.
- Window functions and aggregations over large sets need appropriate partitioning.
- Analyse with the SQL trace (AMDP calls appear as procedure calls) and PlanViz; see
  [SQL analysis](02-sql-performance-analysis.md).

## 16. Security considerations

- No DCL inside AMDP. Restrict input parameters and secure callers.
- Avoid dynamic SQL built from user input (SQL injection); if needed, validate strictly.
- `OPTIONS READ-ONLY` prevents accidental writes.

## 17. Testing strategies

- ABAP Unit tests with test data in custom tables in a test client, or with test doubles where your release
  supports doubles for AMDP dependencies.
- Compare results with a reference ABAP implementation on small data.
- Include boundary cases (available quantity zero, exactly equal to demand, more than total demand).

## 18. Debugging and troubleshooting

- ADT provides an AMDP debugger: set a breakpoint in the SQLScript part of the method and run the ABAP
  caller; you can inspect table variables.
- Activation errors usually name the SQLScript line and missing `USING` entries.
- Runtime errors from the database surface as AMDP exceptions in ABAP; catch and log them in callers.

> **Unverified:** Exact debugger prerequisites (for example required authorizations or debug user settings)
> and the exception class names for AMDP runtime errors were not confirmed for this module.

## 19. Alternatives and trade-offs

| Option | Pros | Cons |
| --- | --- | --- |
| ABAP SQL | Simple, DCL, portable | Some logic not expressible |
| CDS view entity | Reusable, metadata | Same SQL limits |
| AMDP function / table function | Reusable data source with SQLScript | No DCL inside, restricted in cloud |
| AMDP procedure | Procedural, several outputs | Called only from ABAP; harder to test |

## 20. Real-world enterprise scenarios

**Store allocation.** A fashion retailer allocated limited stock of new collection articles to stores by
priority. The ABAP prototype needed minutes for large drops. An AMDP procedure (9.1 pattern) computed
allocations in seconds; the ABAP caller then created stock transport orders through SAP APIs, keeping
document creation out of SQLScript.

## 21. Hands-on exercises

1. Implement 9.1 with test data and debug it with the AMDP debugger.
2. Try to express the same allocation with ABAP SQL window expressions in your release; compare.
3. Convert 9.1 to a client-safe read-only version for ABAP Cloud.

## 22. Exercises with reference solutions

**Exercise 1.** Why must all tables be in `USING`? *Solution:* the AMDP framework needs the dependencies
for access and activation; unlisted ABAP-managed objects cannot be used.

**Exercise 2.** Can an AMDP procedure return a value with `RETURNING`? *Solution:* no; use `EXPORTING`
parameters by value.

**Exercise 3.** What does `CDS SESSION CLIENT DEPENDENT` achieve? *Solution:* the AMDP is client-safe and
uses the session client for client-dependent CDS sources, as required in ABAP Cloud.

## 23. Interview questions and answers

1. **What is AMDP?** SQLScript implemented in ABAP class methods, managed by the ABAP runtime.
2. **Procedure versus function?** Procedures are called from ABAP with by-value parameters; functions
   return tables and implement CDS table functions.
3. **Which interface marks an AMDP class?** `IF_AMDP_MARKER_HDB`.
4. **What is `USING` for?** Declaring all ABAP-managed database objects the method accesses.
5. **Does AMDP apply DCL?** No.
6. **What are the ABAP Cloud rules?** Read-only, SQLScript, released or own sources, client-safe, C4 for
   SAP AMDPs.
7. **How do you debug AMDP?** With the AMDP debugger in ADT.
8. **When not to use AMDP?** When ABAP SQL or CDS can do it.
9. **What is new in 8.16?** `EXPOSE METHOD` in service definitions for AMDP procedures.
10. **Why avoid loops in SQLScript?** They prevent set-based optimization.

## 24. Mastery checklist

- [ ] I can write procedures and functions with correct declarations.
- [ ] I can write declarative SQLScript with table variables.
- [ ] I can make AMDP client-safe and read-only for ABAP Cloud.
- [ ] I can debug AMDP.

## 25. Related topics

- [CDS table functions](../05-CDS/08-cds-table-functions.md)
- [Code pushdown](01-code-pushdown.md)
- [SQL analysis](02-sql-performance-analysis.md)

## 26. Official documentation and references

- ABAP cheat sheet on AMDP (SRC-CDS-020).
- ABAP keyword documentation (SRC-CDS-001), 8.16 news (SRC-CDS-002).
- Tools for performance analysis (SRC-HANA-006).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for declarations and ABAP Cloud rules; Medium for SQLScript details shown; Low for
  debugger prerequisites and exception classes.
- Verified against: SRC-CDS-020, SRC-CDS-002.
- Not verified: placement of `AMDP OPTIONS` in the declaration as shown in 9.3; `SESSION_CONTEXT('CLIENT')`
  usage; AMDP debugger prerequisites; AMDP exception classes; `EXPOSE METHOD` details. No code was executed,
  syntax-checked or activated.
