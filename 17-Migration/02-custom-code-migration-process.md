---
id: SAP-MIG-CUSTOM-CODE-001
title: Custom Code Migration to SAP S/4HANA - Scoping, ATC Readiness Checks, Custom Code Migration App and Adaptation
domain: MIG
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-MIG-PATHS-001
related_topics:
  - SAP-MIG-PATHS-001
  - SAP-MIG-REMEDIATION-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
  - SAP-MIG-PLAN-001
  - SAP-ENH-CATALOGUE-001
  - SAP-AI-MIGRATION-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CC-ATC-001
  - SAP-HANA-SQL-ANALYSIS-001
  - SAP-ARCH-RELEASES-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Central ATC check system: SAP_BASIS 7.52 or higher (SRC-MIG-012). Custom Code Migration app: ABAP platform 1809 or later, or SAP BTP ABAP environment (SRC-MIG-001, SRC-MIG-002). Checked systems: SAP ERP releases supported by the remote stubs note."
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 12
tags: [migration, s4hana-conversion, custom-code-migration, atc, s4hana-readiness, simplification-items, scmon, susg, upl, custom-code-migration-app, readiness-check, spdd, spau, quick-fixes, sqlm]
aliases: [custom code adaptation, S/4HANA readiness checks, S4HANA_READINESS, SYCM, simplification database, CCM app, ABAP call monitor, usage procedure logging, SPAU_ENH, remote ATC]
sources: [SRC-MIG-001, SRC-MIG-002, SRC-MIG-003, SRC-MIG-004, SRC-MIG-010, SRC-MIG-012, SRC-MIG-015, SRC-MIG-016, SRC-CC-002, SRC-AI-010, SRC-HANA-003]
---

# Custom Code Migration to SAP S/4HANA

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced (each tool is learnable in a day; running the process for 50,000 objects is a project) |
| Estimated effort | 12 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | Very high - ECC end of mainstream maintenance drives conversions through the late 2020s (see [Release strategy](../01-SAP-Architecture/02-release-strategy.md), SAP-ARCH-RELEASES-001) |
| Future relevance | High for the next years; the same tooling is reused for S/4HANA upgrades and clean core readiness |
| Clean Core relevance | The conversion is the natural moment to decommission and to start clean core remediation (SAP-CC-BROWNFIELD-001) |
| Products and releases | Source: SAP ERP (ECC 6.0 with EhPs) or older S/4HANA; target: S/4HANA 2025 used as the reference release in this module |
| Deployment models | Source ECC; target on-premise or Private Edition; BTP ABAP environment can host the Custom Code Migration app |

> **SAP official:** SAP divides custom code migration into work **before** the conversion (scoping and analysis with the SAP S/4HANA checks) and **after** it (functional adaptation and performance tuning) (SRC-MIG-001). The *Custom Code Migration Guide* for each S/4HANA release describes the current tools and variants (SRC-MIG-002, for 2025).

## 1. Executive summary

Custom code migration answers three questions for every custom object: **Is it used?** **Does it still work on S/4HANA?** **How do we fix it efficiently?**

| Phase | Question | Main tools |
| --- | --- | --- |
| 1. Scoping | Which custom code is used and must be migrated? | ABAP Call Monitor (`SCMON`) with aggregation (`SUSG`), or Usage Procedure Logging (UPL); Custom Code Migration app scoping; deletion transport for unused code (SRC-MIG-001, SRC-MIG-002) |
| 2. Analysis | What breaks on S/4HANA? | ATC with the SAP S/4HANA readiness check variant (for example `S4HANA_READINESS_2025`) against the simplification database; SAP Readiness Check custom code analysis (SRC-MIG-002, SRC-MIG-015) |
| 3. Functional adaptation | Fix it | `SPDD`, `SPAU`, `SPAU_ENH` during and after the conversion; ATC findings with quick fixes and mass quick fixes in ADT (SRC-MIG-001, SRC-MIG-016) |
| 4. Performance tuning | Make it fast on SAP HANA | SQL Monitor (`SQLM`) and SQL performance tuning worklist (`SWLT`) (SRC-MIG-001, SRC-HANA-003) |

Four principles keep projects on time:

1. **Decommission first.** Unused code costs analysis, adaptation and testing effort for nothing. Collect usage data for a long period (SAP's process blog recommends at least a year, to cover period-end processes; SRC-MIG-001).
2. **Analyse centrally, early.** Run the S/4HANA checks remotely from a central check system or from the Custom Code Migration app on SAP BTP long before the technical conversion.
3. **Fix before or after deliberately.** Many fixes (for example `ORDER BY`, compatible field handling) can be made in ECC before the conversion and tested there; data-model fixes are made after.
4. **Do clean core at the same time, not instead.** The S/4HANA readiness checks tell you what *breaks*; the clean core checks tell you what is *not clean* (see [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md), SAP-CC-BROWNFIELD-001). Mixing them in one work package without priorities overloads the project.

## 2. Learning objectives

After this module you can:

1. Explain the four phases of custom code migration and the tools of each phase.
2. Set up usage collection with `SCMON` and `SUSG` and use it for scoping.
3. Set up a remote ATC analysis with the S/4HANA readiness variant, including the simplification database.
4. Choose between the Custom Code Migration app on S/4HANA, on SAP BTP, and ATC in SAP GUI.
5. Interpret finding categories and use pseudo comments and quick fixes correctly.
6. Explain `SPDD`, `SPAU` and `SPAU_ENH` and their place in the conversion.
7. Plan performance tuning with `SQLM` and `SWLT` after go-live.
8. Relate SAP Readiness Check, the Simplification Item Catalog and the ATC checks.

## 3. Prerequisites

- [Transition paths for developers](01-transition-paths-for-developers.md) (SAP-MIG-PATHS-001).
- ATC basics; see [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001).
- Classic ABAP, Dictionary and enhancement experience; see [Enhancement techniques catalogue](../13-Enhancements-Debugging/01-enhancement-techniques-catalogue.md) (SAP-ENH-CATALOGUE-001).

## 4. Conceptual explanation

### 4.1 Why custom code breaks on S/4HANA

| Cause | Examples | Detected by |
| --- | --- | --- |
| Data model simplifications | `VBUK`/`VBUP` removed, `KONV` replaced by `PRCD_ELEMENTS`, inventory management moved to `MATDOC`, Universal Journal `ACDOCA` (SRC-MIG-003) | *Search for usages of simplified objects*, *Search DB operations* |
| Field length extensions | Material number to 40 characters; amount field length extension (SRC-MIG-003) | *Field Extension* check |
| Removed or replaced functionality | Transactions and objects that are obsolete or outside the compatibility scope (SRC-MIG-010) | Simplification items, usage of simplified objects |
| Database change to SAP HANA | Native SQL of the old database, reliance on implicit sort order of `SELECT`, pool and cluster tables transformed (SRC-MIG-001) | SAP HANA-related checks in the variant |
| Dictionary changes | Appends and customer includes on changed SAP tables; views whose base tables changed | *Search for ABAP Dictionary enhancements*, *base table of ABAP Dictionary views* |
| Syntax errors | Objects that no longer compile against the new SAP objects | *Search for S/4HANA related syntax errors* |

Remediation patterns for each are in [Simplification remediation patterns](03-simplification-remediation-patterns.md) (SAP-MIG-REMEDIATION-001).

### 4.2 Simplification items, the catalog and the simplification database

- A **simplification item** describes one change in S/4HANA compared with SAP ERP: business impact, required action, related SAP Notes, often with a custom code SAP Note listing affected objects (SRC-MIG-003).
- The **Simplification List** PDF per release groups them by application; the **Simplification Item Catalog** on the SAP support portal is the searchable, current form that SAP recommends using (SRC-MIG-004).
- The **simplification database** is the machine-readable content the ATC checks use: which SAP objects are affected by which item. It is downloaded from SAP (SAP Note 2241080 describes the download) and imported into the check system with transaction `SYCM` (SRC-MIG-001, SRC-MIG-002). Keep it current; outdated content means missed findings.
- The **simplification item check** (report `/SDF/RC_START_CHECK`) checks functional prerequisites in the source system, for example compatibility scope items in use (SRC-MIG-010). It is not a custom code check but often explains why custom code that uses a removed function has no future.

### 4.3 The ATC check variants for S/4HANA readiness

SAP delivers release-specific check variants. For S/4HANA 2025, the guide names two (SRC-MIG-002):

| Variant | Content |
| --- | --- |
| `S4HANA_READINESS_2025` | All S/4HANA checks for 2025, including the field length extension checks (material number 40 characters, extended amounts, stock and requirement quantities, season, theme and collection fields) |
| `S4HANA_READINESS_2025_NO_FLE` | The same without the field length extension checks |

Both include the simplifications of earlier releases, so a conversion from ECC directly to 2025 is covered by one variant (SRC-MIG-002). Older learning material uses a variant `S4HANA_READINESS_REMOTE` for remote run series (SRC-MIG-012); use the variant that matches your target release and check system.

The check categories, as described in SAP's process blog for SAP_BASIS 7.51/7.52 (SRC-MIG-001):

| Check | Finds | Pseudo comment to accept a finding |
| --- | --- | --- |
| Field Extension | Code that may truncate or mis-handle extended fields | `"#EC CI_FLDEXT_OK[<note>]` |
| Search DB Operations | Reads and writes on tables whose data model changed | `"#EC CI_DB_OPERATION_OK[<note>]` |
| Search for usages of simplified objects | Use of SAP objects affected by simplification items | `"#EC CI_USAGE_OK[<note>]` |
| Search for ABAP Dictionary enhancements | Appends and includes on changed tables | - |
| Search for base table of ABAP Dictionary views | Views on changed tables | - |
| Search for S/4HANA related syntax errors | Objects that will not compile | - |

Pseudo comments carry the SAP Note number of the simplification item, documenting *why* the finding is acceptable (SRC-MIG-001). From SAP_BASIS 7.52 the checks also scan enhancements, modifications, customer exits, Smart Forms, Adobe forms and SAP Queries (SRC-MIG-001), which matters because much legacy logic sits in exactly those places.

> **Recommended practice:** Use pseudo comments only after analysing the finding and only with the note number. A pseudo comment without analysis hides a defect until the first test.

### 4.4 Where to run the analysis

| Option | Description | Scoping by usage | Notes |
| --- | --- | --- | --- |
| Custom Code Migration app on SAP S/4HANA | Fiori app on an S/4HANA system (ABAP platform 1809 or later) checks the ECC system remotely | Yes | Needs an S/4HANA system early in the project (SRC-MIG-001, SRC-MIG-002) |
| Custom Code Migration app on SAP BTP ABAP environment | Same app as a cloud service; connects to the checked system through the Cloud Connector | Yes | Content updated about four times a year; setup automated with an SAP Discovery Center mission (CIAS) or manual (communication arrangement `SAP_COM_0464`, business role template `SAP_BR_IT_PROJECT_MANAGER`) (SRC-MIG-002) |
| ATC in SAP GUI on a central check system (SAP_BASIS 7.52+) | Classic remote ATC: run series against object providers (the checked systems) | No (scoping only in the app, SRC-MIG-002) | Results in the ATC result browser (SRC-MIG-012) |

The checked system needs RFC stubs so that the central system can extract the code; the guide references SAP Note 2599695 for these remote stubs (SRC-MIG-002). The central system is configured with the ATC system role for checks by object providers only, and object providers are grouped in system groups (SRC-MIG-012).

For the on-premise app, the guide lists the Fiori catalog `SAP_BASIS_BC_CCM`, the role `SAP_BC_YCM_APS`, authorization object `S_YCM_APS` and activation of the OData services with `/IWFND/MAINT_SERVICE` (SRC-MIG-002).

### 4.5 SAP Readiness Check and custom code

SAP Readiness Check for SAP S/4HANA analyses the source system (simplification items, add-ons, sizing, and more). Its custom code part uses data collected with report `RC_COLLECT_ANALYSIS_DATA`; the enhanced analysis is based on ATC results, supports baselines and exemptions and shows a dashboard (SRC-MIG-015). According to SAP, usage-based scoping and the detection of available quick fixes are available only in the Custom Code Migration app (SRC-MIG-015). Use Readiness Check for the **business case and first estimate**, the app or ATC for the **work list**.

### 4.6 Scoping with usage data

| Source | Description |
| --- | --- |
| ABAP Call Monitor `SCMON` | Records which ABAP objects and processing blocks are called in production. SAP recommends it together with aggregation in `SUSG` (SRC-MIG-001) |
| Usage Procedure Logging (UPL) | Kernel-based usage logging, historically used with SAP Solution Manager (SRC-MIG-001) |
| SAP Solution Manager 7.2 Custom Code Lifecycle Management | Older central option for collecting usage and object inventories (SRC-MIG-001) |

Rules of thumb (SAP blog recommendations; SRC-MIG-001):

- Collect in **production**, for **at least one year**, so that year-end and seasonal processes are visible.
- Import the usage data into the Custom Code Migration app, define the scope (used objects plus their dependencies) and create a **deletion transport** for the unused rest (SRC-MIG-002).

> **Expert judgment:** In retail and fashion systems, one year is a minimum: some seasonal processes (season changeover, markdown planning, inventory) run rarely and are business-critical. Confirm "unused" objects with the business owners for seasonal processes before deleting them, and keep the deletion transport reversible (do not delete the versions).

### 4.7 During the conversion: SPDD, SPAU, SPAU_ENH

During the technical conversion with the Software Update Manager (see SAP-MIG-PATHS-001):

| Tool | When | What |
| --- | --- | --- |
| `SPDD` | During the conversion, before activation of the Dictionary | Adjust modified SAP Dictionary objects (otherwise data loss is possible) |
| `SPAU` | After the conversion | Adjust modified SAP repository objects and implemented SAP Notes; the newer SPAU UI supports mass reset for notes and obsolete modifications (SRC-MIG-001) |
| `SPAU_ENH` | After the conversion | Adjust enhancement implementations whose SAP enhancement spots changed (SRC-MIG-001) |

The adjustments are recorded in transports and replayed in the following systems of the landscape (general knowledge).

### 4.8 After the conversion: adaptation with quick fixes

The ATC findings from the readiness variant are fixed in ADT. SAP provides **quick fixes** for common patterns (SRC-MIG-016):

- adding `ORDER BY` (or sorting) where code relies on implicit sort order, for example before `READ TABLE ... BINARY SEARCH`;
- replacing access to `VBUK`, `VBUP`, `VBFA`, `KONV`, `BSEG` and to the document category field (`VBTYP`) with the S/4HANA equivalents (quick fixes delivered by SAP Note 2738251, as described in SRC-MIG-016);
- material number handling (SAP Note 2364938); sometimes the fix only adds the pseudo comment `#EC CI_FLDEXT_OK` after analysis (SRC-MIG-016).

**Mass quick fixes** ("Recommended Quick Fixes" for several findings at once) need ADT 3.0 and ABAP platform 1809 FPS01, with SAP Note 2695592 for 1809 FPS00 (SRC-MIG-016). Quick fixes change code mechanically; review every change, especially where the fix changes semantics (`SELECT SINGLE` with `ORDER BY` changes which row is returned when several match).

The **Custom Code Migration app** shows the findings per object with their simplification item and indicates where quick fixes exist (SRC-MIG-015). SAP's agentic custom code migration, which proposes adaptations with AI and keeps humans in the review loop, is covered in [AI in custom code migration](../18-AI-Engineering/05-ai-in-custom-code-migration.md) (SAP-AI-MIGRATION-001, SRC-AI-010).

### 4.9 Performance tuning

SAP HANA changes the performance profile: aggregate queries become cheap, but "SELECT in LOOP" and unnecessary data transfer still hurt. After go-live (and ideally in a production-like test), collect runtime data with `SQLM` in production and combine it with static findings in `SWLT` to prioritise (SRC-MIG-001, SRC-HANA-003). SAP's blog describes SQLM as low overhead (SRC-MIG-001 cites below 3 percent; verify for your system). Details are in [SQL performance analysis](../07-HANA-Performance/02-sql-performance-analysis.md) (SAP-HANA-SQL-ANALYSIS-001).

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    subgraph ECC["Source: SAP ERP (production and dev copy)"]
        SC["SCMON + SUSG<br/>usage data"]
        CODE["Custom code<br/>(Z/Y, namespaces, enhancements,<br/>modifications, forms)"]
        STUB["RFC stubs<br/>(SAP Note 2599695)"]
    end
    subgraph CHK["Central check system"]
        direction TB
        APP["Custom Code Migration app<br/>(S/4HANA 1809+ or BTP ABAP env.)"]
        ATC["ATC with S4HANA_READINESS_2025"]
        SDB["Simplification database<br/>(SYCM, SAP Note 2241080)"]
    end
    SC -->|import usage| APP
    CODE --> STUB -->|RFC / Cloud Connector| ATC
    SDB --> ATC
    APP --> ATC
    ATC --> RES["Findings per object<br/>and simplification item"]
    RES --> WL["Work list: scope, effort,<br/>quick fixes"]
```

Key points:

- The check system needs **current simplification content** and an ATC version that knows the target release. That is why SAP recommends the latest release of the check system or the BTP service, which is updated regularly (SRC-MIG-002).
- The checked system does not need to be upgraded; only the RFC stubs and recommended notes are implemented there (SAP Note 2436688 lists recommended notes for the S/4HANA readiness checks, SRC-MIG-001).
- Findings refer to simplification items and their notes, so each finding can be traced to a documented SAP change.

## 6. Business use cases

| Situation | Use |
| --- | --- |
| Business case for conversion | Readiness Check and a first ATC run give the order of magnitude of custom code effort |
| Fixed-price bid | Scoped findings per category and object type drive the estimate (SAP-MIG-PLAN-001) |
| Landscape harmonisation | Usage data across several ECC systems shows which local developments are still used |
| Post-merger | Two ECC systems converge; the readiness analysis on both tells which custom solution to keep |

## 7. Technical use cases

- Remote ATC of several ECC systems from one BTP-based Custom Code Migration app.
- Generating a deletion transport for unused custom objects.
- Pre-conversion fixes in ECC (sorting, compatible field handling) to reduce the post-conversion window.
- Post-conversion mass quick fixes in a sandbox conversion system, then transport to the project landscape.
- Building a regression test scope from the objects in scope and their usage frequency.

## 8. Step-by-step implementation

1. **Start usage collection now.** Activate `SCMON` in production with `SUSG` aggregation; plan at least a year (SRC-MIG-001).
2. **Decide the check platform.** Custom Code Migration app on BTP (no S/4HANA system needed yet), on an S/4HANA system, or classic ATC on a central SAP_BASIS 7.52+ system (SRC-MIG-002).
3. **Prepare the checked systems.** Implement the RFC stub note and the recommended notes (SAP Notes 2599695, 2436688) via `SNOTE`; create RFC destinations (`SM59`) or the Cloud Connector connection (SRC-MIG-002).
4. **Load simplification content.** Download and import with `SYCM` (SAP Note 2241080), or rely on the BTP service content (SRC-MIG-001, SRC-MIG-002).
5. **Scope.** Import usage data in the app, define the migration scope, review "unused" objects with business owners, and create the deletion transport (SRC-MIG-002).
6. **Analyse.** Run ATC with `S4HANA_READINESS_<release>` on the scope; also run the clean core readiness variant if the programme includes clean core (SAP-CC-BROWNFIELD-001).
7. **Categorise and estimate.** Group findings by simplification item, check and object type; mark quick-fix candidates (SAP-MIG-PLAN-001).
8. **Fix early what can be fixed in ECC.** For example sort order dependencies and robust handling of field lengths in interfaces.
9. **Sandbox conversion.** Convert a copy of production; run `SPDD`, `SPAU`, `SPAU_ENH`; record the adjustments.
10. **Adapt.** Work through findings in ADT with quick fixes and mass quick fixes; review semantic changes (SRC-MIG-016).
11. **Test.** Unit tests where they exist, regression tests by business process, interface tests for extended fields.
12. **Tune.** After go-live, `SQLM` and `SWLT` for performance hot spots (SRC-HANA-003).

## 9. Code examples

### 9.1 Accepting an analysed finding with a pseudo comment

| Attribute | Value |
| --- | --- |
| SAP product | SAP ERP 6.0 (source) or S/4HANA (target) |
| Target release | Any; pseudo comment names from SRC-MIG-001 |
| ABAP language version | Standard ABAP |
| Deployment model | ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example report `ZMM_MATERIAL_LABEL`; SAP table `MARA` |
| Required released APIs | None (classic code) |
| Clean Core | Level C (direct table read), unchanged by the migration fix |
| Known limitations | `<note>` stands for the number of the simplification item note that justifies the acceptance |
| Verification | Illustrative or pseudocode |

```abap
DATA lv_label TYPE c LENGTH 60.

SELECT SINGLE matnr, mtart FROM mara
  WHERE matnr = @iv_matnr
  INTO @DATA(ls_mara).

" Analysed: the label field is 60 characters wide, so a 40-character
" material number fits. The finding is accepted with the note number.
lv_label = |{ ls_mara-matnr } / { ls_mara-mtart }|.  "#EC CI_FLDEXT_OK[<note>]
```

### 9.2 Implicit sort order: the classic HANA finding

| Attribute | Value |
| --- | --- |
| SAP product | SAP ERP 6.0 before and S/4HANA after conversion |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom table `ZRETAIL_PRICE` with key `MANDT, ARTICLE, VALID_FROM` |
| Required released APIs | None |
| Clean Core | Custom table: not a clean core finding |
| Known limitations | Shows the quick-fix pattern (SRC-MIG-016) in a self-contained form |
| Verification | Illustrative or pseudocode |

```abap
" Before: relies on the database returning rows in key order.
" On SAP HANA the order is not guaranteed; BINARY SEARCH may fail silently.
SELECT article, valid_from, price FROM zretail_price
  WHERE article IN @lt_articles
  INTO TABLE @DATA(lt_prices).

READ TABLE lt_prices INTO DATA(ls_price)
  WITH KEY article = lv_article BINARY SEARCH.

" After: make the order explicit (quick fix adds ORDER BY or SORT).
SELECT article, valid_from, price FROM zretail_price
  WHERE article IN @lt_articles
  ORDER BY article, valid_from
  INTO TABLE @DATA(lt_prices_sorted).

READ TABLE lt_prices_sorted INTO DATA(ls_price_sorted)
  WITH KEY article = lv_article BINARY SEARCH.
```

> **Recommended practice:** Better than adding `ORDER BY` everywhere is a sorted or hashed internal table type (`TYPE SORTED TABLE ... WITH NON-UNIQUE KEY article`), which makes the access pattern explicit and avoids `BINARY SEARCH` entirely.

## 10. Explanation of the code

- **9.1**: the *Field Extension* check reports the assignment because a longer material number could be truncated in some targets. Here the target is wide enough; the pseudo comment documents that analysis with the note number. The level of the code does not change: it still reads `MARA` directly (Level C); migration and clean core are separate questions.
- **9.2**: classic databases often returned rows in primary key order by accident; HANA does not guarantee any order without `ORDER BY` (SRC-MIG-001). The quick fix adds the sort; the cleaner fix changes the table type.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A["Start usage collection<br/>(SCMON + SUSG, 12+ months)"] --> B["Set up check platform<br/>(CCM app on BTP or S/4, or central ATC)"]
    B --> C["Prepare ECC: RFC stubs,<br/>recommended notes, RFC / Cloud Connector"]
    C --> D["Import simplification content (SYCM)"]
    D --> E["Scope: import usage,<br/>deletion transport"]
    E --> F["ATC: S4HANA_READINESS_release<br/>(+ clean core readiness if in scope)"]
    F --> G["Categorise, estimate,<br/>fix early in ECC"]
    G --> H["Sandbox conversion:<br/>SPDD, SPAU, SPAU_ENH"]
    H --> I["Adapt in ADT:<br/>quick fixes, manual fixes"]
    I --> J["Regression and interface tests"]
    J --> K["Go-live, then SQLM + SWLT tuning"]
```

## 12. Best practices

- Start usage collection on day one of the programme, even before the decision to convert.
- Keep the simplification content and the check system current; re-run the analysis when the target release or feature pack changes.
- Separate three work lists: **must fix** (S/4HANA readiness), **should fix** (performance), **could fix** (clean core). Agree what is in scope for go-live.
- Assign findings per business process owner, not per developer, so that testing follows the fix.
- Review mass quick fixes in small batches with a second developer.
- Record pseudo comments with the note number and a short reason in the commit or transport text.
- Keep a sandbox conversion system for rehearsals; every rehearsal shortens the real downtime window.

## 13. Common mistakes

| Mistake | Consequence | Better |
| --- | --- | --- |
| Starting usage collection three months before conversion | Seasonal processes look unused and are deleted | One year or more (SRC-MIG-001) |
| Analysing only `Z*` reports | Findings in enhancements, modifications, forms and queries missed | Use the checks that scan these object types (SRC-MIG-001) |
| Outdated simplification database | Missing findings, surprises after conversion | Refresh content before each run |
| Pseudo comments without analysis | Defects found in test or production | Analyse, then comment with note number |
| Treating the readiness result as the clean core result | Wrong priorities | Run both variants; separate work lists |
| Fixing everything after the conversion | Long, risky post-conversion window | Fix database-independent issues in ECC first |
| Ignoring `SPDD` adjustments | Data loss in modified Dictionary objects | Plan and rehearse `SPDD` |

## 14. Anti-patterns

- **Lift and shift of 100 percent of custom code** without usage analysis "because it might be used".
- **Big bang adaptation** by an offshore team without process owners in the loop: code compiles, processes fail.
- **Suppressing findings with blanket exemptions** to meet a quality gate.
- **Converting dead code** and then paying clean core remediation for it in the next project.

## 15. Performance considerations

- Remote ATC runs on tens of thousands of objects take hours; run them in background and in parallel where the platform allows.
- The functional adaptation does not make code HANA-optimised; plan a separate tuning phase with production data (`SQLM`).
- Compatibility views (for example for `KONV` or the Finance totals tables) keep old code running but can be slower than direct use of the new tables; see SAP-MIG-REMEDIATION-001.

## 16. Security considerations

- RFC destinations and the Cloud Connector used for remote checks read source code from production-like systems; restrict them to the check system and to read access, and remove them after the project.
- Usage data from production reveals process usage by organisational units; treat it as internal.
- Mass changes from quick fixes must still follow the four-eyes principle and transport controls.

## 17. Testing strategies

- Build the regression test scope from the objects in scope and their usage frequency: frequently used objects first.
- Interfaces deserve special tests for field length extensions: partners that send or receive 18-character material numbers or old amount lengths (SRC-MIG-003).
- Re-run ABAP Unit tests after mass quick fixes; where none exist, add characterisation tests for critical objects before changing them.
- Test period-end processes in a rehearsal with copied production data.

## 18. Debugging and troubleshooting

| Problem | Check |
| --- | --- |
| Remote ATC finds no objects | RFC stubs implemented? Object provider and system group configured? Authorizations of the RFC user? (SRC-MIG-012) |
| Findings missing for known simplified tables | Simplification database current? Correct variant for target release? |
| App shows no usage data | Usage file imported for the right system? Collection period long enough? |
| Quick fix not offered | ADT version and backend release (mass fixes need ADT 3.0 and 1809 FPS01, SRC-MIG-016); note implemented? |
| Code runs after conversion but returns different results | Implicit sort, compatibility view semantics, or extended field truncation; debug with SAP-ENH-DEBUGGER-001 |

## 19. Alternatives and trade-offs

| Option | Gain | Cost |
| --- | --- | --- |
| Custom Code Migration app on BTP | Available before any S/4HANA system exists; regularly updated content | Cloud Connector setup, subscription |
| App on own S/4HANA system | No cloud dependency | Needs an S/4HANA system early |
| Classic remote ATC in SAP GUI | Familiar | No usage-based scoping (SRC-MIG-002) |
| Partner tools for analysis | Additional insights, often effort models | Licence cost; results must be reconciled with SAP's checks |
| AI-assisted adaptation (SAP-AI-MIGRATION-001) | Faster adaptation proposals | Review effort, tool availability per release |

## 20. Real-world enterprise scenarios

1. **Retail ECC with 40,000 custom objects.** Twelve months of `SCMON` data showed that a large share of reports had no calls. After business review, the deletion transport removed them before analysis; the remaining findings were dominated by `MATDOC`, pricing (`KONV`) and material number findings, with retail-specific simplification items for season and article hierarchy reviewed separately (see SAP-MIG-REMEDIATION-001).
2. **No S/4HANA system yet.** A manufacturer used the Custom Code Migration app on SAP BTP via the Cloud Connector to produce a scoped work list during the business case phase.
3. **Rehearsal conversions.** A team ran three sandbox conversions; each rehearsal reused the `SPDD` and `SPAU` transports and shortened the adjustment time.
4. **Performance after go-live.** `SQLM` in the first month showed a few custom reports dominating database time; `SWLT` combined them with static findings for targeted fixes.

## 21. Hands-on exercises

1. In a sandbox ECC or S/4HANA system, activate `SCMON` for a test period and inspect the aggregated data in `SUSG`.
2. Run ATC with an S/4HANA readiness variant on a small package and list the findings by check.
3. Pick one finding per check category and decide: fix, pseudo comment with note, or delete the object.
4. Apply a quick fix in ADT and review the diff.

## 22. Exercises with reference solutions

**Exercise 1.** A custom report reads `VBUK` and has not been called in 18 months of `SCMON` data. What do you do?

*Solution:* Confirm with the business owner that it is not needed for a rare process; then include it in the deletion transport. Do not adapt it.

**Exercise 2.** Your project has no S/4HANA system for six months, but the business case needs a custom code estimate now. Which options?

*Solution:* SAP Readiness Check custom code analysis for a first view (SRC-MIG-015), and the Custom Code Migration app on SAP BTP via the Cloud Connector for a scoped work list (SRC-MIG-002).

**Exercise 3.** After a mass quick fix, a report returns a different supplier than before for some materials. Why?

*Solution:* The fix added `ORDER BY` to a `SELECT SINGLE` or changed the read sequence; with several matching rows, the returned row changed. The old behaviour was accidental (implicit order); clarify the business rule and encode it explicitly.

**Exercise 4.** When do you use `S4HANA_READINESS_2025_NO_FLE` instead of the full variant?

*Solution:* The NO_FLE variant omits the field length extension checks (SRC-MIG-002). It suits analyses where those findings would be noise for a decision, but material number and amount extension issues still matter for interfaces and must be assessed before go-live; check the guide's recommendation for your scenario.

## 23. Interview questions and answers

1. **What are the phases of custom code migration?** Scoping, analysis with the S/4HANA checks, functional adaptation, performance tuning (SRC-MIG-001).
2. **Which tools collect usage data?** `SCMON` with `SUSG` aggregation, or UPL; at least a year in production is recommended.
3. **What is the simplification database and how is it loaded?** Machine-readable simplification content for the ATC checks; downloaded from SAP and imported with `SYCM`.
4. **Which ATC variant do you use for S/4HANA 2025?** `S4HANA_READINESS_2025`, or `S4HANA_READINESS_2025_NO_FLE` without field length extension checks.
5. **Where can the Custom Code Migration app run?** On S/4HANA (ABAP platform 1809+) or as a service in the SAP BTP ABAP environment, connected through the Cloud Connector.
6. **What does the app offer that classic ATC does not?** Usage-based scoping and deletion transports; quick-fix detection overview (SRC-MIG-002, SRC-MIG-015).
7. **Difference between `SPDD`, `SPAU` and `SPAU_ENH`?** Dictionary modifications during the conversion; repository modifications and notes after it; enhancement implementations after it.
8. **What is a pseudo comment like `CI_FLDEXT_OK[<note>]` for?** Accepting an analysed field extension finding, documenting the simplification note.
9. **Why does code that relied on implicit sort order break on HANA?** HANA does not guarantee row order without `ORDER BY`; binary searches and "first row" logic return wrong results.
10. **What do SQLM and SWLT add after the conversion?** Production runtime statistics and a prioritised worklist combining them with static findings.
11. **How does Readiness Check relate to the ATC analysis?** It gives an overall view including custom code from collected data; the detailed work list with scoping and quick fixes comes from the app (SRC-MIG-015).
12. **Do you fix clean core findings during the conversion?** Decide explicitly: readiness findings are mandatory; clean core findings are planned, often for objects touched anyway (SAP-CC-BROWNFIELD-001).
13. **What must be implemented in the checked ECC system?** RFC stubs for remote analysis and the recommended notes for the readiness checks (SAP Notes 2599695 and 2436688 per the sources).

## 24. Mastery checklist

- [ ] I can explain the four phases and name the tools in each.
- [ ] I can set up usage collection and defend the collection period.
- [ ] I can configure a remote readiness analysis on BTP or a central system.
- [ ] I can interpret each check category and choose fix, pseudo comment or deletion.
- [ ] I can explain `SPDD`, `SPAU` and `SPAU_ENH`.
- [ ] I can plan post-conversion performance tuning.
- [ ] I can separate readiness, performance and clean core work lists.

## 25. Related topics

- [Transition paths for developers](01-transition-paths-for-developers.md) (SAP-MIG-PATHS-001)
- [Simplification remediation patterns](03-simplification-remediation-patterns.md) (SAP-MIG-REMEDIATION-001)
- [From classic ABAP to ABAP Cloud over time](04-classic-to-abap-cloud-over-time.md) (SAP-MIG-ABAP-CLOUD-PATH-001)
- [Migration project plan and estimation](05-migration-project-plan-and-estimation.md) (SAP-MIG-PLAN-001)
- [AI in custom code migration](../18-AI-Engineering/05-ai-in-custom-code-migration.md) (SAP-AI-MIGRATION-001)
- [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [SQL performance analysis](../07-HANA-Performance/02-sql-performance-analysis.md) (SAP-HANA-SQL-ANALYSIS-001)

## 26. Official documentation and references

- SRC-MIG-002: *Custom Code Migration Guide for SAP S/4HANA 2025* (variants, app options, setup, notes).
- SRC-MIG-001: SAP blog on the custom code adaptation process (phases, checks, pseudo comments, tools).
- SRC-MIG-016: SAP blog on semi-automatic adaptation with quick fixes.
- SRC-MIG-012: SAP Learning on performing the custom code analysis (central check system).
- SRC-MIG-015: SAP blog on the enhanced custom code analysis in SAP Readiness Check.
- SRC-MIG-003, SRC-MIG-004: Simplification List 2025 and the Simplification Item Catalog.
- SRC-MIG-010: compatibility scope and the simplification item check.
- SRC-HANA-003: SQL Monitor guide. SRC-AI-010: SAP custom code migration agent.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for phases, variants, app options and check categories (SAP guide and SAP-authored blog); Medium for setup details that vary by release.
- Verified against: SRC-MIG-001, SRC-MIG-002, SRC-MIG-012, SRC-MIG-015, SRC-MIG-016.
- Not verified: contents of SAP Notes (restricted) beyond what the sources state about them; the current recommendation for when to choose the NO_FLE variant; whether `S4HANA_READINESS_REMOTE` is still delivered; the SQLM overhead figure for current releases; transport behaviour of SPDD/SPAU adjustments (general knowledge). No code was executed.
