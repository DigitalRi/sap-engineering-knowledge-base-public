---
id: SAP-MIG-ABAP-CLOUD-PATH-001
title: Moving from Classic ABAP to ABAP Cloud over Time - A Staged Roadmap after the S/4HANA Conversion
domain: MIG
type: guide
difficulty: advanced
priority: P1
prerequisites:
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-MIG-REMEDIATION-001
  - SAP-MIG-PATHS-001
  - SAP-MIG-PLAN-001
  - SAP-ENH-CATALOGUE-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-ATC-001
  - SAP-CLOUD-ONPREM-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-AI-MIGRATION-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
minimum_release: "ABAP Cloud on-stack in S/4HANA 2022 or later; clean core ATC variants per SAP recommendations (SRC-CC-002)"
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 4
tags: [migration, abap-cloud, clean-core, roadmap, technical-debt, wrapper, software-component, language-version, brownfield, remediation, governance]
aliases: [clean core transformation, ABAP Cloud adoption, brownfield to ABAP Cloud, technical debt reduction, from Standard ABAP to ABAP for Cloud Development]
sources: [SRC-CC-001, SRC-CC-002, SRC-CC-006, SRC-ENH-005, SRC-MIG-002]
---

# Moving from Classic ABAP to ABAP Cloud over Time

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 4 hours |
| Market relevance | High - most converted systems now face the question "what next with our classic code?" |
| Future relevance | High; SAP's extensibility direction for private cloud and on-premise is ABAP Cloud plus nominated classic APIs |
| Clean Core relevance | This is the clean core transformation viewed as a migration over several releases |
| Products and releases | S/4HANA 2022 or later on-premise and Private Edition |
| Deployment models | On-premise, private cloud (public cloud is ABAP Cloud only from the start) |

> **Expert judgment:** This guide proposes a staged roadmap based on SAP's level concept, ATC recommendations and on-stack ABAP Cloud. SAP describes the building blocks (SRC-CC-001, SRC-CC-002); the staging, sequencing and metrics are this knowledge base's recommendation. Detailed remediation tactics are in [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001), which this guide does not repeat.

## 1. Executive summary

A system conversion moves classic code to S/4HANA largely as it is: Standard ABAP, many Level C findings, some Level D. Rewriting everything in ABAP Cloud at once is neither affordable nor useful. A staged approach works:

| Stage | Goal | Done when |
| --- | --- | --- |
| 0. Converted | Code runs on S/4HANA | Readiness findings fixed (SAP-MIG-CUSTOM-CODE-001) |
| 1. Stop the bleeding | No new Level C/D without approval | Clean core ATC checks with baseline, blocking on new findings (SAP-CC-ATC-001) |
| 2. New code in ABAP Cloud | New development uses ABAP for Cloud Development | ABAP Cloud software component exists; developers trained; wrapper process in place |
| 3. Opportunistic remediation | Objects touched by projects are moved to a better level | Remediation rule in the definition of done |
| 4. Targeted remediation | Level D and high-risk C removed | Planned work packages per upgrade cycle |
| 5. Steady state | Upgrades with predictable effort | Level distribution stable; wrappers shrink as SAP releases APIs |

The key metric is the **level distribution over time** of custom objects, weighted by usage.

## 2. Learning objectives

1. Explain why a big-bang rewrite to ABAP Cloud is rarely justified.
2. Define the stages and exit criteria of a classic-to-ABAP-Cloud roadmap.
3. Set up rules for new code, wrappers and touched code.
4. Measure progress with level distribution and upgrade effort.

## 3. Prerequisites

- [Custom code migration process](02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001), [Clean Core Levels](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001).
- [Developer extensibility on-premise and private cloud](../04-ABAP-Cloud/03-developer-extensibility-on-premise-and-private-cloud.md) (SAP-CLOUD-ONPREM-001) for software components and language versions.

## 4. The stages in detail

### 4.1 Stage 0: converted

After conversion, run the clean core readiness analysis once (variant `ABAP_CLEAN_CORE_READINESS` or the development variant, per SRC-CC-002) to get the baseline level distribution. Do not mix it into the conversion's mandatory work unless objects are being changed anyway.

### 4.2 Stage 1: stop the bleeding

- Activate the clean core ATC checks in the development system with a **baseline** for existing findings, so that only new findings block (SRC-CC-002; SAP-CC-ATC-001).
- Establish an exemption process with an approver and an expiry date for unavoidable new Level C/D.
- Make the enhancement technique a review item: released BAdI first, classic BAdI second, enhancement points only by exception (see [Enhancement techniques catalogue](../13-Enhancements-Debugging/01-enhancement-techniques-catalogue.md), SAP-ENH-CATALOGUE-001).

### 4.3 Stage 2: new code in ABAP Cloud

- Create a software component with language version *ABAP for Cloud Development* for new development (SAP-CLOUD-ONPREM-001).
- New RAP applications, released BAdI implementations and new reports go there.
- Where a required SAP function has no released API, build a **wrapper** in Standard ABAP and release it for use in cloud development (C1), following [Wrapper pattern](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001). Keep a wrapper register and check it at every upgrade for SAP successors.
- Train developers in RAP, CDS view entities and released APIs; the learner path in this knowledge base covers them.

### 4.4 Stage 3: opportunistic remediation

The cheapest moment to improve an object is when a project changes it anyway, because testing is already planned. Add a rule to the definition of done, for example:

- an object changed by a project must not get a worse level;
- direct reads of SAP tables in changed code are replaced by released CDS views where they exist;
- enhancement points in changed areas are moved to BAdIs where possible.

> **Recommended practice:** Keep the rule modest. A rule that turns every small change into a rewrite is ignored within a quarter.

### 4.5 Stage 4: targeted remediation

Plan work packages for:

- **Level D**: modifications, enhancement points and sections, table writes; these break first at upgrades.
- **High-use Level C** objects whose internal SAP dependencies appear in the changelog for SAP objects (SRC-CC-006).
- **Dead code** that survived the conversion: run usage analysis again and delete.

Schedule them before each upgrade project, using the upgrade's own readiness analysis to prioritise.

### 4.6 Stage 5: steady state

Each upgrade, check wrappers for newly released SAP APIs and retire wrappers; track the level distribution; keep the ATC configuration current with SAP's recommendations (SRC-CC-002).

## 5. Diagram

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    S0["Stage 0<br/>Converted<br/>(classic, C/D)"] --> S1["Stage 1<br/>ATC baseline,<br/>block new C/D"]
    S1 --> S2["Stage 2<br/>New code in<br/>ABAP Cloud + wrappers"]
    S2 --> S3["Stage 3<br/>Improve what<br/>projects touch"]
    S3 --> S4["Stage 4<br/>Targeted D and<br/>risky C removal"]
    S4 --> S5["Stage 5<br/>Steady state,<br/>wrappers retire"]
    S5 -.->|each upgrade| S4
```

## 6. Code example: classic code calling new ABAP Cloud code

During the transition, classic code calls new ABAP Cloud components, not the other way round. Classic (Standard ABAP) code may call ABAP Cloud objects; ABAP Cloud code may only call released objects, which is why wrappers exist (SAP-CLOUD-ONPREM-001).

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA 2022 or later, on-premise or Private Edition |
| Target release | 2022+ |
| ABAP language version | Caller: Standard ABAP. Callee: ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example classic report `ZMM_LEGACY_PR_REPORT`; example ABAP Cloud class `ZCL_PR_PRIORITY_RULES` in an ABAP Cloud software component |
| Required released APIs | Inside `ZCL_PR_PRIORITY_RULES`: released CDS views only (not shown) |
| Clean Core | Callee Level A; caller keeps its own level |
| Known limitations | Shows the direction of calls; the callee's internals are omitted |
| Verification | Illustrative or pseudocode |

```abap
" ABAP Cloud class (language version: ABAP for Cloud Development)
CLASS zcl_pr_priority_rules DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_priority TYPE c LENGTH 1.
    METHODS priority_for
      IMPORTING iv_material        TYPE matnr
                iv_plant           TYPE werks_d
      RETURNING VALUE(rv_priority) TYPE ty_priority.
ENDCLASS.

" Classic report (Standard ABAP) delegates new logic to the ABAP Cloud class
REPORT zmm_legacy_pr_report.
" ... legacy selection logic stays for now ...
DATA(lo_rules) = NEW zcl_pr_priority_rules( ).
DATA(lv_prio)  = lo_rules->priority_for( iv_material = lv_matnr
                                         iv_plant    = lv_werks ).
```

> **Unverified:** Whether data elements `MATNR` and `WERKS_D` are released for ABAP Cloud in your release; if not, use released types or the types offered by released CDS views.

## 7. Best practices

- Measure the level distribution weighted by usage, not by object count; a Level D enhancement in order entry matters more than ten Level C reports nobody runs.
- Put new logic into ABAP Cloud classes and let classic code delegate to them; the classic shell shrinks over time.
- Keep wrappers thin and few; each wrapper is a promise to re-check at every upgrade.
- Re-run usage analysis yearly; dead code is the cheapest debt to remove.
- Use AI-assisted remediation where it is reliable, with review (see [AI in custom code migration](../18-AI-Engineering/05-ai-in-custom-code-migration.md), SAP-AI-MIGRATION-001).

## 8. Common mistakes

| Mistake | Better |
| --- | --- |
| "We will rewrite everything in ABAP Cloud next year" | Stage it; most value comes from stopping new debt and removing Level D |
| Wrapping every internal call | Wrap only what ABAP Cloud code needs; classic code can stay classic |
| ATC clean core checks without baseline | Developers face thousands of old findings and ignore the checks |
| No exemption expiry | Exemptions become permanent |
| Measuring only object counts | Weight by usage and upgrade risk |

## 9. Exercises with reference solutions

**Exercise 1.** A team wants to implement a new purchasing validation. A released BAdI exists but lacks one field available only in an internal SAP table. What do you recommend?

*Solution:* Implement the released BAdI in ABAP Cloud; read the missing field through a released CDS view if one exists, otherwise through a wrapper in Standard ABAP released for cloud development (SAP-CC-WRAPPER-001). Record the wrapper in the register.

**Exercise 2.** How do you prioritise remediation before the next upgrade?

*Solution:* Run the upgrade readiness variant and check the changelog for SAP objects for Level C dependencies (SRC-CC-006); fix Level D and changelog hits in high-use objects first; delete unused objects.

## 10. Interview questions and answers

1. **Why not rewrite all classic code in ABAP Cloud after conversion?** Cost and risk without proportional benefit; a staged approach stops new debt and removes the riskiest old debt first.
2. **What is the first governance step after conversion?** Clean core ATC checks with a baseline, blocking only new findings.
3. **How does new ABAP Cloud code use SAP functions without released APIs?** Through wrappers in Standard ABAP released with C1 for cloud development.
4. **How do you measure progress?** Level distribution of used custom objects over time, number of wrappers and exemptions, and upgrade adaptation effort.
5. **Which direction of calls is natural during the transition?** Classic code calls ABAP Cloud code; ABAP Cloud code calls only released objects and wrappers.

## 11. Mastery checklist

- [ ] I can describe the six stages and their exit criteria.
- [ ] I can write a definition-of-done rule for touched objects.
- [ ] I can explain the role and lifecycle of wrappers in the roadmap.
- [ ] I can define metrics for the transformation.

## 12. Related topics

- [Custom code migration process](02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001)
- [Simplification remediation patterns](03-simplification-remediation-patterns.md) (SAP-MIG-REMEDIATION-001)
- [Migration project plan and estimation](05-migration-project-plan-and-estimation.md) (SAP-MIG-PLAN-001)
- [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [Wrapper pattern](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001)

## 13. Official documentation and references

- SRC-CC-001: clean core level concept; SRC-CC-002: ATC recommendations (baseline, variants); SRC-CC-006: changelog for SAP objects.
- SRC-ENH-005: released extension content on the SAP Business Accelerator Hub.
- SRC-MIG-002: Custom Code Migration Guide (readiness analysis reused at upgrades).

## 14. Verification

- Last verification date: 2026-12-15
- Confidence: Medium; the building blocks are SAP-documented, the staging is expert judgment.
- Verified against: SRC-CC-001, SRC-CC-002, SRC-CC-006 (through the linked clean core modules).
- Not verified: release state of `MATNR` and `WERKS_D` for ABAP Cloud; any SAP-published maturity model matching these stages. No code was executed.
