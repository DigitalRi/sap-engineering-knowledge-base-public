---
id: SAP-PATTERN-EXTENSION-001
title: "Extension patterns: on-stack RAP, side-by-side, wrapper/anti-corruption layer, strangler fig, business configuration, feature toggles, key-user first"
domain: PATTERN
type: catalogue
difficulty: advanced
priority: P0
prerequisites:
  - SAP-PATTERN-CATALOGUE-001
  - SAP-CC-LEVELS-001
  - SAP-RAP-OVERVIEW-001
related_topics:
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-INTEGRATION-001
  - SAP-PATTERN-DATA-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-EA-ADR-001
  - SAP-EA-NFR-001
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY]
minimum_release: "S/4HANA 2022 for ABAP Cloud developer extensibility on-premise and private cloud; business configuration maintenance objects from 2022 on-premise (verify per release)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 5
tags: [architecture-patterns, extension, rap, side-by-side, wrapper, anti-corruption-layer, strangler-fig, business-configuration, feature-toggles, key-user]
aliases: [extension patterns, ACL, strangler, feature flags]
sources: [SRC-CC-001, SRC-CC-024, SRC-CC-025, SRC-RAP-022, SRC-EA-010, SRC-PATTERN-007, SRC-PATTERN-008, SRC-PATTERN-009, SRC-PATTERN-016]
---

# Extension patterns (P01-P07)

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 5 hours |
| Market relevance | High - every S/4HANA extension decision is one of these patterns (judgment) |
| Future relevance | High - aligned with SAP's Clean Core guidance (SRC-CC-001) |
| Clean Core relevance | Central |
| Products and releases | S/4HANA 2022+ on-premise and Private Edition, S/4HANA Cloud Public Edition, ABAP environment and CAP on SAP Business AI Platform (formerly SAP BTP) |
| Deployment models | See each pattern |

Pattern format and the overall index are in the
[catalogue overview](01-pattern-catalogue-overview.md). Running example: a fashion retailer
on S/4HANA Private Edition with article (material) master, purchasing and a planning
integration to IBP. All objects starting with `Z` are *example custom objects*.

---

## P01 On-stack RAP extension

**Context.** A business need sits close to S/4HANA core data: it reads and changes business
documents in the same system and must be transactionally consistent with them. Developer
extensibility with ABAP Cloud is available (S/4HANA 2022+ on-premise and Private Edition;
Public Edition; see [SAP-CLOUD-RELEASED-APIS-001](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)).

**Problem.** How do you build custom transactional logic and apps on the S/4HANA stack without
making upgrades harder?

**Forces.** Proximity to data and transactions versus upgrade stability; developer
productivity versus the limited set of released APIs; existing ABAP skills.

**Solution.** Build the extension in ABAP Cloud (ABAP language version "ABAP for Cloud
Development"): own data in custom tables, a RAP business object over CDS view entities, read
SAP data only through released CDS views, change SAP data only through released APIs (released
RAP BOs via EML, released classes), and expose the app as an OData V4 service for SAP Fiori
elements. Use released extension points (for example released BAdIs) to hook into SAP
processes.

**Clean Core level.** A, as long as all dependencies are released (SRC-CC-001).

**SAP technologies.** ABAP Cloud, RAP (managed or unmanaged), CDS view entities, released
APIs, ATC with cloud readiness checks, SAP Fiori elements, ABAP development tools.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  UI[Fiori elements app] --> SRV[OData V4 service<br/>ZUI_ARTICLE_ENRICH]
  SRV --> BO[Custom RAP BO<br/>ZR_ARTICLE_ENRICH]
  BO --> T[(Custom tables)]
  BO -->|read| RV[Released CDS views<br/>for product data]
  BO -->|EML| RBO[Released SAP RAP BO<br/>or released API]
  BO --> EP[Released extension point]
```

**Example.** An article enrichment worklist where merchandisers add marketing attributes and
approve; custom data in custom tables, product data read through a released product CDS view
(check the exact view name in the target release with the released-objects list). See ADR-0007
in [SAP-EA-ADR-001](../19-Enterprise-Architecture/03-architecture-decision-records.md).

**Consequences.**
- (+) Transactional consistency, one system, short paths, ABAP skills reused.
- (+) Upgrade-stable if only released objects are used.
- (-) Released API gaps force P03 wrappers or redesign.
- (-) Load runs on the core system; sizing matters ([SAP-EA-NFR-001](../19-Enterprise-Architecture/04-non-functional-requirements.md)).

**When not to use.** Independent lifecycle or scale, non-ABAP teams, multi-system scope (use
P02). Pure field additions (P07 first).

**Related patterns.** P03 (when APIs are missing), P10 (side effects), P13 (read models), P16
(asynchronous work), P05 (settings).

---

## P02 Side-by-side extension

**Context.** The requirement has its own lifecycle, users, scaling or technology needs, or
combines several systems. SAP's Application Extension Methodology distinguishes on-stack and
side-by-side extension domains (SRC-EA-010).

**Problem.** How do you extend S/4HANA with an application that should not run on, or change,
the core system?

**Forces.** Isolation and independent release cadence versus network latency, distributed
consistency and a second platform to operate; skills (CAP/JavaScript/Java versus ABAP);
licensing and runtime cost.

**Solution.** Build the application on SAP Business AI Platform (formerly SAP BTP): CAP on
Cloud Foundry or Kyma, or the ABAP environment. Integrate with S/4HANA only through released
remote APIs (OData, SOAP) and events (P08/P09). Keep the side-by-side app's data model its
own, and translate at the boundary (P03 or P11). Use destinations and Cloud Connector for
on-premise connectivity.

**Clean Core level.** A for S/4HANA (no code in the core), provided the remote APIs used are
released. The side-by-side app has its own quality rules.

**SAP technologies.** CAP, ABAP environment, SAP Build, Integration Suite, Event Mesh or
advanced event mesh, Destination service, Cloud Connector, SAP Business Accelerator Hub for
API discovery.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph S4[S/4HANA]
    API[Released OData API]
    EV[Standard or custom events]
  end
  subgraph PLAT[SAP Business AI Platform]
    APP[CAP or ABAP environment app]
    DB[(Own database)]
    EM[Event broker]
  end
  APP -->|Destination / Cloud Connector| API
  EV --> EM --> APP
  APP --> DB
  USERS[External or non-SAP users] --> APP
```

**Example.** A supplier sustainability portal used by external vendors; vendors upload
certificates, the portal stores them, and only the approved certificate status is written back
to S/4HANA via a released API.

**Consequences.**
- (+) Core stays untouched; independent scaling and release cycle; suits external users.
- (-) Eventual consistency; two places to operate and secure; latency on every call.
- (-) More integration design: idempotency (P12), monitoring, error handling.

**When not to use.** Logic needs the S/4HANA transaction (same LUW); heavy reading of core
data (use P01 or P13); team has no skills or budget for a second platform.

**Related patterns.** P08, P09, P11, P12, P14.

---

## P03 Wrapper / anti-corruption layer

**Context.** ABAP Cloud code needs a function for which no released API exists yet, for
example creating a purchase requisition through a classic BAPI in older releases (SAP's
tutorials use BAPI_PR_CREATE as the example, SRC-CC-024, SRC-CC-025). More generally,
your model must not be polluted by a foreign model (classic APIs, a legacy custom application,
an external system).

**Problem.** How do you use a non-released or foreign interface without spreading its
dependency and its model through your code?

**Forces.** Need to deliver now versus Clean Core rules; isolation versus extra objects;
the hope that SAP releases an API later.

**Solution.** Create a thin wrapper in classic ABAP (Standard ABAP language version) in a
separate software component or package. It calls the non-released object and exposes a small
interface designed for your domain. Release the wrapper interface for use in ABAP Cloud (C1
contract for the custom object) and use it from your ABAP Cloud code via a factory. In
Domain-Driven Design terms the wrapper is an **anti-corruption layer**: it translates the
foreign model into your model. Register the wrapper with an owner and a retirement trigger
("replace when a released API is available"). Details:
[SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md).

**Clean Core level.** Consumers: A. The wrapper itself: B if it uses classic APIs such as
BAPIs, C if it uses internal objects. A wrapper never makes a modification acceptable.

**SAP technologies.** Classic ABAP, API state "released for cloud development" on custom
objects, ATC exemptions, interfaces and factories, software components.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph CLOUD[ABAP Cloud software component]
    BO[Custom RAP BO] --> IF[ZIF_PR_CREATOR<br/>released wrapper interface]
  end
  subgraph CLASSIC[Classic ABAP software component]
    W[ZCL_PR_CREATOR_BAPI<br/>wrapper class] --> BAPI[Classic API<br/>e.g. BAPI]
  end
  IF -.implemented by.-> W
  FUT[Future released API] -.replaces.-> W
```

Illustrative interface of an anti-corruption layer. The interface is in your domain language;
the implementation hides the classic API.

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise or Private Edition) |
| Target release | 2022 or higher |
| ABAP language version | Interface: ABAP for Cloud Development; implementation: Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects ZIF_PR_CREATOR, ZCL_PR_CREATOR_FACTORY |
| Required released APIs | None in the interface; the implementation uses a classic API |
| Clean Core | Consumer Level A; implementation Level B |
| Known limitations | Error mapping, commit handling and transactional behaviour of the classic API must be analysed per API |
| Verification | Illustrative or pseudocode |

```abap
INTERFACE zif_pr_creator PUBLIC.
  TYPES: BEGIN OF ty_item,
           article  TYPE c LENGTH 40,
           quantity TYPE p LENGTH 13 DECIMALS 3,
           site     TYPE c LENGTH 4,
         END OF ty_item,
         tt_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.
  METHODS create
    IMPORTING items         TYPE tt_items
    RETURNING VALUE(result) TYPE string   " requisition number
    RAISING   zcx_pr_creation_failed.
ENDINTERFACE.
```

**Consequences.**
- (+) ABAP Cloud code stays clean; dependency is in one place; replaceable.
- (+) Your model stays stable even if the classic API changes.
- (-) More objects; transactional pitfalls (classic APIs may commit or use update tasks that
  do not fit the RAP save sequence; analyse and test).
- (-) Wrappers tend to become permanent unless governed.

**When not to use.** A released API exists (use it); the "wrapper" would expose an internal
table write (that is still a Level D risk).

**Related patterns.** P01, P04, P11 (the remote equivalent), P12.

---

## P04 Strangler fig for legacy ABAP

**Context.** A large classic custom application (for example a 15-year-old purchasing
cockpit with hundreds of includes, direct table updates and SAP GUI screens) must move to a
clean core. A big-bang rewrite is too risky.

**Problem.** How do you replace a legacy application gradually while the business keeps
working?

**Forces.** Risk of big-bang versus cost of running old and new in parallel; data consistency
between old and new; user acceptance.

**Solution.** Apply the strangler fig approach: identify seams, build new functionality
around the old system and move capability slice by slice until the old code can be removed
(SRC-PATTERN-007). In SAP terms:

1. Inventory the legacy code with usage data and ATC Clean Core findings; retire unused parts
   first ([SAP-CC-BROWNFIELD-001](../03-Clean-Core/05-clean-core-brownfield-remediation.md)).
2. Choose slices by **process step** (for example "approve proposal") or **user group**
   (one buying department first).
3. Build each slice as P01 on-stack RAP (or P02 where appropriate) on released APIs.
4. Route users: new Fiori app in the launchpad for the slice, old transaction hidden for that
   group, controlled with P06 toggles where behaviour switches inside shared code.
5. Share data through the same tables during transition only where unavoidable; prefer
   moving ownership of a data set with the slice.
6. Delete old code per slice; track the remaining legacy as a KPI.

**Clean Core level.** Moves the landscape from B/C/D towards A; intermediate states contain
P03 wrappers.

**SAP technologies.** ATC Clean Core checks, usage statistics (for example SCMON, check
availability in your release), RAP, Fiori launchpad roles, released APIs, P06 toggles.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  U[Users] --> R{Routing<br/>role / toggle}
  R -->|slice 1, 2 done| N[New RAP apps<br/>Level A]
  R -->|remaining| L[Legacy cockpit<br/>Level C/D]
  N --> DATA[(SAP data via<br/>released APIs)]
  L --> DATA
  L -. shrinks each release .-> X[Removed]
```

**Example.** The purchasing cockpit is split into four slices: proposal worklist (P13 read
model), proposal approval (RAP actions), PO creation (released API, P03 until then),
monitoring (P16 jobs). After slice 4, the old Z transaction is deleted.

**Consequences.**
- (+) Lower risk; value delivered early; learning between slices.
- (-) Parallel run costs; temporary inconsistencies; needs discipline to actually delete code.

**When not to use.** Small applications (rewrite or retire directly); code that will be
replaced by standard SAP functionality anyway.

**Related patterns.** P01, P03, P06, P13.

---

## P05 Configuration via business configuration

**Context.** A custom extension has settings (thresholds, mappings, allowed values) that
business key users should maintain, in a controlled and transportable way, without SAP GUI
table maintenance (SM30) in ABAP Cloud.

**Problem.** How do you provide maintainable, transportable custom configuration in ABAP
Cloud?

**Forces.** Key-user self-service versus change control; customizing transports versus
direct maintenance; consistent UX.

**Solution.** Create configuration tables with delivery class C, a RAP BO and service binding
over them, and a **business configuration maintenance object** that declares the service as
relevant for business configuration. In the SAP BTP ABAP environment and S/4HANA Cloud Public
Edition, the maintenance object is listed in the **Custom Business Configurations** app
(SRC-PATTERN-008). ADT offers a generator ("Generate ABAP Repository Objects" for a
maintenance object) that creates the RAP stack and transport handling (SRC-PATTERN-008,
SRC-PATTERN-009). For on-premise and Private Edition, business configuration maintenance
objects are available from 2022 with customizing transports (SRC-PATTERN-009).

> **Unverified:** Whether the generic Custom Business Configurations app is available
> on-premise and Private Edition in 2023 and later releases, or a dedicated Fiori app per
> maintenance object is still needed, could not be confirmed. Check SAP Help for your release.

**Clean Core level.** A.

**SAP technologies.** Business configuration maintenance object, RAP, customizing
transport, Custom Business Configurations app (cloud), ADT generator.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  KU[Key user] --> APP[Custom Business<br/>Configurations app<br/>or generated Fiori app]
  APP --> SB[Service binding<br/>relevant for business configuration]
  SB --> BO[RAP BO over<br/>config table, delivery class C]
  BO --> TR[Customizing transport]
  EXT[Extension logic] -->|reads| BO
```

**Example.** Threshold per merchandise category above which a replenishment proposal needs
manual approval; buyers' key user maintains it in development client and transports it.

**Consequences.**
- (+) Clean, transportable, auditable; consistent UI.
- (-) More objects than an SM30 view; generator output must be reviewed.

**When not to use.** Values that change daily as business data (model them as master data or
app data instead); technical secrets (never in config tables).

**Related patterns.** P06, P01.

---

## P06 Feature toggles

**Context.** New behaviour must be switched on for a subset of company codes, sites or users,
or switched off quickly if problems occur, without a new transport. Common in P04 strangler
migrations.

**Problem.** How do you separate deployment of code from release of behaviour?

**Forces.** Flexibility versus complexity and test effort (every toggle doubles paths);
toggles that are never removed.

**Solution.** For ABAP extensions: keep toggles in a business configuration table (P05)
with a key (toggle name plus scope such as sales organisation or plant), read them through a
small toggle service class, and use RAP **feature control** (global or instance) to enable or
hide actions and fields in the UI. Give each toggle an owner and a removal date. For
side-by-side apps, use the platform's feature flag capability where available; SAP has
published samples for a feature flags service on SAP BTP (SRC-PATTERN-016).

> **Expert judgment:** No released ABAP Cloud API specifically for customer feature toggles
> was found in the sources reviewed; the configuration-table approach above is a design
> recommendation. Switch Framework objects are an SAP delivery mechanism, not a customer
> feature toggle tool.

> **Unverified:** Current availability and name of the SAP BTP Feature Flags service in the
> service catalogue; check the SAP Discovery Center before planning on it.

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA or SAP BTP ABAP environment |
| Target release | S/4HANA 2022 or higher; ABAP environment current |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects ZFEATURE_TGL (table), ZCL_FEATURE_TOGGLE |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | No caching shown; scope model simplified to one key |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_feature_toggle DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS is_active
      IMPORTING toggle        TYPE zfeature_tgl-toggle_name
                scope         TYPE zfeature_tgl-scope_value
      RETURNING VALUE(result) TYPE abap_boolean.
ENDCLASS.

CLASS zcl_feature_toggle IMPLEMENTATION.
  METHOD is_active.
    SELECT SINGLE @abap_true FROM zfeature_tgl
      WHERE toggle_name = @toggle
        AND ( scope_value = @scope OR scope_value = '*' )
        AND active = @abap_true
      INTO @result.
  ENDMETHOD.
ENDCLASS.
```

In a RAP behaviour implementation, `get_global_features` or `get_instance_features` can call
such a class to disable an action such as `approveWithNewRule` when the toggle is off.

**Clean Core level.** A.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  CFG[(Toggle table<br/>via P05)] --> SVC[Toggle service class]
  SVC --> FC[RAP feature control]
  SVC --> LOGIC[Branch in logic]
  FC --> UI[Fiori UI shows/hides action]
```

**Consequences.**
- (+) Safe rollout per site or company; quick switch-off.
- (-) Test both paths; remove toggles after rollout or they become hidden configuration.

**When not to use.** Permanent business variants (that is configuration, P05); security
decisions (use authorisations).

**Related patterns.** P04, P05.

---

## P07 Key-user extensibility first

**Context.** The requirement is an extra field, a simple validation, a UI change or a
simple report, and the system offers key-user (in-app) extensibility.

**Problem.** How do you meet simple requirements with the least custom development and
lifecycle cost?

**Forces.** Speed and business ownership versus the limits of key-user tools; risk of many
uncoordinated key-user changes.

**Solution.** Check key-user tools before writing developer code: custom fields (with
propagation to released business contexts), custom logic in released BAdIs via the key-user
editor, UI adaptation, custom CDS views and custom analytical queries. Govern them like code:
naming, transport through adaptation transport organiser or software collections as offered
in your deployment, and a catalogue of key-user changes. Escalate to P01 only when limits are
reached.

**Clean Core level.** A.

**SAP technologies.** Custom Fields app, Custom Logic app, Custom CDS Views app, UI
adaptation, Extensibility Inventory/related apps (availability varies by deployment; verify).

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  REQ[Requirement] --> F{Field / UI /<br/>simple logic?}
  F -- yes --> KU[Key-user tools]
  KU --> OK{Limits reached?}
  OK -- no --> DONE[Done, governed]
  OK -- yes --> P01[P01 developer extension]
  F -- no --> P01
```

**Example.** Add a "sustainability label" field to the article and to purchase order items
with key-user custom fields, instead of an append structure and a user exit.

**Consequences.**
- (+) Fast, upgrade-stable, owned by business.
- (-) Limited logic; key-user changes can sprawl without governance.

**When not to use.** Complex logic, new data models with own lifecycle, integration.

**Related patterns.** P01, P05.

---

## Interview questions and answers

1. **Q: Your team wants to call a classic BAPI from ABAP Cloud. What do you do?** A: Check for a
   released successor first; if none, a classic wrapper with a released interface, registered
   with a retirement trigger; analyse commit behaviour.
2. **Q: What is the difference between a wrapper and an anti-corruption layer?** A: A wrapper is
   the technical isolation of a non-released object; an anti-corruption layer adds model
   translation so your domain model stays independent. A good SAP wrapper is both.
3. **Q: How do you migrate a large Z application without a big bang?** A: Strangler fig with
   slices, routing, toggles, and deletion of old code per slice.
4. **Q: How do key users maintain your extension's settings in ABAP Cloud?** A: Business
   configuration maintenance object over a delivery-class-C table, maintained in the Custom
   Business Configurations app (cloud) or a generated app, recorded on customizing transports.
5. **Q: When do you pick side-by-side over on-stack?** A: Independent lifecycle, external users,
   scaling, non-ABAP skills or multi-system scope; not when you need the S/4HANA transaction.

## Exercises with reference solutions

**Exercise 1.** Choose a pattern for: "Buyers want to see an extra 'season code' in the
purchase order Fiori app and filter by it."
*Reference:* P07 custom field enabled for the purchasing business context and UI; no
developer code.

**Exercise 2.** Design toggles for switching a new approval rule on per purchasing
organisation, including removal.
*Reference:* P05 config table with toggle name, purchasing organisation (scope) and active
flag; P06 service class; RAP instance feature control; removal date in the toggle register;
test both paths.

## References

| Source ID | Supports |
| --- | --- |
| SRC-CC-001 | Clean Core levels |
| SRC-CC-024, SRC-CC-025, SRC-RAP-022 | Wrapper tutorials, BAPI_PR_CREATE example |
| SRC-EA-010 | Extension methodology domains |
| SRC-PATTERN-007 | Strangler fig |
| SRC-PATTERN-008, SRC-PATTERN-009 | Business configuration maintenance objects |
| SRC-PATTERN-016 | Feature flags sample on SAP BTP |

## Verification

- Last verification date: 2026-12-15
- Documentation-verified: business configuration maintenance objects (cloud), wrapper
  approach, Clean Core levels.
- Requires target-system verification: released CDS view and API names for the examples,
  on-premise business configuration UI in 2023+, SCMON availability, key-user app names per
  deployment, SAP BTP feature flags service status.
