---
id: SAP-RAP-TESTING-001
title: Testing RAP business objects with ABAP Unit and test doubles
domain: RAP
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-EML-001
related_topics:
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-MANAGED-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-DRAFT-001
  - SAP-RAP-EML-001
  - SAP-RAP-UNMANAGED-001
  - SAP-RAP-EVENTS-001
  - SAP-RAP-ODATA-001
  - SAP-RAP-PROJECTS-001
  - SAP-SWE-TEST-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "RAP BO test doubles: availability per on-premise release requires verification; assume S/4HANA 2023+ or BTP ABAP environment"
clean_core_status: level_a
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 8
tags: [rap, abap-unit, test-double, transactional-buffer-double, mock-eml, cds-test-double, osql-test-double, event-test-double, tdd, testing]
aliases: [RAP unit tests, RAP BO test double, CL_BOTD_TXBUFDBL_BO_TEST_ENV, CL_BOTD_MOCKEMLAPI_BO_TEST_ENV, CL_RAP_EVENT_TEST_ENVIRONMENT]
sources: [SRC-RAP-008, SRC-RAP-015, SRC-RAP-017, SRC-RAP-021, SRC-RAP-002, SRC-RAP-010]
---

# Testing RAP business objects with ABAP Unit and test doubles

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | Medium-high - automated tests are expected in ABAP Cloud projects and are a quality gate in many CI setups. |
| Future relevance | High - SAP keeps extending the RAP test double frameworks. |
| Clean Core relevance | Level A - all frameworks named here are part of ABAP Cloud test tooling per SAP documentation. |
| Products and releases | S/4HANA 2023+ (verify per release), S/4HANA Cloud Public Edition, BTP ABAP environment |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

RAP business objects are tested with **ABAP Unit**. SAP's RAP development
guide (SRC-RAP-008) describes four test double frameworks that remove the
dependencies a BO test would otherwise have:

| Framework | Entry class (per SRC-RAP-008, SRC-RAP-017) | What it replaces |
| --- | --- | --- |
| ABAP SQL test double | `CL_OSQL_TEST_ENVIRONMENT` | Database tables and views read with ABAP SQL |
| CDS test double | `CL_CDS_TEST_ENVIRONMENT` | Dependencies of a CDS view under test |
| RAP BO test double - transactional buffer double | `CL_BOTD_TXBUFDBL_BO_TEST_ENV` | The BO's transactional buffer for EML calls |
| RAP BO test double - mocked EML API | `CL_BOTD_MOCKEMLAPI_BO_TEST_ENV` | EML calls to a BO: you configure responses |
| RAP event test double | `CL_RAP_EVENT_TEST_ENVIRONMENT` | Event consumption: captures raised events |

Two test styles complement each other:

1. **Handler (unit) tests** call a handler method directly - for example a
   validation, action or feature control method - with the BO's own buffer
   replaced by the transactional buffer double. Fast and isolated.
2. **EML (integration) tests** call the BO through EML like a consumer,
   including `COMMIT ENTITIES`, and check results, messages and raised
   events. Slower, closer to reality.

The PRA reference BO has a complete test class:
[`zbp_r_pra_request.testclasses.abap`](../30-Code-Examples/rap/zbp_r_pra_request.testclasses.abap).

## 2. Learning objectives

- Set up handler tests with `FRIENDS`, `DEFINITION DEFERRED FOR TESTING`
  and `CREATE OBJECT ... FOR TESTING`.
- Use the derived types of RAP (`TABLE FOR ACTION IMPORT`, `RESPONSE FOR
  FAILED EARLY` and so on) in test code.
- Isolate a BO from its own buffer and database with the transactional
  buffer double, and from other BOs with the mocked EML API.
- Isolate reads of released views with the SQL test double.
- Verify business events with the event test double.
- Decide what to test at which level and how to keep tests independent.

## 3. Prerequisites

- ABAP Unit basics (test classes, `setup`/`teardown`, `CL_ABAP_UNIT_ASSERT`,
  risk level and duration).
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md) and
  [SAP-RAP-EML-001](05-eml.md).

## 4. Conceptual explanation

### 4.1 What to test

| Behavior element | Recommended test level |
| --- | --- |
| Validations | Handler test: prepare buffer data, call the method, check `failed` and `reported` |
| Determinations | Handler test, then read the buffer double to check changed fields |
| Actions | Handler test for logic; EML test for the full flow incl. feature control and authorization |
| Feature control | Handler test of `get_instance_features` / `get_global_features` |
| Authorization | Handler test with authorization checks isolated (see section 16) |
| Save sequence (additional/unmanaged save) | EML test with commit, database replaced by SQL test double where possible |
| Events | EML test with commit and the event test double |
| CDS views | CDS test double tests of the view logic |
| UI / OData | Outside ABAP Unit (Fiori tools test frameworks or API tests) |

### 4.2 Accessing local handler classes

Handlers are local classes in the behavior pool's *Local Types* include and
cannot be instantiated from outside. The pattern from SAP's test guide
(SRC-RAP-008):

1. Declare the test class early: `CLASS ltc_request_handler DEFINITION
   DEFERRED FOR TESTING.`
2. Make the handler a friend: `CLASS lhc_request DEFINITION INHERITING FROM
   cl_abap_behavior_handler FRIENDS ltc_request_handler.`
3. In the test class, create the handler with `CREATE OBJECT cut FOR
   TESTING.` (handlers have no public constructor).
4. Call the handler methods with the derived types they expect.

### 4.3 The `@testing` annotation

An ABAP Doc comment `"! @testing BDEF:ZR_PRA_REQUEST` above the test class
links the test class to the BDEF, so that ADT runs it when you run tests
for the BDEF. This pattern appears in SAP's samples; treat details of the
supported targets as *requires verification* for your release.

### 4.4 Transactional buffer double

The transactional buffer double replaces the BO's buffer for EML calls made
in the test session. The handler under test reads with `READ ENTITIES ...
IN LOCAL MODE`; instead of reaching the real buffer and database, it reads
the data that the test inserted into the double (`insert_test_data`). After
the call, the test can read the double to see what the handler changed.

Setup steps used in the reference test (SRC-RAP-017):

1. `cl_botd_txbufdbl_bo_test_env=>create( )` with an environment
   configuration that lists the BDEF dependencies.
2. `get_test_double( 'ZR_PRA_REQUEST' )` returns the double for that BO.
3. `insert_test_data( )` with a `TABLE FOR CREATE` table including
   `%control`.
4. `clear_doubles( )` in `setup`; `destroy( )` in `class_teardown`.

### 4.5 Mocked EML API

When your code under test calls **another** BO with EML (for example the
PRA handler creating a purchase requisition), you do not want that BO to
run. The mocked EML API double lets you configure, per EML call pattern,
the response that the call returns (`mapped`, `failed`, `reported`,
`result`), and afterwards verify that the call was made with the expected
input. SRC-RAP-017 describes builder classes for the configuration and the
methods `configure_call` and `verify`.

> **Unverified:** The exact builder class names and method signatures of the
> mocked EML API were read only in part. Check the ABAP Unit cheat sheet
> (SRC-RAP-017) and the class documentation in your system before coding.

### 4.6 SQL and CDS test doubles

Validations often read released views (for example `I_CompanyCode` in the
PRA BO). `CL_OSQL_TEST_ENVIRONMENT` redirects ABAP SQL reads of the listed
objects to test data. `CL_CDS_TEST_ENVIRONMENT` tests a CDS view's own
logic by replacing its data sources.

### 4.7 Event test double

`CL_RAP_EVENT_TEST_ENVIRONMENT` records events raised during the test. The
test can check how often an event was raised and with which payload. The
reference test uses `is_raised_times( 1 )` style checks (SRC-RAP-008,
SRC-RAP-002).

### 4.8 Cleaning up

- `ROLLBACK ENTITIES` in `teardown` discards buffer content after EML tests.
- `clear_doubles( )` in `setup` so that tests do not see each other's data.
- Integration tests that commit to real tables must replace those tables
  with the SQL test double or use their own synthetic keys and clean up.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  T[Test method] -->|CREATE OBJECT FOR TESTING| H[Handler lhc_request]
  H -->|READ/MODIFY IN LOCAL MODE| TX[Transactional buffer double]
  H -->|SELECT I_CompanyCode| SQL[SQL test double]
  H -->|EML to other BO| MOCK[Mocked EML API double]
  T -->|insert_test_data / read| TX
  T -->|configure responses / verify| MOCK
  T2[EML integration test] -->|MODIFY + COMMIT ENTITIES| BO[Real BO runtime]
  BO -->|RAISE ENTITY EVENT| EVT[Event test double]
  T2 -->|is_raised_times, payload| EVT
```

## 6. Business use cases

- Regression safety for approval rules (who may approve, which status).
- Evidence for auditors that validations and authorization checks work.
- Safe refactoring when replacing a BAPI wrapper with a released API.

## 7. Technical use cases

- Test-driven development of validations and determinations.
- Contract tests for events (payload fields and counts).
- CI quality gates with ABAP Unit and ATC (see
  [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md) for project test plans).

## 8. Step-by-step implementation

1. In the behavior pool's *Local Types*, add `CLASS ltc_request_handler
   DEFINITION DEFERRED FOR TESTING.` and `FRIENDS ltc_request_handler` on
   the handler class.
2. In the *Test Classes* include, create the test class with risk level and
   duration, and the `"! @testing BDEF:` comment.
3. In `class_setup`, create the transactional buffer double and SQL test
   double.
4. In `setup`, clear doubles, get the BO double, create the handler.
5. Write one test method per rule: arrange (insert test data), act (call
   handler), assert (`failed`, `reported`, result, buffer content).
6. Add an EML test class for the flow including commit and events.
7. Run tests from ADT (Ctrl+Shift+F10) and add them to the ATC/CI run.

## 9. Code examples

### 9.1 Handler test for a validation

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+ (verify test double availability); BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud, BTP ABAP environment |
| Required objects | `ZR_PRA_REQUEST` BDEF and behavior pool with `FRIENDS ltc_request_handler` |
| Required released APIs | `CL_BOTD_TXBUFDBL_BO_TEST_ENV`, `CL_OSQL_TEST_ENVIRONMENT`, `CL_ABAP_UNIT_ASSERT` |
| Clean Core | Level A |
| Known limitations | Excerpt of the full file; API usage per SRC-RAP-017 |
| Verification | Requires target-system verification |

```abap
METHOD invalid_company_code_fails.
  " Arrange: only company code 1010 exists
  DATA company_codes TYPE STANDARD TABLE OF I_CompanyCode WITH EMPTY KEY.
  company_codes = VALUE #( ( CompanyCode = '1010' ) ).
  sql_env->insert_test_data( i_data = company_codes ).
  DATA(key) = insert_request( status = lhc_request=>status-open company_code = '9999' ).

  " Act
  DATA keys     TYPE TABLE FOR VALIDATION zr_pra_request\\Request~validateCompanyCode.
  DATA failed   TYPE RESPONSE FOR FAILED LATE zr_pra_request.
  DATA reported TYPE RESPONSE FOR REPORTED LATE zr_pra_request.
  keys = VALUE #( ( RequestUUID = key ) ).
  cut->validatecompanycode( EXPORTING keys = keys CHANGING failed = failed reported = reported ).

  " Assert
  cl_abap_unit_assert=>assert_equals( act = lines( failed-request ) exp = 1 ).
ENDMETHOD.
```

### 9.2 Handler test for feature control

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud, BTP ABAP environment |
| Required objects | As 9.1 |
| Required released APIs | As 9.1, `IF_ABAP_BEHV` constants |
| Clean Core | Level A |
| Known limitations | Excerpt |
| Verification | Requires target-system verification |

```abap
METHOD approve_disabled_when_open.
  DATA(key) = insert_request( status = lhc_request=>status-open ).

  DATA keys     TYPE TABLE FOR INSTANCE FEATURES KEY zr_pra_request\\Request.
  DATA request  TYPE STRUCTURE FOR INSTANCE FEATURES REQUEST zr_pra_request\\Request.
  DATA result   TYPE TABLE FOR INSTANCE FEATURES RESULT zr_pra_request\\Request.
  DATA failed   TYPE RESPONSE FOR FAILED EARLY zr_pra_request.
  DATA reported TYPE RESPONSE FOR REPORTED EARLY zr_pra_request.

  keys    = VALUE #( ( RequestUUID = key ) ).
  request = VALUE #( %action-approve = if_abap_behv=>mk-on ).

  cut->get_instance_features( EXPORTING keys = keys requested_features = request
                              CHANGING  result = result failed = failed reported = reported ).

  cl_abap_unit_assert=>assert_equals( act = result[ 1 ]-%action-approve
                                      exp = if_abap_behv=>fc-o-disabled ).
ENDMETHOD.
```

### 9.3 EML test with event verification

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud, BTP ABAP environment |
| Required objects | Full PRA BO incl. events |
| Required released APIs | `CL_RAP_EVENT_TEST_ENVIRONMENT`, `IF_RAP_EVENT_TEST_ENVIRONMENT` |
| Clean Core | Level A |
| Known limitations | Pseudocode for the event double method names beyond those in the full file; whether the managed save writes to test doubles must be checked |
| Verification | Illustrative or pseudocode |

```abap
METHOD approve_raises_event.
  " Arrange: create, add item, submit (EML, not handler calls)
  MODIFY ENTITIES OF zr_pra_request
    ENTITY Request CREATE FIELDS ( Description CompanyCode CurrencyCode )
      WITH VALUE #( ( %cid = 'R1' Description = 'Event test' CompanyCode = '1010' CurrencyCode = 'EUR' ) )
    ENTITY Request CREATE BY \_Item FIELDS ( Description Quantity Unit NetPrice CurrencyCode )
      WITH VALUE #( ( %cid_ref = 'R1'
                      %target = VALUE #( ( %cid = 'I1' Description = 'Laptop' Quantity = 1
                                           Unit = 'ST' NetPrice = '1200.00' CurrencyCode = 'EUR' ) ) ) )
    MAPPED DATA(mapped).
  COMMIT ENTITIES.

  MODIFY ENTITIES OF zr_pra_request
    ENTITY Request EXECUTE submit FROM VALUE #( ( %tky = mapped-request[ 1 ]-%tky ) ).
  COMMIT ENTITIES.

  " Act
  MODIFY ENTITIES OF zr_pra_request
    ENTITY Request EXECUTE approve
    FROM VALUE #( ( %tky = mapped-request[ 1 ]-%tky %param-ApprovalComment = 'ok' ) ).
  COMMIT ENTITIES RESPONSE OF zr_pra_request FAILED DATA(failed).

  " Assert
  cl_abap_unit_assert=>assert_initial( failed ).
  " event_env: created in class_setup with CL_RAP_EVENT_TEST_ENVIRONMENT for
  " ZR_PRA_REQUEST, event APPROVED; see the full file for the verification calls.
ENDMETHOD.
```

Full version: [`zbp_r_pra_request.testclasses.abap`](../30-Code-Examples/rap/zbp_r_pra_request.testclasses.abap) (class `ltc_events`).

### 9.4 Mocked EML API (shape only)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | Requires verification |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud, BTP ABAP environment |
| Required objects | Code under test that calls another BO with EML |
| Required released APIs | `CL_BOTD_MOCKEMLAPI_BO_TEST_ENV` and its builder classes (names require verification) |
| Clean Core | Level A |
| Known limitations | Pseudocode - shows the steps, not the exact API |
| Verification | Illustrative or pseudocode |

```abap
" 1. class_setup: create the mock EML environment for the dependency BO
"    env = cl_botd_mockemlapi_bo_test_env=>create( <config with I_PURCHASEREQUISITIONTP> ).
" 2. per test: build the expected input and the response to return
"    (mapped with a PR key, or failed + reported for the error case)
"    and register it with configure_call( ... ).
" 3. act: call the code under test (for example the event handler method).
" 4. assert: verify( ... ) that the EML call happened with the expected
"    input, and check what the code under test did with the response.
```

## 10. Explanation of the code

- **9.1** isolates two dependencies: the BO buffer (transactional buffer
  double) and the released view (SQL double). The validation is called
  directly with the `TABLE FOR VALIDATION` type and returns late responses.
- **9.2** shows that feature control is pure logic and easy to test - no
  UI needed. `if_abap_behv=>fc-o-disabled` is the operation-disabled
  constant.
- **9.3** tests the full flow through the RAP runtime, including save and
  event raising. It is closer to production behaviour and also slower.
- **9.4** shows how to keep a dependency BO from running; this matters for
  the PRA handler that creates purchase requisitions.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph Fast[Fast, many]
    U1[Validation handler tests]
    U2[Determination handler tests]
    U3[Feature control tests]
    U4[CDS view tests]
  end
  subgraph Medium[Medium, fewer]
    I1[EML flow tests with commit]
    I2[Event tests]
  end
  subgraph Slow[Slow, few]
    E1[OData API tests]
    E2[Fiori UI tests]
  end
  Fast --> Medium --> Slow
```

## 12. Best practices

- One rule per test method; name tests after the rule
  (`reject_without_reason_fails`).
- Use the constants of the handler (`lhc_request=>status-open`) instead of
  literals.
- Keep test data synthetic and minimal.
- Put shared helpers (`insert_request`) in the test class, not in
  production code.
- Run the tests in CI together with ATC (Clean Core variant).
- Test messages: check `reported` and the `%element` or `%path` when
  the UI depends on field highlighting.

## 13. Common mistakes

- Calling the handler without the transactional buffer double - the test
  then reads the real database.
- Forgetting `%control` in `insert_test_data` - fields appear initial.
- Not clearing doubles in `setup` - tests depend on order.
- Asserting only `failed` and not `reported` - the UI then shows no
  message although the test passes.
- Committing to real tables in tests without cleanup.

## 14. Anti-patterns

- **Testing through the UI only** - slow, brittle, misses API consumers.
- **Production code with test switches** (`IF sy-uname = 'TESTER'`) -
  use test doubles instead.
- **Huge test methods** covering create-to-approve flows for every rule -
  move rule checks to handler tests.

## 15. Performance considerations

- Handler tests run in milliseconds; prefer them for the bulk of rules.
- Mark EML tests with commit as `DURATION MEDIUM`.
- Create test environments in `class_setup`, not per test method.

## 16. Security considerations

- Authorization checks inside handlers (`AUTHORITY-CHECK`) depend on the
  test user. Isolate them, for example by wrapping the check in a small
  helper that the test can replace, or by using authorization test helpers
  of ABAP Unit if available in your release (*requires verification*).
- Do not use real personal data in test data.

## 17. Testing strategies

| Layer | Share of tests (guideline, expert judgment) |
| --- | --- |
| Handler tests | Most |
| EML flow and event tests | Some per BO (happy path + key error paths) |
| API / UI tests | Few, smoke level |

Add a regression test for every production defect before fixing it.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Test reads unexpected data | Double not created or dependency not listed in the configuration |
| `CREATE OBJECT ... FOR TESTING` syntax error | Test class not declared as friend of the handler |
| Event test sees 0 events | Event not raised in save phase or test does not commit |
| Tests pass alone, fail together | Missing `clear_doubles` or `ROLLBACK ENTITIES` |

## 19. Alternatives and trade-offs

| Approach | Pros | Cons |
| --- | --- | --- |
| Handler tests with doubles | Fast, precise | Do not test framework behaviour (save sequence, draft) |
| EML tests against real runtime | Realistic | Slower; needs data cleanup |
| Manual Fiori preview | No code | Not repeatable |
| External API tests | Test real contract | Outside ABAP; need system access |

## 20. Real-world enterprise scenarios

- Replacing the BAPI wrapper with the released PR BO: keep the EML flow
  tests unchanged and only switch the mocked dependency - the tests prove
  the behaviour did not change.
- An upgrade changes framework behaviour: the EML flow tests catch it
  before users do.

## 21. Hands-on exercises

1. Write a handler test for `validateHasItems`.
2. Write a determination test for `setInitialValues` and read the buffer
   double to check the status.
3. Add an EML test that checks `Rejected` is raised once with the comment.
4. Write a test for P3's priority determination in
   [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md).

## 22. Exercises with reference solutions

**Exercise 1.** What do you need to test `validateHasItems`?

*Solution.* Insert a request without items into the transactional buffer
double, call `cut->validatehasitems( )` with `TABLE FOR VALIDATION`, and
assert one entry in `failed-request` and a message in `reported-request`.
For the positive case, insert an item with `insert_test_data` on the item
entity too.

**Exercise 2.** Your test for a determination passes but the field is
still initial in the UI. Why?

*Solution.* The determination trigger in the BDEF (fields, operations) does
not fire in the real flow; handler tests call the method directly and
bypass the trigger. Add an EML test that changes the trigger field.

**Exercise 3.** How do you test that approval creates exactly one PR?

*Solution.* Mock the PR BO with the mocked EML API, call the event handler
method, and verify that the PR create call happened once with the expected
items.

## 23. Interview questions and answers

1. **How do you instantiate a RAP handler in a test?**
   Make the test class a friend of the handler (declared deferred for
   testing) and use `CREATE OBJECT cut FOR TESTING`.
2. **What does the transactional buffer double do?**
   Replaces the BO's buffer for EML calls in the test so that handlers read
   and write test data.
3. **When do you use the mocked EML API?**
   When the code under test calls another BO and that BO must not run.
4. **How do you test business events?**
   With `CL_RAP_EVENT_TEST_ENVIRONMENT` and a flow that commits.
5. **How do you isolate reads of released views?**
   `CL_OSQL_TEST_ENVIRONMENT` (ABAP SQL test double).
6. **What does the `@testing BDEF:` comment do?**
   Links the test class to the BDEF so that ADT finds the tests for it.
7. **Why test feature control separately?**
   It is pure logic and drives both UI and API behaviour.
8. **How do you avoid test interference?**
   `clear_doubles` in setup, `ROLLBACK ENTITIES` in teardown, synthetic
   keys.
9. **What can handler tests not catch?**
   Wrong BDEF triggers, save sequence and draft behaviour.
10. **How do tests support a Clean Core migration?**
    They keep behaviour stable while a Level B wrapper is replaced by a
    Level A released API.

## 24. Mastery checklist

- [ ] I can write handler tests for validations, determinations, actions and feature control.
- [ ] I can set up the transactional buffer double and SQL test double.
- [ ] I can write EML flow tests with commit and event verification.
- [ ] I know when to use the mocked EML API.
- [ ] I can design a test plan for a RAP project.

## 25. Related topics

- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md)
- [SAP-RAP-MANAGED-001](02-managed-business-objects.md)
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md)
- [SAP-RAP-DRAFT-001](04-draft-handling.md)
- [SAP-RAP-EML-001](05-eml.md)
- [SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md)
- [SAP-RAP-EVENTS-001](07-business-events.md)
- [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md)
- [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md)

## 26. Official documentation and references

- SRC-RAP-008 - SAP Help, RAP development guide, Test chapter (frameworks, handler test pattern).
- SRC-RAP-017 - ABAP cheat sheet, ABAP Unit Tests (RAP BO test doubles).
- SRC-RAP-015 - ABAP cheat sheet, EML.
- SRC-RAP-021 - RAP workshops, including RAP400 on ABAP Unit for RAP.
- SRC-RAP-002 - SAP Help, Business Events.
- SRC-RAP-010 - ABAP Keyword Documentation, ABAP for RAP BOs.

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | Medium-high for framework names and the handler test pattern; medium for exact method signatures |
| Verified against | SRC-RAP-008, SRC-RAP-017 |
| Not verified | Mocked EML API builder class names and signatures; event test double method names beyond those used in the full file; availability per on-premise release; authorization test helpers. No code was executed. |
