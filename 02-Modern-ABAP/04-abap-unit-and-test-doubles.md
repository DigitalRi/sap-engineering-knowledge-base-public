---
id: SAP-ABAP-UNIT-001
title: ABAP Unit and test doubles - OO doubles, test seams, SQL, CDS and RAP BO test doubles
domain: ABAP
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-ABAP-OO-001
related_topics:
  - SAP-ABAP-SYNTAX-001
  - SAP-ABAP-SQL-001
  - SAP-ABAP-OO-001
  - SAP-ABAP-CLEAN-001
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-TOOLING-001
  - SAP-SWE-TEST-001
  - SAP-DEVOPS-CICD-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "ABAP Unit in all releases; CL_ABAP_TESTDOUBLE 7.40 SP09+ (requires verification); test seams 7.50; SQL/CDS test double frameworks 7.51+ (requires verification); RAP BO test doubles in S/4HANA 2022+ and BTP (requires verification)"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 16
tags: [abap-unit, test-doubles, cl_abap_testdouble, test-seams, osql-test-environment, cds-test-environment, rap-bo-test-double, coverage, tdd]
aliases: [AUnit, ABAP Unit Test, test double framework, TDF]
sources: [SRC-ABAP-003, SRC-ABAP-004, SRC-ABAP-010, SRC-ABAP-011, SRC-CLOUD-004]
---

# ABAP Unit and test doubles - OO doubles, test seams, SQL, CDS and RAP BO test doubles

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 16 hours |
| Market relevance | High and rising - SAP's quarterly cloud upgrades and AI-generated code both demand automated tests. |
| Future relevance | Very high |
| Clean Core relevance | All frameworks shown are released for ABAP Cloud (checked in the Cloudification Repository, SRC-CLOUD-004). Tests are the safety net for upgrades. |
| Products and releases | All current S/4HANA and BTP releases |
| Deployment models | All |

## 1. Executive summary

**ABAP Unit** is the built-in unit test framework: local test classes marked
`FOR TESTING`, run from ADT with Ctrl+Shift+F10, with assertions from
`CL_ABAP_UNIT_ASSERT`. Real business code depends on databases, CDS views,
RAP business objects, function modules and other classes, so SAP provides
**test double frameworks** to isolate the code under test:

| Dependency | Technique | Released API (SRC-CLOUD-004) |
| --- | --- | --- |
| Class/interface | Local double class or `CL_ABAP_TESTDOUBLE` | `CL_ABAP_TESTDOUBLE` |
| Database table (ABAP SQL) | ABAP SQL test double framework | `CL_OSQL_TEST_ENVIRONMENT` |
| CDS view | CDS test double framework | `CL_CDS_TEST_ENVIRONMENT` |
| RAP BO (EML) | Transactional buffer double or EML API mock | `CL_BOTD_TXBUFDBL_BO_TEST_ENV`, `CL_BOTD_MOCKEMLAPI_BO_TEST_ENV` |
| Function module | Function module test double framework | `CL_FUNCTION_TEST_ENVIRONMENT` |
| Legacy code without seams | Test seams (`TEST-SEAM`/`TEST-INJECTION`) | Language feature, Standard ABAP only |

## 2. Learning objectives

- Write test classes with correct `RISK LEVEL` and `DURATION`.
- Structure tests with fixtures (`setup`, `teardown`, `class_setup`,
  `class_teardown`) and given-when-then.
- Replace interface dependencies with local doubles and `CL_ABAP_TESTDOUBLE`.
- Use test seams for legacy code and explain why interfaces are preferred.
- Isolate SQL and CDS reads with the test double frameworks.
- Test RAP business object consumers with BO test doubles.
- Measure coverage and use it sensibly.

## 3. Prerequisites

- [SAP-ABAP-OO-001](03-object-oriented-abap.md) (interfaces and injection).
- ADT installed ([SAP-CLOUD-TOOLING-001](../04-ABAP-Cloud/05-abap-cloud-tooling.md)).

## 4. Conceptual explanation

### 4.1 Test class anatomy

```abap
CLASS ltc_price_check DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.
```

| Addition | Values | Meaning (SRC-ABAP-003) |
| --- | --- | --- |
| `RISK LEVEL` | `HARMLESS`, `CRITICAL`, `DANGEROUS` | What the test may change in the system; system settings can forbid higher levels |
| `DURATION` | `SHORT`, `MEDIUM`, `LONG` | Expected runtime; tests exceeding the limit are aborted |

Fixture methods: `class_setup` (once, static), `setup` (before each test),
`teardown` (after each test), `class_teardown` (once, static). Test methods
are declared `FOR TESTING`. The class under test can declare the test class as
`LOCAL FRIENDS` to allow access to private members.

### 4.2 Assertions

`CL_ABAP_UNIT_ASSERT` methods include `assert_equals`, `assert_differs`,
`assert_true`, `assert_false`, `assert_initial`, `assert_not_initial`,
`assert_bound`, `assert_not_bound`, `assert_subrc`, `assert_table_contains`,
`assert_char_cp` and `fail`. Use `msg` to explain failures and `quit` to
control whether a failure stops the method.

### 4.3 Doubles for objects

- **Local double class:** implement the dependency interface in a local
  class with hard-coded answers. Simple, explicit, no framework.
- **`CL_ABAP_TESTDOUBLE`:** creates a double for an interface at runtime;
  `configure_call( double )->returning( value )` followed by the call to
  configure, and `and_expect( )->is_called_times( n )` with
  `verify_expectations( double )` for interaction checks.

> **Technical restriction:** `CL_ABAP_TESTDOUBLE` cannot double final
> classes, local classes, classes with `CREATE PRIVATE`, or classes with
> mandatory constructor parameters (per SAP documentation summarised in
> SRC-ABAP-003). Use interfaces.

### 4.4 Test seams versus interfaces

Test seams (7.50, Standard ABAP) mark a block in productive code with
`TEST-SEAM name ... END-TEST-SEAM`; a test replaces it with
`TEST-INJECTION name ... END-TEST-INJECTION`. Outside tests, the original code
runs (SRC-ABAP-003).

| Aspect | Test seams | Interfaces + injection |
| --- | --- | --- |
| Refactoring needed | None | Yes |
| Available in ABAP for Cloud Development | No (test seams are not part of the cloud language version; requires verification for your release) | Yes |
| Readability of productive code | Test artefacts inside productive code | Clean |
| Recommended for | Legacy code as a first step | All new code |

### 4.5 ABAP SQL and CDS test double frameworks

- `CL_OSQL_TEST_ENVIRONMENT=>create( i_dependency_list = ... )` redirects
  ABAP SQL access to the listed tables or views to in-memory doubles during the
  test; `insert_test_data( )` fills them; `clear_doubles( )` and `destroy( )`
  clean up.
- `CL_CDS_TEST_ENVIRONMENT=>create( i_for_entity = ... )` creates doubles for
  the dependencies of a CDS view under test, so you can test the view's own
  logic (joins, calculations, filters) with controlled data.

### 4.6 RAP BO test doubles

- **Transactional buffer double** (`CL_BOTD_TXBUFDBL_BO_TEST_ENV`): code
  under test runs real EML (`READ ENTITIES`, `MODIFY ENTITIES`) against an
  in-memory buffer of the BO; you insert instances with `insert_test_data`.
  Good for consumers that read or modify a BO.
- **EML API mock** (`CL_BOTD_MOCKEMLAPI_BO_TEST_ENV`): configure expected EML
  inputs and outputs with builders and verify calls (for example
  `is_called_times`). Good for checking that the right operations are sent.

Both are configured with
`prepare_environment_config( )->set_bdef_dependencies( ... )` and return a
double per BDEF with `get_test_double( )` (SRC-ABAP-003).

> **Unverified:** Whether SAP-delivered released BOs (for example
> `I_PURCHASEORDERTP_2`) can be doubled with these frameworks in your release
> depends on SAP enabling them; test with your BO before relying on it.

### 4.7 Coverage

Run with coverage via Ctrl+Shift+F11 or *Run As > ABAP Unit Test With... >
Coverage* (SRC-ABAP-003). ADT shows statement, branch and procedure coverage.

> **Expert judgment:** Use coverage to find untested branches, not as a
> target in itself. A team rule such as "every new public method has at least
> one test for the happy path and one for the main error" is more useful than
> a percentage.

## 5. Internal working and architecture

- Test classes live in the test include of the class (*Test Classes* tab in
  ADT) and are not part of productive loads; they do not run in production
  unless explicitly triggered, and systems can be configured to prevent
  test execution.
- The SQL and CDS test environments work by redirecting the database
  access of the code under test to temporary objects for the duration of the
  test session; this is why `destroy( )` in `class_teardown` matters.
- The `"! @testing <object>` ABAP Doc annotation creates a test relation
  between a test class and another repository object, so ADT can find and run
  tests for CDS views or behaviour definitions (SRC-ABAP-003).

## 6. Business use cases

- Safe quarterly upgrades in public cloud and BTP: tests show regressions
  in the pre-upgrade window.
- Confident refactoring of pricing or approval logic in on-premise systems.

## 7. Technical use cases

- Testing a RAP validation that reads other BOs.
- Testing a CDS view's calculated fields.
- Characterisation tests before refactoring legacy code.

## 8. Step-by-step implementation

1. Make dependencies replaceable (interfaces, injection) - see
   [SAP-ABAP-OO-001](03-object-oriented-abap.md).
2. In ADT, open the class, *Test Classes* tab, type `test` and use the code
   template to create a test class.
3. Write one test method per behaviour: given (arrange), when (act), then
   (assert).
4. Add doubles: local classes, `CL_ABAP_TESTDOUBLE`, SQL/CDS/BO environments.
5. Run with Ctrl+Shift+F10; check coverage with Ctrl+Shift+F11.
6. Add the tests to ATC/CI runs.

## 9. Code examples

### Example 1: test with local double and CL_ABAP_TESTDOUBLE

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.50+ |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Example custom objects from [SAP-ABAP-OO-001](03-object-oriented-abap.md): `ZIF_PUR_PRICE_READER`, `ZCL_PUR_PRICE_CHECK`, `ZCX_PUR_ERROR` |
| Required released APIs | `CL_ABAP_UNIT_ASSERT`, `CL_ABAP_TESTDOUBLE` (released per SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | Test include of `ZCL_PUR_PRICE_CHECK`. |
| Verification | Documentation-verified but unexecuted |

```abap
CLASS ltd_price_reader DEFINITION FINAL FOR TESTING.
  PUBLIC SECTION.
    INTERFACES zif_pur_price_reader.
    DATA price TYPE zif_pur_price_reader=>ty_price.
ENDCLASS.

CLASS ltd_price_reader IMPLEMENTATION.
  METHOD zif_pur_price_reader~get_contract_price.
    result = price.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_price_check DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.
  PRIVATE SECTION.
    DATA reader TYPE REF TO ltd_price_reader.
    DATA cut    TYPE REF TO zif_pur_price_check.
    METHODS setup.
    METHODS price_within_tolerance FOR TESTING RAISING cx_static_check.
    METHODS price_out_of_tolerance FOR TESTING.
    METHODS no_contract_with_framework FOR TESTING.
ENDCLASS.

CLASS ltc_price_check IMPLEMENTATION.
  METHOD setup.
    reader = NEW #( ).
    cut = NEW zcl_pur_price_check( price_reader = reader tolerance = '0.05' ).
  ENDMETHOD.

  METHOD price_within_tolerance.
    " given
    reader->price = '100.00'.
    " when / then: no exception expected
    cut->check( material = `MAT-1` supplier = `SUP-1` ordered_price = '104.00' ).
  ENDMETHOD.

  METHOD price_out_of_tolerance.
    reader->price = '100.00'.
    TRY.
        cut->check( material = `MAT-1` supplier = `SUP-1` ordered_price = '120.00' ).
        cl_abap_unit_assert=>fail( msg = `Exception expected for 20 % deviation` ).
      CATCH zcx_pur_error.
        " expected
    ENDTRY.
  ENDMETHOD.

  METHOD no_contract_with_framework.
    DATA(double) = CAST zif_pur_price_reader(
                     cl_abap_testdouble=>create( 'ZIF_PUR_PRICE_READER' ) ).
    " configure: any call returns an initial price
    cl_abap_testdouble=>configure_call( double )->ignore_all_parameters( )->returning( 0 ).
    double->get_contract_price( material = `` supplier = `` ).

    DATA(cut2) = NEW zcl_pur_price_check( price_reader = double ).
    TRY.
        cut2->zif_pur_price_check~check( material = `MAT-9` supplier = `SUP-9` ordered_price = 10 ).
        cl_abap_unit_assert=>fail( msg = `Exception expected when no contract exists` ).
      CATCH zcx_pur_error.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
```

> **Unverified:** `ignore_all_parameters( )` is used from memory of the
> `CL_ABAP_TESTDOUBLE` configuration API; check its availability in your
> release. Without it, configure the call with the exact parameters used in
> the test.

### Example 2: test seam in legacy code (Standard ABAP only)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, ECC (7.50+) |
| Target release | 7.50+ |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, ECC |
| Required objects | Example custom class `ZCL_PUR_LEGACY_CHECK` with method `get_supplier_block`, standard table `LFA1` (classic access) |
| Required released APIs | None (classic code) |
| Clean Core | Not ABAP Cloud (direct LFA1 access; released successor `I_SUPPLIER` per SRC-CLOUD-004) |
| Known limitations | Test seams are a transition technique; field `sperr` (posting block) shown as classic example. |
| Verification | Illustrative or pseudocode |

```abap
" Productive method
METHOD get_supplier_block.   " RETURNING VALUE(result) TYPE abap_bool
  TEST-SEAM supplier_read.
    SELECT SINGLE sperr FROM lfa1 WHERE lifnr = @supplier INTO @DATA(block).
  END-TEST-SEAM.
  result = xsdbool( block IS NOT INITIAL ).
ENDMETHOD.

" Test method
METHOD blocked_supplier.
  TEST-INJECTION supplier_read.
    block = 'X'.
  END-TEST-INJECTION.
  cl_abap_unit_assert=>assert_true( cut->get_supplier_block( supplier = '0000100001' ) ).
ENDMETHOD.
```

> **Unverified:** Using a variable declared inline inside the seam (`block`)
> from the injection and after `END-TEST-SEAM` may be rejected; declare
> `block` with `DATA` before the seam in real code.

### Example 3: ABAP SQL test double

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP 7.51+ / BTP |
| Target release | 7.51+ (requires verification), BTP |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Example custom table `ZPUR_ORDER_ITEM`, class `ZCL_PUR_SUPPLIER_STATS` with method `total_for_supplier` that selects from `ZPUR_ORDER_ITEM` |
| Required released APIs | `CL_OSQL_TEST_ENVIRONMENT`, `IF_OSQL_TEST_ENVIRONMENT` (both released per SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | Pattern follows SAP's cheat sheet example (SRC-ABAP-003). |
| Verification | Documentation-verified but unexecuted |

```abap
CLASS ltc_supplier_stats DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    CLASS-DATA sql_env TYPE REF TO if_osql_test_environment.
    DATA cut TYPE REF TO zcl_pur_supplier_stats.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS total_two_items FOR TESTING.
    METHODS total_no_items  FOR TESTING.
ENDCLASS.

CLASS ltc_supplier_stats IMPLEMENTATION.
  METHOD class_setup.
    sql_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #( ( 'ZPUR_ORDER_ITEM' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    sql_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    sql_env->clear_doubles( ).
    cut = NEW #( ).
  ENDMETHOD.

  METHOD total_two_items.
    DATA items TYPE STANDARD TABLE OF zpur_order_item WITH EMPTY KEY.
    items = VALUE #( ( order_id = '1' item_no = '10' supplier = 'S1' amount = '100' currency = 'EUR' )
                     ( order_id = '1' item_no = '20' supplier = 'S1' amount = '50'  currency = 'EUR' )
                     ( order_id = '2' item_no = '10' supplier = 'S2' amount = '999' currency = 'EUR' ) ).
    sql_env->insert_test_data( items ).

    cl_abap_unit_assert=>assert_equals( act = cut->total_for_supplier( 'S1' ) exp = 150 ).
  ENDMETHOD.

  METHOD total_no_items.
    cl_abap_unit_assert=>assert_initial( cut->total_for_supplier( 'S1' ) ).
  ENDMETHOD.
ENDCLASS.
```

### Example 4: RAP BO consumer with transactional buffer double

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA 2022+, BTP |
| Target release | Requires verification (framework availability by release) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All ABAP Cloud deployment models |
| Required objects | Example custom RAP BO `ZR_PUR_REQUEST` (fields `RequestId`, `Supplier`, `Amount`, `Status`) and class `ZCL_PUR_REQUEST_SERVICE` with method `count_open( )` that reads the BO via EML |
| Required released APIs | `CL_BOTD_TXBUFDBL_BO_TEST_ENV`, `IF_BOTD_TXBUFDBL_BO_TEST_ENV`, `IF_BOTD_TXBUFDBL_TEST_DOUBLE`, `IF_ABAP_BEHV` (all released per SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | Placeholder BO; `%control` handling as in SAP's cheat sheet. |
| Verification | Requires target-system verification |

```abap
CLASS ltc_request_service DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    CLASS-DATA txbuf_env TYPE REF TO if_botd_txbufdbl_bo_test_env.
    DATA double TYPE REF TO if_botd_txbufdbl_test_double.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS counts_only_open FOR TESTING.
ENDCLASS.

CLASS ltc_request_service IMPLEMENTATION.
  METHOD class_setup.
    txbuf_env = cl_botd_txbufdbl_bo_test_env=>create(
      environment_config = cl_botd_txbufdbl_bo_test_env=>prepare_environment_config(
        )->set_bdef_dependencies( bdef_dependencies = VALUE #( ( 'ZR_PUR_REQUEST' ) ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    txbuf_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    txbuf_env->clear_doubles( ).
    double = txbuf_env->get_test_double( 'ZR_PUR_REQUEST' ).
  ENDMETHOD.

  METHOD counts_only_open.
    DATA instances TYPE TABLE FOR CREATE zr_pur_request.
    instances = VALUE #( %control = VALUE #( RequestId = if_abap_behv=>mk-on
                                             Status    = if_abap_behv=>mk-on )
                         ( %cid = `c1` RequestId = '1' Status = 'O' )
                         ( %cid = `c2` RequestId = '2' Status = 'O' )
                         ( %cid = `c3` RequestId = '3' Status = 'C' ) ).
    double->insert_test_data( instances = instances ).

    cl_abap_unit_assert=>assert_equals( act = NEW zcl_pur_request_service( )->count_open( )
                                        exp = 2 ).
  ENDMETHOD.
ENDCLASS.
```

> **Unverified:** How `count_open( )` finds instances (by keys versus a
> query) affects whether the buffer double returns them; reading by keys via
> EML works with the buffer double as shown in SAP's example, while
> `SELECT` from the CDS view needs the CDS test double instead.

## 10. Explanation of the code

- Example 1 shows both styles: the local double is explicit and readable;
  `CL_ABAP_TESTDOUBLE` saves code when interfaces have many methods.
- Example 2 shows how seams avoid refactoring but put test hooks into
  productive code; replace them when the class is next refactored.
- Example 3 isolates the database: the test controls exactly which rows
  exist, including the "no rows" case.
- Example 4 lets EML in the code under test run against an in-memory BO.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  CUT[Code under test] -->|interface call| D1[Local double / CL_ABAP_TESTDOUBLE]
  CUT -->|ABAP SQL on table| D2[CL_OSQL_TEST_ENVIRONMENT]
  CUT -->|ABAP SQL on CDS view| D3[CL_CDS_TEST_ENVIRONMENT]
  CUT -->|EML| D4[RAP BO test doubles]
  CUT -->|CALL FUNCTION| D5[Function module test environment]
  CUT -->|legacy block| D6[TEST-SEAM / TEST-INJECTION]
```

## 12. Best practices

- One behaviour per test method; descriptive names (`price_out_of_tolerance`).
- Given-when-then structure; no logic (loops, conditions) in tests beyond
  data setup.
- `RISK LEVEL HARMLESS` and `DURATION SHORT` for unit tests; integration
  tests separately.
- Clean up environments in `class_teardown`; clear doubles in `setup`.
- Run tests in CI or with ATC before transport release.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Tests reading real database data | Flaky tests, different results per system | SQL/CDS test doubles |
| No assertion in a test | Test always passes | Assert outcome or use `fail` |
| Forgetting `destroy( )` | Side effects on other tests | `class_teardown` |
| Testing private methods directly everywhere | Brittle tests | Test through public behaviour; friends only when justified |
| Using test seams in new code | Productive code polluted; not available in ABAP Cloud | Interfaces and injection |

## 14. Anti-patterns

- "Test" classes that only call code without assertions to raise coverage.
- Huge shared fixtures that make each test depend on unrelated data.
- Tests that depend on execution order.

## 15. Performance considerations

- Keep unit tests fast; the SQL/CDS environments have setup cost, so create
  them in `class_setup` and clear in `setup` (pattern from SRC-ABAP-003).
- Separate long-running integration tests with `DURATION MEDIUM/LONG`.

## 16. Security considerations

- Never use production data in test classes; use synthetic data.
- `RISK LEVEL DANGEROUS` tests can change persistent data; restrict them
  and never run them in production.

## 17. Testing strategies

| Layer | Test type |
| --- | --- |
| Domain logic classes | Unit tests with object doubles |
| Data access (ABAP SQL) | Unit tests with SQL test doubles |
| CDS views | CDS test doubles for view logic |
| RAP behaviour | Handler tests with BO doubles; EML-level tests |
| OData service | Service consumption tests or integration tests (outside this module) |

## 18. Debugging and troubleshooting

| Problem | Check |
| --- | --- |
| Test not found | Class `FOR TESTING`, methods `FOR TESTING`, test include activated |
| Test aborted with timeout | `DURATION` too short or real I/O happening |
| Risk level not allowed | System setting for maximum risk level |
| Double not used | Dependency created internally instead of injected |

## 19. Alternatives and trade-offs

| Technique | Pros | Cons |
| --- | --- | --- |
| Local double classes | Explicit, no framework | More code for large interfaces |
| `CL_ABAP_TESTDOUBLE` | Less code, interaction checks | Limits (no final classes etc.) |
| Test seams | No refactoring | Not for ABAP Cloud; clutters code |
| SQL/CDS doubles | Real SQL executed against controlled data | Setup cost |

## 20. Real-world enterprise scenarios

> **Expert judgment:** In a fashion retail procurement landscape, a good
> starting point is to cover the pricing and tolerance checks used in purchase
> order BAdIs with unit tests, because they change often and errors are costly.
> Wrap database reads behind interfaces or use SQL doubles, and add the tests
> to the transport release checklist.

## 21. Hands-on exercises

1. Write tests for `ZCL_PUR_PRICE_CHECK` covering within tolerance, above
   tolerance, below tolerance and missing contract.
2. Use `CL_OSQL_TEST_ENVIRONMENT` to test a method that sums amounts per
   supplier.
3. Convert a test seam into constructor injection.
4. Run coverage and identify one untested branch.

## 22. Exercises with reference solutions

**Exercise 1 key points:** four test methods; local double with configurable
price; `TRY ... CATCH zcx_pur_error` for the error cases with
`cl_abap_unit_assert=>fail( )` after the call; a boundary test exactly at the
tolerance limit to document whether the limit is inclusive.

**Exercise 3 key points:** introduce `ZIF_PUR_SUPPLIER_READER`; move the
`SELECT` into `ZCL_PUR_SUPPLIER_READER_DB`; inject via constructor with a
default; replace `TEST-INJECTION` with a local double.

## 23. Interview questions and answers

1. **What do `RISK LEVEL` and `DURATION` control?** Permitted impact on the
   system and expected runtime.
2. **How do you isolate a database dependency?** ABAP SQL test double
   framework, or an interface around the data access.
3. **Test seams vs injection?** Seams avoid refactoring but are Standard ABAP
   only and clutter productive code; injection is clean and cloud-ready.
4. **What can `CL_ABAP_TESTDOUBLE` not double?** Final classes, local
   classes, `CREATE PRIVATE` classes, classes with mandatory constructor
   parameters.
5. **How do you test a CDS view?** `CL_CDS_TEST_ENVIRONMENT` with doubles for
   its data sources.
6. **How do you test code that uses EML?** RAP BO test doubles
   (transactional buffer double or EML API mock).
7. **What is `"! @testing`?** ABAP Doc annotation creating a test relation to
   another object.
8. **Is 100 % coverage a goal?** No; coverage finds gaps, it does not prove
   quality.
9. **Where do test classes live?** In the test include of the class (or in
   external test classes with test relations).
10. **What is `LOCAL FRIENDS` used for?** Giving the test class access to
    private members of the class under test.

## 24. Mastery checklist

- [ ] I write test classes with fixtures and meaningful assertions.
- [ ] I can use local doubles and `CL_ABAP_TESTDOUBLE`.
- [ ] I can use SQL and CDS test double frameworks.
- [ ] I can test EML consumers with BO doubles.
- [ ] I know when test seams are acceptable.

## 25. Related topics

- [SAP-ABAP-SYNTAX-001](01-modern-abap-syntax.md)
- [SAP-ABAP-SQL-001](02-abap-sql.md)
- [SAP-ABAP-OO-001](03-object-oriented-abap.md)
- [SAP-ABAP-CLEAN-001](05-clean-abap.md)
- [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)
- [SAP-CLOUD-RELEASED-APIS-001](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)
- [SAP-CLOUD-TOOLING-001](../04-ABAP-Cloud/05-abap-cloud-tooling.md)

## 26. Official documentation and references

- SRC-ABAP-003 ABAP Unit tests cheat sheet (frameworks and examples)
- SRC-ABAP-004 OO design patterns cheat sheet (injection techniques)
- SRC-ABAP-010 Release news (test seams 7.50)
- SRC-ABAP-011 ABAP Keyword Documentation
- SRC-CLOUD-004 Cloudification Repository (release state of test frameworks)

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for framework names and patterns (SAP cheat sheet and release data); medium for minimum releases.
- Verified against: SRC-ABAP-003, SRC-ABAP-010, SRC-CLOUD-004
- Not verified: minimum releases of `CL_ABAP_TESTDOUBLE`, SQL/CDS test frameworks and BO test doubles; test seams in ABAP for Cloud Development; `ignore_all_parameters( )`; code not executed.
