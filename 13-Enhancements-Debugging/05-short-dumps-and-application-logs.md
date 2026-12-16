---
id: SAP-ENH-DUMPS-LOGS-001
title: Analysing Short Dumps and Logs - ST22, Feed Reader, System and Update Logs, Application Log (BAL and CL_BALI)
domain: ENH
type: module
difficulty: intermediate
priority: P1
prerequisites: []
related_topics:
  - SAP-ENH-DEBUGGER-001
  - SAP-ENH-TRACES-001
  - SAP-ENH-RCA-001
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-RAP-OVERVIEW-001
  - SAP-MIG-REMEDIATION-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "CL_BALI_* in ABAP Cloud: BTP ABAP environment and S/4HANA 2022+ (verify the release state in your system). BAL function modules: any release."
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 6
tags: [short-dump, st22, runtime-error, feed-reader, application-log, bal, cl-bali-log, slg1, sm21, sm13, sm58, gateway-error-log, logging]
aliases: [short dump analysis, ABAP runtime error, ST22, application log, SLG1, BAL_LOG_CREATE, CL_BALI_LOG, Application Logs app, XCO_CP_BAL]
sources: [SRC-ENH-001, SRC-ENH-012, SRC-ENH-015, SRC-CLOUD-017]
---

# Analysing Short Dumps and Logs

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours |
| Market relevance | High - dump and log analysis is the first step of every incident |
| Future relevance | High; the tools move from SAP GUI transactions to ADT and Fiori apps |
| Clean Core relevance | Logging code is Level A only with `CL_BALI_*` (or XCO); `BAL_*` function modules are classic APIs |
| Products and releases | All AS ABAP; cloud editions use ADT and Fiori tools only |
| Deployment models | All |

## 1. Executive summary

A short dump is the ABAP runtime's record of an uncaught error: it tells you **what** failed, **where**, and the values of the variables at that moment. Read it in a fixed order: error name and exception class, the line and program of termination, the call stack, then the variables. Most dumps are explained in five minutes this way.

Logs record what happened **before** the failure or in processes that did not fail at all. Know where each process writes: system log, update requests, RFC monitors, Gateway error log and the application log. For your own code, write application logs: with `CL_BALI_*` classes in ABAP Cloud (SRC-CLOUD-017, SRC-ENH-012), or with the classic `BAL_*` function modules in Standard ABAP.

## 2. Learning objectives

1. Read a short dump in a fixed order and identify the root cause frame.
2. Find dumps in ADT (Feed Reader, ABAP Runtime Error Log) and in SAP GUI (ST22).
3. Know which log holds which kind of error (system, update, RFC, Gateway, application).
4. Write, save and read an application log in ABAP Cloud with `CL_BALI_LOG`.
5. Decide what a custom process should log and what not.

## 3. Prerequisites

Basic ABAP exception handling (class-based exceptions, `TRY ... CATCH`). For the ABAP Cloud part: [ABAP Cloud development model](../04-ABAP-Cloud/01-abap-cloud-development-model.md) (SAP-CLOUD-MODEL-001), which maps `BAL_*` to `CL_BALI_LOG`.

## 4. Conceptual explanation

### 4.1 Where to find dumps

| Tool | Where | Notes |
| --- | --- | --- |
| `ST22` | SAP GUI, on-premise and private cloud | Classic list and detail view (general knowledge) |
| ABAP Runtime Error Log viewer | ADT | Shows dumps in Eclipse with navigation to source (SRC-ENH-001, SRC-ENH-015) |
| Feed Reader | ADT | Subscribe to runtime errors of your user, your objects or a system; the central place for runtime errors in the BTP ABAP environment and public cloud (SRC-ENH-001) |

> **Recommended practice:** Subscribe to a Feed Reader feed for runtime errors in your packages. You learn about a dump in development or test before a tester reports it.

### 4.2 Anatomy of a short dump

The headings vary slightly by release; the information is always there (general knowledge, check in your system):

| Section | What to read |
| --- | --- |
| Category, runtime error, exception | The runtime error name (for example `COMPUTE_INT_ZERODIVIDE`) and, if class-based, the exception class (for example `CX_SY_ZERODIVIDE`) |
| Short text and what happened | SAP's explanation of the error |
| Error analysis | Details: which table key was duplicate, which conversion failed, which reference was initial |
| How to correct the error | Hints and keywords for SAP Note search |
| Information on where terminated | Program, include, line, and the user, client, transaction or service |
| Source code extract | The terminating line in context |
| Active calls / call stack | Every frame from the entry point to the termination point |
| Chosen variables | Values of variables in the frames |
| System environment | Release, kernel, database, application server |

Read in this order: runtime error and exception, termination point, then walk up the call stack to the **first frame of your own code or the first frame where the wrong value entered**. The termination point is often SAP code that received bad data from custom code earlier.

### 4.3 Frequent runtime errors

| Runtime error (examples, general knowledge) | Typical cause |
| --- | --- |
| `COMPUTE_INT_ZERODIVIDE` | Division by zero, often a missing quantity or price |
| `CONVT_NO_NUMBER` | Text converted to a number; often a field length or input format problem, also after field length extensions |
| `ITAB_DUPLICATE_KEY` | Insert into a table with unique key twice |
| `DBSQL_DUPLICATE_KEY_ERROR` (or a `CX_SY_OPEN_SQL_DB` variant) | Insert into a database table with an existing key |
| `OBJECTS_OBJREF_NOT_ASSIGNED` | Method call on an initial reference |
| `MESSAGE_TYPE_X` | Deliberate termination by `MESSAGE ... TYPE 'X'`, often SAP's consistency checks |
| `TIME_OUT` | Dialog step exceeded the time limit |
| `TSV_TNEW_PAGE_ALLOC_FAILED` | Memory exhausted, often an unrestricted `SELECT` or a growing internal table |
| `RAISE_EXCEPTION` | Classic exception not handled by the caller |
| `UNCAUGHT_EXCEPTION` | Class-based exception not caught |

> **Release note:** RAP enforces the controlled SAP LUW. Forbidden statements in RAP handlers (for example a `COMMIT WORK` in the interaction phase) cause short dumps that name the violation (see [RAP overview](../06-RAP/01-rap-overview-and-architecture.md), SAP-RAP-OVERVIEW-001).

### 4.4 Other logs and monitors (on-premise and private cloud)

| Log | Transaction (general knowledge) | Holds |
| --- | --- | --- |
| System log | `SM21` | Work process errors, database errors, dumps, security events |
| Update requests | `SM13` | Failed update task requests with the failing function module |
| Transactional RFC | `SM58` | Failed tRFC calls |
| qRFC queues | `SMQ1` (outbound), `SMQ2` (inbound) | Stuck or failed queued calls |
| Gateway error log | `/IWFND/ERROR_LOG` (hub), `/IWBEP/ERROR_LOG` (backend); in ADT the SAP Gateway Error Log view (SRC-ENH-001) | OData errors with the request and the exception |
| Application log | `SLG1` (display), `SLG0` (log objects) | Logs written by SAP and custom applications |
| Job log | `SM37` | Messages written by background jobs |

> **Unverified:** Transaction names in this table are general knowledge and were not re-verified for this module. In public cloud and BTP ABAP environment, use the Fiori apps and ADT views your role offers instead.

### 4.5 Application log concepts

The application log (often called BAL, from its function module prefix) stores structured logs in the database:

- **Log object and subobject** classify logs (for example `ZPURCH` / `PR_CHECK`). In ABAP Cloud, log objects are created in ADT as *Application Log Object* repository objects (SRC-ENH-012).
- **External ID** links a log to a business key, for example a document number.
- **Items** are messages (`T100`), free texts or exceptions, each with a severity.
- **Expiry** determines when logs can be deleted.
- Logs can be **assigned to an application job** so that they appear with the job (SRC-ENH-012).
- Display: `SLG1` on-premise; the Fiori app *Application Logs* and ADT tools in cloud (SRC-ENH-012; app name to verify in your release).

| Classic (Standard ABAP) | ABAP Cloud (released) |
| --- | --- |
| `BAL_LOG_CREATE`, `BAL_LOG_MSG_ADD`, `BAL_DB_SAVE`, `BAL_DSP_LOG_DISPLAY` (general knowledge) | `CL_BALI_LOG`, `CL_BALI_HEADER_SETTER`, `CL_BALI_MESSAGE_SETTER`, `CL_BALI_FREE_TEXT_SETTER`, `CL_BALI_EXCEPTION_SETTER`, `CL_BALI_LOG_DB`, `CL_BALI_LOG_FILTER` (SRC-CLOUD-017, SRC-ENH-012) |
| Level B (classic API) when used in Standard ABAP | Level A |

The XCO library offers an alternative API on top of the application log (`XCO_CP_BAL`, SRC-ENH-012); choose one style per team.

## 5. Internal working

A dump is written by the ABAP runtime when an exception is not caught or a fatal error occurs; the work process rolls back the database LUW of the current step. The dump is stored in the database and kept for a limited period (reorganisation is configured by basis; general knowledge). An application log, by contrast, is written by the program itself and survives only if it is saved; saving it in the same LUW as a failed update means it is rolled back too, unless it is saved with a separate database connection (the classic `BAL_DB_SAVE` has an option for a second connection, general knowledge; **Unverified** for `CL_BALI_LOG_DB`).

## 6. Business use cases

- An interface creating purchase orders logs, per document, what was created and which messages SAP returned, so that the business can correct data without IT.
- A nightly allocation job in retail logs exceptions per article and store into a log assigned to the job.
- A RAP action writes a log for an asynchronous follow-up process that has no UI.

## 7. Technical use cases

- Incident analysis of a dump in a custom BAdI implementation.
- Tracing failed updates after a conversion (`SM13`).
- Replacing `WRITE` lists and custom log tables with standard application logs during clean core remediation.

## 8. Step-by-step: analysing a dump

1. Open the dump (Feed Reader or ADT runtime error log; `ST22` in SAP GUI).
2. Note the runtime error, exception class, user, time, transaction or service.
3. Go to the termination point; read the source extract.
4. Walk up the call stack to the first custom frame and to the frame where the bad value was created.
5. Check the variables in those frames.
6. Search SAP Notes with the runtime error, the program and the termination point (see [Root cause analysis](06-root-cause-analysis-and-incident-preparation.md), SAP-ENH-RCA-001).
7. Reproduce in test with the same data; write an ABAP Unit test if the fault is in custom code.

## 9. Code examples

### 9.1 Writing and saving an application log in ABAP Cloud

| Attribute | Value |
| --- | --- |
| SAP product | BTP ABAP environment; SAP S/4HANA Cloud Public Edition; S/4HANA 2022+ on-premise or Private Edition |
| Target release | Check the release state of `CL_BALI_LOG` in your system |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD, S4HANA_PRIVATE_CLOUD, S4HANA_ON_PREMISE |
| Required objects | Example application log object `ZPURCH_LOG` with subobject `PR_CHECK` (created in ADT); example class `ZCL_PR_LOG_DEMO` |
| Required released APIs | `CL_BALI_LOG`, `CL_BALI_HEADER_SETTER`, `CL_BALI_FREE_TEXT_SETTER`, `CL_BALI_EXCEPTION_SETTER`, `CL_BALI_MESSAGE_SETTER`, `CL_BALI_LOG_DB`, `IF_BALI_CONSTANTS`, `CX_BALI_RUNTIME` |
| Clean Core | Level A |
| Known limitations | Severity constant names must be checked in `IF_BALI_CONSTANTS`; user needs authorization object `S_APPL_LOG` for the log object |
| Verification | Documentation-verified but unexecuted |

```abap
CLASS zcl_pr_log_demo DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS log_check_result
      IMPORTING iv_pr_number TYPE string
                iv_text      TYPE string
                ix_error     TYPE REF TO cx_root OPTIONAL.
ENDCLASS.

CLASS zcl_pr_log_demo IMPLEMENTATION.
  METHOD log_check_result.
    TRY.
        DATA(lo_log) = cl_bali_log=>create_with_header(
          header = cl_bali_header_setter=>create(
                     object      = 'ZPURCH_LOG'
                     subobject   = 'PR_CHECK'
                     external_id = CONV #( iv_pr_number ) ) ).

        " Free text item; verify the severity constant names in IF_BALI_CONSTANTS
        lo_log->add_item( item = cl_bali_free_text_setter=>create(
                                   severity = if_bali_constants=>c_severity_warning
                                   text     = CONV #( iv_text ) ) ).

        " The last system message (after MESSAGE ... INTO), if any
        " lo_log->add_item( item = cl_bali_message_setter=>create_from_sy( ) ).

        IF ix_error IS BOUND.
          lo_log->add_item( item = cl_bali_exception_setter=>create(
                                     severity  = if_bali_constants=>c_severity_error
                                     exception = ix_error ) ).
        ENDIF.

        cl_bali_log_db=>get_instance( )->save_log( log = lo_log ).
      CATCH cx_bali_runtime INTO DATA(lx_bali).
        " Logging must never break the business process; report elsewhere if needed
        DATA(lv_ignored) = lx_bali->get_text( ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Reading logs with a filter

| Attribute | Value |
| --- | --- |
| SAP product | As 9.1 |
| Target release | As 9.1 |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | As 9.1 |
| Required objects | Log object from 9.1 |
| Required released APIs | `CL_BALI_LOG_FILTER`, `CL_BALI_LOG_DB`, `XCO_CP` (for the user name) |
| Clean Core | Level A |
| Known limitations | Method names follow SRC-ENH-012 and SRC-CLOUD-017; parameter types not reproduced |
| Verification | Documentation-verified but unexecuted |

```abap
TRY.
    DATA(lo_filter) = cl_bali_log_filter=>create(
      )->set_create_info( user = xco_cp=>sy->user( )->name
      )->set_descriptor( object = 'ZPURCH_LOG' subobject = 'PR_CHECK' ).

    DATA(lt_logs) = cl_bali_log_db=>get_instance(
                      )->load_logs_w_items_via_filter( filter = lo_filter ).

    LOOP AT lt_logs INTO DATA(lo_log).
      LOOP AT lo_log->get_all_items( ) INTO DATA(ls_item).
        DATA(lv_text) = ls_item-item->get_message_text( ).
      ENDLOOP.
    ENDLOOP.
  CATCH cx_bali_runtime.
    " handle
ENDTRY.
```

### 9.3 Classic application log (Standard ABAP, for recognition)

| Attribute | Value |
| --- | --- |
| SAP product | SAP ECC, S/4HANA on-premise or Private Edition |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Log object maintained in `SLG0` (example `ZPURCH_LOG`) |
| Required released APIs | None (classic function modules) |
| Clean Core | Level B when the function modules are classic APIs (verify in the Cloudification Repository) |
| Known limitations | Parameter names from general knowledge; check the function module interfaces |
| Verification | Illustrative or pseudocode |

```abap
DATA: ls_log    TYPE bal_s_log,
      lv_handle TYPE balloghndl,
      lt_handle TYPE bal_t_logh.

ls_log-object    = 'ZPURCH_LOG'.
ls_log-subobject = 'PR_CHECK'.
ls_log-extnumber = lv_pr_number.

CALL FUNCTION 'BAL_LOG_CREATE'
  EXPORTING i_s_log      = ls_log
  IMPORTING e_log_handle = lv_handle.

" add messages with BAL_LOG_MSG_ADD, then save
INSERT lv_handle INTO TABLE lt_handle.
CALL FUNCTION 'BAL_DB_SAVE'
  EXPORTING i_t_log_handle = lt_handle.
```

## 10. Explanation of the code

- **9.1** creates a log with a header (object, subobject, external ID), adds items of three kinds and saves it. The `TRY` block catches `CX_BALI_RUNTIME` so that a logging problem (for example missing authorization or an unknown log object) does not stop the business process. When running in an application job, the save method can assign the log to the current job (SRC-ENH-012).
- **9.2** shows the filter API: logs created by the current user for the object and subobject; `XCO_CP` provides the user name in ABAP Cloud (SRC-ENH-012).
- **9.3** is the classic equivalent, useful when reading legacy code during remediation.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    E["Error reported"] --> D{"Short dump exists?"}
    D -- yes --> R["Read: error, termination point,<br/>call stack, variables"]
    R --> C{"First custom frame<br/>or bad value found?"}
    C -- custom --> FX["Fix + ABAP Unit test"]
    C -- SAP --> SN["SAP Note search;<br/>incident if no note"]
    D -- no --> L{"Which process?"}
    L -- update --> U["SM13 update requests"]
    L -- RFC/queue --> Q["SM58 / SMQ1 / SMQ2"]
    L -- OData/Fiori --> G["Gateway error log (ADT)"]
    L -- job --> J["Job log + application log"]
    L -- custom process --> A["Application log<br/>(SLG1 / Application Logs app)"]
```

## 12. Best practices

- Log business keys (external ID) so that logs can be found from the document.
- Log decisions and failures, not every step; a log nobody reads is noise and storage.
- Never let logging errors abort the business process.
- Use one application log object per application, with subobjects per process.
- Set expiry dates; logs without expiry fill the database.
- Do not log personal data unless required; logs are often visible to wider support roles.

## 13. Common mistakes

| Mistake | Better |
| --- | --- |
| Fixing the line where the dump occurred instead of where the bad value came from | Walk the call stack |
| Custom log tables (`ZLOG`) for each program | Standard application log |
| Saving the log in the same LUW that is rolled back | Save separately or after the commit decision |
| `MESSAGE TYPE 'X'` in custom code to "stop on error" | Raise a class-based exception and handle it |
| Catching `CX_ROOT` and ignoring it silently | Log it with the exception setter |

## 14. Anti-patterns

- **Dump-driven development:** letting processes dump in production as the error reporting mechanism.
- **Log everything:** megabytes of logs per run that hide the one relevant message.
- **Logs as data store:** reading old logs to drive business logic.

## 15. Performance considerations

Saving logs per item in mass processing is expensive; collect items and save once per package. Reading logs with broad filters loads all items; restrict by external ID and time (`set_time_interval`, SRC-ENH-012).

## 16. Security considerations

- Authorization object `S_APPL_LOG` controls access to logs by object and subobject (SRC-ENH-012).
- Dumps contain variable values, possibly personal or confidential data; restrict `ST22` access accordingly and do not attach dumps with personal data to external tickets without review.

## 17. Testing strategies

Test logging code with ABAP Unit by injecting a log interface (wrap `CL_BALI_LOG` behind your own interface and use a test double), and test that business code behaves correctly when logging fails.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Log not saved | `CX_BALI_RUNTIME` caught silently; missing `S_APPL_LOG` authorization; log object not activated or not transported |
| Log saved but not visible | Wrong object or subobject in the display filter; client; expiry passed |
| Dump not in Feed Reader | Feed filter (user, package); check the runtime error log view directly |
| Dump without custom frame | SAP error; search SAP Notes; check whether a custom exit earlier changed data |

## 19. Alternatives and trade-offs

| Option | Trade-off |
| --- | --- |
| `CL_BALI_*` | Level A, standard display; verbose API |
| `XCO_CP_BAL` | Fluent API; another library to learn |
| `BAL_*` function modules | Familiar; classic API only |
| Custom log table | Full control; no standard display, retention or authorization |

## 20. Real-world enterprise scenarios

1. **Field length extension dump.** After a conversion, an interface program dumped with `CONVT_NO_NUMBER`; the call stack showed an offset-based split of a 40-character material number field in custom code (see [Simplification remediation patterns](../17-Migration/03-simplification-remediation-patterns.md), SAP-MIG-REMEDIATION-001).
2. **Update task failure.** Users saw "document saved", but data was missing. `SM13` showed failed update requests caused by a custom update function module.
3. **Retail allocation job.** Replacing a spool list with an application log assigned to the job let the business filter failures by article and store.

## 21. Hands-on exercises

1. Provoke a division by zero in a test class and read the dump in ADT.
2. Create an application log object in ADT and run example 9.1; display the log.
3. Subscribe to a Feed Reader feed for runtime errors in your package.

## 22. Exercises with reference solutions

**Exercise 1.** A dump shows `OBJECTS_OBJREF_NOT_ASSIGNED` in SAP code. The call stack contains your BAdI implementation two frames above. Where do you look?

*Solution:* In your implementation: it probably cleared or did not fill a reference that SAP later uses (for example a changing parameter). Check the variables of your frame before searching SAP Notes.

**Exercise 2.** Why should logging errors be caught?

*Solution:* A failure to log (authorization, configuration) must not stop a business process that would otherwise succeed; catch `CX_BALI_RUNTIME` and report it by another channel if needed.

## 23. Interview questions and answers

1. **How do you analyse a short dump?** Error and exception, termination point, call stack up to the first custom or causal frame, variables, then SAP Notes.
2. **Where are runtime errors in the BTP ABAP environment?** In ADT: Feed Reader and the runtime error log; no `ST22`.
3. **Which API writes application logs in ABAP Cloud?** `CL_BALI_LOG` with setter classes and `CL_BALI_LOG_DB` (or `XCO_CP_BAL`).
4. **What is an external ID in the application log?** A business key that links the log to a document or object.
5. **Where do you look when users report saved documents that are incomplete?** Failed update requests (`SM13`).
6. **What is `MESSAGE_TYPE_X`?** A deliberate termination; read the message ID and number in the dump to find the check.
7. **Why are custom log tables an anti-pattern?** No standard display, retention, authorization or integration with jobs and monitoring.
8. **How do you log exceptions in ABAP Cloud?** `CL_BALI_EXCEPTION_SETTER=>create` with the exception object.

## 24. Mastery checklist

- [ ] I can read a dump in the fixed order and find the causal frame.
- [ ] I know which log to open for update, RFC, OData and job problems.
- [ ] I can write and read an application log with `CL_BALI_*`.

## 25. Related topics

- [ABAP debugger in ADT](03-abap-debugger-in-adt.md) (SAP-ENH-DEBUGGER-001)
- [Runtime analysis and traces](04-runtime-analysis-and-traces.md) (SAP-ENH-TRACES-001)
- [Root cause analysis and incident preparation](06-root-cause-analysis-and-incident-preparation.md) (SAP-ENH-RCA-001)
- [ABAP Cloud development model](../04-ABAP-Cloud/01-abap-cloud-development-model.md) (SAP-CLOUD-MODEL-001)

## 26. Official documentation and references

- SRC-ENH-012: SAP tutorial on creating application logs in ABAP Cloud and attaching them to application jobs.
- SRC-CLOUD-017: ABAP cheat sheet on released classes (application log section).
- SRC-ENH-001: troubleshooting tools for RAP apps (Feed Reader, runtime error log, Gateway error log).
- SRC-ENH-015: ADT user guide on runtime errors (not retrieved directly).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the `CL_BALI_*` class and method names and the ADT tools; Medium for SAP GUI transaction names and dump section headings (general knowledge).
- Verified against: SRC-ENH-001, SRC-ENH-012, SRC-CLOUD-017.
- Not verified: severity constant names in `IF_BALI_CONSTANTS`; parameter types of `load_logs_w_items_via_filter`; second-connection save behaviour of `CL_BALI_LOG_DB`; `BAL_*` parameter names; runtime error names in 4.3 and transaction names in 4.4; Fiori app name *Application Logs* per release. No code was executed.
