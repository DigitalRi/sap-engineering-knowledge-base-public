---
id: SAP-ENH-DEBUGGER-001
title: The ABAP Debugger in ADT - Breakpoints, Watchpoints, External, Update, Background, RAP, CDS and AMDP Debugging
domain: ENH
type: module
difficulty: intermediate
priority: P1
prerequisites: []
related_topics:
  - SAP-ENH-FINDING-001
  - SAP-ENH-TRACES-001
  - SAP-ENH-DUMPS-LOGS-001
  - SAP-ENH-RCA-001
  - SAP-ENH-CATALOGUE-001
  - SAP-HANA-AMDP-001
  - SAP-HANA-SQL-ANALYSIS-001
  - SAP-RAP-OVERVIEW-001
  - SAP-CLOUD-TOOLING-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - ECC
minimum_release: "ADT debugger: any ADT-enabled AS ABAP. Background job debugging from SM37: SAP_BASIS 7.55 (SRC-ENH-006). Dynamic logpoints: on-premise only."
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 8
tags: [debugging, adt, debugger, breakpoint, watchpoint, conditional-breakpoint, external-debugging, update-debugging, background-job, rfc, odata, rap, cds, amdp, call-stack]
aliases: [ABAP debugger, ADT debugger, debug OData, debug RAP, debug update task, debug background job, breakpoint does not stop, external breakpoint]
sources: [SRC-ENH-001, SRC-ENH-004, SRC-ENH-006, SRC-ENH-007, SRC-ENH-008, SRC-ENH-013, SRC-HANA-001]
---

# The ABAP Debugger in ADT

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours, most of it practice |
| Market relevance | High - debugging RAP, OData and background processing is where experienced GUI developers lose most time when they move to ADT |
| Future relevance | High; in public cloud and the BTP ABAP environment the ADT debugger is the only debugger |
| Clean Core relevance | None directly; indirectly, released code paths (RAP, Fiori) need ADT debugging skills |
| Products and releases | Any AS ABAP with ADT; some features depend on SAP_BASIS release |
| Deployment models | All ABAP deployments; SAP GUI debugger features (scripting, layer-aware debugging) only on-premise and private cloud |

## 1. Executive summary

In ADT, almost all breakpoints are **external (user) breakpoints**: they stop any request of the user who set them, whether it comes from SAP GUI, a browser (Fiori, OData), RFC or a background job. This one fact explains most "my breakpoint does not stop" problems: the request runs under a different user, in a different server or mode, or the breakpoints are not yet active for the session (SRC-ENH-006).

This module covers breakpoint types and markers, conditional breakpoints and watchpoints, debugging of OData and RAP requests, RFC and background jobs, update task and system code, CDS views (which are not stepped through but analysed), AMDP procedures, and the systematic checks when the debugger does not stop.

## 2. Learning objectives

1. Set line, conditional, exception and statement breakpoints in ADT and read the breakpoint markers.
2. Use watchpoints and the call stack to find where a value changes.
3. Debug a Fiori/OData request and a RAP handler under the right user.
4. Debug update task processing and background jobs.
5. Analyse a CDS view without a debugger and debug an AMDP method.
6. Diagnose why a breakpoint does not stop.

## 3. Prerequisites

- ADT installed and connected (see [ABAP Cloud tooling](../04-ABAP-Cloud/05-abap-cloud-tooling.md), SAP-CLOUD-TOOLING-001).
- Debug authorization in the target system (authorization object `S_DEVELOP` with object type `DEBUG` is the usual one; general knowledge, check with your security team).

## 4. Conceptual explanation

### 4.1 Session versus user breakpoints

| Kind | Scope | Where |
| --- | --- | --- |
| Session breakpoint | Only the current SAP GUI session | SAP GUI debugger |
| User (external) breakpoint | Any request of the user on the system, including HTTP, RFC and background | ADT default; SAP GUI "external breakpoint" |
| Terminal-ID mode | Only requests from this ADT installation (terminal) | ADT breakpoint mode, marked **T** |
| Project mode | Requests of the user in the ADT project's system and client | Marked **P** |

The markers on the left ruler carry meaning (SRC-ENH-006): a gray diamond means inactive (source not yet active or not saved), a crossed-out marker means *Skip All Breakpoints* is on, a white one is disabled, a green one is a soft or temporary breakpoint (also used for AMDP), a red cross signals a conflict, **U** means the breakpoint is for another user, **C** means its condition evaluated false.

### 4.2 Breakpoint types

| Type | Use |
| --- | --- |
| Line breakpoint | Default. Toggle with double click on the ruler or *Toggle Breakpoint* |
| Conditional breakpoint | Set a condition in *Breakpoint Properties*, for example on a quantity field; the tutorial uses a condition on `ORDEREDQUANTITY` (SRC-ENH-004) |
| Exception breakpoint | Stops when a given exception class is raised, even if it is caught later |
| Statement breakpoint | Stops at every occurrence of a statement, for example `AUTHORITY-CHECK`, `CALL BADI`, `COMMIT WORK` (SRC-ENH-007) |
| Soft (temporary) breakpoint | Green; used when debugging is already running and for AMDP |
| Watchpoint | Stops when a variable changes, optionally with a condition; can be created only during a running debug session (SRC-ENH-004) |

> **Recommended practice:** A watchpoint on `sy-msgno` (or on the message variables) finds where an error message is raised when the message long text does not help (SRC-ENH-007).

### 4.3 Stepping

In the ADT Debug perspective: **F5** step into, **F6** step over, **F7** return, **F8** resume; *Terminate* ends the request (SRC-ENH-004). The *Variables* view shows locals, globals and `sy` fields; tables open in a separate table view. *Jump to line* lets you skip or repeat code during analysis; never use it to "fix" data in production.

### 4.4 Call stack

The *Debug* view shows the ABAP call stack. For enhancements, read it from bottom to top: SAP program, the exit or BAdI call, your implementation. In RAP requests, the stack also contains the SADL and behavior runtime frames; jumping to the first frame of your own behavior pool is usually enough. The call stack can also be written into an application log in ABAP Cloud via XCO (`xco_cp=>current->call_stack`), see [Short dumps and application logs](05-short-dumps-and-application-logs.md) (SAP-ENH-DUMPS-LOGS-001).

## 5. Internal working

- ADT stores user breakpoints on the server for the user. When a work process starts a request for that user and reaches the line, it opens a debug session and connects to the ADT client that registered the breakpoint.
- After setting breakpoints, *Refresh Breakpoint Activation* may be needed for a running application server session (SRC-ENH-006).
- Cross-client debugging is not possible; breakpoints apply in the client of the ADT project. Cross-server debugging (request on another application server) is supported (SRC-ENH-006).
- On older releases the profile parameter `rfc/ext_debugging` had to allow external debugging (value 3 recommended); in newer releases the parameter was removed (SAP Note 2909642, as stated in SRC-ENH-006).

## 6. Business use cases

- A buyer reports that a purchase requisition is rejected with a custom message only in the Fiori app.
- A nightly job posts goods movements with wrong storage locations for one plant.
- An interface (IDoc or RFC) creates sales orders whose pricing differs from manually created ones.

## 7. Technical use cases

| Situation | Technique (section) |
| --- | --- |
| OData or RAP request from Fiori | User breakpoint, correct user (8.1) |
| RFC from another system | Debug the RFC user (8.2) |
| Background job | Debug from SM37 or catch in SM50 (8.3) |
| Update function module | Update debugging (8.4) |
| SAP system program | System debugging (8.5) |
| CDS view gives wrong data | Data preview, SQL statement, dependency analysis (8.6) |
| AMDP gives wrong data | AMDP debugger (8.7) |

## 8. Step-by-step

### 8.1 Debugging a Fiori, OData or RAP request

1. Set the breakpoint in ADT in your behavior implementation, BAdI implementation or query provider.
2. Make sure the HTTP request runs under **your** user. If the app is called through a technical user or a different identity, set the breakpoint for that user in the breakpoint properties (debug user) (SRC-ENH-006).
3. Run the app. ADT switches to the Debug perspective.
4. For RAP: the behavior runtime calls handlers in phases (interaction, then save sequence). A breakpoint in a determination may be hit several times; a breakpoint in the saver only after the save is triggered.
5. If nothing stops, check the Gateway error log in ADT or the ABAP Cross Trace for the request before touching breakpoints (SRC-ENH-001).

> **Recommended practice:** The browser URL parameter `sap-statistics=true` shows server times per request and helps decide whether a slow app is a backend problem (SRC-ENH-001).

### 8.2 RFC calls

RFC and OData calls often switch users implicitly: the request from the caller system arrives with the RFC destination's logon user. Set the breakpoint for that user. In SAP GUI, the OK-code `/hext user = <user>` sets external debugging for another user (SRC-ENH-006). Check with your security team; debugging under another user's identity is usually restricted and logged.

### 8.3 Background jobs

- From SAP_BASIS 7.55, a scheduled or running job can be debugged from the job overview (`SM37`), given debug change authorization (SRC-ENH-006).
- On older releases, SAP Note 573128 describes the approach (cited in SRC-ENH-006). A common technique is to select a finished job in `SM37` and use the job debugging OK-code `JDBG` to replay it in dialog (general knowledge; **Unverified**; the replay runs in dialog with the current date and user context, which may differ).
- As an emergency workaround, a temporary endless loop in the code lets you attach from the process overview (`SM50`); SAP's debugger team mentions this and warns never to transport it (SRC-ENH-006).

### 8.4 Update task

Function modules called `IN UPDATE TASK` run after `COMMIT WORK` in an update work process. Switch on **update debugging** before the commit (in ADT via *ABAP Debugger Actions*, in SAP GUI via the debugger settings) and the debugger opens a new session when the update starts (SRC-ENH-006, SRC-ENH-007). The pending update calls can be inspected in the debugger (internal table of update requests; SRC-ENH-007 mentions `VBMOD_TABL`, **Unverified** as a stable name).

### 8.5 System debugging

SAP code marked as system program is skipped by default. Activate **system debugging** to step into it (SRC-ENH-006, SRC-ENH-007). Needed rarely; useful when a standard check in a system program raises the error you are hunting.

### 8.6 CDS views

CDS views run in the database; there is nothing to step through. Use the CDS tools in ADT instead (SRC-ENH-001):

| Tool | Answers |
| --- | --- |
| Data Preview (with filters and associations) | What does the view return for these keys? |
| Show SQL CREATE Statement | Which SQL does the database execute? |
| Dependency Analyzer | Which views and tables are below, how complex is the stack? |
| Active Annotations, Annotation Propagation | Why does the UI or the OData metadata look like this? |
| Dictionary Log, Activation Graph | Why did activation fail? |

To see the actual statement sent from ABAP, use an SQL trace (see [SQL performance analysis](../07-HANA-Performance/02-sql-performance-analysis.md), SAP-HANA-SQL-ANALYSIS-001). Access control (DCL) is a frequent cause of "the view returns nothing for this user"; compare the data preview with and without access control where the tool allows it.

### 8.7 AMDP

ADT has an AMDP debugger: set a breakpoint in the SQLScript body of the AMDP method and run the ABAP caller; the breakpoint marker is green (soft) (SRC-ENH-006). Details and caveats are in [AMDP](../07-HANA-Performance/03-amdp.md) (SAP-HANA-AMDP-001), which marks the exact prerequisites as unverified. Incidents for the ADT and AMDP debugger use component BC-DWB-AIE-TST (SRC-ENH-006).

## 9. Code examples

### 9.1 A debuggable RAP validation

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA 2022+ or BTP ABAP environment |
| Target release | Any release with RAP |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example behavior pool `ZBP_R_SUPPLIER_REQ` for a custom RAP BO `ZR_SUPPLIER_REQ` with field `Quantity` |
| Required released APIs | RAP EML (`READ ENTITIES ... IN LOCAL MODE`) |
| Clean Core | Level A |
| Known limitations | Shows where to put breakpoints and conditions; not a complete behavior pool |
| Verification | Illustrative or pseudocode |

```abap
METHOD validate_quantity.
  READ ENTITIES OF zr_supplier_req IN LOCAL MODE
    ENTITY SupplierRequest
      FIELDS ( Quantity ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_req).

  LOOP AT lt_req INTO DATA(ls_req).
    " Conditional breakpoint here: ls_req-Quantity > 1000
    IF ls_req-Quantity <= 0.
      APPEND VALUE #( %tky = ls_req-%tky ) TO failed-supplierrequest.
      APPEND VALUE #( %tky = ls_req-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = 'Quantity must be positive' ) )
             TO reported-supplierrequest.
    ENDIF.
  ENDLOOP.
ENDMETHOD.
```

## 10. Explanation of the code

A conditional breakpoint inside the loop stops only for the suspicious instance, which matters when a mass change sends hundreds of keys. A watchpoint on `failed` or `reported` would show which validation adds an entry. If the validation never stops, check whether it is triggered for the operation and field (behavior definition trigger conditions) before suspecting the debugger.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    B["Breakpoint set in ADT<br/>(user = DEVELOPER1)"] --> S[(AS ABAP<br/>breakpoint store)]
    G["SAP GUI dialog<br/>user DEVELOPER1"] --> W1["Work process"]
    F["Fiori/OData<br/>user DEVELOPER1"] --> W2["Work process"]
    R["RFC from other system<br/>user RFC_TECH"] --> W3["Work process"]
    W1 -->|stops| D["ADT Debug perspective"]
    W2 -->|stops| D
    W3 -.->|does not stop:<br/>other user| X["No debugger"]
    S --- W1
    S --- W2
    S --- W3
```

## 12. Best practices

- Prefer conditional breakpoints and watchpoints to stepping through loops.
- Use terminal-ID or project mode when several developers debug with the same technical user.
- Prove reachability with a dynamic logpoint before a long debugging session (SRC-ENH-008).
- Avoid running several debugging and tracing tools in parallel on the same request (SRC-ENH-006).
- Debug in development or a test system with a copy of the data; in production, debugging with change rights is an audited exception.

## 13. Common mistakes

| Mistake | Better |
| --- | --- |
| Expecting a breakpoint to stop an RFC request | Set it for the RFC user |
| Debugging in client 100 while ADT project is client 200 | Cross-client debugging is not possible; use the right client |
| Forgetting *Skip All Breakpoints* is on | Check the crossed-out marker |
| Stepping into a CDS view | Use data preview and SQL trace |
| Changing variable values in production to "repair" a document | Never; it bypasses checks and is logged as a critical action |
| Leaving an endless-loop workaround in code | Remove before transport (SRC-ENH-006) |

## 14. Anti-patterns

- **Debugging as testing:** verifying behaviour by stepping instead of writing an ABAP Unit test that reproduces it.
- **Permanent debug users:** sharing one dialog user with debug rights in production for "support".
- **Forced dumps** (for example `MESSAGE x`) left in code to "see if it runs".

## 15. Performance considerations

Breakpoints and watchpoints slow the request and can cause timeouts in HTTP or RFC calls, which then show as different errors. For performance problems use the profiler and SQL trace, not the debugger (see [Runtime analysis and traces](04-runtime-analysis-and-traces.md), SAP-ENH-TRACES-001).

## 16. Security considerations

- Debugging with change rights allows changing variables and skipping code; it is a critical authorization and its use is logged (general knowledge; check your system log configuration).
- Debugging another user's requests should require documented approval.
- Use `SU53` to analyse missing debug authorizations (SRC-ENH-006).

## 17. Testing strategies

Turn every bug found in the debugger into a failing ABAP Unit test first, then fix it. RAP handlers can be tested with EML and test doubles (see [RAP testing](../06-RAP/10-rap-testing.md), SAP-RAP-TESTING-001).

## 18. Debugging and troubleshooting: the debugger does not stop

SAP's debugger team gives a structured list (SRC-ENH-006). Condensed:

| Check | Detail |
| --- | --- |
| Is the code reached? | Dynamic logpoint with counter, early breakpoint, profiler; a forced dump only as risky last resort |
| Marker state | Gray (inactive source), crossed out (skip all), white (disabled), C (condition false), U (other user) |
| User | The request may run under another user (RFC, OData, background); set the debug user |
| Mode | Terminal-ID versus user mode; another ADT installation registered for the same user |
| Activation | *Refresh Breakpoint Activation*; on old releases profile parameter `rfc/ext_debugging` |
| Client and server | Cross-client not possible; cross-server supported |
| Authorization | `SU53` after the attempt |
| Parallel tools | Close other debugger or trace sessions on the same request |
| Connection | SAP Note 1718597 is cited in SRC-ENH-006 for connection set-up questions; read it before relying on it |

If all fails, open an incident under BC-DWB-AIE-TST (ADT and AMDP debugger) or BC-DWB-TOO-DBG (SAP GUI debugger) with the ADT support information (SRC-ENH-006).

## 19. Alternatives and trade-offs

| Tool | Better than the debugger when |
| --- | --- |
| Dynamic logpoint | You need values from many executions, or in a system where you must not stop processing (SRC-ENH-008) |
| ABAP Cross Trace | The request crosses Gateway, SADL and RAP layers (SRC-ENH-001) |
| Application log | The problem occurs in background or for other users over days |
| SAP GUI debugger | You need debugger scripting, layer-aware debugging or memory analysis (SRC-ENH-007); on-premise only |

## 20. Real-world enterprise scenarios

1. **OData user mismatch.** A developer debugged a Fiori app for an hour without a stop. The app called the backend through a principal propagation setup that mapped to a different backend user. Setting the debug user fixed it immediately.
2. **Update task pricing error.** A custom field was cleared after save. Update debugging showed that an update function module of the custom code re-read the document before the SAP update had written it.
3. **Night job in retail.** Allocation runs failed for one distribution centre. Debugging from `SM37` (SAP_BASIS 7.55 system) reproduced the error with the job's variant without waiting for the next night.

## 21. Hands-on exercises

1. Set a conditional breakpoint and a watchpoint in a report and compare the number of stops.
2. Debug a Fiori Elements app of a RAP BO you built; observe the handler order for create and save.
3. Call a function module in update task in a test report and debug the update.
4. Analyse a CDS view stack with the dependency analyzer and the SQL CREATE statement.

## 22. Exercises with reference solutions

**Exercise 1.** A breakpoint marker shows **U**. What does it mean?

*Solution:* The breakpoint is set for another user than the one logged on in the ADT project; it will stop only requests of that user (SRC-ENH-006).

**Exercise 2.** Your validation is called, but the error does not appear in the app. What do you inspect?

*Solution:* The `failed` and `reported` structures in the handler (watchpoint), whether `%tky` is filled, and whether the message is attached to the right entity; then the Gateway error log for the response.

## 23. Interview questions and answers

1. **What is an external breakpoint?** A user breakpoint that stops any request of that user, including HTTP and RFC; the default in ADT.
2. **Why does a breakpoint not stop an OData call?** Typically the request runs under another user, the breakpoint is in a different client, or breakpoints are not yet active for the session.
3. **How do you debug a function module called in update task?** Switch on update debugging before `COMMIT WORK`.
4. **How do you debug a background job?** From SAP_BASIS 7.55 from `SM37` with authorization; earlier with job debugging or by attaching in `SM50`.
5. **Can you debug a CDS view?** Not step by step; use data preview, the SQL statement, the dependency analyzer and SQL trace.
6. **How do you debug AMDP?** With the AMDP debugger in ADT; breakpoints in the SQLScript body.
7. **What is a watchpoint?** A stop condition on a variable change, set during a running session, optionally with a condition.
8. **What is system debugging?** Allowing the debugger into SAP system programs, which are skipped by default.
9. **How do you find where an error message is raised?** Watchpoint on `sy-msgno` or a statement breakpoint on `MESSAGE`.
10. **What is terminal-ID mode for?** To stop only requests from your ADT installation when several people use the same user.

## 24. Mastery checklist

- [ ] I can read every breakpoint marker.
- [ ] I can debug OData, RFC, update task and background requests.
- [ ] I can analyse a CDS view without the debugger.
- [ ] I know the escalation path when the debugger does not stop.

## 25. Related topics

- [Finding extension points and enhancement troubleshooting](02-finding-extension-points-and-troubleshooting.md) (SAP-ENH-FINDING-001)
- [Runtime analysis and traces](04-runtime-analysis-and-traces.md) (SAP-ENH-TRACES-001)
- [Short dumps and application logs](05-short-dumps-and-application-logs.md) (SAP-ENH-DUMPS-LOGS-001)
- [Root cause analysis and incident preparation](06-root-cause-analysis-and-incident-preparation.md) (SAP-ENH-RCA-001)
- [AMDP](../07-HANA-Performance/03-amdp.md) (SAP-HANA-AMDP-001), [SQL performance analysis](../07-HANA-Performance/02-sql-performance-analysis.md) (SAP-HANA-SQL-ANALYSIS-001)
- [RAP overview](../06-RAP/01-rap-overview-and-architecture.md) (SAP-RAP-OVERVIEW-001)

## 26. Official documentation and references

- SRC-ENH-006: SAP blog on ADT breakpoints that do not stop (markers, users, jobs, update debugging, incident components).
- SRC-ENH-004: SAP tutorial on debugging a BAdI in ADT with conditional breakpoints and watchpoints.
- SRC-ENH-007: community article on advanced debugger techniques (scripting, statement breakpoints, update and system debugging).
- SRC-ENH-001, SRC-ENH-008: troubleshooting tools for RAP apps; dynamic logpoints.
- SRC-ENH-013: ADT user guide, debugging chapter (not retrieved directly).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for breakpoint behaviour, markers and the "does not stop" checklist (SAP-authored SRC-ENH-006); Medium for SAP GUI techniques (community source).
- Verified against: SRC-ENH-001, SRC-ENH-004, SRC-ENH-006, SRC-ENH-008.
- Not verified: the ADT user guide (SRC-ENH-013) directly; `S_DEVELOP`/`DEBUG` as the exact authorization; OK-code `JDBG`; the name `VBMOD_TABL`; AMDP debugger prerequisites. No code was executed.
