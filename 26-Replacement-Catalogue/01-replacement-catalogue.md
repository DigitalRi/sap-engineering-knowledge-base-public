---
id: SAP-REPL-CATALOGUE-001
title: "Legacy-to-modern replacement catalogue for ABAP on SAP S/4HANA"
domain: REPL
type: catalogue
difficulty: mixed
priority: P0
prerequisites:
  - SAP-CC-LEVELS-001
  - SAP-CLOUD-MODEL-001
related_topics:
  - SAP-REPL-SUCCESSORS-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-ATC-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-ABAP-CLEAN-001
  - SAP-ABAP-SQL-001
  - SAP-CDS-VDM-001
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-EVENTS-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Classic entries apply to any SAP S/4HANA release; Level A alternatives on-stack need SAP S/4HANA 2022 or higher"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 12
tags: [replacement, legacy, obsolete, released-api, cloudification-repository, clean-core, successor, migration, abap-cloud]
aliases: [legacy replacement catalogue, obsolete ABAP replacements, successor catalogue, modernization catalogue]
sources: [SRC-REPL-001, SRC-CLOUD-004, SRC-CC-003, SRC-REPL-002, SRC-REPL-003, SRC-REPL-004, SRC-REPL-005, SRC-REPL-006, SRC-REPL-007, SRC-REPL-008, SRC-REPL-009, SRC-REPL-010, SRC-REPL-011, SRC-REPL-012, SRC-REPL-013, SRC-REPL-014, SRC-REPL-015, SRC-CLOUD-003, SRC-CLOUD-017, SRC-ABAP-006, SRC-CC-001, SRC-CC-002, SRC-CC-018, SRC-CC-022, SRC-INT-008, SRC-ARCH-012, SRC-RAP-022, SRC-RAP-024]
---

# Legacy-to-modern replacement catalogue for ABAP on SAP S/4HANA

| Attribute | Value |
| --- | --- |
| Difficulty | Mixed: each row is short, but judging the rows takes clean core experience |
| Estimated effort | 12 hours to work through all groups and exercises (at 10 h/week: about 1.5 weeks) |
| Market relevance | Very high - every S/4HANA conversion, clean core assessment and ABAP Cloud project uses this mapping |
| Future relevance | High - the content changes as SAP releases successors, the method stays |
| Clean Core relevance | Direct: each row states the clean core level of the legacy approach and of its alternative |
| Products and releases | SAP S/4HANA on-premise and Cloud Private Edition (classic ABAP), SAP S/4HANA Cloud Public Edition and SAP BTP ABAP environment (ABAP Cloud) |
| Machine-readable copy | [metadata/api-replacement-index.json](../metadata/api-replacement-index.json), same IDs REPL-001 to REPL-164 |

## 1. Executive summary

This catalogue maps **164 legacy ABAP approaches** to their modern alternatives. It covers language constructs, user interfaces, data access, function modules and BAPIs, output, integration, enhancements, background processing, logging, number ranges, locks, authorizations, files, email, XML and JSON, utilities, development process and workflow.

Three rules shaped every row:

1. **A successor object is named only when a source names it.** For SAP objects, the source is SAP's Cloudification Repository on GitHub. Three of its files were downloaded and queried on 2026-12-15 (SRC-REPL-001, SRC-CLOUD-004). Where no source names a successor, the row says "none verified" and points to the decision tree in [SAP-CC-DECISIONS-001](../03-Clean-Core/03-clean-core-decision-trees.md).
2. **A newer alternative does not make the old approach obsolete.** "Obsolete" is used only where SAP's ABAP Keyword Documentation lists the construct as obsolete (SRC-REPL-002). A classic dynpro, a SALV report or a BAPI is not obsolete. It is classic: still supported in Standard ABAP, but not available in ABAP Cloud.
3. **The clean core level follows SAP's level definitions** as summarised in [SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md). Released objects are Level A, classic APIs Level B, unclassified internal objects and table reads Level C, and modifications, implicit enhancements, table writes and "noAPI" objects Level D (SRC-CC-001, SRC-CC-002).

The method behind the successor column is explained step by step in [SAP-REPL-SUCCESSORS-001](02-how-to-find-successors.md). Read it before you rely on a row for a project decision.

> **SAP official:** In ABAP for Cloud Development most obsolete language elements are not allowed; the few that are still allowed are marked as deprecated (SRC-REPL-002).

> **Expert judgment:** The rows describe typical usage. Your own code may use a legacy object in a way that the alternative does not cover. Always check field coverage and behaviour before you switch.

## 2. Learning objectives

After working through this catalogue you can:

- Tell apart *obsolete*, *deprecated*, *classic* and *not available in ABAP Cloud*, and explain why the difference matters.
- Name the released successor of common SAP tables, BAPIs and function modules, and say where that information comes from.
- Rate a legacy approach on the clean core levels A to D.
- Choose a migration path when no released successor exists.
- Estimate migration complexity for a group of legacy objects.

## 3. Prerequisites

- Clean core levels and ATC checks: [SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md).
- The ABAP Cloud development model and release contracts: [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md).
- Modern ABAP syntax basics.

## 4. How to read the catalogue

Each row has these columns. The JSON copy adds business purpose, cloud alternative, availability, limitations and sources per entry.

| Column | Meaning |
| --- | --- |
| ID | Stable identifier REPL-NNN, identical in the JSON file |
| Legacy approach | The pattern as it appears in existing code |
| Status | Status of the **legacy approach in Standard ABAP** on SAP S/4HANA on-premise or Private Edition (see section 5) |
| Modern alternative | What to use instead, with the main limitation |
| Verified successor objects | SAP objects named by a source, with their release state; "none verified" otherwise |
| Clean core impact | Level of the legacy approach, and of the alternative where it differs |
| Complexity | low, medium or high migration effort (expert judgment) |
| Verification | `documentation_verified`, `partially_verified`, `requires_verification` or `expert_judgment` |

Release states in the successor column come from the Cloudification Repository:

| Term in this catalogue | Meaning in the repository |
| --- | --- |
| released | `state: released` in the release info file (public cloud file, private cloud file, or both as stated) |
| classicAPI | `state: classicAPI` in `objectClassifications_SAP.json` - usable from classic ABAP, rated Level B |
| noAPI | `state: noAPI` in `objectClassifications_SAP.json` - not to be used, rated Level D |
| deprecated | `state: deprecated` in a release info file - still works, switch to the named successor |
| not listed | the object is in none of the three files: treat it as internal (Level C) |

## 5. Status vocabulary

The status describes the **legacy approach**, not the alternative. When several values could apply, the first one that matches in this order wins:

| Status | Used when | Example |
| --- | --- | --- |
| `obsolete` | SAP's ABAP Keyword Documentation lists the construct as obsolete | Header lines, OCCURS, FORM routines |
| `deprecated` | SAP marks it deprecated (keyword documentation or repository `deprecated` state), or the classification file marks the object `noAPI` | GET REFERENCE in ABAP Cloud; BAPI_PO_CREATE (noAPI) |
| `restricted` | Allowed only under conditions, for example only with released objects or only in some language versions | AUTHORITY-CHECK with released authorization objects |
| `supported_not_recommended` | Works and is supported, but SAP guidance, Clean ABAP or the clean core levels say to avoid it in new code | Direct SELECT on EKKO; CONCATENATE for messages |
| `not_available_in_cloud` | Classic technology that is supported in Standard ABAP but not part of ABAP Cloud | Classic dynpro, SALV, WRITE lists |
| `context_dependent` | The answer depends on product, release, application or usage | Smart Forms; IDoc; PERFORM ON COMMIT |
| `supported` | Supported, with a modern alternative that is optional rather than urgent | BAPI_PO_CREATE1; BAL application log FMs |

> **Recommended practice:** Do not schedule a rewrite only because a row says `supported_not_recommended` or `not_available_in_cloud`. Rewrite when the code changes for business reasons, when you move it to ABAP Cloud, or when the clean core target requires it.

## 6. The catalogue

The tables below are generated from the same data as the JSON file, so both always agree. Counts: 17 obsolete, 4 deprecated, 7 restricted, 69 supported but not recommended, 22 not available in ABAP Cloud, 18 context dependent and 27 supported.

### A. Language constructs (40 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-001 | **Subroutines (FORM/PERFORM)**. Local or external modularization with FORM ... ENDFORM and PERFORM in reports, module pools and function groups. | `obsolete` | Methods of local or global classes (keyword parameters, typed interfaces, testable with ABAP Unit). *Limitation:* Where PERFORM ON COMMIT/ROLLBACK or GENERATE SUBROUTINE POOL still need a subroutine, SAP says to keep the FORM as a thin wrapper that only calls a method. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | medium | `documentation_verified` |
| REPL-002 | **External PERFORM (PERFORM sub(prog))**. Calling a subroutine of another program with PERFORM sub(prog) or PERFORM sub IN PROGRAM. | `obsolete` | Public method of a global class, or a released API if the target is SAP code. *Limitation:* Program-group assignment at runtime makes external subroutine calls fragile (SAP keyword documentation). | none verified | If the called program is SAP code it is an unreleased internal object: Level C, or D if it is classified no API. | medium | `documentation_verified` |
| REPL-003 | **PERFORM ON COMMIT / ON ROLLBACK**. Registering subroutines that run at COMMIT WORK or ROLLBACK WORK. | `context_dependent` | Classic code: keep a FORM that only calls a method. RAP: put database changes in the saver class (save or save_modified); outside RAP, use cl_abap_tx to mark phases. *Limitation:* No one-to-one replacement for every LUW pattern; redesign follows the RAP transactional model. | CL_ABAP_TX (released, PUB and PCE files) | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | medium | `partially_verified` |
| REPL-004 | **Macros (DEFINE ... END-OF-DEFINITION)**. Text-replacement macros used to shorten repeated statements. | `supported_not_recommended` | Methods, constructor expressions (VALUE, COND, SWITCH, REDUCE) and string templates. *Limitation:* Macros cannot be debugged step by step and hide control flow. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `requires_verification` |
| REPL-005 | **Internal tables with header lines**. DATA itab ... WITH HEADER LINE, or tables declared with OCCURS that implicitly have a header line. | `obsolete` | Separate table and work area; inline declarations (DATA(...), FIELD-SYMBOL(...)); table expressions. *Limitation:* Function modules with TABLES parameters still create a local header line; refactor the interface at the same time. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-006 | **OCCURS declarations**. DATA/TYPES ... OCCURS n to declare standard tables. | `obsolete` | TYPES ... TYPE STANDARD/SORTED/HASHED TABLE OF ... WITH ... KEY; choose the table category by access pattern. *Limitation:* The initial-size hint of OCCURS has an equivalent (INITIAL SIZE) but is rarely needed. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-007 | **TABLES statement for work areas**. TABLES dbtab to create a table work area, often used as a general-purpose structure in reports. | `supported_not_recommended` | Typed local structures (DATA ls TYPE ...) or inline declarations. Keep TABLES only where a classic dynpro needs it. *Limitation:* SAP calls interface work areas error-prone; TABLES work areas are the only kind still usable for special purposes. TABLES * and DATA COMMON PART are completely obsolete. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-008 | **TABLES * and DATA COMMON PART**. Shared interface work areas between programs of one program group. | `obsolete` | Pass data explicitly through method parameters or a dedicated object. *Limitation:* Hidden data sharing must be found before refactoring; usage depends on runtime program groups. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | medium | `documentation_verified` |
| REPL-009 | **TABLES parameters in function modules**. Function module interfaces with TABLES parameters (standard tables with header line, pass by reference). | `obsolete` | CHANGING, IMPORTING or EXPORTING parameters typed with table types; better still, a class method. *Limitation:* SAP keeps one exception: for RFC without basXML, TABLES parameters can be much faster than CHANGING. Existing BAPIs keep them. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | medium | `documentation_verified` |
| REPL-010 | **Obsolete typing and global parameters in function modules**. Typing with LIKE or STRUCTURE in function module interfaces; global parameters. | `obsolete` | TYPE with DDIC types, CDS types or type pools; no global parameters. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-011 | **CALL FUNCTION ... EXCEPTIONS short form**. Short form of the EXCEPTIONS addition without explicit return values. | `obsolete` | Full EXCEPTIONS list with explicit values plus OTHERS, or wrap the call in a class that raises class-based exceptions. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-012 | **CALL DIALOG**. Calling a dialog module (SE35) with its own screens. | `obsolete` | Classes for logic; Fiori apps or, in classic UIs, CALL TRANSACTION of a dedicated transaction. *Limitation:* Screen flow must be redesigned. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | high | `documentation_verified` |
| REPL-013 | **Static CALL METHOD statement**. CALL METHOD obj->meth EXPORTING ... for static (non-dynamic) calls. | `supported_not_recommended` | Functional method call: obj->meth( ... ). Keep CALL METHOD only for dynamic calls (CALL METHOD (name)). *Limitation:* SAP's keyword documentation lists a specific obsolete CALL METHOD form; Clean ABAP recommends functional calls for all static calls. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `partially_verified` |
| REPL-014 | **MOVE ... TO**. MOVE source TO target for assignments. | `not_available_in_cloud` | Assignment operator = and constructor operators (CONV, CORRESPONDING, VALUE). | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-015 | **Arithmetic statements (ADD, SUBTRACT, MULTIPLY, DIVIDE, COMPUTE)**. Procedural arithmetic statements such as ADD 1 TO counter. | `supported_not_recommended` | Arithmetic expressions and calculation assignments (+=, -=, *=, /=). *Limitation:* Some forms (for example ADD-CORRESPONDING) are on SAP's obsolete list; the plain statements are discouraged by Clean ABAP. Check which forms your release rejects in ABAP for Cloud Development. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `partially_verified` |
| REPL-016 | **DESCRIBE TABLE ... LINES**. DESCRIBE TABLE itab LINES n to count rows. | `not_available_in_cloud` | Built-in function lines( itab ). | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-017 | **GET REFERENCE OF**. GET REFERENCE OF dobj INTO ref. | `deprecated` | Reference operator REF #( dobj ). | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-018 | **CREATE OBJECT**. CREATE OBJECT ref TYPE class EXPORTING ... | `supported_not_recommended` | Instance operator NEW #( ) or NEW class( ). *Limitation:* CREATE OBJECT is still needed for some dynamic cases (TYPE (class_name)). | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `partially_verified` |
| REPL-019 | **Short forms of table statements using header lines**. READ TABLE itab., LOOP AT itab., APPEND itab., MODIFY itab., DELETE itab. without explicit work area. | `obsolete` | Explicit INTO / ASSIGNING / REFERENCE INTO targets; table expressions; INSERT ... INTO TABLE. *Limitation:* Usually removed together with header lines. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-020 | **READ TABLE with obsolete key specification**. READ TABLE itab WITH KEY ... in obsolete forms (key taken from the header line or unnamed key fields). | `obsolete` | READ TABLE ... WITH [TABLE] KEY comp = value, or table expressions itab[ key = value ]. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-021 | **READ TABLE ... TRANSPORTING NO FIELDS for existence checks**. READ TABLE ... TRANSPORTING NO FIELDS followed by an sy-subrc check. | `supported_not_recommended` | line_exists( itab[ ... ] ), line_index( ), or VALUE #( itab[ ... ] OPTIONAL ) for reads that may fail. *Limitation:* READ TABLE itself is not obsolete; this is a style replacement. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `partially_verified` |
| REPL-022 | **REFRESH**. REFRESH itab to empty an internal table. | `obsolete` | CLEAR itab (keeps memory) or FREE itab (releases memory). | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-023 | **SEARCH itab and WRITE TO itab**. SEARCH itab FOR pattern; WRITE ... TO itab INDEX n. | `obsolete` | FIND ... IN TABLE; string templates and table expressions for formatting. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-024 | **String building with CONCATENATE and WRITE ... TO**. CONCATENATE a b INTO c SEPARATED BY space; WRITE value TO text for formatting. | `supported_not_recommended` | String templates /...{ value }.../ with formatting options; the && operator; concat_lines_of( ). *Limitation:* CONCATENATE is not obsolete; Clean ABAP prefers templates for readability. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `partially_verified` |
| REPL-025 | **TRANSLATE ... TO UPPER/LOWER CASE**. TRANSLATE text TO UPPER CASE. | `supported_not_recommended` | Built-in functions to_upper( ), to_lower( ), to_mixed( ). | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `partially_verified` |
| REPL-026 | **Field symbols for generic or dynamic access where references suffice**. ASSIGN ... TO <fs> and ASSIGN COMPONENT for dynamic access; obsolete FIELD-SYMBOLS ... STRUCTURE typing. | `supported_not_recommended` | Data references with dereferencing (->*, ->comp), inline FIELD-SYMBOL( ) in LOOP ASSIGNING, RTTS (CL_ABAP_TYPEDESCR family) for metadata. *Limitation:* Field symbols stay the right tool for LOOP ASSIGNING; the obsolete declaration forms are on SAP's obsolete list. | CL_ABAP_TYPEDESCR (released); CL_ABAP_STRUCTDESCR (released) | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `partially_verified` |
| REPL-027 | **Classical exceptions and return codes in new code**. EXCEPTIONS in method or function signatures, RAISE exception, MESSAGE ... RAISING, sy-subrc-based error flows. | `supported_not_recommended` | Class-based exceptions (CX_STATIC_CHECK, CX_DYNAMIC_CHECK, CX_NO_CHECK) with message interfaces such as IF_T100_DYN_MSG. *Limitation:* Calls to classic APIs still return sy-subrc or RETURN tables; convert them at the wrapper boundary. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | medium | `partially_verified` |
| REPL-028 | **ON CHANGE OF control structure**. ON CHANGE OF field ... ENDON to detect group changes. | `obsolete` | AT NEW / AT END OF in sorted loops, LOOP AT ... GROUP BY, or explicit comparison with a previous value. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `requires_verification` |
| REPL-029 | **Logical databases (LDB, GET, NODES)**. Executable programs attached to logical databases (for example via program attributes) that read data with GET events. | `obsolete` | ABAP SQL on released CDS views; analytical queries or Fiori list reports for reporting. *Limitation:* Selection screen behaviour and authorization checks built into the LDB must be re-implemented. | none verified | Usually Level C because LDBs read SAP tables; re-implementation on released CDS views can reach A. | high | `documentation_verified` |
| REPL-030 | **Contexts (CONTEXTS, SUPPLY, DEMAND)**. Context objects for derived data buffering. | `obsolete` | Methods with explicit caching; CDS views with associations. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | medium | `documentation_verified` |
| REPL-031 | **Data clusters (EXPORT/IMPORT TO MEMORY or DATABASE)**. EXPORT ... TO MEMORY ID / DATABASE indx(...) to pass or persist data. | `context_dependent` | Explicit parameters, class attributes, custom tables with defined structure; for cross-session state, a RAP BO or draft. *Limitation:* SAP memory and ABAP memory coupling between programs is hard to see in code reviews. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | medium | `requires_verification` |
| REPL-032 | **Native SQL (EXEC SQL)**. EXEC SQL ... ENDEXEC blocks with database-specific SQL. | `supported_not_recommended` | Modern ABAP SQL (expressions, CTEs, window functions), CDS view entities and CDS table functions, AMDP for HANA-specific logic. *Limitation:* Native SQL on SAP tables cannot be checked by the ABAP Dictionary and bypasses table buffering. | none verified | Level C or D depending on the tables touched; native SQL bypasses ABAP-level checks. | medium | `expert_judgment` |
| REPL-033 | **Unescaped host variables and comma-less Open SQL lists**. Old Open SQL syntax without @ escaping or comma-separated select lists. | `supported_not_recommended` | Strict modern ABAP SQL syntax with @ host variables, comma-separated lists and inline INTO @DATA( ). *Limitation:* Mixing old and new syntax in one statement is not allowed. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `partially_verified` |
| REPL-034 | **SELECT ... ENDSELECT and SELECT inside LOOP**. Row-by-row SELECT loops and nested SELECT SINGLE in LOOPs. | `supported_not_recommended` | Set-based SELECT INTO TABLE with joins, CDS associations and path expressions; FOR ALL ENTRIES only with a non-empty driver table. *Limitation:* The statements are valid; the problem is performance (round trips). | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | medium | `expert_judgment` |
| REPL-035 | **sy-datum, sy-uzeit and sy-timlo for current date and time**. Using system fields for the current date and time in business logic. | `restricted` | utclong_current( ) or GET TIME STAMP for UTC; CL_ABAP_CONTEXT_INFO for system and user date and time; XCO_CP time APIs. *Limitation:* Time zone handling must be explicit; check what the business process expects (user, system or plant time zone). | CL_ABAP_CONTEXT_INFO (released); XCO_CP (released); XCO_CP_TIME (released); CL_ABAP_UTCLONG (released) | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `documentation_verified` |
| REPL-036 | **Client handling (CLIENT SPECIFIED, USING CLIENT)**. Cross-client reads and writes in ABAP SQL. | `restricted` | Client-dependent processing in the logon client; cross-client tasks only in administrative tools. *Limitation:* Genuine multi-client administration has no ABAP Cloud equivalent. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | medium | `documentation_verified` |
| REPL-037 | **Source code access (READ REPORT, INSERT REPORT, GENERATE SUBROUTINE POOL)**. Reading, generating or modifying ABAP source code at runtime. | `not_available_in_cloud` | XCO libraries for repository read and generation (XCO_CP_ABAP_REPOSITORY, XCO_CP_GENERATION); dynamic programming with RTTS instead of generated code. *Limitation:* XCO generation targets development-time object creation; it is not a drop-in for runtime subroutine pools. | XCO_CP_ABAP_REPOSITORY (released); XCO_CP_GENERATION (released) | Runtime code generation in production is a governance risk regardless of level. | high | `partially_verified` |
| REPL-038 | **Dynamic SQL or dynamic calls with unvalidated input**. Building table names, WHERE clauses or method names from user input without checks. | `supported_not_recommended` | Validate every dynamic token with CL_ABAP_DYN_PRG (released); prefer static code or ranges. | CL_ABAP_DYN_PRG (released) | Security issue (SQL injection) rather than a level issue. | low | `partially_verified` |
| REPL-039 | **Pseudo comments ("#EC ...)**. Suppressing extended check findings with pseudo comments. | `supported_not_recommended` | Pragmas (##...) and ATC exemptions with justification. *Limitation:* Clean ABAP: pseudo comments have mostly become obsolete and have been replaced by pragmas. | none verified | Level-neutral: a language construct does not change the clean core level by itself (the level follows the objects used), but it blocks the ABAP for Cloud Development language version and therefore Level A on-stack. | low | `partially_verified` |
| REPL-040 | **Executable programs (REPORT) as the home of business logic**. Business logic implemented directly in report event blocks (START-OF-SELECTION etc.). | `not_available_in_cloud` | Logic in classes; UI via Fiori elements; background via application jobs; developer test runs via IF_OO_ADT_CLASSRUN. *Limitation:* Reports remain valid in classic ABAP on S/4HANA on-premise and Private Edition. | IF_OO_ADT_CLASSRUN (released) | Neutral by itself; the report's data access decides the level. | medium | `documentation_verified` |

### B. User interfaces and reports (15 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-041 | **Classic WRITE lists**. Reports that output with WRITE, ULINE, SKIP, FORMAT, TOP-OF-PAGE. | `not_available_in_cloud` | SAP Fiori elements list report on a CDS view entity or RAP query; in classic code, SALV (CL_SALV_TABLE, classic API) as an interim step. *Limitation:* Printing and spool output of lists needs a separate output design. | none verified | Technology neutral; the data access decides the level. | medium | `documentation_verified` |
| REPL-042 | **Interactive lists (AT LINE-SELECTION, HIDE, drill-down)**. Drill-down list reports with secondary lists. | `not_available_in_cloud` | Fiori elements list report with object page navigation via associations; intent-based navigation to standard apps. | none verified | Technology neutral. | medium | `expert_judgment` |
| REPL-043 | **Selection screens (PARAMETERS, SELECT-OPTIONS)**. Report selection screens and variants. | `not_available_in_cloud` | Fiori elements filter bar driven by CDS annotations; application job parameters for background runs. *Limitation:* Complex selection screen logic (AT SELECTION-SCREEN OUTPUT, dynamic screen modification) has no direct equivalent. | none verified | Technology neutral. | medium | `documentation_verified` |
| REPL-044 | **Module pool transactions (classic dynpro)**. Dialog transactions with screens, PBO/PAI modules and GUI status. | `not_available_in_cloud` | RAP business object with Fiori elements (list report and object page, draft); freestyle SAPUI5 where floorplans do not fit. *Limitation:* Re-design of the user interaction is required; table controls and complex screen logic map poorly to floorplans. | none verified | Technology neutral; dynpro modifications of SAP screens are Level D. | high | `documentation_verified` |
| REPL-045 | **Function module ALV (REUSE_ALV_GRID_DISPLAY and related)**. ALV output with REUSE_ALV_* function modules. | `supported_not_recommended` | CL_SALV_TABLE (classic API) in classic code; Fiori elements list report for new development. *Limitation:* Field catalog and event logic must be ported. | CL_SALV_TABLE (classicAPI) | REUSE_ALV_GRID_DISPLAY is not listed in the classification file, so its use counts as Level C (internal object); SALV usage is Level B. | low | `documentation_verified` |
| REPL-046 | **CL_GUI_ALV_GRID and controls framework**. Editable ALV grids in custom containers (CL_GUI_CUSTOM_CONTAINER). | `not_available_in_cloud` | Fiori elements with RAP (editable tables, draft) or SAPUI5. *Limitation:* Requires SAP GUI; not usable in Fiori launchpad without SAP GUI for HTML. | CL_GUI_ALV_GRID (classicAPI); CL_GUI_CUSTOM_CONTAINER (classicAPI) | Level B (classic APIs). | high | `documentation_verified` |
| REPL-047 | **CL_SALV_TABLE (SALV) reports**. Simple ALV output through the SALV object model. | `not_available_in_cloud` | Keep in classic code (Level B); Fiori elements list report when the report is rebuilt. *Limitation:* Non-nominated ALV internal objects are Level C (SAP author reply). | CL_SALV_TABLE (classicAPI) | Level B: SAP's example of an implementation-stable classic technology with nominated classic APIs. | medium | `documentation_verified` |
| REPL-048 | **Web Dynpro ABAP and Floorplan Manager**. Web Dynpro components and FPM applications. | `not_available_in_cloud` | SAP Fiori elements on RAP; freestyle SAPUI5 for special cases. *Limitation:* Do not rewrite stable Web Dynpro apps only for fashion; rewrite when the process changes or Fiori is mandated. | none verified | Technology level per SAP Note 3578329 (not read; restricted access). | high | `partially_verified` |
| REPL-049 | **Business Server Pages (BSP)**. BSP applications with page fragments and MVC classes. | `not_available_in_cloud` | SAPUI5 application served from the ABAP repository or SAP BTP, consuming a RAP OData service. | none verified | Technology level per SAP Note 3578329 (not verified). | high | `expert_judgment` |
| REPL-050 | **Classic Gateway services built in SEGW (code-based DPC_EXT/MPC_EXT)**. OData V2 services generated in SEGW with hand-written data provider classes. | `supported_not_recommended` | RAP: CDS data model, behavior definition, service definition and service binding (OData V4 or V2). *Limitation:* Deep inserts, function imports and custom paging need RAP equivalents (deep create, actions, custom entities). | none verified | Technology level per SAP Note 3578329 (not verified); data access in the DPC decides the API level. | high | `partially_verified` |
| REPL-051 | **CDS views exposed with @OData.publish: true**. Auto-published OData V2 services from DDIC-based CDS views. | `supported_not_recommended` | RAP service definition and service binding on CDS view entities. *Limitation:* The status of @OData.publish in your release must be checked in the CDS annotation documentation. | none verified | Neutral; the underlying view decides. | medium | `requires_verification` |
| REPL-052 | **Value helps via F4 function modules and search helps**. F4IF_INT_TABLE_VALUE_REQUEST, search help exits, AT SELECTION-SCREEN ON VALUE-REQUEST. | `not_available_in_cloud` | CDS value help views referenced with @Consumption.valueHelpDefinition in the consumption layer. | F4IF_INT_TABLE_VALUE_REQUEST (classicAPI) | Level B for the function module. | low | `partially_verified` |
| REPL-053 | **Pop-up dialogs in logic (POPUP_TO_CONFIRM and similar)**. Confirmation pop-ups called from processing logic. | `not_available_in_cloud` | Fiori: action with parameters or confirmation handled by the UI; keep backend logic free of dialogs. *Limitation:* Dialogs inside logic also break background processing. | POPUP_TO_CONFIRM (classicAPI) | Level B in classic code. | low | `partially_verified` |
| REPL-054 | **Progress indicator (SAPGUI_PROGRESS_INDICATOR)**. Showing progress in SAP GUI during long runs. | `not_available_in_cloud` | Move long runs to application jobs or bgPF and show status via the application log. | SAPGUI_PROGRESS_INDICATOR (classicAPI) | Level B. | low | `partially_verified` |
| REPL-055 | **Excel download through GUI or OLE automation**. GUI_DOWNLOAD of tab-separated files or OLE2 Excel automation from reports. | `not_available_in_cloud` | Fiori elements table export; server-side XLSX creation with XCO_CP_XLSX (released). *Limitation:* XCO XLSX covers reading and writing worksheets, not every Excel feature. | XCO_CP_XLSX (released); GUI_DOWNLOAD (classicAPI) | GUI_DOWNLOAD Level B; OLE automation depends on SAP GUI. | medium | `partially_verified` |

### C. Data access (30 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-056 | **Direct SELECT on MARA (material general data)**. SELECT from MARA (material general data) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_Product. The repository lists several successors for MARA (multipleObjects), for example I_ProductProcurement and I_ProductQM, depending on the fields used. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_Product (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-057 | **Direct SELECT on MARC (plant data for material)**. SELECT from MARC (plant data for material) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_ProductPlantBasic. MARC also maps to other plant views (for example I_ProductPlantCosting, I_ProductPlantForecast) by field group. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_ProductPlantBasic (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-058 | **Direct SELECT on MARD (storage location data)**. SELECT from MARD (storage location data) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_ProductStorageLocationBasic. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_ProductStorageLocationBasic (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-059 | **Direct SELECT on MARM (units of measure for material)**. SELECT from MARM (units of measure for material) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_ProductUnitsOfMeasure. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_ProductUnitsOfMeasure (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-060 | **Direct SELECT on EKKO and EKPO (purchasing document header and item)**. SELECT from EKKO and EKPO (purchasing document header and item) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_PurchaseOrderAPI01, I_PurchaseOrderItemAPI01. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_PurchaseOrderAPI01 (released); I_PurchaseOrderItemAPI01 (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-061 | **Direct SELECT on EKET and EKBE (schedule lines and PO history)**. SELECT from EKET and EKBE (schedule lines and PO history) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_PurOrdScheduleLineAPI01, I_PurchaseOrderHistoryAPI01. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_PurOrdScheduleLineAPI01 (released); I_PurchaseOrderHistoryAPI01 (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-062 | **Direct SELECT on EBAN (purchase requisition)**. SELECT from EBAN (purchase requisition) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_PurchaseRequisitionItemAPI01. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_PurchaseRequisitionItemAPI01 (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-063 | **Direct SELECT on EINA and EINE (purchasing info record)**. SELECT from EINA and EINE (purchasing info record) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_PurchasingInfoRecordApi01. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_PurchasingInfoRecordApi01 (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-064 | **Direct SELECT on VBAK and VBAP (sales document header and item)**. SELECT from VBAK and VBAP (sales document header and item) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_SalesDocument, I_SalesDocumentItem. Sales-order-only views such as I_SalesOrder and I_SalesOrderItem are also released. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_SalesDocument (released); I_SalesDocumentItem (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-065 | **Direct SELECT on VBFA (sales document flow)**. SELECT from VBFA (sales document flow) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_SDDocumentMultiLevelProcFlow. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_SDDocumentMultiLevelProcFlow (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-066 | **Direct SELECT on LIKP and LIPS (delivery header and item)**. SELECT from LIKP and LIPS (delivery header and item) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_DeliveryDocument, I_DeliveryDocumentItem. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_DeliveryDocument (released); I_DeliveryDocumentItem (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-067 | **Direct SELECT on VBRK and VBRP (billing document header and item)**. SELECT from VBRK and VBRP (billing document header and item) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_BillingDocumentBasic, I_BillingDocumentItemBasic. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_BillingDocumentBasic (released); I_BillingDocumentItemBasic (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-068 | **Direct SELECT on BKPF and BSEG (accounting document header and item)**. SELECT from BKPF and BSEG (accounting document header and item) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_JournalEntry, I_OperationalAcctgDocItem. For universal journal line items (ACDOCA) the repository names I_JournalEntryItem, I_GLAccountLineItem and others. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_JournalEntry (released); I_OperationalAcctgDocItem (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-069 | **Direct SELECT on MKPF, MSEG and MATDOC (material documents)**. SELECT from MKPF, MSEG and MATDOC (material documents) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_MaterialDocumentHeader_2, I_MaterialDocumentItem_2. In S/4HANA, MKPF and MSEG are compatibility objects of the MATDOC data model. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_MaterialDocumentHeader_2 (released); I_MaterialDocumentItem_2 (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-070 | **Direct SELECT on KNA1 and LFA1 (customer and supplier general data)**. SELECT from KNA1 and LFA1 (customer and supplier general data) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_Customer, I_Supplier. Business partner data itself maps from BUT000 to I_BusinessPartner. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_Customer (released); I_Supplier (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-071 | **Direct SELECT on KNVV and LFM1 (customer sales area, supplier purchasing org)**. SELECT from KNVV and LFM1 (customer sales area, supplier purchasing org) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_CustomerSalesArea, I_SupplierPurchasingOrg. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_CustomerSalesArea (released); I_SupplierPurchasingOrg (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-072 | **Direct SELECT on T001, T005, TCURC, T006 (company code, country, currency, unit)**. SELECT from T001, T005, TCURC, T006 (company code, country, currency, unit) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_CompanyCode, I_Country, I_Currency, I_UnitOfMeasure. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_CompanyCode (released); I_Country (released); I_Currency (released); I_UnitOfMeasure (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-073 | **Direct SELECT on TCURR (exchange rates)**. SELECT from TCURR (exchange rates) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_ExchangeRateRawData. Exchange rate types (TCURV) map to I_ExchangeRateType. For calculations, CL_EXCHANGE_RATES is released but the repository does not name it as a table successor. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_ExchangeRateRawData (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-074 | **Direct SELECT on MCHA and MCH1 (batches)**. SELECT from MCHA and MCH1 (batches) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_Batch. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_Batch (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-075 | **Direct SELECT on AUFK, AFKO, AFPO (orders)**. SELECT from AUFK, AFKO, AFPO (orders) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_Order, I_ManufacturingOrder, I_ManufacturingOrderItem. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_Order (released); I_ManufacturingOrder (released); I_ManufacturingOrderItem (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-076 | **Direct SELECT on RESB (reservation items)**. SELECT from RESB (reservation items) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_ReservationDocumentItem. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_ReservationDocumentItem (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-077 | **Direct SELECT on SKA1, SKB1, CSKS (G/L accounts and cost centers)**. SELECT from SKA1, SKB1, CSKS (G/L accounts and cost centers) in custom code. | `supported_not_recommended` | Select from the released CDS view(s) named by the Cloudification Repository: I_GLAccountInChartOfAccounts, I_GLAccountInCompanyCode, I_CostCenter. *Limitation:* Released views can expose different field names, units and semantics; check field coverage and filter conditions before switching. Some legacy fields have no counterpart. | I_GLAccountInChartOfAccounts (released); I_GLAccountInCompanyCode (released); I_CostCenter (released) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-078 | **Direct SELECT on MSKA and stock tables**. SELECT on MSKA (sales order stock) or aggregating stock from MARD/MSKA/MCHB in custom code. | `supported_not_recommended` | MSKA maps to I_MaterialStock. In the public cloud file I_MaterialStock is itself deprecated with successor I_MaterialStock_2; in the private cloud file it is still released. Use I_MaterialStock_2 where available. *Limitation:* MCHB is not listed in either file; for batch stock check the stock views for your release. | I_MaterialStock (released in private cloud file; deprecated in public cloud file); I_MaterialStock_2 (released, public cloud file) | Reading the SAP table directly is Level C (conditionally clean; watch the changelog); writing it is Level D. Reading the released successor view is Level A. | medium | `documentation_verified` |
| REPL-079 | **Direct SELECT on tables with no successor in the repository**. SELECT on SAP tables such as MAKT, T001W, MBEW, MVKE, NAST, STXH, TVARVC, ADRC that are not listed in the Cloudification Repository files checked (December 2026). | `supported_not_recommended` | No verified released successor; see decision tree. Search released views by name or in I_APIsForCloudDevelopment (for example candidate views exist for product descriptions and plants) and confirm field coverage before use. *Limitation:* Being unlisted is not the same as being forbidden on-premise; it means no stability promise. | none verified | Unlisted objects count as internal: reading them is Level C. | medium | `requires_verification` |
| REPL-080 | **Writing SAP standard tables (INSERT, UPDATE, MODIFY, DELETE)**. Direct updates of SAP tables, for example to correct status fields or mass-change master data. | `supported_not_recommended` | Released RAP BOs via EML (for example I_ProductTP_2, I_PurchaseOrderTP_2) or classic BAPIs; data migration via the Migration Cockpit. *Limitation:* Some corrections have no API; then SAP support or standard correction reports are the route, not direct updates. | none verified | Level D: writes to SAP tables bypass business logic and are the most harmful pattern. | high | `documentation_verified` |
| REPL-081 | **RFC_READ_TABLE for remote table reads**. Calling RFC_READ_TABLE from external tools or other systems. | `deprecated` | Released OData APIs or CDS-based extraction; for replication use released extraction views with change data capture. *Limitation:* Status here reflects the noAPI classification, not a keyword-level deprecation. | none verified | Classified noAPI in objectClassifications_SAP.json: Level D, with no successor listed. | medium | `documentation_verified` |
| REPL-082 | **DDIC-based CDS views (DEFINE VIEW with @AbapCatalog.sqlViewName)**. CDS views of the first generation with a generated SQL view. | `obsolete` | CDS view entities (DEFINE VIEW ENTITY); SAP provides a migration path. *Limitation:* Using the generated SQL view name in ABAP code is obsolete since 7.56. | none verified | Level-neutral by itself; the views they read decide the level. | medium | `documentation_verified` |
| REPL-083 | **Extending CDS views with EXTEND VIEW**. Classic CDS view extensions (EXTEND VIEW) for DDIC-based views. | `supported_not_recommended` | EXTEND VIEW ENTITY on view entities that are released for extension (C0 contract). | none verified | Extending an unreleased SAP view is Level C/D depending on the object; C0-released extension points are Level A. | medium | `partially_verified` |
| REPL-084 | **Table maintenance generator (SM30) for custom configuration**. Maintenance views and SM30 dialogs for Z configuration tables. | `not_available_in_cloud` | RAP-based business configuration maintenance app (generated by ADT wizard) with transport recording. *Limitation:* The exact generator name and transport integration depend on release; verify in ADT. | none verified | Neutral for custom tables. | medium | `requires_verification` |
| REPL-085 | **Classic BW extractors (DataSources) for S/4HANA data**. Business Content or generic DataSources (RSO2) for BW extraction. | `context_dependent` | Released CDS extraction views with change data capture; SAP Datasphere or Business Data Cloud replication flows. | none verified | Classic DataSources are classified in SAP Note 3578329 (not read here); custom CDS with CDC on tables is Level C. | high | `partially_verified` |

### D. Function modules and BAPIs (24 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-086 | **BAPI_PO_CREATE1 / BAPI_PO_CHANGE / BAPI_PO_GETDETAIL1**. Create, change or read purchase orders with BAPIs. | `supported` | RAP BO interface I_PurchaseOrderTP_2 via EML. *Limitation:* Field coverage of the RAP BO and BAPI extension structures differ; test custom fields. | I_PurchaseOrderTP_2 (released) | BAPIs are classic APIs (Level B; labelled remote-enabled, and transactional-consistent for create/change). The RAP BO interface is Level A. | medium | `documentation_verified` |
| REPL-087 | **BAPI_PO_CREATE and BAPI_PO_GETDETAIL (old versions)**. Older PO BAPIs. | `deprecated` | BAPI_PO_CREATE1 / BAPI_PO_GETDETAIL1 (classic) or I_PurchaseOrderTP_2. | BAPI_PO_CREATE1 (classicAPI); BAPI_PO_GETDETAIL1 (classicAPI) | Classified noAPI: Level D. | medium | `documentation_verified` |
| REPL-088 | **BAPI_PR_CREATE / BAPI_PR_CHANGE / BAPI_PR_GETDETAIL**. Purchase requisition BAPIs. | `supported` | I_PurchaseRequisitionTP via EML; SAP tutorials show a wrapper first, then replacement with the released BO. *Limitation:* BAPI_REQUISITION_* versions are noAPI with BAPI_PR_* as successor. | I_PurchaseRequisitionTP (released) | Level B (transactional-consistent classic API); Level A after switching. | medium | `documentation_verified` |
| REPL-089 | **BAPI_GOODSMVT_CREATE**. Post goods movements. | `supported` | I_MaterialDocumentTP via EML. *Limitation:* Movement type coverage of the RAP BO must be checked per scenario. | I_MaterialDocumentTP (released) | Level B (remote-enabled classic API). | medium | `documentation_verified` |
| REPL-090 | **BAPI_SALESORDER_CREATEFROMDAT2**. Create sales orders. | `supported` | I_SalesOrderTP via EML. *Limitation:* BAPI_SALESORDER_CHANGE has no successor in the repository (classic API only). | I_SalesOrderTP (released) | Level B classic API. Older CREATEFROMDAT1 and CREATEFROMDATA are noAPI (Level D). | medium | `documentation_verified` |
| REPL-091 | **BAPI_MATERIAL_SAVEDATA and MATERIAL_MAINTAIN_DARK**. Create or change materials. | `supported` | I_ProductTP_2 via EML. | I_ProductTP_2 (released) | BAPI_MATERIAL_SAVEDATA Level B; MATERIAL_MAINTAIN_DARK is not classified (Level C). | medium | `documentation_verified` |
| REPL-092 | **BAPI_MATERIAL_GET_DETAIL / BAPI_MATERIAL_GETLIST**. Read materials. | `supported` | Released product views; the repository lists many successors (for example I_Product, I_ProductDescription, I_ProductPlantBasic). *Limitation:* Choose views by the fields actually used. | I_Product (released); I_ProductDescription (released); I_ProductPlantBasic (released) | Level B for the BAPIs. | low | `documentation_verified` |
| REPL-093 | **BAPI_ACC_DOCUMENT_POST / BAPI_ACC_DOCUMENT_CHECK**. Post accounting documents. | `context_dependent` | Public cloud file: I_JournalEntryTP. Private cloud file: no successor listed; the BAPI remains a classic API. *Limitation:* Successor differs between files; check your product. | I_JournalEntryTP (released) | Level B on-premise/private; Level A when using I_JournalEntryTP where available. | high | `documentation_verified` |
| REPL-094 | **BAPI_INCOMINGINVOICE_CREATE1**. Post supplier invoices. | `supported` | I_SupplierInvoiceTP (public cloud file). *Limitation:* Check the private cloud file for BDEF availability. | I_SupplierInvoiceTP (behavior definition released in public cloud file only) | Level B classic API. | medium | `documentation_verified` |
| REPL-095 | **BAPI_RESERVATION_CREATE1**. Create reservations. | `supported` | I_ReservationDocumentTP via EML. | I_ReservationDocumentTP (released) | Level B; old BAPI_RESERVATION_CREATE is noAPI without successor. | medium | `documentation_verified` |
| REPL-096 | **BAPI_BILLINGDOC_GETLIST / GETDETAIL**. Read billing documents. | `supported` | I_BillingDocument (released view). | I_BillingDocument (released) | Level B; BAPI_BILLINGDOC_CANCEL is noAPI (BAPI_BILLINGDOC_CANCEL1 is a classic API). | low | `documentation_verified` |
| REPL-097 | **Customer and vendor BAPIs (BAPI_CUSTOMER_CREATEFROMDATA, BAPI_VENDOR_CREATE, BAPI_CUSTOMER_GETDETAIL)**. Maintain or read customers and vendors. | `deprecated` | Business partner with customer/vendor integration: CVI_EI_ADAPTER (write) and CL_MDBPCVI_READER (read) as classic APIs; I_BusinessPartnerTP_3 is a released RAP BO. *Limitation:* Business partner is mandatory in S/4HANA; data model differs from KNA1/LFA1. | CVI_EI_ADAPTER (classicAPI); CL_MDBPCVI_READER (classicAPI); I_BusinessPartnerTP_3 (released) | The old BAPIs are noAPI (Level D). | high | `documentation_verified` |
| REPL-098 | **MD_STOCK_REQUIREMENTS_LIST_API**. Read stock/requirements list. | `supported` | I_SupplyDemandItemTP. | I_SupplyDemandItemTP (released) | Not in the classification file: Level C. | medium | `documentation_verified` |
| REPL-099 | **BAPIs with no released successor (for example BAPI_SALESORDER_CHANGE, BAPI_OUTB_DELIVERY_CREATE_SLS, BAPI_BATCH_CREATE, BAPI_ALM_ORDER_MAINTAIN)**. Classic BAPIs that the repository classifies as classic API only. | `supported` | Keep the BAPI behind a wrapper class (Level B) until SAP releases a successor; check released RAP BOs such as I_OutboundDeliveryTP or I_MaintenanceOrderTP for partial coverage. *Limitation:* A released BO with a similar name may not cover the same operation; verify the operation list. | none verified | Level B (classic API). | medium | `documentation_verified` |
| REPL-100 | **BAPI_TRANSACTION_COMMIT / BAPI_TRANSACTION_ROLLBACK**. Commit or roll back after BAPI calls. | `context_dependent` | Classic code: keep. RAP: never commit inside behavior handlers; use COMMIT ENTITIES outside RAP or let the framework commit. *Limitation:* Calling a BAPI that uses update tasks from RAP late save needs the patterns from SAP's wrapper tutorials. | BAPI_TRANSACTION_COMMIT (released) | Level A for the FM itself. | low | `documentation_verified` |
| REPL-101 | **CONVERSION_EXIT_ALPHA_INPUT / OUTPUT**. Add or remove leading zeros. | `supported_not_recommended` | String template option ALPHA = IN / OUT. | none verified | Classic API (Level B); private cloud file marks it notToBeReleasedStable. | low | `partially_verified` |
| REPL-102 | **UNIT_CONVERSION_SIMPLE**. Convert quantities between units. | `supported` | CL_UOM_CONVERSION (released). | CL_UOM_CONVERSION (released) | Level B for the FM. | low | `documentation_verified` |
| REPL-103 | **GUID_CREATE**. Create GUIDs. | `supported_not_recommended` | CL_SYSTEM_UUID (released). | CL_SYSTEM_UUID (released) | Classic API (Level B); notToBeReleased with successor CL_SYSTEM_UUID in both release files. | low | `documentation_verified` |
| REPL-104 | **CONVERT_DATE_TO_INTERNAL**. Convert external date format. | `supported` | CL_ABAP_DATFM (released). | CL_ABAP_DATFM (released) | Level B (classic API). | low | `documentation_verified` |
| REPL-105 | **Factory calendar FMs (DATE_CONVERT_TO_FACTORYDATE, FACTORYDATE_CONVERT_TO_DATE)**. Factory calendar arithmetic. | `supported` | CL_FHC_CALENDAR_RUNTIME (released). The repository shows a chain: the FMs point to CL_SCAL_API, which is itself deprecated in both release info files, with CL_FHC_CALENDAR_RUNTIME among its successors. *Limitation:* Always follow successor chains to the end. | CL_FHC_CALENDAR_RUNTIME (released); I_FactoryCalendarBasic (released, private cloud file) | Level B for the FMs. | low | `documentation_verified` |
| REPL-106 | **Change document FMs (CHANGEDOCUMENT_OPEN, CHANGEDOCUMENT_READ_HEADERS, CHANGEDOCUMENT_READ)**. Write and read change documents. | `supported` | CL_CHDO_WRITE_TOOLS and CL_CHDO_READ_TOOLS (the repository chains READ_HEADERS via CHANGEDOCUMENT_READ_ALL to CL_CHDO_READ_TOOLS). *Limitation:* Change document objects themselves must exist and be usable from your language version. | CL_CHDO_WRITE_TOOLS (released); CL_CHDO_READ_TOOLS (released) | Level B for the FMs. | medium | `documentation_verified` |
| REPL-107 | **READ_TEXT / SAVE_TEXT (SAPscript long texts)**. Read and save long texts. | `supported` | No verified released successor; see decision tree. Some RAP BOs expose text entities (for example in purchase order interfaces) - check the BO. | none verified | Level B (classic API; READ_TEXT labelled transactional-consistent). | medium | `documentation_verified` |
| REPL-108 | **SPELL_AMOUNT and other utility FMs not in the repository**. Utility FMs such as SPELL_AMOUNT, RP_CALC_DATE_IN_INTERVAL, CONVERT_TO_LOCAL_CURRENCY. | `supported_not_recommended` | No verified released successor; see decision tree. Candidates: date arithmetic in ABAP or XCO_CP_TIME; CL_EXCHANGE_RATES for currency (released, but not named as successor). | none verified | Not classified: Level C. | low | `requires_verification` |
| REPL-109 | **BAPI_USER_GET_DETAIL for the current user**. Reading user data of the logged-on user. | `supported_not_recommended` | CL_ABAP_CONTEXT_INFO for user ID, alias and formatted name of the current user; I_BusinessUserBasic-type views for other users (verify). *Limitation:* Not a full replacement for user administration data. | CL_ABAP_CONTEXT_INFO (released) | BAPI_USER_GET_DETAIL is a classic API (Level B). | low | `partially_verified` |

### E. Output and forms (5 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-110 | **SAPscript forms**. Forms built with SE71 and printed via OPEN_FORM/WRITE_FORM/CLOSE_FORM. | `context_dependent` | S/4HANA output management with Adobe-based forms; in SAP S/4HANA Cloud (public and private), only SAP Forms service by Adobe is available. *Limitation:* Layout re-creation is manual. | OPEN_FORM / WRITE_FORM / CLOSE_FORM (classicAPI) | Clean core level of SAPscript as a technology is set in SAP Note 3578329 (not read). The FMs are classic APIs. | high | `partially_verified` |
| REPL-111 | **Smart Forms**. Smart Forms (SMARTFORMS) called via SSF_FUNCTION_MODULE_NAME. | `context_dependent` | Output management with Adobe forms (form templates copied and adapted with key user apps where offered). | SSF_FUNCTION_MODULE_NAME (classicAPI) | Technology level per SAP Note 3578329 (not read); data retrieval in the driver decides the API level. | high | `partially_verified` |
| REPL-112 | **Adobe Forms with classic print programs (FP_JOB_OPEN, FP_FUNCTION_MODULE_NAME)**. Interactive Forms by Adobe driven from custom print programs. | `supported` | Output management integration (form templates with released form data provider); CL_FP_ADS_UTIL for rendering in ABAP Cloud. | CL_FP_ADS_UTIL (released); CL_FP_FDP_SERVICES (released); FP_JOB_OPEN (classicAPI) | Level B for the FMs. | medium | `partially_verified` |
| REPL-113 | **Output determination via NAST and condition technique**. Classic message control (NAST, transaction NACE) for output. | `context_dependent` | S/4HANA output management (BRFplus-based determination) where the application supports it. *Limitation:* Which application uses which framework depends on release and configuration. | none verified | Reading NAST directly is Level C (table not in the repository). | high | `requires_verification` |
| REPL-114 | **Spool and print handling (RSPO_* FMs, GET_PRINT_PARAMETERS)**. Direct spool creation and print parameter handling. | `not_available_in_cloud` | Print queues with CL_PRINT_QUEUE_UTILS; PDF merge with CL_RSPO_PDF_MERGER (both released). *Limitation:* Printing in ABAP Cloud is print-queue based; classic spool features differ. | CL_PRINT_QUEUE_UTILS (released); CL_RSPO_PDF_MERGER (released) | RSPO_SR_OPEN is a classic API (Level B). | medium | `partially_verified` |

### F. Integration (9 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-115 | **Custom RFC function modules as integration APIs**. Z RFC-enabled function modules called by external systems. | `supported_not_recommended` | Released OData or SOAP APIs from SAP Business Accelerator Hub; custom RAP services (OData V4) for custom logic; events for notifications. *Limitation:* RFC remains appropriate for some SAP-to-SAP scenarios; do not rewrite stable interfaces without a driver. | none verified | Custom RFC writing SAP tables is Level D; reading is Level C; calling released APIs is Level A. | medium | `partially_verified` |
| REPL-116 | **Outbound RFC with hard-coded destinations (CALL FUNCTION DESTINATION 'X')**. Calling remote systems by SM59 destination name in code. | `restricted` | Communication arrangements with CL_RFC_DESTINATION_PROVIDER (released in the public cloud file) and an RFC proxy from a service consumption model. *Limitation:* On-premise availability of the destination provider must be checked. | CL_RFC_DESTINATION_PROVIDER (released, public cloud file; not listed in private cloud file) | Neutral; destination handling decides governance. | medium | `partially_verified` |
| REPL-117 | **tRFC/qRFC (IN BACKGROUND TASK) for asynchronous work**. CALL FUNCTION ... IN BACKGROUND TASK and queued RFC. | `supported_not_recommended` | bgRFC or, in ABAP Cloud, the Background Processing Framework (bgPF) via CL_BGMC_PROCESS_FACTORY. *Limitation:* Exactly-once and in-order semantics must be designed explicitly. | CL_BGMC_PROCESS_FACTORY (released); IF_BGMC_OP_SINGLE (released) | Neutral. | medium | `partially_verified` |
| REPL-118 | **IDoc interfaces (ALE, MASTER_IDOC_DISTRIBUTE, IDoc extensions)**. Outbound and inbound IDocs, custom segments and user exits. | `supported` | Keep for B2B/EDI where partners require it; for new APIs prefer released OData/SOAP APIs and business events. | MASTER_IDOC_DISTRIBUTE (classicAPI); IDOC_INBOUND_ASYNCHRONOUS (classicAPI) | IDocs count as Level B (classic APIs); custom code inside IDoc exits follows its own level. | medium | `partially_verified` |
| REPL-119 | **SAP Process Integration / Process Orchestration (PI/PO)**. Middleware integration on SAP NetWeaver PI/PO. | `supported_not_recommended` | SAP Integration Suite (Cloud Integration, API Management, Event Mesh). | none verified | Middleware choice does not change the ABAP clean core level. | high | `documentation_verified` |
| REPL-120 | **ABAP proxies and SOAP consumer classes (SPROXY)**. Generated proxy classes for SOAP services. | `context_dependent` | Service consumption model for SOAP in ADT with CL_SOAP_DESTINATION_PROVIDER (released in public cloud file). | CL_SOAP_DESTINATION_PROVIDER (released, public cloud file) | Neutral. | medium | `partially_verified` |
| REPL-121 | **Polling jobs, change pointers and custom triggers for notifications**. Periodic jobs that look for changes and push them out. | `supported_not_recommended` | RAP business events (standard events of released BOs or custom events) published via SAP Event Mesh / Advanced Event Mesh. | CL_ABAP_BEHAVIOR_EVENT_HANDLER (released) | Neutral to positive (events of released BOs are Level A). | medium | `partially_verified` |
| REPL-122 | **CL_HTTP_CLIENT / IF_HTTP_CLIENT**. HTTP calls with the classic Internet Communication Framework client. | `supported_not_recommended` | CL_WEB_HTTP_CLIENT_MANAGER with IF_WEB_HTTP_CLIENT and a destination from CL_HTTP_DESTINATION_PROVIDER (communication arrangement). *Limitation:* create_by_url is for public or test endpoints only; productive calls use communication arrangements. | CL_WEB_HTTP_CLIENT_MANAGER (released); IF_WEB_HTTP_CLIENT (released); CL_HTTP_DESTINATION_PROVIDER (released, public cloud file) | CL_HTTP_CLIENT is a classic API (Level B, transactional-consistent); the repository names the concept Communication Targets as successor. | low | `documentation_verified` |
| REPL-123 | **HTTP handlers implementing IF_HTTP_EXTENSION (SICF)**. Custom ICF services. | `restricted` | HTTP service with IF_HTTP_SERVICE_EXTENSION (released); for business data prefer RAP OData services. | IF_HTTP_SERVICE_EXTENSION (released) | IF_HTTP_EXTENSION is a classic API (Level B). | medium | `documentation_verified` |

### G. Enhancements and extensions (10 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-124 | **Modifications of SAP objects**. Changing SAP source code via the modification assistant or repairs. | `supported_not_recommended` | Released BAdIs and extension points; key user extensibility; side-by-side extensions. *Limitation:* Each upgrade requires SPAU adjustment. | none verified | Level D. | high | `documentation_verified` |
| REPL-125 | **Implicit enhancements (enhancement points at start/end of routines)**. Implicit enhancement implementations. | `supported_not_recommended` | Released BAdIs; if none, a classic explicit BAdI; else re-design. | none verified | Level D (SAP's level definitions). | high | `documentation_verified` |
| REPL-126 | **Explicit enhancement points and sections**. Explicit ENHANCEMENT-POINT/SECTION implementations. | `supported_not_recommended` | Released BAdIs. | none verified | Level D per SAP's level definitions. | medium | `documentation_verified` |
| REPL-127 | **Customer exits (CMOD/SMOD, CALL CUSTOMER-FUNCTION)**. Function-module exits activated via CMOD projects. | `context_dependent` | Released BAdIs where SAP offers them; otherwise keep the exit with minimal logic delegating to a class. *Limitation:* SAP lists the calling statement CALL CUSTOMER-FUNCTION as obsolete; implementing an existing exit in a CMOD project is still possible and is not itself marked obsolete. | none verified | CALL CUSTOMER-FUNCTION is on SAP's obsolete list; the exit's clean core level depends on classification (verify). | medium | `partially_verified` |
| REPL-128 | **Form-based user exits in SD (USEREXIT_* in MV45AFZZ and similar)**. Implementing user exit includes in SD programs. | `context_dependent` | Released BAdIs such as SD_SLS_MODIFY_HEAD and SD_SLS_CHECK_HEAD where they cover the need; otherwise keep the user exit. | SD_SLS_MODIFY_HEAD (released); SD_SLS_CHECK_HEAD (released) | SAP Note 3589866 classifies these user exits as acceptable; implicit enhancements inside them stay Level D. | medium | `documentation_verified` |
| REPL-129 | **Classic BAdIs (CL_EXITHANDLER, SE18 classic)**. Classic BAdI definitions and implementations. | `supported` | New (kernel) BAdIs and released BAdIs (GET BADI / CALL BADI). | CL_EXITHANDLER (classicAPI) | Level B where the BAdI is a classic API; released BAdIs Level A. | low | `partially_verified` |
| REPL-130 | **ME_PROCESS_PO_CUST for purchase order checks and defaults**. Classic BAdI for purchase order processing. | `supported_not_recommended` | Released MM_PUR_S4_PO_* BAdIs (for example MM_PUR_S4_PO_CHECK_ALL_ITEMS, MM_PUR_S4_PO_MODIFY_HEADER, MM_PUR_S4_PO_FLDCNTRL_SIMPLE). *Limitation:* The released BAdIs run in specific phases; map each method. | MM_PUR_S4_PO_OPEN (released, named successor); MM_PUR_S4_PO_CHECK_ALL_ITEMS (released); MM_PUR_S4_PO_MODIFY_HEADER (released) | Unreleased (notToBeReleased) BAdI: Level C; released BAdIs Level A. | medium | `documentation_verified` |
| REPL-131 | **Business Transaction Events (BTE, FIBF)**. Open FI event function modules. | `context_dependent` | Released BAdIs where available; otherwise keep BTEs with minimal logic. | none verified | Not assessed in sources read. | medium | `requires_verification` |
| REPL-132 | **Append structures and customer includes on SAP tables**. APPEND structures adding Z fields to SAP tables. | `context_dependent` | Key user custom fields (Custom Fields app) or developer extensibility on extension-enabled (C0) objects. | none verified | Appends on non-extensible tables are not Level A; level depends on use (verify per SAP guide). | medium | `requires_verification` |
| REPL-133 | **Screen enhancements and modifications of SAP dynpros**. Customer subscreens or modified SAP screens. | `context_dependent` | Key user UI adaptation; Fiori app extensions; custom fields with UI exposure. *Limitation:* SAP documents ME_GUI_PO_CUST for classic purchasing, but no release or Classic API classification was confirmed in the checked datasets. | none verified | For a classic subscreen BAdI, verify the exact classification before assigning Level B; screen modifications are Level D. | medium | `requires_verification` |

### H. Background processing and mass changes (6 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-134 | **Background jobs via JOB_OPEN / JOB_SUBMIT / JOB_CLOSE and SM36**. Scheduling reports programmatically or manually. | `supported` | Application jobs: job class implementing IF_APJ_RT_RUN, job catalog and template (CL_APJ_DT_CREATE_CONTENT), scheduling with CL_APJ_RT_API. *Limitation:* IF_APJ_JT_CHECK is deprecated in favour of IF_APJ_JT_CHECK_20. | CL_APJ_RT_API (classicAPI successor named for JOB_OPEN); IF_APJ_RT_RUN (released); CL_APJ_DT_CREATE_CONTENT (released) | Level B (classic APIs). | medium | `documentation_verified` |
| REPL-135 | **SUBMIT of reports**. SUBMIT report WITH ... AND RETURN or VIA JOB. | `not_available_in_cloud` | Call class methods directly; schedule application jobs. | none verified | Submitting SAP reports is Level C (internal objects). | medium | `partially_verified` |
| REPL-136 | **CALL TRANSACTION and batch input (BDC)**. Simulating dialog input with BDC tables or batch input sessions. | `supported_not_recommended` | Released RAP BOs via EML or classic BAPIs; for initial data load, the Migration Cockpit. *Limitation:* Screen changes break BDC; no technical replacement for UI automation. | BDC_OPEN_GROUP / BDC_INSERT (classicAPI) | Screen-dependent automation is fragile; calling SAP transactions is Level C. | high | `partially_verified` |
| REPL-137 | **LSMW for data migration**. Legacy System Migration Workbench projects. | `supported_not_recommended` | SAP S/4HANA Migration Cockpit. *Limitation:* LSMW status in your release must be checked in the simplification list. | none verified | Not an ABAP level topic. | medium | `requires_verification` |
| REPL-138 | **Parallel processing with CALL FUNCTION STARTING NEW TASK / SPTA**. aRFC-based parallelization. | `restricted` | CL_ABAP_PARALLEL (released) or bgPF for decoupled steps. | CL_ABAP_PARALLEL (released); IF_ABAP_PARALLEL (released) | Neutral. | medium | `partially_verified` |
| REPL-139 | **IN UPDATE TASK function modules**. Update function modules for deferred database changes. | `context_dependent` | In RAP: save sequence (save/save_modified); outside RAP: CL_ABAP_TX phases; bgPF for follow-up work. | CL_ABAP_TX (released) | Neutral; calling SAP BAPIs that use update tasks inside RAP needs care (SAP wrapper tutorials). | high | `partially_verified` |

### I. Logging (2 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-140 | **Application log via BAL_* FMs (BAL_LOG_CREATE, BAL_LOG_MSG_ADD, BAL_DB_SAVE)**. Classic application log API. | `supported` | CL_BALI_LOG with header, message, free text and exception setters, saved via CL_BALI_LOG_DB; XCO_CP_BAL for reading. | CL_BALI_LOG; CL_BALI_LOG_DB; CL_BALI_MESSAGE_SETTER; XCO_CP_BAL (released) | BAL FMs are classic APIs (Level B). | low | `documentation_verified` |
| REPL-141 | **Custom Z log tables and WRITE protocols**. Logging to Z tables or list output. | `supported_not_recommended` | Application log (CL_BALI_*) attached to application jobs. | CL_BALI_LOG (released) | Neutral. | low | `partially_verified` |

### J. Number ranges (2 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-142 | **NUMBER_GET_NEXT**. Draw numbers from number range objects. | `supported` | CL_NUMBERRANGE_RUNTIME (successor named in repository). *Limitation:* In RAP use early or late numbering in the behavior definition. | CL_NUMBERRANGE_RUNTIME | Classic API (Level B). | low | `documentation_verified` |
| REPL-143 | **Number range maintenance (SNRO, NUMBER_RANGE_ENQUEUE and interval FMs)**. Maintaining objects and intervals in code or SNRO. | `supported` | CL_NUMBERRANGE_OBJECTS and CL_NUMBERRANGE_INTERVALS. | CL_NUMBERRANGE_OBJECTS (released); CL_NUMBERRANGE_INTERVALS | Level B for the FMs. | low | `documentation_verified` |

### K. Locks (1 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-144 | **Generated ENQUEUE_/DEQUEUE_ function modules**. Calling lock FMs of lock objects. | `restricted` | CL_ABAP_LOCK_OBJECT_FACTORY for custom lock objects; RAP lock master with ETag for BO data. | CL_ABAP_LOCK_OBJECT_FACTORY (released); IF_ABAP_LOCK_OBJECT (released) | Locking SAP lock objects that are not released is Level C (not in the repository). | low | `partially_verified` |

### L. Authorization (2 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-145 | **AUTHORITY-CHECK with SAP authorization objects**. Explicit checks in code. | `restricted` | In ABAP Cloud, only released authorization objects (for example M_BEST_EKO, F_BKPF_BUK, V_VBAK_VKO); in RAP, authorization master and global/instance authorization; CDS DCL for reads. | M_BEST_EKO (released); F_BKPF_BUK (released); V_VBAK_VKO (released) | Using unreleased objects is Level C. | medium | `documentation_verified` |
| REPL-146 | **Transaction code checks and report-level authorization**. AUTHORITY-CHECK on S_TCODE or custom checks only at report start. | `not_available_in_cloud` | Business catalogs and IAM apps; RAP authorization; CDS access controls. *Limitation:* IAM concepts differ by product. | none verified | S_TCODE not in the repository: Level C. | medium | `requires_verification` |

### M. File handling (5 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-147 | **GUI_UPLOAD / GUI_DOWNLOAD and CL_GUI_FRONTEND_SERVICES**. Frontend file transfer through SAP GUI. | `not_available_in_cloud` | Fiori upload (for example attachment or file upload in RAP via large objects / stream fields) and XCO_CP_XLSX for spreadsheets. | XCO_CP_XLSX (released); GUI_UPLOAD (classicAPI) | Level B for the classic APIs. | medium | `partially_verified` |
| REPL-148 | **Server files with OPEN DATASET / TRANSFER / READ DATASET**. Application server file access. | `not_available_in_cloud` | APIs or events; if files are unavoidable, cloud storage via integration services; on-premise keep with logical file names. | none verified | File interfaces are Level C/D in the decision tree depending on what they write. | medium | `partially_verified` |
| REPL-149 | **Excel processing via ALSM_EXCEL_TO_INTERNAL_TABLE, TEXT_CONVERT_XLS_TO_SAP or OLE**. Spreadsheet uploads. | `supported_not_recommended` | XCO_CP_XLSX (released) to read and write XLSX. | XCO_CP_XLSX (released) | FMs not in the repository: Level C. | low | `documentation_verified` |
| REPL-150 | **CSV parsing with SPLIT and hand-written logic**. Manual CSV parsing. | `supported_not_recommended` | CL_CSV_FACTORY (released in public cloud file). *Limitation:* Check availability in private cloud/on-premise. | CL_CSV_FACTORY (released, public cloud file) | Neutral. | low | `partially_verified` |
| REPL-151 | **Logical file names (FILE_GET_NAME)**. Platform-independent paths. | `supported` | Keep for on-premise file interfaces; for cloud, avoid server files. | FILE_GET_NAME (classicAPI) | Level B. | low | `documentation_verified` |

### N. Email (2 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-152 | **Mail sending with SO_NEW_DOCUMENT_ATT_SEND_API1 / SO_DOCUMENT_SEND_API1**. Classic SAPconnect FMs. | `supported_not_recommended` | CL_BCS_MAIL_MESSAGE (successor named in repository) with CL_BCS_MAIL_TEXTPART and CL_BCS_MAIL_BINARYPART. | CL_BCS_MAIL_MESSAGE (released); CL_BCS_MAIL_TEXTPART (released) | Classic APIs (Level B). | low | `documentation_verified` |
| REPL-153 | **CL_BCS and CL_DOCUMENT_BCS**. Object-oriented BCS mail API. | `supported` | CL_BCS_MAIL_MESSAGE. | CL_BCS_MAIL_MESSAGE (released) | Classic APIs (Level B); notToBeReleased with successor. | low | `documentation_verified` |

### O. XML and JSON (2 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-154 | **CL_IXML / IF_IXML**. iXML DOM library. | `supported` | CL_IXML_CORE / IF_IXML_CORE; sXML (CL_SXML_STRING_WRITER/READER); CALL TRANSFORMATION. | CL_IXML_CORE (released); IF_IXML_CORE (released); CL_SXML_STRING_WRITER (released) | Classic API (Level B). | low | `documentation_verified` |
| REPL-155 | **Hand-built JSON strings and CL_XML_DOCUMENT**. Concatenating JSON or using old XML helper classes. | `supported_not_recommended` | /UI2/CL_JSON, XCO_CP_JSON, or CALL TRANSFORMATION with JSON writer (sXML). | /UI2/CL_JSON (released); XCO_CP_JSON (released) | CL_XML_DOCUMENT not in the repository: Level C. | low | `partially_verified` |

### P. Date, time and utilities (5 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-156 | **Code page conversion (SCMS_* FMs, CL_ABAP_CONV_IN_CE / OUT_CE)**. Converting strings and xstrings. | `supported_not_recommended` | CL_ABAP_CONV_CODEPAGE (released). | CL_ABAP_CONV_CODEPAGE (released) | Classic APIs (Level B). | low | `partially_verified` |
| REPL-157 | **Timestamps via CONVERT TIME STAMP plus own time zone logic**. Manual time zone handling. | `supported` | CL_ABAP_TSTMP, utclong and XCO_CP_TIME. | CL_ABAP_TSTMP (released); CL_ABAP_UTCLONG (released); XCO_CP_TIME (released) | Neutral. | low | `partially_verified` |
| REPL-158 | **Random numbers via QF05_RANDOM* or custom generators**. Random value FMs. | `supported_not_recommended` | CL_ABAP_RANDOM_INT, CL_ABAP_RANDOM (released). | CL_ABAP_RANDOM_INT (released) | FMs not in repository: Level C. | low | `partially_verified` |
| REPL-159 | **POSIX regular expressions**. FIND/REPLACE REGEX with POSIX syntax. | `supported_not_recommended` | PCRE syntax (PCRE addition, CL_ABAP_REGEX=>create_pcre). *Limitation:* Newer ABAP documentation discourages POSIX in favour of PCRE; the exact status (obsolete or not) was not re-read in this research session. | CL_ABAP_REGEX (released) | Neutral. | low | `requires_verification` |
| REPL-160 | **Hash and HMAC with custom code or unreleased FMs**. Own hashing logic. | `supported_not_recommended` | CL_ABAP_MESSAGE_DIGEST and CL_ABAP_HMAC (released). | CL_ABAP_MESSAGE_DIGEST (released); CL_ABAP_HMAC (released) | Neutral. | low | `partially_verified` |

### Q. Development process (3 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-161 | **SAP GUI tools (SE80, SE38, SE24) for development**. Form-based workbench. | `context_dependent` | ABAP Development Tools (Eclipse; VS Code ADT where available). | none verified | Neutral. | low | `documentation_verified` |
| REPL-162 | **Code Inspector / SLIN-only quality checks**. Classic quality checks. | `supported_not_recommended` | ATC with clean core checks and variants such as ABAP_CLOUD_READINESS. | none verified | Supports level measurement. | low | `documentation_verified` |
| REPL-163 | **Classic transport management only (CTS without Git)**. Transport-only lifecycle. | `context_dependent` | CTS remains standard on-premise; gCTS/abapGit for Git-based workflows. | none verified | Neutral. | medium | `partially_verified` |

### R. Workflow (1 entries)

| ID | Legacy approach | Status | Modern alternative | Verified successor objects | Clean core impact | Complexity | Verification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REPL-164 | **SAP Business Workflow custom templates and SAP_WAPI_* calls**. Classic workflow started via SAP_WAPI_CREATE_EVENT or SAP_WAPI_START_WORKFLOW. | `context_dependent` | Flexible workflows where SAP offers them; RAP business events plus SAP Build Process Automation for custom flows. *Limitation:* Mapping of each workflow template needs functional analysis. | SAP_WAPI_CREATE_EVENT (classicAPI) | Classic APIs (Level B). | high | `requires_verification` |

## 7. Patterns behind the rows

Most rows follow one of six patterns. Knowing them lets you handle legacy objects that the catalogue does not list.

| Pattern | Typical rows | What to do |
| --- | --- | --- |
| Obsolete syntax with a direct modern form | Header lines, OCCURS, MOVE, REFRESH, DESCRIBE TABLE | Refactor mechanically, ideally with ADT quick fixes, and cover with unit tests first |
| SAP table read with a released view | EKKO, VBAK, BSEG, MATDOC | Switch to the view named in the repository; map fields; compare results on real data |
| Classic API with a released RAP BO | BAPI_PO_CREATE1, BAPI_GOODSMVT_CREATE | Keep the BAPI (Level B) behind a wrapper until you can move to EML on the RAP BO interface |
| Classic API with no successor | BAPI_SALESORDER_CHANGE, READ_TEXT | Keep it in classic code or wrap it; record the gap; re-check the repository each release |
| Internal object, not listed | REUSE_ALV_GRID_DISPLAY, MAKT, NAST | Level C: search for a released alternative; if none, isolate the access in one class |
| Classic technology without an ABAP Cloud equivalent | Dynpro, WRITE lists, SUBMIT, SAPscript | Redesign with RAP, Fiori elements, application jobs or output management when the scenario is rebuilt |

> **Technical restriction:** In ABAP for Cloud Development, executable programs, WRITE, MOVE, DESCRIBE TABLE and USING CLIENT are not allowed, and classes such as CL_SALV_TABLE and CL_IXML are not released (SRC-CLOUD-003).

## 8. Worked examples

None of the code below was executed, syntax-checked or activated. No SAP system was available. The custom object names (Z...) are examples.

### 8.1 Header line and FORM routine to a class method (REPL-001, REPL-005, REPL-009)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (any release with ABAP 7.40 SP08 or higher syntax) |
| Target release | SAP S/4HANA 2022 or higher for the ABAP Cloud variant |
| ABAP language version | Standard ABAP before; ABAP for Cloud Development after |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Custom table type ZTT_ORDER_ITEMS with components AMOUNT and CURRENCY (example) |
| Required released APIs | None |
| Clean Core | Level-neutral refactoring; enables Level A |
| Known limitations | Currency handling is simplified; amounts in different currencies are summed only per currency |
| Verification | Illustrative or pseudocode |

Before (legacy pattern):

```abap
DATA: gt_items TYPE ztt_order_items WITH HEADER LINE,
      gv_total TYPE p LENGTH 15 DECIMALS 2.

PERFORM calc_total TABLES gt_items CHANGING gv_total.

FORM calc_total TABLES pt_items STRUCTURE gt_items
                CHANGING pv_total.
  CLEAR pv_total.
  LOOP AT pt_items.
    ADD pt_items-amount TO pv_total.
  ENDLOOP.
ENDFORM.
```

After (modern pattern):

```abap
CLASS zcl_order_calculator DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_amount TYPE p LENGTH 15 DECIMALS 2.
    METHODS calc_total
      IMPORTING items         TYPE ztt_order_items
      RETURNING VALUE(result) TYPE ty_amount.
ENDCLASS.

CLASS zcl_order_calculator IMPLEMENTATION.
  METHOD calc_total.
    result = REDUCE #( INIT sum = CONV ty_amount( 0 )
                       FOR item IN items
                       NEXT sum += item-amount ).
  ENDMETHOD.
ENDCLASS.
```

What changed: no header line, no TABLES parameter, a typed RETURNING parameter, a constructor expression instead of ADD, and a class that ABAP Unit can test.

### 8.2 Direct SELECT on EKKO/EKPO to released CDS views (REPL-060)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise, Private Edition, Public Edition) |
| Target release | SAP S/4HANA 2022 or higher for ABAP for Cloud Development |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | None custom |
| Required released APIs | I_PurchaseOrderAPI01, I_PurchaseOrderItemAPI01 (released per Cloudification Repository, 2026-12-15) |
| Clean Core | Before: Level C (table read). After: Level A |
| Known limitations | The field and association names used below are typical of these views but were not checked in a system; open each view in ADT and adjust |
| Verification | Requires target-system verification |

Before:

```abap
SELECT k~ebeln, p~ebelp, p~matnr, p~menge, p~meins
  FROM ekko AS k
  INNER JOIN ekpo AS p ON p~ebeln = k~ebeln
  WHERE k~lifnr = @lv_supplier
  INTO TABLE @DATA(lt_items).
```

After:

```abap
SELECT item~PurchaseOrder,
       item~PurchaseOrderItem,
       item~Material,
       item~OrderQuantity,
       item~PurchaseOrderQuantityUnit
  FROM I_PurchaseOrderItemAPI01 AS item
  INNER JOIN I_PurchaseOrderAPI01 AS po
    ON po~PurchaseOrder = item~PurchaseOrder
  WHERE po~Supplier = @lv_supplier
  INTO TABLE @DATA(lt_items).
```

> **Unverified:** The element names in the "after" query must be confirmed in the target system. The repository confirms only that the views exist, are released and are the successors of EKKO and EKPO.

### 8.3 Application log FMs to CL_BALI_LOG (REPL-140)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | Release where CL_BALI_LOG is released (both release info files list it as released on 2026-12-15) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Application log object ZORDERS with subobject IMPORT (example, created in ADT) |
| Required released APIs | CL_BALI_LOG, CL_BALI_HEADER_SETTER, CL_BALI_FREE_TEXT_SETTER, CL_BALI_LOG_DB |
| Clean Core | Before: Level B (classic APIs). After: Level A |
| Known limitations | The severity constant name is an assumption; check interface IF_BALI_CONSTANTS in your system |
| Verification | Requires target-system verification |

```abap
TRY.
    DATA(log) = cl_bali_log=>create( ).
    log->set_header( header = cl_bali_header_setter=>create(
                                  object      = 'ZORDERS'
                                  subobject   = 'IMPORT'
                                  external_id = CONV #( lv_file_id ) ) ).
    log->add_item( item = cl_bali_free_text_setter=>create(
                              severity = if_bali_constants=>c_severity_error
                              text     = |Order { lv_order } rejected| ) ).
    cl_bali_log_db=>get_instance( )->save_log( log = log ).
  CATCH cx_bali_runtime INTO DATA(error).
    " react, for example by raising a class-based exception
ENDTRY.
```

### 8.4 SAPconnect function modules to CL_BCS_MAIL_MESSAGE (REPL-152)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | Release where CL_BCS_MAIL_MESSAGE is released (both release info files, 2026-12-15) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | None custom |
| Required released APIs | CL_BCS_MAIL_MESSAGE, CL_BCS_MAIL_TEXTPART |
| Clean Core | Before: Level B. After: Level A |
| Known limitations | Mail sending must be configured in the system; addresses below are placeholders |
| Verification | Requires target-system verification |

```abap
TRY.
    DATA(mail) = cl_bcs_mail_message=>create_instance( ).
    mail->set_sender( 'noreply@example.com' ).
    mail->add_recipient( 'buyer@example.com' ).
    mail->set_subject( 'Purchase order created' ).
    mail->set_main( cl_bcs_mail_textpart=>create_instance(
                      iv_content      = '<p>The order was created.</p>'
                      iv_content_type = 'text/html' ) ).
    mail->send( IMPORTING et_status = DATA(status) ).
  CATCH cx_bcs_mail INTO DATA(mail_error).
    " log the error with CL_BALI_LOG
ENDTRY.
```

## 9. Best practices

- Start from ATC findings (variant ABAP_CLOUD_READINESS or the clean core check variant), not from a list of objects you remember. ATC shows what your code really uses (SRC-CLOUD-003, SRC-CC-002).
- Look up every SAP object in the Cloudification Repository file that matches your product. Follow successor chains to the end (see [SAP-REPL-SUCCESSORS-001](02-how-to-find-successors.md)).
- Refactor obsolete syntax first. It is cheap, low-risk and makes the later API switch easier to review.
- Put each classic API or table read that you must keep into one class. One place to change later is worth more than a perfect first version ([SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)).
- Compare data before switching a report from a table to a released view. Released views can filter, aggregate or rename fields.
- Record every "none verified" row as an open item and re-check it at each SAP release.

## 10. Common mistakes

- Calling a classic technology "obsolete". SAP's documentation says only specific dynpro and list statements are obsolete, not classic dynpros or lists themselves (SRC-REPL-010).
- Taking the successor from a blog or memory instead of the repository file for your product. The public and private cloud files differ: BAPI_ACC_DOCUMENT_POST has I_JournalEntryTP as successor in the public cloud file and none in the private cloud file.
- Stopping at the first successor. CL_SCAL_API is the named successor of the factory calendar function modules, but in both release info files it is itself deprecated, with CL_FHC_CALENDAR_RUNTIME among its successors.
- Assuming "not listed" means "forbidden". It means "no stability promise" (Level C) in classic ABAP. In ABAP Cloud, any object that is not released cannot be used.
- Rewriting BAPI calls to RAP BO interfaces without checking that the BO supports the same operation and fields.
- Treating a released view as a drop-in for a table with `SELECT *`. List the fields you need.

## 11. Anti-patterns

- **Big-bang syntax modernisation without tests.** Mechanical refactoring can change behaviour (for example implicit header line reads). Add characterisation tests first.
- **Copying SAP code to avoid an unreleased object.** A copy is not released either, and it stops receiving SAP corrections.
- **Wrapping everything.** A wrapper for an object that already has a released successor adds code and hides the real fix.

## 12. Security considerations

- Moving from direct table reads to released views can change authorization behaviour. Many released views carry CDS access controls; direct table reads do not. Test with real roles ([SAP-CDS-DCL-001](../05-CDS/04-access-control.md) explains the mechanism).
- Dynamic SQL built from user input must be validated with CL_ABAP_DYN_PRG in any language version (REPL-038).
- HTTP and RFC calls move from hard-coded destinations to communication arrangements, which separates credentials from code (REPL-116, REPL-122).

## 13. Testing strategies

- Write ABAP Unit tests around the old code before refactoring, then keep them green.
- For data access changes, run old and new selection side by side on the same data and compare row counts and key figures.
- For BAPI to RAP BO changes, test the full business flow, including follow-on documents and output.

## 14. Real-world enterprise scenarios

- **Retail replenishment report:** reads MARA, MARC, EKKO and EKPO, writes an ALV list and is scheduled with JOB_OPEN. Rows REPL-056 to REPL-060, REPL-045 and REPL-134 give the path: released product and purchasing views, a Fiori elements list report, and an application job.
- **Procurement integration:** an inbound file creates purchase orders with BAPI_PO_CREATE1 and sends emails with SO_NEW_DOCUMENT_ATT_SEND_API1. Rows REPL-086, REPL-152 and REPL-148 apply: keep the BAPI behind a wrapper now, plan I_PurchaseOrderTP_2, switch email to CL_BCS_MAIL_MESSAGE, and replace the file with an API where the sender can call one.
- **Finance posting tool:** posts with BAPI_ACC_DOCUMENT_POST in a Private Edition system. Row REPL-093 shows why: the private cloud file lists no successor, so the BAPI stays (Level B) and is wrapped.

## 15. Exercises with reference solutions

1. **Classify a statement.** Your code uses `DESCRIBE TABLE lt_data LINES lv_count`. What status and alternative apply? *Solution:* REPL-016: `not_available_in_cloud`; use `lines( lt_data )`. It is invalid in ABAP for Cloud Development but not on SAP's obsolete list.
2. **Find a successor.** Which released view replaces direct reads of LIPS? *Solution:* REPL-066: I_DeliveryDocumentItem, released in both files.
3. **Handle a gap.** Your code calls READ_TEXT. What do you do in a Private Edition ABAP Cloud project? *Solution:* REPL-107: no verified released successor; READ_TEXT is a classic API (Level B). Wrap it in a released custom class, check whether the RAP BO you use exposes texts, and re-check the repository at each release.
4. **Rate a forms solution.** A customer prints invoices with Smart Forms on S/4HANA 2023 on-premise and plans to move to Cloud Private Edition. What changes? *Solution:* REPL-111: SAP Learning states that only SAP Forms service by Adobe is available in SAP S/4HANA Cloud editions; plan the move to output management with Adobe-based forms.
5. **Explain a status.** Why is CL_SALV_TABLE marked `not_available_in_cloud` and not `obsolete`? *Solution:* It is a classic API (Level B) in the classification file and is not on SAP's obsolete list, but it is not released for ABAP Cloud (REPL-047).

## 16. Interview questions and answers

1. **Q:** What is the difference between an obsolete and a deprecated ABAP element? **A:** Obsolete elements are on SAP's obsolete list in the keyword documentation; they exist for compatibility and are mostly forbidden in classes. Deprecated is SAP's marking for elements or released objects that still work but should be replaced, for example GET REFERENCE in ABAP Cloud or a released object with state deprecated in the Cloudification Repository.
2. **Q:** Where do you find the released successor of a BAPI? **A:** In the Cloudification Repository files on GitHub, or in the system through the released view I_APIsWithCloudDevSuccessor. ATC findings also show successors.
3. **Q:** Is a direct SELECT on BSEG forbidden in S/4HANA on-premise? **A:** No. In classic ABAP it is allowed and rated Level C. In ABAP Cloud it is not possible; use I_OperationalAcctgDocItem.
4. **Q:** What do you do when an object has no released successor? **A:** Check for a classic API, wrap it in a released custom object if needed, document the gap, request the API from SAP, and use the decision tree to choose the least harmful option.
5. **Q:** Why should you not rewrite every classic dynpro now? **A:** Classic dynpros are supported in Standard ABAP. Rewrite when the process changes, when Fiori is required, or when the clean core target requires it.

## 17. Mastery checklist

- [ ] I can explain each value of the status vocabulary and give an example.
- [ ] I can look up any SAP object in the correct Cloudification Repository file.
- [ ] I can follow a successor chain and spot differences between the public and private cloud files.
- [ ] I can rate a legacy approach on the clean core levels A to D.
- [ ] I can refactor header lines, FORM routines and TABLES parameters to modern ABAP.
- [ ] I can plan a BAPI-to-RAP-BO move, including a wrapper phase.
- [ ] I can say when a legacy approach should stay.

## 18. Related topics

- [SAP-REPL-SUCCESSORS-001: How to find successors](02-how-to-find-successors.md)
- [SAP-CC-DECISIONS-001: Clean core decision trees](../03-Clean-Core/03-clean-core-decision-trees.md)
- [SAP-CC-WRAPPER-001: Wrapper pattern](../03-Clean-Core/04-wrapper-pattern.md)
- [SAP-CLOUD-RELEASED-APIS-001: Released APIs and release contracts](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)
- [SAP-ABAP-CLEAN-001: Clean ABAP](../02-Modern-ABAP/05-clean-abap.md)
- [SAP-CDS-VDM-001: VDM and released CDS views](../05-CDS/05-vdm-and-released-cds-views.md)
- [SAP-RAP-EVENTS-001: RAP business events](../06-RAP/07-business-events.md)

## 19. Official documentation and references

- SAP Cloudification Repository, files objectReleaseInfoLatest.json, objectReleaseInfo_PCELatest.json and objectClassifications_SAP.json (SRC-REPL-001, SRC-CLOUD-004, SRC-CC-003).
- ABAP Keyword Documentation, obsolete language elements and sub-pages (SRC-REPL-002 to SRC-REPL-012, SRC-REPL-014, SRC-REPL-015).
- ABAP cheat sheets 19 (ABAP for Cloud Development) and 22 (released ABAP classes) (SRC-CLOUD-003, SRC-CLOUD-017).
- Clean ABAP style guide (SRC-ABAP-006).
- SAP extensibility guide and ATC recommendations for clean core levels (SRC-CC-001, SRC-CC-002); SAP Notes 3578329 and 3589866 as cited there (SRC-CC-018, SRC-CC-022).
- SAP Learning, Using Forms in SAP S/4HANA (SRC-REPL-013); SAP Learning on PI/PO migration (SRC-ARCH-012).
- Background Processing Framework introduction (SRC-INT-008); BAPI_PR_CREATE wrapper tutorials (SRC-RAP-022, SRC-RAP-024).

## 20. Verification

- Successor objects and release states: read from the three Cloudification Repository files on 2026-12-15. The files change with every SAP release; re-check before use.
- Obsolete status: read from the ABAP Keyword Documentation obsolete pages listed in section 19. The pages on obsolete program flow (ON CHANGE OF), obsolete database access and obsolete string processing, and the macro guideline, were **not** read; rows that depend on them are marked `requires_verification` or `partially_verified`.
- Clean core level of whole technologies (SAPscript, Smart Forms, Web Dynpro, SEGW, classic DataSources) is set in SAP Note 3578329, which was not read. These rows say so.
- Availability of CL_HTTP_DESTINATION_PROVIDER, CL_RFC_DESTINATION_PROVIDER, CL_SOAP_DESTINATION_PROVIDER and CL_CSV_FACTORY was confirmed only in the public cloud file. Check the private cloud file or your system before relying on them on-premise.
- No code in this document was executed, syntax-checked or activated.
