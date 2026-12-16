---
id: SAP-INT-PATTERNS-001
title: "Integration patterns, retries, idempotency, ordering, consistency, error handling and monitoring with realistic SAP architecture examples"
domain: INT
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-INT-OVERVIEW-001
related_topics:
  - SAP-INT-OVERVIEW-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-INT-EVENTS-001
  - SAP-INT-IDOC-RFC-001
  - SAP-INT-SUITE-001
  - SAP-INT-SECURITY-001
  - SAP-DATA-REPLICATION-001
  - SAP-EA-NFR-001
  - SAP-RAP-PROJECTS-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
minimum_release: "Pattern-level guidance; SAP Cloud ALM integration monitoring for S/4HANA from 2021 with ST-PI prerequisites (SRC-INT-014)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: stable
estimated_hours: 10
tags: [integration-patterns, retry, exponential-backoff, idempotency, message-ordering, eventual-consistency, outbox, saga, compensation, dead-letter-queue, error-handling, monitoring, cloud-alm, aif, reconciliation, correlation-id]
aliases: [enterprise integration patterns, retry strategy, idempotent receiver, transactional outbox, integration monitoring, SAP Cloud ALM integration monitoring, AIF]
sources: [SRC-INT-001, SRC-INT-008, SRC-INT-013, SRC-INT-014, SRC-ARCH-012]
---

# Integration patterns, error handling and monitoring

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 10 hours |
| Market relevance | High - architects are judged on how interfaces behave when things go wrong |
| Future relevance | High - patterns outlive technologies |
| Clean Core relevance | Indirect: clean decoupling patterns reduce custom code in the core |
| Deployment models | All |

## 1. Executive summary

Most integration incidents are not caused by the happy path but by **timeouts, duplicates, out-of-order
messages, partial failures and unmonitored queues**. This module gives a compact, SAP-specific toolbox:

| Problem | Pattern | SAP implementation examples |
| --- | --- | --- |
| Caller cannot wait or receiver is unreliable | **Asynchronous messaging with a durable queue** | bgRFC/bgPF, JMS queues in Cloud Integration, Event Mesh queues |
| Transient failures | **Retry with exponential backoff and a maximum** | Cloud Integration JMS retry settings, broker redelivery, bgRFC retry |
| Duplicates from retries | **Idempotent receiver** | Cloud Integration idempotent process call, inbox tables keyed by message id, CloudEvents `source`+`id` (SRC-INT-013) |
| Order matters | **Serialization per key** | qRFC/bgRFC queues per key, EOIO quality of service (SRC-INT-001), partitioned queues |
| Two systems must agree | **Eventual consistency + reconciliation** | Transactional outbox via RAP events or bgPF after commit; periodic reconciliation reports |
| Multi-step process across systems | **Saga with compensation** | Process orchestration in SAP Build Process Automation or Cloud Integration; compensating API calls |
| Poison messages | **Dead-letter / error queue** | Cloud Integration error queues, Event Mesh dead message queue, AIF error handling |
| Large payloads | **Claim check** | Store file in object store, send reference |
| Visibility | **Correlation id + central monitoring** | SAP Cloud ALM integration monitoring, AIF, SRT_MONI, BD87, SBGRFCMON |

## 2. Learning objectives

1. Choose synchronous or asynchronous communication for a requirement and explain the consequences.
2. Design retry policies that separate retryable and non-retryable errors.
3. Implement idempotency at the receiver.
4. Handle ordering and consistency across SAP and non-SAP systems.
5. Set up monitoring and alerting across ABAP, middleware and brokers.
6. Present three realistic integration architectures with their failure modes.

## 3. Prerequisites

- [Integration landscape and decision guide](01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001).

## 4. Conceptual explanation

### 4.1 Synchronous versus asynchronous

| Aspect | Synchronous | Asynchronous |
| --- | --- | --- |
| Coupling in time | Both systems must be up | Receiver may be down temporarily |
| User experience | Immediate result | "Accepted", result later |
| Error handling | Caller handles errors | Middleware/receiver handles errors; caller needs status feedback |
| Throughput | Limited by slowest participant | Smooths peaks |
| Typical SAP tech | OData/SOAP/RFC request-reply | IDoc, bgRFC, events, JMS |

> **Recommended practice:** Use synchronous calls for **queries and validations** the user waits for; use
> asynchronous messaging for **state changes in other systems** unless the business explicitly requires an
> immediate confirmation.

### 4.2 Retry strategies

1. **Classify errors.** Retryable: timeouts, connection errors, HTTP 429, 502, 503, 504, RFC communication
   failures, broker unavailability. Non-retryable: 400, 401/403 (until configuration is fixed), 404 for
   business keys, 409 conflicts that need business decisions, validation errors in BAPI `RETURN`.
2. **Back off exponentially** with jitter (for example 1 min, 2, 4, 8, 16 ... up to a cap) to avoid
   thundering herds after an outage.
3. **Limit attempts** and then move to an error queue with an alert.
4. **Respect `Retry-After`** headers and API rate limits.
5. **Never retry non-idempotent operations** unless the receiver is idempotent.

### 4.3 Idempotency

An operation is idempotent if repeating it has the same effect as doing it once. Techniques:

| Technique | Example |
| --- | --- |
| Natural key upsert | Create-or-update a business partner by external id |
| Message id store (inbox) | Table of processed message ids checked in the same LUW |
| Middleware idempotent step | Cloud Integration idempotent process call with a message id expression |
| Idempotency key header | Client sends a unique key; server returns the first result for repeats (where the API supports it) |
| Exactly-once QoS | IDoc/tRFC/bgRFC unit ids; Cloud Integration EO/EOIO with JMS (SRC-INT-001) |

### 4.4 Ordering

Guaranteed order costs throughput. Use it only per **business key** (order per customer, per article) and
only when the receiver cannot tolerate disorder. Options in SAP: qRFC/bgRFC queue names per key, IDoc
serialization, EOIO in Cloud Integration, partitioned queues in advanced event mesh. Otherwise make consumers
order-tolerant: read current state or compare versions (see SAP-INT-EVENTS-001 section 4.7).

### 4.5 Data consistency

Distributed transactions (two-phase commit across systems) are not used in modern SAP integration. Instead:

- **Transactional outbox:** record the intent to send in the same LUW as the business change; send after
  commit. In SAP this is what RAP business events (raised in the save sequence, published after commit), bgPF
  and tRFC/bgRFC units give you (SRC-INT-008).
- **Eventual consistency:** accept short windows where systems differ; design UIs to show "pending".
- **Reconciliation:** periodic comparison of key figures (counts, sums, hash totals) between sender and
  receiver, with an owner for differences.
- **Sagas:** multi-step processes with explicit compensations (cancel reservation, reverse posting).

### 4.6 Error handling layers

| Layer | Tooling |
| --- | --- |
| ABAP application | Application log (`CL_BALI_LOG` in ABAP Cloud), BAPI `RETURN` evaluation, exception classes with a retryable flag |
| ABAP integration frameworks | IDoc status and BD87; bgRFC/tRFC monitors (SBGRFCMON, SM58); SOAP runtime (SRT_MONI, SRT_UTIL); Gateway error logs (/IWFND/ERROR_LOG, /IWBEP/ERROR_LOG) |
| SAP Application Interface Framework (AIF) | Business-user-oriented monitoring and reprocessing of IDocs, proxies and other interfaces in S/4HANA (licensing and scope: verify) |
| Middleware | Cloud Integration exception subprocesses, message processing logs, JMS retries, error queues |
| Broker | Dead message queues, queue depth monitoring |
| Central | SAP Cloud ALM integration and exception monitoring (SRC-INT-014) |

### 4.7 SAP Cloud ALM integration monitoring

For S/4HANA and SAP Business Suite, SAP Cloud ALM can monitor messages of AIF, IDocs, web services and web
service proxies and PI, and exceptions of ABAP web service providers and consumers and ABAP Gateway, with
ST-PI 7.40 SP16 as prerequisite for several content types (SP18 for application log exceptions)
(SRC-INT-014). It also monitors Integration Suite and other cloud services. SAP Solution Manager 7.2 runs on
NetWeaver 7.5, whose mainstream maintenance ends in 2027 (SRC-ARCH-012); plan monitoring on Cloud ALM and verify
the Solution Manager maintenance end separately.

### 4.8 Correlation

Assign a **correlation id** at the first system and propagate it in headers (for example
`x-correlation-id`), IDoc fields, CloudEvent extensions or application log context. Without it, cross-system
troubleshooting takes hours.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph S4[S/4HANA]
    BL[Business logic] -->|same LUW| OB[(Outbox: bgRFC unit / RAP event)]
    BL --> AL[Application log + correlation id]
  end
  OB -->|after commit| MW[Integration Suite<br/>JMS + retry]
  MW -->|idempotent call| R[Receiver]
  MW -->|max retries exceeded| EQ[(Error queue)]
  EQ --> ALERT[Alert to interface owner]
  S4 -. metrics .-> CALM[SAP Cloud ALM]
  MW -. metrics .-> CALM
  R -. reconciliation report .-> REC[Daily reconciliation]
```

## 6. Business use cases

- **Retail POS:** thousands of receipts per store per day; asynchronous, idempotent by receipt id, ordered
  only per store and day for some aggregates.
- **Purchasing:** purchase order transmission to suppliers; exactly once, acknowledgements correlated.
- **Supply chain:** delivery status from carriers; out-of-order tolerant, last status wins by timestamp.
- **Finance:** bank payment files; exactly once is mandatory, reconciliation daily.

## 7. Technical use cases

- Converting synchronous custom RFC calls inside user transactions into bgPF operations.
- Introducing correlation ids across ABAP, Cloud Integration and a non-SAP receiver.
- Defining an interface operations runbook.

## 8. Step-by-step implementation (operations design for a new interface)

1. Decide sync or async (4.1).
2. Define idempotency key and receiver behaviour on duplicates.
3. Define ordering needs per key.
4. Write the retry policy (which errors, schedule, maximum).
5. Define the error queue, alert, owner and reprocessing procedure.
6. Define correlation id propagation.
7. Define reconciliation (what, how often, who).
8. Configure monitoring in Cloud ALM and the local tools.
9. Test failure scenarios before go-live (section 17).

## 9. Code examples

### 9.1 Retry policy and classification in ABAP Cloud

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment; S/4HANA Cloud; S/4HANA 2022+ ABAP Cloud |
| Target release | Current |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD, S4HANA_PRIVATE_CLOUD, S4HANA_ON_PREMISE |
| Required objects | Example custom class `ZCL_RETRY_POLICY` |
| Required released APIs | None (plain ABAP) |
| Clean Core | Level A |
| Known limitations | Policy only; the actual re-scheduling is done by bgPF, a job or middleware |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_retry_policy DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CONSTANTS c_max_attempts TYPE i VALUE 6.
    METHODS is_retryable
      IMPORTING iv_http_status   TYPE i
      RETURNING VALUE(rv_result) TYPE abap_bool.
    "! Delay in seconds for attempt n (1-based): 60, 120, 240 ... capped at 3600, plus jitter
    METHODS next_delay
      IMPORTING iv_attempt      TYPE i
      RETURNING VALUE(rv_delay) TYPE i.
ENDCLASS.

CLASS zcl_retry_policy IMPLEMENTATION.
  METHOD is_retryable.
    rv_result = xsdbool( iv_http_status = 0          " no response: timeout or connection error
                      OR iv_http_status = 408
                      OR iv_http_status = 429
                      OR iv_http_status = 502
                      OR iv_http_status = 503
                      OR iv_http_status = 504 ).
  ENDMETHOD.

  METHOD next_delay.
    DATA(lv_base) = 60 * ipow( base = 2 exp = iv_attempt - 1 ).
    IF lv_base > 3600.
      lv_base = 3600.
    ENDIF.
    " jitter up to 20 percent, derived from the current time to avoid a random generator dependency
    DATA(lv_jitter) = ( cl_abap_context_info=>get_system_time( ) MOD 100 ) * lv_base / 500.
    rv_delay = lv_base + lv_jitter.
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Reconciliation query outline (SQL, illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | Any database-backed receiver and an SAP extraction of sender data |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | All |
| Required objects | Example tables `sender_daily_totals`, `receiver_daily_totals` (e.g. in a data warehouse) |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Assumes both sides are available in one analytical store |
| Verification | Illustrative or pseudocode |

```sql
-- Daily POS reconciliation: compare receipt counts and revenue per store
SELECT s.store_id,
       s.business_day,
       s.receipt_count                         AS sender_receipts,
       r.receipt_count                         AS receiver_receipts,
       s.gross_revenue - r.gross_revenue       AS revenue_difference
FROM   sender_daily_totals   s
LEFT JOIN receiver_daily_totals r
       ON r.store_id = s.store_id AND r.business_day = s.business_day
WHERE  s.business_day = CURRENT_DATE - 1
  AND (r.store_id IS NULL
       OR s.receipt_count <> r.receipt_count
       OR ABS(s.gross_revenue - r.gross_revenue) > 0.01);
```

## 10. Explanation of the code

- **9.1** encodes the classification and backoff in one place so that every client class applies the same
  rules. Status 0 represents "no HTTP response" in this example convention.
- **9.2** is the safety net: even with perfect retries and idempotency, reconciliation detects lost or duplicated
  business effects.

## 11. Diagrams

### 11.1 Realistic architecture 1: retail POS to S/4HANA and analytics

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  POS[Store POS systems] -->|batches per store, receipt id| EIC[Edge Integration Cell]
  EIC -->|IDoc WPUBON or released API| S4[S/4HANA on-premise<br/>POS inbound / sales audit]
  EIC -->|copy| LAKE[Data lake via object store]
  S4 -->|replication flow CDS| DSP[Datasphere / BDC]
  LAKE --> DSP
  DSP --> REC[Reconciliation report:<br/>receipts and revenue per store]
  EIC -. errors .-> EQ[(Error queue + alert)]
```

Failure modes: store connectivity outages (store buffers and resends - idempotency by receipt id), month-end
volume peaks (edge runtime sizing), inbound IDoc errors (AIF or BD87 reprocessing).

### 11.2 Realistic architecture 2: purchasing with suppliers

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  S4C[S/4HANA Cloud Public Edition] -->|PO released event| EM[Event Mesh capability]
  EM --> CPI[Cloud Integration iFlow]
  CPI -->|read PO via released API| S4C
  CPI -->|EDIFACT ORDERS via TPM| SUP[Supplier]
  SUP -->|ORDRSP| CPI
  CPI -->|update confirmation via released API| S4C
```

Failure modes: supplier unreachable (JMS retries, then error queue), confirmation for unknown PO item
(non-retryable, business alert), duplicate confirmations (idempotent by supplier message id).

### 11.3 Realistic architecture 3: side-by-side supply chain exceptions

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  S4[S/4HANA] -->|delivery events| AEM[Advanced event mesh]
  AEM --> CAP[CAP exception app on BTP]
  CAP -->|read details| S4
  CAP -->|create task| BPA[SAP Build Process Automation]
  BPA -->|decision: expedite| CAP
  CAP -->|released API: change delivery date| S4
```

Failure modes: out-of-order events (read current state), compensation when expediting fails (saga step
cancels the task and notifies the planner).

## 12. Best practices

1. Write an **operations design** per interface before building it.
2. **Every queue has an owner and an alert.**
3. Use correlation ids everywhere.
4. Keep retries bounded and observable.
5. Reconcile financially relevant interfaces daily.
6. Prefer SAP's built-in exactly-once mechanisms (bgRFC, EO/EOIO) over home-made ones.

## 13. Common mistakes

| Mistake | Fix |
| --- | --- |
| Infinite retries | Maximum attempts + error queue |
| Retry on 400 errors | Classify errors |
| No idempotency on receivers | Inbox table or natural key upsert |
| Global ordering by default | Order per key only where needed |
| Monitoring only in the middleware | Combine ABAP, middleware, broker and central monitoring |

## 14. Anti-patterns

- **Synchronous chains** of four or more systems in a user transaction.
- **"Fire and forget" without error handling** for business-critical messages.
- **Manual reprocessing by developers in production** instead of a documented operator procedure.
- **Silent data repair** in the receiver without fixing the cause.

## 15. Performance considerations

- Retries multiply load; backoff prevents overload after outages.
- Ordering reduces parallelism; partition by key.
- Large payloads: claim check, compression, splitting.
- Monitoring with payload persistence costs storage and may violate data protection; persist selectively.

## 16. Security considerations

- Error queues contain business data: protect access, define retention.
- Reprocessing tools must respect authorizations (who may change and resend data).
- Logs must not contain secrets or tokens (SAP-INT-SECURITY-001).

## 17. Testing strategies

Failure injection checklist: receiver down; slow receiver (timeouts); duplicate message; out-of-order
messages; malformed payload; expired credentials; queue full; partial batch failure; restart of middleware
during processing.

## 18. Debugging and troubleshooting

| Where | Tool |
| --- | --- |
| ABAP outbound HTTP/SOAP | SRT_UTIL traces, application log |
| OData inbound | /IWFND/ERROR_LOG, /IWBEP/ERROR_LOG |
| IDoc | WE02, BD87 |
| tRFC / qRFC / bgRFC | SM58, SMQ1/SMQ2, SBGRFCMON |
| SOAP proxies | SRT_MONI |
| Middleware | Cloud Integration message monitor |
| Cross-system | SAP Cloud ALM integration monitoring (SRC-INT-014) |

## 19. Alternatives and trade-offs

| Choice | Trade-off |
| --- | --- |
| Synchronous with retry in caller | Simple, but blocks users and couples availability |
| Async via middleware | Robust, more components and monitoring work |
| Event-driven | Scales to many consumers, eventual consistency |
| Batch file exchange | Simple for bulk, latency and error granularity are poor |

## 20. Real-world enterprise scenarios

See the three architectures in section 11. A further pattern seen in brownfield programmes: an **interface
operations cockpit** built on Cloud ALM plus a weekly review of top error causes reduced the error backlog
more than any technical change.

## 21. Hands-on exercises

1. Write the operations design (section 8) for one interface you know.
2. Implement `ZCL_RETRY_POLICY` with ABAP Unit tests for each status class.
3. Draw a correlation id path through your landscape and find where it gets lost.

## 22. Exercises with reference solutions

**Exercise A.** A carrier sends the same status update up to three times. Design the receiver.
*Solution:* Idempotent receiver keyed by carrier message id; status updates applied only when the event
timestamp is newer than the stored one.

**Exercise B.** A nightly interface posts 50,000 invoices; 12 fail with validation errors. What should happen?
*Solution:* 49,988 post; the 12 go to an error queue or AIF with business-readable messages; owners correct and
reprocess; no full rerun.

## 23. Interview questions and answers

1. **How do you design a retry strategy?** Classify errors, exponential backoff with jitter, maximum attempts,
   error queue, alert, respect rate limits.
2. **What is an idempotent receiver?** A receiver that ignores repeated deliveries of the same message.
3. **How do you guarantee order in SAP integrations?** Per-key queues (qRFC/bgRFC), EOIO in Cloud Integration,
   IDoc serialization, partitioned queues; otherwise design for disorder.
4. **What is the transactional outbox and how do you get it in SAP?** Recording the outgoing message in the
   same transaction as the change and sending after commit; RAP events, bgPF and bgRFC provide it.
5. **How do you keep two systems consistent without distributed transactions?** Eventual consistency,
   idempotency, reconciliation, sagas with compensation.
6. **Which monitoring tools for S/4HANA integrations?** BD87/WE02, SM58, SMQ1/2, SBGRFCMON, SRT_MONI, Gateway
   error logs, AIF, SAP Cloud ALM integration monitoring.
7. **Sync or async for creating a sales order from a web shop?** Often async with immediate acknowledgement and
   status feedback; sync only if the shop must show the order number instantly and S/4HANA availability is
   assured.
8. **What is a dead-letter queue?** A queue for messages that cannot be processed after retries.
9. **What is a claim check?** Store a large payload elsewhere and pass a reference.
10. **What belongs in an interface runbook?** Owner, error types, reprocessing steps, escalation, reconciliation.

## 24. Mastery checklist

- [ ] I can write an operations design for an interface.
- [ ] I can define retries, idempotency and ordering per interface.
- [ ] I can name the monitoring tool for each SAP integration technology.
- [ ] I can present a full integration architecture with failure modes.

## 25. Related topics

- [Event-driven architecture](04-event-driven-architecture.md) (SAP-INT-EVENTS-001)
- [IDoc and RFC](05-idoc-rfc-in-a-clean-core-world.md) (SAP-INT-IDOC-RFC-001)
- [Non-functional requirements](../19-Enterprise-Architecture/04-non-functional-requirements.md) (SAP-EA-NFR-001)
- [Extraction and replication decision matrix](../11-Data-Analytics/05-extraction-and-replication-decision-matrix.md) (SAP-DATA-REPLICATION-001)

## 26. Official documentation and references

- SAP Cloud ALM integration monitoring content (SRC-INT-014).
- Integration Suite QoS (SRC-INT-001); bgPF (SRC-INT-008); CloudEvents (SRC-INT-013).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for patterns; medium for tool scope details.
- Not verified: AIF licensing and inclusion in S/4HANA editions; Cloud ALM coverage for each interface type in
  public cloud; Solution Manager monitoring end dates beyond the NetWeaver 7.5 timeline.
