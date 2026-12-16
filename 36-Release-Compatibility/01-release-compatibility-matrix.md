---
id: SAP-REL-MATRIX-001
title: 'Release compatibility matrix: ABAP Cloud, RAP, CDS, clean core governance,
  tools and AI features across S/4HANA 2023, 2025, Public Edition, ABAP environment
  and ECC'
domain: REL
type: matrix
difficulty: intermediate
priority: P0
prerequisites:
- SAP-ARCH-RELEASES-001
related_topics:
- SAP-ARCH-DEPLOYMENT-001
- SAP-ARCH-RELEASES-001
- SAP-ARCH-EXTENSIONS-001
- SAP-RADAR-OVERVIEW-001
- SAP-RADAR-METHOD-001
deployment_models:
- ECC
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
- BTP_ABAP_ENVIRONMENT
minimum_release: Compares SAP ECC 6.0 EhP8, S/4HANA 2023, S/4HANA 2025, Public Edition
  (2608 current) and ABAP environment (2611 current)
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: volatile
estimated_hours: 2
tags:
- release-compatibility
- matrix
- abap-cloud
- rap
- cds
- clean-core
- atc
- adt
- joule
- abap-ai
- feature-availability
aliases:
- feature matrix
- availability matrix
- release matrix
- which release has
sources:
- SRC-REL-001
- SRC-REL-002
- SRC-REL-003
- SRC-REL-004
- SRC-REL-005
- SRC-REL-006
- SRC-REL-007
- SRC-REL-008
- SRC-REL-009
- SRC-REL-010
- SRC-CC-001
- SRC-CC-002
- SRC-CC-003
- SRC-AI-001
- SRC-AI-002
- SRC-ARCH-002
- SRC-ARCH-006
- SRC-ARCH-010
---

# Release compatibility matrix

| Attribute | Value |
| --- | --- |
| Purpose | Answer "can I use feature X in system Y?" before design, estimation or a code review |
| Rows | 54 features in 13 categories |
| Columns | The five columns of `metadata/release-compatibility.json` |
| Machine-readable copy | [`metadata/release-compatibility.json`](../metadata/release-compatibility.json) (same IDs, same values) |
| Baseline reviewed | 2026-12-15 |
| Cell evidence review | 2026-12-16 (all 38 previously unverified cells) |
| Review frequency | Quarterly, and after every Public Edition and ABAP environment release |

> **Unverified:** This matrix was compiled from SAP release posts, the SAP ABAP roadmap and SAP help pages read on 2026-12-15. No SAP system was available, so no cell was confirmed by trying the feature in a system. Use the [Phase 4 cell evidence](03-release-and-api-evidence-review.md) for the 38 cells reviewed on 2026-12-16; row labels do not imply runtime proof. Before you commit a design to a feature, check it in your own system and your exact feature package stack (FPS) or support package.

## 1. How to read the matrix

### 1.1 Columns

| Column key | Meaning in this matrix |
| --- | --- |
| `s4_2023_op` | SAP S/4HANA 2023 on-premise or Private Edition (ABAP Platform 2023, SAP_BASIS 758), any FPS unless the note says otherwise |
| `s4_2025_op` | SAP S/4HANA 2025 on-premise or Private Edition (ABAP Platform 2025, SAP_BASIS 816), any FPS unless the note says otherwise |
| `s4_public` | SAP S/4HANA Cloud Public Edition, current release (2608 on the review date; 2702 is the next planned) |
| `btp_abap` | SAP BTP ABAP environment, renamed in 2026 to SAP Business AI Platform, ABAP environment (2611 on the review date) |
| `ecc` | SAP ECC 6.0 EhP8 on SAP NetWeaver 7.50 |

The column labels in the JSON file are unchanged except that the ABAP environment label now mentions the 2026 renaming (sources: SRC-ARCH-010, SRC-REL-006). The column keys are unchanged so that existing scripts keep working.

### 1.2 Availability values

| Value in this page | JSON value | Meaning |
| --- | --- | --- |
| Yes | `available` | Delivered and generally available in that column, per the cited source |
| Partial | `partial` | Available with a restriction: a later FPS, an SAP Note, a contract condition, a subset of the scope, or a readiness-only variant. The note says which |
| No | `not_available` | Not delivered. **Planned features are "No" until they ship**, with the planned release in the note |
| n/a | `not_applicable` | The question does not make sense for that column (for example on-stack extensibility in the ABAP environment, which has no S/4HANA core) |
| Unverified | `unverified` | I could not confirm the cell from a source. It may well be available. Do not read "Unverified" as "No" |

### 1.3 Verification labels per row

| Label | Meaning |
| --- | --- |
| documentation verified | The row's key cells were read in an SAP primary source (SAP help, SAP release post, SAP roadmap, SAP guide) on the review date |
| partially verified | Some cells come from a primary source; others are inferred from general platform rules (for example "RAP is not on ECC because ECC runs NetWeaver 7.50") or from secondary sources |
| requires verification | The row rests on general knowledge or community sources and has not been checked against an SAP document for every column |

> **Recommended practice:** When a cell matters for a decision, open the source in the row, then confirm in your own system. For on-premise and Private Edition, "available in 2025" usually means "available from 2025 FPS00" unless the note names a later FPS.

## 2. The matrix

> **Release note:** Baseline 2026-12-15, with a focused cell update on 2026-12-16. Public Edition and the ABAP environment move every quarter or half year, so the two cloud columns age fastest.

| ID | Category | Feature | 2023 OP/PCE | 2025 OP/PCE | Public Edition | ABAP environment | ECC EhP8 | Verification | Sources | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| REL-ABAP-CLOUD-LANG-VERSION | Development model | ABAP language version 'ABAP for Cloud Development' (ABAP Cloud) | Yes | Yes | Yes | Yes | No | documentation verified | SRC-REL-002, SRC-REL-004, SRC-CC-001 | On-premise / Private Edition from S/4HANA 2022. ECC 6.0 (NetWeaver 7.50) has Standard ABAP only. |
| REL-DEV-EXTENSIBILITY-ONSTACK | Extensibility | On-stack developer extensibility with released APIs and extension points | Yes | Yes | Yes | n/a | No | documentation verified | SRC-REL-002, SRC-CC-001 | The ABAP environment has no S/4HANA core to extend on-stack; it is the side-by-side runtime. |
| REL-KEY-USER-EXTENSIBILITY | Extensibility | Key-user (in-app) extensibility: custom fields, custom logic, custom business objects | Yes | Yes | Yes | n/a | No | partially verified | SRC-REL-001, SRC-REL-002 | Scope of individual key-user apps differs by edition and release. |
| REL-KEY-USER-BEHAVIOR-EXT | Extensibility | Key-user behavior extensions for SAP-provided RAP BOs and generated Fiori app for custom BOs | No | Yes | Yes | n/a | No | partially verified | SRC-REL-001, SRC-REL-P4-007, SRC-REL-P4-008, SRC-REL-P4-009 | Public 2602 documents both behaviors for eligible business objects. See per-cell scope. |
| REL-SIDE-BY-SIDE-RELEASED-APIS | Extensibility | Side-by-side extension consuming released remote APIs (OData, SOAP) of the system | Yes | Yes | Yes | Yes | Partial | partially verified | SRC-CC-001, SRC-REL-002 | ECC offers remote BAPIs/RFC and Gateway OData but no 'released API' contract or clean core levels. |
| REL-CLASSIC-ABAP-CUSTOM-CODE | Extensibility | Classic custom development in Standard ABAP (reports, function modules, SE80/SE38) | Yes | Yes | No | No | Yes | documentation verified | SRC-CC-001, SRC-ARCH-006 | Graded as Levels B-D in S/4HANA on-premise and Private Edition. |
| REL-MODIFICATIONS | Extensibility | Modifications of SAP objects and implicit enhancements (Level D) | Yes | Yes | No | No | Yes | documentation verified | SRC-CC-001 | Technically possible on-premise and Private Edition; not clean core. |
| REL-CUSTOM-WRAPPER-C1 | Extensibility | Custom wrappers in Standard ABAP released (C1) for own ABAP Cloud code | Yes | Yes | No | No | No | partially verified | SRC-CC-001 | Former tier 2 pattern; still recommended in dedicated packages. |
| REL-CLEAN-CORE-ATC-CHECKS | Governance | ATC 'Clean Core' check category (Usage of APIs, Allowed Enhancement Technologies) | Partial | Yes | n/a | Yes | No | documentation verified | SRC-CC-002 | S/4HANA 2023 via SAP Note 3565942 (referenced in SRC-CC-002). Public Edition enforces ABAP Cloud by compiler, so the classic-code checks do not apply. |
| REL-ATC-VARIANT-CLEAN-CORE-DEV | Governance | Predefined ATC check variant ABAP_CLEAN_CORE_DEVELOPMENT | No | Partial | n/a | Yes | No | documentation verified | SRC-CC-002 | Available in the ABAP environment and in S/4HANA 2025 FPS01 and higher (partial: not in 2025 FPS00). 2023: build own variant from ABAP_CLOUD_DEVELOPMENT_DEFAULT plus clean core checks. |
| REL-REMOTE-ATC-FROM-BTP | Governance | Checked system for central ATC on SAP Business AI Platform (formerly BTP) ABAP environment | Yes | Yes | n/a | Yes | Partial | partially verified | SRC-CC-002 | ECC and S/4HANA below 2023 via ABAP_CLEAN_CORE_READINESS variant (readiness, not development governance). BTP column: it is the central check system. |
| REL-CLOUDIFICATION-REPO | Governance | Cloudification Repository classifications (released and classic APIs) used by ATC | Yes | Yes | Yes | Yes | n/a | partially verified | SRC-CC-003, SRC-REL-002 | Data is release independent on GitHub; consumption depends on ATC check availability. |
| REL-CHANGELOG-SAP-OBJECTS | Governance | Changelog for SAP objects approach for Level C upgrade checks | Partial | Unverified | n/a | No | n/a | partially verified | SRC-CC-001, SRC-CC-006, SRC-CC-021, SRC-REL-006, SRC-REL-P4-003 | Local 2023-to-2025 setup has restrictions. Outgoing 2025 checks remain unverified; BTP capability is planned. |
| REL-CDS-DDIC-BASED-VIEWS | CDS | CDS DDIC-based views (DEFINE VIEW with SQL view), obsolete | Yes | Yes | No | No | Yes | partially verified | SRC-REL-002 | Still supported in classic ABAP; migration tool to view entities in ADT since 2023. Not allowed in ABAP Cloud. |
| REL-CDS-VIEW-ENTITIES | CDS | CDS view entities (DEFINE VIEW ENTITY) | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002, SRC-REL-009 | Not available on NetWeaver 7.50 (ECC EhP8); requires a later ABAP release. |
| REL-CDS-TABLE-ENTITIES | CDS | CDS table entities (database tables as CDS repository objects) | No | Yes | Yes | Yes | No | documentation verified | SRC-REL-001, SRC-REL-006, SRC-REL-008 | New in ABAP Platform 2025. Public Edition 2608 lists table entities as draft persistence (snippet only). |
| REL-CDS-TABLE-ENTITY-INDEXES | CDS | CDS entity indexes for table entities (DEFINE INDEX), extended table entity scope | No | No | No | Yes | No | documentation verified | SRC-REL-003, SRC-REL-006 | ABAP environment 2611; planned Public Edition 2702 and S/4HANA 2027. |
| REL-CDS-TABLE-ENTITY-EXTENSIBILITY | CDS | Extensibility of CDS table entities (C0 release, table entity extensions) | No | No | No | No | No | documentation verified | SRC-REL-003 | Planned: ABAP environment 2705, Public Edition 2708, S/4HANA 2027. |
| REL-CDS-SIMPLE-ENUM-TYPES | CDS | CDS simple types and CDS enumerated types | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002, SRC-REL-009, SRC-REL-P4-001 | Cloud: simple types from 2302; enumerated types from 2308. Both are covered by the combined row. |
| REL-CDS-SCALAR-FUNCTIONS | CDS | CDS scalar functions | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002, SRC-REL-009, SRC-REL-P4-001 | Cloud language feature from 2308. Check implementation and engine scope before use. |
| REL-CDS-UPDATABLE-VIEW-ENTITIES | CDS | CDS updatable view entities wrapping tables | No | Yes | Yes | Yes | No | partially verified | SRC-REL-001, SRC-REL-002, SRC-REL-P4-001, SRC-REL-P4-010 | WRITABLE: ABAP Platform 8.16 and cloud 2502. Not ordinary CDS view-entity write support. |
| REL-CDS-STATIC-EXTERNAL-ENTITIES | CDS | Static CDS external entities (consumption of external data) | No | Yes | Yes | Yes | No | partially verified | SRC-REL-001, SRC-REL-005, SRC-REL-002, SRC-REL-P4-001 | Static PROVIDED BY differs from dynamic entities and the later XCO generator. |
| REL-CDS-ACCESS-CONTROL | CDS | CDS access control (DCL) for row-level authorization | Yes | Yes | Yes | Yes | Yes | partially verified | SRC-REL-002 | DCL exists on 7.50 for DDIC-based views; features differ by release. |
| REL-CDS-CELL-AUTHORIZATIONS | CDS | CDS cell-based (element-level) authorizations | No | No | No | No | No | documentation verified | SRC-REL-003 | Planned: ABAP environment 2702, Public Edition 2702, S/4HANA 2027. |
| REL-CDS-ANALYTICAL-MODEL | CDS | Analytical CDS models (cubes, dimensions, queries) in ABAP Cloud | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002 | ECC has classic BW-oriented extraction and analytic views only on later NetWeaver releases. |
| REL-RAP-MANAGED | RAP | RAP managed business objects | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002 | RAP needs ABAP Platform 1909 or later; not on ECC. |
| REL-RAP-DRAFT | RAP | RAP draft handling | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002 |  |
| REL-RAP-COLLABORATIVE-DRAFT | RAP | RAP collaborative draft (several users on one draft) | No | Yes | Yes | Yes | No | partially verified | SRC-REL-001, SRC-RAP-005, SRC-REL-P4-002 | Cloud baseline 2508; cross-BO and tenant-specific setup are separate. |
| REL-RAP-BUSINESS-EVENTS | RAP | RAP business events with local consumption | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002, SRC-REL-P4-005, SRC-REL-P4-006 | Local handlers are documented; support is per event. Remote emission and subscriptions are a separate check. |
| REL-RAP-SIDE-EFFECTS | RAP | RAP side effects in the behavior definition | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002, SRC-REL-005 | Introduced on-premise with 2023. |
| REL-RAP-EVENT-DRIVEN-SIDE-EFFECTS | RAP | Event-driven RAP side effects (asynchronous UI refresh) | No | Yes | Yes | Yes | No | partially verified | SRC-REL-001, SRC-REL-P4-002 | Cloud 2502 syntax; test compatible client, service binding and notifications. |
| REL-RAP-GLOBAL-SIDE-EFFECTS | RAP | RAP global side effects (no source properties) | No | No | Yes | Yes | No | partially verified | SRC-REL-005, SRC-REL-001, SRC-REL-002, SRC-REL-P4-002, SRC-REL-P4-004, SRC-REL-P4-010 | BTP 2511 and Public 2602; S/4HANA and Private 2027 planned, not delivered for the compared releases. |
| REL-RAP-CROSS-BO-TREE | RAP | RAP cross-BO transactional scenarios and tree views | No | Yes | Yes | Yes | No | partially verified | SRC-REL-001, SRC-REL-P4-010, SRC-REL-P4-002 | Cloud treeview and transactional cross-BO capabilities have distinct baselines. See cell evidence. |
| REL-RAP-CHANGE-OPERATIONS | RAP | RAP change operations for data records (READ ENTITY ... WITH CHANGES) | No | No | Yes | Yes | No | partially verified | SRC-REL-003, SRC-REL-005, SRC-REL-008, SRC-REL-P4-011 | BTP 2511, Public 2602. In-transaction change operations are not CDC/audit history. |
| REL-BGPF | RAP | Background processing framework (bgPF) callable from RAP | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002, SRC-REL-P4-012, SRC-REL-P4-013, SRC-REL-P4-010 | Public 2608 developer documentation; BTP initial feature 2308. Check monitoring scope separately. |
| REL-BOPF-CDS-BASED | Legacy frameworks | CDS-based BOPF business objects (legacy; migrate to RAP) | Yes | Yes | No | No | Partial | partially verified | SRC-REL-002, SRC-REL-P4-014, SRC-REL-P4-015, SRC-REL-P4-016 | ECC capability depends on NetWeaver support packages and configuration; does not imply a migration wizard. |
| REL-SEGW-ODATA-V2 | Legacy frameworks | SAP Gateway Service Builder (SEGW) OData V2 services | Yes | Yes | No | No | Yes | partially verified | none | Classic technique; ABAP Cloud uses RAP business services. |
| REL-RAP-ODATA-V4-FIORI-ELEMENTS | UI | OData V4 services from RAP for SAP Fiori elements | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-002 |  |
| REL-FIORI-ANALYTICAL-TABLE | UI | Fiori analytical table on RAP (read-only) | No | No | Yes | Yes | No | partially verified | SRC-REL-005, SRC-REL-P4-004, SRC-REL-P4-017, SRC-REL-P4-010, SRC-REL-008, SRC-REL-P4-011 | Read-only RAP/OData V4 capability. Public 2602; BTP 2511; OP/Private 2027 planned. |
| REL-ADT-ECLIPSE | Tools | ABAP development tools for Eclipse | Yes | Yes | Yes | Yes | Yes | partially verified | SRC-REL-001, SRC-REL-002 | ECC: older ADT features only; ABAP Cloud tooling not applicable. |
| REL-ADT-VSCODE | Tools | ABAP development tools for VS Code | Partial | Partial | Yes | Yes | Partial | partially verified | SRC-REL-007, SRC-REL-006, SRC-REL-P4-018, SRC-REL-P4-014, SRC-REL-P4-019 | Backend-family compatibility does not imply feature parity; see per-tool client/backend requirements. |
| REL-ADT-MCP-SERVER | Tools | ADT MCP server (agent access to ABAP tools) in Eclipse and VS Code | Partial | Partial | Yes | Yes | Partial | partially verified | SRC-REL-006, SRC-REL-007, SRC-AI-001, SRC-REL-P4-014, SRC-REL-P4-020, SRC-REL-P4-021 | Client-bundled server; tool compatibility, authentication and licensing differ from backend connectivity. |
| REL-JOULE-FOR-DEVELOPERS-ABAP-AI | AI | Joule for Developers, ABAP AI capabilities (incl. agentic tools, AI Units) | Partial | Partial | Yes | Yes | No | documentation verified | SRC-AI-001, SRC-AI-002 | Private Edition 2021-2025 available; on-premise 2021-2025 subject to special RISE with SAP contract conditions. |
| REL-ABAP-AI-SDK | AI | ABAP AI SDK (powered by ISLM) for custom AI features | Partial | Yes | Yes | Yes | No | documentation verified | SRC-AI-002, SRC-REL-001 | Private Edition 2025 and on-premise; earlier releases (2021+) via transport-based correction instructions (SAP Note 3513374 as referenced). |
| REL-CUSTOM-CODE-MIGRATION-APP | Tools | Custom Code Migration app with Cloudification Repository data | Yes | Yes | n/a | Partial | n/a | partially verified | SRC-REL-002, SRC-AI-002 | ABAP environment 2608 variant for Private Edition (RISE) customers only. |
| REL-ABAPGIT | Tools | abapGit (open-source Git client for ABAP) | Yes | Yes | No | Yes | Yes | requires verification | none | Community tool on-premise (not SAP-supported); in the ABAP environment via ADT plug-in. Public Edition not supported to our knowledge. |
| REL-GCTS | Tools | git-enabled Change and Transport System (gCTS) | Yes | Yes | No | Partial | No | requires verification | SRC-REL-010 | Introduced with S/4HANA 1909. ABAP environment uses Git-based software component management rather than gCTS as such. |
| REL-HANA-ONLY | Platform | Runs only on SAP HANA database | Yes | Yes | Yes | Yes | No | documentation verified | SRC-REL-001, SRC-REL-002, SRC-ARCH-002 | ECC supports third-party databases until end of 2030 under SAP maintenance. |
| REL-SAP-GUI-DEVELOPMENT | Tools | SAP GUI based development (SE80, SE38, SE11, SE19) | Yes | Yes | No | No | Yes | documentation verified | SRC-ARCH-006, SRC-CC-001 |  |
| REL-TYPED-LITERALS | ABAP language | Typed literals (e.g. string`...`, d`...`) | No | No | No | Unverified | No | partially verified | SRC-REL-003, SRC-REL-006, SRC-REL-P4-022 | General ABAP only; SQL/CDS typed literals do not prove shipment in BTP 2611. |
| REL-BOOLEAN-TYPE-B | ABAP language | Native ABAP boolean data type B | No | No | No | No | No | documentation verified | SRC-REL-003 | Planned ABAP environment and Public Edition 2702, S/4HANA 2027. |
| REL-EVENT-MESH-INTEGRATION | Integration | Business event enablement with SAP event broker (Event Mesh / Integration Suite) | Yes | Yes | Yes | Yes | Partial | partially verified | SRC-REL-001, SRC-REL-002, SRC-REL-P4-023 | ECC is via the applicable event add-on and supported broker; not native S/4 event enablement. |
| REL-COMM-ARRANGEMENTS | Integration | Communication scenarios and arrangements for ABAP Cloud outbound and inbound | Yes | Yes | Yes | Yes | No | partially verified | SRC-REL-001 | 2025 adds communication targets within arrangements. |
| REL-OAUTH-PKCE-TLS13 | Security | OAuth authorization code with PKCE and TLS 1.3 support in AS ABAP | Partial | Yes | Yes | Partial | No | partially verified | SRC-REL-001, SRC-REL-P4-024, SRC-REL-P4-025, SRC-REL-P4-010, SRC-REL-008, SRC-REL-P4-011, SRC-REL-P4-026, SRC-REL-P4-027, SRC-REL-P4-028 | Compound row. PKCE roles and TLS protocol/transport scope differ; see individual cells. |

## 3. Patterns in the matrix

### 3.1 The cloud columns lead, on-premise follows in the next major release

Features typically appear first in the ABAP environment, then in Public Edition, and then in the next on-premise and Private Edition release. The SAP ABAP roadmap makes this visible: CDS cell-based authorizations are planned for ABAP environment 2702 and Public Edition 2702 but for S/4HANA only in 2027; RAP change operations for data records were delivered in ABAP environment 2511 and are planned for S/4HANA 2027 (SRC-REL-003, SRC-REL-005).

> **Expert judgment:** For an on-premise or Private Edition customer on S/4HANA 2023, a feature that shipped in the ABAP environment in late 2026 is likely to be usable only after an upgrade to S/4HANA 2027. Plan designs on what your release has, not on what the ABAP environment has.

### 3.2 ECC is a "No" column for the modern model, by design

ECC 6.0 EhP8 runs on SAP NetWeaver 7.50. ABAP Cloud, CDS view entities, RAP and the clean core development checks require later ABAP platform releases. What ECC can do is take part in clean core readiness: remote ATC checks from a central ATC system with the readiness variant (SRC-CC-002). Maintenance dates for ECC are covered in [Deployment models](../01-SAP-Architecture/01-deployment-models.md).

### 3.3 Clean core governance arrived on-premise with 2025 and was back-ported to 2023 in part

The clean core ATC checks exist on S/4HANA 2023 via a correction note and are delivered with S/4HANA 2025. The ready-made `ABAP_CLEAN_CORE_DEVELOPMENT` variant needs 2025 FPS01 or higher; on 2023 you build your own variant (SRC-CC-002). That is why two governance rows show "Partial" for 2023 and 2025.

### 3.4 AI features depend on contract as well as release

Joule for Developers ABAP AI capabilities are "Partial" for on-premise and Private Edition because SAP states they are available on Private Edition 2021 to 2025 and on-premise 2021 to 2025 subject to special RISE with SAP contract conditions (SRC-AI-002). The ABAP AI SDK is available on 2025 and through correction instructions on earlier releases. Read the SAP FAQ for the current conditions; this matrix does not interpret licensing.

### 3.5 Tools are mostly release-independent clients

ADT for Eclipse and ADT for VS Code are clients. The question is which object types the backend exposes to them. ADT for VS Code works against any system that supports ADT for Eclipse, but its focus is ABAP Cloud and RAP UI services, so on-premise use is "Partial" (SRC-REL-007).

## 4. Using the JSON file

The same data lives in [`metadata/release-compatibility.json`](../metadata/release-compatibility.json), validated against `metadata/schemas/release-compatibility.schema.json`. The following script answers "what can I use in column X?".

| Field | Value |
| --- | --- |
| Language | Python 3 |
| Minimum release | Not applicable (reads the KB metadata file) |
| Deployment model | Not applicable |
| ABAP language version | Not applicable |
| Clean Core level | Not applicable |
| Verification status | Illustrative (not executed) |
| Source | This KB, metadata/release-compatibility.json |

```python
import json
from pathlib import Path

data = json.loads(Path("metadata/release-compatibility.json").read_text())
column = "s4_2023_op"   # one of the column keys

usable = [f for f in data["features"]
          if f["availability"].get(column) in ("available", "partial")]
open_q = [f for f in data["features"]
          if f["availability"].get(column) == "unverified"]

print(f"Usable or partly usable in {column}: {len(usable)}")
for f in usable:
    flag = " (partial)" if f["availability"][column] == "partial" else ""
    print(f"  {f['id']}: {f['feature']}{flag}")
print(f"Still to verify in {column}: {len(open_q)}")
for f in open_q:
    print(f"  {f['id']}: {f['feature']}")
```

A second use is a gap list for an upgrade: compare `s4_2023_op` and `s4_2025_op` and list the rows that change from `not_available` to `available`. That list is a starting point for "what does the 2025 upgrade give developers", not a replacement for the SAP feature scope description.

## 5. How to verify a cell yourself

| Kind of feature | Where to check | What confirms it |
| --- | --- | --- |
| ABAP language or CDS syntax | ABAP keyword documentation for your release (in ADT: F1 on the keyword) | The statement or annotation is documented for your release; the syntax check accepts it |
| RAP feature | RAP documentation in SAP help for your product and release; ADT behavior definition editor | The keyword is accepted in a behavior definition with the language version you use |
| Released API or extension point | Released objects view in ADT, the API state on the object, Cloudification Repository on GitHub | State "Released" with the right contract (C0, C1, C2) for your scenario |
| ATC checks and variants | Transaction ATC (or the ATC app) in your check system | The check category and variant exist; SAP Notes named in the source are implemented |
| Tools (ADT for VS Code, MCP server) | Release post of the tool; connection test from the client | The client connects and offers the object types you need |
| AI features | SAP FAQ for Joule for Developers and ABAP AI; your contract | Feature visible in your tenant or system after setup; commercial conditions met |

> **Technical restriction:** On-premise and Private Edition features can depend on the FPS, on SAP Notes and on business functions. A row that says "Yes" for 2025 still needs the right FPS and note level in your landscape.

## 6. Known gaps and open questions

- Many Public Edition cells are "Unverified" because the Public Edition What's New viewer could only be read as search snippets. These cells are likely "Yes" for most ABAP Cloud features, but I did not mark them so without a source.
- abapGit and gCTS rows rest on general knowledge and a 2019 SAP post; current SAP support statements were not re-checked.
- The 2023 column is described per release, not per FPS. Some 2023 features arrived with later FPS levels.
- Planned features (typed literals, boolean type, cell-based authorizations, table entity extensibility) are "No" until they ship. Re-check them at each quarterly review.

## 7. Related topics

- [Deployment models](../01-SAP-Architecture/01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001)
- [Release strategy](../01-SAP-Architecture/02-release-strategy.md) (SAP-ARCH-RELEASES-001)
- [Extension architecture](../01-SAP-Architecture/03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)
- [Technology radar](../35-Technology-Radar/01-technology-radar.md) (SAP-RADAR-OVERVIEW-001)
- [Radar method](../35-Technology-Radar/02-radar-method.md) (SAP-RADAR-METHOD-001)

## 8. Sources

| ID | What it supports |
| --- | --- |
| SRC-REL-001 | ABAP Platform 2025 feature list (table entities, collaborative draft, event-driven side effects, security updates) |
| SRC-REL-002 | ABAP Platform 2023 feature list (side effects, local event consumption, simple and enumerated types, scalar functions, bgPF, migration tools) |
| SRC-REL-003, SRC-REL-004 | SAP ABAP roadmap: planned items and target releases |
| SRC-REL-005, SRC-REL-006 | ABAP environment 2511 and 2611 release posts |
| SRC-REL-007 | ADT for VS Code first release |
| SRC-REL-008, SRC-REL-009, SRC-REL-010 | Public Edition 2608 RAP item, CDS feature tables, gCTS introduction (snippets only) |
| SRC-CC-001, SRC-CC-002, SRC-CC-003 | Clean core extensibility guide, ATC clean core governance, Cloudification Repository |
| SRC-AI-001, SRC-AI-002 | Joule for Developers ABAP AI availability and FAQ |
| SRC-ARCH-002, SRC-ARCH-006 | ECC database and maintenance dates; Public Edition development restrictions |

## 9. Verification

| Item | Status |
| --- | --- |
| Verification status | Partially verified |
| Last verified | 2026-12-15 |
| Method | Read SAP release posts, the SAP ABAP roadmap and SAP help pages; cross-checked against the KB's clean core and AI source registry |
| Not done | No cell was confirmed in a running SAP system |
| Next review | 2027-03 (after Public Edition and ABAP environment 2702) |
