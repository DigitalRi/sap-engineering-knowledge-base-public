---
id: SAP-CC-DECISIONS-001
title: Clean core decision trees for common extension scenarios
domain: CC
type: guide
difficulty: advanced
priority: P0
prerequisites:
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-CC-LEVELS-001
  - SAP-CC-ATC-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CC-CHEATSHEET-001
  - SAP-BTP-EXTENSION-DECISION-001
  - SAP-INT-OVERVIEW-001
  - SAP-INT-IDOC-RFC-001
  - SAP-DATA-REPLICATION-001
  - SAP-SCM-PROCESSES-001
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-ENH-CATALOGUE-001
  - SAP-ENH-FINDING-001
  - SAP-EA-ROLE-001
  - SAP-EA-ADR-001
  - SAP-REPL-CATALOGUE-001
  - SAP-REPL-SUCCESSORS-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-EXTENSION-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Level A on-stack options need S/4HANA 2022 or higher; classic options apply to any S/4HANA release"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 10
tags: [clean-core, decision-tree, extensibility, released-api, wrapper, exemption, custom-fields, custom-logic, integration, extraction, forms, ui]
aliases: [clean core decision handbook, extension decision tree, which extension technique]
sources: [SRC-CC-001, SRC-CC-002, SRC-CC-003, SRC-CC-004, SRC-CC-006, SRC-CC-009, SRC-CC-012, SRC-CC-013, SRC-CC-014, SRC-CC-018, SRC-CC-020, SRC-CC-022]
---

# Clean core decision trees for common extension scenarios

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 10 hours (at 10 h/week: 1 week) to work through all trees with your own examples |
| Market relevance | High - these are the daily decisions of a senior consultant or clean core architect |
| Future relevance | High - the trees stay valid while SAP releases more APIs; only the outcomes shift towards Level A |
| Clean Core relevance | Each tree ends in a level and a technique |
| Products and releases | S/4HANA on-premise and private cloud 2022+ for Level A on-stack; public cloud and BTP have only the Level A branches |
| Deployment models | On-premise, private cloud (all branches); public cloud and BTP ABAP environment (Level A branches only) |

## 1. Executive summary

This guide turns the clean core level concept (SAP-CC-LEVELS-001) into decisions. It contains one **master tree** and **fifteen scenario trees**: the eleven scenarios required by the project specification (missing APIs, missing fields, enhancing standard logic, unreleased tables, implicit enhancements, function modules without successors, table-reading reports, legacy interfaces, performance conflicts, insufficient extension points, temporary exceptions) and four common build types (custom fields, forms and output, data extraction, UI changes). Each tree gives:

- how to **investigate**,
- the **options** with resulting **level** and **technique**,
- how to **document** an exception and **plan remediation**.

> **Recommended practice:** Always walk the options from the top: SAP standard, then Level A, then B, then C. Level D is an exception that needs an owner, an expiry date and a remediation plan. SAP's own recommendation is "BTP-first" and the highest possible level (SRC-CC-009).

> **SAP official:** Wrapping an unreleased object does not make the wrapped dependency clean. ABAP Cloud code that uses the released wrapper is Level A; the part of the wrapper that calls the SAP object is Level B only if that object is a nominated classic API (SRC-CC-001, author reply). Every tree below follows that rule.

## 2. Learning objectives

- Apply a consistent investigation sequence before choosing a technique.
- Choose the highest achievable level for each scenario and justify it.
- Recognise when a wrapper is appropriate and when it only hides debt.
- Write an exception record that a reviewer and an auditor can follow.
- Plan the retirement of every exception.

## 3. Prerequisites

- [Clean Core Levels A to D](01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [ATC clean core governance](02-atc-clean-core-governance.md) (SAP-CC-ATC-001) for how findings are measured
- [Wrapper pattern](04-wrapper-pattern.md) (SAP-CC-WRAPPER-001) for the wrapper branch

## 4. The standard investigation sequence

Use these steps in every scenario. They are referenced as **INV-1** to **INV-7** in the trees.

| Step | Question | Where to look |
| --- | --- | --- |
| INV-1 | Can SAP standard or configuration meet the need? | Fit-to-standard workshop, SAP Best Practices, configuration (SPRO) |
| INV-2 | Is there a key user tool for it? | Custom Fields, Custom Logic, Custom CDS Views, Custom Business Objects apps (S/4HANA) |
| INV-3 | Is there a released API or extension point? | ADT: API state of the object and *Released Objects* tree; SAP Business Accelerator Hub; Cloudification Repository viewer (SRC-CC-003) |
| INV-4 | Is there a classic API? | Cloudification Repository viewer, filter *Classic API* (SRC-CC-003); SAP Note 3578329 for frameworks (SRC-CC-018) |
| INV-5 | What is the successor of a deprecated or "no API" object? | ATC message of *Usage of APIs*; successor info in the JSON (SRC-CC-002) |
| INV-6 | Has someone asked SAP for it? | SAP Customer Influence; existing requests for the API (SRC-CC-014 mentions SAP Influence for missing APIs) |
| INV-7 | Does an internal wrapper already exist in your system? | Your wrapper packages and wrapper register |

## 5. Master decision tree

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    R["New requirement"] --> S{"INV-1: Standard or<br/>configuration fits?"}
    S -- yes --> STD["Use standard<br/>(no extension)"]
    S -- no --> K{"INV-2: Key user<br/>tool fits?"}
    K -- yes --> A1["Level A<br/>key user extensibility"]
    K -- no --> RA{"INV-3: Released API /<br/>extension point?"}
    RA -- yes --> SB{"Needs separate lifecycle,<br/>external users or non-ABAP?"}
    SB -- yes --> A2["Level A<br/>side-by-side on SAP BTP"]
    SB -- no --> A3["Level A<br/>ABAP Cloud on-stack"]
    RA -- no --> CA{"INV-4: Classic API?"}
    CA -- yes --> W{"Consumer can be<br/>ABAP Cloud?"}
    W -- yes --> WB["Wrapper (B) +<br/>ABAP Cloud consumer (A)"]
    W -- no --> B["Level B<br/>classic ABAP"]
    CA -- no --> I{"Internal object<br/>(not 'no API')?"}
    I -- yes --> C["Level C via wrapper<br/>+ exemption + changelog"]
    I -- no --> D["Redesign, or Level D as<br/>time-boxed exception"]
```

Outcome summary:

| Outcome | Level | Technique | Governance |
| --- | --- | --- | --- |
| Standard | n/a | Configuration | None |
| Key user | A | Fiori key user apps | Normal |
| ABAP Cloud on-stack | A | Developer extensibility, RAP, CDS, released BAdIs | Normal |
| Side-by-side | A | CAP or ABAP Cloud on BTP, released remote APIs (C2), events | Normal |
| Wrapper of classic API | B (wrapper), A (consumer) | Released custom wrapper | Wrapper register |
| Classic ABAP | B | Classic APIs and frameworks | Normal; recorded as classic |
| Wrapper of internal object | C (wrapper), A (consumer) | Released custom wrapper | Exemption, changelog check, retirement trigger |
| Modification, enhancement point, table write | D | Avoid | Time-boxed exception, remediation plan, board approval |

## 6. Scenario trees

### 6.1 No released API is available

**Investigate:** INV-3 across all object types (CDS view, RAP BO interface, class, BAdI, OData/SOAP service), INV-4, INV-6, INV-7. Search by business term, not by table name: released views rarely share table names.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["No released API found"] --> B{"Released API in a newer<br/>release or FPS?"}
    B -- yes --> B1["Plan upgrade or interim wrapper<br/>with retirement trigger = upgrade"]
    B -- no --> C{"Classic API exists?"}
    C -- yes --> C1["Wrapper over classic API<br/>(wrapper B, consumer A)"]
    C -- no --> D{"Read only?"}
    D -- yes --> D1["Wrapper: custom CDS or class<br/>over internal object (C)"]
    D -- no --> E{"Write via SAP<br/>business logic possible?"}
    E -- yes --> E1["Wrapper calling internal API<br/>that runs SAP logic (C)"]
    E -- no --> F["Redesign or<br/>side-by-side alternative"]
    D1 --> G["Exemption + influence request"]
    E1 --> G
```

| Option | Level | Technique | Notes |
| --- | --- | --- | --- |
| Newer release has it | A after upgrade | Upgrade or interim wrapper | Record the API name in the remediation item |
| Classic API | B wrapper, A consumer | Wrapper class released with C1 for cloud development | See SAP-CC-WRAPPER-001 |
| Internal object, read | C | Wrapper CDS view or class | Changelog check before upgrades (SRC-CC-006) |
| Internal object, write through SAP logic | C | Wrapper | Never write tables directly |
| No safe way | D or redesign | Redesign | Board decision |

**Document:** missing API name and business object, what was searched, influence request ID, chosen option, level, expiry. **Remediate:** retirement trigger "SAP releases API X" checked every release.

### 6.2 A released API lacks a required field

**Investigate:** Is the field in another released view of the same business object (for example a different `I_` view or a text view)? Is the released view **C0** (extend) released so you can add fields? Is it a custom field that key user tools can add?

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Released API lacks field"] --> B{"Field is your own<br/>custom field?"}
    B -- yes --> B1["Key user Custom Fields app:<br/>enable for the API/view (A)"]
    B -- no --> C{"Field in another released<br/>view of same object?"}
    C -- yes --> C1["Custom CDS view entity joining<br/>released views (A)"]
    C -- no --> D{"Released view is C0<br/>extendable?"}
    D -- yes --> D1["CDS view extension<br/>(developer extensibility, A)"]
    D -- no --> E{"Field from classic API?"}
    E -- yes --> E1["Wrapper over classic API (B),<br/>join in consumer (A)"]
    E -- no --> F["Wrapper view on internal<br/>object for that field only (C)"]
```

| Option | Level | Technique |
| --- | --- | --- |
| Custom field enabled for the view or service | A | Key user Custom Fields app (field usage for the business context) |
| Join released views | A | Custom CDS view entity in ABAP Cloud |
| Extend C0-released view | A | `EXTEND VIEW ENTITY` in ABAP Cloud (C0 contract, SRC-CC-013) |
| Classic API source | B wrapper | Wrapper |
| Internal source | C wrapper | Narrow wrapper exposing only the missing field and keys |

> **Recommended practice:** Keep the Level C part as small as possible: a wrapper that returns *only* the missing field and the key lets the rest of the model stay Level A, and the wrapper is easy to delete when SAP adds the field.

### 6.3 Standard SAP logic needs to be enhanced (custom logic)

**Investigate:** released BAdIs for the business object (ADT, Business Accelerator Hub, key user *Custom Logic* app); RAP BO extensibility (C0-released behavior definitions); classic BAdIs, customer exits, BTEs and their status in SAP Note 3578329 (SRC-CC-018).

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Change standard behaviour"] --> B{"Released BAdI in<br/>Custom Logic app?"}
    B -- yes --> B1["Key user custom logic (A)"]
    B -- no --> C{"Released BAdI or RAP BO<br/>extension point (C0)?"}
    C -- yes --> C1["Developer extensibility<br/>in ABAP Cloud (A)"]
    C -- no --> D{"Can it run asynchronously<br/>after the fact?"}
    D -- yes --> D1["React to released business<br/>event, on-stack or BTP (A)"]
    D -- no --> E{"Classic BAdI / user exit /<br/>BTE recommended in 3578329?"}
    E -- yes --> E1["Classic implementation using<br/>classic APIs only (B)"]
    E -- no --> F["See 6.10: extension point<br/>does not cover requirement"]
```

| Option | Level | Example (purchasing) |
| --- | --- | --- |
| Key user custom logic | A | Validation of a custom field on the purchase order, if a released BAdI is offered in the Custom Logic app for that context (verify in your release) |
| Developer extensibility | A | Implementing a released BAdI in ABAP Cloud |
| Business event reaction | A | Notify a planner when a purchase order is changed, using a released business event (verify event availability) |
| Classic BAdI | B (if it calls only classic APIs) | `ME_PROCESS_PO_CUST` checks in the purchase order |
| Classic BAdI using internal objects | C | Same BAdI, but reading `EKBE` directly |

> **Expert judgment:** Before choosing a classic BAdI for synchronous validation, ask whether the requirement truly must block the save. Many "must validate" requirements become "must notify" after discussion, which opens the Level A event-based option.

### 6.4 A business requirement depends on an unreleased table

**Investigate:** INV-3 by business term; INV-5 for successor views (the *Usage of APIs* error message and quick fixes point to successors, SRC-CC-002, SRC-CC-020); check if the data is configuration (C3-released tables can be read by configuration tools, SRC-CC-013).

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Needs unreleased table T"] --> B{"Released successor view<br/>(ATC message / quick fix)?"}
    B -- yes --> B1["Use successor view (A)<br/>apply quick fix in classic code"]
    B -- no --> C{"Read or write?"}
    C -- write --> W{"BAPI / RAP BO /<br/>classic API for write?"}
    W -- yes --> W1["Call it via wrapper<br/>(B), consumer A"]
    W -- no --> W2["Stop: direct write is D.<br/>Redesign or SAP request"]
    C -- read --> R{"Classic API exposes it?"}
    R -- yes --> R1["Wrapper (B)"]
    R -- no --> R2["Wrapper CDS view on T (C)<br/>+ exemption + changelog"]
```

| Case | Level | Technique |
| --- | --- | --- |
| Successor CDS view | A (ABAP Cloud) / no finding (classic) | Use the view; quick fix where offered |
| Read via classic API | B | Wrapper |
| Read via wrapper view on the table | C | Wrapper CDS view with own access control |
| Write directly | D | Not acceptable as a design; only as documented legacy |

### 6.5 An existing implementation uses an implicit enhancement

**Investigate:** what the enhancement does (read, validate, change data, change flow); whether a BAdI, user exit or released extension point exists at or near that spot; whether the logic is still needed (usage statistics, business owner).

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Implicit enhancement found (D)"] --> U{"Still used / needed?"}
    U -- no --> DEL["Delete (best outcome)"]
    U -- yes --> B{"Released BAdI / RAP<br/>extension covers it?"}
    B -- yes --> B1["Re-implement in ABAP Cloud (A)"]
    B -- no --> C{"Classic BAdI or exit<br/>covers it?"}
    C -- yes --> C1["Move logic to BAdI/exit;<br/>clean its calls to B"]
    C -- no --> E{"Can logic move to event,<br/>job or side-by-side?"}
    E -- yes --> E1["Re-architect (A)"]
    E -- no --> F["Keep as D with exemption,<br/>owner, expiry, influence request"]
```

> **SAP official:** Both implicit and explicit enhancements are not recommended and belong to Level D (SRC-CC-001, author reply). Code added to an SD user-exit include through an implicit enhancement point is also Level D, even if the exit itself is acceptable under SAP Note 3589866 (SRC-CC-022).

**Remediation priority:** implicit enhancements in high-change SAP areas (pricing, availability check, purchasing document processing) first, because SAP is more likely to change the surrounding code.

### 6.6 A standard function module has no released replacement

**Investigate:** INV-4 (is it a classic API?), INV-5 (successor named in the "no API" error), INV-3 for a functional successor in a different object type (RAP BO interface, class, CDS view).

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Needs SAP function module F"] --> B{"F classified?"}
    B -- "Classic API" --> B1["Wrapper over F (B)<br/>or direct use in classic code (B)"]
    B -- "No API" --> C{"Successor named?"}
    C -- yes --> C1["Use successor"]
    C -- no --> C2["Redesign; F usage is D"]
    B -- "Not classified" --> D{"Transactional-consistent<br/>needed (RAP)?"}
    D -- yes --> D1["Avoid in RAP; find classic API<br/>marked transactional-consistent"]
    D -- no --> D2["Wrapper (C) + exemption<br/>+ changelog check"]
```

> **Technical restriction:** Classic APIs classified as **transactional-consistent** can be used in RAP-based applications (SRC-CC-002). Calling an unclassified function module inside a RAP save sequence risks implicit commits or updates in the wrong phase; check the RAP transactional model before wrapping it.

### 6.7 A custom report directly reads multiple SAP tables

**Investigate:** list tables and fields; map each to released views (use quick fixes, SRC-CC-020); decide the target UI (Fiori elements vs classic ALV); check whether a standard Fiori app or analytical query already covers the need.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Report reads tables (C)"] --> S{"Standard app or<br/>analytical query fits?"}
    S -- yes --> S1["Retire report"]
    S -- no --> B{"All fields in<br/>released views?"}
    B -- yes --> U{"Fiori acceptable?"}
    U -- yes --> U1["Custom CDS + RAP query /<br/>Fiori elements (A)"]
    U -- no --> U2["Classic report on released<br/>views + SALV classic API (B)"]
    B -- no --> P{"Missing fields few?"}
    P -- yes --> P1["Released views + narrow<br/>wrapper for gaps (C part only)"]
    P -- no --> P2["Keep C, wrap table access in<br/>one class, plan per release"]
```

Example (retail, illustrative): a "generic article open purchase quantity" report joins `MARA`, `EKKO`, `EKPO` and `EKET`. Target: a CDS view entity over released product and purchase order item and schedule line views, with a Fiori elements list report. Released view coverage for article variant relationships and schedule lines must be verified in your release; if a gap remains, wrap only that part.

> **Recommended practice:** In classic code, replacing table reads with released views removes the Level C findings even if the report stays classic. That is a cheap step from C to B that can be done before a full Fiori rewrite.

### 6.8 A legacy interface requires modernization

**Investigate:** direction, protocol (file, RFC, IDoc, SOAP, proxy), volume and latency, partner capabilities, what SAP objects the receiving or sending code touches, whether a released communication scenario exists (C2-released OData/SOAP services, SRC-CC-013) or a released business event.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Legacy interface"] --> B{"Released remote API<br/>(C2) or event fits?"}
    B -- yes --> B1["Released API / event via<br/>Integration Suite or direct (A)"]
    B -- no --> C{"Standard IDoc or BAPI<br/>fits?"}
    C -- yes --> C1["IDoc / BAPI (B),<br/>extensions via IDoc enhancement (B)"]
    C -- no --> D{"Custom logic needed<br/>on S/4HANA side?"}
    D -- yes --> D1["Custom RAP BO + custom OData<br/>in ABAP Cloud (A), wrappers if gaps"]
    D -- no --> D2["Mapping only in Integration<br/>Suite / middleware"]
```

| Legacy pattern | Typical level | Modern target |
| --- | --- | --- |
| Custom RFC module writing SAP tables | D | Released API or RAP BO via wrapper |
| Custom RFC module reading internal tables | C | Released OData API or custom RAP query (A) |
| IDoc (standard or with extension segments) | B (SRC-CC-001 author reply) | Keep, or move to released API when the partner can |
| File interface with custom report | C or D (depends on code) | Released API plus Integration Suite |

> **Expert judgment:** IDoc is Level B, so replacing a working IDoc interface only for clean core reasons rarely pays off. Replace it when the partner, the volume or the business process changes.

### 6.9 A performance requirement conflicts with recommended practice

**Investigate:** measure first (SQL trace, ABAP profiler) using the released option; identify whether the cost is in the view stack, missing filters, unnecessary associations, or the access pattern (row-by-row calls).

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Released option too slow"] --> M{"Measured, with filters<br/>pushed down?"}
    M -- no --> M1["Optimize: filters, projections,<br/>set-based access, buffering"]
    M -- yes --> B{"Custom CDS on released<br/>views fast enough?"}
    B -- yes --> B1["Custom CDS view entity (A)"]
    B -- no --> C{"AMDP on C4-released<br/>objects possible?"}
    C -- yes --> C1["AMDP in ABAP Cloud (A)<br/>verify C4 objects"]
    C -- no --> D{"Analytical, not<br/>transactional?"}
    D -- yes --> D1["Replicate (CDC) to analytics<br/>platform; compute there (A)"]
    D -- no --> E["Wrapper with optimized internal<br/>access (C), documented trade-off"]
```

| Option | Level | Trade-off |
| --- | --- | --- |
| Optimize use of released API | A | Effort; usually enough |
| Custom CDS over released views | A | View stack depth |
| AMDP using C4-released objects | A | Only objects with C4 contract (SRC-CC-013); which ones exist: **requires verification** |
| Move to analytics side | A | Latency, extra platform |
| Wrapper with optimized internal access | C | Upgrade risk; changelog checks |

> **Expert judgment:** Never accept "performance" as a reason for Level C or D without a measurement attached to the exception record.

### 6.10 A released extension point does not cover the requirement

**Investigate:** which part is missing (data not passed, wrong timing, no ability to change a value); whether a different released extension point, a RAP determination or validation on a C0-extendable BO, or an event covers it; whether the requirement can be reshaped.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Released BAdI insufficient"] --> B{"Missing data only?"}
    B -- yes --> B1["Read missing data via released<br/>API inside the BAdI (A)"]
    B -- no --> C{"Different timing<br/>acceptable?"}
    C -- yes --> C1["Other released extension point<br/>or business event (A)"]
    C -- no --> D{"Classic BAdI/exit at<br/>right point?"}
    D -- yes --> D1["Classic implementation (B/C)"]
    D -- no --> E["Request SAP extension point;<br/>interim exception (D) or no-build"]
```

**Document:** the released extension point tried, what it lacked, and the influence request. This is the evidence SAP and your board need.

### 6.11 A project requires a temporary clean core exception

**Investigate:** why no higher level works (link the scenario tree used), business impact of not building, cost of the cleaner option, expiry trigger.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Exception requested"] --> B{"Higher-level option<br/>documented and rejected?"}
    B -- no --> B1["Return to scenario tree"]
    B -- yes --> C{"Level C or D?"}
    C -- C --> C1["Tech lead approves;<br/>ATC exemption; changelog check"]
    C -- D --> C2["Clean core board approves;<br/>expiry max one release cycle"]
    C1 --> R["Register in tech debt list<br/>with retirement trigger"]
    C2 --> R
    R --> M["Review at each release<br/>and at expiry"]
```

**Exception record template** (store with the remediation backlog and reference it in the ATC exemption reason):

| Field | Example |
| --- | --- |
| Exception ID | CCX-2026-014 |
| Object(s) | `ZCL_PO_SCHED_WRAPPER` (example custom object) |
| Level and finding | C: read of SAP table for schedule line data |
| Scenario tree | 6.4 |
| Options rejected and why | No released view with field X in release 2023; no classic API |
| Business owner | Purchasing process owner |
| Technical owner | Team lead, procurement extensions |
| Approval | Tech lead (C) or clean core board (D), date |
| Expiry / retirement trigger | Upgrade to 2025 or SAP releases a view with field X |
| Influence request | Reference number |
| Upgrade check | Included in changelog run (SRC-CC-006) |

### 6.12 Custom fields

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["New field on SAP object"] --> B{"Supported in Custom<br/>Fields app?"}
    B -- yes --> B1["Key user custom field (A),<br/>enable for UIs, APIs, reports"]
    B -- no --> C{"C0-released extension<br/>include / RAP BO?"}
    C -- yes --> C1["Developer extensibility:<br/>extend released objects (A)"]
    C -- no --> D{"Classic customer include<br/>(CI_*) exists?"}
    D -- yes --> D1["Append via customer include (B)<br/>expert judgment, verify"]
    D -- no --> E["Append structure on SAP table<br/>+ screen changes: review, likely C/D"]
```

> **SAP official:** Simple field extensibility use cases should be handled with the key user tools (SRC-CC-014).

> **Expert judgment:** Classic customer includes provided by SAP for extension (for example the `CI_*` includes of purchasing documents) are SAP-intended extension points; their exact level is not stated in the sources read. Check SAP Note 3578329 (SRC-CC-018) before classifying them.

### 6.13 Forms and output

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Form change"] --> B{"Standard output management<br/>form template can be copied?"}
    B -- yes --> B1["Copy and adapt template with<br/>key user form apps (A)"]
    B -- no --> C{"Extra data needed?"}
    C -- yes --> C1["Custom fields enabled for<br/>form data source (A)"]
    C -- no --> D["Classic form (Adobe / Smart<br/>Forms) with own data retrieval"]
    D --> E{"Retrieval via released or<br/>classic APIs only?"}
    E -- yes --> E1["Level B"]
    E -- no --> E2["Level C (table reads)"]
```

> **Unverified:** The level SAP assigns to Smart Forms and SAPscript as technologies is not stated in the sources read for this module; it is listed in SAP Note 3578329 (SRC-CC-018). The level of the **data retrieval code** follows the normal API rules either way.

### 6.14 Data extraction (analytics, IBP, data platforms)

The learner profile includes CDC-based extraction and SAP IBP integration; this tree is the clean core view of those designs.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Extract S/4HANA data"] --> B{"Released extraction-enabled<br/>CDS view exists?"}
    B -- yes --> B1["Use it via ODP / CDC (A)"]
    B -- no --> C{"Custom CDS view entity on<br/>released views possible?"}
    C -- yes --> C1["Custom extraction view with<br/>dataExtraction + CDC annotations (A)<br/>verify allowed in ABAP Cloud"]
    C -- no --> D{"Classic extractor<br/>(SAP DataSource)?"}
    D -- yes --> D1["Classic DataSource (B/C,<br/>check 3578329)"]
    D -- no --> E["Custom CDS on tables (C)<br/>in wrapper package"]
```

| Option | Level | Notes |
| --- | --- | --- |
| SAP-delivered released extraction views | A | Annotations `@Analytics.dataExtraction.enabled` and CDC delta; see 05-CDS |
| Custom view entity on released views with extraction annotations | A if permitted in ABAP Cloud in your release | **Requires verification** per release |
| Classic SAP DataSources | Per SAP Note 3578329 | Not verified here |
| Custom CDS view on SAP tables with CDC | C | Common in brownfield IBP and data platform integrations; wrap and record |

> **Expert judgment:** CDC delta on a custom view over SAP tables is technically attractive and very common. In level terms it is Level C: the view depends on internal tables whose structure can change. Keep such views in a wrapper package, list them in the exception register, and include them in changelog runs.

### 6.15 UI changes

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["UI change"] --> B{"Fiori app: hide, move,<br/>rename, add custom field?"}
    B -- yes --> B1["Key user UI adaptation (A)"]
    B -- no --> C{"Fiori app needs new<br/>logic or sections?"}
    C -- yes --> C1["Developer adaptation of the app<br/>(UI5 flexibility) on released<br/>extension points (A)"]
    C -- no --> D{"New UI?"}
    D -- yes --> D1["Fiori elements on custom RAP<br/>(A) or BTP app (A)"]
    D -- no --> E{"SAP GUI screen change?"}
    E -- yes --> E1{"Screen BAdI / exit<br/>subscreen exists?"}
    E1 -- yes --> E2["Check exact BAdI classification;<br/>Level B only with evidence"]
    E1 -- no --> E3["Screen modification (D):<br/>avoid"]
```

> **Unverified:** SAP documents `ME_GUI_PO_CUST` for classic purchasing screens, but the [Phase 4 API review](../36-Release-Compatibility/03-release-and-api-evidence-review.md#open-api-and-catalogue-claims) did not confirm a classic-API classification. Existence is not a Level B assignment.

> **Unverified:** The precise SAP naming and release coverage of developer adaptation for SAP Fiori apps differs by release and app. Check the app's extensibility documentation in the SAP Fiori apps reference library.

## 7. Code example: interim wrapper for a missing field (scenario 6.2)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | 2022 or higher |
| ABAP language version | Wrapper view: Standard ABAP; consumer view: ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects: `ZI_POSchedLineGap` (wrapper, Standard ABAP), `ZC_POItemWithGap` (consumer, ABAP Cloud) |
| Required released APIs | `I_PurchaseOrderItemAPI01` (verify); internal SAP table `EKET` used by the wrapper |
| Clean Core | Wrapper: Level C (reads SAP table). Consumer: Level A (uses only released objects, including the wrapper released with C1 for cloud development) |
| Known limitations | Field names and the C1 release of the wrapper must be set and checked in ADT; access control needed on the wrapper |
| Verification | Illustrative or pseudocode |

```cds
// Wrapper view: Standard ABAP package Z_WRAP_PURCHASING (example)
// Exposes ONLY keys plus the missing field. Level C (reads EKET).
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Wrapper: PO schedule line gap field'
define view entity ZI_POSchedLineGap
  as select from eket
{
  key ebeln as PurchaseOrder,
  key ebelp as PurchaseOrderItem,
  key etenr as ScheduleLine,
      dat01 as RequirementDateFromGap   // example field; choose the real gap field
}
```

```cds
// Consumer view: ABAP Cloud package. Level A, as long as the wrapper
// is released (C1, use in cloud development) and everything else is released.
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PO item with gap field'
define view entity ZC_POItemWithGap
  as select from I_PurchaseOrderItemAPI01 as Item
  association [0..*] to ZI_POSchedLineGap as _Gap
    on  _Gap.PurchaseOrder     = Item.PurchaseOrder
    and _Gap.PurchaseOrderItem = Item.PurchaseOrderItem
{
  key Item.PurchaseOrder,
  key Item.PurchaseOrderItem,
      Item.Material,
      _Gap
}
```

**Explanation.** The Level C dependency sits in one small, named object in a wrapper package. The consumer model and the UI on top are Level A. When SAP releases a view containing the field, only the association target changes. `dat01` is an example placeholder for "the field you are missing", not a recommendation; verify every field name in your system. Access controls (DCL) must be written for the wrapper, because a table has none.

## 8. Best practices

1. Record the **tree and branch** used in the design document; reviewers then check the reasoning, not just the outcome.
2. Keep Level C and D parts **small and isolated**.
3. Every exception has an **owner, expiry and retirement trigger**.
4. Revisit all exceptions at **each upgrade**, when SAP releases new APIs.
5. Raise **influence requests** for every missing API you wrap; reference them in exemptions.

## 9. Common mistakes

| Mistake | Better |
| --- | --- |
| Starting from the table name | Start from the business object; released views use business names |
| Wrapping by default | Wrappers are a last resort after released and classic APIs |
| One huge wrapper class per module | One small wrapper per missing capability, so it can be retired |
| Treating IDoc replacement as clean core work | IDoc is Level B; replace for business reasons |
| No measurement in performance exceptions | Attach traces |

## 10. Anti-patterns

- **"Temporary" without expiry.** Every exception without an expiry becomes permanent.
- **Wrapper writing SAP tables.** Still Level D.
- **Moving logic to a Z copy of an SAP program** to avoid a modification finding. The copy drifts and still depends on internal objects.

## 11. Security considerations

- Wrapper views over tables need their own access control; released views bring theirs.
- Side-by-side options need principal propagation or technical users designed per security policy (see 16-Security).

## 12. Testing strategies

- For each exception, a regression test that fails if the wrapped behaviour changes.
- Include wrapper packages in the changelog ATC run before upgrades (SRC-CC-006).

## 13. Real-world enterprise scenarios

1. **Fashion retailer, seasonal purchasing.** Requirement: block purchase orders for articles of an expired season. Tree 6.3: no released BAdI in the Custom Logic app for this check in the customer's release; classic BAdI `ME_PROCESS_PO_CUST` used, reading season data through released product views where possible: Level B, with one Level C read wrapped. Influence request raised.
2. **IBP integration.** Tree 6.14: released extraction views cover most key figures; two custom CDC views on internal tables remain at Level C in a wrapper package, listed in the exception register with retirement trigger "released view available".
3. **Legacy EDI for supplier confirmations.** Tree 6.8: standard IDoc with an extension segment kept (B); custom report that post-processed confirmations by updating schedule lines directly (D) replaced by BAPI-based processing (B).

## 14. Hands-on exercises

1. Choose one real requirement from your work. Walk the master tree and the matching scenario tree; write the exception record if one is needed.
2. Find a released view for three tables your reports read most.
3. Classify three interfaces in your landscape with tree 6.8.

## 15. Exercises with reference solutions

**Exercise 1.** A report needs supplier evaluation scores, which are not in any released view you found, and no classic API exposes them. What do you build?

*Solution:* Tree 6.4 read branch: a narrow wrapper CDS view on the internal table (Level C), released for cloud use if an ABAP Cloud consumer needs it, with access control, exemption, influence request and changelog check. The rest of the report uses released views.

**Exercise 2.** A developer proposes an implicit enhancement in a purchasing function module because "the BAdI is called too late". What do you check?

*Solution:* Tree 6.10: whether missing data or timing is the issue; other released extension points or events; classic BAdIs at the right point. If none, the implicit enhancement is Level D and needs board approval with expiry; ask whether the business can accept the later timing.

**Exercise 3.** Is a custom CDS view with CDC delta on `EKPO` acceptable for an IBP feed?

*Solution:* It works technically and is Level C. Prefer a released extraction view; if none fits, keep it in a wrapper package with an exception record and include it in changelog runs.

## 16. Interview questions and answers

1. **What is your first question for any new extension?** Can standard or configuration do it (fit-to-standard)?
2. **When do you choose side-by-side over on-stack ABAP Cloud?** Separate lifecycle, external users, non-ABAP skills or runtimes, or heavy UI; both are Level A.
3. **A released API lacks one field: what do you do?** Look for another released view, C0 extension, custom field enablement; otherwise a narrow wrapper for that field only.
4. **When is a wrapper wrong?** When a released or classic API exists, or when it wraps a write to SAP tables.
5. **How do you handle a function module classified "no API"?** Use the successor from the ATC message; if none, redesign.
6. **Is a performance argument enough for an exception?** Only with measurements of the released option, pushed-down filters and the custom CDS alternative.
7. **What goes in an exception record?** Object, level, finding, tree path, rejected options, owners, approval, expiry, retirement trigger, influence request.
8. **How do you modernize an RFC interface that writes SAP tables?** Replace the table writes with released APIs or classic APIs (BAPI, RAP BO) behind a wrapper; expose via released or custom RAP OData.
9. **Why keep wrappers small?** Small wrappers isolate the risk, are easy to test and easy to delete when SAP releases the API.
10. **Who approves Level D?** A clean core board or design authority, with expiry; Level C by a technical lead with an ATC exemption (recommended practice).
11. **How do you treat implicit enhancements found in a brownfield system?** Usage check, delete if unused, move to released or classic extension points, otherwise document as D.
12. **How do you validate the resulting level?** Run the clean core ATC variant on the objects; the worst finding gives the level.

## 17. Mastery checklist

- [ ] I can walk the master tree for any requirement.
- [ ] I know the investigation steps INV-1 to INV-7.
- [ ] I can name the level and technique for each scenario branch.
- [ ] I can write a complete exception record.
- [ ] I can explain why a wrapper does not clean its dependency.

## 18. Related topics

- [Clean Core Levels A to D](01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [ATC clean core governance](02-atc-clean-core-governance.md) (SAP-CC-ATC-001)
- [Wrapper pattern](04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [Brownfield remediation](05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [Clean core cheat sheet](06-clean-core-cheat-sheet.md) (SAP-CC-CHEATSHEET-001)

## 19. Official documentation and references

- SRC-CC-004 ABAP Extensibility Guide: use cases related to levels and recommended techniques.
- SRC-CC-001, SRC-CC-009: level definitions and author clarifications.
- SRC-CC-002, SRC-CC-020: ATC classification, successors and quick fixes.
- SRC-CC-003: Cloudification Repository viewer.
- SRC-CC-013: release contracts C0 to C4.
- SRC-CC-018: SAP Note 3578329 (restricted) for technology levels.

## 20. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-High. Level outcomes follow SAP definitions; technique choices are expert judgment within those rules.
- Verified against: SRC-CC-001, SRC-CC-002, SRC-CC-006, SRC-CC-009, SRC-CC-013, SRC-CC-014.
- Not verified: availability of specific released BAdIs, events and views named as examples; levels of Smart Forms, SAPscript, classic DataSources and customer includes (SAP Note 3578329 restricted); whether extraction annotations are permitted on custom view entities in ABAP Cloud in each release; which objects carry the C4 contract.
