---
id: SAP-PROJECT-ARCHITECTURE-CAPSTONE-FOR-A-SPLIT-EXTENSION-001
title: Architecture capstone for a split extension
domain: PROJECT
type: project
difficulty: expert
priority: P1
prerequisites:
- SAP-BTP-EXTENSION-DECISION-001
- SAP-EA-NFR-001
- SAP-INT-SECURITY-001
- SAP-DEVOPS-BTP-CAP-001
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
verification_status: illustrative
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- hands-on
- expert
sources:
- SRC-PHASE-001
- SRC-CC-002
- SRC-INT-003
- SRC-INT-006
- SRC-DEVOPS-007
- SRC-DEVOPS-008
estimated_hours: 20
---

# Architecture capstone for a split extension

## Goal and scope

Design cross-system supplier triage without moving an ERP save-time control outside the transaction. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

Architecture with mocked fixtures can be assessed offline; runtime proof needs authorized non-production SAP, identity and BTP services. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

ERP invariant stays on-stack at a verified extension point; publish post-commit notifications to an extension with separate data. Record role boundaries and traffic arrows.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Write a context/data diagram and two ADRs for split placement versus centralized alternative.
2. Set exercise SLOs for submit acknowledgment and data lag, and compare three-year run/support assumptions without claiming list prices.
3. Tabletop identity expiry, queue backlog, API throttling and private-network outage
4. write a per-failure runbook.
5. Draft a two-stage rollout with observability, rollback, audit evidence and explicit owner for delayed states.

## Acceptance criteria

- Every flow has actor, trust boundary, system of record, support owner and SLO.
- no remote call is required to enforce the ERP invariant.
- failure scenarios show bounded recovery.

## Troubleshooting and portfolio evidence

Present a design review with trade-offs and describe what would reverse the decision. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

No new executable implementation; verify candidate contracts in the exact target releases. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [Decision guide: on-stack vs side-by-side extensions on SAP BTP](../08-BTP/07-on-stack-vs-side-by-side-decision-guide.md) (SAP-BTP-EXTENSION-DECISION-001)
- [Non-functional requirements for SAP extensions: performance, scalability, availability, reliability, security, upgrade stability, operability and cost](../19-Enterprise-Architecture/04-non-functional-requirements.md) (SAP-EA-NFR-001)
- [Integration security and identity: OAuth 2.0, OpenID Connect, JWT, mutual TLS, principal propagation, technical vs business users](../10-Integration/06-integration-security-and-identity.md) (SAP-INT-SECURITY-001)
- [DevOps for SAP Business AI Platform (BTP) and CAP - MTA, mbt build, cf deploy and transports](../15-DevOps/05-devops-for-btp-and-cap.md) (SAP-DEVOPS-BTP-CAP-001)

## Sources

- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [Call an External API and Parse the Response / Business Partner outbound call (SAP Developers tutorial abap-environment-business-partner-outbound-call)](https://developers.sap.com/tutorials/abap-environment-business-partner-outbound-call.html) (SRC-INT-003)
- [Create an HTTP service (SAP Developers tutorial abap-environment-create-http-service)](https://developers.sap.com/tutorials/abap-environment-create-http-service.html) (SRC-INT-006)
- [What Is SAP Continuous Integration and Delivery? (SAP Help Portal)](https://help.sap.com/docs/continuous-integration-and-delivery/sap-continuous-integration-and-delivery/what-is-sap-continuous-integration-and-delivery) (SRC-DEVOPS-007)
- [What Is SAP Cloud Transport Management? (SAP Help Portal)](https://help.sap.com/docs/cloud-transport-management/sap-cloud-transport-management/what-is-sap-cloud-transport-management) (SRC-DEVOPS-008)
