---
id: SAP-RAP-EVENTS-001
title: RAP business events
domain: RAP
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-EML-001
related_topics:
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-EML-001
  - SAP-RAP-PROJECTS-001
  - SAP-RAP-TESTING-001
  - SAP-RAP-ODATA-001
  - SAP-BTP-SERVICES-001
  - SAP-CAP-REMOTE-S4-001
  - SAP-INT-OVERVIEW-001
  - SAP-INT-EVENTS-001
  - SAP-SCM-PROCESSES-001
  - SAP-RETAIL-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-REPL-CATALOGUE-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-INTEGRATION-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "S/4HANA 2023+ on-premise/Private Cloud for the patterns shown (RAP110 baseline); direct Advanced Event Mesh channel from S/4HANA 2023 per SAP community post; managed events and event side effects: requires_verification"
clean_core_status: level_a
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 6
tags: [rap, business-events, event-binding, raise-entity-event, event-mesh, advanced-event-mesh, event-handler, cl-abap-tx, eda]
aliases: [RAP events, RAP business events, event-driven architecture ABAP, SAP Event Mesh RAP]
sources: [SRC-RAP-002, SRC-RAP-003, SRC-RAP-013, SRC-RAP-014, SRC-RAP-015, SRC-RAP-016, SRC-RAP-019, SRC-RAP-025, SRC-RAP-008]
---

# RAP business events

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 6 hours (at 10 h/week: less than 1 week) |
| Market relevance | Medium to high - event-driven integration with SAP Event Mesh / Advanced Event Mesh is a core BTP integration pattern; RAP events are how custom BOs participate. |
| Future relevance | High - SAP positions events as the decoupling mechanism for clean core extensions and side-by-side apps. |
| Clean Core relevance | Level A - raising and consuming events of own BOs and released SAP events uses only released mechanisms. |
| Products and releases | S/4HANA 2023+ (recommended), S/4HANA Cloud Public Edition, BTP ABAP environment |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

A **RAP business event** tells the world that something significant happened
to a business object: a requisition was approved, an article was released,
an exception was resolved. You declare events in the BDEF, optionally with a
payload (a CDS abstract entity), and raise them with `RAISE ENTITY EVENT`
**in the late save phase**, after the point of no return - so an event is
only published for changes that are really saved (SRC-RAP-002).

Events can be consumed in two ways (SRC-RAP-003):

- **Locally**, in the same system, by an **event handler class** declared
  `FOR EVENTS OF` the BO. Handlers run asynchronously in their own
  transaction.
- **Remotely**, through an **event binding** that maps the event to a type
  name (namespace, business object, operation, version) and an outbound
  channel to **SAP Event Mesh** or, from S/4HANA 2023, directly to **SAP
  Integration Suite, Advanced Event Mesh** (SRC-RAP-025).

The PRA example raises `Approved` and `Rejected` in `save_modified` and
consumes `Approved` locally to write a follow-up log - the place where a
real implementation would create the SAP purchase requisition.

## 2. Learning objectives

After this module you can:

- Declare events with and without payload in a BDEF.
- Raise events correctly in `save` / `save_modified`.
- Implement a local event handler, including the transactional phase
  switch with `CL_ABAP_TX`.
- Create an event binding and explain how events reach SAP Event Mesh or
  Advanced Event Mesh.
- Explain release contracts for events (C1 for local consumption through
  released BO interfaces, C2 for remote event bindings).
- Test events with the RAP event test double.

## 3. Prerequisites

- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md) and the save
  sequence in [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md).
- [SAP-RAP-EML-001](05-eml.md) for EML in handlers.
- Basic idea of publish/subscribe messaging.

## 4. Conceptual explanation

### 4.1 Declaring events

BDEF syntax from the BDL cheat sheet (SRC-RAP-016):

| Declaration | Meaning |
| --- | --- |
| `event Rejected;` | Event without payload (keys only) |
| `event Approved parameter ZD_PRA_ApprovedEvt;` | Flat payload from an abstract entity |
| `event e deep parameter X;` | Deep payload (abstract entity with compositions) |
| `managed event e4 on e1 parameter X;` | Event derived by the framework from another event (details: requires verification in your release) |
| `event e5 for side effects;` | Event used to trigger UI side effects (`event e5 affects field ...`) |

Events are declared on the root or on child entities and raised for
instances of that entity.

### 4.2 Raising events

`RAISE ENTITY EVENT bdef~event FROM table.` The table has the derived type
`TABLE FOR EVENT bdef~event`; each line has the key (`%key`) and, if
declared, the payload in `%param` (SRC-RAP-015).

> **SAP official:** Business events are raised in the late save phase,
> after the point of no return (SRC-RAP-002). The EML cheat sheet
> recommends raising them in `save` or `save_modified`; `RAISE ENTITY
> EVENT` is not allowed in other phases (SRC-RAP-015).

In a **managed** BO you need a `save_modified` to raise events, so the BO
is declared `managed with additional save`. The option `with full data`
passes all fields of changed instances to `save_modified`, which is
convenient for payloads (SRC-RAP-015). The RAP110 workshop uses additional
save for exactly this purpose (SRC-RAP-019).

### 4.3 Local consumption

An event handler is a global class `FOR EVENTS OF bdef` with local classes
inheriting from `CL_ABAP_BEHAVIOR_EVENT_HANDLER`. Handler methods are
declared `FOR ENTITY EVENT param FOR bdef~event`; they are private, have
no response parameters and run asynchronously after the raising
transaction is committed (SRC-RAP-014, SRC-RAP-015).

Transactional rules:

- Handler methods start in the **modify** transactional phase. Before
  database changes you must switch to the save phase with
  `cl_abap_tx=>save( )` (SRC-RAP-013).
- `COMMIT WORK` and `COMMIT ENTITIES` are not allowed - RAP is the
  transaction owner (SRC-RAP-013).
- Errors do not reach the raising user; design for monitoring and retries.

> **SAP official:** SAP's consumption guide describes local consumption of
> events that are exposed through a **released (C1) BO interface**
> (SRC-RAP-003). This is how you consume SAP's own events from custom code.

> **Unverified:** Whether a handler in the same software component may
> consume the events of a BO directly, without a BO interface, as the
> example file does, has not been verified for every release. If the
> syntax check refuses it, expose the event through a BO interface.

### 4.4 Remote consumption and event bindings

An **event binding** maps a RAP event to an external event type identified
by namespace, business object, business object operation and version
(SRC-RAP-002). The binding is what an outbound channel publishes.

Remote routes:

| Route | Setup (high level) |
| --- | --- |
| SAP Event Mesh | Communication arrangement for the Enterprise Event Enablement scenario, channel, outbound binding of the event type; consumers subscribe to queues/topics (SRC-RAP-003) |
| Advanced Event Mesh (S/4HANA 2023+) | "Advanced" channel type in Enterprise Event Enablement with an SM59 destination and certificate-based authentication; outbound bindings per event type (SRC-RAP-025) |
| Inbound events into ABAP | **Event consumption model** generated from an event specification; handler class processes received events (SRC-RAP-003) |

> **SAP official:** Local events can be C1-released when exposed in a
> released BO interface; remote event bindings can be C2-released for use
> by other systems (SRC-RAP-002).

> **Expert judgment:** SAP's events follow the CloudEvents format on the
> wire. Treat the event as a notification with keys and a small payload,
> not as a full data replication; consumers should read details through an
> API if they need more.

### 4.5 When to use events

| Use events for | Do not use events for |
| --- | --- |
| Follow-up processing that may be asynchronous (create SAP document, notify, update another system) | Logic that must succeed or fail together with the save (use the save sequence) |
| Decoupling teams and software components | Validation or derivation logic |
| Side-by-side extensions on BTP reacting to S/4HANA changes | Data replication of large volumes (use CDC / extraction instead) |

## 5. Internal working and architecture

### 5.1 From save to subscriber

```mermaid
sequenceDiagram
  participant U as User / EML
  participant RT as RAP runtime
  participant S as save_modified
  participant EH as Local event handler
  participant EB as Event binding / channel
  participant EM as Event Mesh / AEM
  participant C as Remote consumer
  U->>RT: approve + save
  RT->>S: late save
  S->>RT: RAISE ENTITY EVENT Approved
  RT->>RT: COMMIT WORK
  par local
    RT->>EH: on_approved (asynchronous, own LUW)
    EH->>EH: cl_abap_tx=>save( ), DB writes
  and remote
    RT->>EB: event type namespace/BO/operation/version
    EB->>EM: publish
    EM->>C: deliver
  end
```

### 5.2 Transactional decoupling

Because handlers run after the raising commit and in their own LUW, a
failure in a handler does not roll back the approval. This is intended:
the approval is a fact. Compensations (retry, alert, manual task) must be
designed explicitly.

## 6. Business use cases

- PRA approved: create the SAP purchase requisition, notify the requester.
- Retail article enrichment released: trigger listing, inform e-commerce
  systems.
- Supply-chain exception resolved: inform the external planning system
  (IBP or another tool) that an alert is closed.

## 7. Technical use cases

- Decouple a custom BO from SAP standard posting logic (call
  `I_PurchaseRequisitionTP` asynchronously instead of in the save sequence).
- Feed side-by-side BTP apps (CAP, Kyma) with change notifications.
- Trigger UI refresh through event side effects (`event ... for side
  effects`) - check release availability.

## 8. Step-by-step implementation

1. Create an abstract entity for the payload
   ([`zd_pra_parameters.asddls`](../30-Code-Examples/rap/zd_pra_parameters.asddls)).
2. Declare `event Approved parameter ZD_PRA_ApprovedEvt;` and `event
   Rejected;` in the BDEF and change the header to `managed with additional
   save with full data`
   ([`zr_pra_request.asbdef`](../30-Code-Examples/rap/zr_pra_request.asbdef)).
3. Implement `save_modified` and raise the events for status changes
   ([`zbp_r_pra_request.locals_imp.abap`](../30-Code-Examples/rap/zbp_r_pra_request.locals_imp.abap)).
4. Local consumption: create the event handler class
   ([`zcl_pra_event_handler.abap`](../30-Code-Examples/rap/zcl_pra_event_handler.abap)).
5. Remote consumption: create an event binding in ADT (namespace, BO name,
   operation, version, mapped to the RAP event), then configure the channel
   and outbound binding in the target system's Enterprise Event Enablement
   (on-premise) or communication management (cloud).
6. Test with the RAP event test double (module 10).

## 9. Code examples

### 9.1 Raising events in save_modified

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | BDEF with `managed with additional save with full data`, events `Approved` (payload `ZD_PRA_ApprovedEvt`) and `Rejected` |
| Required released APIs | `CL_ABAP_BEHAVIOR_SAVER` |
| Clean Core | Level A |
| Known limitations | Excerpt; full saver in the linked file. |
| Verification | Illustrative or pseudocode |

```abap
METHOD save_modified.
  DATA approved_events TYPE TABLE FOR EVENT zr_pra_request~Approved.

  LOOP AT update-request INTO DATA(changed)
       WHERE %control-OverallStatus = if_abap_behv=>mk-on
         AND OverallStatus = lhc_request=>status-approved.
    APPEND VALUE #( %key-RequestUUID = changed-RequestUUID
                    %param = VALUE #( RequestID    = changed-RequestID
                                      CompanyCode  = changed-CompanyCode
                                      TotalAmount  = changed-TotalAmount
                                      CurrencyCode = changed-CurrencyCode
                                      Approver     = changed-Approver ) )
      TO approved_events.
  ENDLOOP.

  IF approved_events IS NOT INITIAL.
    RAISE ENTITY EVENT zr_pra_request~Approved FROM approved_events.
  ENDIF.
ENDMETHOD.
```

### 9.2 Local event handler

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | `ZR_PRA_REQUEST` event `Approved`, table `ZPRA_LOG` |
| Required released APIs | `CL_ABAP_BEHAVIOR_EVENT_HANDLER`, `CL_ABAP_TX`, `CL_SYSTEM_UUID` |
| Clean Core | Level A |
| Known limitations | See the unverified note in section 4.3 about consuming without a BO interface. |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_pra_event_handler DEFINITION PUBLIC ABSTRACT FINAL
  FOR EVENTS OF zr_pra_request.
ENDCLASS.
CLASS zcl_pra_event_handler IMPLEMENTATION.
ENDCLASS.

" Local types include:
CLASS lhe_request DEFINITION INHERITING FROM cl_abap_behavior_event_handler.
  PRIVATE SECTION.
    METHODS on_approved FOR ENTITY EVENT approved_requests
      FOR zr_pra_request~Approved.
ENDCLASS.

CLASS lhe_request IMPLEMENTATION.
  METHOD on_approved.
    DATA log_entries TYPE STANDARD TABLE OF zpra_log WITH EMPTY KEY.
    GET TIME STAMP FIELD DATA(now).
    LOOP AT approved_requests INTO DATA(approved).
      TRY.
          APPEND VALUE #( log_uuid     = cl_system_uuid=>create_uuid_x16_static( )
                          request_uuid = approved-RequestUUID
                          request_id   = approved-%param-RequestID
                          event_name   = 'APPROVED'
                          created_at   = now ) TO log_entries.
        CATCH cx_uuid_error.
          CONTINUE.
      ENDTRY.
    ENDLOOP.

    cl_abap_tx=>save( ).                 " switch to save phase before DB changes
    INSERT zpra_log FROM TABLE @log_entries.
    " no COMMIT - RAP owns the LUW
  ENDMETHOD.
ENDCLASS.
```

Full file: [`zcl_pra_event_handler.abap`](../30-Code-Examples/rap/zcl_pra_event_handler.abap).

## 10. Explanation of the code

- **9.1** collects events per type and raises each type once with all
  instances; payload values are available because of `with full data`.
  Only status changes (`%control-OverallStatus`) to "approved" produce the
  event, so unrelated updates of approved requests do not re-raise it.
- **9.2** shows the handler shape: global class `FOR EVENTS OF`, local class
  from `CL_ABAP_BEHAVIOR_EVENT_HANDLER`, one method per event, phase switch
  before writing, no commit. If the handler should create SAP documents, it
  uses EML (for example on `I_PurchaseRequisitionTP`) before
  `cl_abap_tx=>save( )` according to the phase model - verify the exact
  rule for EML modifications in handlers in your release documentation.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  BO[PRA BO save_modified] -- RAISE ENTITY EVENT --> RT((RAP event runtime))
  RT --> LH[Local handler ZCL_PRA_EVENT_HANDLER]
  RT --> EB[Event binding namespace / BO / operation / version]
  EB --> CH{Channel}
  CH --> EM[SAP Event Mesh]
  CH --> AEM[Advanced Event Mesh]
  EM --> BTP[BTP app CAP / Kyma]
  AEM --> EXT[External systems]
```

## 12. Best practices

- Raise events only in `save` / `save_modified`, only for real state
  transitions.
- Keep payloads small and stable; version event bindings when payloads
  change.
- Make handlers idempotent - the same event may be processed again after a
  retry.
- Log handler failures to a monitorable place (application log, own table)
  and define who reacts.
- Use events for follow-ups, not for checks that must block the save.

## 13. Common mistakes

- Raising events in an action or determination - not allowed, and would
  publish changes that may be discarded.
- Forgetting `with additional save` in a managed BO - there is no
  `save_modified` to raise from.
- `COMMIT ENTITIES` in a local handler.
- Database writes in a handler without `cl_abap_tx=>save( )`.
- Large payloads with full item tables "for convenience".

## 14. Anti-patterns

- **Events as remote procedure calls** - expecting an answer from the
  consumer within the user's transaction.
- **Chains of local handlers** that implement a synchronous process in
  disguise; use a proper process tool when the process needs state and
  monitoring.
- **Replication by events** of high-volume master data; use CDC-based
  extraction or replication instead.

## 15. Performance considerations

- Raising is cheap; handlers run asynchronously and can be slower, but a
  backlog of handler work delays follow-ups - monitor it.
- One `RAISE ENTITY EVENT` with many instances is better than one per
  instance.
- Remote delivery adds network latency; consumers must not assume
  immediate delivery.

## 16. Security considerations

- Payloads leave the system with remote bindings: no personal or
  confidential data beyond what the consumer is entitled to; consider IDs
  only.
- Channel authentication (certificates for AEM, OAuth or certificates for
  Event Mesh) is set up by basis/integration teams; document it.
- Local handlers run with a technical context; check authorization
  assumptions explicitly.

## 17. Testing strategies

- Use `CL_RAP_EVENT_TEST_ENVIRONMENT` to verify that events are raised and
  to inspect payloads without publishing them (SRC-RAP-008); example in
  [`zbp_r_pra_request.testclasses.abap`](../30-Code-Examples/rap/zbp_r_pra_request.testclasses.abap).
- Unit-test handler logic separately from the event mechanism by moving it
  into a class with an interface.
- End-to-end: subscribe a test queue in Event Mesh and verify delivery.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Event never raised | `save_modified` not called (no additional save) or filter on `%control` wrong |
| Local handler not called | Handler class not active; event not consumable without BO interface in your release |
| Runtime error in handler | DB write without `cl_abap_tx=>save( )`, or a commit statement |
| Remote consumer receives nothing | Event binding missing or not in the channel's outbound bindings; channel connectivity |

## 19. Alternatives and trade-offs

| Need | Event | Alternative |
| --- | --- | --- |
| Asynchronous follow-up in same system | Local handler | bgPF (background processing framework) started from `save_modified` |
| Inform other systems | Event binding + mesh | OData API polling, CDC-based extraction |
| Must succeed with the save | No | Call in `save_modified` (late save) |

## 20. Real-world enterprise scenarios

- **PRA**: `Approved` triggers requisition creation; `Rejected` triggers a
  notification; both published to Event Mesh for a BTP dashboard.
- **Article enrichment**: `Released` event triggers listing and is
  consumed by an e-commerce integration flow.
- **Exception cockpit**: `Resolved` event informs the planning system; the
  cockpit itself consumes SAP standard events (for example delivery changes)
  through released event interfaces to create alerts.

## 21. Hands-on exercises

1. Add the events to a copy of the PRA BO and raise them.
2. Implement the local handler and verify the log entries.
3. Write the event test with `CL_RAP_EVENT_TEST_ENVIRONMENT`.
4. Create an event binding for `Approved` and inspect it in ADT.

## 22. Exercises with reference solutions

**Exercise 1.** Why are events raised in the late save and not when the
action runs?

*Solution.* Only after the point of no return is it certain that the change
will be saved; raising earlier could publish changes that are later
rejected or discarded (SRC-RAP-002).

**Exercise 2.** A handler must insert into a custom table. What is
required?

*Solution.* Call `cl_abap_tx=>save( )` before the insert, do not commit
(SRC-RAP-013).

**Exercise 3.** What makes an SAP event consumable by your custom handler?

*Solution.* It must be exposed in a C1-released BO interface (SRC-RAP-003).

## 23. Interview questions and answers

1. **Where may `RAISE ENTITY EVENT` be used?**
   Only in the late save, recommended in `save` / `save_modified`.
2. **What is an event binding?**
   A mapping of a RAP event to an external event type (namespace, BO,
   operation, version) used for remote publishing.
3. **How is a local event handler declared?**
   Global class `FOR EVENTS OF bdef`, local class inheriting from
   `CL_ABAP_BEHAVIOR_EVENT_HANDLER`, methods `FOR ENTITY EVENT ... FOR
   bdef~event`.
4. **Do local handlers run synchronously?**
   No, asynchronously after the raising transaction, in their own LUW.
5. **Why `cl_abap_tx=>save( )` in handlers?**
   Handlers start in the modify phase; database changes need the save phase.
6. **How do events reach Advanced Event Mesh from S/4HANA 2023?**
   Through an Enterprise Event Enablement channel of type advanced with a
   destination and certificate authentication, plus outbound bindings.
7. **What release contracts apply to events?**
   C1 for local consumption through released BO interfaces, C2 for remote
   event bindings.
8. **Why must a managed BO use additional save to raise events?**
   Events are raised in `save_modified`, which a plain managed BO does not
   have.
9. **What should an event payload contain?**
   Keys and a small, stable set of fields; consumers read details through
   APIs.

## 24. Mastery checklist

- [ ] I can declare, raise and locally consume a RAP event.
- [ ] I know the transactional rules for handlers.
- [ ] I can explain event bindings and the routes to Event Mesh and AEM.
- [ ] I can test events with the event test double.

## 25. Related topics

- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md)
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md)
- [SAP-RAP-EML-001](05-eml.md)
- [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md)
- [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md)
- [SAP-RAP-TESTING-001](10-rap-testing.md)

## 26. Official documentation and references

- SRC-RAP-002 - SAP Help, Business Events.
- SRC-RAP-003 - SAP Help, Business Event Consumption.
- SRC-RAP-013 - ABAP Keyword Documentation, CL_ABAP_TX (search snippet only).
- SRC-RAP-014 - ABAP Keyword Documentation, METHODS FOR ENTITY EVENT (search snippet only).
- SRC-RAP-015, SRC-RAP-016 - ABAP cheat sheets (EML, BDL).
- SRC-RAP-019 - RAP110 workshop.
- SRC-RAP-025 - SAP Community (SAP-authored), S/4HANA integration with Advanced Event Mesh.
- SRC-RAP-008 - SAP Help, Test (event test double).

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | Medium-high for raising and local consumption rules; medium for remote setup steps (summarised, not walked through in a system) |
| Verified against | SRC-RAP-002, SRC-RAP-003, SRC-RAP-015, SRC-RAP-016; SRC-RAP-013 and SRC-RAP-014 only as search snippets |
| Not verified | Managed events and event side effects availability; consuming own BO events without BO interface; exact on-premise configuration screens for channels; CloudEvents details. No code was executed. |
