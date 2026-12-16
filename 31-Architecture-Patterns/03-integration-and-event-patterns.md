---
id: SAP-PATTERN-INTEGRATION-001
title: "Integration and event patterns: event notification, event-carried state transfer, transactional outbox with RAP events and bgPF, API facade, idempotent inbound integration"
domain: PATTERN
type: catalogue
difficulty: advanced
priority: P0
prerequisites:
  - SAP-PATTERN-CATALOGUE-001
  - SAP-RAP-EVENTS-001
  - SAP-INT-OVERVIEW-001
related_topics:
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-EXTENSION-001
  - SAP-PATTERN-DATA-001
  - SAP-RAP-EVENTS-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-INT-OVERVIEW-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-EA-NFR-001
  - SAP-EA-ADR-001
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY]
minimum_release: "S/4HANA 2023 for bgPF and RAP business events on-premise and Private Edition (check per feature)"
clean_core_status: level_a
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 5
tags: [architecture-patterns, integration, events, event-driven-architecture, outbox, bgpf, api-management, idempotency, cloudevents]
aliases: [EDA patterns, outbox pattern, idempotent receiver, API facade]
sources: [SRC-PATTERN-001, SRC-PATTERN-004, SRC-PATTERN-005, SRC-PATTERN-006, SRC-PATTERN-010, SRC-PATTERN-011, SRC-PATTERN-012, SRC-PATTERN-015, SRC-PATTERN-017, SRC-RAP-002, SRC-RAP-003, SRC-RAP-013, SRC-RAP-015]
---

# Integration and event patterns (P08-P12)

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 5 hours |
| Market relevance | High - event-driven integration and reliable interfaces are recurring interview and project topics (judgment) |
| Future relevance | High - SAP positions events and released APIs as the integration backbone of a clean core (SRC-PATTERN-004) |
| Clean Core relevance | All patterns are Level A when built on released APIs, RAP events and bgPF |
| Products and releases | S/4HANA 2023+ on-premise/Private Edition, S/4HANA Cloud Public Edition, SAP BTP ABAP environment, Integration Suite (Cloud Integration, API Management, advanced event mesh), Event Mesh, SAP Cloud Application Event Hub |
| Deployment models | See each pattern |

Event basics, RAP event syntax and handler code are in
[SAP-RAP-EVENTS-001](../06-RAP/07-business-events.md); integration technology choice is in
[SAP-INT-OVERVIEW-001](../10-Integration/01-integration-landscape-and-decision-guide.md).
This document focuses on the **architectural** choice and its consequences.

## Event vocabulary used here

| Term | Meaning | Source |
| --- | --- | --- |
| Notification event | Says that something happened; carries keys and little data | SRC-PATTERN-005, SRC-PATTERN-006 |
| Data event | Carries the business data of the change | SRC-PATTERN-005 |
| Decision event | Says that a decision is needed or was taken (SAP's EDA guidance names it as a third type; usage is less common) | SRC-PATTERN-005 |
| CloudEvents | Open specification for the event envelope used by SAP events | SRC-PATTERN-005 |

> **SAP official:** SAP S/4HANA standard events are notification events; RAP custom events
> can be defined as notification or data events, depending on the payload you declare
> (SRC-PATTERN-005).

---

## P08 Event notification

**Context.** Several consumers (a PIM, a planning system, a store app) need to react when a
business document changes in S/4HANA. You want low coupling: the producer should not know the
consumers.

**Problem.** How do you inform other systems about changes without point-to-point calls from
the core?

**Forces.** Loose coupling versus the extra read-back call; data protection (minimal payload)
versus consumer convenience; ordering and duplicates.

**Solution.** The producer publishes a small event (type, business object key, perhaps a status)
to an event broker; consumers subscribe and, if they need data, read it back through an
authorised released API. Use SAP standard events where they exist; raise custom RAP business
events for custom BOs ([SAP-RAP-EVENTS-001](../06-RAP/07-business-events.md)). Route through
Event Mesh, Integration Suite advanced event mesh or SAP Cloud Application Event Hub, depending
on landscape (SRC-PATTERN-004, SRC-PATTERN-005).

**Clean Core level.** A.

**SAP technologies.** SAP standard business events, RAP business events, Enterprise Event
Enablement, Event Mesh, advanced event mesh, SAP Cloud Application Event Hub, CloudEvents.

```mermaid
sequenceDiagram
  participant S4 as S/4HANA (producer)
  participant B as Event broker
  participant C as Consumer (e.g. PIM)
  S4->>B: Event ArticleChanged {id}
  B->>C: Deliver event
  C->>S4: GET released API /Product(id)
  S4-->>C: Current data (authorised)
```

**Example.** When an article is approved in the enrichment app, the BO raises `Approved` with
the article key; the PIM reads the approved attributes via a released or custom RAP API.

**Consequences.**
- (+) Minimal payload, no sensitive data on the broker; consumer always gets current data.
- (-) Read-back load on S/4HANA; consumer needs API access and authorisation; data may
  already have changed again (usually acceptable, since consumer reads current state).

**When not to use.** Many consumers reading back the same data at high volume (use P09);
consumers without access to S/4HANA APIs.

**Related patterns.** P09, P10, P11, P12.

---

## P09 Event-carried state transfer

**Context.** Consumers need the changed data, cannot or should not call back into S/4HANA
(network, load, availability), and may keep a local copy.

**Problem.** How do consumers obtain the state they need without querying the producer?

**Forces.** Autonomy and lower read load versus larger payloads, data protection, schema
evolution and eventual consistency.

**Solution.** The event carries the relevant state of the changed object (a data event).
Consumers update a local replica from the events. In RAP, declare the event with a payload
(CDS abstract entity, flat or deep) and fill `%param` in `save_modified`
([SAP-RAP-EVENTS-001](../06-RAP/07-business-events.md)); SAP's EDA guidance and Fowler's
description of event-carried state transfer explain the trade-off (SRC-PATTERN-005,
SRC-PATTERN-006). Version the payload schema; add fields compatibly.

**Clean Core level.** A.

**SAP technologies.** RAP business events with payload, advanced event mesh (topic routing,
replay where configured), Cloud Integration for mapping, consumer-side persistence.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  BO[RAP BO save_modified] -->|event with payload<br/>key + attributes| B[Event broker]
  B --> C1[Planning extension<br/>local replica]
  B --> C2[Store app<br/>local replica]
  C1 -. no read-back .- BO
```

**Example.** A price change event carries article, site, price and validity, so store
systems update shelf labels without calling S/4HANA.

**Consequences.**
- (+) Consumers independent of producer availability; no read-back load.
- (-) Sensitive data travels and is stored elsewhere; payload contracts must be versioned;
  replicas can drift if events are lost (needs reconciliation or full-load fallback).

**When not to use.** Sensitive or regulated data without strong broker security; very
large objects; consumers that need strictly current data.

**Related patterns.** P08 (lighter alternative), P10, P15 (replication at scale).

---

## P10 Transactional outbox via RAP events and bgPF

**Context.** A RAP transaction must trigger a side effect (send an event, call a remote API,
start follow-up processing). The side effect must happen only if the transaction commits, and
must not be lost if it does.

**Problem.** How do you couple a side effect to the database commit without distributed
transactions?

**Forces.** Consistency versus latency; at-least-once delivery versus duplicates; RAP rules
that forbid certain calls in some phases (no commit, no remote calls in interaction phase).

**Solution.** The classic **transactional outbox** pattern writes the message to a table in the
same database transaction and has a relay send it afterwards. In RAP you rarely build this
yourself, because the framework provides equivalents:

1. **RAP business events.** Raise them in `save` or `save_modified`, in the late save phase
   after the point of no return (SRC-RAP-002, SRC-RAP-015). Delivery to the broker is handled
   by the event infrastructure after the save.
2. **bgPF (Background Processing Framework).** In the save sequence, create a background
   process, set an operation, and call `save_for_execution`; the process starts only after
   `COMMIT WORK`, which the RAP runtime performs (SRC-PATTERN-001). bgPF is built on bgRFC and
   runs each process exactly once; from release 2505 a queue variant processes exactly once in
   order with automatic retries (SRC-PATTERN-001).
3. **Custom outbox table** only when neither fits (for example a non-SAP target that needs your
   own retry rules): write the outbox row in the save sequence; a bgPF process or application
   job sends and marks it.

> **Unverified:** End-to-end delivery guarantees of RAP business events from S/4HANA to a
> broker (for example behaviour during broker outage and retry limits) were not found in the
> sources reviewed. Check the Enterprise Event Enablement documentation for your release and
> plan monitoring.

**Clean Core level.** A.

**SAP technologies.** RAP save sequence, RAP business events, bgPF (`CL_BGMC_PROCESS_FACTORY`,
`IF_BGMC_OP_SINGLE`, `IF_BGMC_OP_SINGLE_TX_UNCONTR`), `CL_ABAP_TX` for transactional phases
(SRC-RAP-013), bgRFC monitor, ABAP Cross Trace.

```mermaid
sequenceDiagram
  participant U as User / API
  participant RAP as RAP BO
  participant DB as Database
  participant BG as bgPF / event runtime
  participant T as Target (broker or API)
  U->>RAP: MODIFY + save
  RAP->>RAP: save_modified: RAISE ENTITY EVENT / save_for_execution
  RAP->>DB: COMMIT WORK (runtime)
  DB-->>BG: Committed: start process / publish event
  BG->>T: Send side effect
  Note over RAP,BG: Rollback = no event, no process
```

Illustrative bgPF usage from a RAP save sequence. Names are taken from SAP documentation
(SRC-PATTERN-001); signatures must be checked in the target release.

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA or SAP BTP ABAP environment |
| Target release | S/4HANA 2023 or higher; ABAP environment current |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects ZCL_PIM_SYNC_OPERATION, ZR_ARTICLE_ENRICH |
| Required released APIs | CL_BGMC_PROCESS_FACTORY, IF_BGMC_OP_SINGLE, CX_BGMC, CL_ABAP_TX |
| Clean Core | Level A |
| Known limitations | Operation class must be serialisable (IF_SERIALIZABLE_OBJECT); on-premise needs the bgRFC inbound destination configured (SRC-PATTERN-001); error handling and monitoring not shown |
| Verification | Documentation-verified but unexecuted; requires target-system verification |

```abap
" In the saver class of ZR_ARTICLE_ENRICH (managed with additional save)
METHOD save_modified.
  LOOP AT update-article INTO DATA(article)
       WHERE %control-Status = if_abap_behv=>mk-on AND Status = 'A'.
    TRY.
        DATA(process) = cl_bgmc_process_factory=>get_default( )->create( ).
        process->set_name( |PIM sync { article-ArticleUUID }| ).
        process->set_operation( NEW zcl_pim_sync_operation( article-ArticleUUID ) ).
        process->save_for_execution( ).   " starts only after COMMIT WORK
      CATCH cx_bgmc INTO DATA(bgmc_error).
        " log; do not raise in save phase - see SAP-RAP-BEHAVIOR-001
    ENDTRY.
  ENDLOOP.
ENDMETHOD.
```

The operation class `zcl_pim_sync_operation` implements `IF_BGMC_OP_SINGLE` (controlled
transaction phases) or `IF_BGMC_OP_SINGLE_TX_UNCONTR` (uncontrolled), stores only the key and
reads current data when it runs (SRC-PATTERN-001). Design the target call idempotently (P12).

**Example.** After approval, the article is sent to the PIM by a bgPF process; if the save
fails, nothing is sent; if the PIM is down, the bgRFC monitor shows the failed unit for retry.

**Consequences.**
- (+) No side effects for rolled-back data; no lost side effects for committed data.
- (+) Standard monitoring via bgRFC tools instead of custom tables.
- (-) Asynchronous: the user does not see the target's result immediately.
- (-) Retries mean duplicates are possible at the target unless the call is idempotent.

**When not to use.** Synchronous checks that must block the save (use a validation with a
read-only call where allowed, or redesign); very high-volume mass changes (consider P16 jobs).

**Related patterns.** P08, P09, P12, P16.

---

## P11 API facade

**Context.** External partners, marketplaces or internal channels need access to SAP
functions. The underlying APIs may be complex, chatty, versioned differently or not suitable
for direct exposure.

**Problem.** How do you give consumers a stable, simple and secured API without exposing the
back end directly?

**Forces.** Simplicity and security versus an additional hop and component; reuse of SAP APIs
versus consumer-specific shapes.

**Solution.** Put a facade in front of the back-end APIs. Two layers are common:
1. **API management layer** (SAP Integration Suite API Management): API proxies, policies
   for authentication, quotas and spike arrest, analytics, and a developer portal
   (SRC-PATTERN-015).
2. **Composition layer** where shape or orchestration changes: a CAP service, a RAP service
   in the ABAP environment, or an iFlow in Cloud Integration that combines several SAP APIs
   into one consumer-oriented API.

The facade is also the anti-corruption layer for external consumers: it translates external
identifiers and models into SAP ones.

**Clean Core level.** A when the facade uses released APIs.

**SAP technologies.** Integration Suite (API Management, Cloud Integration), CAP, RAP
services, SAP Business Accelerator Hub, Cloud Connector, Identity Authentication.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  P[Marketplace / partner] --> AM[API Management<br/>auth, quota, analytics]
  AM --> COMP[Composition service<br/>CAP or iFlow]
  COMP --> A1[Released API:<br/>sales order]
  COMP --> A2[Released API:<br/>product availability]
  AM --> A3[Released API passed through]
```

**Example.** An online marketplace calls one "create order" API with its own product codes;
the facade maps codes to articles, checks availability and creates the sales order via a
released API.

**Consequences.**
- (+) Security and throttling in one place; consumer contracts stable while back ends change.
- (-) Extra latency and component to operate; facade can become a monolith if every consumer
  gets a special version.

**When not to use.** Internal SAP-to-SAP integrations with standard content (use SAP's
pre-built integration content); one internal consumer with a simple released API.

**Related patterns.** P03 (on-stack equivalent), P12, P02.

---

## P12 Idempotent inbound integration

**Context.** Messages arrive from middleware or partners with at-least-once delivery: retries
after timeouts, manual reprocessing, duplicate files. Creating a business document twice (two
purchase orders, two goods receipts) is costly.

**Problem.** How do you process each business message exactly once in effect, although it may
arrive several times?

**Forces.** Reliability through retries versus duplicates; storing message IDs versus
storage and clean-up; performance of duplicate checks.

**Solution.** Make the receiver idempotent:
1. Every message carries a stable **idempotency key** (partner message ID or business key such
   as partner order number plus partner ID).
2. Before creating, check whether a document with that key exists (a reference field on the
   document or a custom key table written in the same transaction); if yes, return the
   existing result instead of creating again.
3. Use middleware features where available: Cloud Integration offers an idempotent process
   call with an idempotent repository that skips already processed message IDs
   (SRC-PATTERN-012); SAP provides guidelines for exactly-once scenarios (SRC-PATTERN-017).
4. For OData, the OASIS *Repeatable Requests* specification defines headers such as
   `Repeatability-Request-ID` (SRC-PATTERN-011); SAP Gateway offered idempotent services for
   OData V2 (SRC-PATTERN-010).

> **Unverified:** Which SAP S/4HANA released OData APIs support repeatable requests in
> current releases could not be confirmed. Check each API's documentation; otherwise implement
> the business-key check in your code.

**Clean Core level.** A.

**SAP technologies.** RAP validations/determinations with business keys, unique secondary
keys on custom tables, Cloud Integration idempotent process call, AIF for monitoring
(on-premise), OData repeatable requests where supported.

Illustrative duplicate check in a RAP action or API implementation using a custom reference
table. A unique key on the reference table is the final safety net against parallel
duplicates.

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA or SAP BTP ABAP environment |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects ZINB_MSG_REF (table with unique key on partner and message ID) |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Race conditions between check and insert are handled only by the unique key; clean-up of old references not shown |
| Verification | Illustrative or pseudocode |

```abap
" Inside the processing of one inbound order message
SELECT SINGLE document_id FROM zinb_msg_ref
  WHERE partner_id = @msg-partner_id
    AND message_id = @msg-message_id
  INTO @DATA(existing_document).
IF sy-subrc = 0.
  result = VALUE #( document_id = existing_document  duplicate = abap_true ).
  RETURN.                                   " idempotent: same answer, no new document
ENDIF.
" ... create the document through a released API, then in the same LUW
"     insert ZINB_MSG_REF (partner_id, message_id, document_id)
```

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  M[Inbound message<br/>with idempotency key] --> MW{Middleware<br/>idempotent repository<br/>seen key?}
  MW -- yes --> SKIP[Skip / return stored result]
  MW -- no --> R{Receiver:<br/>key in reference table?}
  R -- yes --> RET[Return existing document]
  R -- no --> C[Create via released API<br/>+ store key in same LUW]
  C --> ACK[Acknowledge]
```

**Example.** Marketplace orders arrive via Cloud Integration; the idempotent process call
filters repeats, and the receiver checks the marketplace order number stored on the sales
order (for example in a customer reference field) before creating.

**Consequences.**
- (+) Safe retries; operations can reprocess without fear.
- (-) Key design must be agreed with partners; reference data must be cleaned up.

**When not to use.** Pure read requests (naturally idempotent); updates that set absolute
values (often idempotent already, but check for side effects).

**Related patterns.** P10 (the outbound side), P11, P16.

---

## Interview questions and answers

1. **Q: Notification or data event for a price change to 2,000 stores?** A: Data event (P09):
   2,000 read-backs per change would load S/4HANA; price is not highly sensitive; version
   the payload.
2. **Q: How do you avoid sending an event for a rolled-back change?** A: Raise RAP events in
   the save sequence or start bgPF there; both act only after commit.
3. **Q: What does bgPF guarantee?** A: A process saved for execution starts after commit and
   runs exactly once; queue processing from 2505 adds in-order processing and retries
   (SRC-PATTERN-001). The target call should still be idempotent.
4. **Q: Why put API Management in front of a released OData API?** A: Authentication
   mediation, quotas, analytics, stable external contract and a developer portal.
5. **Q: How do you make an inbound order interface idempotent?** A: Stable message key,
   duplicate check before create, key stored in the same transaction with a unique
   constraint, middleware idempotent repository.

## Exercises with reference solutions

**Exercise 1.** A planning system must receive every confirmed purchase order with its items.
It cannot call S/4HANA. Pick patterns and name risks.
*Reference:* P09 data event (or P15 replication if volume is high), P10 to emit only after
commit, consumer-side idempotency (P12) keyed by PO number and change sequence; risks:
payload versioning, missed events (reconciliation job).

**Exercise 2.** Write the consequences section for using P08 instead of P09 in Exercise 1.
*Reference:* Consumer must call back - not possible in this context; so P08 is rejected.

## References

| Source ID | Supports |
| --- | --- |
| SRC-PATTERN-004 | SAP Architecture Center event-driven reference architecture |
| SRC-PATTERN-005, SRC-PATTERN-006 | Event types, CloudEvents, notification vs state transfer |
| SRC-PATTERN-001 | bgPF behaviour, classes, release 2505 queue feature |
| SRC-RAP-002, SRC-RAP-003, SRC-RAP-015 | RAP save sequence, event raising and consumption |
| SRC-RAP-013 | CL_ABAP_TX transactional phases |
| SRC-PATTERN-010, SRC-PATTERN-011, SRC-PATTERN-012, SRC-PATTERN-017 | Idempotency in OData and Cloud Integration |
| SRC-PATTERN-015 | API Management |

## Verification

- Last verification date: 2026-12-15
- Documentation-verified: event types, bgPF behaviour and class names, RAP event phase rules,
  Cloud Integration idempotent process call.
- Requires target-system verification: exact bgPF method signatures, event delivery
  guarantees to the broker, repeatable-request support per SAP API, broker product choice
  and licensing.
