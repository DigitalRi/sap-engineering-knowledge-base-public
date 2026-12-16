---
id: SAP-ABAP-OO-001
title: Object-oriented ABAP - interfaces, dependency injection, factories, exceptions and SOLID
domain: ABAP
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-ABAP-SYNTAX-001
related_topics:
  - SAP-ABAP-SYNTAX-001
  - SAP-ABAP-UNIT-001
  - SAP-ABAP-CLEAN-001
  - SAP-CLOUD-ONPREM-001
  - SAP-SWE-DESIGN-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "7.40 for the syntax used; 7.50+ for MESSAGE addition in RAISE EXCEPTION"
clean_core_status: not_applicable
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 14
tags: [abap-objects, oo, interfaces, dependency-injection, factory, exception-classes, solid, design-patterns, testability]
aliases: [ABAP Objects, OO ABAP, ABAP OOP]
sources: [SRC-ABAP-003, SRC-ABAP-004, SRC-ABAP-005, SRC-ABAP-006, SRC-ABAP-011, SRC-CLOUD-004]
---

# Object-oriented ABAP - interfaces, dependency injection, factories, exceptions and SOLID

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 14 hours |
| Market relevance | Very high - RAP, ABAP Cloud and all modern SAP APIs are class-based; reports with FORM routines are legacy. |
| Future relevance | High |
| Clean Core relevance | Indirect but important: interfaces and wrappers isolate the few places where classic SAP objects are still used. |
| Products and releases | All current releases |
| Deployment models | All |

## 1. Executive summary

ABAP Objects is the only programming model SAP develops further: RAP
behaviour implementations, released APIs, background processing frameworks
and AI-assisted code generation all produce classes and interfaces. Good OO
design in ABAP is mostly about **testability and replaceability**: depend on
**interfaces**, receive dependencies through the **constructor** (or a
factory/injector), signal errors with **class-based exceptions**, and keep
classes small with one responsibility (**SOLID**). This module covers those
building blocks with procurement examples and shows how they support Clean
Core wrappers and ABAP Unit.

## 2. Learning objectives

- Design interfaces and classes with clear visibility and `FINAL` by default.
- Apply constructor injection and a factory/injector pair.
- Create exception classes with message texts and choose between
  `CX_STATIC_CHECK`, `CX_DYNAMIC_CHECK` and `CX_NO_CHECK`.
- Explain SOLID principles with ABAP examples.
- Recognise when inheritance is appropriate and when composition is better.

## 3. Prerequisites

- [SAP-ABAP-SYNTAX-001](01-modern-abap-syntax.md).
- Basic understanding of classes, methods and instances.

## 4. Conceptual explanation

### 4.1 Classes and interfaces

| Element | Guidance |
| --- | --- |
| Global class | One responsibility; `FINAL` unless designed for inheritance; `CREATE PRIVATE` when instances should come from a factory |
| Interface | Public contract; consumers depend on it, not on the class |
| Visibility | `PUBLIC SECTION` minimal; `PRIVATE` by default; `PROTECTED` only for designed inheritance |
| Static methods | Utility functions without state; avoid for business logic because they cannot be replaced by test doubles |
| Instance methods | Default for business logic |
| `READ-ONLY` attributes | Acceptable for simple value objects; methods preferred for behaviour |

### 4.2 Dependency injection (DI)

A class that creates its dependencies with `NEW` internally cannot be tested
in isolation. Injection techniques documented in SAP's design patterns
cheat sheet (SRC-ABAP-004):

| Technique | How | Typical use |
| --- | --- | --- |
| Constructor injection | Dependencies passed to `constructor` as optional or mandatory interface parameters | Default choice |
| Setter injection | Public setter method | Optional dependencies |
| Parameter injection | Dependency passed into each method call | Stateless services |
| Backdoor injection | Test class declared as friend (`LOCAL FRIENDS`) sets private attribute | Legacy classes without constructor parameters |
| Inheritance and redefinition | Test subclass redefines methods | Non-final legacy classes |
| Factory + injector | Factory creates instances; an injector class (friend of the factory) replaces them in tests | Many consumers, central control |

### 4.3 Factories

A factory centralises object creation: consumers call
`zcl_pur_factory=>get_instance( )->get_price_service( )` and receive an
interface reference. Combined with an injector, tests can replace the
returned object without changing consumers.

### 4.4 Exception classes

| Superclass | Checked by | Use |
| --- | --- | --- |
| `CX_STATIC_CHECK` | Compiler: must be declared in `RAISING` or handled | Expected errors the caller must handle (validation failed, not found) |
| `CX_DYNAMIC_CHECK` | Runtime only if not declared | Errors callers can prevent by checking preconditions |
| `CX_NO_CHECK` | Never declared | Technical errors no one can reasonably handle locally |

Message texts: implement `IF_T100_DYN_MSG` (recommended by SAP's cheat sheet,
SRC-ABAP-005) to use `RAISE EXCEPTION TYPE ... MESSAGE ...` with message
classes, or `IF_T100_MESSAGE` with text ID constants. Chain causes with
`previous`. All exception classes inherit from `CX_ROOT`.

> **Recommended practice:** Create one exception class per component (for
> example `ZCX_PUR_ERROR`) with a few subclasses for distinct reactions,
> rather than one class per error message.

### 4.5 SOLID in ABAP terms

| Principle | ABAP interpretation |
| --- | --- |
| Single responsibility | One class reads data, another validates, another posts |
| Open/closed | Add behaviour with new interface implementations (strategy) instead of growing `CASE` blocks |
| Liskov substitution | A subclass or interface implementation must honour the contract (no surprise exceptions or side effects) |
| Interface segregation | Small interfaces (`ZIF_PRICE_READER`) instead of one large "service" interface |
| Dependency inversion | Business logic depends on interfaces; technical access (DB, RFC, HTTP) is behind them |

### 4.6 Composition over inheritance

Inheritance couples subclasses to superclass internals; ABAP also restricts
it (single inheritance, `FINAL` classes in SAP APIs). Prefer composition:
hold interface references to collaborators. Use inheritance for genuine
"is-a" hierarchies such as exception classes or abstract templates.

## 5. Internal working and architecture

- Object references are typed with classes or interfaces; dynamic binding
  calls the implementation of the runtime type.
- `CREATE PRIVATE` restricts instantiation to the class and its friends;
  this is how factories enforce controlled creation.
- Class constructors (`CLASS-METHODS class_constructor`) run once per
  internal session on first access; avoid heavy logic there.
- Exceptions are objects created at `RAISE` time; `RESUMABLE` exceptions can
  return to the raising point (rarely needed).

## 6. Business use cases

- Purchase price determination: one interface, several strategies (contract
  price, info record, manual price) chosen by configuration.
- Supplier validation with a clear exception hierarchy used by both RAP
  validations and batch jobs.

## 7. Technical use cases

- Wrappers around non-released SAP objects (see
  [SAP-CLOUD-ONPREM-001](../04-ABAP-Cloud/03-developer-extensibility-on-premise-and-private-cloud.md)).
- Data access objects (DAO) that isolate ABAP SQL for testing.

## 8. Step-by-step implementation

1. Define the interface from the consumer's needs (what it calls, not how it
   is implemented).
2. Implement the class, `FINAL`, with dependencies as constructor
   parameters typed with interfaces.
3. Provide defaults: if a parameter is not supplied, create the productive
   implementation (or use a factory).
4. Define exception classes and declare them in `RAISING`.
5. Write ABAP Unit tests with test doubles for each dependency.

## 9. Code examples

### Example 1: interface, implementation with constructor injection

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.50+ |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Example custom objects: `ZIF_PUR_PRICE_READER`, `ZIF_PUR_PRICE_CHECK`, `ZCL_PUR_PRICE_CHECK`, `ZCX_PUR_ERROR`, message class `ZPUR` with messages 001 and 002 |
| Required released APIs | None |
| Clean Core | Level A as written; the price reader implementation determines the real level |
| Known limitations | The productive reader class `ZCL_PUR_PRICE_READER_DB` is not shown. |
| Verification | Documentation-verified but unexecuted |

```abap
INTERFACE zif_pur_price_reader PUBLIC.
  TYPES ty_price TYPE p LENGTH 13 DECIMALS 2.
  METHODS get_contract_price
    IMPORTING material      TYPE string
              supplier      TYPE string
    RETURNING VALUE(result) TYPE ty_price
    RAISING   zcx_pur_error.
ENDINTERFACE.

INTERFACE zif_pur_price_check PUBLIC.
  METHODS check
    IMPORTING material      TYPE string
              supplier      TYPE string
              ordered_price TYPE zif_pur_price_reader=>ty_price
    RAISING   zcx_pur_error.
ENDINTERFACE.

CLASS zcl_pur_price_check DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_pur_price_check.
    METHODS constructor
      IMPORTING price_reader TYPE REF TO zif_pur_price_reader OPTIONAL
                tolerance    TYPE decfloat16 DEFAULT '0.05'.
  PRIVATE SECTION.
    DATA price_reader TYPE REF TO zif_pur_price_reader.
    DATA tolerance    TYPE decfloat16.
ENDCLASS.

CLASS zcl_pur_price_check IMPLEMENTATION.
  METHOD constructor.
    me->price_reader = COND #( WHEN price_reader IS BOUND THEN price_reader
                               ELSE NEW zcl_pur_price_reader_db( ) ).
    me->tolerance = tolerance.
  ENDMETHOD.

  METHOD zif_pur_price_check~check.
    DATA(contract_price) = price_reader->get_contract_price( material = material
                                                             supplier = supplier ).
    IF contract_price IS INITIAL.
      RAISE EXCEPTION TYPE zcx_pur_error MESSAGE e001(zpur) WITH material supplier.
    ENDIF.
    IF abs( ordered_price - contract_price ) > contract_price * tolerance.
      RAISE EXCEPTION TYPE zcx_pur_error MESSAGE e002(zpur) WITH material.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

### Example 2: exception class with IF_T100_DYN_MSG

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.50+ |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Example custom class `ZCX_PUR_ERROR` |
| Required released APIs | `CX_STATIC_CHECK`, `IF_T100_DYN_MSG` (released per SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | ADT generates the constructor when you create the class with the wizard; the version below is a minimal hand-written equivalent and may differ from generated code. |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcx_pur_error DEFINITION PUBLIC INHERITING FROM cx_static_check CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_t100_dyn_msg.
    METHODS constructor
      IMPORTING textid   LIKE if_t100_message=>t100key OPTIONAL
                previous LIKE previous OPTIONAL.
ENDCLASS.

CLASS zcx_pur_error IMPLEMENTATION.
  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

### Example 3: factory with injector for tests

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.40+ |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Example custom classes `ZCL_PUR_FACTORY`, `ZCL_PUR_INJECTOR` (test-only usage) |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | The injector must only be used from test code; enforce this by convention and review (ABAP has no built-in "test-only" visibility for global classes beyond `FOR TESTING` classes). |
| Verification | Documentation-verified but unexecuted |

```abap
CLASS zcl_pur_factory DEFINITION PUBLIC FINAL CREATE PRIVATE GLOBAL FRIENDS zcl_pur_injector.
  PUBLIC SECTION.
    CLASS-METHODS get_price_check RETURNING VALUE(result) TYPE REF TO zif_pur_price_check.
  PRIVATE SECTION.
    CLASS-DATA price_check TYPE REF TO zif_pur_price_check.
ENDCLASS.

CLASS zcl_pur_factory IMPLEMENTATION.
  METHOD get_price_check.
    IF price_check IS NOT BOUND.
      price_check = NEW zcl_pur_price_check( ).
    ENDIF.
    result = price_check.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_pur_injector DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    CLASS-METHODS inject_price_check IMPORTING double TYPE REF TO zif_pur_price_check.
ENDCLASS.

CLASS zcl_pur_injector IMPLEMENTATION.
  METHOD inject_price_check.
    zcl_pur_factory=>price_check = double.
  ENDMETHOD.
ENDCLASS.
```

> **Expert judgment:** Some teams add `FOR TESTING` to the injector class so
> that productive code cannot call it. Check in your release whether a
> productive class may name a `FOR TESTING` class as a global friend before
> adopting that variant; it was not verified here.

### Example 4: legacy vs modern error handling

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | Any (legacy) / 7.50+ (modern) |
| ABAP language version | Legacy: Standard ABAP; modern: both |
| Deployment model | All |
| Required objects | Example custom function module `Z_PUR_CHECK_PRICE` (legacy), objects from Example 1 |
| Required released APIs | None |
| Clean Core | Modern part Level A |
| Known limitations | Illustrates the contrast only. |
| Verification | Illustrative or pseudocode |

```abap
" Legacy: classic exceptions and sy-subrc
CALL FUNCTION 'Z_PUR_CHECK_PRICE'
  EXPORTING iv_matnr = lv_matnr iv_lifnr = lv_lifnr iv_price = lv_price
  EXCEPTIONS no_contract = 1 out_of_tolerance = 2 OTHERS = 3.
IF sy-subrc <> 0.
  MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno WITH sy-msgv1.
ENDIF.

" Modern: class-based exceptions with message text
TRY.
    zcl_pur_factory=>get_price_check( )->check( material = material supplier = supplier
                                                ordered_price = price ).
  CATCH zcx_pur_error INTO DATA(error).
    log->add_text( error->get_text( ) ).   " log: an application log wrapper (placeholder)
ENDTRY.
```

## 10. Explanation of the code

- Example 1: the check depends on `ZIF_PUR_PRICE_READER`, not on database
  access. Tests pass a double; production uses the default. `FINAL` prevents
  unplanned inheritance.
- Example 2: `IF_T100_DYN_MSG` enables `RAISE EXCEPTION TYPE ... MESSAGE ...
  WITH ...`, which fills the message attributes automatically (SRC-ABAP-005).
- Example 3: `CREATE PRIVATE` plus `GLOBAL FRIENDS` gives the injector, and
  only it, access to replace the cached instance.
- Example 4: class-based exceptions carry context, can be chained, and are
  checked by the compiler; classic exceptions only carry a number.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
classDiagram
  class zif_pur_price_check {
    <<interface>>
    +check(material, supplier, ordered_price)
  }
  class zif_pur_price_reader {
    <<interface>>
    +get_contract_price(material, supplier)
  }
  class zcl_pur_price_check {
    -price_reader
    -tolerance
  }
  class zcl_pur_price_reader_db
  class ltd_price_reader
  zif_pur_price_check <|.. zcl_pur_price_check
  zif_pur_price_reader <|.. zcl_pur_price_reader_db
  zif_pur_price_reader <|.. ltd_price_reader
  zcl_pur_price_check --> zif_pur_price_reader
  zcl_pur_factory ..> zif_pur_price_check : creates
  zcl_pur_injector ..> zcl_pur_factory : replaces instance
```

## 12. Best practices

- Classes `FINAL` by default; interfaces for every dependency that does I/O
  or calls SAP objects.
- Small public sections; no public attributes that can be changed.
- One exception class hierarchy per component; include context with message
  variables; chain with `previous`.
- No business logic in static methods; no global state except deliberate
  caches.
- Prefer composition and strategy over `CASE` on type codes.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| `NEW` of dependencies inside methods | Untestable | Constructor injection or factory |
| Catching `CX_ROOT` everywhere | Hides programming errors | Catch specific classes; let technical errors propagate |
| One exception class per message | Class explosion | Message classes + few exception classes |
| Static "utility" classes holding business logic | Hard to mock | Instance classes behind interfaces |
| Deep inheritance trees | Fragile changes | Composition |

## 14. Anti-patterns

- God classes (`ZCL_PURCHASING_UTILITIES` with 80 methods).
- Interfaces with one method per database table ("anaemic" DAOs) mirroring
  tables instead of consumer needs.
- Swallowing exceptions with empty `CATCH` blocks.

## 15. Performance considerations

- Object creation is cheap; the cost lies in what constructors do. Keep
  constructors light; load data lazily.
- Cache expensive lookups inside a service instance rather than globally.

## 16. Security considerations

- Authorisation checks belong in the service layer behind the interface,
  not in the UI; RAP uses authorisation handlers.
- Do not expose technical exception texts (SQL errors) to end users; map them
  to business messages.

## 17. Testing strategies

- Every interface dependency can be replaced with a local test double class
  or `CL_ABAP_TESTDOUBLE`; see
  [SAP-ABAP-UNIT-001](04-abap-unit-and-test-doubles.md).
- Test exceptions explicitly: assert that the right exception class is
  raised with the right message.

## 18. Debugging and troubleshooting

- In the ADT debugger, inspect the runtime type of interface references to
  see which implementation is active.
- For unexpected exceptions, check the `previous` chain for the root cause.

## 19. Alternatives and trade-offs

| Approach | When |
| --- | --- |
| Constructor injection | Default |
| Factory + injector | Many consumers, cannot change all constructors |
| Test seams | Legacy code that cannot be refactored now (Standard ABAP only) |
| Function modules | Only where required (RFC, update task, released FMs) |

## 20. Real-world enterprise scenarios

> **Expert judgment:** In on-premise systems with years of procedural code,
> start OO adoption at the boundaries: new logic as classes behind
> interfaces, called from existing user exits or BAdIs. Over time the
> procedural parts shrink to thin adapters, which also prepares the move to
> ABAP Cloud.

## 21. Hands-on exercises

1. Extract the database access of an existing class into an interface and
   inject it.
2. Create an exception class with `IF_T100_DYN_MSG` and raise it with a
   message class.
3. Implement two price strategies behind one interface and select them by
   configuration.

## 22. Exercises with reference solutions

**Exercise 3 key points:** interface `ZIF_PUR_PRICE_STRATEGY` with
`determine_price`; classes `ZCL_PUR_PRICE_CONTRACT` and `ZCL_PUR_PRICE_INFO_REC`;
a factory method that reads a configuration value and returns the matching
implementation; consumers never see the concrete classes.

## 23. Interview questions and answers

1. **Why depend on interfaces?** To replace implementations (tests,
   variants) without changing consumers.
2. **What is constructor injection?** Passing dependencies to the
   constructor instead of creating them inside the class.
3. **`CX_STATIC_CHECK` vs `CX_NO_CHECK`?** Static: compiler enforces
   handling/declaration; no-check: never declared, for technical errors.
4. **What does `CREATE PRIVATE` achieve?** Only the class and its friends can
   instantiate it, enabling factories and singletons.
5. **Explain the open/closed principle in ABAP.** Extend behaviour by adding
   implementations rather than modifying existing `CASE` logic.
6. **Why `FINAL` by default?** Prevents unplanned inheritance; Clean ABAP
   recommends it (SRC-ABAP-006).
7. **When is inheritance appropriate?** Exception hierarchies, abstract
   templates with stable contracts.
8. **What does `IF_T100_DYN_MSG` add?** `MESSAGE`/`WITH` additions for raising
   exceptions with message class texts.
9. **How do you test a class that uses a factory?** Inject a test double via
   an injector class before calling the code under test.
10. **What is a backdoor injection?** Test class as friend sets private
    dependencies directly.

## 24. Mastery checklist

- [ ] I design interfaces from the consumer's perspective.
- [ ] I can implement constructor injection and a factory/injector.
- [ ] I can build an exception class with message texts.
- [ ] I can explain SOLID with ABAP examples.

## 25. Related topics

- [SAP-ABAP-SYNTAX-001](01-modern-abap-syntax.md)
- [SAP-ABAP-UNIT-001](04-abap-unit-and-test-doubles.md)
- [SAP-ABAP-CLEAN-001](05-clean-abap.md)
- [SAP-CLOUD-ONPREM-001](../04-ABAP-Cloud/03-developer-extensibility-on-premise-and-private-cloud.md)

## 26. Official documentation and references

- SRC-ABAP-004 OO design patterns cheat sheet (injection techniques, factory, strategy)
- SRC-ABAP-005 Exceptions cheat sheet
- SRC-ABAP-006 Clean ABAP style guide
- SRC-ABAP-003 ABAP Unit cheat sheet
- SRC-ABAP-011 ABAP Keyword Documentation

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for concepts; medium for the exact exception-class constructor code (normally generated by ADT).
- Verified against: SRC-ABAP-004, SRC-ABAP-005, SRC-ABAP-006
- Not verified: `GLOBAL FRIENDS` to a `FOR TESTING` class (variant mentioned in section 9); code not executed.
