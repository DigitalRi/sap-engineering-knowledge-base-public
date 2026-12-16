---
id: SAP-CC-BROWNFIELD-001
title: Clean core brownfield remediation
domain: CC
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-CC-LEVELS-001
  - SAP-CC-ATC-001
related_topics:
  - SAP-CC-LEVELS-001
  - SAP-CC-ATC-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-CHEATSHEET-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-ENH-CATALOGUE-001
  - SAP-SWE-REFACTOR-001
  - SAP-MIG-PATHS-001
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-MIG-REMEDIATION-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
  - SAP-MIG-PLAN-001
  - SAP-PATTERN-EXTENSION-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
minimum_release: "Assessment: any release via remote ATC; ABAP Cloud targets need S/4HANA 2022+"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 8
tags: [clean-core, brownfield, remediation, technical-debt, custom-code, assessment, prioritisation, retail, purchasing]
aliases: [get clean, custom code remediation, clean core transformation, technical debt reduction]
sources: [SRC-CC-001, SRC-CC-002, SRC-CC-004, SRC-CC-005, SRC-CC-006, SRC-CC-007, SRC-CC-008, SRC-CC-009, SRC-CC-015, SRC-CC-020]
---

# Clean core brownfield remediation

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours to learn; real programmes run for several release cycles |
| Market relevance | High - most S/4HANA customers converted from ECC carry large classic code bases |
| Future relevance | High - SAP's dashboards and upgrade cadence make remediation an ongoing activity |
| Clean Core relevance | Moving existing objects from Level D and C to B and A |
| Products and releases | ECC (assessment before conversion), S/4HANA on-premise and private cloud (remediation) |
| Deployment models | ECC, on-premise, private cloud |

## 1. Executive summary

SAP frames clean core as "get clean, stay clean": stay clean with governance for new work, get clean by working down existing custom code at your own pace (SRC-CC-001, SRC-CC-009). The level concept makes this practical: instead of rewriting all classic code in ABAP Cloud, you remove **Level D** debt first, turn **Level C** into **B** where classic APIs exist, and rebuild in **Level A** only where the business case supports it.

A workable programme has five parts:

1. **Inventory and usage**: what exists, what is used.
2. **Assessment**: level per object from the clean core ATC checks.
3. **Prioritisation**: risk times value, not finding count.
4. **Remediation waves**: decommission, quick fixes, pattern-based rework, redesign.
5. **Tracking**: technical debt register and KPIs.

> **SAP official:** SAP's white paper describes a six-step path: start with the clean core concept and definition; create your clean core strategy; analyze existing custom code (brownfield only); adopt extension guidelines and methodologies; establish clean core governance and operations; build extensions (as summarised in SRC-CC-009 from SRC-CC-005).

## 2. Learning objectives

- Plan a custom code assessment for an S/4HANA or ECC system.
- Turn ATC findings into a level distribution and a remediation backlog.
- Prioritise remediation by upgrade risk, business criticality and effort.
- Apply standard remediation patterns per finding type.
- Run a technical debt register with KPIs.

## 3. Prerequisites

- [Clean Core Levels A to D](01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [ATC clean core governance](02-atc-clean-core-governance.md) (SAP-CC-ATC-001)

## 4. Conceptual explanation

### 4.1 Remediation is not migration

| Activity | Goal | Typical tool |
| --- | --- | --- |
| S/4HANA conversion custom code adaptation | Code runs on S/4HANA (simplification items) | Custom Code Migration app, SAP Readiness Check |
| Clean core remediation | Code depends less on SAP internals | Clean core ATC checks, Analyze Custom Code app (SRC-CC-008) |
| ABAP Cloud re-implementation | Code becomes Level A | ADT, RAP, released APIs |

A converted system can be fully S/4HANA-compatible and still be mostly Level C and D. The two efforts share tools and should share the backlog.

### 4.2 Decommission first

> **Expert judgment:** In most brownfield systems a large share of custom objects is unused. Deleting unused code is the cheapest remediation: it removes findings, test effort and upgrade risk at once. Measure usage over a full business cycle (including month-end, year-end and seasonal peaks in retail) before deleting.

Usage data sources: ABAP call monitor (SCMON) and usage procedure logging (UPL), and the usage data the custom code analysis tools can consume. (Exact set-up per release: see 17-Migration; **requires verification** for your release.)

### 4.3 Moving between levels

| From | To | Typical move | Effort |
| --- | --- | --- | --- |
| D (table write) | B | Replace with BAPI or other classic API | Medium |
| D (table write) | A | Replace with released RAP BO interface via EML in ABAP Cloud | Medium-High |
| D (implicit/explicit enhancement) | A or B | Move to released BAdI (A) or classic BAdI/exit (B) | Medium |
| D (modification) | A or B | Same as enhancement; or adopt standard | Medium-High |
| C (table read) | no finding / A | Use successor CDS view; quick fix where offered (SRC-CC-020) | Low |
| C (internal FM or class) | B | Switch to nominated classic API | Low-Medium |
| C | A | Rebuild consumer in ABAP Cloud, wrapper only for the gap | Medium-High |
| B | A | Rebuild in ABAP Cloud or side-by-side | High; only with business case |

> **Recommended practice:** Treat B as an acceptable end state for stable classic code. SAP explicitly describes Level B as clean (SRC-CC-001). Spend Level A rebuild effort where the code changes often or where Fiori/RAP brings business value.

## 5. Internal working: the assessment pipeline

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    INV["Object inventory<br/>(packages, namespaces)"] --> USE["Usage data<br/>(SCMON / UPL)"]
    INV --> ATC["Remote ATC<br/>clean core variant"]
    ATC --> LVL["Level per object<br/>(weakest link)"]
    USE --> PRI["Prioritisation matrix"]
    LVL --> PRI
    CRIT["Business criticality<br/>(process owners)"] --> PRI
    PRI --> BL["Remediation backlog<br/>+ tech debt register"]
    BL --> W["Waves per release"]
    W --> KPI["KPIs: Clean Core Share,<br/>Tech Debt Score, Level D count"]
```

- For ECC and S/4HANA below 2023, run ATC on SAP BTP with `ABAP_CLEAN_CORE_READINESS` (SRC-CC-002).
- For 2023 and 2025, use the clean core variant from a central ATC and the Analyze Custom Code app's filters by message, application component or object name to focus work, for example on all SQL writes to `VBAK` first (SRC-CC-002).
- Create the **baseline** at the start so new code is judged strictly while old code is worked down (SRC-CC-002).
- Import results into the RISE with SAP Methodology dashboard for Clean Core Share and Technical Debt Score (SRC-CC-007).

## 6. Business use cases

- Upgrade cadence: a retailer wants to move from multi-year upgrades to regular upgrades; Level D and changelog-sensitive Level C objects are the blockers.
- Cost reduction: fewer custom objects means less regression testing per release.
- Moving to SAP S/4HANA Cloud Private Edition under RISE: clean core KPIs are reported to SAP and management (SRC-CC-007).

## 7. Technical use cases

- Build a findings-to-backlog pipeline.
- Use quick fixes for mass replacement of simple table reads (SRC-CC-020).
- Identify wrappers to introduce so new ABAP Cloud work can start before remediation completes.

## 8. Step-by-step programme

1. **Scope:** list custom namespaces and packages; exclude SAP-delivered and partner objects (partners handle their own).
2. **Collect usage** over a representative period.
3. **Run the clean core ATC** remotely on all custom code; export results.
4. **Compute levels** per object (weakest link) and map to packages and application components.
5. **Interview process owners** for criticality of the top 100 used objects.
6. **Prioritise** with the matrix in section 9.
7. **Define waves** aligned with releases: wave 0 decommission, wave 1 quick fixes and table writes in critical processes, wave 2 enhancements and modifications, wave 3 selective Level A rebuilds.
8. **Set governance**: baseline, blocking for new code, exemption policy (SAP-CC-ATC-001).
9. **Track** in a technical debt register; report KPIs monthly.
10. **Before each upgrade**, load the changelog and fix hits first (SRC-CC-006).

## 9. Prioritisation

| Factor | Score 1 | Score 3 | Score 5 |
| --- | --- | --- | --- |
| Level | B | C | D |
| Usage | Rarely used | Monthly | Daily, high volume |
| Business criticality | Nice to have | Important | Order-to-cash, procure-to-pay, store replenishment |
| SAP change likelihood (expert judgment) | Stable framework | Moderate | Area SAP actively changes (pricing, ATP, purchasing documents) |
| Remediation effort (inverse) | High effort | Medium | Low (quick fix) |

**Priority = Level x Usage x Criticality x Change likelihood x Effort score.** Unused objects skip the matrix and go to decommission.

> **Expert judgment:** Multiply rather than add so that low-usage Level D objects do not crowd out high-usage Level C objects in critical processes. Calibrate the weights with one pilot wave.

## 10. Remediation patterns by finding

| Finding (SRC-CC-002) | Pattern | Retail/purchasing example |
| --- | --- | --- |
| Write to SAP table (error) | Replace with BAPI or released RAP BO interface | Custom report sets deletion flag on `EKPO` items: use the purchase order BAPI or released PO BO interface |
| "No API" object (error) | Use successor from ATC message | Obsolete article master function replaced by named successor |
| Modification | Move to BAdI or exit, or adopt standard; SD exits per SAP Notes 3589866/3679781 | Modified purchasing screen: move to subscreen BAdI |
| Not allowed enhancement (implicit/explicit) | Released BAdI (A) or classic BAdI (B) | Implicit enhancement in PO price determination: move to pricing BAdI or condition technique |
| Read SAP table (warning) | Successor CDS view, quick fix | `SELECT` on `MARA` for article type: `I_Product` |
| Internal API (warning) | Classic API, or wrapper with exemption | Internal FM for vendor data: classic API if nominated |
| Classic API (info) | Keep (B) | ALV output with nominated classic API |

## 11. Code example: remediating a purchasing report from C to no-finding classic code

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | 2022 or higher |
| ABAP language version | Standard ABAP (report stays classic) |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom report `ZR_OPEN_PO_BY_ARTICLE` |
| Required released APIs | `I_PurchaseOrderItemAPI01`, `I_PurchaseOrderAPI01` (verify release and fields) |
| Clean Core | Before: Level C (table reads). After: no *Usage of APIs* finding for the data access; output with a classic ALV API makes the report Level B |
| Known limitations | Field names and semantics of the released views (for example deletion indicator, open quantity) must be checked; released views may apply authorization checks the old report did not |
| Verification | Illustrative or pseudocode |

```abap
" BEFORE (Level C): direct reads of EKKO/EKPO
SELECT p~ebeln, p~ebelp, p~matnr, p~werks, p~menge
  FROM ekko AS k
  INNER JOIN ekpo AS p ON p~ebeln = k~ebeln
  WHERE p~matnr IN @s_matnr
    AND p~werks IN @s_werks
    AND p~loekz = @space
  INTO TABLE @DATA(lt_items).

" AFTER: same intent on released CDS views (verify names in ADT)
SELECT item~PurchaseOrder, item~PurchaseOrderItem, item~Material,
       item~Plant, item~OrderQuantity
  FROM I_PurchaseOrderItemAPI01 AS item
  WHERE item~Material IN @s_matnr
    AND item~Plant    IN @s_werks
    AND item~PurchasingDocumentDeletionCode = @space
  INTO TABLE @DATA(lt_items_cc).

" Output with SALV (classic API if nominated in your Cloudification Repository version)
cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_alv)
                        CHANGING  t_table      = lt_items_cc ).
lo_alv->display( ).
```

**Explanation.** The "after" version removes the Level C table reads without rewriting the report in RAP. Remaining dependency: the ALV API, which is Level B if nominated. The deletion indicator field name in the released view is written from memory and must be verified; the join to the header is no longer needed if the item view carries the needed fields. Re-test results: released views may filter or authorize differently.

## 12. Technical debt tracking

Register fields (one row per object or per exception):

| Field | Purpose |
| --- | --- |
| Object, package, owner team | Accountability |
| Current level and deciding finding | Why it is at this level |
| Target level | Agreed end state (B is acceptable) |
| Remediation pattern | From section 10 |
| Priority score | From section 9 |
| Wave / target release | Planning |
| Exemption ID and expiry | Link to ATC |
| Retirement trigger | For wrappers and C exceptions |
| Influence request | For missing APIs |

KPIs: Clean Core Share and Technical Debt Score from SAP Cloud ALM (SRC-CC-007), Level D count, open and expired exemptions, wrapper count, objects decommissioned per quarter.

## 13. Best practices

1. Decommission before remediating.
2. Baseline once, then block new debt (SRC-CC-002).
3. Fix Level D in critical, frequently changed areas first.
4. Use quick fixes for simple reads; review every change with tests (SRC-CC-020).
5. Accept B for stable classic code.
6. Combine remediation with business change: when a process is redesigned, rebuild its extensions at Level A.
7. Run the changelog check early before each upgrade (SRC-CC-006).

## 14. Common mistakes

| Mistake | Correction |
| --- | --- |
| Counting findings instead of objects | Use weakest-link levels per object |
| Rewriting everything in ABAP Cloud | Rebuild selectively; B is clean |
| Remediating unused code | Measure usage first |
| No process owner involvement | Criticality comes from the business |
| Baseline refreshed every quarter | Debt disappears from view; baseline once |

## 15. Anti-patterns

- **Big-bang clean core project** that freezes business change for a year.
- **Cosmetic remediation:** moving table reads into wrappers without reducing them, to change dashboard colours.
- **Zero-exemption policy** that forces developers to use pragmas or to avoid ATC.

## 16. Performance considerations

Replacing tuned table reads with released views can change performance in both directions. Compare SQL traces before and after for high-volume reports, for example store replenishment or season-end purchasing reports.

## 17. Security considerations

Released views bring access controls the old code may not have had. Users may suddenly see fewer rows; plan role adjustments and communicate them.

## 18. Testing strategies

- Golden-file comparison of report output before and after remediation on the same test data.
- ABAP Unit for refactored logic; test doubles for SAP dependencies behind interfaces.
- Business regression for critical processes per wave.

## 19. Alternatives and trade-offs

| Approach | Pros | Cons |
| --- | --- | --- |
| Remediate in place (D/C to B) | Fast, low risk | Stays classic |
| Rebuild in ABAP Cloud (to A) | Future-proof, Fiori/RAP | Effort, retraining |
| Move side-by-side | Decoupled lifecycle | Integration effort, extra platform |
| Replace with standard | Removes code | Process change |
| Accept and monitor (C with changelog) | Cheap | Ongoing upgrade risk |

## 20. Real-world enterprise scenarios

1. **Retail, generic articles (illustrative).** 9,000 custom objects; 35 percent unused over 13 months and decommissioned. Of the rest, 400 Level D objects, mostly direct updates to purchasing and article tables and implicit enhancements in purchase order processing. Wave 1 replaced table writes in replenishment with BAPI-based logic (D to B). Wave 2 moved enhancements to `ME_PROCESS_PO_CUST` and released BAdIs where available.
2. **Purchasing analytics (illustrative).** 120 ALV reports reading `EKKO`, `EKPO`, `EKBE`. Quick fixes covered simple reads; reports with history joins kept a narrow wrapper (C) because no released view covered the needed history fields in that release.
3. **IBP integration (illustrative).** Custom CDC extraction views on internal tables registered as Level C with retirement trigger "released extraction view available"; reviewed every upgrade.

All numbers in these scenarios are illustrative, not measurements.

## 21. Hands-on exercises

1. Export ATC results from a system you can access and compute the level distribution per package.
2. Score ten objects with the prioritisation matrix.
3. Remediate one report from table reads to released views in a sandbox and compare outputs.

## 22. Exercises with reference solutions

**Exercise 1.** An object is Level D because of one `UPDATE` on a custom-namespace table and a read of `MARA`. Is it really D?

*Solution:* Writes to **custom** tables are not findings; only SAP tables count. The `MARA` read makes it Level C. Check the finding details before planning work.

**Exercise 2.** The board wants "100 percent Level A in two years". Your advice?

*Solution:* Propose Level D to zero, Level C reduced to documented exceptions with changelog checks, B accepted for stable classic code, and A for new and frequently changed extensions. Show cost per level move.

## 23. Interview questions and answers

1. **How do you start a brownfield clean core assessment?** Inventory, usage data, remote ATC with clean core checks, levels per object, criticality from process owners.
2. **What do you fix first?** Unused code (delete), then Level D in critical and frequently changing areas.
3. **Is Level B an acceptable target?** Yes, SAP describes it as clean; rebuild to A where there is business value.
4. **How do you avoid new debt during remediation?** Baseline plus blocking mode for new code.
5. **How do you track progress?** Technical debt register; Clean Core Share and Technical Debt Score; Level D count; exemptions.
6. **How do you handle ECC before conversion?** Remote ATC from BTP with `ABAP_CLEAN_CORE_READINESS`; decommission and fix D before converting.
7. **What tools automate remediation?** Quick fixes for table reads; ATC filters in Analyze Custom Code to focus work.
8. **What is the role of the changelog?** Makes remaining Level C code safe to upgrade by flagging incompatible SAP changes in advance.

## 24. Mastery checklist

- [ ] I can design an assessment pipeline.
- [ ] I can prioritise with a matrix and defend weights.
- [ ] I know the remediation pattern per finding type.
- [ ] I can run a technical debt register and KPIs.

## 25. Related topics

- [Clean Core Levels A to D](01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [ATC clean core governance](02-atc-clean-core-governance.md) (SAP-CC-ATC-001)
- [Clean core decision trees](03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [Wrapper pattern](04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [Clean core cheat sheet](06-clean-core-cheat-sheet.md) (SAP-CC-CHEATSHEET-001)

## 26. Official documentation and references

- SRC-CC-005 white paper (six-step path), summarised in SRC-CC-009.
- SRC-CC-002 ATC recommendations (baseline, readiness variant, filters).
- SRC-CC-006 changelog; SRC-CC-007 RISE dashboard KPIs; SRC-CC-008 ATC on BTP.
- SRC-CC-015 SAP Cloud ALM for clean core adoption.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. Tooling facts are sourced; prioritisation and wave design are expert judgment.
- Verified against: SRC-CC-001, SRC-CC-002, SRC-CC-006, SRC-CC-007, SRC-CC-009.
- Not verified: field names of released purchase order views in the code example; usage data tooling details per release; all scenario numbers are illustrative.
