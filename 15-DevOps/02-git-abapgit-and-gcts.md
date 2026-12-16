---
id: SAP-DEVOPS-GIT-001
title: Git for ABAP - abapGit, gCTS and software components in the ABAP environment
domain: DEVOPS
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-DEVOPS-TRANSPORT-001
related_topics:
  - SAP-DEVOPS-TRANSPORT-001
  - SAP-DEVOPS-BRANCHING-001
  - SAP-DEVOPS-CICD-001
  - SAP-CLOUD-TOOLING-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-SWE-REVIEW-001
  - SAP-SWE-DESIGN-001
  - SAP-SWE-DOCS-001
  - SAP-SEC-SECRETS-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "abapGit: ABAP 7.02 SP08+; gCTS: S/4HANA 1909+ (2023 and 2025 add features); ABAP environment: software components (current)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 12
tags: [git, abapgit, gcts, software-component, byog, manage-software-components, github, gitlab, devops, version-control]
aliases: [Git-enabled CTS, gCTS, abapGit, Bring Your Own Git, BYOG, Manage Software Components]
sources: [SRC-DEVOPS-001, SRC-DEVOPS-002, SRC-DEVOPS-006, SRC-DEVOPS-011, SRC-DEVOPS-012, SRC-DEVOPS-013, SRC-DEVOPS-014, SRC-SWE-004, SRC-REL-010]
---

# Git for ABAP - abapGit, gCTS and software components in the ABAP environment

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 12 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | Medium-high - Git skills are expected in modern SAP teams; adoption on-premise is uneven, but job descriptions for architects increasingly mention abapGit, gCTS or Git-based ABAP. |
| Future relevance | High - the ABAP environment is Git-based by design (software components), and AI-assisted development works best when code is serialised in Git. |
| Clean Core relevance | Context dependent - Git does not make code cleaner, but it enables pull requests, linters and pipelines that enforce Clean Core rules. |
| Products and releases | abapGit (open source, ABAP 7.02 SP08+), gCTS (S/4HANA 1909+), SAP Business AI Platform (formerly SAP BTP) ABAP environment |
| Deployment models | ECC, S/4HANA on-premise and private cloud, ABAP environment |

## 1. Executive summary

There are three ways ABAP meets Git, and they solve different problems:

| Tool | What it is | Owner | Main use |
| --- | --- | --- | --- |
| **abapGit** | Git client written in ABAP, serialises objects to files | Open-source community (MIT licence) | Sharing code, backups, moving code between systems, linting with abaplint, open-source ABAP |
| **gCTS** (Git-enabled CTS) | CTS integration where released transports are pushed to a Git repository and pulled into other systems | SAP | Git-based distribution and history for S/4HANA landscapes |
| **Software components** in the ABAP environment | Git-backed units of development, managed with the *Manage Software Components* app, optionally with your own Git repository (Bring Your Own Git) | SAP | Standard way to move code between ABAP environment systems |

abapGit is **not** SAP-supported product software; gCTS and software components are. gCTS is alive: SAP published feature updates for S/4HANA 2023 (commit tags, a dependency editor, scheduled background activities) and S/4HANA 2025 (new Java runtime requirement, client-specific credentials, scheduled merge and deploy) (SRC-DEVOPS-001, SRC-DEVOPS-002).

> **SAP official:** gCTS in S/4HANA 2025 requires OpenJDK 17 or SapMachine 21 (LTS) or higher; with older Java versions gCTS stops working (SRC-DEVOPS-002).

## 2. Learning objectives

1. Explain how abapGit serialises ABAP objects and what it cannot transport (for example customizing content in general).
2. Explain gCTS repository roles, the relation between transport requests and commits, and the 2023 and 2025 feature additions.
3. Set up a software component with Bring Your Own Git in the ABAP environment and describe its restrictions.
4. Choose between abapGit, gCTS and CTS-only for a given landscape.
5. Write `.abapgit.xml` and `.gitignore`-style repository hygiene and an `abaplint.json` starter.
6. Explain the risks: secrets in repositories, non-SAP-supported tools in production, mixed CTS and Git flows.

## 3. Prerequisites

- [SAP-DEVOPS-TRANSPORT-001](01-transport-management.md) for CTS fundamentals.
- Basic Git commands: clone, commit, branch, merge, pull request.
- Tool landscape in [SAP-CLOUD-TOOLING-001](../04-ABAP-Cloud/05-abap-cloud-tooling.md).

## 4. Conceptual explanation

### 4.1 Why Git is different from CTS

CTS stores *object versions inside each system* and moves *requests*. Git stores *files* with a complete history and moves *commits* between repositories. CTS has no branches; Git branching is cheap. CTS imports overwrite; Git merges and shows conflicts. The difficulty in ABAP is that the runtime state of an object lives in the database of one system, so two developers on two branches cannot each have "their" version active in the same system at the same time.

> **Technical restriction:** In a single ABAP system one active version of an object exists per system. Branching only helps when each branch has its own system (or client-independent isolation is not needed). This is the core reason why Git branching strategies for ABAP look different from those for Java or JavaScript (see [SAP-DEVOPS-BRANCHING-001](03-branching-and-release-management.md)).

### 4.2 abapGit

abapGit serialises repository objects into files (for example `zcl_x.clas.abap` plus an XML metadata file) and writes them to a Git remote or a ZIP file (SRC-SWE-004). It works with GitHub, GitLab, Bitbucket, Azure DevOps and others and runs on ABAP 7.02 SP08 or higher. You install it as the standalone program `ZABAPGIT_STANDALONE` or as a developer version. An ADT plug-in exists and is used to move objects into the ABAP environment and S/4HANA Cloud, for example when lifting on-premise code to the cloud (SRC-DEVOPS-012).

Typical uses:

- open-source ABAP (libraries, tools, cheat sheets, SAP samples),
- backup and diff of custom code outside the SAP system,
- feeding static analysis (abaplint) and AI assistants with real files,
- moving code between unconnected systems (for example sandbox to trial).

> **Expert judgment:** Treat abapGit in production landscapes as a developer tool for export, review and analysis. If you deploy productive code with abapGit (pull into QAS or PRD), you bypass CTS audit trails unless you combine it with transport recording, and you rely on community support. Most enterprises keep CTS as the deployment channel and use abapGit for the "Git side" only.

### 4.3 gCTS

gCTS connects a transport-enabled ABAP system to a Git repository:

1. The developer works in the development system and records objects in transport requests as usual.
2. When the request (or task) is released, gCTS creates a **commit** and pushes it to the remote repository.
3. Downstream systems **pull** commits (or switch to a tag or branch) and import the content.

Repository **roles** matter: in the project "Piper" gCTS scenario the repository has role *Development* in the development system and *Provided* in downstream systems (SRC-DEVOPS-006). A Java-based client component in the system does the Git work; that is why the Java runtime requirement exists.

Feature additions verified for this module:

| Release | Feature (source) |
| --- | --- |
| S/4HANA 2023 | Commit tags with semantic versioning (written to a properties file); graphical dependency editor between repositories (tags required); scheduled background activities for clone, pull and switch branch; change of repository owner; synchronisation of user permissions and teams from GitHub or GitLab (SRC-DEVOPS-001) |
| S/4HANA 2025 | OpenJDK 17 or SapMachine 21 LTS or higher required; credentials become client-specific; an extra commit adds a gCTS properties file on first push (pulling that commit in other contexts removes repository content from the system - read the blog before upgrading); merge branch and deploy as background jobs; dependencies considered on pull, clone and switch branch; SE09 category "Local Change Requests" shown as "No Target System" when gCTS is used (SRC-DEVOPS-002) |

SAP Note 2821718 is the central note for gCTS (cited in SRC-DEVOPS-001; restricted, not read here).

> **Unverified:** An independent 2026 article states that gCTS is not suited for SAP Note implementations and modification adjustment transports, which continue through classic CTS in a mixed mode, and that some SAP Solution Manager ChaRM integration with gCTS is limited to specific Git providers (SRC-DEVOPS-013). These statements were not confirmed against SAP documentation in this session.

### 4.4 Software components in the ABAP environment

In the SAP Business AI Platform (formerly SAP BTP) ABAP environment, custom code lives in **software components**. A software component is a Git-backed unit with a structure package. You create, clone, pull and switch branches with the **Manage Software Components** app; releasing a transport request in the development system pushes to the repository; target systems clone the component with role *Target* (SRC-DEVOPS-011).

With **Bring Your Own Git (BYOG)** you connect your own Git repository instead of the SAP-managed one. Restrictions stated in the SAP tutorial (SRC-DEVOPS-011):

- the repository must be reachable from the public internet (repositories only in a private network are not supported),
- you must not change code directly in the remote repository and import it,
- a generated JSON file in the repository must not be edited,
- deleting a software component unlinks it irreversibly,
- branches are created in the Git provider's UI.

## 5. Internal working and architecture

```mermaid
sequenceDiagram
    participant Dev as Developer (ADT)
    participant DEV as DEV system (gCTS role Development)
    participant Git as Git remote (GitHub/GitLab/...)
    participant QAS as QAS system (role Provided)
    Dev->>DEV: change objects, record in transport task
    Dev->>DEV: release task/request
    DEV->>Git: gCTS commit + push
    Note over Git: pull request, abaplint, review (optional)
    QAS->>Git: pull commit / switch tag (manual, job or pipeline)
    QAS->>QAS: import objects, activate
```

abapGit works differently: there is no automatic push on release. The developer stages objects in the abapGit UI (or ADT plug-in), commits and pushes. Pulling into another system creates or overwrites objects there; you choose a package and, in transport-enabled packages, a transport request to record the changes.

## 6. Business use cases

- **Audit-friendly code history:** every productive change is a Git commit with author, time and diff.
- **Partner and multi-system delivery:** the same component is pulled into several systems (for example regional S/4HANA systems).
- **Cloud migration:** moving reusable on-premise code into the ABAP environment with the abapGit ADT plug-in, then refactoring to ABAP Cloud.
- **AI-assisted engineering:** code in Git can be analysed by AI coding assistants and linters without direct system access.

## 7. Technical use cases

- Pull-request review on a gCTS repository before downstream pull.
- Static analysis with abaplint on abapGit-serialised code in a pipeline.
- Tag-based deployment: pull tag `v1.4.0` into QAS, run tests, then into PRD.
- Dependency handling between repositories (2023 dependency editor; 2025 dependency prompts on pull) (SRC-DEVOPS-001, SRC-DEVOPS-002).

## 8. Step-by-step implementation

### 8.1 Evaluate gCTS for an on-premise landscape

1. Confirm the release (S/4HANA 1909+; better 2023+ for tags and dependencies) and the Java runtime prerequisite for 2025.
2. Read SAP Note 2821718 and the gCTS documentation for your release.
3. Decide the repository cut: one repository per software layer or product area (see [SAP-SWE-DESIGN-001](../14-Software-Engineering/01-design-principles-and-modularisation.md)), not one per developer.
4. Configure the Git server, technical credentials (client-specific in 2025) and network access.
5. Create the repository with role Development in DEV and clone it in QAS with role Provided.
6. Define who may pull into QAS and PRD, and whether pulls happen by job, pipeline or manually.
7. Pilot with one non-critical package; measure import times and conflicts before scaling.

### 8.2 Set up BYOG in the ABAP environment (outline)

Follow the SAP tutorial (SRC-DEVOPS-011) for exact screens. The outline:

1. Create an empty repository at your Git provider, reachable from the internet; create a technical user or token with minimal scope.
2. In *Manage Software Components*, create a software component of type Development and link it to the repository URL with credentials.
3. Clone it into the development system; develop in its structure package.
4. Release transport requests to push.
5. In the test system, clone the component with role Target and pull.

### 8.3 Use abapGit for export and analysis

1. Install the standalone program in a sandbox or development system according to the abapGit documentation.
2. Create an online repository linked to a package; push.
3. Add `abaplint.json` to the repository and run abaplint locally or in CI (see [SAP-SWE-REVIEW-001](../14-Software-Engineering/03-code-review-and-static-analysis.md)).

## 9. Code examples

### 9.1 `.abapgit.xml` repository settings

| Attribute | Value |
| --- | --- |
| SAP product | abapGit (open source) on any supported ABAP system |
| Target release | ABAP 7.02 SP08+ (abapGit requirement) |
| ABAP language version | Not applicable (repository metadata) |
| Deployment model | ECC, on-premise, private cloud; ABAP environment via ADT plug-in |
| Required objects | abapGit installed; package `ZRETAIL_ASSORTMENT` |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Element names as commonly generated by abapGit; generate the file with abapGit rather than writing it by hand |
| Verification | Illustrative or pseudocode |

```xml
<?xml version="1.0" encoding="utf-8"?>
<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">
 <asx:values>
  <DATA>
   <MASTER_LANGUAGE>E</MASTER_LANGUAGE>
   <STARTING_FOLDER>/src/</STARTING_FOLDER>
   <FOLDER_LOGIC>PREFIX</FOLDER_LOGIC>
   <IGNORE>
    <item>/.gitignore</item>
    <item>/LICENSE</item>
    <item>/README.md</item>
    <item>/abaplint.json</item>
   </IGNORE>
  </DATA>
 </asx:values>
</asx:abap>
```

### 9.2 Starter `abaplint.json` for a legacy on-premise package

| Attribute | Value |
| --- | --- |
| SAP product | abaplint (open source) on abapGit-serialised code |
| Target release | Any; set the `version` to your system's ABAP version |
| ABAP language version | Standard ABAP (checked offline) |
| Deployment model | Any (runs outside SAP) |
| Required objects | abapGit repository |
| Required released APIs | None |
| Clean Core | Supports Level A/B goals when rules are tightened |
| Known limitations | Rule names and keys must be checked at rules.abaplint.org; pin the abaplint version (SRC-SWE-003) |
| Verification | Illustrative or pseudocode |

```json
{
  "global": {
    "files": "/src/**/*.*",
    "skipGeneratedGatewayClasses": true,
    "skipGeneratedPersistentClasses": true
  },
  "syntax": {
    "version": "v757",
    "errorNamespace": "^(Z|Y|LCL_|TY_|LIF_)"
  },
  "rules": {
    "obsolete_statement": true,
    "line_length": { "length": 120 },
    "max_one_statement": true,
    "sql_escape_host_variables": true,
    "unused_variables": true
  }
}
```

### 9.3 Developer workflow on a gCTS-backed repository (shell, illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | gCTS on S/4HANA 2023+ with GitHub or GitLab |
| Target release | S/4HANA 2023+ |
| ABAP language version | Not applicable |
| Deployment model | On-premise, Private Cloud |
| Required objects | gCTS repository linked to the development system |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Assumes a team rule that commits come only from gCTS (no direct edits of ABAP files in Git) |
| Verification | Illustrative or pseudocode |

```bash
# Review side only: commits are created by gCTS when transports are released.
git clone https://git.example.com/retail/assortment-core.git
cd assortment-core
git log --oneline -5                  # one commit per released request/task
git diff v1.3.0..main -- src/         # what changed since the last tag
git tag -a v1.4.0 -m "Release train 2027-02"   # or tag via gCTS UI (2023+)
git push origin v1.4.0
# Downstream system pulls the tag via gCTS (UI, scheduled job or pipeline)
```

## 10. Explanation of the code

Example 9.1 tells abapGit where the serialised files go (`/src/`), how folders map to subpackages (`PREFIX` logic) and which repository files to ignore during deserialisation. Let abapGit generate it; edit only the ignore list. Example 9.2 configures abaplint: `syntax.version` must match the oldest system the code runs on; `errorNamespace` defines which objects are yours. The rule names shown are examples - always confirm them in the rule documentation because abaplint does not follow semantic versioning (SRC-SWE-003). Example 9.3 shows the review side of gCTS. The key team rule is that the system is the source of truth for ABAP objects: commits come from released transports, and nobody edits ABAP files directly in the remote and expects them to appear in DEV.

## 11. Diagrams

### 11.1 Decision tree

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A[Where does the code run?] -->|ABAP environment| B[Software components, optionally BYOG]
    A -->|S/4HANA on-prem or private cloud| C{Need Git as deployment channel?}
    C -->|No - CTS stays| D[CTS + abapGit export for review/linting]
    C -->|Yes| E{S/4HANA 1909+ and team ready for Git ops?}
    E -->|Yes| F[gCTS pilot, 2023+ preferred]
    E -->|No| D
    A -->|ECC| D
```

## 12. Best practices

1. **One source of truth per object.** Either the system (gCTS, software components) or the repository, never both editable.
2. **Repository cut follows architecture,** not team structure: a repository per software component or product area with clear dependencies.
3. **Use tags for releases** (gCTS 2023+ supports commit tags) and deploy tags, not moving branch heads, to production.
4. **Protect the main branch** at the Git provider: required reviews, no force push.
5. **No secrets in repositories.** Credentials belong in communication arrangements or secure stores, not in code or config files (see [SAP-SEC-SECRETS-001](../16-Security/05-secrets-privacy-and-audit-logging.md)).
6. **Pin tool versions** (abapGit build, abaplint version, Java runtime for gCTS).
7. **Read release-specific gCTS notes before upgrades** - the 2025 properties-file commit and client-specific credentials change operations (SRC-DEVOPS-002).

## 13. Common mistakes

- Expecting two branches to be active at the same time in one ABAP system.
- Pulling abapGit content into a transport-enabled package without assigning a transport request and losing the audit trail.
- Editing the generated JSON file in a BYOG repository (SRC-DEVOPS-011).
- Upgrading to S/4HANA 2025 without updating the Java runtime used by gCTS.
- Storing customizing in abapGit and assuming it behaves like a transport.

## 14. Anti-patterns

| Anti-pattern | Better |
| --- | --- |
| "Git as backup only" with no review or CI | Add pull requests and linting so Git changes behaviour |
| One repository for the whole Z namespace | Repositories per component with declared dependencies |
| Mixing manual CTS imports and gCTS pulls for the same objects in the same target | Decide one channel per object set |
| abapGit pulls into production by developers | CTS or gCTS with operator control |

## 15. Performance considerations

Large repositories (thousands of objects) make pulls and activations slow. Split by component, and prefer incremental pulls. gCTS 2023+ background scheduling for clone, pull and switch branch avoids dialog timeouts (SRC-DEVOPS-001). abapGit serialisation of very large packages in dialog can hit time limits; use background mode where offered.

## 16. Security considerations

- Git credentials and tokens: use least-privilege technical users; in S/4HANA 2025 gCTS credentials are client-specific, which affects who maintains them (SRC-DEVOPS-002).
- Repository visibility: BYOG repositories must be reachable from the internet; that does not mean public - use private repositories with access control (SRC-DEVOPS-011).
- abapGit is open source; its use in regulated systems needs an internal approval and version pinning.
- Commit history is permanent: a leaked secret must be rotated, not just deleted from the latest commit.
- Permission sync from GitHub or GitLab (gCTS 2023) depends on matching e-mail addresses between Git provider and SAP users (SRC-DEVOPS-001); review the mapping.

## 17. Testing strategies

Use the Git step as a trigger for automated checks: ATC and ABAP Unit after a pull into a test system (Piper gCTS scenario steps `gctsDeploy`, `gctsExecuteABAPQualityChecks`, `gctsRollback`, SRC-DEVOPS-006 - note the archive status in [SAP-DEVOPS-CICD-001](04-ci-cd-for-abap.md)), and abaplint on every pull request.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| gCTS stopped working after upgrade | Java runtime version (2025 requirement) |
| Users cannot push after upgrade | Client-specific credentials need maintenance per client (2025) |
| Pull removed objects unexpectedly | Properties-file commit behaviour described in SRC-DEVOPS-002; restore from previous commit |
| abapGit shows diffs for unchanged objects | Different abapGit versions serialise differently; pin versions |
| BYOG clone fails | Repository reachability from the internet and credentials |

## 19. Alternatives and trade-offs

| Approach | Use when | Avoid when |
| --- | --- | --- |
| CTS only | Stable landscape, low change volume, strong ChaRM/Cloud ALM process | You need code review and CI on every change |
| CTS + abapGit export | You want review and linting without changing deployment | You need branch-based parallel development |
| gCTS | S/4HANA 2023+ and a team ready to operate Git | You rely heavily on SAP Note implementations and modifications in the same objects (verify) |
| Software components (ABAP environment) | Any ABAP environment development | Not optional there |

## 20. Real-world enterprise scenarios

**Lift to the ABAP environment.** A retailer extracts reusable pricing utilities from S/4HANA with the abapGit ADT plug-in into a new software component, then refactors to ABAP Cloud with ATC Cloud readiness checks.

**gCTS pilot.** A team on S/4HANA 2023 pilots gCTS for its IBP integration package. Each released request becomes a commit; a nightly job pulls into QAS; a pipeline runs ATC and ABAP Unit. Tags mark release trains.

**Open-source reuse.** Developers import SAP sample repositories (for example the ABAP cheat sheets) into a trial or sandbox with abapGit for learning, never into production packages.

## 21. Hands-on exercises

1. Install abapGit in a sandbox, push one package to a private repository, and inspect the files.
2. Run abaplint locally on the repository with example 9.2 and fix three findings.
3. In an ABAP environment trial or test tenant, create a software component and follow the BYOG tutorial.
4. Write a one-page decision record "CTS only vs gCTS" for your landscape (see [SAP-SWE-DOCS-001](../14-Software-Engineering/05-technical-documentation-and-adrs.md)).

## 22. Exercises with reference solutions

**Exercise 1.** Two developers want to work on feature branches A and B for the same class in one DEV system with gCTS. What happens?

*Solution:* Only one version of the class can be active in the system. Switching the branch in DEV switches the active version for everyone. Use one DEV system per parallel line, sequence the work, or isolate changes into different objects (see SAP-DEVOPS-BRANCHING-001).

**Exercise 2.** After upgrading to S/4HANA 2025, gCTS pulls fail and users report missing credentials. Name two likely causes.

*Solution:* The Java runtime is older than OpenJDK 17 or SapMachine 21; credentials became client-specific and must be maintained in each client (SRC-DEVOPS-002).

**Exercise 3.** A colleague edited an ABAP class file directly on GitHub in a BYOG repository. What do you do?

*Solution:* Revert the commit in the repository. The tutorial states that code must not be changed in the remote and then imported (SRC-DEVOPS-011); make the change in the development system and release a transport.

## 23. Interview questions and answers

1. **What is the difference between abapGit and gCTS?** abapGit is an open-source ABAP Git client that serialises objects and pushes on demand; gCTS is SAP's CTS integration that commits released transports to a Git repository and pulls them into other systems.
2. **Is gCTS deprecated?** No. SAP published new features for S/4HANA 2023 and 2025 (SRC-DEVOPS-001, SRC-DEVOPS-002).
3. **What changed for gCTS in S/4HANA 2025?** New Java runtime requirement, client-specific credentials, properties-file commit on first push, scheduled merge and deploy, dependency handling on pull.
4. **How does Git work in the ABAP environment?** Through software components managed with the Manage Software Components app; optionally connected to your own repository with Bring Your Own Git.
5. **Why can't ABAP use feature branches like Java?** One active version per object per system; parallel branches need parallel systems.
6. **What are gCTS repository roles?** For example Development in the source system and Provided in target systems in the Piper gCTS scenario.
7. **Can abapGit transport customizing?** Not as a general replacement for customizing transports; treat it as a repository-object tool.
8. **What is the main risk of abapGit in production?** Bypassing CTS controls and relying on community support.
9. **Why tag releases?** Tags are immutable references for deployment and rollback; gCTS 2023 supports commit tags.
10. **How do you keep secrets out of Git?** Use communication arrangements, secure stores and secret scanning; rotate any leaked secret.
11. **What does BYOG require of the repository?** Reachable from the public internet; no direct code changes in the remote; do not edit the generated JSON file.
12. **What is abaplint?** An open-source linter that runs on abapGit-serialised code outside the SAP system.

## 24. Mastery checklist

- [ ] I can explain abapGit, gCTS and software components and when each fits.
- [ ] I know the S/4HANA 2023 and 2025 gCTS changes.
- [ ] I can describe BYOG restrictions.
- [ ] I can configure abaplint for my codebase.
- [ ] I can argue a Git strategy for my landscape in a decision record.

## 25. Related topics

- [SAP-DEVOPS-TRANSPORT-001](01-transport-management.md)
- [SAP-DEVOPS-BRANCHING-001](03-branching-and-release-management.md)
- [SAP-DEVOPS-CICD-001](04-ci-cd-for-abap.md)
- [SAP-CLOUD-TOOLING-001](../04-ABAP-Cloud/05-abap-cloud-tooling.md)
- [SAP-CLOUD-BTP-ABAP-001](../04-ABAP-Cloud/04-btp-abap-environment.md)
- [SAP-SWE-REVIEW-001](../14-Software-Engineering/03-code-review-and-static-analysis.md)

## 26. Official documentation and references

- SRC-DEVOPS-001 - gCTS is still here (SAP author, 2024, updated 2025)
- SRC-DEVOPS-002 - gCTS in SAP S/4HANA 2025 (SAP author)
- SRC-DEVOPS-006 - Project Piper gCTS scenario
- SRC-DEVOPS-011 - Bring Your Own Git tutorial (SAP Developers)
- SRC-DEVOPS-012 - abapGit ADT plug-in tutorial (SAP Developers)
- SRC-DEVOPS-014 - SAP Note 2821718 (restricted, cited)
- SRC-SWE-004 - abapGit README
- SRC-DEVOPS-013 - independent 2026 article (market observations only)

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for gCTS 2023/2025 features and BYOG restrictions; medium for abapGit file formats |
| Verified against | SRC-DEVOPS-001, SRC-DEVOPS-002, SRC-DEVOPS-006, SRC-DEVOPS-011, SRC-DEVOPS-012, SRC-SWE-004 |
| Not verified | Exact `.abapgit.xml` element set for current abapGit versions; abaplint rule keys in example 9.2; gCTS limitations stated only by SRC-DEVOPS-013; content of SAP Note 2821718. No code was executed. |
