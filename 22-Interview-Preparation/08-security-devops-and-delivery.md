---
id: SAP-INTV-SECURITY-DEVOPS-AND-DELIVERY-001
title: Security DevOps and delivery
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-SEC-AUTH-001
- SAP-SEC-SECRETS-001
- SAP-SEC-BTP-001
- SAP-DEVOPS-TRANSPORT-001
- SAP-DEVOPS-CICD-001
- SAP-SWE-REVIEW-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- BTP_KYMA
- ECC
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- interview
- question-bank
sources:
- SRC-SEC-010
- SRC-SEC-011
- SRC-SEC-018
- SRC-SEC-019
- SRC-SEC-020
- SRC-DEVOPS-008
- SRC-DEVOPS-007
- SRC-DEVOPS-003
- SRC-DEVOPS-004
- SRC-ABAP-006
- SRC-ABAP-007
---

# Security DevOps and delivery

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q08.1.1 · Authorization boundaries

**Question:** How does least privilege apply to development roles?

**Model answer:** Grant only environment, action and record permissions necessary for the task.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q08.1.2 · Authorization boundaries

**Question:** Why test a denied role as well as an allowed role?

**Model answer:** Success evidence alone cannot prove restrictions are effective.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q08.2.1 · Sensitive logs and secrets

**Question:** What should not appear in an application log?

**Model answer:** Keys, tokens and unnecessary sensitive payloads; prefer safe categories and correlation.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q08.2.2 · Sensitive logs and secrets

**Question:** How share debugging evidence safely?

**Model answer:** Use synthetic values or approved redaction and keep original protected evidence in authorized systems.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q08.3.1 · Release and transport

**Question:** What distinguishes Git history from ABAP transport evidence?

**Model answer:** Git tracks repository changes; transport/import evidence establishes what reached a system.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q08.3.2 · Release and transport

**Question:** What is the point of a pinned artifact or revision?

**Model answer:** It ties test evidence and rollback to what actually deploys.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q08.4.1 · Build gates and quality

**Question:** Why run a fast check before slow integration suites?

**Model answer:** Fast feedback blocks obvious errors before costly environment tests.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q08.4.2 · Build gates and quality

**Question:** When is an informational check useful?

**Model answer:** For debt trends and nonblocking observations; it is not a substitute for a hard gate on critical controls.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q08.5.1 · Secure design review

**Question:** Why validate input even in enterprise integrations?

**Model answer:** Callers and upstream data can be malformed, stale or unexpectedly scoped; numeric and identity assumptions must be checked.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q08.5.2 · Secure design review

**Question:** What's the difference between input validity and action permission?

**Model answer:** A structurally valid request may still be forbidden for a user or tenant.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q08.1.3 · Authorization boundaries

**Question:** How test read and write separately?

**Model answer:** Use dedicated role fixtures and independently assert both data visibility and allowed mutation outcomes.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q08.2.3 · Sensitive logs and secrets

**Question:** How fix code that logs full remote errors?

**Model answer:** Reduce to sanitized categories, status and correlation; capture necessary details only under restricted audit controls.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q08.3.3 · Release and transport

**Question:** What belongs in an import checklist?

**Model answer:** Dependencies, object activation checks, role/config readiness, approved window, data handling and verification.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q08.4.3 · Build gates and quality

**Question:** How define a minimum PR gate?

**Model answer:** Reproducible validator, static scan, applicable unit checks and approval on exact revision; require target tests for high-risk changes.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q08.5.3 · Secure design review

**Question:** How review an upload feature defensively?

**Model answer:** Verify identity/ownership, permitted data types and limits, access lifetime, retention and audit; use synthetic fixtures.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q08.1.4 · Authorization boundaries

**Question:** A staff user can modify an object via service but not UI. What happened?

**Model answer:** UI gating was not server-side enforcement; fix authorization at the endpoint/behavior and test both paths.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q08.2.4 · Sensitive logs and secrets

**Question:** A secret scanner flags a documented API identifier. What should you do?

**Model answer:** Verify exact match against authoritative docs and scope any exception narrowly without disabling the rule.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q08.3.4 · Release and transport

**Question:** One dependent transport imports late. How do you manage it?

**Model answer:** Stop advancement, assess dependency and rollback or re-import in approved order, then verify complete runtime behavior.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q08.4.4 · Build gates and quality

**Question:** Local checks pass but CI fails. What do you do?

**Model answer:** Compare exact revisions, dependencies, environment variables and reproduction logs; distinguish pre-existing baseline from branch regressions.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q08.5.4 · Secure design review

**Question:** A batch operation spans many tenants. What review questions matter?

**Model answer:** Authorization per scope, safe defaults, explicit partitioning, bounded volume and observable tenant-specific failures.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q08.1.5 · Authorization boundaries

**Question:** How review cross-system service accounts?

**Model answer:** Map each service identity to a workload, environment and accountable owner. Inspect what the deployed target actually grants, not only the manifest, and confirm requests outside the permitted operation or tenant are denied. Review credential storage, revocation and audit attribution. Split shared accounts unless there is a justified and time-limited exception. Use end-user propagation only when the business requires individual authorization and the full chain supports it.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q08.2.5 · Sensitive logs and secrets

**Question:** A credential is genuinely exposed. What is priority?

**Model answer:** Treat the credential as compromised. Notify the incident owner, contain exposure and revoke or rotate it promptly while managing service interruption. Confirm where it was copied, which operations it could authorize and whether usage records show abnormal activity. Preserve restricted evidence without placing the credential in tickets or logs. Clean up the publication path and verify old authentication fails; deleting a commit does not revoke a credential.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q08.3.5 · Release and transport

**Question:** How make a release reversible?

**Model answer:** Separate changes you can reverse by restoring a previous artifact from data or schema changes that require a migration, restore or reconciliation. Where practical, introduce backwards-compatible schema changes before removing old fields. Rehearse a cutover failure in non-production, including transports or bindings and consumed messages. State which checkpoint makes rollback unsafe, how to recover after it, and who can approve going live or stopping.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q08.4.5 · Build gates and quality

**Question:** How avoid masking false positives with broad allowlists?

**Model answer:** Verify the finding against an authoritative identifier or other safe evidence; never suppress an item merely to make a check green. Use the narrowest scope the scanner allows, such as one known historical fingerprint, rather than an entire path or rule. Record the reason and review ownership. Check that the same rule still flags a synthetic positive control elsewhere, and review exceptions when the rule or tool changes.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q08.5.5 · Secure design review

**Question:** How govern temporary privileges?

**Model answer:** Use an approved, time-limited path for a named person and operation, preferably scoped to the affected environment and data. Assign a reviewer who is not the requester, define expiry and capture attributable activity. For urgent work, document the emergency rationale and require after-action review. Verify access is actually revoked, not just that a ticket closed. Repeated exceptions should trigger a redesign of steady-state permissions.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q08.1.6 · Authorization boundaries

**Question:** What security evidence belongs in release approval?

**Model answer:** Tie security evidence to the exact release, environment and roles that will be deployed. Show an allowed operation and a meaningful denied case, such as a user trying to access a different organizational scope. Include integration identities and changed data flows, unresolved exceptions, rollback implications and owners. Screenshots from an unchecked environment or tests using only an administrator do not establish that the production role boundary works.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q08.2.6 · Sensitive logs and secrets

**Question:** How set logging retention?

**Model answer:** Set separate policies for diagnostic logs, business audit records and backups. Identify who needs each record, the legal or operational basis and when data can be deleted. Prefer correlation identifiers over personal details and keep payload logging off by default. Test access controls and purge behavior, including export and backup handling; reconcile formal incident holds separately so they do not silently extend ordinary retention for all records.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q08.3.6 · Release and transport

**Question:** What helps avoid scope drift between branches?

**Model answer:** Pin the reviewed source revision, built artifact identifier and deployment target in the release record. Compare the reviewed diff with the actual transport or deployment contents, including dependent configuration and migrations. If environments drift, promote the intended artifact or document approved differences explicitly. Block sign-off when a staging alias now serves an unrelated build; even green tests only apply to the revision and setup they actually covered.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q08.4.6 · Build gates and quality

**Question:** What should be gated before client sign-off?

**Model answer:** Require evidence for the exact candidate build in a known environment: smoke the money or data path, verify representative roles and critical integrations, and check migration and rollback readiness. Agree what cannot be exercised, such as live institutions or production data, and document the approved substitute test and remaining exposure. Make client acceptance distinct from pipeline success; unresolved risk needs an accountable decision, not an implied sign-off.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q08.5.6 · Secure design review

**Question:** How should security risks be discussed with nontechnical stakeholders?

**Model answer:** Explain the decision in business terms: who or what is exposed, what evidence shows, what remains uncertain, and what happens if nothing changes. Compare options by cost, delay and residual impact. For example, distinguish a narrowly scoped launch with an expiring mitigation from full launch with a permanent control. Record the accountable risk owner, expiry and trigger to reconsider instead of presenting a technical remediation list without a decision.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [ABAP authorization concept - authorization objects, roles, AUTHORITY-CHECK, and the ABAP Cloud IAM model](../16-Security/01-authorization-concept.md) (SAP-SEC-AUTH-001)
- [Secrets handling, personal data and audit-friendly logging in ABAP and cloud extensions](../16-Security/05-secrets-privacy-and-audit-logging.md) (SAP-SEC-SECRETS-001)
- [Security basics on SAP Business AI Platform (BTP) for ABAP developers - identity, roles, communication and connectivity](../16-Security/04-btp-security-for-developers.md) (SAP-SEC-BTP-001)
- [Transport management - CTS, CTS+, SAP Cloud Transport Management and SAP Cloud ALM](../15-DevOps/01-transport-management.md) (SAP-DEVOPS-TRANSPORT-001)
- [CI/CD for ABAP - ATC and ABAP Unit in pipelines, project Piper status and SAP Continuous Integration and Delivery](../15-DevOps/04-ci-cd-for-abap.md) (SAP-DEVOPS-CICD-001)
- [Code review practice and static analysis for ABAP teams](../14-Software-Engineering/03-code-review-and-static-analysis.md) (SAP-SWE-REVIEW-001)

## Sources

- [ABAP Keyword Documentation - Insufficient Authorization Checks](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap) (SRC-SEC-010)
- [ABAP Keyword Documentation - Further Security Risks](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap) (SRC-SEC-011)
- [ABAP cheat sheet: Released ABAP Classes (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/22_Released_ABAP_Classes.md) (SRC-SEC-018)
- [Overview of security concepts and architecture (CAP documentation, capire)](https://cap.cloud.sap/docs/guides/security/overview) (SRC-SEC-019)
- [Authentication (CAP documentation, capire)](https://cap.cloud.sap/docs/guides/security/authentication) (SRC-SEC-020)
- [What Is SAP Cloud Transport Management? (SAP Help Portal)](https://help.sap.com/docs/cloud-transport-management/sap-cloud-transport-management/what-is-sap-cloud-transport-management) (SRC-DEVOPS-008)
- [What Is SAP Continuous Integration and Delivery? (SAP Help Portal)](https://help.sap.com/docs/continuous-integration-and-delivery/sap-continuous-integration-and-delivery/what-is-sap-continuous-integration-and-delivery) (SRC-DEVOPS-007)
- [Project Piper jenkins-library README (archive notice)](https://github.com/SAP/jenkins-library) (SRC-DEVOPS-003)
- [SAP-archive/project-piper-action README (deprecation notice)](https://github.com/SAP-archive/project-piper-action) (SRC-DEVOPS-004)
- [Clean ABAP style guide (SAP/styleguides)](https://github.com/SAP/styleguides/blob/main/clean-abap/CleanABAP.md) (SRC-ABAP-006)
- [ABAP cleaner (SAP/abap-cleaner) README](https://github.com/SAP/abap-cleaner) (SRC-ABAP-007)
