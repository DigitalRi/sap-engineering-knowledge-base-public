---
id: SAP-MIG-PLAN-001
title: Custom Code Migration Project Plan and Estimation Model (Expert Judgment)
domain: MIG
type: guide
difficulty: advanced
priority: P1
prerequisites:
  - SAP-MIG-CUSTOM-CODE-001
related_topics:
  - SAP-MIG-PATHS-001
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-MIG-REMEDIATION-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
  - SAP-CC-BROWNFIELD-001
  - SAP-AI-MIGRATION-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
minimum_release: "Not release-specific"
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 4
tags: [migration, project-plan, estimation, effort-model, custom-code, conversion, rehearsal, risk, test-planning, sap-activate]
aliases: [custom code effort estimate, conversion plan, migration workplan, estimation worksheet]
sources: [SRC-MIG-001, SRC-MIG-002, SRC-MIG-015, SRC-MIG-016, SRC-AI-010]
---

# Custom Code Migration Project Plan and Estimation Model

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 4 hours |
| Market relevance | High - architects and leads are asked for estimates before any system exists |
| Future relevance | Medium-high; the same model serves S/4HANA upgrades and clean core programmes |
| Clean Core relevance | The plan decides how much clean core work rides along with the conversion |
| Products and releases | Any ECC to S/4HANA conversion or S/4HANA upgrade |
| Deployment models | Conversion targets on-premise and Private Edition |

> **Expert judgment:** Everything in this guide is a planning method, not SAP guidance. SAP describes the tools and phases (SRC-MIG-001, SRC-MIG-002); the plan structure, effort categories and all example numbers are illustrative assumptions to be replaced by your own calibration. **No figure here is an industry benchmark.**

## 1. Executive summary

A defensible custom code estimate has four properties:

1. It is **based on tool output** (scoped ATC findings by category and object type), not on object counts.
2. It separates **must** (readiness), **should** (performance) and **could** (clean core) work.
3. It uses **unit efforts calibrated on a sample** of your own code, not borrowed numbers.
4. It shows **assumptions and contingency** explicitly.

The plan follows the four phases of custom code migration (scoping, analysis, adaptation, tuning; SRC-MIG-001), embedded in the conversion project's rehearsals.

## 2. Learning objectives

1. Build a custom code workplan aligned with the conversion timeline.
2. Build an estimate from scoped findings with calibrated unit efforts.
3. Identify the main schedule risks and mitigations.
4. Communicate an estimate with assumptions and ranges.

## 3. Prerequisites

[Custom code migration process](02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001) and [Simplification remediation patterns](03-simplification-remediation-patterns.md) (SAP-MIG-REMEDIATION-001).

## 4. Workplan

| Phase (project) | Custom code activities | Output |
| --- | --- | --- |
| Discovery and business case | Start usage collection; Readiness Check custom code analysis (SRC-MIG-015); first ATC run on a sample | Order-of-magnitude estimate, fact sheet |
| Preparation | Set up check platform (Custom Code Migration app on BTP or S/4HANA, or central ATC; SRC-MIG-002); refresh simplification content | Working analysis environment |
| Scoping | Import usage, review unused objects with business owners, deletion transport | Scoped object list |
| Analysis and estimate | Full readiness analysis on the scope; categorise; calibrate unit efforts on a sample | Detailed estimate with ranges |
| Pre-conversion fixes (in ECC) | Database-independent fixes (sort order, field length handling, native SQL) | Smaller post-conversion work list |
| Sandbox conversion (rehearsal 1) | `SPDD`, `SPAU`, `SPAU_ENH`; mass quick fixes; manual fixes (SRC-MIG-016) | Adjustment transports, adapted code |
| Development and QA conversions (rehearsals 2..n) | Replay transports; fix remaining findings; unit and integration tests | Stable code base |
| Test phases | Regression by business process; interfaces with extended fields; period-end | Test sign-off |
| Production conversion | Replay; hypercare fixes | Go-live |
| Post go-live | `SQLM`/`SWLT` performance tuning (SRC-MIG-001); clean core roadmap start (SAP-MIG-ABAP-CLOUD-PATH-001) | Tuned system; remediation backlog |

```mermaid
%%{init: {"gantt": {"useWidth": 900}}}%%
gantt
    title Custom code migration: illustrative weeks
    dateFormat  X
    axisFormat  %s
    section Analysis
    Usage collection (runs throughout)   :a1, 0, 52
    Check platform and scoping           :a2, 4, 8
    Analysis and estimate                :a3, 8, 12
    section Adaptation
    Pre-conversion fixes in ECC          :b1, 12, 24
    Sandbox conversion and adaptation    :b2, 24, 32
    Dev/QA rehearsals and fixes          :b3, 32, 40
    section Test and go-live
    Regression and interface tests       :c1, 38, 46
    Production conversion and hypercare  :c2, 46, 50
    Performance tuning                   :c3, 48, 56
```

The timeline shows relative weeks for illustration, not a benchmark.

## 5. Estimation model

### 5.1 Structure

Effort for the readiness scope:

`E = sum over categories ( findings_c x unit_effort_c ) + objects_in_scope x object_overhead + test_effort + coordination + contingency`

| Element | Meaning | How to obtain |
| --- | --- | --- |
| Categories | Groups of findings with similar fix effort | From the readiness analysis: check, simplification family, quick fix available or not |
| `findings_c` | Number of findings in category c after scoping | Custom Code Migration app or ATC |
| `unit_effort_c` | Average effort per finding | Calibrate on a random sample of 30 to 50 findings per large category (sample size is a rule of thumb) |
| `object_overhead` | Per-object effort for opening, transport, unit test, review | Calibrate on the sample |
| `test_effort` | Developer support for regression and interface tests | From the test plan |
| `coordination` | Rehearsal replays, defect triage, documentation | Percentage, agreed with the project |
| `contingency` | Unknowns | Explicit percentage, reduced after each rehearsal |

### 5.2 Example categories (illustrative)

| Category | Typical content | Relative unit effort (illustrative) |
| --- | --- | --- |
| Quick fix, mechanical | Sort order, `VBUK`/`VBUP`, document category, `KONV` with quick fix (SRC-MIG-016) | Low |
| Accept with pseudo comment after analysis | Field extension findings that are safe | Low |
| Manual fix, local | Offset logic, local types, single table switch | Medium |
| Manual fix, semantic | Pricing logic, stock logic, finance aggregations | High |
| Redesign | Writes to replaced tables, compatibility scope functions, AFS-based code | Very high, estimate per object |
| Interfaces | Partner format changes for extended fields | Per interface, with partner effort |
| Enhancements and modifications | `SPAU`/`SPAU_ENH`, enhancement points | Per object |

> **Expert judgment:** The long tail drives the estimate. A few redesign objects can cost more than thousands of quick fixes. Estimate them individually and list them by name in the estimate.

### 5.3 Calibration procedure

1. Draw a random sample from each large category.
2. Fix the sample in a sandbox (or analyse it in detail if no sandbox exists yet), recording real effort.
3. Compute average and spread; use the spread to give a range, not a single number.
4. Re-calibrate after the first sandbox conversion; adjust contingency.

### 5.4 Worked example (fictional numbers)

| Category | Findings | Unit effort (h, fictional) | Effort (h) |
| --- | --- | --- | --- |
| Quick fix, mechanical | 2,000 | 0.1 | 200 |
| Pseudo comment after analysis | 800 | 0.1 | 80 |
| Manual fix, local | 600 | 0.75 | 450 |
| Manual fix, semantic | 120 | 4 | 480 |
| Redesign (listed objects) | 15 objects | estimated individually | 600 |
| Object overhead | 900 objects | 0.5 | 450 |
| Subtotal | | | 2,260 |
| Coordination 15 % (fictional) | | | 339 |
| Contingency 20 % (fictional) | | | 520 |
| **Total** | | | **about 3,100** |

All numbers in this table are invented to show the arithmetic. Do not reuse them.

### 5.5 Factors that change the estimate

| Factor | Direction |
| --- | --- |
| Aggressive, business-validated decommissioning | Lowers |
| Pre-conversion fixes in ECC | Shifts effort earlier, lowers risk in the conversion window |
| Availability of quick fixes and AI-assisted adaptation (SAP-AI-MIGRATION-001, SRC-AI-010) | Lowers mechanical effort; review effort remains |
| Poor documentation, no unit tests | Raises semantic and test effort |
| Many interfaces with external partners | Raises; partner dependencies drive schedule |
| Including clean core remediation in the same project | Raises; separate it as an optional work package |
| Retail or fashion specifics (AFS, season, article hierarchy) | Raises redesign share (SAP-MIG-REMEDIATION-001 section 4.12) |

## 6. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Usage data too short | Start collection at once; validate "unused" with business owners |
| Outdated simplification content | Refresh before each analysis run |
| Semantics changed by quick fixes | Review in batches; golden-result tests |
| Interface partners not ready for extended fields | Early communication; keep compatible formats until partners switch |
| Performance regressions after go-live | Plan tuning time; trace top reports in rehearsals |
| Scope creep with clean core work | Separate work lists and budgets |
| Key developers unavailable during rehearsals | Plan rehearsals with named people; document adjustments |

## 7. Best practices

- Present estimates as ranges with named assumptions.
- Track actuals per category from the first rehearsal and re-forecast.
- Keep a named list of redesign objects with owners.
- Use the same categories in the estimate, the backlog and the status report.

## 8. Common mistakes

| Mistake | Better |
| --- | --- |
| Estimating from object counts with a flat hours-per-object factor | Category-based estimate from findings |
| Copying unit efforts from another project | Calibrate on your own sample |
| No contingency for redesign objects | Estimate each individually with a range |
| Forgetting `SPAU_ENH` and enhancements | Include enhancements and modifications in scope |
| Planning only one rehearsal | Plan several; each reduces risk and calibrates the estimate |

## 9. Exercises with reference solutions

**Exercise 1.** A manager asks for "the hours per custom object" from a previous project. How do you respond?

*Solution:* Explain that effort depends on finding categories and redesign objects, not object counts; offer a category-based estimate from the readiness analysis with a calibrated sample and a range.

**Exercise 2.** After the first sandbox conversion, manual semantic fixes took twice the estimated unit effort. What do you do?

*Solution:* Re-calibrate the category with the actuals, update the forecast and contingency, check whether specific objects (for example pricing) drive the overrun, and consider moving more of them to redesign with individual estimates.

## 10. Interview questions and answers

1. **How do you estimate custom code adaptation?** From scoped findings by category, with unit efforts calibrated on a sample, plus object overhead, tests, coordination and explicit contingency.
2. **Why separate readiness, performance and clean core work?** Readiness is mandatory for go-live; the others are valuable but optional and should not threaten the timeline.
3. **What is the purpose of rehearsals for custom code?** Validate adjustments and fixes, calibrate effort and shorten the production conversion window.
4. **What drives estimate risk the most?** Redesign objects, interfaces with partners and semantic changes, not the mechanical findings.

## 11. Mastery checklist

- [ ] I can build a workplan aligned with conversion rehearsals.
- [ ] I can build a category-based estimate and calibrate it.
- [ ] I can present an estimate with ranges and assumptions.

## 12. Related topics

- [Transition paths for developers](01-transition-paths-for-developers.md) (SAP-MIG-PATHS-001)
- [Custom code migration process](02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001)
- [Simplification remediation patterns](03-simplification-remediation-patterns.md) (SAP-MIG-REMEDIATION-001)
- [From classic ABAP to ABAP Cloud over time](04-classic-to-abap-cloud-over-time.md) (SAP-MIG-ABAP-CLOUD-PATH-001)
- [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)

## 13. Official documentation and references

- SRC-MIG-001, SRC-MIG-002: SAP process description and guide (phases and tools the plan is built on).
- SRC-MIG-015: Readiness Check custom code analysis. SRC-MIG-016: quick fixes. SRC-AI-010: SAP custom code migration agent.

## 14. Verification

- Last verification date: 2026-12-15
- Confidence: Medium as a method; all numbers are fictional and must be calibrated.
- Verified against: tool and phase facts in SRC-MIG-001, SRC-MIG-002, SRC-MIG-015, SRC-MIG-016.
- Not verified: no SAP-published estimation benchmark was used; none should be inferred from this guide.
