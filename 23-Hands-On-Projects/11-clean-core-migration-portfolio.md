---
id: SAP-PROJECT-CLEAN-CORE-MIGRATION-PORTFOLIO-001
title: Clean Core migration portfolio
domain: PROJECT
type: project
difficulty: expert
priority: P1
prerequisites:
- SAP-MIG-CUSTOM-CODE-001
- SAP-CC-ATC-001
- SAP-CC-BROWNFIELD-001
- SAP-EA-ADR-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- ECC
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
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
- SRC-MIG-002
- SRC-PHASE-001
- SRC-CC-002
- SRC-EA-001
- SRC-EA-008
estimated_hours: 18
---

# Clean Core migration portfolio

## Goal and scope

Propose a migration for a fictional portfolio of active and unused custom developments. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

Offline inventory and mock ATC results are sufficient for the design exercise; verify true ATC findings and release contracts on authorized systems. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

Inventory and dependency graph→usage/simplification/ATC gates→wave plan; exceptions ledger retains risk owner and expiry.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Seed 12 mock objects with usage, criticality, dependency and Clean Core evidence.
2. Classify retain/remove, replace, contain temporarily or redesign
3. require evidence for obsolete and unreleased paths.
4. Write ADRs for one blocked release contract and one transaction-bound case
5. include rollback and fallbacks.
6. Estimate one upgrade and one transport rehearsal with dependencies, roles, milestones and risk review.

## Acceptance criteria

- Every object has an owner, classification, dependency and next action.
- no retirement without usage/control review.
- expired exception triggers action.
- migration has a rollback decision point.

## Troubleshooting and portfolio evidence

Present a migration board and defend why one business-critical exception has a sunset rather than a blanket exemption. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

No custom SAP code needed for this architecture exercise. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [Custom Code Migration to SAP S/4HANA - Scoping, ATC Readiness Checks, Custom Code Migration App and Adaptation](../17-Migration/02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001)
- [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001)
- [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [Architecture decision records (ADRs) for SAP programmes, with an SAP-flavoured template and worked examples](../19-Enterprise-Architecture/03-architecture-decision-records.md) (SAP-EA-ADR-001)

## Sources

- [Custom Code Migration Guide for SAP S/4HANA 2025 (CustomCodeMigration_EndToEnd.pdf)](https://help.sap.com/doc/9dcbc5e47ba54a5cbb509afaa49dd5a1/2025.000/en-US/CustomCodeMigration_EndToEnd.pdf) (SRC-MIG-002)
- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [Investigating the SAP Enterprise Architecture Methodology (SAP Learning, SAP Enterprise Architecture Framework foundation)](https://learning.sap.com/courses/sap-enterprise-architecture-framework-foundation-introduction/investigating-the-sap-enterprise-architecture-methodology) (SRC-EA-001)
- [Architectural Decision Records (adr.github.io)](https://adr.github.io/) (SRC-EA-008)
