---
id: SAP-INT-IDOC-RFC-001
title: "IDoc, ALE, RFC (sRFC, tRFC, qRFC, bgRFC), BAPIs and bgPF in a clean core world"
domain: INT
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-INT-OVERVIEW-001
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-INT-OVERVIEW-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-INT-EVENTS-001
  - SAP-INT-PATTERNS-001
  - SAP-INT-SUITE-001
  - SAP-CC-LEVELS-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-RAP-UNMANAGED-001
  - SAP-DATA-REPLICATION-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Classic techniques on all NetWeaver-based releases; bgRFC from NetWeaver 7.0 EhP1 (verify); bgPF on-premise from S/4HANA 2023 (SRC-INT-008)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: stable
estimated_hours: 8
tags: [idoc, ale, change-pointers, rfc, trfc, qrfc, bgrfc, bgpf, bapi, function-module, partner-profile, distribution-model, clean-core, legacy-integration]
aliases: [IDoc, ALE, BAPI, tRFC, qRFC, bgRFC, bgPF, WE20, BD64, BD87, SM58, SMQ1, SMQ2, SBGRFCMON, change pointers BD21]
sources: [SRC-CC-001, SRC-CC-002, SRC-INT-004, SRC-INT-007, SRC-INT-008, SRC-INT-009, SRC-INT-014]
---

# IDoc, RFC and BAPIs in a clean core world

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours |
| Market relevance | Very high - almost every brownfield landscape runs IDocs and RFCs |
| Future relevance | Medium - stable, but new interfaces should prefer APIs and events |
| Clean Core relevance | IDocs and classic BAPIs: Level B; custom RFC reading SAP tables: Level C; writing SAP tables: Level D (SRC-CC-001, SRC-CC-002) |
| Products and releases | ECC, S/4HANA on-premise and Private Edition; limited in public cloud; RFC consumption from ABAP Cloud |
| Deployment models | Mainly on-premise and Private Edition |

## 1. Executive summary

IDocs and RFCs are the workhorses of SAP integration since R/3. They will not disappear with S/4HANA, and the
Clean Core level model (August 2025) classifies them explicitly:

| Technique | Clean Core level | Comment |
| --- | --- | --- |
| Standard IDoc, including IDoc extensions | **Level B** | Classic API; SAP confirmed IDocs incl. extensions as Level B (SRC-CC-001) |
| Classic BAPI (nominated as classic API) | **Level B** | Stable, documented; not released for ABAP Cloud (SRC-CC-002) |
| Released RFC-enabled API (C2/remote API release) | **Level A** | Rare, check the release state |
| Custom RFC function module reading SAP tables | **Level C** | Depends on internal objects |
| Custom RFC function module writing SAP tables directly | **Level D** | Bypasses business logic |
| Custom RFC wrapping a released API or BAPI | **Level B** (or A if all used objects are released and the module is ABAP Cloud) | Wrapper pattern (SAP-CC-WRAPPER-001) |
| ODP-RFC used by third-party extraction tools | **Not permitted** for customer and partner use according to SAP's API Policy communication (SRC-INT-010) | See SAP-DATA-REPLICATION-001 |

The practical rules:

1. **Keep** working IDoc and BAPI interfaces; they are Level B and supported.
2. **Do not create new** custom RFCs that read or write SAP tables; build RAP-based APIs or use released APIs.
3. **Replace** tRFC and qRFC in custom code with **bgRFC**, and in ABAP Cloud with the **Background Processing
   Framework (bgPF)** (SRC-INT-008).
4. From ABAP Cloud, **consume** remote RFCs through communication arrangements (SAP-INT-API-CONSUMPTION-001).
5. Monitor in the classic transactions and in SAP Cloud ALM (SRC-INT-014).

## 2. Learning objectives

1. Explain sRFC, aRFC, tRFC, qRFC and bgRFC and their guarantees.
2. Configure and troubleshoot an ALE/IDoc scenario including change pointers.
3. Classify existing interfaces by Clean Core level and decide keep, wrap or replace.
4. Use bgPF for asynchronous processing in ABAP Cloud.
5. Explain what is and is not possible with IDoc and RFC in S/4HANA Cloud Public Edition and the ABAP environment.

## 3. Prerequisites

- [Clean Core levels](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001).
- [Integration landscape](01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001).

## 4. Conceptual explanation

### 4.1 RFC variants

| Variant | Behaviour | Guarantee | Monitor |
| --- | --- | --- | --- |
| **sRFC** (synchronous) | Caller waits | None beyond the call | ST22, SM21, gateway logs |
| **aRFC** (asynchronous) | Caller continues; optional callback | None | - |
| **tRFC** (transactional) | Calls recorded at `COMMIT WORK`, executed once | Exactly once, no order | SM58 |
| **qRFC** (queued) | tRFC with queue names | Exactly once in order per queue | SMQ1 (outbound), SMQ2 (inbound) |
| **bgRFC** (background) | Successor of tRFC/qRFC with units and queues, better scalability | Exactly once, optionally in order | SBGRFCMON, configuration SBGRFCCONF |

> **Recommended practice:** New asynchronous ABAP code should use **bgRFC** (classic ABAP) or **bgPF**
> (ABAP Cloud), not tRFC or qRFC.

### 4.2 BAPIs

BAPIs are RFC-enabled function modules defined as methods of business objects in the Business Object
Repository (BAPI explorer, transaction BAPI). Key rules:

- BAPIs do not commit; the caller calls `BAPI_TRANSACTION_COMMIT` (or rollback) in the **same session**.
- Errors come back in a `RETURN` table of type BAPIRET2; always evaluate it.
- Many BAPIs exist only for compatibility in S/4HANA; check the simplification list and the Cloudification
  Repository for successors.

### 4.3 IDoc and ALE

| Element | Transaction | Purpose |
| --- | --- | --- |
| IDoc type, extension, message type | WE30, WE31, WE81, WE82 | Structure and semantics |
| Logical systems | BD54, SCC4 | System identities |
| Distribution model | BD64 | Which message types flow between which logical systems, with filters |
| Port | WE21 | Technical channel (tRFC port, file, XML HTTP) |
| Partner profile | WE20 | Inbound and outbound parameters per partner and message type, process codes |
| Change pointers | BD50 (activate per message type), BD52 (fields), BD61 (global activation), BD21 (create IDocs from change pointers) | Delta distribution of master data |
| Monitoring | WE02/WE05 (display), BD87 (reprocess), WE19 (test tool) | Operations |

Status values distinguish outbound (for example 03 passed to port) and inbound (for example 53 posted,
51 error). Reprocessing with BD87 after fixing data is the standard recovery.

### 4.4 Deployment differences

| Capability | ECC / S/4HANA on-premise / Private Edition | S/4HANA Cloud Public Edition | BTP ABAP environment |
| --- | --- | --- | --- |
| Custom IDoc types and extensions | Yes (Level B for extensions of SAP IDocs) | Not available for customers (verify) | No |
| Standard IDocs | Yes | Used inside some SAP-delivered communication scenarios (verify per scenario) | No |
| Provide custom RFC function modules | Yes (classic) | No classic; check ABAP Cloud options | Inbound RFC services in communication scenarios (requires verification) |
| Consume remote RFC | Yes | Through communication arrangements | Through communication arrangements and Cloud Connector (SRC-INT-007) |
| bgRFC / bgPF | Yes; bgPF from 2023 (SRC-INT-008) | bgPF preconfigured | bgPF preconfigured |

## 5. Internal working and architecture

```mermaid
sequenceDiagram
  participant APP as Application (e.g. article change)
  participant CP as Change pointers (BDCP2)
  participant JOB as BD21 job
  participant ALE as ALE layer
  participant TRFC as tRFC / bgRFC
  participant MW as Integration Suite / receiver
  APP->>CP: write change pointer
  JOB->>CP: read unprocessed pointers per message type
  JOB->>ALE: build master IDoc, apply filters (BD64)
  ALE->>ALE: communication IDocs per receiver (WE20)
  ALE->>TRFC: send via port (WE21) at COMMIT
  TRFC->>MW: deliver
  MW-->>TRFC: confirm
  Note over TRFC: Failures visible in SM58 / SBGRFCMON, IDoc status in WE02
```

bgRFC stores units in database tables and executes them through schedulers; inbound bgRFC destinations are
configured in SBGRFCCONF. bgPF builds on bgRFC and needs an inbound destination named `BGPF` on-premise
(SRC-INT-008).

## 6. Business use cases

- **Retail:** article master (ARTMAS), prices (COND_A), assortment lists and POS inbound (WPUBON) IDocs.
- **Purchasing:** ORDERS / ORDRSP / INVOIC with EDI partners through Integration Suite.
- **Supply chain:** DESADV and SHPCON with warehouse and logistics providers.
- **Finance:** payment and bank statement exchange; intercompany via ALE.

## 7. Technical use cases

- Master data distribution between ERP clients and systems (ALE).
- Coexistence phases: ECC and S/4HANA exchanging documents during a phased migration.
- RFC calls from BTP ABAP environment to ECC BAPIs during transition.
- Asynchronous decoupling of follow-up processing (bgRFC/bgPF).

## 8. Step-by-step implementation

**Decision for an existing interface:**

1. Identify the technology and objects (IDoc type, BAPI, custom function module, tables touched).
2. Classify the Clean Core level (section 1 table).
3. Check for a released successor (Business Accelerator Hub, Cloudification Repository).
4. Decide: **keep** (Level B, working), **wrap** (custom RFC over internal tables -> RAP-based API or wrapper
   over BAPI), or **replace** (event or released API).
5. Record the decision in the interface register (SAP-INT-OVERVIEW-001 section 9.1).

**Moving custom async code from tRFC/qRFC to bgPF (ABAP Cloud):**

1. Move the asynchronous logic into an operation class implementing `IF_BGMC_OP_SINGLE` (controlled, for RAP)
   or `IF_BGMC_OP_SINGLE_TX_UNCONTR` (SRC-INT-008).
2. Create a process with `CL_BGMC_PROCESS_FACTORY`, set the operation, `SAVE_FOR_EXECUTION`.
3. Trigger with the commit of the surrounding LUW.
4. On-premise: ensure destination `BGPF` exists in SBGRFCCONF.

## 9. Code examples

### 9.1 Classic BAPI call with commit and error evaluation (classic ABAP)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise / Private Edition; SAP ECC |
| Target release | Any NetWeaver-based release |
| ABAP language version | Standard ABAP |
| Deployment model | ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom class `ZCL_PO_CHANGE_SERVICE` |
| Required released APIs | Classic BAPIs `BAPI_PO_CHANGE` and `BAPI_TRANSACTION_COMMIT` (classic APIs, not released for ABAP Cloud; verify the parameter list in your system) |
| Clean Core | Level B |
| Known limitations | Parameter names follow the well-known BAPI interface but must be checked in SE37/BAPI explorer; only the delivery date change is shown |
| Verification | Requires target-system verification |

```abap
METHOD change_delivery_date.
  DATA lt_item    TYPE STANDARD TABLE OF bapimepoitem.
  DATA lt_itemx   TYPE STANDARD TABLE OF bapimepoitemx.
  DATA lt_sched   TYPE STANDARD TABLE OF bapimeposchedule.
  DATA lt_schedx  TYPE STANDARD TABLE OF bapimeposchedulx.
  DATA lt_return  TYPE STANDARD TABLE OF bapiret2.

  lt_sched  = VALUE #( ( po_item = iv_item sched_line = '0001' delivery_date = iv_new_date ) ).
  lt_schedx = VALUE #( ( po_item = iv_item sched_line = '0001' po_itemx = 'X' sched_linex = 'X' delivery_date = 'X' ) ).

  CALL FUNCTION 'BAPI_PO_CHANGE'
    EXPORTING
      purchaseorder = iv_purchase_order
    TABLES
      return        = lt_return
      poitem        = lt_item
      poitemx       = lt_itemx
      poschedule    = lt_sched
      poschedulex   = lt_schedx.

  IF line_exists( lt_return[ type = 'E' ] ) OR line_exists( lt_return[ type = 'A' ] ).
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    RAISE EXCEPTION NEW zcx_po_change( messages = lt_return ).
  ENDIF.

  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
    EXPORTING
      wait = abap_true.
ENDMETHOD.
```

### 9.2 Interface classification sheet (documentation artefact)

| Attribute | Value |
| --- | --- |
| SAP product | Any |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | All |
| Required objects | None - example register entries |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Example data, not from a real landscape |
| Verification | Illustrative or pseudocode |

```text
INT-0101  ARTMAS outbound to PIM via Integration Suite     IDoc std            Level B  KEEP, later event + API
INT-0102  Z_RFC_GET_STOCK reads MARD/MCHB for web shop     custom RFC read     Level C  REPLACE with released stock API or RAP API
INT-0103  Z_RFC_SET_PRICE updates KONP directly            custom RFC write    Level D  REPLACE urgently (bypasses pricing logic)
INT-0104  BAPI_PO_CREATE1 from supplier portal             classic BAPI        Level B  KEEP, evaluate released PO API
INT-0105  qRFC queue Z_DELIVERY_* to WMS                   custom qRFC         Level C  MIGRATE to bgRFC or event
```

## 10. Explanation of the code

- **9.1** shows the two rules BAPI callers most often break: evaluate `RETURN` and commit explicitly in the same
  session. The `...X` structures flag which fields change. For ABAP Cloud, wrap such a BAPI in a released
  custom API (wrapper pattern) or use a released successor API.
- **9.2** is the starting point for a clean core integration roadmap: one line per interface, level, decision.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Existing interface] --> B{Technology}
  B -- Standard IDoc / extension --> C[Level B: keep; plan event/API only if business case]
  B -- Classic BAPI --> D[Level B: keep; check released successor]
  B -- Custom RFC --> E{Reads or writes SAP tables?}
  E -- reads --> F[Level C: replace with released API or RAP-based API]
  E -- writes --> G[Level D: replace with BAPI/released API urgently]
  E -- only released APIs/BAPIs --> H[Level A/B wrapper: keep, document]
  B -- tRFC / qRFC custom --> I[Migrate to bgRFC / bgPF]
```

## 12. Best practices

1. Keep partner profiles, ports and distribution models under documented ownership.
2. Activate change pointers only for message types you distribute; schedule BD21 and clean up old pointers
   (transaction BD22).
3. Use **serialization** (qRFC/bgRFC queues or IDoc serialization groups) only where order matters.
4. Return meaningful BAPI messages from custom wrappers.
5. Prefer IDoc **extensions** over custom IDoc types for SAP-delivered messages (Level B).

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| BAPI without commit | Nothing saved, no error | Call `BAPI_TRANSACTION_COMMIT` |
| Commit in a different RFC session | Changes lost | Same destination/session for BAPI and commit |
| Ignoring SM58 entries | Silent data loss | Monitor and alert |
| Reprocessing IDocs blindly | Duplicates | Check status and target data first |
| Custom RFC with `SELECT *` on large tables | Timeouts, memory errors | Filter, page, or use extraction tools |

## 14. Anti-patterns

- **"Generic RFC" that runs dynamic SQL** on any table (security and Level D risk).
- **RFC_READ_TABLE for integrations** - reads internal tables directly; avoid and use released APIs.
- **IDoc as an event bus** for dozens of receivers with complex filters; consider events.

## 15. Performance considerations

- Package size for IDoc creation (BD21) and inbound processing (immediate versus background, packet size in
  WE20).
- Parallel processing for inbound IDocs (RBDAPP01 options) where order is not required.
- bgRFC scheduler configuration for throughput.

## 16. Security considerations

- RFC users should be of type system or communication, with minimal S_RFC authorizations.
- Trusted RFC only between systems with equal security level.
- Gateway security (`reginfo`, `secinfo`) and Unified Connectivity (UCON) to restrict callable RFC modules.
- Encrypt RFC traffic with SNC.

## 17. Testing strategies

- WE19 to test inbound IDoc processing with modified data.
- Unit tests for custom IDoc processing function modules via a wrapper class.
- End-to-end tests with the middleware and the receiver in the test landscape.

## 18. Debugging and troubleshooting

| Symptom | Transaction |
| --- | --- |
| IDoc in status 51 | WE02 for messages, fix data, BD87 reprocess |
| tRFC calls hanging | SM58; check destination (SM59) and receiver |
| qRFC queue blocked | SMQ1/SMQ2; fix first entry; unlock |
| bgRFC unit failed | SBGRFCMON |
| No IDocs created from change pointers | BD50/BD61 activation, BD52 fields, BD64 model, BD21 job |
| Cross-system view | SAP Cloud ALM integration monitoring for IDocs (S/4HANA 2021+, SRC-INT-014) |

## 19. Alternatives and trade-offs

| Need | Classic | Modern alternative |
| --- | --- | --- |
| Master data distribution | ALE with change pointers | Business events + released APIs, or MDG / Master Data Integration (verify scope) |
| Remote read | Custom RFC | Released OData API or RAP-based custom API |
| Async processing | tRFC/qRFC | bgRFC / bgPF |
| B2B document exchange | IDoc via middleware | Still IDoc or released APIs via Integration Suite and TPM |

## 20. Real-world enterprise scenarios

**Retail brownfield conversion.** During an S/4HANA conversion a retailer kept 120 standard IDoc interfaces
(Level B), replaced 35 custom RFCs reading MARD and pricing tables with released APIs or RAP-based custom APIs,
and moved custom qRFC processing to bgRFC. The register showed management the shrinking Level C/D share over
time.

**Coexistence with ECC.** A group runs ECC in some countries and S/4HANA in others. Intercompany documents flow
as IDocs via Integration Suite; new BTP extensions call ECC BAPIs through RFC with Cloud Connector until those
countries migrate.

## 21. Hands-on exercises

1. In a sandbox, set up a simple ALE scenario for a master data message type between two clients.
2. Change a material and generate the IDoc from change pointers with BD21; break the receiver and recover via
   BD87.
3. Rewrite a small tRFC-based custom process as a bgPF operation (see SAP-INT-API-CONSUMPTION-001 section 9.6).

## 22. Exercises with reference solutions

**Exercise A.** Classify `Z_GET_OPEN_ORDERS` that selects from VBAK/VBAP and is called by a web shop.
*Solution:* Custom RFC reading SAP tables: Level C. Replace with the released sales order API or a RAP-based
custom API on released CDS views.

**Exercise B.** Your BAPI call returns no error but nothing changes. Why?
*Solution:* Missing `BAPI_TRANSACTION_COMMIT`, or commit called in another session; also check `X` flag
structures.

## 23. Interview questions and answers

1. **tRFC vs qRFC vs bgRFC?** tRFC exactly once without order; qRFC exactly once in order per queue; bgRFC is
   the scalable successor supporting both.
2. **What is bgPF?** ABAP Cloud background processing framework built on bgRFC; operations implement released
   interfaces; executes after commit (SRC-INT-008).
3. **Clean Core level of IDocs?** Level B including extensions (SRC-CC-001).
4. **Custom RFC reading SAP tables?** Level C; writing: Level D.
5. **How do change pointers work?** Applications write change pointers for activated message types and fields;
   BD21 creates IDocs from them.
6. **How do you reprocess a failed inbound IDoc?** Analyse in WE02, fix data or configuration, reprocess in BD87.
7. **Why must BAPI commit happen in the same session?** The BAPI's changes are in the LUW of that session.
8. **Can S/4HANA Cloud Public Edition use custom IDocs?** No custom IDoc development; integration uses released
   APIs and SAP communication scenarios (verify individual IDoc-based scenarios).
9. **How do you call an on-premise BAPI from the ABAP environment?** RFC via Cloud Connector and communication
   arrangement (SAP-INT-API-CONSUMPTION-001).
10. **What is ODP-RFC and why is it in the news?** The RFC interface of the Operational Data Provisioning
    framework; SAP's 2026 API Policy communication names it as not permitted for customer and partner tools
    (SRC-INT-010).

## 24. Mastery checklist

- [ ] I can explain all RFC variants and their monitors.
- [ ] I can configure and troubleshoot an ALE scenario.
- [ ] I can classify interfaces by Clean Core level.
- [ ] I can migrate tRFC/qRFC logic to bgRFC/bgPF.

## 25. Related topics

- [ABAP Cloud API consumption](03-abap-cloud-api-consumption.md) (SAP-INT-API-CONSUMPTION-001)
- [Event-driven architecture](04-event-driven-architecture.md) (SAP-INT-EVENTS-001)
- [Clean Core decision trees](../03-Clean-Core/03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [Wrapper pattern](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)

## 26. Official documentation and references

- Clean Core levels (SRC-CC-001, SRC-CC-002); bgPF (SRC-INT-008); RFC from ABAP Cloud (SRC-INT-004,
  SRC-INT-007); Cloud ALM monitoring (SRC-INT-014); API Policy (SRC-INT-009, SRC-INT-010).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for classic mechanics (stable for many years); medium for cloud availability rows.
- Not verified: inbound RFC services in the ABAP environment; IDoc use in individual public cloud scenarios;
  bgRFC minimum release; parameter list of `BAPI_PO_CHANGE` in current S/4HANA releases.
