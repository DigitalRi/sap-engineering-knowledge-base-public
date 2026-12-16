---
id: SAP-CDS-TABLE-FUNCTIONS-001
title: CDS table functions
domain: CDS
type: module
difficulty: advanced
priority: P2
prerequisites:
  - SAP-CDS-VIEW-ENTITIES-001
related_topics:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-HANA-AMDP-001
  - SAP-HANA-PUSHDOWN-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "CDS table functions since ABAP 7.50; ABAP Cloud restrictions apply in ABAP for Cloud Development"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 5
tags: [cds, table-function, amdp, sqlscript, code-pushdown, client-handling, abap-cloud]
aliases: [CDS table function, define table function, AMDP function implementation, FOR TABLE FUNCTION]
sources: [SRC-CDS-020, SRC-CDS-001, SRC-CDS-002, SRC-CDS-013]
---

# CDS table functions

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 5 hours (at 10 h/week: half a week) |
| Market relevance | Medium - used for special cases; most needs are covered by view entities |
| Future relevance | Medium - still supported in ABAP Cloud with restrictions |
| Clean Core relevance | Context dependent - read-only, client-safe, released-source table functions are possible in ABAP Cloud |
| Products and releases | ABAP 7.50 onwards; ABAP for Cloud Development rules on S/4HANA 2022+ and BTP |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

A CDS table function is a CDS entity whose result is computed by an AMDP function written in SQLScript.
The CDS part (`DEFINE TABLE FUNCTION`) declares parameters and the result structure; the implementation is
a static method of an AMDP class (`FOR TABLE FUNCTION`). Consumers use it like a view: in ABAP SQL, as a
data source of view entities, with associations and DCL.

Use it only when CDS view syntax cannot express the logic, for example certain window functions, iterative
logic, or SAP HANA functions that CDS does not offer. SAP's own guidance on AMDP applies: do not use AMDP
when ABAP SQL (or CDS) can do the job (SRC-CDS-020).

## 2. Learning objectives

1. Define a table function and its AMDP implementation.
2. Handle the client correctly (client-dependent and client-safe implementations).
3. Apply the ABAP Cloud restrictions.
4. Decide between view entity, table function, AMDP procedure and ABAP.

## 3. Prerequisites

- [View entities](01-cds-view-entities.md).
- [AMDP](../07-HANA-Performance/03-amdp.md) and basic SQLScript.

## 4. Conceptual explanation

### 4.1 The two parts

```text
define table function Name
  with parameters p : type, ...
  returns { key client : abap.clnt; key field : type; ... }
  implemented by method Class=>Method;
```

The AMDP class implements `IF_AMDP_MARKER_HDB`. The method is declared as
`CLASS-METHODS meth FOR TABLE FUNCTION ddl_name` (static, public, no explicit parameter interface; the
parameters and result come from the CDS definition). The implementation starts with
`METHOD meth BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT OPTIONS READ-ONLY USING ...`.

### 4.2 Client handling

Classic pattern: the result has a client field, a parameter receives the client (often filled with
`@Environment.systemField: #CLIENT`), and the SQLScript filters on it.

ABAP Cloud requires client-safe implementations (SRC-CDS-020):

- Table functions declare `@ClientHandling.type: #CLIENT_DEPENDENT` with
  `@ClientHandling.algorithm: #SESSION_VARIABLE`, or `#CLIENT_INDEPENDENT`.
- The AMDP uses `AMDP OPTIONS READ-ONLY CDS SESSION CLIENT DEPENDENT` (or `CLIENT INDEPENDENT`) and lists
  only client-safe objects in `USING`.
- SAP HANA functions with a client parameter cannot be used.

The 8.16 news mentions `@ClientHandling.clientSafe` for table functions (SRC-CDS-002); check its exact
use in your release.

### 4.3 ABAP Cloud restrictions (SRC-CDS-020)

- Read-only (`OPTIONS READ-ONLY`).
- SQLScript only.
- Only released data sources in `USING` (or your own objects).
- Client-safe.
- Pre-delivered SAP AMDPs only if released with contract C4; otherwise wrap C1 views in your own view
  entities and use those.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  ABAP[ABAP SQL / view entity] --> TF[CDS table function]
  TF --> M[AMDP method BY DATABASE FUNCTION]
  M --> DBF[(SAP HANA table function)]
  DBF --> SRC[(Sources in USING clause)]
  DCL[DCL role on table function] --> ABAP
```

At activation, the AMDP framework creates a database function in SAP HANA from the SQLScript. When the
table function is used in ABAP SQL, the database function is called inside the generated SQL statement,
so filters from the consumer can be pushed into it only as far as the SAP HANA optimizer can inline the
function. Parameters are the reliable way to restrict the data early.

## 6. Business use cases

- Ranking articles per store by sales with window functions and returning the top N.
- Building continuous validity intervals from change records (gaps and islands).
- Calculating a running stock projection per day for a planning extract.

## 7. Technical use cases

- SAP HANA-specific functions not available in CDS.
- Complex logic over several steps with intermediate table variables.
- Performance-critical calculations where the CDS formulation produces poor plans (measure first).

## 8. Step-by-step implementation

1. Confirm that a view entity cannot express the logic.
2. Create the data definition with `define table function`.
3. Create the AMDP class with `IF_AMDP_MARKER_HDB` and the `FOR TABLE FUNCTION` method.
4. Implement the SQLScript; list every used object in `USING`.
5. Activate both; test with ABAP SQL and data preview.
6. Add DCL if users read it, and unit tests.

## 9. Code examples

### 9.1 Top articles per store (classic, client-dependent)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.50 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZTF_TopArticlesEx`, `ZCL_TopArticlesEx`, custom table `zstore_sales` (client, site, article, sales_date, sales_qty) |
| Required released APIs | None |
| Clean Core | Reads only custom objects; not ABAP Cloud compliant as written (explicit client parameter, Standard ABAP) |
| Known limitations | Uses an explicit client parameter |
| Verification | Illustrative or pseudocode |

```sql
@EndUserText.label: 'Top N articles per store (example)'
@ClientHandling.type: #CLIENT_DEPENDENT
@AccessControl.authorizationCheck: #NOT_REQUIRED
define table function ZTF_TopArticlesEx
  with parameters
    @Environment.systemField: #CLIENT
    p_client : abap.clnt,
    p_top_n  : abap.int4
  returns {
    key client    : abap.clnt;
    key site      : abap.char(4);
    key article   : abap.char(40);
        total_qty : abap.dec(15,3);
        rank_no   : abap.int4;
  }
  implemented by method ZCL_TopArticlesEx=>get_top;
```

```abap
CLASS zcl_toparticlesex DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.
    CLASS-METHODS get_top FOR TABLE FUNCTION ztf_toparticlesex.
ENDCLASS.

CLASS zcl_toparticlesex IMPLEMENTATION.
  METHOD get_top BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                 OPTIONS READ-ONLY USING zstore_sales.
    lt_sum = SELECT client, site, article, SUM( sales_qty ) AS total_qty
               FROM zstore_sales
              WHERE client = :p_client
              GROUP BY client, site, article;
    RETURN SELECT client, site, article, total_qty, rank_no
             FROM ( SELECT client, site, article, total_qty,
                           ROW_NUMBER( ) OVER ( PARTITION BY site
                                                ORDER BY total_qty DESC ) AS rank_no
                      FROM :lt_sum )
            WHERE rank_no <= :p_top_n;
  ENDMETHOD.
ENDCLASS.
```

### 9.2 ABAP Cloud variant (client-safe)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 2022 or higher (ABAP Cloud) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom objects `ZTF_TopArticlesCloudEx`, `ZCL_TopArticlesCloudEx`, client-dependent custom view or table entity as source |
| Required released APIs | None (custom sources) |
| Clean Core | Level A |
| Known limitations | Exact combination of annotations and AMDP options to be checked in your release |
| Verification | Illustrative or pseudocode (rules from SRC-CDS-020) |

```sql
@EndUserText.label: 'Top N articles per store, cloud (example)'
@ClientHandling.type: #CLIENT_DEPENDENT
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
define table function ZTF_TopArticlesCloudEx
  with parameters p_top_n : abap.int4
  returns {
    key client    : abap.clnt;
    key site      : abap.char(4);
    key article   : abap.char(40);
        total_qty : abap.dec(15,3);
        rank_no   : abap.int4;
  }
  implemented by method ZCL_TopArticlesCloudEx=>get_top;
```

```abap
CLASS zcl_toparticlescloudex DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.
    CLASS-METHODS get_top FOR TABLE FUNCTION ztf_toparticlescloudex.
ENDCLASS.

CLASS zcl_toparticlescloudex IMPLEMENTATION.
  METHOD get_top BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
                 OPTIONS READ-ONLY CDS SESSION CLIENT DEPENDENT
                 USING zi_storesalesex.
    lt_sum = SELECT site, article, SUM( salesquantity ) AS total_qty
               FROM zi_storesalesex
              GROUP BY site, article;
    RETURN SELECT SESSION_CONTEXT( 'CDS_CLIENT' ) AS client,
                  site, article, total_qty, rank_no
             FROM ( SELECT site, article, total_qty,
                           ROW_NUMBER( ) OVER ( PARTITION BY site
                                                ORDER BY total_qty DESC ) AS rank_no
                      FROM :lt_sum )
            WHERE rank_no <= :p_top_n;
  ENDMETHOD.
ENDCLASS.
```

> **Unverified:** Filling the client column with `SESSION_CONTEXT( 'CDS_CLIENT' )` and reading a
> client-dependent CDS view without an explicit client filter reflects the session-variable approach, but
> the exact recommended pattern was not confirmed. Use the AMDP cheat sheet example for your release.

## 10. Explanation of the code

- **9.1** filters on the client parameter, aggregates into a table variable and ranks with a window
  function, which CDS view entities do not offer in this form.
- **9.2** removes the client parameter. The CDS view used as source is client-dependent and the AMDP is
  declared client-safe with the CDS session client.
- In both, every object read in SQLScript is in the `USING` list.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  N[Need] --> V{Expressible in view entity?}
  V -- yes --> VE[Use view entity]
  V -- no --> A{Expressible in ABAP SQL in code?}
  A -- yes, one consumer --> AS[ABAP SQL]
  A -- no or reused as data source --> TF[CDS table function]
  TF --> C{ABAP Cloud?}
  C -- yes --> R[Read-only, client-safe, released sources]
```

## 12. Best practices

> **Recommended practice:** Treat a table function as an exception that needs a reason in the code review:
> which part of the logic cannot be expressed in CDS or ABAP SQL.

- Restrict data early with parameters; do not rely on outer filters being pushed into the function.
- Keep the SQLScript short and declarative; avoid cursors and loops.
- Wrap the table function in a view entity for consumers, so the implementation can be replaced later.
- Add DCL to the table function or the wrapping view.

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| Object missing in `USING` | Activation error |
| No client filter in classic implementation | Data of all clients |
| Large result without parameters | Slow, memory-heavy |
| Using a table function where a view entity would do | Harder maintenance, less optimizer freedom |

## 14. Anti-patterns

- Porting ABAP loops line by line into SQLScript.
- Writing in a table function (not allowed; table functions are read-only by nature).
- Using table functions to bypass DCL of source views (AMDP does not apply DCL).

## 15. Performance considerations

- The function is executed in SAP HANA; outer filters may or may not be pushed into it. Parameters are
  safer.
- Window functions on large sets need partitioning that matches the data distribution.
- Compare plans with an equivalent view entity in PlanViz before choosing (see
  [SQL analysis](../07-HANA-Performance/02-sql-performance-analysis.md)).

## 16. Security considerations

- AMDP code does not apply CDS DCL of the sources it reads. Define DCL on the table function itself.
- `OPTIONS READ-ONLY` prevents data changes.

## 17. Testing strategies

- Use the CDS test double framework for the table function's consumers, and AMDP test doubles where
  available; or test the AMDP with controlled data in a test client.
- Compare results with a reference ABAP implementation on small data.

## 18. Debugging and troubleshooting

- The AMDP debugger in ADT allows breakpoints in SQLScript (see [AMDP](../07-HANA-Performance/03-amdp.md)).
- Check the generated database function and plan in PlanViz.

## 19. Alternatives and trade-offs

| Option | When |
| --- | --- |
| View entity | Default |
| ABAP SQL with window functions and CTEs | One consumer, logic in ABAP |
| Table function | Reusable data source with SQLScript-only logic |
| AMDP procedure | Multiple outputs or procedural steps, called from ABAP |

## 20. Real-world enterprise scenarios

**Top sellers per store.** A merchandising app needed the top 20 articles per store for the last 28 days.
A view entity could aggregate but not rank per partition. A table function with `ROW_NUMBER` delivered it;
a wrapping view added texts and DCL.

## 21. Hands-on exercises

1. Build 9.1 on a custom sales table with sample data.
2. Rewrite it as ABAP SQL with a window expression and compare (check whether your release supports
   window expressions in ABAP SQL).

## 22. Exercises with reference solutions

**Exercise 1.** Why must objects be listed in `USING`? *Solution:* the AMDP framework uses the list for
dependency management and access; unlisted ABAP-managed objects cannot be accessed.

**Exercise 2.** What changes for ABAP Cloud? *Solution:* read-only, SQLScript only, released or own
sources, client-safe declaration with session variable or client-independent.

## 23. Interview questions and answers

1. **What is a CDS table function?** A CDS entity implemented by an AMDP function in SQLScript.
2. **Which interface does the AMDP class implement?** `IF_AMDP_MARKER_HDB`.
3. **How is the method declared?** `CLASS-METHODS m FOR TABLE FUNCTION ddl_name`.
4. **Does DCL of source views apply inside?** No; secure the table function itself.
5. **When would you use one?** When CDS cannot express the logic and the result must be reusable as a data
   source.
6. **What are the ABAP Cloud restrictions?** Read-only, SQLScript, released sources, client-safe.
7. **How are consumer filters handled?** They may be pushed down by the optimizer; parameters guarantee
   early restriction.

## 24. Mastery checklist

- [ ] I can write a table function and its AMDP.
- [ ] I can make it client-safe for ABAP Cloud.
- [ ] I can argue when not to use one.

## 25. Related topics

- [CDS view entities](01-cds-view-entities.md)
- [AMDP](../07-HANA-Performance/03-amdp.md)
- [Code pushdown](../07-HANA-Performance/01-code-pushdown.md)

## 26. Official documentation and references

- ABAP cheat sheet on AMDP (SRC-CDS-020).
- ABAP keyword documentation, CDS table functions (SRC-CDS-001); 8.16 news (SRC-CDS-002).
- ABAP cheat sheet on CDS view entities (SRC-CDS-013).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for structure and ABAP Cloud rules; Medium for client-safe SQLScript details.
- Verified against: SRC-CDS-020, SRC-CDS-002.
- Not verified: `SESSION_CONTEXT( 'CDS_CLIENT' )` pattern; use of `@ClientHandling.clientSafe`; window
  expressions in ABAP SQL by release. No code was executed, syntax-checked or activated.
