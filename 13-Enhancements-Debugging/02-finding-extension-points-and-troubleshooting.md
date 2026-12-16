---
id: SAP-ENH-FINDING-001
title: Finding Released BAdIs and Extension Points, and Investigating an Enhancement That Does Not Trigger
domain: ENH
type: guide
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-ENH-CATALOGUE-001
related_topics:
  - SAP-ENH-CATALOGUE-001
  - SAP-ENH-DEBUGGER-001
  - SAP-ENH-TRACES-001
  - SAP-ENH-RCA-001
  - SAP-CC-DECISIONS-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-TOOLING-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Released Objects tree and ABAP Cross Trace: ADT with S/4HANA 2020 or later (verify per feature). Classic techniques: any release."
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 5
tags: [enhancements, badi, released-objects, cross-trace, custom-logic, business-accelerator-hub, troubleshooting, enhancement-not-triggered]
aliases: [find BAdI, which BAdI is called, BAdI not triggered, exit not called, enhancement does not work]
sources: [SRC-ENH-001, SRC-ENH-002, SRC-ENH-003, SRC-ENH-004, SRC-ENH-005, SRC-ENH-006, SRC-ENH-007, SRC-ENH-008, SRC-ENH-011, SRC-CC-003]
---

# Finding Released BAdIs and Extension Points, and Investigating an Enhancement That Does Not Trigger

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 5 hours |
| Market relevance | High - "which BAdI do I use?" and "why does my BAdI not run?" are daily questions |
| Future relevance | High; the tools shift from SE18 searches to the Released Objects tree and ABAP Cross Trace |
| Clean Core relevance | Finding a released extension point first is what keeps an extension at Level A |
| Products and releases | S/4HANA (all editions) with ADT; ECC for the classic techniques |
| Deployment models | All; public cloud and BTP ABAP environment only see released objects |

## 1. Executive summary

Two questions, one toolkit:

1. **Where can I hook in?** Search released extension points first (Custom Logic app, ADT Released Objects tree, SAP Business Accelerator Hub), then observe the running process with the **ABAP Cross Trace** component for BAdI calls, and only then fall back to classic techniques such as statement breakpoints on `GET BADI` or `CALL CUSTOMER-FUNCTION`.
2. **Why does my enhancement not run?** Do not guess. First prove whether the code is reached at all (logpoint, cross trace, breakpoint at the SAP call). Then walk the chain: is it the right hook for this code path, is the implementation active and transported, do the filters match, is the switch on, does it run in another user, process or task?

## 2. Learning objectives

1. Find released BAdIs for a business object in ADT and on the SAP Business Accelerator Hub.
2. Identify which BAdIs a Fiori app actually calls by tracing it.
3. Find classic exits and BAdIs in a transaction with debugger techniques.
4. Apply a fixed investigation sequence when an enhancement does not trigger.

## 3. Prerequisites

- [Enhancement techniques catalogue](01-enhancement-techniques-catalogue.md) (SAP-ENH-CATALOGUE-001).
- Basic ADT and debugger use; see [ABAP debugger in ADT](03-abap-debugger-in-adt.md) (SAP-ENH-DEBUGGER-001).

## 4. Finding released extension points (Level A first)

| Where | What you see | Notes |
| --- | --- | --- |
| Fiori app *Custom Logic* (key user) | BAdIs released for key user extensibility, grouped by business context | If a BAdI is offered here, it is released and suitable for the restricted key user dialect |
| ADT Project Explorer, **Released Objects** | Released objects of the system by type; can be configured to group by application component (SRC-ENH-003) | Example path: `MM-PUR-REQ` > *Enhancements* > *Enhancement Spots* > `MM_PUR_S4_PR` > BAdI `MM_PUR_S4_PR_CHECK` |
| ADT object properties, *API State* | Release contract and state of a single object | Confirms whether a BAdI is released for cloud development |
| SAP Business Accelerator Hub | For S/4HANA Cloud: developer extensibility page lists released BAdIs, classes, interfaces, CDS views, behavior definitions and authorization objects; key user extensibility lists BAdIs and CDS views (SRC-ENH-005). BAdIs are also under *Explore > Categories > Business Add-Ins* (SRC-ENH-002) | Good for browsing before you have a system; check the release in your system |
| Cloudification Repository and its viewer | Release state and successors of SAP objects (SRC-CC-003) | Useful when replacing a classic object by its released successor |
| SAP Help for the application | Extensibility chapters often name the BAdIs per app | Verify the release |

> **Recommended practice:** Search by business object and application component, not by table name. Released objects rarely share names with the classic tables or BAdIs.

## 5. Observing which BAdIs a process calls

The most reliable way to find the right hook is to watch the process run.

### 5.1 ABAP Cross Trace (ADT)

ABAP Cross Trace records selected components of a request across layers (ABAP runtime, Gateway, SADL query engine, behavior runtime) (SRC-ENH-001). An SAP tutorial uses the component **ABAP-BAdIs > BAdI Calls** at trace level *(4) Verbose* to see which BAdI implementations run when a purchase requisition is changed in the Fiori app, and identifies an implementation of `IF_MM_PUR_S4_PR_MODIFY_ITEM~MODIFY_ITEM` that way (SRC-ENH-004).

Steps (from SRC-ENH-004, condensed):

1. In ADT, open the *ABAP Cross Trace* view and create a trace configuration for your user with the BAdI component.
2. Run the business transaction in the Fiori app.
3. Open the trace, filter for BAdI calls, and navigate to the BAdI definition or the implementation.

### 5.2 Classic techniques (SAP GUI transactions, older releases)

| Technique | How |
| --- | --- |
| Statement breakpoint | Debugger breakpoint at statement `GET BADI` or `CALL BADI`, or at `CALL CUSTOMER-FUNCTION`; every hit shows a BAdI or exit on the path (statement breakpoints, SRC-ENH-007) |
| Breakpoint in the exit handler | For classic BAdIs, a breakpoint in method `GET_INSTANCE` of `CL_EXITHANDLER` shows each classic BAdI name requested (general knowledge; **Unverified** for current releases) |
| Source search | Search the main program and its includes for `CALL CUSTOMER-FUNCTION`, `PERFORM userexit`, `GET BADI`, `ENHANCEMENT-POINT` |
| Package browsing | Enhancement spots and BAdI definitions usually sit in the application package; browse it in ADT or SE80 |
| Where-used | Where-used list of a BAdI interface shows callers and implementations |
| Runtime analysis | A profiler trace with full aggregation off lists the called BAdI methods (see [Runtime analysis and traces](04-runtime-analysis-and-traces.md), SAP-ENH-TRACES-001) |

> **Expert judgment:** In S/4HANA, the SAP GUI transaction and the Fiori app for the same document often run through different code. A classic BAdI found with ME21N is not necessarily called by the purchase order Fiori app, and the released BAdIs of a Fiori app are not necessarily called in SAP GUI. Trace the channel your users actually use.

## 6. Investigating an enhancement that does not trigger

### 6.1 Step 0: prove whether the code is reached

Before changing anything, find out whether SAP's call reaches your code. Options described by SAP's debugger team (SRC-ENH-006):

- a **dynamic logpoint** with a counter on the first line of your implementation (on-premise only, no code change; SRC-ENH-001, SRC-ENH-008);
- a breakpoint on the SAP line that calls the hook (`GET BADI`, `CALL BADI`, `CALL CUSTOMER-FUNCTION`);
- a profiler trace of the process;
- the ABAP Cross Trace BAdI component (5.1).

A forced dump is also mentioned as a last resort and is risky; never in production.

### 6.2 The checklist

Work through these in order; each step eliminates a class of causes.

| # | Question | How to check |
| --- | --- | --- |
| 1 | Is the breakpoint the problem, not the code? | Breakpoint in another user (RFC, OData, background), terminal-ID mode, *Skip all breakpoints* on, wrong system or client. See SAP-ENH-DEBUGGER-001 section 18 |
| 2 | Is it the right hook for this channel? | Trace the actual channel (Fiori app, SAP GUI, IDoc, BAPI, background job). Different channels call different hooks |
| 3 | Is the implementation active? | Kernel BAdI: enhancement implementation and BAdI implementation both active; classic BAdI: implementation activated in SE19; customer exit: CMOD project active; BTE: registered in Customizing for the right event, product and country |
| 4 | Is it in this system and client? | Transport imported? BTE registrations and other Customizing are client-dependent |
| 5 | Do the filters match? | Debug `GET BADI` in SAP code and compare the filter values passed with your implementation's filter condition |
| 6 | Is a switch off? | Implementation assigned to a switch whose business function is inactive (SRC-ENH-011) |
| 7 | Does another implementation win? | Single-use BAdI: only one runs; a default implementation or another active one may be selected |
| 8 | Is the hook called only under a condition? | Read the SAP code around the call: field changed, document type, processing mode, first call only |
| 9 | Does it run in another process? | Update task, background job, asynchronous RFC, or a Fiori draft handler; the breakpoint must be set for the right user and mode |
| 10 | Does it run but its result is lost? | Exception swallowed by SAP, changed a local copy, or a later step overwrites the value |

### 6.3 Flow diagram

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    S["Enhancement seems not to run"] --> P{"Proven reached?<br/>(logpoint, trace, SAP-side breakpoint)"}
    P -- yes --> L["Runs, but effect lost:<br/>swallowed exception, local copy,<br/>later overwrite"]
    P -- no --> H{"Right hook for<br/>this channel?"}
    H -- no --> T["Trace the real channel<br/>(Cross Trace BAdI component)"]
    H -- yes --> A{"Active, transported,<br/>right client?"}
    A -- no --> A1["Activate / import /<br/>register in Customizing"]
    A -- yes --> F{"Filters match?<br/>Switch on?"}
    F -- no --> F1["Fix filter condition<br/>or business function"]
    F -- yes --> W{"Single use and<br/>another impl. wins?"}
    W -- yes --> W1["Check default and<br/>other implementations"]
    W -- no --> C["Read SAP code around the call:<br/>conditions, update task, RFC, job"]
```

## 7. Code example: a temporary static logpoint

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or Private Edition |
| Target release | Any (statement `LOG-POINT` exists in Standard ABAP; availability in ABAP Cloud not verified) |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example checkpoint group `ZCHK_PR_BADI` (activated per user or server), example class `ZCL_PR_CHECK_DELIV_DATE` |
| Required released APIs | None |
| Clean Core | Not relevant for the technique itself; remove after analysis |
| Known limitations | Needs a code change and transport; prefer dynamic logpoints where available (SRC-ENH-008) |
| Verification | Illustrative or pseudocode |

```abap
METHOD if_mm_pur_s4_pr_check~check.
  " Temporary probe: inactive unless checkpoint group ZCHK_PR_BADI is activated
  LOG-POINT ID zchk_pr_badi
    SUBKEY 'PR_CHECK'
    FIELDS lines( purchaserequisitionitem_table ).
  " ... real logic ...
ENDMETHOD.
```

Static logpoints are written with the `LOG-POINT` statement and are controlled by a checkpoint group (SRC-ENH-001 mentions static logpoints via `LOG-POINT`; checkpoint group activation, usually transaction `SAAB`, is general knowledge). Dynamic logpoints achieve the same without changing code and are the better first choice on-premise.

## 8. Best practices

- Start every new requirement with the released extension point search; document the search result even when nothing is found, because the clean core board will ask.
- Keep a trace configuration for the BAdI component ready in ADT for each developer.
- When raising "the BAdI does not work" with a colleague or SAP, attach proof of whether the call is reached.
- Write down the filter values and switches your implementation depends on in its class documentation.

## 9. Common mistakes

| Mistake | Better |
| --- | --- |
| Searching SE18 for a name that "sounds right" | Trace the process and see which BAdIs are called |
| Concluding "BAdI not called" from a breakpoint that did not stop | Prove with a logpoint or cross trace; breakpoints can miss in RFC, OData or background users |
| Implementing a GUI-path BAdI for a Fiori requirement | Trace the Fiori app |
| Forgetting client-dependent Customizing (BTE registration) in the test client | Check the registration in each client |
| Leaving static logpoints and test breakpoints in transported code | Remove them, or use dynamic logpoints |

## 10. Hands-on exercises

1. In ADT, configure the Released Objects tree to group by application component and list the enhancement spots for one purchasing component.
2. Record an ABAP Cross Trace with the BAdI component while changing a purchase requisition in Fiori; list the BAdIs called.
3. In SAP GUI, set a statement breakpoint on `CALL CUSTOMER-FUNCTION` and run a sales order save; list the exits hit.

## 11. Exercises with reference solutions

**Exercise 1.** Your BAdI implementation runs when you test in SAP GUI but not when the same document is created through an OData service. Name two likely causes.

*Solution:* The OData channel uses a different code path and BAdI (step 2), or the breakpoint did not stop because the OData request runs under a different user (step 1). Prove with a logpoint or cross trace before changing code.

**Exercise 2.** A filter-dependent BAdI implementation for company code 1000 does not run for company code 1000. What do you check?

*Solution:* Debug `GET BADI` in the SAP caller: the value passed for the filter may not be what you expect (for example an empty value at that point in the process, or a different filter characteristic). Also check whether another implementation wins for single use, and whether the implementation is active and switched on.

## 12. Interview questions and answers

1. **How do you find which BAdIs a Fiori app calls?** ABAP Cross Trace with the BAdI call component, then navigate to the implementations (SRC-ENH-004).
2. **Where do you look for released BAdIs?** Custom Logic app, Released Objects tree in ADT, API state of the object, SAP Business Accelerator Hub.
3. **Your breakpoint in a BAdI does not stop. First step?** Prove whether the code is reached with a logpoint or trace; then check user, mode and debugger settings.
4. **Name three reasons an active BAdI implementation does not run.** Filter mismatch, switch off, another implementation selected for a single-use BAdI (or the hook is not on the path).
5. **Static versus dynamic logpoint?** Static: `LOG-POINT` statement in code, controlled by a checkpoint group. Dynamic: set in ADT without code change, on-premise only (SRC-ENH-001, SRC-ENH-008).
6. **Why trace rather than search?** Search finds candidates; a trace shows what the real process calls in your release and channel.

## 13. Mastery checklist

- [ ] I can find released BAdIs by application component in ADT.
- [ ] I can trace BAdI calls of a Fiori app.
- [ ] I can find classic exits with statement breakpoints.
- [ ] I can walk the ten-step checklist without notes.

## 14. Related topics

- [Enhancement techniques catalogue](01-enhancement-techniques-catalogue.md) (SAP-ENH-CATALOGUE-001)
- [ABAP debugger in ADT](03-abap-debugger-in-adt.md) (SAP-ENH-DEBUGGER-001)
- [Runtime analysis and traces](04-runtime-analysis-and-traces.md) (SAP-ENH-TRACES-001)
- [Root cause analysis and incident preparation](06-root-cause-analysis-and-incident-preparation.md) (SAP-ENH-RCA-001)
- [Clean core decision trees](../03-Clean-Core/03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [Released APIs and release contracts](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) (SAP-CLOUD-RELEASED-APIS-001)

## 15. Official documentation and references

- SRC-ENH-003, SRC-ENH-004: SAP tutorials on implementing and debugging purchase requisition BAdIs, including the cross trace BAdI component.
- SRC-ENH-001: SAP Community topic page on troubleshooting tools for RAP-based apps.
- SRC-ENH-005, SRC-ENH-002: SAP Business Accelerator Hub extensibility content and the BAdI cheat sheet.
- SRC-ENH-006, SRC-ENH-008: SAP blog on breakpoints that do not stop; SAP Help on dynamic logpoints.

## 16. Verification

- Last verification date: 2026-12-15
- Confidence: High for the released objects and cross trace approach (SAP tutorials); Medium for the classic techniques (general knowledge).
- Verified against: SRC-ENH-001, SRC-ENH-003, SRC-ENH-004, SRC-ENH-005, SRC-ENH-006, SRC-ENH-008.
- Not verified: minimum releases for the Released Objects tree and the cross trace BAdI component; `CL_EXITHANDLER=>GET_INSTANCE` as a breakpoint target in current releases; availability of `LOG-POINT` in ABAP Cloud; transaction `SAAB`. No code was executed.
