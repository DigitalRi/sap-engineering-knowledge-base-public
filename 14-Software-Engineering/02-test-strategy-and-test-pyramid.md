---
id: SAP-SWE-TEST-001
title: Test strategy and the test pyramid for SAP development
domain: SWE
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-ABAP-UNIT-001
related_topics:
  - SAP-ABAP-UNIT-001
  - SAP-RAP-TESTING-001
  - SAP-SWE-REFACTOR-001
  - SAP-SWE-REVIEW-001
  - SAP-SWE-DESIGN-001
  - SAP-DEVOPS-CICD-001
  - SAP-DEVOPS-TRANSPORT-001
  - SAP-SEC-AUTH-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
minimum_release: "ABAP Unit: all current releases; ABAP SQL and CDS test double frameworks: release-dependent (see SAP-ABAP-UNIT-001)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 12
tags: [testing, test-strategy, test-pyramid, abap-unit, test-doubles, cds-test-environment, osql-test-environment, rap-testing, integration-testing, regression-testing, test-data, characterization-tests, fiori-testing]
aliases: [SAP test strategy, ABAP test pyramid, testing in S/4HANA projects]
sources: [SRC-ABAP-003, SRC-CDS-014, SRC-CC-002, SRC-DEVOPS-017, SRC-DEVOPS-006]
---

# Test strategy and the test pyramid for SAP development

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 12 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | High - SAP projects spend a large share of effort in manual testing; teams that automate the lower layers ship faster and upgrade with less risk. |
| Future relevance | High - Clean Core, frequent upgrades and AI-generated code all depend on automated regression safety. |
| Clean Core relevance | Not applicable directly, but automated tests are what make Clean Core refactoring and upgrades affordable. |
| Products and releases | ABAP Unit on all current ABAP platforms; CDS and ABAP SQL test doubles; RAP test doubles; CAP and Fiori tooling on SAP Business AI Platform (formerly SAP BTP) |
| Deployment models | On-premise, private cloud, public cloud, ABAP environment, Cloud Foundry |

## 1. Executive summary

A **test strategy** says which risks you test, at which level, with which tools, by whom, and when in the transport path. The **test pyramid** is the heuristic behind it: many fast, isolated tests at the bottom; fewer, slower integration tests in the middle; very few end-to-end tests at the top. Typical SAP projects invert it - weeks of manual end-to-end tests in QAS, almost no unit tests - and pay for it at every upgrade.

For ABAP the pyramid maps as follows:

| Level | What is tested | SAP tools | Runs where | Speed |
| --- | --- | --- | --- | --- |
| Unit | One class or method, dependencies doubled | ABAP Unit, `CL_ABAP_TESTDOUBLE`, local doubles, test seams (legacy) | DEV, on every change | Milliseconds |
| Component | CDS view logic, ABAP SQL, RAP handlers, BO behaviour with doubled persistence | `CL_CDS_TEST_ENVIRONMENT`, `CL_OSQL_TEST_ENVIRONMENT`, RAP transactional buffer doubles | DEV, on every change | Seconds |
| Integration | Real database, real customizing, released APIs, interfaces to other systems | ABAP Unit with risk level, OData tests, interface test runs | QAS / test client | Minutes |
| End-to-end / business process | Business process across apps and systems | Manual test cases, automated UI tests, test management in SAP Cloud ALM | QAS / pre-production | Hours |
| Non-functional | Performance, security, authorization | SQL trace, load tests, ATC/CVA, role tests | QAS / dedicated | Varies |

The mechanics of ABAP Unit and test doubles are in [SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md) and RAP-specific testing in [SAP-RAP-TESTING-001](../06-RAP/10-rap-testing.md). This module is about **strategy**: what to test where, how to make legacy code testable, how to manage test data, how tests become gates in transports and pipelines, and how to argue for the investment.

> **Expert judgment:** In SAP custom development, the highest return comes from component tests of CDS views and business rules with test doubles. They catch most regressions caused by upgrades and data model changes, and they run in seconds without fragile test data.

## 2. Learning objectives

1. Explain the test pyramid and the risks of the inverted "ice-cream cone" in SAP projects.
2. Map test levels to SAP tools and to landscape stages (DEV, QAS, PRD).
3. Design testable ABAP: dependencies behind interfaces, database access behind readers, side effects isolated.
4. Choose between test doubles, test seams and real data for each test.
5. Build a test data strategy: builders, synthetic data, no production copies in DEV.
6. Write characterization tests before refactoring legacy code.
7. Define coverage targets that make sense (new code vs legacy).
8. Define quality gates for transport release and CI.

## 3. Prerequisites

- [SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md) - ABAP Unit syntax, assertions, test doubles.
- Helpful: [SAP-ABAP-OO-001](../02-Modern-ABAP/03-object-oriented-abap.md) and [SAP-SWE-DESIGN-001](01-design-principles-and-modularisation.md).

## 4. Conceptual explanation

### 4.1 Why the pyramid

Each layer up adds realism and cost: more setup, more data, more flakiness, slower feedback. A failing unit test points to one method; a failing end-to-end test points to "somewhere in order-to-cash". The pyramid does not say "no end-to-end tests" - it says **test each rule at the lowest level that can prove it**, and use higher levels to prove the wiring.

### 4.2 The SAP-specific inversion

Common reasons SAP teams invert the pyramid:

- legacy code with `SELECT` statements, `CALL FUNCTION` and global state everywhere, so isolated tests seem impossible;
- business logic hidden in user exits and BAdIs that are hard to call directly;
- the belief that "the data is the test" - only production-like data can show errors;
- test responsibility delegated to key users in QAS.

The answers: refactor towards seams (section 4.5 and [SAP-SWE-REFACTOR-001](04-refactoring-legacy-abap.md)), extract BAdI logic into classes that the BAdI implementation calls, and use CDS and SQL test doubles to supply exactly the data a rule needs.

### 4.3 What to test at which level

| Risk | Lowest sensible level |
| --- | --- |
| Calculation or decision rule (price tolerance, size-curve split, ATP rule) | Unit |
| CDS view logic (joins, CASE, associations, aggregations) | Component (CDS test double) |
| SQL in classes (filters, ranges, FOR ALL ENTRIES) | Component (ABAP SQL test double) |
| RAP validation, determination, action, authorization | Component (RAP handler tests with buffer doubles) |
| Released API consumption contract | Integration (in a system with the API) |
| Customizing-dependent behaviour | Integration (QAS with representative customizing) |
| IBP or CDC extraction end to end | Integration / end-to-end |
| Fiori UI flow | Few automated UI tests plus manual exploratory tests |
| Authorization and roles | Unit for decision logic; integration with persona users |
| Performance | Component for SQL shape; dedicated test with volume data |

### 4.4 Test doubles in ABAP

| Technique | Use for | Note |
| --- | --- | --- |
| Interface + local double class | Own dependencies (readers, services, clocks) | Most readable; preferred |
| `CL_ABAP_TESTDOUBLE` | Generating doubles for interfaces | Less code for simple stubs |
| `CL_OSQL_TEST_ENVIRONMENT` | ABAP SQL statements in the code under test | Redirects tables/views to doubles |
| `CL_CDS_TEST_ENVIRONMENT` | CDS view logic | Doubles the view's data sources |
| RAP transactional buffer / EML API doubles | Code that uses EML on RAP BOs | See SAP-RAP-TESTING-001 |
| Test seams (`TEST-SEAM` / `TEST-INJECTION`) | Legacy code you cannot restructure yet | Standard ABAP only; temporary |

Details and examples: [SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md) and the SAP ABAP Unit cheat sheet (SRC-ABAP-003, SRC-CDS-014).

### 4.5 Designing for testability

Testable ABAP has the same shape as good ABAP:

1. **Separate decisions from effects.** A method that decides (pure logic) is trivial to test; a method that reads, decides and writes is not.
2. **Hide data access behind readers** (`zif_..._reader`) so tests inject data.
3. **Inject time, user and configuration** instead of reading `sy-datum`, `sy-uname` or customizing directly in the rule.
4. **Thin BAdI implementations, user exits and RAP handlers** that delegate to testable classes.
5. **Avoid static state** (static attributes, singletons with state) or provide a reset for tests.

### 4.6 Test data strategy

- **Synthetic first:** builders create exactly the records a test needs (example 9.2).
- **Doubles for SQL and CDS:** insert test data into doubles, never rely on DEV database content.
- **Representative QAS data:** for integration tests, keep a documented, refreshed data set (anonymised if derived from production).
- **No production data in DEV** without an approved anonymisation process (see [SAP-SEC-SECRETS-001](../16-Security/05-secrets-privacy-and-audit-logging.md)).

### 4.7 Coverage

Coverage measures executed code, not correctness. Use it as a **floor for new and changed code** (for example statement coverage above an agreed value on changed classes) and as a **trend** for legacy. Never set a blanket coverage gate on a legacy package; it blocks urgent fixes and encourages assert-free tests.

### 4.8 Tests in the transport path

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    DEV[DEV: unit + component tests on every change] --> REL[Transport release: ATC + ABAP Unit gate]
    REL --> QAS[QAS: integration + regression + E2E sample]
    QAS --> UAT[User acceptance tests]
    UAT --> PRD[PRD: smoke tests after import]
```

ATC can run ABAP Unit as part of its checks so that release is blocked on failing tests (see [SAP-DEVOPS-CICD-001](../15-DevOps/04-ci-cd-for-abap.md) and SAP's ATC governance recommendations, SRC-CC-002). In Git-based setups, pipelines can run ABAP Unit after pulling a commit into a test system (for example the Piper gCTS scenario quality checks, SRC-DEVOPS-006 - note the Piper archive status).

### 4.9 Fiori and CAP

For SAP Fiori and CAP, the JavaScript ecosystem provides unit and integration test tooling; SAP's CAP documentation references a tutorial for automated system tests of CAP applications with wdi5 in a CI/CD pipeline (SRC-DEVOPS-017). Keep UI tests few and focused on critical flows.

> **Unverified:** The current recommended SAP tooling for automated end-to-end tests of S/4HANA business processes (for example test automation in SAP Cloud ALM or partner solutions) was not verified in this session.

## 5. Internal working and architecture

ABAP Unit test classes are local classes with `FOR TESTING`, executed by the ABAP Unit runner in the same system. **Risk levels** (`HARMLESS`, `DANGEROUS`, `CRITICAL`) and **durations** (`SHORT`, `MEDIUM`, `LONG`) let systems refuse tests that could change persistent data or run too long. Test doubles for ABAP SQL and CDS work by redirecting statements of the code under test to temporary double tables during the test run, so tests are isolated from real data.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
    subgraph Test run
      TC[Test class] --> CUT[Code under test]
      CUT -->|SELECT on ZI_View| ENV[CDS/OSQL test environment]
      ENV --> DBL[(Double tables with test data)]
      CUT -->|interface call| STUB[Local double]
    end
```

## 6. Business use cases

- **Upgrade safety:** before an S/4HANA upgrade, component tests of custom CDS views and pricing logic run in the upgraded sandbox within minutes.
- **Retail allocation rules:** size-curve split and rounding rules for generic articles are covered by unit tests with dozens of edge cases.
- **IBP integration:** CDS extraction views have component tests for delta-relevant fields and filters; an integration test runs one extraction in QAS.
- **Purchasing approvals:** RAP validations for release thresholds are tested with handler tests.

## 7. Technical use cases

- Regression tests for CDS view changes (new join, changed CASE).
- Tests for authorization decisions (see [SAP-SEC-AUTH-001](../16-Security/01-authorization-concept.md)).
- Characterization tests before refactoring legacy function modules.
- Smoke tests after transport import.

## 8. Step-by-step implementation

### 8.1 Introduce a test strategy in an existing team

1. **Inventory risk:** list the custom objects with the most incidents or business impact.
2. **Agree the levels** (table in section 4.3) and the tools allowed.
3. **Set the rule for new code:** every new class with logic has unit tests; every new CDS view with logic has a component test.
4. **Set the rule for changed legacy code:** characterization test first, then change (see [SAP-SWE-REFACTOR-001](04-refactoring-legacy-abap.md)).
5. **Gate:** ABAP Unit runs with ATC at transport release; failures block.
6. **Integration suite:** define a small automated or scripted regression set in QAS per process.
7. **Measure:** test count, failing tests, defects found per level, escaped defects.
8. **Review quarterly** and adjust.

### 8.2 Write a component test for a CDS view

1. Identify the view's data sources.
2. Create the CDS test environment for the view under test in `CLASS_SETUP`.
3. In each test, insert minimal data for the sources, select from the view, assert.
4. Clear doubles between tests; destroy the environment in `CLASS_TEARDOWN`.

## 9. Code examples

### 9.1 Component test of a CDS view with the CDS test double framework

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP Business AI Platform ABAP environment |
| Target release | S/4HANA 2022+ or ABAP environment (framework exists in earlier releases; verify) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud, ABAP environment |
| Required objects | View entity `ZI_StoreReplenishment` selecting from `ZSTORE_STOCK` and `ZSTORE_TARGET`; field `ReplenishQty` = target minus stock if positive, else 0 |
| Required released APIs | `CL_CDS_TEST_ENVIRONMENT`, `IF_CDS_TEST_ENVIRONMENT`, `CL_ABAP_UNIT_ASSERT` |
| Clean Core | Level A |
| Known limitations | Method names as commonly documented (SRC-ABAP-003, SRC-CDS-014); confirm signatures in your system |
| Verification | Requires target-system verification |

```abap
CLASS ltc_store_replenishment DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    CLASS-DATA env TYPE REF TO if_cds_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS below_target_gives_difference FOR TESTING.
    METHODS above_target_gives_zero       FOR TESTING.
ENDCLASS.

CLASS ltc_store_replenishment IMPLEMENTATION.
  METHOD class_setup.
    env = cl_cds_test_environment=>create( i_for_entity = 'ZI_STOREREPLENISHMENT' ).
  ENDMETHOD.

  METHOD class_teardown.
    env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    env->clear_doubles( ).
  ENDMETHOD.

  METHOD below_target_gives_difference.
    DATA stock  TYPE STANDARD TABLE OF zstore_stock  WITH EMPTY KEY.
    DATA target TYPE STANDARD TABLE OF zstore_target WITH EMPTY KEY.
    stock  = VALUE #( ( store = 'S001' article = 'A-100' quantity = 4 ) ).
    target = VALUE #( ( store = 'S001' article = 'A-100' quantity = 10 ) ).
    env->insert_test_data( i_data = stock ).
    env->insert_test_data( i_data = target ).

    SELECT SINGLE ReplenishQty FROM zi_storereplenishment
      WHERE Store = 'S001' AND Article = 'A-100'
      INTO @DATA(qty).

    cl_abap_unit_assert=>assert_equals( act = qty exp = 6 ).
  ENDMETHOD.

  METHOD above_target_gives_zero.
    DATA stock  TYPE STANDARD TABLE OF zstore_stock  WITH EMPTY KEY.
    DATA target TYPE STANDARD TABLE OF zstore_target WITH EMPTY KEY.
    stock  = VALUE #( ( store = 'S001' article = 'A-100' quantity = 12 ) ).
    target = VALUE #( ( store = 'S001' article = 'A-100' quantity = 10 ) ).
    env->insert_test_data( i_data = stock ).
    env->insert_test_data( i_data = target ).

    SELECT SINGLE ReplenishQty FROM zi_storereplenishment
      WHERE Store = 'S001' AND Article = 'A-100'
      INTO @DATA(qty).

    cl_abap_unit_assert=>assert_equals( act = qty exp = 0 ).
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Test data builder for readable tests

| Attribute | Value |
| --- | --- |
| SAP product | Any ABAP system |
| Target release | 7.40 SP08+ syntax |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | All |
| Required objects | Structure type `ZS_PO_ITEM` (fields `ITEM`, `MATERIAL`, `QUANTITY`, `NET_PRICE`, `PLANT`) |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Local test helper; extend per domain |
| Verification | Illustrative or pseudocode |

```abap
CLASS ltd_po_item_builder DEFINITION FOR TESTING.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS with_quantity IMPORTING value TYPE zs_po_item-quantity
                          RETURNING VALUE(self) TYPE REF TO ltd_po_item_builder.
    METHODS with_price    IMPORTING value TYPE zs_po_item-net_price
                          RETURNING VALUE(self) TYPE REF TO ltd_po_item_builder.
    METHODS build         RETURNING VALUE(result) TYPE zs_po_item.
  PRIVATE SECTION.
    DATA item TYPE zs_po_item.
ENDCLASS.

CLASS ltd_po_item_builder IMPLEMENTATION.
  METHOD constructor.
    " sensible defaults: tests override only what matters to them
    item = VALUE #( item = '00010' material = 'A-100' quantity = 1 net_price = '10.00' plant = 'P001' ).
  ENDMETHOD.
  METHOD with_quantity.
    item-quantity = value.
    self = me.
  ENDMETHOD.
  METHOD with_price.
    item-net_price = value.
    self = me.
  ENDMETHOD.
  METHOD build.
    result = item.
  ENDMETHOD.
ENDCLASS.

" In a test:
" DATA(item) = NEW ltd_po_item_builder( )->with_quantity( 500 )->with_price( '9.50' )->build( ).
```

### 9.3 Characterization test for legacy logic (golden master)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or private cloud, SAP ECC |
| Target release | Any release with ABAP Unit |
| ABAP language version | Standard ABAP |
| Deployment model | On-premise, Private Cloud |
| Required objects | Legacy function module `Z_CALC_SEASON_DISCOUNT` (synthetic) with importing `IV_SEASON`, `IV_AMOUNT`, exporting `EV_DISCOUNT` |
| Required released APIs | None |
| Clean Core | Level C/D (legacy code under test) |
| Known limitations | Records current behaviour, including possible bugs; table of cases must be generated from observed outputs |
| Verification | Illustrative or pseudocode |

```abap
CLASS ltc_season_discount_golden DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_case,
             season   TYPE c LENGTH 4,
             amount   TYPE p LENGTH 15 DECIMALS 2,
             expected TYPE p LENGTH 15 DECIMALS 2,
           END OF ty_case.
    METHODS current_behaviour_is_kept FOR TESTING.
ENDCLASS.

CLASS ltc_season_discount_golden IMPLEMENTATION.
  METHOD current_behaviour_is_kept.
    " Expected values were recorded from the current implementation before refactoring
    DATA(cases) = VALUE STANDARD TABLE OF ty_case WITH EMPTY KEY(
      ( season = 'SS27' amount = '100.00'  expected = '10.00' )
      ( season = 'SS27' amount = '0.00'    expected = '0.00' )
      ( season = 'AW27' amount = '999.99'  expected = '150.00' )   " cap observed
      ( season = 'XXXX' amount = '100.00'  expected = '0.00' ) ).  " unknown season

    LOOP AT cases INTO DATA(case).
      DATA discount TYPE p LENGTH 15 DECIMALS 2.
      CALL FUNCTION 'Z_CALC_SEASON_DISCOUNT'
        EXPORTING iv_season   = case-season
                  iv_amount   = case-amount
        IMPORTING ev_discount = discount.
      cl_abap_unit_assert=>assert_equals(
        act = discount exp = case-expected
        msg = |Season { case-season } amount { case-amount }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

Example 9.1 is a component test of view logic: the test environment replaces the view's data sources with doubles, so the test controls every input row and asserts the derived field. Two tests cover both branches of the calculation; one class-level environment keeps the run fast. Example 9.2 shows the builder pattern: tests state only what matters (quantity 500), and defaults keep them short; when the structure gets a new mandatory field, only the builder changes. Example 9.3 is a safety net for legacy code: it does not judge whether the current behaviour is right; it records it, so refactoring can prove "no change". Bugs found while recording go into the backlog, not silently into the expected values.

## 11. Diagrams

### 11.1 Target pyramid versus typical SAP ice-cream cone

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
    subgraph Target
      direction TB
      E1[Few end-to-end tests]
      I1[Some integration tests in QAS]
      C1[Many component tests: CDS, SQL, RAP]
      U1[Many unit tests]
      E1 --- I1 --- C1 --- U1
    end
    subgraph Typical SAP project
      direction TB
      M2[Weeks of manual E2E tests in QAS]
      I2[Some interface tests]
      U2[Almost no unit tests]
      M2 --- I2 --- U2
    end
```

### 11.2 Choosing the test level

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    R[Rule or behaviour to test] --> Q1{Pure logic in a class?}
    Q1 -->|Yes| UNIT[Unit test]
    Q1 -->|No| Q2{Logic in CDS or SQL?}
    Q2 -->|Yes| COMP[Component test with CDS/OSQL doubles]
    Q2 -->|No| Q3{RAP BO behaviour?}
    Q3 -->|Yes| RAPT[RAP handler test]
    Q3 -->|No| Q4{Depends on customizing / other system?}
    Q4 -->|Yes| INT[Integration test in QAS]
    Q4 -->|No| REF[Refactor to expose logic, then unit test]
```

## 12. Best practices

1. **Test behaviour, not implementation:** assert outcomes, not internal calls, unless the call is the behaviour.
2. **One reason to fail per test;** name tests after the behaviour (`below_target_gives_difference`).
3. **Fast by default:** `DURATION SHORT RISK LEVEL HARMLESS` for unit and component tests.
4. **No dependency on database content, date, user or client** in unit and component tests.
5. **Test edge cases** that matter in SAP: zero quantities, units of measure, currencies with decimals, empty ranges, initial dates, multiple plants.
6. **Write the characterization test before touching legacy code.**
7. **Keep integration tests few, documented and owned.**
8. **Run tests at transport release** and in pipelines.
9. **Treat tests as production code:** reviewed, clean, maintained.

## 13. Common mistakes

- Tests that read real tables in DEV and fail after a client refresh.
- Tests without assertions (coverage without verification).
- Testing private methods by making them public instead of testing via public behaviour.
- Huge `SETUP` methods shared by unrelated tests.
- Doubling everything, including simple value objects, which makes tests brittle.
- Assuming that green unit tests mean the BAdI is registered and called - wiring needs an integration test.

## 14. Anti-patterns

| Anti-pattern | Better |
| --- | --- |
| "Test client with special data that nobody may touch" as the only test basis | Doubles for unit/component tests; documented QAS data for integration |
| Coverage gate on legacy packages | Gate on changed code; trend on legacy |
| Mega end-to-end test scripts as regression suite | Pyramid: rules at low levels, few critical E2E flows |
| Test seams as permanent design | Refactor to interfaces over time |

## 15. Performance considerations

Create test environments once per class (`CLASS_SETUP`) and clear doubles per test; creating them per test slows runs. Keep test data minimal. Separate long-running tests with `DURATION LONG` so fast gates stay fast. Performance tests of SQL belong in dedicated runs with realistic volumes, not in unit tests.

## 16. Security considerations

- Unit tests must never change persistent business data; respect risk levels.
- Do not put real personal data into test classes or test data builders.
- Test authorization decisions explicitly (allowed and denied paths), see [SAP-SEC-AUTH-001](../16-Security/01-authorization-concept.md).
- Add negative tests with malicious input for code that uses dynamic constructs (see [SAP-SEC-CODING-001](../16-Security/02-secure-abap-coding.md)).

## 17. Testing strategies

This module is the testing strategy; a compact policy template:

```text
Scope:            custom packages Z_RETAIL_*, Z_PUR_*, Z_IBP_*
Unit/component:   mandatory for new classes and CDS views with logic; run at transport release
Legacy changes:   characterization test before change
Integration:      per process, scripted, in QAS client 200; owner per process
E2E:              5 critical flows per release train; manual + automated where stable
Non-functional:   SQL trace review for changed SELECTs; ATC/CVA security checks; persona role tests
Gate:             ATC prio 1/2 = 0 (or exempted), ABAP Unit failures = 0
Metrics:          tests per package, failures, escaped defects, time to feedback
```

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Action |
| --- | --- | --- |
| Test passes locally, fails in pipeline | Dependency on user, date, client or data | Inject them; use doubles |
| CDS test returns nothing | Data inserted for the wrong source or key fields missing | Check dependency list of the test environment |
| Tests interfere with each other | Doubles not cleared; static state | `clear_doubles` in `SETUP`; reset statics |
| Test run refused | Risk level or duration exceeds system settings | Adjust classification honestly or split test |

## 19. Alternatives and trade-offs

| Approach | Pro | Con |
| --- | --- | --- |
| Manual testing only | No upfront investment | Slow, expensive at every upgrade, inconsistent |
| Unit/component automation | Fast, precise, upgrade-proof | Requires testable design and skills |
| UI automation heavy | Business-like | Brittle, slow, expensive to maintain |
| Test seams in legacy | Quick start | Couples test to implementation; Standard ABAP only |

## 20. Real-world enterprise scenarios

**Upgrade to a new S/4HANA release.** A retailer had 400 custom CDS views, 60 with non-trivial logic. The team wrote component tests for those 60 over two release trains. In the upgrade sandbox, tests found three changed behaviours caused by modified standard views within the first day, instead of during the business test weeks.

**Purchasing approval rework.** Before replacing a 2,000-line legacy function module with a RAP BO, the team recorded 120 characterization cases from production-like inputs (anonymised), then implemented RAP validations with handler tests and used the golden master to prove equal results.

**IBP extraction.** CDC-enabled extraction views got component tests for filter conditions and delta-relevant fields; one integration test per release runs an extraction into the IBP test tenant.

## 21. Hands-on exercises

1. Pick one custom CDS view with a `CASE` expression and write example 9.1-style tests for each branch.
2. Write a builder for a structure your team uses often.
3. Record a golden master for a legacy function module with at least ten cases.
4. Draft a test policy for your team using the template in section 17.

## 22. Exercises with reference solutions

**Exercise 1.** A pricing BAdI implementation reads customizing, calculates a surcharge and writes a log. How do you test the calculation?

*Solution:* Extract the calculation into a class with an interface for the customizing reader; the BAdI method becomes a thin delegate. Unit-test the class with a double reader; test the wiring once in an integration test.

**Exercise 2.** Your manager wants 80 % coverage on all Z code by next quarter. Respond.

*Solution:* Propose coverage floors for new and changed code, plus characterization tests for high-risk legacy objects, and track legacy coverage as a trend. A blanket target on legacy produces assert-free tests and blocks urgent fixes.

**Exercise 3.** A test fails every first day of the month. Likely cause?

*Solution:* The code reads the system date (or the test computes expectations from it). Inject a clock or date provider and fix the date in the test.

## 23. Interview questions and answers

1. **What is the test pyramid?** A heuristic: many fast isolated tests, fewer integration tests, very few end-to-end tests.
2. **How does it map to ABAP?** Unit tests with doubles, component tests for CDS/SQL/RAP with test double frameworks, integration tests in QAS, few E2E tests.
3. **How do you test a CDS view?** With the CDS test double framework: double the data sources, insert test data, select from the view, assert.
4. **What is a characterization test?** A test that records current behaviour of legacy code to protect it during refactoring.
5. **Test seams or interfaces?** Interfaces for new and refactored code; seams as a temporary aid in legacy Standard ABAP.
6. **How do you avoid flaky tests?** No dependency on database content, date, user, client or order; isolated doubles; clear state.
7. **Where do tests run in the transport path?** Unit/component in DEV at release (with ATC), integration and E2E in QAS, smoke tests after import into PRD.
8. **What is wrong with coverage targets on legacy?** They encourage meaningless tests and block fixes; use floors for new code.
9. **How do you test authorization logic?** Inject the authorization checker and test allowed and denied paths; test roles with persona users separately.
10. **What are ABAP Unit risk levels for?** To prevent tests that could change persistent data or system settings from running where not allowed.
11. **How do you test BAdI logic?** Keep the BAdI implementation thin and test the delegated class.
12. **What is the business case for automated tests in SAP?** Faster, cheaper regression at upgrades and changes, fewer escaped defects, enabling Clean Core refactoring.

## 24. Mastery checklist

- [ ] I can explain and draw the pyramid for my project.
- [ ] I can write component tests for CDS views.
- [ ] I can design code for testability.
- [ ] I can write a characterization test.
- [ ] I can define a team test policy with gates and metrics.

## 25. Related topics

- [SAP-ABAP-UNIT-001 - ABAP Unit and test doubles](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md)
- [SAP-RAP-TESTING-001 - Testing RAP business objects](../06-RAP/10-rap-testing.md)
- [SAP-SWE-REFACTOR-001 - Refactoring legacy ABAP](04-refactoring-legacy-abap.md)
- [SAP-SWE-REVIEW-001 - Code review and static analysis](03-code-review-and-static-analysis.md)
- [SAP-SWE-DESIGN-001 - Design principles and modularisation](01-design-principles-and-modularisation.md)
- [SAP-DEVOPS-CICD-001 - CI/CD for ABAP](../15-DevOps/04-ci-cd-for-abap.md)
- [SAP-DEVOPS-TRANSPORT-001 - Transport management](../15-DevOps/01-transport-management.md)

## 26. Official documentation and references

- SRC-ABAP-003 - ABAP cheat sheet: ABAP Unit Tests
- SRC-CDS-014 - ABAP Unit cheat sheet (CDS test doubles)
- SRC-CC-002 - ATC recommendations for governance of Clean Core ABAP
- SRC-DEVOPS-006 - Piper gCTS scenario (quality checks after deploy)
- SRC-DEVOPS-017 - CAP CI/CD guide (system tests with wdi5)

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for the strategy; medium for exact test-double method signatures (documented in the linked module) |
| Verified against | SRC-ABAP-003, SRC-CDS-014 (via SAP-ABAP-UNIT-001), SRC-CC-002, SRC-DEVOPS-006, SRC-DEVOPS-017 |
| Not verified | `CL_CDS_TEST_ENVIRONMENT` method signatures in example 9.1 for every release; current SAP tooling for automated business process tests; the pyramid literature was not re-read in this session. No code was executed. |
