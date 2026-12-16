---
id: SAP-INT-EVENTS-001
title: "Event-driven architecture with SAP S/4HANA business events, SAP Event Mesh and Advanced Event Mesh"
domain: INT
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-INT-OVERVIEW-001
  - SAP-RAP-EVENTS-001
related_topics:
  - SAP-INT-OVERVIEW-001
  - SAP-INT-SUITE-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-INT-PATTERNS-001
  - SAP-INT-SECURITY-001
  - SAP-RAP-EVENTS-001
  - SAP-CDS-CDC-001
  - SAP-DATA-REPLICATION-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-BTP-SERVICES-001
  - SAP-INT-IDOC-RFC-001
deployment_models:
  - S4HANA_PUBLIC_CLOUD
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_ON_PREMISE
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
minimum_release: "S/4HANA 1909+ for Enterprise Event Enablement with SAP Event Mesh (verify per event); RAP-native events from 2022; Advanced Event Mesh channel from 2023 (SRC-RAP-025)"
clean_core_status: level_a
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 12
tags: [event-driven-architecture, business-events, cloudevents, event-mesh, advanced-event-mesh, enterprise-event-enablement, pub-sub, queues, topics, idempotency, ordering, webhooks, asyncapi, event-consumption-model]
aliases: [EDA, S/4HANA business events, SAP Event Mesh, AEM, Solace, Enterprise Event Enablement, /IWXBE/CONFIG, notification events, data events]
sources: [SRC-INT-001, SRC-INT-002, SRC-INT-011, SRC-INT-012, SRC-INT-013, SRC-RAP-002, SRC-RAP-003, SRC-RAP-025, SRC-INT-009, SRC-CLOUD-004]
---

# Event-driven architecture with S/4HANA business events

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 12 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | High and rising - side-by-side extensions, BTP and Integration Suite projects use S/4HANA events as the standard trigger |
| Future relevance | High - events are a Level A integration style and a core part of SAP's extension architecture |
| Clean Core relevance | Level A when SAP-delivered or RAP-based released events are used |
| Products and releases | S/4HANA (all editions), BTP ABAP environment, SAP Event Mesh, SAP Integration Suite, advanced event mesh |
| Deployment models | All S/4HANA editions; BTP runtimes as consumers |

> **Scope note:** How to *declare, raise and consume* events inside a RAP business object is covered in
> [RAP business events](../06-RAP/07-business-events.md) (SAP-RAP-EVENTS-001). This module covers the
> **architecture**: brokers, topics, delivery guarantees, payload design, ordering, idempotency, governance and
> the S/4HANA configuration path.

## 1. Executive summary

In an event-driven architecture (EDA) a system **publishes facts** ("business partner changed",
"sales order created") to a **broker**, and any number of **subscribers** react without the publisher knowing
them. SAP S/4HANA publishes standard **business events** for many business objects; the SAP Business
Accelerator Hub lists them with AsyncAPI specifications. Custom RAP business objects can publish their own
events (SAP-RAP-EVENTS-001).

SAP offers three broker options in 2026:

| Option | What it is | Typical use |
| --- | --- | --- |
| **SAP Event Mesh** (standalone BTP service) | Managed broker with queues and topics; protocols AMQP, MQTT and REST; at-least-once delivery (SRC-INT-001) | Small to medium SAP-centric event flows |
| **Event Mesh capability of SAP Integration Suite** | Broker inside an Integration Suite tenant; same functionality as the standalone service but a different implementation (SRC-INT-002) | Customers already licensed for Integration Suite who want events and iFlows together |
| **SAP Integration Suite, advanced event mesh** (AEM) | Distributed mesh of brokers across clouds and on-premise, based on Solace technology (SRC-INT-001) | High volume, multi-region, hybrid, non-SAP producers and consumers, event replay and fine-grained topic routing |

S/4HANA connects to these brokers through **Enterprise Event Enablement** (on-premise and Private Edition:
transactions under `/IWXBE/`; public cloud: communication arrangements). Events travel in the **CloudEvents**
format (SRC-INT-013), which gives each event an `id`, `source`, `type` and `specversion` and so enables
duplicate detection and routing.

The core design rules:

1. Events are **notifications of facts**, not commands and not a bulk replication channel.
2. Delivery is **at least once**: every consumer must be **idempotent**.
3. **Ordering is not guaranteed** across topics, queues or consumers unless you design for it.
4. Consumers that need full data **read it through a released API** after receiving a notification.
5. For data replication to analytics, use **extraction or replication** instead (SAP-DATA-REPLICATION-001).

## 2. Learning objectives

1. Explain publish/subscribe, queues, topics and subscriptions in SAP's broker offerings.
2. Choose between SAP Event Mesh, the Integration Suite capability and advanced event mesh.
3. Configure the path from S/4HANA business events to a broker (on-premise and public cloud) at a conceptual level.
4. Read and design CloudEvents payloads; distinguish notification and data events.
5. Design idempotent, order-tolerant consumers in ABAP Cloud, CAP and Cloud Integration.
6. Decide between events, APIs, IDocs and replication for a given requirement.
7. Govern event catalogues, versioning and monitoring.

## 3. Prerequisites

- [Integration landscape and decision guide](01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001).
- [RAP business events](../06-RAP/07-business-events.md) (SAP-RAP-EVENTS-001).
- Basic messaging concepts (queue, topic, acknowledgement).

## 4. Conceptual explanation

### 4.1 Vocabulary

| Term | Meaning |
| --- | --- |
| **Event** | An immutable record that something happened, with a type, a source, a time and a payload |
| **Producer / publisher** | The system that emits the event (for example S/4HANA) |
| **Broker** | Middleware that accepts, stores and routes events (Event Mesh, AEM) |
| **Topic** | A named address an event is published to; hierarchical, for example `sap/s4/beh/businesspartner/v1/BusinessPartner/Created/v1` (SRC-INT-011) |
| **Queue** | Durable storage for a subscriber; a queue subscribes to one or more topics (wildcards possible) |
| **Subscription** | The rule linking a topic pattern to a queue or a webhook |
| **Consumer** | The application that reads from a queue or receives a webhook call |
| **Webhook** | Broker pushes the event over HTTP to a consumer endpoint instead of the consumer pulling from a queue |

### 4.2 Point-to-point versus publish/subscribe

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph P2P[Point-to-point]
    A1[Producer] --> Q1[(Queue)] --> C1[One consumer]
  end
  subgraph PS[Publish/subscribe]
    A2[S/4HANA] --> T{{Topic sap/s4/beh/.../Changed/v1}}
    T --> QA[(Queue CRM)] --> CA[CRM adapter]
    T --> QB[(Queue Pricing)] --> CB[Pricing extension]
    T --> QC[(Queue Data lake)] --> CC[Lake loader]
  end
```

The Event Mesh capability of Integration Suite supports both patterns (SRC-INT-002). Publish/subscribe is
what makes EDA valuable: a new consumer is added by creating a queue and a subscription, without touching the
producer.

### 4.3 S/4HANA business events

S/4HANA delivers business events per business object and operation, for example
`sap.s4.beh.businesspartner.v1.BusinessPartner.Changed.v1` (SRC-INT-012). The Business Accelerator Hub lists
the events with their payload schemas and AsyncAPI documents.

| Event style | Payload | Consumer behaviour |
| --- | --- | --- |
| **Notification event** | Keys and a few attributes (for example the business partner number) | Reads current data through a released API (OData A2X) when it needs details (SRC-INT-012) |
| **Data event** | Payload carries the business data of the changed object | Can process without calling back, but payload size, data protection and versioning are harder |

> **SAP official:** SAP sample material describes notification events as carrying the key only, so that
> consumers retrieve details through the corresponding API, while data events carry the data itself
> (SRC-INT-012). Which style a given event uses is shown in its Business Accelerator Hub entry.

> **Expert judgment:** Prefer notification events plus API reads for master data that changes often and
> carries personal data. Use data events when consumers cannot call back (for example external partners
> without API access) and the payload is small and stable.

### 4.4 The CloudEvents envelope

CloudEvents 1.0 requires `id`, `source`, `specversion` and `type`; optional attributes include
`datacontenttype`, `subject` and `time` (SRC-INT-013). The combination of `source` and `id` must be unique per
distinct event, which gives consumers a natural **deduplication key**.

```json
{
  "specversion": "1.0",
  "type": "sap.s4.beh.businesspartner.v1.BusinessPartner.Changed.v1",
  "source": "/default/sap.s4.beh/S4PRD100",
  "id": "4fa2c5e0-9d3b-1eef-b1c2-0a8b7c6d5e4f",
  "time": "2026-11-30T09:14:22Z",
  "datacontenttype": "application/json",
  "data": { "BusinessPartner": "1000123" }
}
```

The `source` value format shown is illustrative; the actual value depends on the channel configuration.

### 4.5 Broker options in detail

| Criterion | SAP Event Mesh (standalone) | Event Mesh in Integration Suite | Advanced event mesh |
| --- | --- | --- | --- |
| Positioning (SRC-INT-001, SRC-INT-002) | Standalone service | Capability inside Integration Suite | Standalone service, distributed mesh |
| Protocols | AMQP, MQTT, REST | Message client via Event Mesh instance and service key; integrates with iFlows | Several open protocols and APIs (verify current list) |
| Topology | One broker per subaccount | Within the Integration Suite tenant | Many brokers across regions, clouds and on-premise, connected as a mesh |
| Delivery | At least once | At least once (verify) | Guaranteed messaging with persistence; replay (verify per plan) |
| S/4HANA channel | Yes (classic channel) | Yes (communication arrangement as channel, SRC-INT-002) | Yes, dedicated channel type from S/4HANA 2023 (SRC-RAP-025) |
| Best for | Few SAP producers, moderate volume | Integration Suite customers combining events and flows | Enterprise event backbone, high volume, hybrid |

> **Forecast:** SAP describes advanced event mesh as its strategic enterprise-grade broker; customers with
> growing event volumes should evaluate it early. This is a direction, not a commitment to retire other
> options. Verify current positioning and commercial terms before deciding.

### 4.6 Delivery guarantees

| Guarantee | Meaning | Consequence |
| --- | --- | --- |
| At most once | Event may be lost, never duplicated | Not acceptable for business processes |
| **At least once** | Event is delivered until acknowledged; duplicates possible | Consumers must be idempotent |
| Exactly once | Each event processed exactly once | Not provided end-to-end by brokers; you build it with idempotent consumers and transactional processing |

### 4.7 Ordering

Ordering is guaranteed at best **within one queue to one consumer**. Parallel consumers, retries, several
queues or several brokers all break global ordering. Design approaches:

1. **Tolerate disorder:** consumers read the current state through an API (notification events make this
   natural); the last read wins.
2. **Version check:** carry a change timestamp or version in the event; discard events older than what you
   already processed for that key.
3. **Partition by key:** route events for the same key to the same queue and process sequentially (AEM
   supports partitioned queues; verify configuration).
4. **Sequence in the consumer:** buffer and reorder by sequence number (complex; rarely worth it).

### 4.8 Events versus other styles

| Requirement | Prefer |
| --- | --- |
| Several systems react to the same business change | Event |
| Caller needs an answer now | Synchronous API |
| Business document exchange with partners (orders, invoices) with established EDI standards | IDoc / B2B via Integration Suite |
| Replicate tables or CDS views for analytics, with initial load and delta | Replication flows / CDC (SAP-CDS-CDC-001, SAP-DATA-REPLICATION-001) |
| Command another system to do something and track the result | API call or asynchronous message with a reply; not a "fact" event |

## 5. Internal working and architecture

### 5.1 S/4HANA on-premise and Private Edition path

The tutorial for event processing with S/4HANA on-premise shows the configuration chain (SRC-INT-011):

| Step | Transaction / object | Purpose |
| --- | --- | --- |
| 1 | Event Mesh instance and **service key** on BTP | Credentials for S/4HANA |
| 2 | `/IWXBE/CONFIG` | Create a **channel** from the service key |
| 3 | `/IWXBE/OUTBOUND_CFG` | Create **outbound bindings**: which topics the channel publishes |
| 4 | `/IWXBE/INBOUND_CFG` | Inbound bindings, when S/4HANA consumes events |
| 5 | `/IWXBE/SUBSCRIPTION` | Check subscriptions |
| 6 | Broker | Create queue, subscribe the queue to topics |

For advanced event mesh, S/4HANA 2023 offers a dedicated channel type that uses an SM59 destination with
certificate-based authentication (SRC-RAP-025).

### 5.2 S/4HANA Cloud Public Edition path

In public cloud, an administrator creates a **communication arrangement** for the event scenario, which acts
as the channel, and maintains the outbound topics there (SRC-INT-002). No `/IWXBE/` transactions are used.

### 5.3 BTP ABAP environment and RAP

RAP business objects in the ABAP environment or on S/4HANA raise events; **event bindings** map them to
external event types, and an **event consumption model** generated from an AsyncAPI document lets ABAP Cloud
consume external events (SRC-RAP-003, SRC-INT-011). `CL_ABAP_BEHAVIOR_EVENT_HANDLER` and
`XCO_CP_EVENT_BINDING` are released objects in the Cloudification Repository (SRC-CLOUD-004, checked on 2026-12-15).

### 5.4 End-to-end architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph S4[S/4HANA]
    BO[Business object<br/>standard or RAP] --> EEE[Enterprise Event Enablement<br/>channel + outbound binding]
  end
  EEE -->|CloudEvent| BRK[(Broker<br/>Event Mesh / AEM)]
  BRK --> Q1[(Queue: CPI)]
  BRK --> Q2[(Queue: CAP app)]
  BRK --> Q3[(Queue: ABAP env)]
  BRK -->|webhook| WH[External endpoint]
  Q1 --> CPI[Cloud Integration iFlow] --> EXT[Non-SAP CRM]
  Q2 --> CAP[CAP service on BTP] -->|read details| API[S/4HANA released OData API]
  Q3 --> ABAP[ABAP Cloud consumer<br/>event consumption model]
```

## 6. Business use cases

- **Business partner synchronisation:** S/4HANA publishes BusinessPartner Changed; a CRM adapter reads the
  partner through the released API and updates the CRM.
- **Retail article publication:** article master changes trigger events; e-commerce, POS and pricing services
  subscribe independently.
- **Sales order follow-up:** a BTP app sends a confirmation message to a customer portal when a sales order is
  created.
- **Supply chain exception alerts:** delivery delayed events trigger a workflow in SAP Build Process
  Automation (verify which events are available for your process).
- **Purchasing:** purchase order released events notify a supplier collaboration platform via Cloud
  Integration.

## 7. Technical use cases

- Replacing polling jobs (`SELECT ... WHERE changed_at > last_run`) with event subscriptions.
- Decoupling custom extensions from the core: the extension subscribes instead of being called inside the
  standard transaction (no user exit in the save path).
- Feeding a cache in a BTP application that must stay current.
- Fan-out to many consumers without point-to-point interfaces.

## 8. Step-by-step implementation

1. **Find the event:** search the Business Accelerator Hub for the business object; read the AsyncAPI spec
   and decide whether it is a notification or data event.
2. **Choose the broker** using section 4.5.
3. **Configure S/4HANA:** channel and outbound bindings (on-premise) or communication arrangement (public
   cloud).
4. **Configure the broker:** queue per consumer, subscription to the topic (wildcards sparingly).
5. **Build the consumer:** ABAP Cloud event consumption model, CAP messaging, or Cloud Integration AMQP sender
   adapter reading the queue (SRC-INT-002).
6. **Make it idempotent and order-tolerant** (sections 4.6, 4.7, 9.2).
7. **Monitor:** queue depth, dead-message queues, consumer errors (SAP-INT-PATTERNS-001).
8. **Document** the event in the interface register (producer, topic, consumers, owner, version).

## 9. Code examples

### 9.1 Event catalogue entry (YAML, documentation artefact)

| Attribute | Value |
| --- | --- |
| SAP product | Any (documentation) |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | All |
| Required objects | None - example interface register entry |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Field names are a team convention, not an SAP format |
| Verification | Illustrative or pseudocode |

```yaml
event_id: EVT-0007
event_type: sap.s4.beh.businesspartner.v1.BusinessPartner.Changed.v1
topic: sap/s4/beh/businesspartner/v1/BusinessPartner/Changed/v1
style: notification          # key only; consumers call API_BUSINESS_PARTNER (A2X)
producer:
  system: S/4HANA production
  channel: EM_PRD_MAIN
broker: SAP Event Mesh (subaccount integration-prd)
consumers:
  - name: CRM adapter (Cloud Integration)
    queue: crm/bp-changes
    idempotency_key: source + id
    ordering: last-write-wins via API read
  - name: Customer portal cache (CAP)
    queue: portal/bp-changes
    idempotency_key: source + id
owner: Master data integration team
data_protection: payload carries only the partner number; no personal data in the event
version_policy: consumers must ignore unknown fields; new major version gets a new topic
```

### 9.2 Idempotent ABAP Cloud consumer logic

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment; S/4HANA Cloud Public Edition; S/4HANA 2022+ (ABAP Cloud) |
| Target release | Current cloud releases; on-premise 2022+ |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD, S4HANA_PRIVATE_CLOUD, S4HANA_ON_PREMISE |
| Required objects | Example custom objects: table `ZEVT_INBOX` (event id, source, type, received at, status), class `ZCL_BP_EVENT_PROCESSOR`, client interface `ZIF_BP_API_CLIENT` |
| Required released APIs | `CL_ABAP_CONTEXT_INFO`; the generated event consumption model handler interface (name depends on your model) |
| Clean Core | Level A |
| Known limitations | The handler method that the event consumption model generates is not shown; call this processor from it. The duplicate check is simplified; with parallel processing use a unique key on the table and handle the duplicate-key error |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_bp_event_processor DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS constructor IMPORTING io_api TYPE REF TO zif_bp_api_client.
    "! Called by the handler of the event consumption model
    METHODS process
      IMPORTING iv_event_id        TYPE sysuuid_c36
                iv_source          TYPE string
                iv_business_partner TYPE char10.
  PRIVATE SECTION.
    DATA mo_api TYPE REF TO zif_bp_api_client.
ENDCLASS.

CLASS zcl_bp_event_processor IMPLEMENTATION.
  METHOD constructor.
    mo_api = io_api.
  ENDMETHOD.

  METHOD process.
    " 1. Deduplicate on source + id (CloudEvents guarantees uniqueness of this pair)
    SELECT SINGLE @abap_true FROM zevt_inbox
      WHERE event_id = @iv_event_id AND source = @iv_source
      INTO @DATA(lv_seen).
    IF lv_seen = abap_true.
      RETURN.                          " duplicate delivery: acknowledge and do nothing
    ENDIF.

    " 2. Read the current state (tolerates out-of-order events)
    DATA(ls_partner) = mo_api->read_business_partner( iv_business_partner ).

    " 3. Apply the change to the local model (example: refresh a cache table)
    MODIFY zbp_cache FROM @( VALUE #( business_partner = ls_partner-business_partner
                                      name             = ls_partner-name
                                      blocked          = ls_partner-blocked
                                      refreshed_at     = cl_abap_context_info=>get_system_time( ) ) ).

    " 4. Remember the event in the same LUW as the change
    INSERT zevt_inbox FROM @( VALUE #( event_id    = iv_event_id
                                       source      = iv_source
                                       received_on = cl_abap_context_info=>get_system_date( )
                                       status      = 'P' ) ).
  ENDMETHOD.
ENDCLASS.
```

### 9.3 Cloud Integration consumer outline (pseudocode)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Integration Suite, Cloud Integration |
| Target release | Current |
| ABAP language version | n/a |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | Example iFlow `BP_Changed_to_CRM`, queue `crm/bp-changes` |
| Required released APIs | S/4HANA Business Partner (A2X) OData API |
| Clean Core | Level A on the S/4HANA side |
| Known limitations | iFlows are modelled graphically; this is a textual outline, not an export format |
| Verification | Illustrative or pseudocode |

```text
Sender:   AMQP adapter -> queue crm/bp-changes (Event Mesh), acknowledge on successful end
Step 1:   Content modifier: read $.id, $.source, $.data.BusinessPartner into properties
Step 2:   Idempotent process call (Cloud Integration idempotent process call step)
          key = ${property.source}:${property.id}; skip when already processed
Step 3:   Request-reply: OData V2 receiver -> API_BUSINESS_PARTNER, GET A_BusinessPartner('<key>')
Step 4:   Message mapping S/4 BP -> CRM account
Step 5:   Request-reply: REST receiver -> CRM upsert by external id (idempotent at target)
Exception subprocess:
          4xx from CRM  -> log, send to error queue crm/bp-changes-error, end (no retry)
          5xx/timeout   -> escalate, leave message un-acknowledged so the broker redelivers
```

### 9.4 CAP consumer outline (Node.js)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Cloud Application Programming Model on BTP |
| Target release | Current CAP release (verify messaging configuration keys) |
| ABAP language version | n/a |
| Deployment model | BTP_CLOUD_FOUNDRY, BTP_KYMA |
| Required objects | Example CAP service; messaging bound to an Event Mesh instance |
| Required released APIs | S/4HANA Business Partner API (remote service) |
| Clean Core | Level A on the S/4HANA side |
| Known limitations | Event name and service wiring depend on the imported AsyncAPI/EDMX; configuration keys vary by CAP version |
| Verification | Illustrative or pseudocode |

```javascript
// srv/bp-listener.js  (illustrative)
const cds = require('@sap/cds')

module.exports = async () => {
  const messaging = await cds.connect.to('messaging')
  const bupa      = await cds.connect.to('API_BUSINESS_PARTNER')
  const db        = await cds.connect.to('db')

  messaging.on('sap.s4.beh.businesspartner.v1.BusinessPartner.Changed.v1', async msg => {
    const { BusinessPartner } = msg.data
    const eventKey = `${msg.headers?.source}:${msg.headers?.id}`   // header names: verify

    const seen = await db.run(SELECT.one.from('my.Inbox').where({ eventKey }))
    if (seen) return                                                // duplicate

    const bp = await bupa.run(SELECT.one.from('A_BusinessPartner').where({ BusinessPartner }))
    await db.run(UPSERT.into('my.PartnerCache').entries({ ID: BusinessPartner, name: bp.BusinessPartnerFullName }))
    await db.run(INSERT.into('my.Inbox').entries({ eventKey }))
  })
}
```

## 10. Explanation of the code

- **9.1** turns events into governed assets: each has an owner, consumers, a deduplication key and a version
  policy. Without such a register, event landscapes grow into untraceable webs.
- **9.2** shows the three consumer duties: deduplicate, read current state, record processing **in the same
  LUW** as the business change. If the change succeeds but the inbox insert fails (or vice versa), the next
  redelivery would process twice or never.
- **9.3** separates non-retryable errors (send to an error queue) from retryable ones (leave the message
  unacknowledged so the broker redelivers). Cloud Integration's idempotent process call step is the built-in
  deduplication tool.
- **9.4** applies the same rules in CAP. The handler is short because CAP handles connection, acknowledgement
  and retries; the duplicate check remains your responsibility.

## 11. Diagrams

### 11.1 Choosing an integration style for a change notification

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Something changed in S/4HANA] --> B{More than one interested system,<br/>now or likely later?}
  B -- no --> C{Receiver needs it immediately<br/>and can be called?}
  C -- yes --> D[Direct API call or bgPF outbound call]
  C -- no --> E[Event anyway if a standard event exists;<br/>otherwise scheduled API pull]
  B -- yes --> F{Is it bulk data for analytics?}
  F -- yes --> G[Replication flow / CDC<br/>SAP-DATA-REPLICATION-001]
  F -- no --> H{Standard business event exists?}
  H -- yes --> I[Subscribe to SAP event]
  H -- no --> J{Custom RAP BO?}
  J -- yes --> K[Define RAP business event<br/>SAP-RAP-EVENTS-001]
  J -- no --> L[Derived event via wrapper RAP BO<br/>or classic Level B option; document]
```

### 11.2 Failure handling

```mermaid
sequenceDiagram
  participant B as Broker queue
  participant C as Consumer
  participant API as S/4HANA API
  participant DLQ as Error / dead-message queue
  B->>C: deliver event (attempt 1)
  C->>API: read details
  API-->>C: 503
  C-->>B: no ack (retryable)
  B->>C: redeliver (attempt 2, after delay)
  C->>API: read details
  API-->>C: 200
  C-->>B: ack
  Note over C,DLQ: Non-retryable error (bad data): consumer moves event to DLQ and acks
```

## 12. Best practices

1. **One queue per consumer**, never shared between unrelated consumers.
2. **Idempotent consumers** keyed by `source` + `id`.
3. **Ignore unknown fields** and version events by type and topic (`.../v1`, `.../v2`).
4. Keep **personal data out of event payloads** where a key suffices.
5. **Dead-message handling** for every queue, with an owner and an alert.
6. Use **specific topic subscriptions**; broad wildcards hide what a consumer depends on.
7. Publish events **after commit** (RAP does this for you) so consumers never see uncommitted facts.
8. Maintain an **event catalogue** with producers, consumers and owners.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Assuming exactly-once delivery | Duplicate postings | Idempotent consumers |
| Assuming global order | Old data overwrites new | Read current state or compare versions |
| Using events for bulk initial loads | Broker overload, incomplete data | Initial load by replication or API, then events for deltas |
| Consumer does heavy work before acknowledging | Redelivery storms on timeout | Acknowledge after durable hand-off; process asynchronously |
| No error queue | Poison messages block the queue | Configure dead-message handling |
| Embedding commands in events ("PleaseCreateInvoice") | Tight coupling disguised as EDA | Use an API or a command message with a clear owner |

## 14. Anti-patterns

- **Event as remote procedure call:** the producer waits for a reply event before continuing.
- **Fat events everywhere:** full documents in every event, creating hidden data replication and data
  protection risks.
- **Topic sprawl:** a new topic per consumer instead of per fact.
- **Hidden consumers:** subscriptions created without registration, so nobody knows the impact of a change.

## 15. Performance considerations

- Broker limits (message size, throughput, queue size) depend on service plan; verify the current limits for
  your plan before designing high-volume flows.
- Notification events multiply API reads: 10,000 changes create 10,000 API calls per consumer. Batch reads or
  use data events or replication for mass changes such as mass maintenance runs.
- Consumers should scale horizontally only if ordering per key is not required or is partitioned.
- On S/4HANA on-premise, event publishing uses background processing; monitor the related queues during mass
  runs (exact monitoring transactions for Enterprise Event Enablement require verification).

## 16. Security considerations

- Broker credentials (service keys, client certificates) belong in channels and destinations, never in code.
- Use certificate-based authentication where offered (AEM channel uses certificates, SRC-RAP-025).
- Restrict which topics each client may publish to and subscribe from (Event Mesh service descriptor rules or
  AEM ACL profiles; verify configuration options).
- Webhook endpoints must authenticate the broker (OAuth client credentials or mutual TLS) and validate the
  payload.
- Treat events with personal data like any personal data transfer: purpose, retention, consent, logging.

## 17. Testing strategies

- **Contract tests** against the AsyncAPI schema of the event.
- **Duplicate and out-of-order tests:** deliver the same event twice; deliver Changed before Created.
- **Poison message test:** malformed payload ends in the error queue, not in an endless retry.
- **RAP event tests:** `CL_RAP_EVENT_TEST_ENVIRONMENT` is released for testing RAP events (Cloudification
  Repository; see SAP-RAP-TESTING-001).
- **Load test** with realistic burst patterns (month-end, mass changes).

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| No events arrive | Channel active? Outbound binding for the topic? Queue subscribed to the exact topic (namespace prefix)? (SRC-INT-011) |
| Events arrive in one queue but not another | Subscription patterns; topic case and version suffix |
| Consumer receives the same event repeatedly | Consumer not acknowledging; processing exceeds timeout; exception before ack |
| Consumer sees stale data | Event processed before the API reflects the commit (rare with after-commit publishing) or old event processed after a newer one; add version check |
| Queue grows steadily | Consumer too slow or failing; scale out or fix errors; check error queue |

## 19. Alternatives and trade-offs

| Alternative | Gain | Loss |
| --- | --- | --- |
| Scheduled API pull | Simple, no broker | Latency, load from polling, change detection logic in consumer |
| IDoc with change pointers | Mature, partner standards, built-in monitoring | Level B, on-premise centric, point-to-point |
| Replication flow / CDC | Bulk and delta, analytic targets | Not a business process trigger |
| Direct API push from a RAP action | Immediate | Couples producer to each consumer |

## 20. Real-world enterprise scenarios

**Retail article publication backbone.** A fashion retailer runs S/4HANA on-premise with dozens of downstream
systems (web shop, marketplaces, POS, pricing, PIM). Previously each system received IDocs through
point-to-point partner profiles. The target architecture publishes article change notifications through
advanced event mesh. Each consumer has its own queue and reads the article through a released or custom
RAP-based API. Initial loads still run through bulk APIs or replication. IDocs remain for two legacy partners
during transition. Key lesson: mass changes at season start produced bursts; partitioned queues and
API batch reads were needed.

**Purchasing collaboration.** Purchase order events from S/4HANA Cloud Public Edition flow to the Integration
Suite Event Mesh capability; an iFlow reads the order through the released API and sends it to a supplier
network. Error queues are monitored in Cloud Integration, and failed messages are re-processed after
correction.

**Supply chain exception handling.** A planning extension on BTP subscribes to stock and delivery events and
raises exceptions in a CAP application, keeping the S/4HANA core free of custom code in the delivery save
process.

## 21. Hands-on exercises

1. Follow the SAP tutorial for event processing (SRC-INT-011) in a trial or sandbox: create a queue, subscribe
   to a business partner topic and observe events.
2. Write the event catalogue entry (9.1) for a sales order created event of your choice; identify its payload
   style from the Business Accelerator Hub.
3. Implement the idempotent consumer (9.2) logic and write ABAP Unit tests for duplicate and out-of-order
   events with a test double for the API client.

## 22. Exercises with reference solutions

**Exercise A.** Five systems need to know when a customer's credit block changes. Today each system polls a
custom RFC every 10 minutes. Propose a target design.

*Solution:* Use the standard business partner (or relevant credit management) change event if available;
otherwise create a RAP-based event in a wrapper. Publish to a broker; one queue per system; consumers read the
current block status through a released API. Retire the custom RFC (Level C/D) after migration. Add version
checks so an old event never unblocks a customer.

**Exercise B.** A consumer received "SalesOrder Changed" before "SalesOrder Created" and failed because the
order did not exist locally. What do you change?

*Solution:* Make the consumer upsert based on the current state read from the API (create if missing), or
treat a missing record as "create". Never rely on event order.

**Exercise C.** Which broker for a company with one S/4HANA system, three BTP apps and 2,000 events per day?

*Solution:* SAP Event Mesh or the Integration Suite capability (if Integration Suite is already licensed) is
sufficient. Advanced event mesh becomes attractive with high volume, multi-region, hybrid brokers or
non-SAP event producers.

## 23. Interview questions and answers

1. **What is the difference between a notification event and a data event?** Notification carries keys only;
   consumers read details through an API. Data events carry the business data.
2. **Why must event consumers be idempotent?** Brokers deliver at least once; retries and redeliveries create
   duplicates.
3. **How do you deduplicate CloudEvents?** Use the pair `source` and `id`, which must be unique per event
   (SRC-INT-013).
4. **How do you configure S/4HANA on-premise to publish to Event Mesh?** Service key, channel in
   `/IWXBE/CONFIG`, outbound bindings in `/IWXBE/OUTBOUND_CFG`, then queues and subscriptions on the broker.
5. **What changes in S/4HANA Cloud Public Edition?** Channel and topics are configured in a communication
   arrangement instead of `/IWXBE/` transactions.
6. **When would you choose advanced event mesh?** High throughput, multi-region or hybrid broker topology,
   non-SAP producers, replay, partitioned queues.
7. **Is event ordering guaranteed?** No, not across queues, consumers or retries; design for disorder.
8. **Events or replication for a data lake?** Replication or CDC for bulk and delta; events for process
   triggers. Events may complement replication for near-real-time signals.
9. **Where do RAP events fit?** They let custom RAP BOs publish their own Level A events through event
   bindings (SAP-RAP-EVENTS-001).
10. **What is a dead-message queue for?** It holds events that cannot be processed so that they do not block
    the queue and can be analysed and replayed.
11. **How do you version events?** New major version as a new event type and topic suffix; consumers ignore
    unknown fields for minor additions.
12. **What is a webhook subscription?** The broker pushes events to an HTTP endpoint instead of the consumer
    pulling from a queue; the endpoint must authenticate the broker and return success quickly.

## 24. Mastery checklist

- [ ] I can explain topics, queues, subscriptions and webhooks.
- [ ] I can choose between Event Mesh, the Integration Suite capability and advanced event mesh.
- [ ] I can describe the S/4HANA configuration path for on-premise and public cloud.
- [ ] I can design an idempotent and order-tolerant consumer.
- [ ] I can decide between events, APIs, IDocs and replication.
- [ ] I can set up an event catalogue with owners and version rules.

## 25. Related topics

- [RAP business events](../06-RAP/07-business-events.md) (SAP-RAP-EVENTS-001)
- [Integration landscape and decision guide](01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001)
- [SAP Integration Suite](02-sap-integration-suite.md) (SAP-INT-SUITE-001)
- [Patterns, error handling and monitoring](07-integration-patterns-error-handling-monitoring.md) (SAP-INT-PATTERNS-001)
- [Extraction and replication decision matrix](../11-Data-Analytics/05-extraction-and-replication-decision-matrix.md) (SAP-DATA-REPLICATION-001)
- [CDS extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001)

## 26. Official documentation and references

- SAP Learning: Integration Suite capabilities (SRC-INT-001) and Event Mesh capability (SRC-INT-002).
- SAP Developers tutorial: event processing with S/4HANA on-premise (SRC-INT-011).
- SAP-samples event-driven CodeJam (SRC-INT-012).
- CloudEvents specification 1.0 (SRC-INT-013).
- RAP business events documentation (SRC-RAP-002, SRC-RAP-003) and the AEM channel blog (SRC-RAP-025).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-high for concepts and configuration chain; medium for broker feature comparisons.
- Verified against: SRC-INT-001, SRC-INT-002, SRC-INT-011, SRC-INT-012, SRC-INT-013, SRC-RAP-025.
- Not verified: current AEM protocol list, replay and partitioned queue options per plan; broker limits per
  plan; webhook configuration details in each broker; monitoring transactions for Enterprise Event Enablement
  on-premise; minimum release per individual standard event; CAP messaging header names.
