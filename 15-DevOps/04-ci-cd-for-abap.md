---
id: SAP-DEVOPS-CICD-001
title: CI/CD for ABAP - ATC and ABAP Unit in pipelines, project Piper status and SAP Continuous Integration and Delivery
domain: DEVOPS
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-DEVOPS-GIT-001
  - SAP-ABAP-UNIT-001
  - SAP-CC-ATC-001
related_topics:
  - SAP-DEVOPS-TRANSPORT-001
  - SAP-DEVOPS-GIT-001
  - SAP-DEVOPS-BRANCHING-001
  - SAP-DEVOPS-BTP-CAP-001
  - SAP-SWE-TEST-001
  - SAP-SWE-REVIEW-001
  - SAP-SEC-CVA-001
  - SAP-CC-ATC-001
  - SAP-ABAP-UNIT-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
minimum_release: "gCTS pipeline scenario: S/4HANA 2020+ (per Piper docs); ABAP environment pipeline: current; SAP Continuous Integration and Delivery: current cloud service"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 14
tags: [ci-cd, pipeline, atc, abap-unit, project-piper, jenkins, github-actions, abaplint, gcts, sap-continuous-integration-and-delivery, quality-gate, devops]
aliases: [Continuous integration for ABAP, project Piper, jenkins-library, SAP CI/CD service, ABAP environment pipeline]
sources: [SRC-DEVOPS-003, SRC-DEVOPS-004, SRC-DEVOPS-005, SRC-DEVOPS-006, SRC-DEVOPS-007, SRC-DEVOPS-008, SRC-DEVOPS-013, SRC-DEVOPS-017, SRC-SWE-003, SRC-CC-002, SRC-CC-008]
---

# CI/CD for ABAP - ATC and ABAP Unit in pipelines, project Piper status and SAP Continuous Integration and Delivery

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 14 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | Medium - CI/CD is standard for CAP and Fiori, still the exception for on-premise ABAP; architects are expected to design quality gates even where full CD is not possible. |
| Future relevance | High, with a tooling shift - the public project "Piper" library is archived on December 31, 2026, so open-source ABAP pipelines need a migration path. |
| Clean Core relevance | High - pipelines are where ATC Clean Core and security checks become non-negotiable gates. |
| Products and releases | S/4HANA on-premise and private cloud (ATC, ABAP Unit, gCTS), SAP Business AI Platform (formerly SAP BTP) ABAP environment, SAP Continuous Integration and Delivery |
| Deployment models | On-premise, private cloud, ABAP environment, Cloud Foundry |

## 1. Executive summary

Continuous integration for ABAP means: every change is checked automatically by **ATC** (static checks including Clean Core and, where licensed, security checks) and **ABAP Unit** (automated tests) before it moves on, and the results are visible and blocking. Continuous delivery adds automated, repeatable movement of the change to the next system.

The big 2026 fact for this topic:

> **Release note:** The public project "Piper" repository `SAP/jenkins-library` states that it **will be archived on December 31, 2026**. Until then it receives only critical maintenance; from January 1, 2027 it is read-only and no further updates, bug fixes or pull requests are accepted. SAP-internal teams are not affected; external users are asked to contact their SAP representative about alternatives (SRC-DEVOPS-003). The public Piper GitHub Action has already been moved to the `SAP-archive` organisation with a deprecation notice (SRC-DEVOPS-004).

Project Piper provided the best-known open-source steps for ABAP pipelines, for example `abapEnvironmentRunATCCheck`, `abapEnvironmentRunAUnitTest`, `gctsDeploy`, `gctsExecuteABAPQualityChecks` and `gctsRollback` (SRC-DEVOPS-005, SRC-DEVOPS-006). Existing pipelines keep working as long as their dependencies do, but they will not receive fixes. New designs should not depend on the public Piper library.

**SAP Continuous Integration and Delivery** (the SAP-managed service, name unchanged as of 2026-12-15) offers predefined pipelines for Cloud Foundry (SAP Fiori and CAP), SAP Fiori for the ABAP platform, SAP Integration Suite artifacts, Kyma runtime and **gCTS for ABAP development** (SRC-DEVOPS-007).

> **Unverified:** How SAP Continuous Integration and Delivery and other SAP offerings will cover the ABAP environment pipeline scenarios that Piper served after the archive was not verified. The help page read on 2026-12-15 lists no ABAP environment pipeline (SRC-DEVOPS-007). Check SAP's current guidance before committing to a design.

## 2. Learning objectives

1. Define CI and CD in an ABAP context and explain why "CD to production" is rare on-premise.
2. Design a quality gate with ATC (variant, priorities, exemptions) and ABAP Unit (coverage, risk levels, durations).
3. Describe the Piper ABAP environment pipeline stages and the gCTS scenario steps, and assess the impact of the archive.
4. Describe the SAP Continuous Integration and Delivery pipelines relevant to ABAP and CAP.
5. Build an offline lint stage with abaplint on abapGit-serialised code.
6. Design a migration plan away from the public Piper library.

## 3. Prerequisites

- [SAP-DEVOPS-GIT-001](02-git-abapgit-and-gcts.md) - Git, abapGit, gCTS.
- [SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md) - ABAP Unit and test doubles.
- [SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md) - ATC governance.

## 4. Conceptual explanation

### 4.1 What a pipeline can and cannot do in ABAP

In JavaScript or Java, CI builds an artifact from source, tests it and deploys the artifact. ABAP has no build artifact in that sense: the "build" is activation inside a system. Therefore an ABAP pipeline always needs a **system** to run checks in:

- **On-premise / private cloud:** the change is already active in DEV; the pipeline asks DEV (or a central ATC system) to run ATC and ABAP Unit for the changed objects, or it pulls a gCTS commit into a test system and checks there.
- **ABAP environment:** the pipeline can create or use a system, pull a software component, run ATC and ABAP Unit, and optionally assemble an add-on (Piper ABAP environment pipeline, SRC-DEVOPS-005).
- **Offline:** linters such as abaplint check serialised code without a system (SRC-SWE-003). They complement, not replace, ATC.

### 4.2 Quality gate building blocks

| Gate | Tool | Typical rule |
| --- | --- | --- |
| Static checks | ATC with your check variant (Clean Core, performance, security) | No priority 1 or 2 findings without approved exemption |
| Security checks | ATC with Code Vulnerability Analyzer (licence-dependent on-premise) | No open security findings above an agreed priority (see [SAP-SEC-CVA-001](../16-Security/03-code-vulnerability-analyzer.md)) |
| Unit tests | ABAP Unit | All tests green; risk level and duration limits respected |
| Coverage | ABAP Unit coverage | Threshold for new code, not for legacy (see [SAP-SWE-TEST-001](../14-Software-Engineering/02-test-strategy-and-test-pyramid.md)) |
| Lint | abaplint | Team rules on serialised code |
| Process | Transport/feature status | Approval before production (SAP Cloud ALM feature status) |

SAP's ATC governance recommendations for Clean Core describe check variants and central ATC; running ATC in the cloud for on-premise developments is also possible (SRC-CC-002, SRC-CC-008).

### 4.3 Project Piper in ABAP pipelines (status: archiving)

The Piper **ABAP environment pipeline** offers two scenarios - continuous testing and building ABAP add-ons - with stages Init, Initial Checks, Prepare System (`abapEnvironmentCreateSystem`), Clone Repositories (`abapEnvironmentPullGitRepo`), Test (`abapEnvironmentRunATCCheck`, `abapEnvironmentRunAUnitTest`), Build (add-on assembly steps), Integration Tests, Confirm, Publish and Post (SRC-DEVOPS-005).

The Piper **gCTS scenario** deploys a commit to a target system with `gctsDeploy`, runs ABAP Unit and ATC with `gctsExecuteABAPQualityChecks` (results as checkstyle XML for Jenkins), and on failure resets the system to the previous commit with `gctsRollback`. Prerequisites in the docs: at least two S/4HANA 2020+ systems, repository role Development in DEV and Provided in the downstream system, ATC enabled (SRC-DEVOPS-006).

> **Expert judgment:** For teams running Piper-based ABAP pipelines today: freeze the library version you use, document which steps you depend on, and treat the pipeline as legacy. Plan the replacement during 2027 with your SAP contact and with tools you can maintain yourself. Do not start new pipelines on the public library.

### 4.4 SAP Continuous Integration and Delivery

The SAP-managed service runs in the Cloud Foundry environment, connects to your Git repository, stores credentials, and runs predefined pipelines that you configure in a UI; it lists a pipeline for **gCTS for ABAP development** (SRC-DEVOPS-007). For CAP, the CAP documentation points to this service as a ready-to-use pipeline for Node.js, Java and MTA projects (SRC-DEVOPS-017).

### 4.5 Market reality (labelled)

> **Expert judgment:** An independent 2026 practitioner article describes four patterns - gCTS with Piper and Jenkins (shrinking), abapGit with GitHub Actions and abaplint (niche), hybrid SAP Cloud ALM with SAP Cloud Transport Management (growing) and classic CTS with ChaRM (status quo) (SRC-DEVOPS-013). This matches the author's experience that most on-premise teams have a strong ATC gate at transport release but no full pipeline. Survey numbers in that article were not verified.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    subgraph Trigger
      REL[Transport release / gCTS commit / PR]
    end
    REL --> CI[CI orchestrator: Jenkins, GitHub Actions, SAP CI/CD service]
    CI --> LINT[abaplint on serialised code]
    CI --> ATC[ATC run in DEV or central ATC system]
    CI --> AUNIT[ABAP Unit run]
    ATC --> GATE{Gate}
    AUNIT --> GATE
    LINT --> GATE
    GATE -- pass --> NEXT[Pull/import to QAS or mark feature tested]
    GATE -- fail --> FB[Feedback to developer, block]
```

Communication with the ABAP system goes through ADT-based HTTP services or SAP-provided APIs (for example the endpoints Piper steps call, or gCTS REST services). Those calls need a technical user with narrowly scoped authorizations and, in the ABAP environment, a communication arrangement.

> **Unverified:** The exact ADT service paths and communication scenarios used by each Piper step were not verified in this session; read the step documentation for the version you pinned.

## 6. Business use cases

- **Audit evidence:** every transport to production has a stored ATC and ABAP Unit result.
- **Shorter test cycles:** regression failures are found minutes after release instead of in the QAS test week.
- **Partner add-on delivery:** add-ons for the ABAP environment are built and checked reproducibly (Piper add-on scenario, SRC-DEVOPS-005).
- **Cloud extension releases:** CAP side-by-side apps for IBP or purchasing approvals are built, tested and deployed by pipeline with SAP Cloud Transport Management import into production (see [SAP-DEVOPS-BTP-CAP-001](05-devops-for-btp-and-cap.md)).

## 7. Technical use cases

- ATC on transport release in DEV as the minimum gate.
- Nightly full ATC and ABAP Unit run over all custom packages with trend reporting.
- Pull-request checks on a gCTS or abapGit repository with abaplint.
- gCTS deploy plus checks plus rollback in a test system.
- Building and deploying MTA archives for CAP and Fiori.

## 8. Step-by-step implementation

### 8.1 Minimum viable CI for on-premise ABAP (no Git)

1. Define the ATC check variant (Clean Core plus your custom checks) and activate ATC on transport release.
2. Define an exemption process with approvers.
3. Require ABAP Unit test classes for new classes in agreed packages; run ABAP Unit with ATC.
4. Schedule a nightly ATC run (central or local) over all custom packages; publish results to the team.
5. Track two numbers per release: open priority 1/2 findings and failing unit tests.

### 8.2 Adding Git-based CI

1. Serialise code with abapGit export (or use gCTS commits).
2. Add an abaplint stage on pull requests (example 9.2).
3. For gCTS: add a stage that pulls the commit into a test system and runs ATC and ABAP Unit (Piper steps today; plan their replacement).

### 8.3 Planning the exit from the public Piper library

1. Inventory: list every pipeline, Piper step and library version in use.
2. Freeze: pin the library version and container images; mirror what you need internally if licences allow.
3. Ask SAP: contact your SAP representative as the README advises (SRC-DEVOPS-003), and check SAP Continuous Integration and Delivery coverage for your scenarios (SRC-DEVOPS-007).
4. Replace step by step: gate logic first (ATC and ABAP Unit result evaluation), then deployment steps.
5. Document the decision in an ADR (see [SAP-SWE-DOCS-001](../14-Software-Engineering/05-technical-documentation-and-adrs.md)).

## 9. Code examples

### 9.1 Jenkinsfile for the gCTS scenario (legacy reference)

| Attribute | Value |
| --- | --- |
| SAP product | S/4HANA 2020+ with gCTS; Jenkins with project Piper library |
| Target release | S/4HANA 2020+ (per SRC-DEVOPS-006) |
| ABAP language version | Not applicable |
| Deployment model | On-premise, Private Cloud |
| Required objects | gCTS repository (role Development in DEV, Provided in test system); Jenkins credentials |
| Required released APIs | gCTS services used by Piper steps |
| Clean Core | Not applicable |
| Known limitations | Depends on `SAP/jenkins-library`, archived on 2026-12-31 (SRC-DEVOPS-003); parameter names follow the Piper gCTS scenario page and must be checked for the pinned version |
| Verification | Documentation-verified but unexecuted |

```groovy
@Library(['piper-lib-os']) _   // public Piper library - archived 2026-12-31, pin a version

node() {
  stage('prepare') {
    checkout scm
    setupCommonPipelineEnvironment script: this
  }
  stage('deploy to test system') {
    gctsDeploy(
      script: this,
      host: 'https://qas.example.com:44300',
      client: '100',
      abapCredentialsId: 'qas-gcts-technical-user',
      repository: 'assortment-core',
      remoteRepositoryURL: 'https://git.example.com/retail/assortment-core.git',
      role: 'SOURCE',
      vSID: 'GIT'
    )
  }
  stage('quality checks') {
    try {
      gctsExecuteABAPQualityChecks(
        script: this,
        host: 'https://qas.example.com:44300',
        client: '100',
        abapCredentialsId: 'qas-gcts-technical-user',
        repository: 'assortment-core',
        scope: 'localChangedObjects'
      )
    } catch (err) {
      gctsRollback(
        script: this,
        host: 'https://qas.example.com:44300',
        client: '100',
        abapCredentialsId: 'qas-gcts-technical-user',
        repository: 'assortment-core'
      )
      throw err
    }
  }
}
```

### 9.2 GitHub Actions workflow with abaplint (no SAP system needed)

| Attribute | Value |
| --- | --- |
| SAP product | Any ABAP code serialised by abapGit or gCTS |
| Target release | Not applicable (offline) |
| ABAP language version | Checked against `syntax.version` in `abaplint.json` |
| Deployment model | Any |
| Required objects | Repository with `abaplint.json` (see SAP-DEVOPS-GIT-001 example 9.2) |
| Required released APIs | None |
| Clean Core | Supports Level A goals with appropriate rules |
| Known limitations | abaplint is community software; pin the version because semantic versioning is not followed (SRC-SWE-003); action versions are examples |
| Verification | Illustrative or pseudocode |

```yaml
name: abap-lint
on:
  pull_request:
    branches: [ main ]
jobs:
  abaplint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
      - name: Run abaplint (pinned)
        run: npx --yes @abaplint/cli@<pinned-version> abaplint.json
```

### 9.3 Quality gate evaluation of ATC and ABAP Unit results (Python sketch)

| Attribute | Value |
| --- | --- |
| SAP product | Any CI orchestrator that receives ATC results as checkstyle XML and ABAP Unit results as JUnit-style XML |
| Target release | Not applicable |
| ABAP language version | Not applicable |
| Deployment model | Any |
| Required objects | Result files produced by your ATC/ABAP Unit integration (Piper wrote `ATCResults.xml` and `AUnitResults.xml`, SRC-DEVOPS-006) |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Checkstyle severity mapping to ATC priorities depends on the producer; adapt the mapping |
| Verification | Illustrative or pseudocode |

```python
"""Fail the build if blocking ATC findings or failed ABAP Unit tests exist."""
import sys
import xml.etree.ElementTree as ET

BLOCKING = {"error"}            # map ATC priority 1/2 to checkstyle 'error' in your producer

def atc_blockers(path: str) -> int:
    root = ET.parse(path).getroot()
    return sum(1 for e in root.iter("error") if e.get("severity") in BLOCKING)

def aunit_failures(path: str) -> int:
    root = ET.parse(path).getroot()
    failed = 0
    for case in root.iter("testcase"):
        if case.find("failure") is not None or case.find("error") is not None:
            failed += 1
    return failed

if __name__ == "__main__":
    atc = atc_blockers("ATCResults.xml")
    unit = aunit_failures("AUnitResults.xml")
    print(f"ATC blocking findings: {atc}; ABAP Unit failures: {unit}")
    sys.exit(1 if atc or unit else 0)
```

## 10. Explanation of the code

Example 9.1 mirrors the gCTS scenario on the Piper documentation: deploy the commit to the test system, run quality checks on locally changed objects, and roll back on failure. Keep it only as a reference for existing setups; it depends on the archived library. Example 9.2 is fully outside SAP: it lints serialised files on every pull request. It cannot see runtime information such as released API status or database content, so ATC remains mandatory. Example 9.3 shows that the gate logic itself is simple and portable - a reason to own it in your pipeline code rather than in a third-party library that may disappear.

## 11. Diagrams

### 11.1 Target picture after the Piper archive (expert judgment)

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
    DEV[ABAP DEV system] -- ATC on release --> GATE1[Gate 1: ATC + ABAP Unit in system]
    DEV -- gCTS commit or abapGit export --> GIT[Git repository]
    GIT -- PR --> LINT[Gate 2: abaplint + review]
    GIT --> SVC[SAP CI/CD service gCTS pipeline or own orchestrator]
    SVC --> QAS[Test system pull + checks]
    QAS --> ALM[SAP Cloud ALM feature status]
    ALM --> PRD[Production import by operator]
```

## 12. Best practices

1. **Start with the gate, not the pipeline.** ATC on transport release with a strict variant gives most of the value.
2. **Make failures cheap to fix:** run checks on changed objects quickly; run full scans nightly.
3. **Separate blocking from informational findings** and publish both.
4. **Own your gate logic** (example 9.3) so tool changes do not change your rules.
5. **Pin every external dependency** - library versions, container images, abaplint versions.
6. **Use technical users with least privilege** for pipeline calls; store credentials in the orchestrator's secret store.
7. **Keep production imports with operators** (SAP Cloud ALM feature status, SAP Cloud Transport Management) even when everything before is automated.

## 13. Common mistakes

- Treating abaplint as a replacement for ATC.
- Measuring coverage on legacy code and blocking every release.
- Letting pipeline technical users have developer or SAP_ALL-like authorizations.
- Building new pipelines on the public Piper library in 2026.
- Running ABAP Unit tests that depend on real database data and fail randomly.

## 14. Anti-patterns

| Anti-pattern | Better |
| --- | --- |
| Green pipeline with "ignore all ATC" | Curated variant and exemption workflow |
| Pipeline that imports into production automatically for on-premise ABAP | Automated up to QAS; production via approved feature and operator |
| Copy-pasted Jenkinsfiles per team | Shared, versioned pipeline template owned by a platform team |
| Long-running UI tests as the only tests | Test pyramid: many unit tests, fewer integration tests, few UI tests |

## 15. Performance considerations

ATC runs on large packages can take long; restrict to changed objects in the fast gate and use central ATC or nightly runs for full scans. ABAP Unit durations (short, medium, long) should be respected so the fast gate stays fast (see [SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md)). Pulling large repositories into test systems is slow; split repositories.

## 16. Security considerations

- Pipeline credentials are high-value targets: rotate them, scope them, and keep them in secret stores, never in Jenkinsfiles or workflow files.
- Security checks (Code Vulnerability Analyzer) belong in the gate where licensed or available (see [SAP-SEC-CVA-001](../16-Security/03-code-vulnerability-analyzer.md)).
- Third-party actions and libraries are supply-chain risks; pin by version or digest and review updates.
- Pipelines must not print secrets or personal data in logs.

## 17. Testing strategies

The pipeline is only as good as the tests it runs. Follow the test pyramid in [SAP-SWE-TEST-001](../14-Software-Engineering/02-test-strategy-and-test-pyramid.md): unit tests with test doubles for SQL and CDS, RAP handler tests, a small set of integration tests in QAS, and few end-to-end UI tests. Test the pipeline itself: a deliberately failing commit should block.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| ATC step returns no findings although code is bad | Check variant used by the technical user; object scope |
| ABAP Unit step fails only in pipeline | Tests depend on user, date or data; use test doubles |
| gCTS deploy fails | Repository role, credentials (client-specific in 2025), Java runtime |
| Pipeline broke after 2027-01-01 | Public Piper library or action no longer updated; use pinned or replacement steps |
| abaplint reports syntax errors on valid code | `syntax.version` lower than the system release |

## 19. Alternatives and trade-offs

| Option | Pros | Cons |
| --- | --- | --- |
| ATC on transport release only | No extra infrastructure, strong gate | No Git, no PR review |
| SAP Continuous Integration and Delivery | SAP-managed, UI-configured, gCTS pipeline | Scenario coverage limited to predefined pipelines (SRC-DEVOPS-007) |
| Jenkins with pinned Piper | Existing know-how | Library archived 2026-12-31; you own maintenance |
| GitHub Actions or GitLab CI with own steps | Flexible, common skills | You build and maintain SAP integration |
| Commercial ABAP DevOps tools | Integrated features | Cost and vendor lock-in; evaluate separately |

## 20. Real-world enterprise scenarios

**S/4HANA retail, no Git.** ATC on release with a Clean Core plus performance variant, ABAP Unit mandatory for new classes in the CDC extraction and IBP integration packages, nightly full ATC, monthly trend report to the architecture board.

**gCTS team after the archive.** The team keeps its Jenkins pipeline on a pinned library version for 2027, moves the gate evaluation into its own script, and evaluates SAP Continuous Integration and Delivery's gCTS pipeline as the long-term replacement.

**ABAP environment add-on.** A partner team that used the Piper ABAP environment pipeline documents its dependency and asks SAP for the supported successor path before its next major release.

## 21. Hands-on exercises

1. Configure ATC on transport release in a sandbox and trigger a blocking finding.
2. Run example 9.2 locally with `npx` on an abapGit export.
3. Write a migration ADR "Exit from public Piper library" with options and consequences.
4. Feed sample checkstyle and JUnit XML files to example 9.3 and verify exit codes.

## 22. Exercises with reference solutions

**Exercise 1.** Your on-premise team wants "CD to production". What do you propose?

*Solution:* Automate up to QAS (ATC and ABAP Unit gates, automated test imports), keep production imports scheduled and approved through feature status, and measure lead time. Full automatic production import conflicts with separation of duties and with CTS sequence risks.

**Exercise 2.** Which Piper steps covered testing in the ABAP environment pipeline, and what do you do about them in 2027?

*Solution:* `abapEnvironmentRunATCCheck` and `abapEnvironmentRunAUnitTest` (SRC-DEVOPS-005). Pin and document them, then replace them with an SAP-supported path or your own integration after consulting SAP, because the library is archived on 2026-12-31 (SRC-DEVOPS-003).

**Exercise 3.** Why is abaplint not enough?

*Solution:* It checks serialised syntax and style offline; it does not know released API status, runtime metadata, table contents or SAP-delivered ATC checks such as Clean Core and security checks.

## 23. Interview questions and answers

1. **What is the status of project Piper?** The public `SAP/jenkins-library` is archived on December 31, 2026, with critical fixes only until then and read-only afterwards (SRC-DEVOPS-003).
2. **What does SAP Continuous Integration and Delivery offer for ABAP?** A predefined pipeline for gCTS-based ABAP development and a pipeline for SAP Fiori for the ABAP platform, among others (SRC-DEVOPS-007).
3. **What is the minimum CI for ABAP?** ATC on transport release with a strict variant plus ABAP Unit for new code.
4. **Why does an ABAP pipeline need a system?** ABAP activation and most checks happen inside an ABAP system; there is no external build artifact.
5. **What did `gctsRollback` do?** Reset the repository in the target system to the previous commit when checks failed (SRC-DEVOPS-006).
6. **How do you handle coverage on legacy code?** Gate on new and changed code; track legacy coverage as a trend.
7. **What belongs in the gate besides ATC and ABAP Unit?** Security checks where available, lint, and process status such as feature approval.
8. **How do you secure pipeline credentials?** Least privilege, secret stores, rotation, no logging.
9. **What is the risk of third-party actions?** Supply-chain compromise and abandonment; pin and review.
10. **How do CAP pipelines differ?** They build MTA archives from source and deploy them with `cf deploy` or via SAP Cloud Transport Management (see SAP-DEVOPS-BTP-CAP-001).
11. **Where should production imports stay?** With operators, triggered by an approved feature or change status.
12. **What is the first thing to do if you depend on Piper?** Inventory and pin the steps and versions you use.

## 24. Mastery checklist

- [ ] I can design an ABAP quality gate with ATC and ABAP Unit.
- [ ] I know the Piper archive date and its consequences.
- [ ] I know what SAP Continuous Integration and Delivery offers.
- [ ] I can run abaplint in CI.
- [ ] I have a written plan for my team's pipeline after 2026.

## 25. Related topics

- [SAP-DEVOPS-TRANSPORT-001](01-transport-management.md)
- [SAP-DEVOPS-GIT-001](02-git-abapgit-and-gcts.md)
- [SAP-DEVOPS-BRANCHING-001](03-branching-and-release-management.md)
- [SAP-DEVOPS-BTP-CAP-001](05-devops-for-btp-and-cap.md)
- [SAP-SWE-TEST-001](../14-Software-Engineering/02-test-strategy-and-test-pyramid.md)
- [SAP-SWE-REVIEW-001](../14-Software-Engineering/03-code-review-and-static-analysis.md)
- [SAP-SEC-CVA-001](../16-Security/03-code-vulnerability-analyzer.md)
- [SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md)

## 26. Official documentation and references

- SRC-DEVOPS-003 - SAP/jenkins-library README (archive notice)
- SRC-DEVOPS-004 - SAP-archive/project-piper-action (deprecation notice)
- SRC-DEVOPS-005 - Piper ABAP environment pipeline
- SRC-DEVOPS-006 - Piper gCTS scenario
- SRC-DEVOPS-007 - What Is SAP Continuous Integration and Delivery?
- SRC-DEVOPS-017 - CAP CI/CD guide
- SRC-CC-002, SRC-CC-008 - ATC governance and ATC in the cloud for on-premise code
- SRC-SWE-003 - abaplint README

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for the Piper archive notice and the SAP CI/CD service pipeline list; medium for step parameters |
| Verified against | SRC-DEVOPS-003, SRC-DEVOPS-004, SRC-DEVOPS-005, SRC-DEVOPS-006, SRC-DEVOPS-007 |
| Not verified | SAP's supported successor for the Piper ABAP environment pipeline; exact parameters of Piper steps in the pinned version; ADT service paths and communication scenarios used by pipeline steps; result file schemas assumed in example 9.3; survey figures in SRC-DEVOPS-013. No code was executed. |
