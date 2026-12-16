---
id: SAP-ENH-RCA-001
title: Root Cause Analysis - Configuration versus Code, Standard SAP Issues, Where-Used Analysis and SAP Incident Preparation
domain: ENH
type: guide
difficulty: advanced
priority: P1
prerequisites:
  - SAP-ENH-DEBUGGER-001
related_topics:
  - SAP-ENH-CATALOGUE-001
  - SAP-ENH-FINDING-001
  - SAP-ENH-DEBUGGER-001
  - SAP-ENH-TRACES-001
  - SAP-ENH-DUMPS-LOGS-001
  - SAP-AI-ASSISTANTS-001
  - SAP-CC-ATC-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Not release-specific"
clean_core_status: not_applicable
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 5
tags: [root-cause-analysis, incident, sap-notes, snote, where-used, configuration-vs-code, standard-issue, support, troubleshooting]
aliases: [RCA, is it customizing or code, SAP incident, OSS message, SAP Note search, where-used list, impact analysis]
sources: [SRC-ENH-006, SRC-ENH-001, SRC-CC-006]
---

# Root Cause Analysis and SAP Incident Preparation

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced (the tools are simple; the judgment is not) |
| Estimated effort | 5 hours |
| Market relevance | High - senior developers and architects are judged on how fast they find the real cause |
| Future relevance | High; AI assistants speed up reading dumps and notes but not the reasoning |
| Clean Core relevance | Indirect: a clean core makes "is it SAP or us?" easier to answer, because custom code sits behind defined hooks |
| Products and releases | All |
| Deployment models | All; in public cloud the customer cannot change SAP code or implement notes, so incidents are the main route |

> **Expert judgment:** This guide is a method distilled from practice. It is labelled `expert_judgment` because no single SAP source prescribes it. Tool facts are cited where they come from a source.

## 1. Executive summary

Every defect report hides one of four causes: **data**, **configuration (Customizing)**, **custom code**, or **SAP code**. Most time is lost by guessing the category instead of testing it. The method:

1. **Reproduce** with exact data, user, channel and time.
2. **Locate** the point where the result becomes wrong (debugger, traces, dumps, logs).
3. **Classify**: is custom code on the path before that point? Does configuration drive the decision? Is the data itself inconsistent? Or does SAP code behave contrary to documentation?
4. **Prove** the classification with a controlled experiment (switch off the custom implementation in test, change the Customizing in a sandbox, compare with a reference system).
5. **Act**: fix code, correct Customizing, repair data, or search SAP Notes and prepare an incident.

## 2. Learning objectives

1. Apply a five-step root cause method to a functional defect.
2. Distinguish configuration issues from code defects with evidence.
3. Search for and assess SAP Notes and Knowledge Base Articles.
4. Use where-used analysis for impact and cause analysis.
5. Prepare an SAP incident that SAP support can act on without back-and-forth.

## 3. Prerequisites

- [ABAP debugger in ADT](03-abap-debugger-in-adt.md) (SAP-ENH-DEBUGGER-001), [Runtime analysis and traces](04-runtime-analysis-and-traces.md) (SAP-ENH-TRACES-001), [Short dumps and logs](05-short-dumps-and-application-logs.md) (SAP-ENH-DUMPS-LOGS-001).

## 4. The four causes and their fingerprints

| Cause | Fingerprints | Typical proof |
| --- | --- | --- |
| Data | Only some documents or master data records affected; old documents created before a change; inconsistent status | Compare an affected and an unaffected record field by field; check change documents |
| Configuration | Behaviour differs by organisational unit, document type or client; changed recently in a transport; "it worked last month" with no code change | Customizing comparison across clients or systems; table change logs; try the alternative setting in a sandbox |
| Custom code | Custom frames in the call stack before the wrong value; behaviour differs between a system with and without the implementation | Deactivate the BAdI implementation or enhancement in test; debug the custom frame |
| SAP code | No custom code on the path, Customizing as documented, data consistent, behaviour contradicts SAP documentation | SAP Note search; reproduce in a system without custom code or in a standard reference client |

> **Recommended practice:** Before you blame SAP code, check the call stack for **any** custom frame on the path, including exits that ran earlier in the transaction and changed global data. In grown systems, a user exit that ran on the previous screen is a frequent hidden cause.

## 5. Step-by-step

### 5.1 Reproduce

Collect: document numbers, user (and roles), channel (SAP GUI, Fiori app with its ID, interface, job), time, system and client, and the exact message text with message class and number. Reproduce in a test system with the same data. If the defect does not reproduce there, compare transports, Customizing and support package level between the systems; that difference is your first suspect.

### 5.2 Locate

Use the cheapest tool that answers the question (SAP-ENH-TRACES-001):

- message raised: watchpoint on `sy-msgno` or a statement breakpoint on `MESSAGE` (SAP-ENH-DEBUGGER-001);
- wrong value in a field: watchpoint on the field;
- wrong data from a query: SQL trace and CDS data preview;
- process in another layer: ABAP Cross Trace (SRC-ENH-001);
- dump: call stack (SAP-ENH-DUMPS-LOGS-001).

### 5.3 Classify

Ask three questions at the located point:

1. **Which custom code ran before this point?** Enhancements, exits, BAdIs, implicit enhancements; list them from the call stack or a profiler trace.
2. **Which Customizing decided this branch?** Read the SAP code at the decision: which table or view entry was read (SQL trace shows it).
3. **Is the input data as expected?** Compare with a working document.

### 5.4 Prove

| Hypothesis | Experiment |
| --- | --- |
| Custom code | Deactivate the kernel BAdI implementation or enhancement implementation in a test system, or bypass the exit with a debugger jump in test only; re-run |
| Configuration | Change the setting in a sandbox client; compare with a reference client |
| Data | Create a new document with the same data in test; compare |
| SAP code | Reproduce without custom code (deactivated implementations) or in an SAP reference system if available |

### 5.5 Act

- **Custom code:** fix, add an ABAP Unit test that reproduces the defect, run ATC.
- **Configuration:** correct via transport with the functional owner; document the reason.
- **Data:** repair with the standard transaction or app, not with direct table updates.
- **SAP code:** SAP Note search (5.6), then incident (section 6).

### 5.6 Searching SAP Notes and Knowledge Base Articles

- Search the SAP support portal with: runtime error name, exception class, message class and number (for example `ME 083`), program and include of the termination point, transaction or app ID, and the release.
- Distinguish **SAP Notes** (corrections, often with correction instructions) from **Knowledge Base Articles** (explanations, workarounds, "how to").
- Check the note's validity: software component, release and support package ranges; prerequisite notes.
- Implement correction instructions with the Note Assistant (`SNOTE`) on-premise and in Private Edition; some corrections come as transport-based correction instructions (general knowledge). In public cloud, SAP delivers corrections; customers cannot implement notes.
- After implementation, check `SPAU` impact at the next upgrade: implemented notes are reset when the support package contains them.

> **Recommended practice:** When an SAP Note changes SAP code that your enhancement relies on, re-test the enhancement. The changelog for SAP objects helps assess impact for Level C code at upgrade time (SRC-CC-006).

## 6. Preparing an SAP incident

SAP support can work fastest when the incident contains:

| Element | Content |
| --- | --- |
| Component | The application component of the failing program or app. Dumps and the Fiori app's *About* information show the component (general knowledge); ADT and AMDP debugger issues use BC-DWB-AIE-TST, SAP GUI debugger BC-DWB-TOO-DBG (SRC-ENH-006) |
| Release and support package | From the dump's system environment or system status |
| Business impact | What is blocked, how many users or documents, deadlines (drives priority) |
| Steps to reproduce | Numbered, with document numbers, test user and data in a test system |
| Expected versus actual | Including message text, class and number |
| Evidence | Dump, traces, screenshots; for ADT issues the support information package (SRC-ENH-006) |
| Custom code statement | Which enhancements are on the path and that the error reproduces with them deactivated (or not) |
| SAP Notes checked | Numbers and why they do not apply |
| System access | Service connection opened and logon data provided through the secure area, not in the incident text |

> **SAP official:** For ADT and debugger problems, SAP's debugger team asks for the component, the ADT support information zip and the steps (SRC-ENH-006).

**Data protection:** remove or anonymise personal data in screenshots and dumps before attaching; provide test users rather than production users.

## 7. Where-used analysis

Where-used lists answer two different questions:

| Question | Use |
| --- | --- |
| Cause: who changes this field or calls this method? | Where-used of the method, function module, data element or table field in custom code; then debug the candidates |
| Impact: what breaks if I change or if SAP changes this object? | Where-used of the SAP object in custom code; combined with the changelog for SAP objects (SRC-CC-006) and ATC (see [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md), SAP-CC-ATC-001) |

In ADT, where-used is available from the context menu on any object (shortcut Ctrl+Shift+G, general knowledge); in SAP GUI from SE80 and the object editors. Where-used finds static references only; dynamic calls (`CALL METHOD (name)`, `CALL FUNCTION lv_name`, dynamic `SELECT FROM (table)`) are invisible to it. Search the source for string literals as a complement.

## 8. Diagram

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    R["Defect report"] --> RP["Reproduce: data, user,<br/>channel, system, time"]
    RP --> LO["Locate the wrong value<br/>(debugger, trace, dump)"]
    LO --> Q1{"Custom code on the<br/>path before it?"}
    Q1 -- yes --> P1["Deactivate in test;<br/>still wrong?"]
    P1 -- no --> FIXC["Fix custom code + unit test"]
    P1 -- yes --> Q2
    Q1 -- no --> Q2{"Customizing decides<br/>the branch?"}
    Q2 -- yes --> P2["Change in sandbox;<br/>behaviour follows?"]
    P2 -- yes --> FIXCFG["Correct Customizing"]
    P2 -- no --> Q3
    Q2 -- no --> Q3{"Data consistent?"}
    Q3 -- no --> FIXD["Repair data with<br/>standard tools"]
    Q3 -- yes --> SN["SAP Note / KBA search"]
    SN --> INC["Prepare SAP incident"]
```

## 9. Best practices

- Write down hypotheses and the experiment that would refute each, before debugging.
- Keep evidence (traces, dumps, logs) attached to the defect ticket.
- Separate the fix from the root cause: a workaround may be needed today; the root cause still needs a ticket.
- Use AI assistants to summarise long dumps or note texts, but verify every claim against the system; never paste production data or personal data into an external tool (see [AI coding assistants for SAP](../18-AI-Engineering/03-ai-coding-assistants-for-sap.md), SAP-AI-ASSISTANTS-001).

## 10. Common mistakes

| Mistake | Better |
| --- | --- |
| Opening an SAP incident before checking custom code on the path | Deactivate custom implementations in test first |
| "Fixing" an SAP bug with an implicit enhancement | Note search and incident; enhancement only as approved temporary workaround (Level D) |
| Implementing a note without checking validity and prerequisites | Read validity, prerequisites and side effects |
| Changing Customizing directly in production to test a theory | Sandbox client |
| Repairing data with `UPDATE` statements | Standard transactions or SAP-provided repair reports |

## 11. Exercises with reference solutions

**Exercise 1.** Pricing in sales orders is wrong only for sales organisation 2000, since last Monday. No transports of custom code since then. Where do you start?

*Solution:* Configuration is the prime suspect (organisational unit, recent date, no code change): check Customizing transports and table change logs for pricing since last Monday, and condition master data changes. Confirm by comparing with sales organisation 1000 in the pricing analysis of the order.

**Exercise 2.** A dump occurs in SAP code; the call stack shows an SAP BAdI call with your implementation two frames above. The implementation changes a changing parameter. What is your next step?

*Solution:* Deactivate the implementation in test and reproduce. If the dump disappears, it is custom code (likely an invalid value passed back). If it persists, search SAP Notes for the runtime error and termination point and prepare an incident stating that the error reproduces without the implementation.

## 12. Interview questions and answers

1. **How do you distinguish a configuration issue from a code defect?** Locate the point where the value becomes wrong, check whether custom code ran before it and which Customizing drives the branch, then prove with an experiment (deactivate code in test, change Customizing in sandbox).
2. **What makes a good SAP incident?** Correct component, release, business impact, reproducible steps with test data, evidence, statement on custom code, notes already checked, system access ready.
3. **SAP Note versus KBA?** A note typically contains a correction; a KBA explains or gives a workaround.
4. **Limit of where-used lists?** They do not find dynamic calls; complement with source search.
5. **Why is "it reproduces without our enhancements" valuable in an incident?** It removes the first question SAP support would ask and moves the incident to the application team.
6. **What do you do if a note conflicts with your enhancement?** Analyse the note's code change, adapt the enhancement in test, and record the dependency for the next upgrade.

## 13. Mastery checklist

- [ ] I can name the four causes and their fingerprints.
- [ ] I can design an experiment that proves a classification.
- [ ] I can assess an SAP Note's validity and side effects.
- [ ] I can write an incident that needs no follow-up questions.

## 14. Related topics

- [Enhancement techniques catalogue](01-enhancement-techniques-catalogue.md) (SAP-ENH-CATALOGUE-001)
- [Finding extension points and enhancement troubleshooting](02-finding-extension-points-and-troubleshooting.md) (SAP-ENH-FINDING-001)
- [ABAP debugger in ADT](03-abap-debugger-in-adt.md) (SAP-ENH-DEBUGGER-001)
- [Short dumps and application logs](05-short-dumps-and-application-logs.md) (SAP-ENH-DUMPS-LOGS-001)
- [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001)

## 15. Official documentation and references

- SRC-ENH-006: SAP debugger team blog with incident components and support information.
- SRC-ENH-001: troubleshooting tools for RAP apps.
- SRC-CC-006: changelog for SAP objects (impact analysis).

## 16. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. The method is expert judgment; incident components for ADT and debugger issues are from SRC-ENH-006.
- Verified against: SRC-ENH-001, SRC-ENH-006, SRC-CC-006.
- Not verified: how the Fiori *About* dialog shows the component in each release; ADT shortcut for where-used; transport-based correction instructions process details.
