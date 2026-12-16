---
id: SAP-PATTERN-CATALOGUE-001
title: "SAP architecture pattern catalogue: overview, pattern format, selection guide and pattern combinations"
domain: PATTERN
type: catalogue
difficulty: advanced
priority: P0
prerequisites:
  - SAP-ARCH-EXTENSIONS-001
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-PATTERN-EXTENSION-001
  - SAP-PATTERN-INTEGRATION-001
  - SAP-PATTERN-DATA-001
  - SAP-EA-ROLE-001
  - SAP-EA-ADR-001
  - SAP-EA-NFR-001
  - SAP-EA-FRAMEWORKS-001
  - SAP-EA-STAKEHOLDERS-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-RAP-EVENTS-001
  - SAP-CDS-CDC-001
  - SAP-RADAR-OVERVIEW-001
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY, BTP_KYMA]
minimum_release: "S/4HANA 2022 for ABAP Cloud on-stack patterns; 2023 for bgPF (see each pattern)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 3
tags: [architecture-patterns, pattern-catalogue, clean-core, extensibility, integration, events, data, background-processing]
aliases: [pattern catalogue, SAP patterns, extension patterns, integration patterns]
sources: [SRC-CC-001, SRC-EA-010, SRC-EA-003, SRC-PATTERN-004, SRC-PATTERN-005, SRC-PATTERN-006, SRC-PATTERN-007, SRC-PATTERN-001, SRC-PATTERN-013, SRC-PATTERN-014]
---

# SAP architecture pattern catalogue

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 3 hours for this overview; 12-15 hours for all pattern documents |
| Market relevance | High - extension, integration and data pattern choices are the core of clean core, technical lead and solution architect interviews (judgment) |
| Future relevance | High - SAP's extension and event strategy is converging on these patterns (SRC-CC-001, SRC-PATTERN-004) |
| Clean Core relevance | Every pattern carries a Clean Core level or a level range |
| Products and releases | S/4HANA 2022+ (on-premise, Private Edition), S/4HANA Cloud Public Edition, SAP Business AI Platform (formerly SAP BTP) runtimes, Integration Suite, Datasphere, Business Data Cloud |
| Deployment models | See each pattern |

## 1. What this catalogue is

A **pattern** is a proven solution to a recurring problem in a context, with known
consequences. This catalogue collects **16 patterns** that recur in S/4HANA extension,
integration and data work, written for an ABAP developer becoming a clean core or solution
architect. Each pattern uses the same format so patterns can be compared and cited in ADRs
("We apply P10 transactional outbox").

The catalogue is split into three documents:

| Document | Patterns |
| --- | --- |
| [Extension patterns](02-extension-patterns.md) (SAP-PATTERN-EXTENSION-001) | P01-P07 |
| [Integration and event patterns](03-integration-and-event-patterns.md) (SAP-PATTERN-INTEGRATION-001) | P08-P12 |
| [Data and processing patterns](04-data-and-processing-patterns.md) (SAP-PATTERN-DATA-001) | P13-P16 |

Industry patterns (strangler fig, anti-corruption layer, event-carried state transfer, CQRS,
transactional outbox, idempotent receiver, API facade) are described in their SAP form: which
SAP technologies implement them, which Clean Core level results, and where SAP's platform
already provides the pattern so you do not build it yourself.

## 2. Pattern format

Each pattern has these fields:

| Field | Content |
| --- | --- |
| Context | The situation in which the problem appears |
| Problem | The question the pattern answers |
| Forces | Competing concerns that make the problem hard |
| Solution | The structure of the answer |
| Clean Core level | Level of the resulting extension (SRC-CC-001); a range where it depends on dependencies |
| SAP technologies | Products, frameworks, released APIs or tools that implement it |
| Diagram | Mermaid diagram of the structure or flow |
| Example | Scenario from retail, fashion, purchasing or supply chain |
| Consequences | Benefits and liabilities |
| When not to use | Situations where another pattern fits better |
| Related patterns | Patterns that combine with or replace it |
| Verification | What was checked; what needs target-system verification |

## 3. The catalogue at a glance

| ID | Pattern | Problem in one line | Clean Core level | Main SAP technologies |
| --- | --- | --- | --- | --- |
| P01 | On-stack RAP extension | New transactional app or logic tightly bound to core data | A | ABAP Cloud, RAP, CDS view entities, released APIs |
| P02 | Side-by-side extension | Logic with its own lifecycle, scale or skills, outside S/4HANA | A (for the S/4HANA side) | CAP or ABAP environment on SAP Business AI Platform, released remote APIs, events |
| P03 | Wrapper / anti-corruption layer | ABAP Cloud code needs a non-released SAP function, or a model must be isolated from a foreign model | A for consumers; B, C (or D) inside the wrapper | Classic ABAP wrapper released C1, interfaces, factories |
| P04 | Strangler fig for legacy ABAP | Replace a large classic custom application gradually | Moves from B/C/D towards A | RAP, released APIs, routing, feature toggles, events |
| P05 | Configuration via business configuration | Custom settings maintained by key users, transportable | A | Business configuration maintenance objects, RAP, customizing transports |
| P06 | Feature toggles | Switch new behaviour on or off without a transport | A (custom implementation) | Business configuration table + toggle class; RAP global feature control; platform feature flag services (verify) |
| P07 | Key-user extensibility first | Simple field, logic or UI changes without developer code | A | Custom fields, custom logic, UI adaptation, custom CDS views |
| P08 | Event notification | Tell other systems that something happened, with minimal coupling | A | RAP business events, SAP standard events, Event Mesh / advanced event mesh, Cloud Application Event Hub |
| P09 | Event-carried state transfer | Consumers need the changed data without calling back | A | RAP custom events with payload, derived events, advanced event mesh |
| P10 | Transactional outbox (RAP events, bgPF) | Emit side effects only if the transaction commits | A | RAP save sequence, RAP business events, bgPF |
| P11 | API facade | Give consumers a stable, secured, simplified API over SAP or legacy APIs | A (if facade uses released APIs) | Integration Suite API Management, RAP service, CAP service |
| P12 | Idempotent inbound integration | Process each incoming message exactly once despite retries | A | Business keys, RAP validations, Cloud Integration idempotent process call, OData repeatable requests (verify per API) |
| P13 | CQRS-style read model with CDS | Fast, safe reads without loading the transactional model | A | CDS view entities on released views, analytical CDS, custom entities |
| P14 | Data product consumption | Use curated SAP data for analytics without custom extraction | A (no S/4HANA code) | SAP Business Data Cloud data products, Datasphere, Databricks, Delta Sharing |
| P15 | Replication vs federation | Decide whether to copy data or query it remotely | A for CDS sources | Datasphere replication flows, remote tables, CDS extraction with CDC |
| P16 | Background processing | Run long or deferred work reliably outside the dialog | A | Application jobs, bgPF |

## 4. Selection guide

The flow below answers "which pattern family?" for a new requirement. It follows the
Clean Core order of preference: standard, key user, released APIs on-stack, side-by-side,
then classic options (SRC-CC-001). It complements the decision trees in
[SAP-CC-DECISIONS-001](../03-Clean-Core/03-clean-core-decision-trees.md).

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  R[New requirement] --> S{Standard or<br/>configuration fits?}
  S -- yes --> STD[Use standard<br/>no pattern needed]
  S -- no --> KU{Field, simple logic<br/>or UI change only?}
  KU -- yes --> P07[P07 Key-user first]
  KU -- no --> CORE{Tightly bound to core data,<br/>same transaction?}
  CORE -- yes --> API{Released API<br/>or extension point?}
  API -- yes --> P01[P01 On-stack RAP]
  API -- no --> P03[P03 Wrapper<br/>plus P01]
  CORE -- no --> SBS{Own lifecycle, scale,<br/>non-ABAP skills,<br/>multi-system?}
  SBS -- yes --> P02[P02 Side-by-side]
  SBS -- no --> P01
  P01 --> INT{Other systems must react?}
  P02 --> INT
  INT -- yes --> EV[P08/P09 events<br/>with P10 outbox]
  INT -- no --> DATA{Analytics or<br/>bulk data needs?}
  EV --> DATA
  DATA -- yes --> D[P13 read model,<br/>P14 data products,<br/>P15 replication/federation]
  DATA -- no --> DONE[Design complete:<br/>add P16, P05, P06 as needed]
  D --> DONE
```

## 5. How the patterns relate

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  P07[P07 Key-user first] --> P01[P01 On-stack RAP]
  P01 --> P03[P03 Wrapper / ACL]
  P01 --> P10[P10 Outbox]
  P10 --> P08[P08 Notification]
  P10 --> P09[P09 State transfer]
  P02[P02 Side-by-side] --> P08
  P02 --> P09
  P02 --> P11[P11 API facade]
  P11 --> P12[P12 Idempotent inbound]
  P04[P04 Strangler fig] --> P01
  P04 --> P06[P06 Feature toggles]
  P04 --> P03
  P05[P05 Business config] --> P06
  P01 --> P13[P13 CQRS read model]
  P01 --> P16[P16 Background processing]
  P16 --> P10
  P13 --> P15[P15 Replication vs federation]
  P14[P14 Data products] --> P15
```

## 6. Typical pattern combinations (solution recipes)

| Scenario | Combination | Notes |
| --- | --- | --- |
| Article enrichment with approval, PIM must be updated | P07 (check custom fields) -> P01 -> P10 -> P08 or P09 -> P12 at the PIM | Covered as ADR-0007 in [SAP-EA-ADR-001](../19-Enterprise-Architecture/03-architecture-decision-records.md) |
| Replenishment proposal app creating purchase requisitions | P01 + P03 (until released API) -> P16 for mass creation -> P12 for retries | SAP tutorials show the wrapper-then-replace path (SRC-CC-024, SRC-CC-025) |
| Replacing a 15-year-old classic purchasing cockpit | P04 + P06 + P01 + P13 + P05 | Slice by user group or process step |
| Planning feed to IBP | P15 (delta replication via CDS CDC) -> P16 for scheduling, later P14 for analytics | See ADR-0015 |
| External marketplace orders into S/4HANA | P11 -> P12 -> P01 (order creation through released API) -> P08 back to marketplace | Rate limits and security at the facade |
| Supply-chain exception cockpit | P13 + P08 (react to delays) + P16 | Read models over released views |

## 7. Clean Core levels in patterns: rules of thumb

> **SAP official:** The level of an extension is determined by what it uses: released APIs
> and extension points (Level A), classic APIs (B), internal objects (C), and modifications or
> direct writes to SAP tables (D) (SRC-CC-001). Details in
> [SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md).

- A pattern does not make code clean; its **dependencies** do. P01 built on an internal table
  read is not Level A.
- P03 is the only pattern that deliberately contains a non-A part; isolate and register it
  ([SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)).
- Side-by-side (P02) and data patterns (P14) avoid custom code in S/4HANA, but their
  **remote calls** must use released remote APIs to stay Level A.

## 8. Best practices for using the catalogue

1. Cite patterns by ID in ADRs and technical specifications.
2. Treat "When not to use" as seriously as "Solution".
3. Verify every SAP object and service name in the target release; the patterns are stable,
   product names are not (SAP BTP became SAP Business AI Platform in 2026, see
   [SAP-ARCH-LANDSCAPE-001](../01-SAP-Architecture/04-landscape-overview.md)).
4. Use SAP Architecture Center reference architectures for the platform-side details
   (SRC-EA-003, SRC-PATTERN-004).
5. Add new patterns with the same format; give each a new ID; never reuse IDs.

## 9. Common mistakes

| Mistake | Better |
| --- | --- |
| Picking side-by-side because it sounds modern | Use the selection guide; on-stack RAP is often simpler and cheaper |
| Events without an outbox | Side effects can be sent for rolled-back data or lost; use P10 |
| Event-carried state transfer for sensitive data by default | Consider notification events and authorised read-back (SRC-PATTERN-005) |
| Copying data "just in case" | Decide replication vs federation explicitly (P15) |
| Wrappers without retirement trigger | Register, exempt with expiry, plan replacement |

## 10. Interview questions and answers

1. **Q: Which pattern do you choose for a new transactional app on core data?** A: P01 on-stack
   RAP in ABAP Cloud, after checking standard and key-user options; add P03 only for missing
   released APIs.
2. **Q: When is side-by-side the better choice?** A: Independent lifecycle or scaling,
   non-ABAP skills, multi-system scope, or isolation of load from the core; not just because
   it is "cloud".
3. **Q: What is the difference between event notification and event-carried state transfer?**
   A: Notification carries keys and the consumer reads back; state transfer carries the
   changed data so the consumer needs no call (SRC-PATTERN-005, SRC-PATTERN-006).
4. **Q: How do you guarantee that an event is only sent when the business document is saved?**
   A: Raise RAP business events in the save sequence, or start bgPF processes in the save
   sequence; they only run after commit (SRC-PATTERN-001).
5. **Q: What is an anti-corruption layer in SAP terms?** A: A wrapper or facade that
   translates between your model and a foreign or non-released model, so the rest of your
   code depends only on your interface.
6. **Q: How do you replace a large classic custom application?** A: Strangler fig: slice by
   process step or user group, build slices in RAP, route users with toggles, retire old code
   per slice (SRC-PATTERN-007).
7. **Q: How do you make inbound integration safe against retries?** A: Idempotency key per
   business message, checked before creating documents; use middleware idempotency features
   where available.
8. **Q: When do you federate rather than replicate?** A: Low volume, need for live data, no
   heavy joins, source can carry the load; otherwise replicate with delta (SRC-PATTERN-014).
9. **Q: What do data products change for extraction design?** A: For SAP-managed data
   products, SAP handles extraction and delta into Business Data Cloud; consumers use them
   read-only instead of building extractors (SRC-PATTERN-013).
10. **Q: Which SAP framework do you use for asynchronous work after a RAP save?** A: bgPF,
    started in the save sequence; application jobs for scheduled mass work.

## 11. Exercises with reference solutions

**Exercise 1.** Choose patterns: "When a vendor confirms a purchase order in the supplier
portal, update the confirmation in S/4HANA and inform the store's replenishment app."

*Reference solution:* P11 API facade for the portal's inbound call; P12 idempotent processing
keyed by portal confirmation ID; P01 (or standard API) to update the confirmation through a
released API; P10 + P08 to notify the replenishment app after commit.

**Exercise 2.** A team proposes to replicate all purchasing tables to a cloud database for a
small dashboard. Challenge it.

*Reference solution:* Check P13 (CDS read model on released views, on-stack) and P15
(federation for low volume). Replication only if volume, joins with other sources or source
load justify it, and then through released CDS views with delta, not tables.

## 12. Mastery checklist

- [ ] I can name all 16 patterns and their Clean Core levels.
- [ ] I can walk the selection guide for a new requirement.
- [ ] I can combine patterns into a solution and cite them in an ADR.
- [ ] I can explain when not to use each pattern.

## 13. Related topics

[SAP-PATTERN-EXTENSION-001](02-extension-patterns.md),
[SAP-PATTERN-INTEGRATION-001](03-integration-and-event-patterns.md),
[SAP-PATTERN-DATA-001](04-data-and-processing-patterns.md),
[SAP-EA-ADR-001](../19-Enterprise-Architecture/03-architecture-decision-records.md),
[SAP-EA-NFR-001](../19-Enterprise-Architecture/04-non-functional-requirements.md),
[SAP-CC-DECISIONS-001](../03-Clean-Core/03-clean-core-decision-trees.md),
[SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md),
[SAP-RAP-EVENTS-001](../06-RAP/07-business-events.md),
[SAP-CDS-CDC-001](../05-CDS/06-cds-extraction-and-cdc.md),
[SAP-RADAR-OVERVIEW-001](../35-Technology-Radar/01-technology-radar.md).

## 14. References

| Source ID | Supports |
| --- | --- |
| SRC-CC-001 | Clean Core levels |
| SRC-EA-010 | Extension methodology (core and side-by-side domains) |
| SRC-EA-003, SRC-PATTERN-004 | SAP Architecture Center, event-driven reference architecture |
| SRC-PATTERN-005, SRC-PATTERN-006 | Event types |
| SRC-PATTERN-007 | Strangler fig |
| SRC-PATTERN-001 | bgPF |
| SRC-PATTERN-013, SRC-PATTERN-014 | Data products; replication vs federation |

## 15. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-High for pattern structure and SAP technology mapping; individual pattern
  documents list what requires target-system verification.
