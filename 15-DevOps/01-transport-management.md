---
id: SAP-DEVOPS-TRANSPORT-001
title: Transport management - CTS, CTS+, SAP Cloud Transport Management and SAP Cloud ALM
domain: DEVOPS
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-ARCH-LANDSCAPE-001
related_topics:
  - SAP-DEVOPS-GIT-001
  - SAP-DEVOPS-BRANCHING-001
  - SAP-DEVOPS-CICD-001
  - SAP-DEVOPS-BTP-CAP-001
  - SAP-SWE-DESIGN-001
  - SAP-SWE-TEST-001
  - SAP-CC-ATC-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-CLOUD-BTP-ABAP-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
minimum_release: "CTS: all ABAP releases; gCTS: S/4HANA 1909+; SAP Cloud Transport Management and SAP Cloud ALM: cloud services (current)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 10
tags: [cts, stms, se09, transport, cts-plus, ctms, cloud-alm, charm, solution-manager, transport-of-copies, retrofit, devops]
aliases: [Change and Transport System, Transport Management System, CTS+, cTMS, SAP Cloud Transport Management, TMS]
sources: [SRC-DEVOPS-001, SRC-DEVOPS-002, SRC-DEVOPS-008, SRC-DEVOPS-009, SRC-DEVOPS-010, SRC-DEVOPS-015, SRC-REL-010, SRC-CC-015]
---

# Transport management - CTS, CTS+, SAP Cloud Transport Management and SAP Cloud ALM

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 10 hours (at 10 h/week: 1 week) |
| Market relevance | High - every ABAP change in an on-premise or private cloud landscape reaches production through CTS; transport incidents are a top cause of failed go-lives. |
| Future relevance | High - CTS stays the backbone for ABAP; the orchestration layer moves from SAP Solution Manager (mainstream maintenance ends 2027-12-31) to SAP Cloud ALM, and cloud content moves through SAP Cloud Transport Management. |
| Clean Core relevance | Context dependent - transports are neutral, but governance hooks on transport release (ATC, approvals) are where Clean Core rules are enforced. |
| Products and releases | ECC, S/4HANA on-premise and private cloud (CTS, CTS+, gCTS), SAP Business AI Platform (formerly SAP BTP) ABAP environment and Cloud Foundry (cTMS, software components) |
| Deployment models | All |

## 1. Executive summary

Transport management is how a change moves from the system where it was built to the system where business users rely on it. In ABAP landscapes this is the **Change and Transport System (CTS)**: transport requests record objects, the **Transport Management System (TMS, transaction STMS)** defines systems and routes, and the `tp`/`R3trans` programs import the content. **CTS+** extends the same requests to selected non-ABAP content. In the cloud, **SAP Cloud Transport Management** (often shortened to cTMS) moves archives such as MTA files and integration content between subaccounts, and **SAP Cloud ALM** orchestrates CTS, cTMS and other transports through *features* with approval statuses.

You already create and release transports every week. This module turns that habit into architecture knowledge: why sequence matters, how dependencies break imports, when Transport of Copies helps, how retrofit and dual maintenance work during long projects, how to plan a rollback that does not exist as a button, and what changes as SAP Solution Manager reaches the end of mainstream maintenance on **December 31, 2027** (SRC-DEVOPS-010).

> **SAP official:** SAP recommends completing the transition from SAP Solution Manager to SAP Cloud ALM before the end of mainstream maintenance on December 31, 2027 (SRC-DEVOPS-010).

## 2. Learning objectives

After this module you can:

1. Explain the CTS building blocks: transport domain, transport routes and layers, requests and tasks, import queues, cofiles and data files.
2. Distinguish workbench, customizing and Transport of Copies requests and choose the right one.
3. Diagnose the five most common import failures (missing predecessor, sequence inversion, object overwritten, client-dependent mismatch, generation error).
4. Design a three- and five-system landscape, including a project track with retrofit.
5. Describe CTS+, gCTS and SAP Cloud Transport Management and say which content each one moves.
6. Describe SAP Cloud ALM Release and Deployment Management features and statuses and how they replace ChaRM-style control.
7. Write a read-only analysis report on transport tables (`E070`, `E071`) to find overlapping objects.
8. Define a rollback strategy based on corrective transports rather than "undo".

## 3. Prerequisites

- Landscape basics in [SAP-ARCH-LANDSCAPE-001](../01-SAP-Architecture/04-landscape-overview.md).
- Daily experience with SE09/SE10 and the ADT Transport Organizer view.
- Helpful: ATC governance in [SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md).

## 4. Conceptual explanation

### 4.1 Objects, requests and tasks

Every repository object (class, CDS view, table definition) and every customizing table entry that is recorded for transport is written as an **object entry** into a **task**, and tasks belong to a **transport request**. The request is the unit that moves. Releasing tasks and then the request exports the content to files in the transport directory and adds the request to the import queue of the next system on the route.

| Request type | What it carries | Typical owner |
| --- | --- | --- |
| Workbench request | Repository objects, client-independent customizing | Developers |
| Customizing request | Client-dependent customizing (table entries from SPRO/SM30) | Functional consultants |
| Transport of Copies (ToC) | A copy of objects from other requests, sent to a chosen target without consolidation | Developers, release managers |
| Local / no-target request | Objects that never leave the system | Sandbox work; with gCTS in S/4HANA 2025 this category is shown as "No Target System" in SE09 (SRC-DEVOPS-002) |

### 4.2 The transport domain and routes

TMS groups systems into a **transport domain** with one **domain controller**. **Transport layers** are assigned to packages; a **consolidation route** connects the development system to the quality system for a layer, and **delivery routes** carry content onward (QAS to PRD, or to several production systems). Changing the transport layer of a package changes where its objects can go - one of the few package attributes with direct operational consequences (see [SAP-SWE-DESIGN-001](../14-Software-Engineering/01-design-principles-and-modularisation.md)).

### 4.3 Import queue, sequence and dependencies

Imports run in queue order. CTS does not compute semantic dependencies: if request B uses a domain value or a class method created in request A, and B is imported without A, activation or generation fails, or worse, succeeds and fails at runtime. Three rules follow:

1. **Release in dependency order** and keep the queue order intact ("import all" in sequence is the safe default).
2. **Never import a single request out of order into production** unless you have checked every object it touches against the target.
3. **Older versions overwrite newer ones.** Importing an older request after a newer one for the same object downgrades the object.

### 4.4 Transport of Copies

A ToC copies the current version of objects to a target without moving the original request forward. Use it to test a change set in QAS while development continues, or to carry a bundle of many small tasks as one import. The original requests still have to travel to production eventually, or their objects must be included in a final request - otherwise the next system sees a mismatch. SAP Cloud ALM supports Transport of Copies for CTS within its feature process (SRC-DEVOPS-009).

### 4.5 CTS+ and non-ABAP content

CTS+ (enhanced CTS) attaches non-ABAP files to transport requests so they follow the ABAP routes and approvals. It was used for content such as Java-based portal or PI/PO objects in hybrid landscapes.

> **Unverified:** Which non-ABAP content types are still supported by CTS+ in current S/4HANA releases, and whether new SAP cloud content is expected to use CTS+ or SAP Cloud Transport Management, was not verified in this session. Check the CTS+ documentation for your release before designing new processes on it.

### 4.6 gCTS

Git-enabled CTS (gCTS) exists since S/4HANA 1909 (SRC-REL-010) and is maintained and extended: S/4HANA 2023 added commit tags, a dependency editor between repositories and scheduled background activities (SRC-DEVOPS-001); S/4HANA 2025 added scheduling for merge and deploy and dependency handling on pull, clone and branch switch (SRC-DEVOPS-002). gCTS keeps transport requests as the recording mechanism but uses a Git repository as the distribution channel. Details in [SAP-DEVOPS-GIT-001](02-git-abapgit-and-gcts.md).

### 4.7 SAP Cloud Transport Management

SAP Cloud Transport Management moves content between subaccounts using **transport nodes** and **routes** (SRC-DEVOPS-008). It carries MTA archives and application-specific content, for example SAP Cloud Integration content, keeps an audit trail and separates the developer who exports from the operator who imports. In Cloud Foundry it can transport across global accounts; for the ABAP environment it works within the same global account. It integrates with CI/CD tools and supports scheduled imports.

### 4.8 SAP Cloud ALM Release and Deployment Management

SAP Cloud ALM organises changes as **features** with statuses (Not Planned, In Specification, In Implementation, In Testing, Successfully Tested, Ready for Production, Deployed). You can create transports in managed systems from a feature, assign CTS, cTMS or ATO transports, release them and deploy; deployment to production is possible only in status **Ready for Production** (SRC-DEVOPS-009). This is the successor pattern to ChaRM in SAP Solution Manager.

> **Expert judgment:** Many on-premise customers still run ChaRM. Plan the move as a process change, not a tool swap: ChaRM's document types, retrofit and urgent-change workflows do not map one to one, so model the target feature lifecycle first and migrate open changes at a quiet release boundary.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    subgraph DEV[DEV system]
      T1[Task] --> R1[Request]
    end
    R1 -- release: export --> FS[(Transport directory: data file + cofile)]
    FS --> Q1[QAS import queue]
    Q1 -- tp import --> QAS[QAS]
    QAS -- delivery route --> Q2[PRD import queue]
    Q2 -- tp import --> PRD[PRD]
    CTL[TMS domain controller] -. configuration .- DEV
    CTL -. configuration .- QAS
    CTL -. configuration .- PRD
```

When a request is released, the export writes a **data file** (object content) and a **cofile** (control information, including the import steps and return codes per system) to the shared transport directory. `tp` processes the import queue in phases (for example dictionary import, activation, main import, method execution, generation). The return code of each phase is recorded in the cofile and shown in the transport log. Return code 4 means warnings, 8 means errors for individual objects, 12 and above means the import was cancelled.

The repository tables behind requests are `E070` (request and task headers), `E071` (object entries per request) and `E07T` (short texts). They are useful for read-only analysis, never for direct modification.

> **Technical restriction:** These tables and the transport programs are part of classic ABAP; they are not released for ABAP Cloud. Analysis reports on them belong to Clean Core Level D tooling in the development system, not to productive business code.

## 6. Business use cases

- **Monthly release train:** all approved features of a month move together, with a freeze week in QAS.
- **Emergency fix:** a single correction must reach production today without dragging along unrelated changes waiting in the queue.
- **Retail season project:** a six-month fashion assortment project runs in a separate development track while the maintenance track keeps fixing production; changes from the maintenance track must be retrofitted into the project track.
- **Integration content:** an SAP Cloud Integration flow for IBP master data must move from test to production subaccount with an operator approval.

## 7. Technical use cases

- Find all open requests that touch the same object before a release (collision analysis).
- Bundle many small requests into one ToC for a clean QAS test.
- Detect "downgrade risk": the same object in a request still waiting for PRD and a newer request already imported.
- Attach ATC checks to transport release so that findings block the export.
- Automate import of MTA archives through cTMS from a pipeline.

## 8. Step-by-step implementation

### 8.1 Designing a three-system ABAP route (on-premise)

1. Define the transport domain in STMS on the domain controller (usually DEV or a dedicated system).
2. Add DEV, QAS and PRD to the domain; distribute the configuration.
3. Create a transport layer for custom development (`Z` layer) and assign it to custom packages.
4. Create the consolidation route DEV to QAS for that layer and the delivery route QAS to PRD.
5. Decide the import strategy for QAS (import all in sequence on a schedule) and PRD (scheduled, approved imports only).
6. Configure ATC checks on transport release in DEV (see [SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md)).

### 8.2 Handling an emergency fix

1. Create a new request; touch only the objects needed for the fix.
2. Run the collision analysis (example 9.1) to see whether the objects are also in other open requests.
3. If an object is in an unreleased project request, decide: fix on top of the project version (and move both) or revert the object to the production version first. Never ship a half-finished project change by accident.
4. Release, import to QAS, test, import to PRD as a single request.
5. Record the fix in the change record (SAP Cloud ALM feature or ChaRM document) so the retrofit to the project track is not forgotten.

### 8.3 Moving cloud content with SAP Cloud Transport Management

1. Create transport nodes for the source and target subaccounts.
2. Create a route between the nodes.
3. Configure the export (from the CI/CD pipeline or the content tool) to upload the archive to the source node.
4. Let an operator import the queue entry into the target node; schedule imports where appropriate.

## 9. Code examples

### 9.1 Collision analysis over open transport requests

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or private cloud, SAP ECC |
| Target release | Any release with tables `E070`/`E071` (classic CTS) |
| ABAP language version | Standard ABAP (classic); not ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud (development system only) |
| Required objects | Report `ZDEVOPS_TR_COLLISIONS` in a Z tooling package |
| Required released APIs | None - reads non-released transport tables (Level D tooling) |
| Clean Core | Level D (developer tooling outside productive code) |
| Known limitations | Ignores table-key level entries (`E071K`); only object-level overlap; field names of `E070`/`E071` used as commonly documented - confirm in SE11 |
| Verification | Illustrative or pseudocode |

```abap
REPORT zdevops_tr_collisions.

" Lists repository objects that appear in more than one modifiable or
" released-but-not-yet-imported request of the given owner prefix.
PARAMETERS p_owner TYPE e070-as4user DEFAULT sy-uname.
PARAMETERS p_days  TYPE i DEFAULT 90.

START-OF-SELECTION.
  DATA(from_date) = CONV d( sy-datum - p_days ).

  " Requests only (no tasks): STRKORR is initial for top-level requests
  SELECT h~trkorr, h~as4user, h~trstatus, o~pgmid, o~object, o~obj_name
    FROM e070 AS h
    INNER JOIN e071 AS o ON o~trkorr = h~trkorr
    WHERE h~strkorr  = @space
      AND h~as4date >= @from_date
      AND h~trfunction IN ( 'K', 'W' )          " workbench, customizing
    INTO TABLE @DATA(entries).

  " Object entries recorded in tasks are attached to the task, so also read
  " tasks and map them to their request
  SELECT t~strkorr AS trkorr, t~as4user, t~trstatus, o~pgmid, o~object, o~obj_name
    FROM e070 AS t
    INNER JOIN e071 AS o ON o~trkorr = t~trkorr
    WHERE t~strkorr <> @space
      AND t~as4date >= @from_date
    APPENDING TABLE @entries.

  SORT entries BY pgmid object obj_name trkorr.
  DELETE ADJACENT DUPLICATES FROM entries COMPARING pgmid object obj_name trkorr.

  LOOP AT entries INTO DATA(entry)
       GROUP BY ( pgmid = entry-pgmid object = entry-object obj_name = entry-obj_name
                  count = GROUP SIZE )
       INTO DATA(grp).
    CHECK grp-count > 1.
    WRITE: / grp-pgmid, grp-object, grp-obj_name, |in { grp-count } requests:|.
    LOOP AT GROUP grp INTO DATA(member).
      WRITE: /10 member-trkorr, member-as4user, member-trstatus.
    ENDLOOP.
  ENDLOOP.
```

### 9.2 Release checklist as a structured ABAP Unit-free check (pseudocode)

| Attribute | Value |
| --- | --- |
| SAP product | Any (process logic) |
| Target release | Not applicable |
| ABAP language version | Not applicable (pseudocode) |
| Deployment model | All |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Describes a manual or scripted gate; no SAP API implied |
| Verification | Illustrative or pseudocode |

```text
FOR each request R in release candidate set:
  ASSERT R released AND all tasks released
  ASSERT ATC run on R has no priority 1/2 findings without approved exemption
  FOR each object O in R:
    IF O also in an open request elsewhere -> flag "collision", require owner sign-off
    IF O in a request already imported to PRD with a later export timestamp -> flag "downgrade risk"
  ASSERT predecessor requests (by dependency list) are in PRD or in the same set
  ASSERT change record (feature / ChaRM document) status allows production
ORDER set by export timestamp; import in sequence
```

## 10. Explanation of the code

Example 9.1 joins request headers (`E070`) with object entries (`E071`). Object entries are usually recorded on **tasks**, not on the request header, which is why the second `SELECT` maps tasks to their parent request through `STRKORR`. The grouping with `GROUP SIZE` lists every object that appears in more than one request. The `TRFUNCTION` values `K` (workbench) and `W` (customizing) are the commonly used codes; check the domain values in your system before relying on them. The report reads only. Writing to transport tables is never acceptable.

Example 9.2 expresses a release gate as logic so that it can be implemented in a tool you already have (a Z report, an SAP Cloud ALM feature checklist, or a pipeline step). The key idea is that **sequence and collisions are checked before** import, because CTS will not check semantics for you.

## 11. Diagrams

### 11.1 Maintenance and project tracks with retrofit

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
    subgraph Maintenance track
      MDEV[DEV-M] --> MQAS[QAS-M] --> PRD[PRD]
    end
    subgraph Project track
      PDEV[DEV-P] --> PQAS[QAS-P]
    end
    MDEV -. retrofit of every maintenance change .-> PDEV
    PQAS == cut-over: project content moves ==> MQAS
```

### 11.2 Hybrid change orchestration with SAP Cloud ALM

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    F[SAP Cloud ALM feature] --> CTS[CTS requests in S/4HANA DEV]
    F --> TMS[SAP Cloud Transport Management nodes]
    CTS --> Q[QAS] --> P[PRD]
    TMS --> SUBT[Test subaccount] --> SUBP[Prod subaccount]
    F -- status Ready for Production --> DEPLOY[Deploy to production]
```

## 12. Best practices

1. **One purpose per request.** A request should map to one feature or fix so it can be approved, tested and, if needed, superseded as a unit.
2. **Import in sequence by default.** Treat single imports into production as exceptions that need a collision check.
3. **Run ATC at release.** Block export on priority 1 and 2 findings; exemptions go through an approval flow.
4. **Keep customizing and workbench changes for one feature linked** in the change record, and release them together.
5. **Use ToC for QAS testing of large bundles,** but make sure the originals or a final consolidated request reach production.
6. **Schedule retrofit,** do not do it "at the end". Every maintenance fix should be retrofitted to the project track within days.
7. **Write a rollback plan per release:** which corrective requests would restore the previous behaviour, which data migrations cannot be reversed, which feature toggles exist.
8. **Keep transport ownership with people, not shared users,** so that audit trails stay meaningful.

> **Recommended practice:** For cloud content, let pipelines export to SAP Cloud Transport Management and let operators import. This keeps the separation of duties that the service is designed for (SRC-DEVOPS-008).

## 13. Common mistakes

- Releasing a request that contains half of a feature because a colleague "just needed one class".
- Importing a request with an older version of an object after a newer one (silent downgrade).
- Forgetting the customizing request that the new code depends on.
- Creating repository objects in `$TMP`, then moving them late and missing dependent objects.
- Mixing client-dependent customizing for several clients without checking target clients.
- Assuming that "Return code 4" is harmless without reading the warnings.

## 14. Anti-patterns

| Anti-pattern | Why it hurts | Better |
| --- | --- | --- |
| "Mega request" per developer per month | Nothing can be approved or reverted separately | One request per feature or fix |
| Manual edits of transport files | Breaks audit and consistency | Corrective request |
| Direct changes in QAS or PRD with system opened | Unrecorded drift | Change in DEV, transport |
| Retrofit by memory | Lost fixes in project track | Change-record driven retrofit list |
| Transport of Copies as the only path to PRD | Originals never consolidated | ToC for testing, originals or final request for production |

## 15. Performance considerations

Large requests with thousands of objects or big table content import slowly and lock tables during the import. Split mass customizing and data loads from code transports. Imports that trigger large activations (for example many CDS views with dependent objects) can run long; plan them outside business hours. On the analysis side, example 9.1 restricts the date range to keep the join small.

## 16. Security considerations

- Import authorization in production must be restricted to operators; developers should not import their own changes into production.
- The transport directory contains code and data; protect file system access.
- Customizing requests can carry security-relevant settings (for example authorization-related customizing); include them in reviews.
- Separation of duties is an audit topic: SAP Cloud ALM features and SAP Cloud Transport Management support it by design (SRC-DEVOPS-008, SRC-DEVOPS-009).

## 17. Testing strategies

- Test in QAS what will be imported into PRD: the same requests in the same order.
- For ToC-based testing, re-test after the consolidated request arrives if the content differs.
- Use regression test sets per release train (see [SAP-SWE-TEST-001](../14-Software-Engineering/02-test-strategy-and-test-pyramid.md)).
- Rehearse cut-over imports of large project tracks in a copy of production.

## 18. Debugging and troubleshooting

| Symptom | Likely cause | First action |
| --- | --- | --- |
| RC 8 in activation phase | Missing predecessor (data element, domain, interface) | Read the activation log; find the request that contains the missing object |
| RC 8 in generation phase | Syntax error in target because of version mismatch | Compare versions DEV vs target (version management) |
| Object "disappeared" after import | Older version imported later | Check import history per object; transport corrected version |
| Customizing missing in target client | Request imported into wrong client or client-specific import | Check import client in STMS |
| cTMS import failed | Archive problem or target subaccount configuration | Read the import log in the transport node |

## 19. Alternatives and trade-offs

| Option | Strength | Weakness |
| --- | --- | --- |
| Classic CTS with manual control | Known, stable, no extra tooling | Weak traceability, manual collision checks |
| CTS with ChaRM (SAP Solution Manager) | Mature workflow, retrofit support | End of mainstream maintenance 2027-12-31 (SRC-DEVOPS-010) |
| CTS with SAP Cloud ALM features | Strategic SAP direction, hybrid (CTS, cTMS, ATO) | Process redesign needed; feature parity to check per scenario |
| gCTS | Git history, branches, CI hooks | Extra setup (Java runtime, Git server), team skills |
| SAP Cloud Transport Management | Cloud content, audit, separation of duties | Not a replacement for ABAP on-premise CTS |

## 20. Real-world enterprise scenarios

**Retail season project.** A fashion retailer runs a six-month project for new generic article processes while the maintenance track supports stores. The team creates a project track, schedules weekly retrofit from maintenance into project DEV, and uses SAP Cloud ALM features to track both. At cut-over, project requests are imported into maintenance QAS in sequence, followed by a regression test.

**IBP integration.** CDS-based extraction views live in S/4HANA (CTS), while integration content runs in SAP Cloud Integration (cTMS). One SAP Cloud ALM feature links both, so the operator imports the S/4HANA requests and the integration package in the same release window.

**Emergency fix during freeze.** A pricing bug appears in production during the QAS freeze. The fix touches a class that is also in an open project request. The team builds the fix on the production version in a separate request, imports it alone after a collision check, and retrofits it into the project track the same day.

## 21. Hands-on exercises

1. In a sandbox, create two requests that change the same class; observe how the second change is locked or recorded, and run example 9.1.
2. Draw your current landscape with routes and layers; mark where ATC runs and who imports.
3. Create a ToC for two requests and import it into a test client; list what must happen to the originals.
4. Write a rollback plan for the last release you shipped.

## 22. Exercises with reference solutions

**Exercise 1.** Request A creates data element `ZDE_SEASON`; request B creates a table using it. B is imported into QAS before A. What happens and how do you fix it?

*Solution:* Activation of the table fails (RC 8) because the data element is unknown in QAS. Import A, then re-import B (or import both in sequence). Prevent it by releasing A before B and importing in queue order.

**Exercise 2.** A fix for class `ZCL_PRICING` is needed today; the class is also in an unreleased project request with half-done changes. Outline the safe path.

*Solution:* Do not release the project request. Create a new request with the class reverted to the production version plus the fix (or apply the fix in the maintenance track), test it, import it alone after a collision check, then retrofit the fix into the project version and record it in the change record.

**Exercise 3.** Why is "rollback" in CTS a corrective transport rather than an undo?

*Solution:* An import overwrites the object versions in the target and may run after-import methods and data changes. There is no automatic reverse. Restoring the previous behaviour means transporting the previous version (a new request) and, for data changes, running compensating logic.

## 23. Interview questions and answers

1. **What is the difference between a consolidation route and a delivery route?** A consolidation route links the development system to the quality system for a transport layer; delivery routes carry content from the consolidation target onward, for example to production.
2. **Why are imports done in sequence?** CTS does not resolve semantic dependencies; sequence preserves the order in which developers built dependent objects and prevents downgrades.
3. **What does a Transport of Copies do?** It copies the current versions of objects to a target without moving the original requests along their route.
4. **What is retrofit?** Carrying changes made in a maintenance track into a parallel project track so the project does not overwrite production fixes at cut-over.
5. **What are cofiles and data files?** The data file contains exported content; the cofile contains control data such as import steps and return codes per system.
6. **What does return code 8 mean?** Errors for individual objects during an import phase; some objects were not imported or activated correctly.
7. **Where does SAP Cloud Transport Management fit?** It transports cloud content such as MTA archives and integration content between subaccounts with nodes, routes, audit trail and separation of duties.
8. **What happens to ChaRM-based processes?** SAP Solution Manager mainstream maintenance ends on December 31, 2027; SAP recommends moving to SAP Cloud ALM, where features orchestrate CTS, cTMS and ATO transports.
9. **When can a SAP Cloud ALM feature be deployed to production?** In status Ready for Production.
10. **How do you prevent a silent downgrade?** Check import history for objects in the release set, import in sequence, and avoid importing older requests out of order.
11. **What does gCTS add to CTS?** A Git repository as distribution and history channel with branches, commits and tags, while transport requests remain the recording mechanism.
12. **Why run ATC at transport release?** It is the last automated gate before content leaves development, and it enforces Clean Core and security rules consistently.

## 24. Mastery checklist

- [ ] I can draw my landscape with domain controller, layers and routes.
- [ ] I can explain the import phases and read a transport log.
- [ ] I can find collisions and downgrade risks before a release.
- [ ] I can design retrofit for a project track.
- [ ] I can explain cTMS and SAP Cloud ALM features to an operations lead.
- [ ] I have a written rollback plan for my next release.

## 25. Related topics

- [SAP-DEVOPS-GIT-001 - Git, abapGit and gCTS](02-git-abapgit-and-gcts.md)
- [SAP-DEVOPS-BRANCHING-001 - Branching and release management with transports](03-branching-and-release-management.md)
- [SAP-DEVOPS-CICD-001 - CI/CD for ABAP](04-ci-cd-for-abap.md)
- [SAP-DEVOPS-BTP-CAP-001 - DevOps for BTP and CAP](05-devops-for-btp-and-cap.md)
- [SAP-CC-ATC-001 - ATC governance](../03-Clean-Core/02-atc-clean-core-governance.md)

## 26. Official documentation and references

- SRC-DEVOPS-008 - What Is SAP Cloud Transport Management? (SAP Help Portal)
- SRC-DEVOPS-009 - SAP Cloud ALM Release and Deployment Management (SAP Support expert portal)
- SRC-DEVOPS-010 - Navigating the transition to SAP Cloud ALM (SAP News, 2026-06-18)
- SRC-DEVOPS-015 - SAP Note 3255311 (restricted, referenced by SRC-DEVOPS-010)
- SRC-DEVOPS-001, SRC-DEVOPS-002 - gCTS feature blogs (SAP authors)
- SRC-REL-010 - gCTS introduction with S/4HANA 1909
- SRC-CC-015 - SAP Cloud ALM in Clean Core governance

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for SAP Cloud ALM feature statuses, cTMS scope and Solution Manager date; medium for CTS internals described from long-standing practice |
| Verified against | SRC-DEVOPS-008, SRC-DEVOPS-009, SRC-DEVOPS-010, SRC-DEVOPS-001, SRC-DEVOPS-002 |
| Not verified | Exact field names and domain values of `E070`/`E071` used in example 9.1; current CTS+ content support; extended maintenance dates for SAP Solution Manager (not stated in SRC-DEVOPS-010); exact title of SAP Note 3255311. No code was executed. |
