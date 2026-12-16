---
id: SAP-CC-ATC-001
title: ATC clean core governance
domain: CC
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-CC-LEVELS-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CC-CHEATSHEET-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-ENH-CATALOGUE-001
  - SAP-ENH-RCA-001
  - SAP-SWE-REVIEW-001
  - SAP-DEVOPS-TRANSPORT-001
  - SAP-DEVOPS-CICD-001
  - SAP-SEC-CVA-001
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
  - SAP-EA-ADR-001
  - SAP-REPL-CATALOGUE-001
  - SAP-REPL-SUCCESSORS-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Clean core checks: S/4HANA 2025 (built in), S/4HANA 2023 via SAP Note 3565942, or ATC on SAP BTP for any checked release"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 10
tags: [clean-core, atc, abap-test-cockpit, governance, exemptions, baseline, quick-fix, changelog, cloud-alm, kpi]
aliases: [clean core ATC checks, Usage of APIs check, ABAP_CLEAN_CORE_DEVELOPMENT, ABAP_CLEAN_CORE_READINESS, central ATC on BTP]
sources: [SRC-CC-001, SRC-CC-002, SRC-CC-003, SRC-CC-004, SRC-CC-006, SRC-CC-007, SRC-CC-008, SRC-CC-015, SRC-CC-016, SRC-CC-017, SRC-CC-018, SRC-CC-019, SRC-CC-020, SRC-CC-021, SRC-CC-022, SRC-CC-023]
---

# ATC clean core governance

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 10 hours (at 10 h/week: 1 week), plus set-up time in a real landscape |
| Market relevance | High - clean core governance with ATC is a standard workstream in RISE with SAP projects |
| Future relevance | High - SAP keeps extending the checks (quick fixes, changelog, dashboard import); expect frequent change |
| Clean Core relevance | The measurement and enforcement mechanism for Levels A to D |
| Products and releases | ATC on SAP BTP ABAP environment; S/4HANA 2025 (FPS01+ for the predefined variant); S/4HANA 2023 with SAP Note 3565942; ECC and S/4HANA below 2023 as checked systems only |
| Deployment models | On-premise, private cloud, BTP ABAP environment (as check system); ECC (checked remotely) |

> **Release note:** This topic is **volatile**. Check names, variants, Notes and availability below are as of 2026-12-15. Re-verify before a project starts, starting with SRC-CC-002 (updated by SAP as recently as October 2026).

## 1. Executive summary

The **ABAP test cockpit (ATC)** is SAP's tool for measuring and enforcing the clean core level of ABAP custom code. Since August 2025 SAP recommends a set of **clean core checks** instead of the earlier ABAP Cloud readiness checks for classic code (SRC-CC-002):

| Check | ATC category | What it detects |
| --- | --- | --- |
| Usage of APIs | Clean Core | Use of SAP objects graded by classification: released, classic API, internal, "no API", table read/write |
| Allowed SAP enhancement technologies | Clean Core | Enhancement implementations (ENHO) using not allowed technologies, such as enhancement points and sections |
| Search for customer modifications | Search functions | Modifications of SAP objects |
| Critical statements | Security | Statements SAP considers critical, configured with check parameters |

The SAP-recommended set-up is a **central ATC check system**, preferably **ATC on SAP BTP**, connected to development and quality systems, with **blocking mode** for Priority 1 and 2 findings at transport release (SRC-CC-002). Exemptions record accepted deviations, a baseline hides legacy findings, quick fixes automate some remediation, the changelog makes Level C measurable, and results can be imported into the RISE with SAP Methodology dashboard in SAP Cloud ALM (SRC-CC-006, SRC-CC-007).

## 2. Learning objectives

- Choose between ATC on SAP BTP and central ATC in S/4HANA 2023/2025.
- Build or select the right check variant (`ABAP_CLEAN_CORE_DEVELOPMENT`, own copy, `ABAP_CLEAN_CORE_READINESS`).
- Explain how *Usage of APIs* grades findings and how that maps to levels.
- Run exemptions and baselines as a governed process, not a loophole.
- Set up the changelog for SAP objects for Level C pre-upgrade checks.
- Define clean core KPIs and report them.
- Run ATC governance as a team routine.

## 3. Prerequisites

- [Clean Core Levels A to D](01-clean-core-levels.md) (SAP-CC-LEVELS-001).
- Familiarity with ATC in ADT: running checks, reading findings, check variants.
- Basic transport management (CTS) knowledge.

## 4. Conceptual explanation

### 4.1 From cloud readiness to clean core checks

Under the 3-tier model, governance used **ABAP Cloud readiness** checks (for example *ABAP Language Version*, *Usage of Released APIs*). Applied to classic code, these flag almost everything, because classic code is not meant to be ABAP Cloud. SAP's comparison shows a multiple reduction of critical findings when switching to the clean core checks, because the language version and cloud object type checks are no longer applied to classic code and *Usage of APIs* replaces *Usage of Released APIs* (SRC-CC-002).

> **Expert judgment:** The value is not the lower number; it is that the remaining errors are real technical debt (modifications, table writes, "no API" objects) and the warnings show Level C risk, so remediation effort goes where upgrade risk is.

### 4.2 Where the checks are available

| Check system | Clean core checks | Predefined variant | Source |
| --- | --- | --- | --- |
| ATC on SAP BTP (BTP ABAP environment) | Yes | `ABAP_CLEAN_CORE_DEVELOPMENT` | SRC-CC-002 |
| S/4HANA 2025 FPS01 and higher | Yes | `ABAP_CLEAN_CORE_DEVELOPMENT` | SRC-CC-002 |
| S/4HANA 2025 below FPS01 | Yes | Add checks to your own variant | SRC-CC-002 |
| S/4HANA 2023 | After SAP Note 3565942; keep current with SAP Note 3627152 | Add checks to your own variant | SRC-CC-002, SRC-CC-016, SRC-CC-017 |
| ECC, S/4HANA below 2023 | Not locally | Check remotely from ATC on BTP with `ABAP_CLEAN_CORE_READINESS`, or from a 2023/2025 central ATC with your own variant | SRC-CC-002 |

> **SAP official:** An SAP author states that the predefined `ABAP_CLEAN_CORE_DEVELOPMENT` variant contains the checks of `ABAP_CLOUD_DEVELOPMENT_DEFAULT` plus the four clean core checks, and that you can build the same variant yourself without waiting (SRC-CC-001, author reply). The technical check names given in that thread are `SYCM_USAGE_OF_APIS`, `SYCM_ALLOWED_ENH_TECHNOLOGY`, `CI_SEARCH_CUST_MODIFICATIONS` and `CI_CRITICAL_STATEMENTS`.

> **Unverified:** SAP's two descriptions (variant = cloud default plus four checks; and "language version checks are excluded for classic code") differ in detail. Inspect the delivered variant in your system before copying it.

> **Unverified:** A customer reported in SRC-CC-002 comments that SAP support confirmed the new checks need checked systems on SAP_BASIS 7.54 or higher, while an SAP author wrote that all S/4HANA releases and ECC should be supported as checked systems. Test remote checks against your oldest system early.

### 4.3 How *Usage of APIs* works

Inputs (SRC-CC-002, SRC-CC-003):

- The **released API** data source (the release information of the system, or a JSON such as `objectReleaseInfo_PCELatest.json` given in parameter *releasedAPIDataSource*, useful when checking an older system against current released APIs).
- The **classic API** data source `objectClassifications_SAP.json`, read from GitHub or uploaded with program `SYCM_API_CLASSIFICATION_MANAGR` if the system has no internet access.
- Optional **partner** classic API files (*partnerAPIDataSources*, SAP Note 3630552) (SRC-CC-019).
- Optional **changelog** content (SAP Note 3758771) (SRC-CC-006, SRC-CC-021).

Objects checked: interfaces, classes, function modules, CDS views, behavior definitions, DDIC tables and table views, programs and their subroutines. DDIC types (data elements, domains, table types, structures) are not checked (SRC-CC-002).

Result grading (SRC-CC-002):

| Usage in custom code | Message | Level implied |
| --- | --- | --- |
| Released API | None | A |
| Classic API | Information | B |
| Not classified (SAP internal) | Warning | C |
| "No API" | Error, naming a successor if provided | D |
| Read of DDIC table or table view | Warning | C |
| Write to DDIC table or table view | Error | D |
| Changelog hit (object or sub-object deleted in target release) | Warning (current scope: deletions) | C at risk; fix before upgrade |

> **Unverified:** SAP's official mapping table of findings to levels is in chapter 5.1.2 of the ABAP Extensibility Guide (SRC-CC-004), which was not retrieved. The "level implied" column follows the descriptions in SRC-CC-002 and SRC-CC-001 and is consistent with how the RISE dashboard derives Clean Core Share (SRC-CC-007).

> **Technical restriction:** Analysis of the JSON files and the custom code runs in the customer system; SAP states no customer data is sent to GitHub (SRC-CC-002).

### 4.4 Allowed SAP enhancement technologies

This check reports enhancement implementations (object type ENHO) that use a technology SAP does not allow for clean core (SRC-CC-002). An SAP author confirms that implicit and explicit enhancements are both Level D (SRC-CC-001). BAdI implementations are the expected alternative.

### 4.5 Search for customer modifications and the SD user-exit case

The modification search reports changes to SAP objects. Some classic user exits are, technically, modifications of SAP includes (the `SAPMV45A` sales document exits are the common example). SAP Note 3589866 treats these SD exits as meeting the clean core requirements, and SAP Note 3679781 lets you exclude such technical modifications from the check (SRC-CC-001, author replies; SRC-CC-022). A customer reported that VOFM routines still appeared after that note; treat that as open and check SAP's current guidance.

### 4.6 Critical statements

The *Critical statements* check (category *Security*) must be parameterized as SAP describes in SRC-CC-002. The parameter values were published as an image that could not be read for this module.

> **Unverified:** Exact parameter values for *Critical statements* in a clean core variant. Read the check documentation in your system and SRC-CC-002.

### 4.7 Exemptions and baseline

| Tool | Purpose | Governance rule (recommended practice) |
| --- | --- | --- |
| Exemption | Accept a specific finding with a reason, approved by a quality expert | One finding or object, reason, approver, expiry date, link to remediation item |
| Baseline | Hide all findings that existed at a point in time, so only new or changed code is judged | Create once per system before strict governance starts; never refresh it to hide new debt |
| Pragmas and pseudo-comments | Suppress findings in code | Whether they work is a system setting in transaction ATC basic settings; security (CVA) findings cannot be suppressed with pragmas (SRC-CC-002, author reply) |

> **SAP official:** For legacy code where adjustment is not worth it from an ROI view, create an initial ATC baseline for clean core findings before starting new clean core development; for necessary changes in old code that cannot use classic APIs, use exemptions to control internal object usage, monitored in the ATC exemption browser (SRC-CC-002). Details are in chapter 5.1.3 of the ABAP Extensibility Guide (SRC-CC-004).

On ATC on SAP BTP, developers request exemptions in ADT and quality experts approve them in the **Approve ATC Exemptions** app (SRC-CC-008).

### 4.8 Quick fixes

SAP Note 3752345 (prerequisite SAP Note 3762392) adds quick fixes to *Usage of APIs*. Currently they cover `SELECT` on SAP tables: if a successor CDS view exists and every used field maps to it, ADT can rewrite the statement (SRC-CC-002, SRC-CC-020).

### 4.9 Changelog for SAP objects (Level C)

- Content: SAP objects and sub-objects changed incompatibly in a release. Current version: **deletions** of classes, interfaces, function modules and CDS views and their components (methods, attributes, types, parameters, CDS fields), for **S/4HANA 2023 to 2025** upgrades. An SAP author added that BAdIs are also supported (SRC-CC-006).
- Delivery: inside the Simplification Database (SAP Note 3693326), activated by SAP Note 3758771, uploaded with `SYCM_API_CLASSIFICATION_MANAGR` as data type "Changelog". Only one changelog file can be active (SRC-CC-006).
- Where: upload to the system where ATC runs. At the time of writing it is **not yet available in ATC on SAP BTP**; SAP lists that as short-term roadmap (SRC-CC-006).
- When: SAP recommends including it in regular ATC checks during development, and at the latest before the upgrade, like simplification item checks (SRC-CC-006).

> **Forecast:** Changelog coverage for 2025 feature packs and later releases was "to be communicated" in October 2026 (SRC-CC-006). Expect scope to grow beyond deletions.

### 4.10 KPIs and SAP Cloud ALM

The RISE with SAP Methodology dashboard in SAP Cloud ALM accepts a **manual import of ATC results** and shows (SRC-CC-007):

| KPI | Meaning |
| --- | --- |
| Technical Debt Score | Aggregated score over all custom objects, weighted by severity of SAP object references; higher is worse; three-month trend |
| Clean Core Share | Distribution of custom objects across Levels A to D |

Prerequisites and limits (SRC-CC-007): the variant must include *Allowed SAP enhancement technologies*, *Usage of APIs* and *Critical statements*; other checks are ignored but enlarge the export, and the import file is limited to 100 MB. An SAP reply states Level A objects are determined from EarlyWatch Alert with online collectors (custom code analytics), referencing SAP Note 3761018. SAP Cloud ALM also maps other capabilities (Readiness Check, extension deployment, monitoring) to the clean core dimensions (SRC-CC-015).

Team KPIs to add yourself (**recommended practice**, not SAP-defined):

| KPI | Formula | Target direction |
| --- | --- | --- |
| New-code level | Share of objects created this quarter at Level A | Up |
| Level D count | Objects with at least one Level D finding | Down |
| Open exemptions | Count, and count past expiry | Down; zero expired |
| Wrapper count | Objects in wrapper packages | Down once SAP releases successors |
| Changelog hits | Findings from the changelog before an upgrade | Zero at upgrade go-live |

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    subgraph BTP["SAP BTP ABAP environment"]
      ATC["Central ATC<br/>(check variants)"]
      ACC["Analyze Custom Code app"]
      APP["Approve ATC Exemptions app"]
    end
    subgraph Land["S/4HANA landscape"]
      DEV["DEV<br/>developer scenario"]
      QAS["QAS"]
    end
    GH["Cloudification Repository<br/>(GitHub JSON)"]
    CALM["SAP Cloud ALM<br/>RISE dashboard"]
    GH --> ATC
    DEV -- "RFC via Cloud Connector" --> ATC
    QAS -- "RFC via Cloud Connector" --> ATC
    ATC --> ACC
    DEV -- "exemption request (ADT)" --> APP
    ACC -- "export results" --> CALM
```

Key set-up facts from SAP (SRC-CC-008):

- SAP recommends the **Cloud Integration Automation Service (CIAS)** guided workflow for set-up; the manual path needs the checked-system Notes listed in SAP Note 2364916 and remote stubs from SAP Note 2599695.
- The **developer scenario** lets developers in the on-premise system run central checks during development.
- SAP recommends a separate BTP ABAP landscape for ATC, ideally three systems (development for custom checks, test for pre-upgrade validation, productive), with sizing guidance in the blog. Systems can be hibernated when idle.
- Since BTP ABAP environment 2508 the old Custom Code Migration app is split into **Analyze Custom Code** and **Custom Code Migration**.
- **Schedule Custom Code Analysis** schedules periodic runs; ChaRM retrofit integration uses communication scenario `SAP_COM_0A68`.

## 6. Business use cases

- Contractual: partners must deliver code without new Priority 1 or 2 clean core findings.
- Upgrade readiness: count changelog hits and Level D objects to size an upgrade.
- Executive reporting: Clean Core Share trend per quarter.
- Audit: every Level C or D object has an approved exemption with a reason.

## 7. Technical use cases

- Transport gate in DEV (blocking Priority 1 and 2).
- Nightly or weekly scheduled runs over all custom code in QAS.
- Readiness analysis of an ECC system before conversion.
- Pre-upgrade run with the changelog loaded.

## 8. Step-by-step implementation

1. **Choose the check system.** ATC on SAP BTP if you can license it; otherwise a central S/4HANA 2023/2025 ATC system. Do not rely on local ATC in each system.
2. **Install Notes.** For 2023: SAP Note 3565942; then use the Note Analyzer files from SAP Note 3627152 on central and checked systems (SRC-CC-016, SRC-CC-017).
3. **Create the variant.** Use `ABAP_CLEAN_CORE_DEVELOPMENT` where delivered; otherwise copy `ABAP_CLOUD_DEVELOPMENT_DEFAULT` in ADT and add the four checks. *Search for customer modifications* is under *Search functions* and *Critical statements* under *Security* (SRC-CC-002).
4. **Provide data sources.** Online access to GitHub, or upload JSON with `SYCM_API_CLASSIFICATION_MANAGR`. Add partner files if you use partner add-ons with classic APIs.
5. **Set the global variant** and **blocking mode** for Priority 1 and 2 on transport tasks and requests in DEV (SRC-CC-002).
6. **Create the baseline** for existing findings in each system before switching blocking on.
7. **Define the exemption process** (section 11).
8. **Apply known false-positive fixes**: key user objects (SAP Note 3593439 with 3605376), SD user exits (SAP Notes 3589866, 3679781) (SRC-CC-022, SRC-CC-023).
9. **Load the changelog** before upgrade projects (SAP Notes 3693326, 3758771).
10. **Schedule** periodic runs and **export** results to the RISE dashboard.
11. **Review** KPIs monthly in a clean core board.

> **Recommended practice:** If your variant includes CVA security checks and CVA is not licensed, the variant will error; either license CVA or remove those checks (SRC-CC-002, author reply). SAP notes that ATC on SAP BTP includes SAP CVA security checks without a separate licence fee (SRC-CC-002).

## 9. Code examples

### 9.1 What a quick fix does (before and after)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | System with SAP Notes 3752345 and 3762392 |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom report logic |
| Required released APIs | `I_Product` (released CDS view for product master; verify field names) |
| Clean Core | Before: Level C (table read). After: no *Usage of APIs* finding for this statement |
| Known limitations | Quick fix only offered when a successor view exists and all fields map; the shape shown is illustrative, not the exact generated code |
| Verification | Illustrative or pseudocode |

```abap
" Before: direct read of SAP table MARA (warning, Level C)
SELECT matnr, mtart, matkl
  FROM mara
  WHERE mtart = @lv_type
  INTO TABLE @DATA(lt_products).

" After: the kind of statement the quick fix aims for (successor CDS view)
SELECT Product, ProductType, ProductGroup
  FROM I_Product
  WHERE ProductType = @lv_type
  INTO TABLE @DATA(lt_products_cc).
```

### 9.2 A team-level KPI calculation from an exported findings list

| Attribute | Value |
| --- | --- |
| SAP product | Not SAP code; runs on a developer machine |
| Target release | n/a |
| ABAP language version | n/a (Python 3) |
| Deployment model | NOT_APPLICABLE |
| Required objects | A CSV export of ATC findings; the column names below are **hypothetical** and must be adapted to your export |
| Required released APIs | None |
| Clean Core | Governance tooling |
| Known limitations | Implements the weakest-link rule; does not replace the SAP Cloud ALM KPIs |
| Verification | Illustrative or pseudocode |

```python
import csv
from collections import defaultdict

# Hypothetical columns: object_name, check_title, priority, message
SEVERITY_TO_LEVEL = {"error": "D", "warning": "C", "information": "B"}
ORDER = "ABCD"

def level_of(row):
    if row["check_title"] in ("Search for customer modifications",
                              "Allowed SAP enhancement technologies"):
        return "D"
    return SEVERITY_TO_LEVEL.get(row["priority"].lower(), "A")

def object_levels(path):
    worst = defaultdict(lambda: "A")
    with open(path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            lvl = level_of(row)
            if ORDER.index(lvl) > ORDER.index(worst[row["object_name"]]):
                worst[row["object_name"]] = lvl
    return worst

if __name__ == "__main__":
    levels = object_levels("atc_findings.csv")
    share = {l: sum(1 for v in levels.values() if v == l) for l in ORDER}
    print(share)  # objects without findings are not in the export: add them from your object list
```

## 10. Explanation of the code

- 9.1 shows why quick fixes are limited: the tool must find a successor and map every field (`matnr` to `Product`, and so on). Joins, aggregations or fields without a counterpart stop the quick fix. Always re-run unit tests after applying it, because CDS views can apply different filters or authorizations than the table.
- 9.2 shows the weakest-link aggregation and its main trap: objects without findings do not appear in an ATC export, so Level A or clean B objects must be added from a separate object inventory (SAP's dashboard uses EarlyWatch Alert data for this, SRC-CC-007).

## 11. Diagrams

Exemption workflow:

```mermaid
sequenceDiagram
    participant Dev as Developer (ADT)
    participant ATC as Central ATC
    participant QE as Quality expert
    participant Reg as Tech debt register
    Dev->>ATC: Run clean core variant
    ATC-->>Dev: Finding (e.g. warning: internal API)
    Dev->>Dev: Try released API, classic API, wrapper
    Dev->>ATC: Request exemption (reason, scope, expiry)
    ATC->>QE: Exemption request
    QE->>Reg: Check / create remediation item
    QE-->>ATC: Approve or reject
    ATC-->>Dev: Transport release allowed if approved
```

## 12. Best practices

1. One **central** check system and one **global** variant; no local variants that differ by team.
2. **Blocking** for Priority 1 and 2 in DEV from day one for new code; baseline for old code (SRC-CC-002).
3. Exemptions are **specific** (object and finding), **justified** (why no released or classic API), **time-bound**, and **linked** to a remediation item or an SAP influence request.
4. Keep the Cloudification Repository data **current**; stale JSON makes classic APIs look internal.
5. Run the **changelog** check in development continuously, not only before upgrades (SRC-CC-006).
6. Report KPIs per **team and package**, so improvements are owned.
7. Re-check SAP Note 3627152's Note Analyzer files after each support package (SRC-CC-017).

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Copying `ABAP_CLOUD_DEVELOPMENT_DEFAULT` for classic code without adding clean core checks | Thousands of cloud-readiness findings, team ignores ATC | Use the clean core variant |
| Missing checked-system Notes | Dumps or "check failed" during remote runs | Run SAP Note 3627152 analyzer files on checked systems too; SAP authors also pointed to SAP Note 3373034 for missing function modules in checked systems (SRC-CC-002 comments) |
| Refreshing the baseline to pass a release | Hides new Level D debt | Baseline only once; use exemptions |
| Exempting by package wildcard | Debt invisible | Exempt per finding |
| No internet access and no JSON upload | Classic APIs reported as internal | Upload with `SYCM_API_CLASSIFICATION_MANAGR` |
| Expecting the changelog on ATC on BTP | No changelog findings | Upload it in a local 2023+ system for now (SRC-CC-006) |

## 14. Anti-patterns

- **Pragma culture:** allowing pseudo-comments for clean core findings. Use exemptions so a second person approves.
- **Dashboard gaming:** chasing Clean Core Share by deleting unused objects only. Deleting unused code is good, but report it separately so the real remediation trend stays visible.
- **ATC as the only gate:** ATC cannot see architectural misuse (for example a released API used in the wrong LUW). Keep human design review.

## 15. Performance considerations

- Large remote runs: SAP suggests elastic scaling of the BTP ABAP environment for parallel ATC runs, activated by ticket (SRC-CC-008).
- Schedule full-system runs outside working hours; developer-scenario checks are per object and fast.
- RISE dashboard import is limited to 100 MB; keep the export variant lean (SRC-CC-007).

## 16. Security considerations

- The RFC user in checked systems needs current authorizations; SAP points to SAP Note 3548772 for a role update before BTP upgrades (SRC-CC-008).
- Use the Cloud Connector to expose only the needed RFC resources.
- Security (CVA) findings cannot be suppressed with pragmas (SRC-CC-002, author reply).

## 17. Testing strategies

- Pilot the variant on a representative package set and compare against expected levels from manual classification.
- Keep a set of "canary" objects with known findings (one per level) and run them after every Note or JSON update to detect regressions in the checks themselves.
- Test remote checks against your oldest checked system first.

## 18. Debugging and troubleshooting

| Symptom | Where to look |
| --- | --- |
| *Clean Core* category missing in a copied variant | SAP author advised a ticket on BC-DWB-TOO-ATF (SRC-CC-001 comment) |
| Results differ between SCI and ATC | SAP author advised a ticket on BC-DWB-CEX-CCM (SRC-CC-002 comment) |
| SSL error reading GitHub JSON | Install certificates or upload JSON offline |
| Key user objects flagged | SAP Notes 3593439 and 3605376 (SRC-CC-023) |
| Classic ALV function module flagged as internal | Not every ALV object is a classic API; use the nominated ones (SRC-CC-002 comment) |

## 19. Alternatives and trade-offs

| Option | Pros | Cons |
| --- | --- | --- |
| ATC on SAP BTP | SAP's recommendation; current checks first; CVA included; exemption app; works for ECC | Licence for BTP ABAP environment; Cloud Connector set-up; changelog not yet available there |
| Central ATC in S/4HANA 2023/2025 | No extra licence; changelog available | Notes to maintain; updates slower |
| Local ATC per system | Simple | Inconsistent variants; not recommended |
| Third-party code quality tools | Extra rules, dashboards | Do not replace SAP's classification data; must stay in sync |

## 20. Real-world enterprise scenarios

1. **Retail brownfield after conversion.** 18,000 custom objects (illustrative number). Baseline created; new code blocked on Priority 1 and 2. First quarter: Level D table writes on purchasing tables are fixed first using quick fixes for reads and BAPIs or RAP BO interfaces for writes.
2. **Partner add-on in a fashion system.** The partner provides an `objectClassifications_<namespace>.json` for its own classic APIs, loaded via the partner parameter (SAP Note 3630552), so customer code calling the add-on is graded correctly.
3. **Upgrade 2023 to 2025.** Changelog loaded in QAS two months before the upgrade; 40 hits (illustrative) on deleted function module parameters; fixed before the technical upgrade.

## 21. Hands-on exercises

1. In a trial or sandbox system, create a variant with the four checks and run it on three objects you wrote.
2. Upload `objectClassifications_SAP.json` with `SYCM_API_CLASSIFICATION_MANAGR` in a system without internet access (if available).
3. Write an exemption policy for your team (one page).
4. Define five KPIs and their data sources.

## 22. Exercises with reference solutions

**Exercise 1.** Your customer runs ECC 6.0 and wants a clean core readiness score. How?

*Solution:* Use ATC on SAP BTP with `ABAP_CLEAN_CORE_READINESS`, or a central S/4HANA 2023/2025 ATC with your own variant containing all *Clean Core* checks, set *releasedAPIDataSource* to the latest private cloud released API file, then run remotely (SRC-CC-002). Expect Level A to be absent because ECC has no ABAP Cloud.

**Exercise 2.** A developer asks for an exemption for `SELECT` on `VBAK`. What do you ask first?

*Solution:* Is there a released successor view (try the quick fix), a classic API, or an existing wrapper? If none, approve a time-bound exemption, place the read in a wrapper, and record a remediation item.

**Exercise 3.** Why are the CVA checks failing your new variant?

*Solution:* CVA is not licensed in the checking system; remove CVA checks or license CVA (SRC-CC-002 author reply). On ATC on BTP, CVA is included.

## 23. Interview questions and answers

1. **Which four checks make up the clean core set?** *Usage of APIs*, *Allowed SAP enhancement technologies*, *Search for customer modifications*, *Critical statements*.
2. **What does *Usage of APIs* report for a classic API?** Information (no level penalty below B).
3. **And for a table write?** Error (Level D).
4. **What is SAP's recommended check system?** Central ATC on SAP BTP ABAP environment.
5. **How do you check ECC code for clean core readiness?** Remote ATC from BTP with `ABAP_CLEAN_CORE_READINESS`.
6. **Baseline vs exemption?** Baseline hides all pre-existing findings at a point in time; an exemption accepts one finding with a reason and approver.
7. **What is the changelog for SAP objects?** A list of incompatible changes to SAP objects per release, evaluated by *Usage of APIs* to qualify Level C code before upgrades.
8. **What KPIs does SAP Cloud ALM show?** Technical Debt Score and Clean Core Share in the RISE with SAP Methodology dashboard.
9. **How do you deal with an air-gapped system?** Upload the JSON data sources with `SYCM_API_CLASSIFICATION_MANAGR`.
10. **What do quick fixes currently cover?** `SELECT` on SAP tables with a mappable successor CDS view.
11. **Why can a key user field show up as a finding?** Generated key user objects were flagged; SAP Note 3593439 excludes them.
12. **How would you stop pragmas bypassing clean core findings?** Disable the pragma setting for ATC findings in basic settings and use exemptions instead.

## 24. Mastery checklist

- [ ] I can name the four checks and where each lives in the variant.
- [ ] I know which variant to use per release and check system.
- [ ] I can grade findings into levels.
- [ ] I can run an exemption and baseline process.
- [ ] I can set up the changelog and explain its current scope.
- [ ] I can explain and report the SAP Cloud ALM clean core KPIs.

## 25. Related topics

- [Clean Core Levels A to D](01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [Clean core decision trees](03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [Wrapper pattern](04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [Brownfield remediation](05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [Clean core cheat sheet](06-clean-core-cheat-sheet.md) (SAP-CC-CHEATSHEET-001)

## 26. Official documentation and references

SAP Notes named here all appear in SAP-authored public sources; all need an S-user (access restricted):

| SAP Note | Purpose (as described in the citing source) | Cited in |
| --- | --- | --- |
| 3565942 | Clean core checks for S/4HANA 2023 | SRC-CC-002 |
| 3627152 | Updates and Note Analyzer files for clean core checks | SRC-CC-002, SRC-CC-006 |
| 3578329 | Frameworks and technologies per clean core level | SRC-CC-002 |
| 3630552 | Partner classic APIs in *Usage of APIs* | SRC-CC-002 |
| 3752345, 3762392 | Quick fixes for *Usage of APIs* | SRC-CC-002 |
| 3693326, 3758771 | Changelog download and ATC support | SRC-CC-006 |
| 3589866, 3679781 | SD user exits; excluding technical modifications | SRC-CC-001 (author replies) |
| 3593439, 3605376 | Excluding key user objects | SRC-CC-002 (author replies) |
| 3761018 | Object types considered for extensibility KPIs | SRC-CC-007 (SAP reply) |
| 2364916, 2599695, 3548772 | Checked-system Notes, remote stubs, RFC user authorizations for ATC on BTP | SRC-CC-008 |

Primary documents: SRC-CC-004 (ABAP Extensibility Guide, chapters 5.1.2 and 5.1.3), SRC-CC-002, SRC-CC-006, SRC-CC-007, SRC-CC-008.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for check names, severities, availability and Note references; Medium for variant composition details and checked-system minimum release.
- Verified against: SRC-CC-001, SRC-CC-002, SRC-CC-006, SRC-CC-007, SRC-CC-008.
- Not verified: Extensibility Guide chapters 5.1.2 and 5.1.3 (not retrieved); *Critical statements* parameter values; content of all cited SAP Notes (restricted); minimum SAP_BASIS of checked systems; exact quick fix output.
