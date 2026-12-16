---
id: SAP-SWE-DESIGN-001
title: Design principles and modularisation for ABAP - packages, software components, package interfaces and layering
domain: SWE
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-ABAP-OO-001
related_topics:
  - SAP-SWE-TEST-001
  - SAP-SWE-REVIEW-001
  - SAP-SWE-REFACTOR-001
  - SAP-SWE-DOCS-001
  - SAP-DEVOPS-GIT-001
  - SAP-DEVOPS-TRANSPORT-001
  - SAP-ABAP-OO-001
  - SAP-ABAP-CLEAN-001
  - SAP-CC-WRAPPER-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Packages and package interfaces: all current releases; software components in the ABAP environment: current"
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 8
tags: [design-principles, modularisation, packages, package-interface, package-check, software-component, layering, solid, dependency-inversion, cohesion, coupling, domain-driven-design]
aliases: [ABAP package concept, package encapsulation, ABAP architecture, structure package]
sources: [SRC-ABAP-004, SRC-ABAP-006, SRC-DEVOPS-011, SRC-SEC-018]
---

# Design principles and modularisation for ABAP - packages, software components, package interfaces and layering

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours |
| Market relevance | High for architect roles - interviewers ask how you structure custom code so that it survives upgrades and team changes. |
| Future relevance | High - Clean Core, Git-based ABAP and AI-assisted development all reward clear module boundaries. |
| Clean Core relevance | Context dependent - good modularisation isolates Level C/D dependencies behind wrappers so the rest can be Level A. |
| Products and releases | All ABAP platforms; software components in SAP Business AI Platform (formerly SAP BTP) ABAP environment |
| Deployment models | On-premise, private cloud, public cloud, ABAP environment |

## 1. Executive summary

Most ABAP systems grow as one large Z namespace where everything can call everything. The result: changes ripple unpredictably, tests are hard, Clean Core remediation is expensive, and nobody can say which code belongs to which business capability. ABAP has had tools against this for a long time - **packages** with **package interfaces** and **use accesses**, checked by the **package check** - and the ABAP environment adds **software components** as Git-backed deployment units (SRC-DEVOPS-011). Combined with object-oriented design principles (single responsibility, dependency inversion, small interfaces), they let you build custom code as a set of **modules with explicit contracts**.

This module gives you a practical structure:

```text
Software component / repository (deployment unit, one team or capability)
  Structure package  ZRETAIL                     (no objects, groups the capability)
    Main package     ZRETAIL_ASSORTMENT          (business capability)
      Dev package    ZRETAIL_ASSORTMENT_API      (public interfaces, DTOs, exceptions; package interface)
      Dev package    ZRETAIL_ASSORTMENT_CORE     (domain logic; no SQL, no UI)
      Dev package    ZRETAIL_ASSORTMENT_DATA     (CDS views, readers, persistence)
      Dev package    ZRETAIL_ASSORTMENT_ADAPTER  (wrappers for non-released SAP objects, BAdI implementations)
      Dev package    ZRETAIL_ASSORTMENT_UI       (RAP service definitions/bindings, UI annotations)
```

## 2. Learning objectives

1. Explain structure, main and development packages and what the package check enforces.
2. Design package interfaces and use accesses for a business capability.
3. Apply layering (API, core, data, adapter, UI) and dependency inversion in ABAP.
4. Cut software components or repositories along capabilities.
5. Isolate non-released dependencies (Clean Core Level C/D) in adapter packages behind interfaces.
6. Evaluate a design for cohesion, coupling and testability.

## 3. Prerequisites

[SAP-ABAP-OO-001](../02-Modern-ABAP/03-object-oriented-abap.md) and [SAP-ABAP-CLEAN-001](../02-Modern-ABAP/05-clean-abap.md).

## 4. Conceptual explanation

### 4.1 Principles that matter most in ABAP

| Principle | ABAP translation |
| --- | --- |
| Single responsibility | A class has one reason to change: pricing rules do not also read customizing tables and write logs |
| Dependency inversion | Core logic depends on interfaces (`zif_..._reader`), not on concrete database or SAP API access |
| Interface segregation | Small interfaces per consumer need, not one "god" interface per business object |
| High cohesion, low coupling | Things that change together live in one package; packages talk through interfaces |
| Explicit contracts | Public interfaces, exception classes and DTO types in an API package |
| Composition over inheritance | Strategy and decorator patterns instead of deep inheritance trees (SAP's OO design patterns cheat sheet, SRC-ABAP-004) |

The Clean ABAP style guide applies these ideas at method and class level (SRC-ABAP-006); this module applies them at package and component level.

### 4.2 Packages, package interfaces and the package check

- **Structure packages** group main packages and define the top-level boundary.
- **Main packages** group development packages of one capability.
- **Development packages** contain repository objects.
- **Package interfaces** list the objects a package exposes to other packages.
- **Use accesses** in a client package declare which package interfaces it uses.
- The **package check** reports (or, depending on configuration, blocks) usage of objects that are not exposed through an interface the client declared.

> **Unverified:** How strictly the package check is enforced (error versus warning, client and server checks) depends on system configuration and release; check your system's package check settings before relying on them as a gate. ATC also contains package-related checks.

> **Expert judgment:** Even when the package check is not enforced, package interfaces are valuable as documentation of intent and can be evaluated in reviews and ATC.

### 4.3 Software components

In the ABAP environment, a software component is the Git-backed unit that is cloned, pulled and transported between systems; it owns a structure package (SRC-DEVOPS-011). Use one software component per independently deployable capability or shared library.

> **Expert judgment:** In the ABAP environment, objects of one software component are generally not usable from another unless they are released for that use (C1-style release). Verify the exact rule for your release in the ABAP environment documentation before designing cross-component reuse.

On-premise, the Git cut for gCTS or abapGit follows the same idea (see [SAP-DEVOPS-GIT-001](../15-DevOps/02-git-abapgit-and-gcts.md)).

### 4.4 Layering

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
    UI[UI package: RAP service binding, projections] --> API
    API[API package: interfaces, DTOs, exceptions] --> CORE
    CORE[Core package: domain logic] --> APIDEP[Interfaces it needs: readers, gateways]
    DATA[Data package: CDS views, readers implementing interfaces] -.implements.-> APIDEP
    ADAPTER[Adapter package: wrappers for SAP objects, BAdI impls] -.implements.-> APIDEP
```

Rules:

1. Core depends only on API and its own interfaces - never on data or adapter implementations.
2. Data and adapter packages implement interfaces defined for the core.
3. UI depends on API (and RAP artefacts), not on core internals.
4. Non-released SAP objects appear only in the adapter package, wrapped (see [SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)).
5. Cross-cutting services (logging, authorization checks, configuration) are injected behind interfaces; for logging in ABAP Cloud the released application log API is `CL_BALI_LOG` (SRC-SEC-018; see [SAP-SEC-SECRETS-001](../16-Security/05-secrets-privacy-and-audit-logging.md)).

### 4.5 Where RAP fits

A RAP business object already imposes structure: CDS data model, behaviour definition, behaviour implementation, projection, service. Keep complex domain rules out of the behaviour pool: the handler method calls a core class that is unit-testable without RAP (see [SAP-SWE-TEST-001](02-test-strategy-and-test-pyramid.md)).

## 5. Internal working and architecture

Package metadata is stored in the repository and transported with the package; the package check evaluates static usages found by the compiler and where-used information against interfaces and use accesses. Software components in the ABAP environment carry their structure package and are linked to a Git repository by the Manage Software Components app (SRC-DEVOPS-011). Transport layers are assigned per package, which ties modularisation to transport routes (see [SAP-DEVOPS-TRANSPORT-001](../15-DevOps/01-transport-management.md)).

## 6. Business use cases

- Separating retail assortment, replenishment and pricing custom logic so teams can change one without retesting all.
- Isolating IBP integration (CDS extraction views and monitoring) as its own capability with its own release cadence.
- Preparing brownfield code for Clean Core: move non-released dependencies into adapter packages first.

## 7. Technical use cases

- Defining a public API package for reuse by other teams.
- Mapping packages to Git repositories.
- Replacing a non-released SAP function module by a released API behind an unchanged interface.

## 8. Step-by-step implementation

1. **Map capabilities:** list business capabilities and the custom objects that belong to each (where-used and naming help).
2. **Create the structure** shown in section 1 for one capability; do not boil the ocean.
3. **Define the API package** with interfaces, DTO types and exception classes; add a package interface exposing them.
4. **Move logic** into core classes behind interfaces; move SQL into readers in the data package.
5. **Wrap non-released dependencies** in the adapter package.
6. **Declare use accesses** and run the package check; fix violations.
7. **Add ATC checks** and review rules for layer violations.
8. **Document** the structure in an ADR (see [SAP-SWE-DOCS-001](05-technical-documentation-and-adrs.md)).

## 9. Code examples

### 9.1 API interface, core class and injected reader

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP Business AI Platform ABAP environment |
| Target release | S/4HANA 2022+ or ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Packages `ZRETAIL_ASSORTMENT_API`, `_CORE`, `_DATA`; CDS view `ZI_ArticleListing` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Simplified types; factory without configuration |
| Verification | Illustrative or pseudocode |

```abap
" ---- package ZRETAIL_ASSORTMENT_API (exposed via package interface)
INTERFACE zif_assort_listing_check PUBLIC.
  TYPES: BEGIN OF ty_request,
           article TYPE c LENGTH 40,
           store   TYPE c LENGTH 10,
         END OF ty_request.
  METHODS can_list
    IMPORTING request       TYPE ty_request
    RETURNING VALUE(result) TYPE abap_bool.
ENDINTERFACE.

" ---- package ZRETAIL_ASSORTMENT_CORE (depends only on interfaces)
INTERFACE zif_assort_listing_reader PUBLIC.
  METHODS is_blocked
    IMPORTING article TYPE zif_assort_listing_check=>ty_request-article
              store   TYPE zif_assort_listing_check=>ty_request-store
    RETURNING VALUE(result) TYPE abap_bool.
ENDINTERFACE.

CLASS zcl_assort_listing_check DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_assort_listing_check.
    METHODS constructor IMPORTING reader TYPE REF TO zif_assort_listing_reader.
  PRIVATE SECTION.
    DATA reader TYPE REF TO zif_assort_listing_reader.
ENDCLASS.

CLASS zcl_assort_listing_check IMPLEMENTATION.
  METHOD constructor.
    me->reader = reader.
  ENDMETHOD.
  METHOD zif_assort_listing_check~can_list.
    result = xsdbool( reader->is_blocked( article = request-article
                                          store   = request-store ) = abap_false ).
  ENDMETHOD.
ENDCLASS.

" ---- package ZRETAIL_ASSORTMENT_DATA (implements the reader with CDS)
CLASS zcl_assort_listing_reader_db DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_assort_listing_reader.
ENDCLASS.

CLASS zcl_assort_listing_reader_db IMPLEMENTATION.
  METHOD zif_assort_listing_reader~is_blocked.
    SELECT SINGLE @abap_true FROM zi_articlelisting
      WHERE Article = @article AND Store = @store AND IsBlocked = @abap_true
      INTO @result.
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Composition root (factory) in the API package

| Attribute | Value |
| --- | --- |
| SAP product | Same as 9.1 |
| Target release | Same as 9.1 |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Classes from 9.1 |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | The factory knows implementations; place it where package rules allow it (for example a dedicated factory package) |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_assort_factory DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    CLASS-METHODS listing_check
      RETURNING VALUE(result) TYPE REF TO zif_assort_listing_check.
ENDCLASS.

CLASS zcl_assort_factory IMPLEMENTATION.
  METHOD listing_check.
    result = NEW zcl_assort_listing_check( reader = NEW zcl_assort_listing_reader_db( ) ).
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

Example 9.1 separates contract (API), rule (core) and data access (data). The core class can be unit-tested with a double reader; the reader can be component-tested with the CDS test double framework. Example 9.2 is the single place that knows which implementation is used ("composition root"); consumers call `zcl_assort_factory=>listing_check( )` and depend only on the interface. Replacing the reader - for example to read from a released SAP API instead of a custom view - changes only the data package and the factory.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    subgraph ZRETAIL_ASSORTMENT
      API[API: zif_assort_listing_check]
      CORE[CORE: zcl_assort_listing_check]
      DATA[DATA: zcl_assort_listing_reader_db + ZI_ArticleListing]
      ADP[ADAPTER: wrappers]
    end
    OTHER[Other capability e.g. ZRETAIL_REPLENISH] -->|uses package interface| API
    CORE --> API
    DATA -. implements reader .-> CORE
```

## 12. Best practices

1. Start from business capabilities, not from object types ("all CDS views in one package" is not a module).
2. Keep the API package small and stable; version breaking changes deliberately.
3. One direction of dependencies; no cycles between packages.
4. Wrap every non-released dependency once, in one adapter.
5. Use package interfaces even where the package check is lenient.
6. Align packages, transport layers and Git repositories.

## 13. Common mistakes

- One development package with hundreds of unrelated objects.
- Core classes with `SELECT` statements "for performance".
- Utility packages that everyone depends on and that depend on everything.
- Copying code between capabilities instead of publishing an API.

## 14. Anti-patterns

| Anti-pattern | Better |
| --- | --- |
| God class per business object | Small classes per responsibility behind interfaces |
| Static utility classes with hidden database access | Injected services |
| Inheritance hierarchies for variants | Strategy pattern (SRC-ABAP-004) |
| Cyclic package dependencies | Extract shared contract into an API package |

## 15. Performance considerations

Layering does not mean one `SELECT` per object. Readers should offer set-based methods (`read_for_stores`, ranges) so the core can work in bulk; push filtering and aggregation into CDS where possible.

## 16. Security considerations

Put authorization checks in one injectable service (see [SAP-SEC-AUTH-001](../16-Security/01-authorization-concept.md)) so every entry point uses the same rule. Adapter packages that call non-released or privileged APIs deserve extra review.

## 17. Testing strategies

Each layer has its natural test type: unit tests for core, component tests for data (CDS/SQL doubles), integration tests for adapters. See [SAP-SWE-TEST-001](02-test-strategy-and-test-pyramid.md).

## 18. Debugging and troubleshooting

Package check findings point to missing interface entries or use accesses; decide whether the usage is legitimate (add to interface) or a layer violation (refactor). Where-used lists on API objects show who depends on a capability.

## 19. Alternatives and trade-offs

| Option | Trade-off |
| --- | --- |
| Strict layering everywhere | Clean but more objects; use for long-lived capabilities |
| Pragmatic "thin" modules | Fewer objects; acceptable for small, stable features |
| Separate software components per capability | Independent deployment; more coordination of dependencies |

## 20. Real-world enterprise scenarios

A retailer split 3,000 Z objects into eight capabilities over a year, starting with the area under heaviest change (IBP integration). Adapters isolated 40 non-released dependencies; when moving parts to ABAP Cloud, only adapters needed replacement.

## 21. Hands-on exercises

1. Draw the current package dependencies of one custom area and mark cycles.
2. Create an API package with a package interface for one service.
3. Implement examples 9.1 and 9.2 and a unit test for the core class.

## 22. Exercises with reference solutions

**Exercise.** A core pricing class calls a non-released SAP function module directly. Refactor.

*Solution:* Define an interface in the core (for example `zif_price_source`), implement it in the adapter package by calling the function module (Level C/D, documented), inject it into the core class, and test the core with a double. Later replace the adapter with a released API without touching the core.

## 23. Interview questions and answers

1. **What is a package interface?** The list of objects a package exposes; clients declare use accesses to it.
2. **What does the package check do?** Reports or blocks usage of objects not exposed through declared interfaces.
3. **What is a software component in the ABAP environment?** A Git-backed deployment unit with a structure package, managed in Manage Software Components.
4. **How do you apply dependency inversion in ABAP?** Core depends on interfaces; implementations are injected.
5. **Where do non-released dependencies go?** In adapter packages behind interfaces (wrappers).
6. **How do packages relate to transports?** Transport layers are assigned per package.
7. **Why not put all CDS views in one package?** It groups by technology, not by change; capabilities become entangled.

## 24. Mastery checklist

- [ ] I can design a capability package structure.
- [ ] I can define package interfaces and use accesses.
- [ ] I can isolate non-released dependencies.
- [ ] I can justify the design in an ADR.

## 25. Related topics

- [SAP-SWE-TEST-001](02-test-strategy-and-test-pyramid.md)
- [SAP-SWE-REVIEW-001](03-code-review-and-static-analysis.md)
- [SAP-SWE-REFACTOR-001](04-refactoring-legacy-abap.md)
- [SAP-SWE-DOCS-001](05-technical-documentation-and-adrs.md)
- [SAP-DEVOPS-GIT-001](../15-DevOps/02-git-abapgit-and-gcts.md)
- [SAP-DEVOPS-TRANSPORT-001](../15-DevOps/01-transport-management.md)
- [SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)

## 26. Official documentation and references

- SRC-ABAP-006 - Clean ABAP style guide
- SRC-ABAP-004 - ABAP cheat sheet: OO design patterns
- SRC-DEVOPS-011 - Software components and Bring Your Own Git (SAP Developers)
- SRC-SEC-018 - ABAP cheat sheet: Released ABAP Classes (application log)

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | Medium - principles are established practice; package check enforcement details and cross-component usage rules not verified in this session |
| Verified against | SRC-DEVOPS-011, SRC-ABAP-004, SRC-ABAP-006 |
| Not verified | Package check configuration and enforcement per release; release requirements for cross-software-component usage in the ABAP environment. No code was executed. |
