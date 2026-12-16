---
id: SAP-MIG-REMEDIATION-001
title: Simplification Remediation Patterns - Field Length Extensions, SD Status and Pricing, MATDOC, Universal Journal, Business Partner and Retail Items
domain: MIG
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-MIG-CUSTOM-CODE-001
related_topics:
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-MIG-PATHS-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
  - SAP-MIG-PLAN-001
  - SAP-ENH-DUMPS-LOGS-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CC-WRAPPER-001
  - SAP-CDS-VDM-001
  - SAP-ABAP-SQL-001
  - SAP-RETAIL-LANDSCAPE-001
  - SAP-AI-MIGRATION-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
minimum_release: "Target S/4HANA (patterns apply from 1511 onwards; amount field length extension from 1809 per SRC-MIG-011); reference release S/4HANA 2025 FPS02"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 14
tags: [migration, simplification-items, remediation, matnr, material-number-40, afle, field-length-extension, vbuk, vbup, vbtyp, konv, prcd-elements, matdoc, mseg, mkpf, acdoca, bseg, universal-journal, compatibility-views, business-partner, cvi, retail, fashion, season]
aliases: [MATNR 40, material number extension, amount field length extension, VBUK VBUP replacement, KONV PRCD_ELEMENTS, NSDM, MATDOC migration, ACDOCA, compatibility view, CVI, retail simplification items]
sources: [SRC-MIG-001, SRC-MIG-002, SRC-MIG-003, SRC-MIG-004, SRC-MIG-005, SRC-MIG-006, SRC-MIG-007, SRC-MIG-008, SRC-MIG-009, SRC-MIG-010, SRC-MIG-011, SRC-MIG-016]
---

# Simplification Remediation Patterns

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 14 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | Very high - these patterns account for most findings in a typical ECC conversion |
| Future relevance | High until the ECC installed base has converted; the thinking (data model change, compatibility layer, released successor) repeats in every upgrade |
| Clean Core relevance | Each pattern has a "make it work" fix (often Level C) and a "make it clean" fix (released CDS view or API, Level A or B) |
| Products and releases | Source SAP ERP 6.0; target S/4HANA on-premise or Private Edition; 2025 FPS02 Simplification List as reference (SRC-MIG-003) |
| Deployment models | ECC (pre-conversion fixes), on-premise, private cloud |

> **SAP official:** The Simplification List for each release is the inventory of changes between SAP ERP and S/4HANA. SAP recommends the Simplification Item Catalog on the support portal for the current, searchable version (SRC-MIG-003, SRC-MIG-004). This module explains the developer patterns behind the items that hit custom code most often. It is not a substitute for reading the item and its SAP Notes for your release.

## 1. Executive summary

Most custom code findings in an ECC conversion fall into a small number of families:

| Family | Change | Usual fix | Clean fix |
| --- | --- | --- | --- |
| Database behaviour | No implicit sort, native SQL, pool and cluster tables (SRC-MIG-001) | `ORDER BY`, rewrite native SQL | Sorted table types, ABAP SQL or CDS |
| Field length extensions | Material number 18 to 40 characters; amounts extended (AFLE); further fields such as season, theme, collection (SRC-MIG-002, SRC-MIG-006, SRC-MIG-011) | Remove offsets and fixed lengths, use the data elements | Same; no clean core impact |
| SD document status | `VBUK`/`VBUP` eliminated; status fields in header and item tables; document category longer (SRC-MIG-005) | Read status from `VBAK`/`VBAP`, `LIKP`/`LIPS`, `VBRK` | Released CDS views of the document |
| SD pricing | `KONV` replaced by `PRCD_ELEMENTS`; compatibility view (SRC-MIG-005, SRC-MIG-008) | Select from `PRCD_ELEMENTS` or the compatibility view | Released pricing element views or APIs |
| Inventory management | `MKPF`/`MSEG` and stock aggregates replaced by `MATDOC`; reads redirected (SRC-MIG-007) | Keep reads (redirected), remove writes, check performance | Released material document and stock views |
| Finance | Universal Journal `ACDOCA`; totals and index tables served by compatibility views (SRC-MIG-009) | Keep reads; remove writes | Released journal entry views |
| Business Partner | Customer and supplier master through Business Partner with CVI (SRC-MIG-003, SRC-MIG-004) | Replace batch input on old transactions | Business Partner APIs |
| Retired functions | Compatibility scope items with end of usage rights (SRC-MIG-010) | Plan replacement | Successor function |
| Retail and fashion | Retail chapter of the Simplification List (season, segmentation, article hierarchy, fashion, store) (SRC-MIG-003) | Item by item | Item by item |

Two habits avoid most rework:

1. **Fix to the successor, not to the compatibility layer, where the code is touched anyway.** Compatibility views keep old reads running; they are a bridge, not a destination.
2. **Never write to a compatibility view or a replaced table.** Writes must go through SAP's business logic (BAPIs, released APIs, RAP BOs).

## 2. Learning objectives

1. Recognise the code patterns that break under each simplification family.
2. Apply the minimal fix and the clean fix for each pattern.
3. Explain compatibility views and redirects and their limits.
4. Handle extended fields in interfaces, files and fixed-length formats.
5. Identify retail and fashion simplification items that affect custom code.

## 3. Prerequisites

- [Custom code migration process](02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001).
- ABAP SQL (see [ABAP SQL](../02-Modern-ABAP/02-abap-sql.md), SAP-ABAP-SQL-001) and SD, MM and FI data model basics.

## 4. Conceptual explanation

### 4.1 Three kinds of change and three kinds of SAP response

| Kind of change | SAP response | Effect on custom code |
| --- | --- | --- |
| Table removed | Data moved to other tables; sometimes a compatibility view with the old name | Reads may still work; writes fail; joins and performance may change |
| Field extended | Domain or data element longer; database field longer | Truncation in fixed-length logic; interface and file format issues |
| Function replaced | Successor function; old one in compatibility scope or removed | Custom code calling old objects needs redesign |

**Compatibility views** keep the old name for reading. In Finance, the totals tables such as `GLT0` and `FAGLFLEXT` are replaced by views with the same names so that customer programs keep reading them (SRC-MIG-009). In inventory management, `SELECT` statements on the old tables are redirected by the database interface to CDS views that compute the data from `MATDOC` (SRC-MIG-007). For pricing, the CDS view `V_KONV` reads `PRCD_ELEMENTS` and presents it in the shape of `KONV` (SRC-MIG-008).

> **Technical restriction:** Compatibility views and redirects are read-only. Any `INSERT`, `UPDATE`, `MODIFY` or `DELETE` on the old tables in custom code must be redesigned.

### 4.2 Database behaviour on SAP HANA

From SAP's adaptation process description (SRC-MIG-001):

- `SELECT` without `ORDER BY` returns rows in no guaranteed order. Code that relies on order (binary search, "first row wins", `SELECT SINGLE` with non-unique conditions) must be made explicit. Example in [Custom code migration process](02-custom-code-migration-process.md) section 9.2.
- Native SQL written for the previous database (`EXEC SQL`, ADBC with database-specific syntax, hints) must be reviewed and usually rewritten in ABAP SQL or CDS.
- Pool tables are no longer supported (the Simplification List has an item *End of Support for Pool Tables*, SRC-MIG-003); pool and cluster tables are transformed into transparent tables, so code that read their physical containers or relied on their specific behaviour needs review.

### 4.3 Material number field length extension (MATNR 40)

What changes (SRC-MIG-006, SRC-MIG-003 item *Material Number Field Length Extension*):

- The material number field is extended from 18 to 40 characters in the data model. Existing data is not converted (except where material numbers were concatenated into longer keys).
- The extended length is **not active by default**. It is activated in client-dependent Customizing (transaction `FLETS` is named in the sources) and the output format is set in Customizing (`OMSL`) (SRC-MIG-006).
- Interfaces (BAPIs, IDocs, RFC function modules) keep the old 18-character field for compatibility and get an additional field or parameter, typically at the end of the structure; web services can support up to 60 characters (SRC-MIG-006).
- The S/4HANA readiness variant includes the *Field Extension* checks; SAP Note 2215424 is the material number simplification note named among the top items (SRC-MIG-001).

Code patterns that break:

| Pattern | Why it breaks |
| --- | --- |
| Offset and length on material numbers (`lv_matnr+0(18)`, `lv_key+10(18)`) | Cuts the value or reads the wrong part of a longer key |
| Fixed-length local types (`TYPE c LENGTH 18`) or own data elements of length 18 | Truncation on assignment |
| Concatenated keys built with fixed positions | Other fields shift when material numbers are longer |
| Flat files, fixed-width interfaces, IDoc segments without the long field | Partners receive cut values |
| `WRITE ... TO` with output lengths, screen fields, report layouts | Display truncated or misaligned |
| Conversions with own routines instead of the conversion exit | Wrong internal or external format |

> **Expert judgment:** Even if you never activate 40-character material numbers, fix offset and fixed-length logic. Activation is a Customizing decision that a future business requirement (for example harmonising article numbers across retail banners) can trigger, and the ATC findings stay until then.

### 4.4 Amount field length extension (AFLE)

From S/4HANA 1809, amount fields can be extended (the member article in SRC-MIG-011 describes the change from 13 to 23 digits before the decimal places with 2 decimals; verify for the specific domains). Like the material number extension, AFLE is not active by default; activation in `FLETS` is described as irreversible (SRC-MIG-011). The SAP Notes cited are 2628654, 2601956 and 2602659 (SRC-MIG-011). The readiness variant `S4HANA_READINESS_2025` includes extended amount checks, as well as stock and requirement quantity checks (SRC-MIG-002).

Patterns: the same as 4.3 (fixed lengths, offsets, flat files), plus arithmetic: intermediate fields, conversions to character, and overflow handling in custom calculations.

### 4.5 SD: document status, document category and index tables

From SAP Learning on the S/4HANA sales data model (SRC-MIG-005):

- **Status tables `VBUK` and `VBUP` are eliminated.** Header status fields moved to `VBAK` (sales documents), `LIKP` (deliveries) and `VBRK` (billing documents); item status fields to `VBAP` and `LIPS`.
- **Document category** changed from a 1-character field to a 4-character data element (`VBTYP` CHAR1 to `VBTYPL` CHAR4); code comparing with 1-character literals or constants must be checked.
- **SD index tables** `VAKPA`, `VAPMA`, `VLKPA`, `VLPMA`, `VRKPA`, `VRPMA` and the rebate index `VBOX` are no longer used (SAP Note 2200691 as cited in SRC-MIG-005); custom code reading them must select from the document tables or CDS views instead.
- SAP Note 2198647 is the SD data model simplification note (SRC-MIG-001).

Quick fixes exist for `VBUK`, `VBUP`, `VBFA` and the document category (SAP Note 2738251 via SRC-MIG-016).

> **Unverified:** Whether `VBUK`/`VBUP` still contain entries for document categories other than sales, delivery and billing in your release, and how customer appends on `VBUK`/`VBUP` are moved during the conversion. Read the simplification item *SD Simplified Data Models* (SRC-MIG-003) before remediating.

### 4.6 SD pricing: KONV to PRCD_ELEMENTS

From SRC-MIG-005 and SRC-MIG-008:

- Pricing conditions of documents are stored in the transparent table `PRCD_ELEMENTS` instead of the cluster table `KONV` (cluster tables are not supported).
- Several fields are longer, for example the condition counter `ZAEHK`, the rate `KBETR` and the base value `KAWRT`.
- `KONV` remains as a structure name in places where SAP code uses it to communicate pricing data; the CDS view `V_KONV` presents `PRCD_ELEMENTS` data in the `KONV` shape for reading.
- Pricing data must be accessed through a new access class; SAP Notes 2220005, 2267442 and 2267308 are cited (SRC-MIG-008).

> **Unverified:** A community report in SRC-MIG-008 mentions differences in value scaling between direct `PRCD_ELEMENTS` reads and the compatibility view. Compare results on test documents before switching a report from one to the other.

### 4.7 Inventory management: MATDOC

From SRC-MIG-007 and the simplification item *Data Model in Inventory Management (MM-IM)* (SRC-MIG-003):

- Material documents are stored in `MATDOC`, which holds header and item data in one table and is **insert-only**. The old document tables `MKPF` and `MSEG` and the stock aggregate tables are no longer written as before.
- **Hybrid tables** such as `MARD` keep their master data fields, while stock quantities are calculated from `MATDOC` (and the aggregated `MATDOC_EXTRACT`). A `SELECT` on the old table is redirected at the database interface to CDS views (proxy objects) that compute the stock (SRC-MIG-007).
- For master-data-only reads on `MARD`, a view such as `V_MARD_MD` avoids the stock calculation (SRC-MIG-007).
- SAP Note 2206980 is the inventory management data model note (SRC-MIG-001).

Patterns:

| Pattern | Effect | Fix |
| --- | --- | --- |
| `SELECT` on `MSEG`/`MKPF` | Redirected; works | Keep for now; move to `MATDOC` or released views when touched |
| `SELECT` on `MARD` for stock in a loop | Each read computes stock; much slower | Read once in bulk, or use the released stock views |
| `SELECT` on `MARD` for master data only | Unnecessary stock calculation | Master data view (`V_MARD_MD`) |
| `UPDATE`/`INSERT` on stock or document tables | Not possible | Post goods movements via BAPI or released API |
| Custom fields appended to `MSEG` | Must exist in `MATDOC` too | Check the conversion handling in the item's notes |

### 4.8 Finance: Universal Journal and compatibility views

- The Universal Journal `ACDOCA` combines general ledger, asset accounting, controlling, profitability analysis (CO-PA) and material ledger line items (SRC-MIG-009, SAP Learning).
- Totals tables such as `GLT0`, `FAGLFLEXT`, `FMGLFLEXT`, `PSGLFLEXT` and `JVGLFLEXT` are replaced by compatibility views with the same names so that customer programs keep reading them (SAP Note 2221298 as cited in SRC-MIG-009). Customer fields in `BSEG` and in the index tables are generated into these views (SRC-MIG-009).
- The open item and cleared item index tables (`BSIS`, `BSAS`, `BSID`, `BSAD`, `BSIK`, `BSAK`) are also served as compatibility views in S/4HANA (general knowledge; **Unverified** in the retrieved sources).
- `BSEG` remains the line item table of the FI document; SAP Note 1976487 is the Finance data model note (SRC-MIG-001), and quick fixes exist for some `BSEG` access patterns (SRC-MIG-016).

Patterns: reads on totals or index tables keep working through the views but compute from line items; aggregations in custom code over large periods should move to `ACDOCA`-based CDS views. Writes to totals or index tables must be removed.

### 4.9 Business Partner and customer-vendor integration (CVI)

- In S/4HANA, customers and suppliers are maintained as Business Partners; the classic tables (`KNA1`, `LFA1` and so on) remain and are synchronised through CVI (simplification item *Business Partner Approach*, SRC-MIG-003). SAP Note 2713963 is the CVI FAQ (SRC-MIG-004).
- The Simplification List has an item on *Batch Input for Customer Master/Supplier Master* (SRC-MIG-003): batch input on the old customer and supplier transactions must be replaced.
- Before the conversion, all customers and suppliers must be converted to Business Partners (CVI synchronisation); that is a functional workstream but often needs developer support for data cleansing and custom fields.

Patterns: reads on `KNA1`/`LFA1` keep working; creation or change through old transactions, batch input or direct updates must move to Business Partner APIs (BAPIs or released APIs; verify the specific API for your release); custom fields on customer and supplier must be mapped to the Business Partner.

### 4.10 Removed and compatibility scope functions

The **compatibility scope** allows some ERP functions to run in S/4HANA for a limited time. According to an SAP article, usage rights for most compatibility scope items ended on 31 December 2025, with some items (for example in LE transportation, customer service and PP-PI) extended to 31 December 2030 (SRC-MIG-010, SAP Note 2269324). Custom code built on such functions (for example classic credit management, SD rebates replaced by settlement management, SRC-MIG-004) needs a replacement plan, not just a technical fix.

> **Release note:** Compatibility scope dates are commercial and contractual statements and change rarely but do change; check SAP Note 2269324 and the current SAP communication for your contract.

### 4.11 Material master: storage location MRP

Storage location MRP (MRP 4 view) is not available in S/4HANA; MRP areas replace it (SRC-MIG-006, SAP Note 2227579 cited in SRC-MIG-001). Custom code reading storage location MRP fields or relying on the logic needs redesign with MRP areas.

### 4.12 Retail and fashion items

The 2025 FPS02 Simplification List contains a retail chapter and a fashion item. Titles relevant for custom code include (SRC-MIG-003, titles only; read each item for content):

| Area | Items (titles) | Typical custom code impact (expert judgment) |
| --- | --- | --- |
| Field lengths | *Season Field Length Extension*, *Segment Field Length Extension*, *Conversion of Season Master Data to 1809* | Same patterns as 4.3; the readiness variant includes season, theme and collection field checks (SRC-MIG-002) |
| Fashion | *New fashion solution*, *Fashion Functionality*, *Fashion Season Conversion (from ERP)*, *Fashion Contract Disablement*, *SAP AFS Integration*, *Season Active in Inventory Management* | AFS-based custom code has no direct equivalent; redesign on the S/4HANA fashion data model |
| Articles | *Generic Article Harmonization*, *Article Hierarchy*, *Article Discontinuation*, *Retail Short Text Replacement*, *BAdI for Article Reference Handling*, *Logistical Variant* | Custom code on generic articles, variants and hierarchy tables needs review |
| Sites and partners | *Business Partner in Site Master*, *Vendor Characteristic Values* | Site creation and supplier data through Business Partner |
| Settlement | *Subsequent Settlement - Vendor Rebate Arrangements* | Custom rebate logic moves to condition contracts (verify) |
| Planning and allocation | *Allocation Run*, *Prepack Allocation Planning*, *Seasonal Procurement*, *PO Planning Workbench*, *Markdown Plan*, *Bonus Buy*, *Replenishment*, *Retail Rapid Replenishment* | Enhancements in these processes need re-assessment per item |
| Store and POS | *SAP Retail Store*, *POS Outbound via Idoc WP_PLU*, *Retail Power Lists*, *Retail Information System* | Store-facing custom developments and reports |
| Accounting | *Retail Ledger / Profit Center Analytics*, *Retail Method of Accounting*, *Valuation in Retail* | Custom valuation reports |
| General | *Retail Business Function Harmonization*, *Retail Obsolete Transactions* | Custom code calling obsolete transactions |

> **Unverified:** The required actions of each retail item were not retrieved for this module; only titles were read from the list's table of contents. Treat the table as a checklist for reading, not as guidance. For the product landscape, see [Retail and fashion product landscape](../12-IBP-Retail-Fashion/01-retail-fashion-product-landscape.md) (SAP-RETAIL-LANDSCAPE-001).

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    C["Custom SELECT on MARD"] --> DBI["ABAP database interface"]
    DBI -->|redirect| PV["CDS proxy view<br/>(stock from MATDOC + extract)"]
    PV --> MD[("MATDOC /<br/>MATDOC_EXTRACT")]
    PV --> MARD[("MARD master data")]
    C2["Custom SELECT on FAGLFLEXT"] --> CV["Compatibility view<br/>same name"]
    CV --> ACD[("ACDOCA")]
    C3["Custom SELECT on V_KONV"] --> VK["CDS view in KONV shape"]
    VK --> PE[("PRCD_ELEMENTS")]
    W["Custom UPDATE on MARD stock"] -.->|not possible| X["Must use goods<br/>movement API"]
```

The cost of compatibility is computation at read time. A report that read pre-aggregated totals in ERP now triggers an aggregation over line items. On SAP HANA this is often fast, but not always; a report that reads stock per material in a loop of 100,000 materials will be slower than before.

## 6. Business use cases

- **Stock availability report for stores** reading `MARD` per article: works after conversion, slow; rewritten to read stock in bulk from a released view.
- **Sales order status interface** reading `VBUK`: fails; rewritten to read `VBAK` status fields.
- **Pricing audit report** on `KONV`: rewritten on `PRCD_ELEMENTS`, values compared on test documents.
- **Supplier onboarding batch input** on old supplier transactions: replaced with Business Partner APIs.

## 7. Technical use cases

- Pre-conversion clean-up of fixed-length material number logic in ECC.
- Mass quick fixes for `VBUK`/`VBUP`/`KONV`/document category (SRC-MIG-016).
- Interface redesign for long material numbers and extended amounts with partners.
- Performance re-tuning of reports on compatibility views.

## 8. Step-by-step: remediating one finding

1. Read the finding: check, SAP object, simplification item and note.
2. Read the item in the Simplification Item Catalog (SRC-MIG-004) and its custom code note.
3. Decide: delete (unused), minimal fix, or clean fix (if the object is changed anyway and a released successor exists).
4. Apply the fix; prefer the quick fix where it is semantically correct (SRC-MIG-016).
5. Compare results old versus new on test data (row counts, sums, sort order).
6. Check performance if the fix reads a compatibility view in a loop.
7. Document pseudo comments with the note number when accepting a finding.

## 9. Code examples

All examples are illustrative before/after pairs. Field names follow the cited sources where given; verify every field in your system.

### 9.1 SD status: VBUK to VBAK

| Attribute | Value |
| --- | --- |
| SAP product | SAP ERP 6.0 (before), SAP S/4HANA (after) |
| Target release | S/4HANA 1511 or later |
| ABAP language version | Standard ABAP |
| Deployment model | ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | SAP tables `VBUK` (ERP), `VBAK` (S/4HANA); status fields such as `GBSTK` (overall status) |
| Required released APIs | None in the minimal fix; a released sales order CDS view for the clean fix (verify its name and fields) |
| Clean Core | Minimal fix: Level C (direct read of SAP table) |
| Known limitations | Covers sales documents only; deliveries use `LIKP`, billing documents `VBRK` (SRC-MIG-005) |
| Verification | Illustrative or pseudocode |

```abap
" Before (ERP): status from VBUK - fails in S/4HANA
SELECT vbeln, gbstk FROM vbuk
  WHERE vbeln IN @lt_orders
  INTO TABLE @DATA(lt_status_old).

" After (S/4HANA, minimal fix): status fields are in the header table
SELECT vbeln, gbstk FROM vbak
  WHERE vbeln IN @lt_orders
  INTO TABLE @DATA(lt_status).

" Document category: compare with constants of the new 4-character type,
" never with 1-character literals copied from old code.
```

### 9.2 Pricing: KONV to PRCD_ELEMENTS

| Attribute | Value |
| --- | --- |
| SAP product | SAP ERP 6.0 (before), SAP S/4HANA (after) |
| Target release | S/4HANA 1511 or later |
| ABAP language version | Standard ABAP |
| Deployment model | ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | SAP tables `KONV` (ERP), `PRCD_ELEMENTS` (S/4HANA); fields `KNUMV`, `KPOSN`, `KSCHL`, `KWERT` |
| Required released APIs | None in the minimal fix |
| Clean Core | Level C (internal table) |
| Known limitations | Field lengths differ (`ZAEHK`, `KBETR`, `KAWRT` are longer, SRC-MIG-005); check that the selected fields exist with these names in `PRCD_ELEMENTS` in your release |
| Verification | Illustrative or pseudocode |

```abap
" Before (ERP): cluster table KONV
SELECT knumv, kposn, kschl, kwert FROM konv
  WHERE knumv = @lv_knumv
  INTO TABLE @DATA(lt_cond_old).

" After (S/4HANA): transparent table PRCD_ELEMENTS
SELECT knumv, kposn, kschl, kwert FROM prcd_elements
  WHERE knumv = @lv_knumv
  INTO TABLE @DATA(lt_cond).

" Local types typed on KONV fields with fixed lengths must be retyped,
" because several fields are longer in S/4HANA.
```

### 9.3 Material number: removing offset logic

| Attribute | Value |
| --- | --- |
| SAP product | SAP ERP 6.0 and SAP S/4HANA |
| Target release | Any (fix can be applied in ECC before conversion) |
| ABAP language version | Standard ABAP |
| Deployment model | ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom structure for a label key; SAP data element `MATNR` |
| Required released APIs | None |
| Clean Core | Not affected |
| Known limitations | The file format change must be agreed with the receiving partner |
| Verification | Illustrative or pseudocode |

```abap
" Before: fixed positions, 18-character material number assumed
DATA lv_key TYPE c LENGTH 30.
lv_key       = lv_plant.            " positions 1-4
lv_key+4(18) = lv_matnr.            " truncates a 40-character number
lv_key+22(8) = lv_batch_suffix.

" After: structured key typed with SAP data elements, no offsets
TYPES: BEGIN OF ty_label_key,
         plant  TYPE werks_d,
         matnr  TYPE matnr,          " follows the (extended) domain length
         suffix TYPE c LENGTH 8,
       END OF ty_label_key.
DATA(ls_key) = VALUE ty_label_key( plant  = lv_plant
                                   matnr  = lv_matnr
                                   suffix = lv_batch_suffix ).

" For a delimited file, build the line from fields, not from positions
DATA(lv_line) = |{ ls_key-plant };{ ls_key-matnr };{ ls_key-suffix }|.
```

### 9.4 Stock: avoiding per-item reads on a redirected table

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | S/4HANA 1511 or later |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | SAP table `MARD` (redirected for stock fields, SRC-MIG-007), field `LABST` (unrestricted stock) |
| Required released APIs | None in this fix; released stock views for the clean fix (verify names) |
| Clean Core | Level C |
| Known limitations | Shows the access pattern; measure with SQL trace before and after |
| Verification | Illustrative or pseudocode |

```abap
" Before: one redirected stock calculation per article and store
LOOP AT lt_articles INTO DATA(ls_art).
  SELECT SINGLE labst FROM mard
    WHERE matnr = @ls_art-matnr AND werks = @ls_art-werks AND lgort = @lv_lgort
    INTO @DATA(lv_stock).
  " ...
ENDLOOP.

" After: one set-based read for all articles
SELECT matnr, werks, lgort, labst FROM mard
  FOR ALL ENTRIES IN @lt_articles
  WHERE matnr = @lt_articles-matnr
    AND werks = @lt_articles-werks
    AND lgort = @lv_lgort
  INTO TABLE @DATA(lt_stock).
```

### 9.5 Totals: reading the Universal Journal instead of a compatibility view

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | S/4HANA 1610 or later (assumption; verify) |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | SAP table `ACDOCA` with fields `RLDNR`, `RBUKRS`, `GJAHR`, `RACCT`, `HSL`, `POPER` (verify field names); compatibility view `FAGLFLEXT` (SRC-MIG-009) |
| Required released APIs | For the clean fix, a released journal entry item CDS view (verify name) |
| Clean Core | Direct `ACDOCA` read is Level C; the released view would be Level A/B |
| Known limitations | Ledger, currency type and period logic must match the old report's semantics |
| Verification | Illustrative or pseudocode |

```abap
" Before: reads totals via the compatibility view (still works, computed)
SELECT racct, SUM( hslvt ) AS carry_forward FROM faglflext
  WHERE rldnr = '0L' AND rbukrs = @lv_bukrs AND ryear = @lv_gjahr
  GROUP BY racct
  INTO TABLE @DATA(lt_totals_old).

" After: aggregate directly from the Universal Journal line items
SELECT racct, SUM( hsl ) AS balance FROM acdoca
  WHERE rldnr = '0L' AND rbukrs = @lv_bukrs AND gjahr = @lv_gjahr
    AND poper <= @lv_period
  GROUP BY racct
  INTO TABLE @DATA(lt_totals).
```

## 10. Explanation of the code

- **9.1 and 9.2** are the patterns SAP's quick fixes automate (SRC-MIG-016). The minimal fix is a table name change; the real work is checking types (document category, longer pricing fields) and semantics.
- **9.3** removes the root cause: positions. Typing with SAP data elements follows the domain length after activation; a delimited format avoids positional parsing at the partner.
- **9.4** shows why redirected reads change performance: each `SELECT SINGLE` triggers a stock calculation. Set-based reads (or a CDS view with the aggregation) reduce the calls. Check `FOR ALL ENTRIES` with an empty driver table (it would read everything).
- **9.5** contrasts the compatibility read with a direct aggregation. The two are not automatically equivalent: carry-forward balances, period handling and currency fields differ, which is why such rewrites need business validation. Field names here are assumptions to verify.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    F["Finding on simplified object"] --> U{"Object used?"}
    U -- no --> DEL["Delete (deletion transport)"]
    U -- yes --> W{"Writes to replaced<br/>table or view?"}
    W -- yes --> API["Redesign: BAPI / released API /<br/>RAP BO (mandatory)"]
    W -- no --> T{"Object changed anyway<br/>and released successor exists?"}
    T -- yes --> CLEAN["Clean fix: released CDS view<br/>or API (Level A/B)"]
    T -- no --> MIN["Minimal fix: new table or<br/>compatibility read (Level C)"]
    MIN --> PERF{"Read in a loop or<br/>large aggregation?"}
    PERF -- yes --> SET["Set-based read,<br/>measure with SQL trace"]
    PERF -- no --> DONE["Test and document"]
    CLEAN --> DONE
    SET --> DONE
    API --> DONE
```

## 12. Best practices

- Fix field length issues in ECC before the conversion; they are database-independent and testable early.
- Use SAP data elements for all types derived from SAP fields; never hard-code lengths.
- Compare old and new results on representative test data for every report rewritten from a compatibility view to a new table.
- Use released CDS views where the object is rewritten anyway; record the clean core level gained (see [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md), SAP-CC-BROWNFIELD-001).
- Wrap repeated accesses to internal tables (for example `ACDOCA` reads) in one class, so that the later switch to released views happens in one place (see [Wrapper pattern](../03-Clean-Core/04-wrapper-pattern.md), SAP-CC-WRAPPER-001).

## 13. Common mistakes

| Mistake | Better |
| --- | --- |
| Treating a redirected read as "no change needed" without measuring | SQL trace on the main reports |
| Writing to `MARD`, `MSEG` or totals tables in custom code | Goods movement or posting APIs |
| Replacing `VBUK` reads but forgetting deliveries and billing documents | `LIKP` and `VBRK` for their status fields (SRC-MIG-005) |
| Typing local variables with `LENGTH 18` | `TYPE matnr` |
| Not telling interface partners about long material numbers | Agree formats; use the additional long fields |
| Assuming compatibility scope functions keep running indefinitely | Plan replacement (SRC-MIG-010) |

## 14. Anti-patterns

- **Custom compatibility layers**: building own `Z` views with old table names to avoid touching code. It doubles the maintenance and hides the real data model.
- **Copying SAP's old tables** into custom tables to keep legacy logic alive.
- **Quick fix without review** for pricing and status logic where semantics changed.

## 15. Performance considerations

- Redirected and compatibility reads compute at read time; reports with many single reads degrade.
- Aggregations on `ACDOCA` are efficient on SAP HANA when they are pushed down (see [Code pushdown](../07-HANA-Performance/01-code-pushdown.md), SAP-HANA-PUSHDOWN-001).
- Plan a performance tuning phase with SQL Monitor after go-live (SAP-MIG-CUSTOM-CODE-001 section 4.9).

## 16. Security considerations

Rewritten reports must keep their authorization checks; moving from a table read to a CDS view can add access control (DCL) that changes which data a user sees. Test with business roles, not developer users.

## 17. Testing strategies

- Golden-result tests: run old report in ECC and new report in the converted system on the same copied data; compare.
- Interface tests with long material numbers and large amounts in a test client where the extensions are activated.
- Characterisation unit tests around complex pricing or status logic before refactoring.

## 18. Debugging and troubleshooting

| Symptom | Likely cause |
| --- | --- |
| `CONVT_NO_NUMBER` or truncated values in interfaces | Field length extension not handled (see [Short dumps and logs](../13-Enhancements-Debugging/05-short-dumps-and-application-logs.md), SAP-ENH-DUMPS-LOGS-001) |
| Report much slower after conversion | Redirected stock reads or compatibility views in loops |
| Status-based selections return nothing | Still reading `VBUK`/`VBUP` or comparing document category with old values |
| Pricing values differ slightly | Scaling or field length differences between `PRCD_ELEMENTS` and the compatibility view (SRC-MIG-008, unverified) |
| Syntax error on `UPDATE` of a stock table | Writes to replaced tables are not possible; redesign |

## 19. Alternatives and trade-offs

| Option | Gain | Cost |
| --- | --- | --- |
| Compatibility read | Fastest path to go-live | Performance risk, Level C, future rework |
| Direct read of the new table | Correct data model | Still Level C; semantics to validate |
| Released CDS view or API | Level A/B, upgrade-stable | View may lack fields; learning curve |
| Delete and use standard report or app | No custom code | Business change management |

## 20. Real-world enterprise scenarios

1. **Fashion retailer, season fields.** Readiness checks reported season, theme and collection field extension findings (SRC-MIG-002) in custom allocation reports with fixed-width files to a logistics partner; the team changed the file layout to delimited fields in ECC, months before conversion.
2. **Wholesale distributor, SD status.** About two hundred findings on `VBUK`/`VBUP` were mostly fixed with mass quick fixes; ten reports with document category logic needed manual review because they compared with 1-character constants.
3. **Store stock report.** A store replenishment report read `MARD` per article; after conversion the runtime grew sharply. A set-based read and later a released stock view restored the runtime.
4. **Finance reporting.** Custom balance reports on `FAGLFLEXT` worked unchanged through the compatibility view; the team rewrote only the slowest ones on `ACDOCA`-based views and validated against the old outputs.

## 21. Hands-on exercises

1. Search a code base (or a sample) for offsets on material numbers (`+0(18)`, `LENGTH 18`) and fix three occurrences.
2. Rewrite a `VBUK`-based selection for sales orders, deliveries and billing documents.
3. Trace a report reading `MARD` in S/4HANA with SQL trace and compare single reads with a set-based read.
4. Read three retail items from the Simplification Item Catalog and write down the required custom code action for each.

## 22. Exercises with reference solutions

**Exercise 1.** A custom report updates `MARD-LABST` after a manual correction. What do you do?

*Solution:* Writes to stock fields are not possible in S/4HANA (stock is derived from `MATDOC`). Redesign the process to post a goods movement (inventory difference posting) through the standard BAPI or released API; the stock follows from the material document.

**Exercise 2.** Why does a report that compares `VBTYP = 'C'` still compile but behave wrongly?

*Solution:* The document category is a 4-character type in S/4HANA (SRC-MIG-005). Depending on how values and constants are compared, comparisons with copied literals can fail or behave unexpectedly; use SAP's constants for document categories and test with each category.

**Exercise 3.** Your interface sends material numbers to a warehouse partner in a fixed 18-character field. The business plans to activate 40-character material numbers next year. What is the plan?

*Solution:* Agree a new format with the partner (longer or delimited field), implement it now in a version-switchable way, test in a client with the extension active, and switch before activation. For SAP interfaces (IDoc, BAPI), use the additional long fields (SRC-MIG-006).

**Exercise 4.** Which retail items would you read first for a fashion company converting from ECC with AFS?

*Solution:* *New fashion solution*, *SAP AFS Integration*, *Fashion Functionality*, *Fashion Season Conversion (from ERP)*, *Season Field Length Extension* and *Segment Field Length Extension* (titles from SRC-MIG-003), then article-related items.

## 23. Interview questions and answers

1. **What happened to VBUK and VBUP?** Eliminated; status fields moved to `VBAK`/`VBAP`, `LIKP`/`LIPS` and `VBRK` (SRC-MIG-005).
2. **What replaced KONV?** `PRCD_ELEMENTS`, with longer fields; `V_KONV` provides a read view in KONV shape (SRC-MIG-008).
3. **What is MATDOC?** The single insert-only material document table of S/4HANA inventory management; stock is derived from it (SRC-MIG-007).
4. **Why can a report on MARD be slower after conversion?** Reads of stock fields are redirected to CDS views computing stock from `MATDOC`.
5. **Is the 40-character material number active after conversion?** No, it is activated by Customizing; data is not converted (SRC-MIG-006).
6. **How do BAPIs handle long material numbers?** They keep the old field and add an additional long field or parameter (SRC-MIG-006).
7. **What is AFLE?** Amount field length extension, available from 1809, not active by default, activation described as irreversible (SRC-MIG-011).
8. **What are compatibility views in Finance?** Views with the old totals table names that compute from the Universal Journal (SRC-MIG-009).
9. **What is the Universal Journal?** `ACDOCA`, one line item table for GL, asset accounting, CO, CO-PA and material ledger.
10. **What changes for customer and supplier master?** Business Partner with CVI; batch input on old transactions must be replaced.
11. **What is the compatibility scope?** ERP functions allowed temporarily in S/4HANA; most usage rights ended at the end of 2025, some extended to 2030 (SRC-MIG-010).
12. **Minimal fix versus clean fix?** Minimal: make it run on the new model (often Level C). Clean: move to released views or APIs when the object is touched anyway.
13. **Which retail-specific field extensions do the 2025 readiness checks cover?** Season, theme and collection fields, besides material number, amounts and quantities (SRC-MIG-002).

## 24. Mastery checklist

- [ ] I can explain each simplification family and its typical fix.
- [ ] I can remove fixed-length and offset logic for extended fields.
- [ ] I can rewrite SD status and pricing reads.
- [ ] I can explain redirects and compatibility views and their performance impact.
- [ ] I can list the retail and fashion items to read for a retail conversion.

## 25. Related topics

- [Custom code migration process](02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001)
- [Transition paths for developers](01-transition-paths-for-developers.md) (SAP-MIG-PATHS-001)
- [From classic ABAP to ABAP Cloud over time](04-classic-to-abap-cloud-over-time.md) (SAP-MIG-ABAP-CLOUD-PATH-001)
- [Migration project plan and estimation](05-migration-project-plan-and-estimation.md) (SAP-MIG-PLAN-001)
- [VDM and released CDS views](../05-CDS/05-vdm-and-released-cds-views.md) (SAP-CDS-VDM-001)
- [AI in custom code migration](../18-AI-Engineering/05-ai-in-custom-code-migration.md) (SAP-AI-MIGRATION-001)
- [Retail and fashion product landscape](../12-IBP-Retail-Fashion/01-retail-fashion-product-landscape.md) (SAP-RETAIL-LANDSCAPE-001)

## 26. Official documentation and references

- SRC-MIG-003: Simplification List for SAP S/4HANA 2025 FPS02 (table of contents read); SRC-MIG-004: Simplification Item Catalog usage.
- SRC-MIG-005, SRC-MIG-006: SAP Learning on SD and material master simplifications.
- SRC-MIG-007: inventory management data model (NSDM).
- SRC-MIG-008: `V_KONV` and pricing data model.
- SRC-MIG-009: Finance compatibility views.
- SRC-MIG-010: compatibility scope dates. SRC-MIG-011: AFLE.
- SRC-MIG-001, SRC-MIG-002, SRC-MIG-016: process, variants and quick fixes.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the existence and direction of the data model changes; Medium for field-level details and for the retail items (titles only).
- Verified against: SRC-MIG-002, SRC-MIG-003 (table of contents), SRC-MIG-005, SRC-MIG-006, SRC-MIG-007, SRC-MIG-008, SRC-MIG-009, SRC-MIG-010, SRC-MIG-011, SRC-MIG-016.
- Not verified: index tables `BSIS` and related as compatibility views; field names of `ACDOCA` and `FAGLFLEXT` in example 9.5; exact field list of `PRCD_ELEMENTS`; behaviour of `VBUK`/`VBUP` for other document categories; required actions of retail items; AFLE target lengths per domain; names of released successor views and Business Partner APIs. No code was executed.
