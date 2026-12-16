---
id: SAP-CLOUD-TOOLING-001
title: ABAP Cloud tooling - ADT, abapGit, ABAP Cleaner, ATC and trial systems
domain: CLOUD
type: module
difficulty: foundation
priority: P1
prerequisites:
  - SAP-CLOUD-MODEL-001
related_topics:
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-ONPREM-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-ABAP-UNIT-001
  - SAP-ABAP-CLEAN-001
  - SAP-CAP-TOOLING-001
  - SAP-ENH-FINDING-001
  - SAP-ENH-DEBUGGER-001
  - SAP-DEVOPS-GIT-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "ADT works from SAP NetWeaver 7.31 onwards; ABAP Cloud features need S/4HANA 2022+ or BTP"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 5
tags: [adt, eclipse, vs-code, abapgit, abap-cleaner, atc, trial, docker, mcp, tooling]
aliases: [ABAP Development Tools, ADT for VS Code, ABAP Cloud Developer Trial]
sources: [SRC-CLOUD-002, SRC-CLOUD-003, SRC-CLOUD-009, SRC-CLOUD-010, SRC-CLOUD-011, SRC-CLOUD-012, SRC-ABAP-007, SRC-ABAP-008, SRC-CC-002, SRC-AI-001]
---

# ABAP Cloud tooling - ADT, abapGit, ABAP Cleaner, ATC and trial systems

| Attribute | Value |
| --- | --- |
| Difficulty | Foundation |
| Estimated effort | 5 hours (installation and practice) |
| Market relevance | High - ADT is mandatory for ABAP Cloud; SAP GUI (SE80/SE24) cannot edit CDS, RAP or ABAP Cloud objects. |
| Future relevance | High - the IDE landscape is changing (VS Code, AI assistants, MCP). |
| Clean Core relevance | Indirect: ATC and the language version checks are the enforcement tools of Clean Core. |
| Products and releases | ADT for Eclipse; ADT for VS Code (first release June 2026); abapGit; ABAP Cleaner; ATC |
| Deployment models | All |

> **Release note:** Tool versions change monthly. This module records the
> state verified on 2026-12-15 and is marked `volatile`.

## 1. Executive summary

ABAP Cloud development happens in **ABAP Development Tools (ADT)**. Since
June 2026 SAP offers ADT in two IDEs: the long-established **Eclipse-based
ADT** and a new **ADT for Visual Studio Code** extension (SRC-CLOUD-011).
Around ADT, a modern ABAP developer uses **ATC** for static checks (including
ABAP Cloud readiness and Clean Core checks), **ABAP Unit** for tests,
**ABAP Cleaner** for automated formatting and modernisation, and **abapGit**
(or gCTS / software components in BTP) for Git-based source management.
For ABAP Cloud practice, check the **BTP trial** and the separate **free tier
plan**. SAP retired the local **ABAP Cloud Developer Trial** image on
2026-11-17 (SRC-CLOUD-010).

## 2. Learning objectives

- Install and configure ADT in Eclipse and know the status of ADT for VS Code.
- Use the most important ADT features for ABAP Cloud work.
- Run ATC with the cloud readiness and Clean Core variants.
- Install and use ABAP Cleaner.
- Explain the role of abapGit versus gCTS and BTP software components.
- Choose and set up a practice system.

## 3. Prerequisites

- [SAP-CLOUD-MODEL-001](01-abap-cloud-development-model.md).
- A computer that can run Eclipse (Java), and access to a compatible ABAP
  practice system (see section 4.6).

## 4. Conceptual explanation

### 4.1 Tool map

| Tool | Purpose | Where it runs | ABAP Cloud relevance |
| --- | --- | --- | --- |
| ADT for Eclipse | Full ABAP IDE | Developer PC | Mandatory for CDS, RAP, BDEF, service definitions, ABAP Cloud |
| ADT for VS Code | ABAP IDE as VS Code extension | Developer PC | New; focus on RAP UI services in first release |
| SAP GUI (SE80, SE24, SE38) | Classic workbench | Developer PC | Cannot edit ABAP Cloud objects such as CDS and RAP artefacts; still used for classic admin |
| ATC | Static checks | ABAP system (local or central) | Language version checks, `ABAP_CLOUD_READINESS`, `ABAP_CLEAN_CORE_DEVELOPMENT` |
| ABAP Unit | Unit tests | ABAP system, triggered from ADT | Mandatory quality practice |
| ABAP Cleaner | Code formatting and modernisation | Developer PC (plug-in) | Applies Clean ABAP rules automatically |
| abapGit | Git client for ABAP | ABAP system (report) + ADT plug-in | Open-source, community-driven; used for sharing and backup |
| gCTS / Manage Software Components | Git-based transport | ABAP system | BTP ABAP environment uses Git-based software components |
| code pal for ABAP | Clean ABAP ATC checks | ABAP system | Legacy release from 7.40 SP8; a Cloud Edition repository exists (SRC-ABAP-008) |

### 4.2 ADT for Eclipse

- Installed from the SAP update site into a supported Eclipse package
  (current URL and supported Eclipse versions on the SAP Development Tools
  page; not re-checked in this session).
- Project types: *ABAP Project* (on-premise / private, via SAP Logon or
  RFC connection) and *ABAP Cloud Project* (BTP and public cloud, via HTTP and
  browser logon).
- Key views: Project Explorer, Outline, Problems, ATC Problems, ABAP Unit,
  Feed Reader (runtime errors, ATC findings), Transport Organizer, API State
  in the Properties view (shows release state of an object).

Keyboard shortcuts worth knowing (Eclipse defaults; Mac uses Cmd):

| Action | Shortcut |
| --- | --- |
| Open ABAP development object | Ctrl+Shift+A |
| Activate | Ctrl+F3 |
| Format (pretty printer) | Shift+F1 |
| Run as console application | F9 |
| Run ABAP Unit tests | Ctrl+Shift+F10 |
| Run unit tests with coverage | Ctrl+Shift+F11 |
| Run ATC | Ctrl+Shift+F2 |
| Quick fix | Ctrl+1 |
| ABAP Cleaner automated / interactive | Ctrl+4 / Ctrl+Shift+4 (per SRC-ABAP-007) |

> **Unverified:** Ctrl+Shift+F2 for ATC and Shift+F1 for format are written
> from common practice and not re-checked against current ADT documentation.

### 4.3 ADT for VS Code (status December 2026)

Facts from SAP's announcement and tutorial (SRC-CLOUD-011, SRC-CLOUD-012,
SRC-AI-001):

- First version published on the Visual Studio Code Marketplace in **June
  2026** after about eleven months of development.
- Works with systems that support ADT for Eclipse; the tutorial lists the BTP
  ABAP environment, the S/4HANA Cloud ABAP environment and **S/4HANA 2025 or
  later** as prerequisites for its scenario, using HTTP for cloud systems and
  RFC via SAP Logon configuration for on-premise and private cloud systems.
- Focus of the first release: building RAP-based UI services.
- Contains a **built-in ADT MCP server**, disabled by default, which exposes
  ADT functions to AI agents.
- Planned extensions mentioned by SAP: more object types, RFC password logon,
  ATC tools for MCP.
- SAP's agentic ABAP AI capabilities (Joule for Developers) became generally
  available in June 2026 for both Eclipse and VS Code (SRC-AI-001).

> **Expert judgment:** For production work in December 2026, Eclipse ADT
> remains the complete tool. VS Code is worth learning now, especially for
> teams that already use VS Code for CAP, UI5 or AI agents; plan to run both
> for a while.

> **Unverified:** The extension ID (seen in a community comment as
> `sapse.adt-vscode`) and the exact list of supported object types change with
> each release; check the Marketplace page.

### 4.4 ATC for ABAP Cloud and Clean Core

- **Local ATC** in ADT checks the object you are editing.
- **Central ATC** (recommended on a BTP ABAP environment or a central check
  system) checks remote systems with consistent variants (SRC-CC-002).
- Important variants: `ABAP_CLOUD_READINESS` (readiness of classic code for
  ABAP Cloud) and `ABAP_CLEAN_CORE_DEVELOPMENT` (Clean Core level
  classification; available in BTP and S/4HANA 2025 FPS01 and later per
  SRC-CC-002).
- The language version itself is enforced by the compiler; ATC adds
  governance and reporting, including exemptions with approval workflow.

### 4.5 abapGit, gCTS and software components

| Tool | Status | Use |
| --- | --- | --- |
| abapGit | Open source, community; not SAP-supported product | Sharing code on GitHub, backup, moving code between systems, learning repositories (SAP samples use it) |
| gCTS | SAP product feature in S/4HANA | Git-enabled transports in on-premise / private landscapes |
| Software components (BTP) | Standard in BTP ABAP environment | Each component is a Git repository managed by SAP; clone/pull via Fiori apps or ADT |

> **Recommended practice:** Use abapGit for learning repositories and open
> source; use the transport system (CTS or gCTS) as the system of record for
> production on-premise code unless your organisation has a decided Git
> strategy.

### 4.6 Practice systems

| Option | Strengths | Limits |
| --- | --- | --- |
| BTP trial ABAP environment | Real cloud constraints; nothing to install | Shared system, time-limited; availability requires verification (SRC-CLOUD-009) |
| ABAP environment free tier | Private system | 90-day limit (SRC-CLOUD-008 via [SAP-CLOUD-BTP-ABAP-001](04-btp-abap-environment.md)) |
| Authorised S/4HANA sandbox | Checks on-stack behaviour on the target edition and release | Requires access to a matching system. The former local ABAP Cloud Developer Trial is no longer downloadable (SRC-CLOUD-010). |

## 5. Internal working and architecture

- ADT is a client that talks to the ABAP server through the **ADT REST
  APIs** (HTTP), transported over HTTP directly for cloud systems or over RFC
  for on-premise connections. All checks, activation and compilation run on
  the server; ADT is not a local compiler.
- The ADT MCP server in VS Code reuses these server APIs to let AI agents
  read objects, run checks and similar operations under the user's
  authorisation (SRC-CLOUD-011).
- ABAP Cleaner runs locally on the editor text; it does not need a server
  round trip for most rules but uses the ADT connection for syntax-aware
  context where needed (SRC-ABAP-007).

## 6. Business use cases

- Faster onboarding of new developers through a standard tool set.
- Reduced review effort because ABAP Cleaner and ATC catch style and
  compliance issues before human review.

## 7. Technical use cases

- Setting up a team-wide ABAP Cleaner profile stored in a shared folder.
- Running central ATC with Clean Core variant before each transport release.
- Using the VS Code MCP server with an AI agent to scaffold RAP services
  (under governance; see the 21-AI-Assisted-ABAP folder).

## 8. Step-by-step implementation

**A. Eclipse ADT**

1. Install a current Eclipse IDE package (per SAP's supported list).
2. *Help > Install New Software*, add the SAP ADT update site, select ABAP
   Development Tools.
3. Restart, open the *ABAP* perspective.
4. Create an ABAP Project (on-premise) or ABAP Cloud Project (BTP).

**B. ABAP Cleaner**

1. *Help > Install New Software*, add `https://sap.github.io/abap-cleaner/updatesite`
   (SRC-ABAP-007).
2. In an ABAP editor: Ctrl+4 runs the automated cleanup with the current
   profile; Ctrl+Shift+4 opens the interactive cleaner; Ctrl+Shift+5 shows a
   read-only preview (Eclipse shortcuts per SRC-ABAP-007).
3. Choose or create a profile (the tool ships a default and an essential
   profile); share the profile file across the team.

**C. ADT for VS Code**

1. Install the ADT extension from the VS Code Marketplace.
2. Create a connection (HTTP for cloud, SAP Logon/RFC for on-premise).
3. Optionally enable the MCP server in settings and add an `AGENTS.md`
   template to your project, as the SAP tutorial recommends (SRC-CLOUD-012).

**D. Connect to a practice system**

1. Check [SAP's BTP ABAP trial onboarding](https://developers.sap.com/tutorials/abap-environment-trial-onboarding)
   (SRC-CLOUD-009) and confirm region and tenant availability.
2. Connect ADT to the provisioned ABAP environment. For on-stack exercises,
   use an authorised sandbox matching the target product and release.
3. Do not try to provision or renew the retired local Docker trial
   (SRC-CLOUD-010).

## 9. Code examples

### Example 1: ABAP Cleaner effect (before and after)

| Attribute | Value |
| --- | --- |
| SAP product | Any ABAP system with ADT |
| Target release | 7.40 SP08+ for the modern syntax produced |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Not affected (formatting and syntax modernisation) |
| Known limitations | The exact output depends on the cleaner profile and version; this is an illustration of typical rules, not captured tool output. |
| Verification | Illustrative or pseudocode |

```abap
" Before
DATA: lv_count TYPE i,
      ls_item  TYPE zs_item.
MOVE 0 TO lv_count.
LOOP AT lt_items INTO ls_item.
  IF NOT ls_item-amount IS INITIAL.
    ADD 1 TO lv_count.
  ENDIF.
ENDLOOP.

" After (typical cleaner rules: inline declarations, ADD -> +=,
" NOT IS INITIAL -> IS NOT INITIAL, chain split)
DATA(count) = 0.
LOOP AT items INTO DATA(item).
  IF item-amount IS NOT INITIAL.
    count += 1.
  ENDIF.
ENDLOOP.
```

Variable renaming (dropping `lv_`/`ls_` prefixes) is a manual Clean ABAP step,
not something you should expect an automated tool to do safely across a code
base.

### Example 2: console runner for quick experiments

| Attribute | Value |
| --- | --- |
| SAP product | Any ABAP Cloud capable system |
| Target release | S/4HANA 2022+, BTP |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All ABAP Cloud deployment models |
| Required objects | None |
| Required released APIs | `IF_OO_ADT_CLASSRUN`, `CL_ABAP_CONTEXT_INFO` (released per SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | Output only in the ADT console (F9). |
| Verification | Requires target-system verification |

```abap
CLASS zcl_playground DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_playground IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    out->write( |User: { cl_abap_context_info=>get_user_technical_name( ) }| ).
    out->write( |Date: { cl_abap_context_info=>get_system_date( ) DATE = ISO }| ).
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

- Example 1 shows the type of change ABAP Cleaner automates. Run it on
  changed code only, or on whole classes during planned refactoring, to keep
  diffs reviewable.
- Example 2 is the standard way to "run something" in ABAP Cloud, which has
  no reports or SE38. The `out` parameter writes to the ADT console.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  DEV[Developer] --> E[ADT Eclipse]
  DEV --> V[ADT VS Code]
  V -. optional .-> MCP[ADT MCP server] --> AG[AI agent]
  E --> SRV[(ABAP server<br/>ADT REST APIs)]
  V --> SRV
  SRV --> ATC[ATC]
  SRV --> AU[ABAP Unit]
  E --> CL[ABAP Cleaner]
  SRV --> GIT[abapGit / gCTS / software components]
```

## 12. Best practices

- Standardise the ADT and ABAP Cleaner versions and profiles in the team.
- Run ABAP Unit and ATC before every transport release (or pull request).
- Keep the MCP server disabled unless you have agreed rules for AI agents
  (data access, authorisations, review).
- Use the API State view before using any SAP object.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Using SAP GUI for daily ABAP Cloud work | Cannot edit CDS/RAP; poorer checks | ADT |
| Running ABAP Cleaner on whole legacy packages in one transport | Huge diffs; review impossible | Clean on change ("boy scout rule") |
| Ignoring ATC findings with blanket exemptions | Clean Core erodes | Exemption process with approval |
| Following old Docker trial instructions | Image or licence renewal unavailable | Use an eligible BTP trial for cloud practice, or a matching sandbox for on-stack work |

## 14. Anti-patterns

- Different formatting rules per developer, producing noise in every diff.
- Treating abapGit as the production transport system without a decided
  process.

## 15. Performance considerations

- ADT performance depends on network latency to the server; prefer nearby
  systems or VPN optimisation.
- Large ATC runs belong in scheduled central runs, not interactive sessions.

## 16. Security considerations

- ADT uses the user's own authorisations; developer keys and S_DEVELOP
  apply on-premise.
- AI agents connected through MCP act with the developer's authorisations;
  review generated changes like any other code.
- Do not store system passwords in plain text configuration.

## 17. Testing strategies

- ABAP Unit from ADT (Ctrl+Shift+F10), coverage with Ctrl+Shift+F11; see
  [SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md).

## 18. Debugging and troubleshooting

| Problem | Hint |
| --- | --- |
| ADT cannot connect on-premise | SAP Logon entry, SNC, ICF services for ADT active |
| Object shows "not released" | Check API State; look for successor in Cloudification Repository |
| ABAP Cleaner changes too much | Use a smaller profile, lock specific rules |
| VS Code extension misses an object type | Fall back to Eclipse for that object |

## 19. Alternatives and trade-offs

| Choice | Trade-off |
| --- | --- |
| Eclipse vs VS Code | Completeness and maturity vs modern editor and AI integration |
| ABAP Cleaner vs pretty printer | Many rules and modernisation vs simple formatting |
| abapGit vs gCTS | Community flexibility vs SAP-supported transport integration |
| abaplint (open source, CI) | Runs outside the system in pipelines; complements ATC |

## 20. Real-world enterprise scenarios

> **Expert judgment:** A practical rollout for an on-premise team is: ADT for
> everyone, ABAP Cleaner with a team profile in week one, ATC with
> `ABAP_CLOUD_READINESS` reporting in month one, ABAP Unit required for new
> classes, and VS Code piloted by one or two developers.

## 21. Hands-on exercises

1. Install ADT and ABAP Cleaner; create an ABAP Project to a trial system.
2. Write a small legacy-style method and let ABAP Cleaner modernise it; review
   each change.
3. Run ATC with the cloud readiness variant on an old report (in the Docker
   trial) and list the findings.
4. Install ADT for VS Code and open the same class.

## 22. Exercises with reference solutions

**Exercise 3.** Expected findings for a typical classic report include direct
access to non-released tables, use of `WRITE` statements and selection
screens, and calls to non-released function modules. Each finding should be
classified as *replace with released API*, *wrap* (see
[SAP-CLOUD-ONPREM-001](03-developer-extensibility-on-premise-and-private-cloud.md)),
or *keep as classic code*.

## 23. Interview questions and answers

1. **Why is ADT mandatory for ABAP Cloud?** CDS, RAP and other modern object
   types are edited only in ADT; SAP GUI editors do not support them.
2. **What is new with VS Code?** SAP released ADT for VS Code in June 2026
   with a built-in, default-off MCP server for AI agents.
3. **What does ABAP Cleaner do?** Applies 100+ configurable cleanup rules
   (formatting, modern syntax, Clean ABAP) to code in the editor.
4. **Which ATC variants support cloud and Clean Core work?**
   `ABAP_CLOUD_READINESS` and `ABAP_CLEAN_CORE_DEVELOPMENT`.
5. **abapGit vs gCTS?** abapGit is open source and community-supported;
   gCTS is SAP's Git-enabled transport system.
6. **How do you practise ABAP Cloud without a company system?** Check the
   BTP trial or free tier eligibility and availability.

## 24. Mastery checklist

- [ ] ADT for Eclipse installed and connected.
- [ ] ABAP Cleaner installed with a chosen profile.
- [ ] I can run ATC with cloud readiness and explain findings.
- [ ] I know the current status and limits of ADT for VS Code.
- [ ] I have a working practice system.

## 25. Related topics

- [SAP-CLOUD-MODEL-001](01-abap-cloud-development-model.md)
- [SAP-CLOUD-RELEASED-APIS-001](02-released-apis-and-release-contracts.md)
- [SAP-CLOUD-ONPREM-001](03-developer-extensibility-on-premise-and-private-cloud.md)
- [SAP-CLOUD-BTP-ABAP-001](04-btp-abap-environment.md)
- [SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md)
- [SAP-ABAP-CLEAN-001](../02-Modern-ABAP/05-clean-abap.md)

## 26. Official documentation and references

- SRC-CLOUD-011 ADT for VS Code announcement
- SRC-CLOUD-012 ADT for VS Code tutorial
- SRC-CLOUD-010 Discontinuation of the local ABAP Cloud Developer Trial
- SRC-ABAP-007 ABAP Cleaner repository and documentation
- SRC-ABAP-008 code pal for ABAP
- SRC-CC-002 ATC and Clean Core governance

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. ADT for VS Code facts come from SAP's June 2026 announcement and tutorial; later releases may have changed scope.
- Verified against: SRC-CLOUD-010, SRC-CLOUD-011, SRC-CLOUD-012, SRC-ABAP-007, SRC-CC-002
- Not verified: ADT update site URL and supported Eclipse versions; some ADT shortcuts (ATC, format); VS Code extension ID; current trial availability.
