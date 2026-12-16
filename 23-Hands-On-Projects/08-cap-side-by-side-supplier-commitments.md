---
id: SAP-PROJECT-CAP-SIDE-BY-SIDE-SUPPLIER-COMMITMENTS-001
title: CAP side by side supplier commitments
domain: PROJECT
type: project
difficulty: advanced
priority: P1
prerequisites:
- SAP-CAP-HANA-SERVICE-001
- SAP-CAP-REMOTE-S4-001
- SAP-BTP-CONNECTIVITY-001
- SAP-SEC-BTP-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- BTP_KYMA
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
- advanced
sources:
- SRC-CAP-009
- SRC-CAP-010
- SRC-CAP-008
- SRC-CAP-007
- SRC-BTP-016
- SRC-BTP-017
- SRC-SEC-019
- SRC-SEC-020
estimated_hours: 15
---

# CAP side by side supplier commitments

## Goal and scope

Track supplier commitments independently from the ERP order ledger, with resilient read enrichment. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

Local Node runtime and mocked ERP interface; a BTP subaccount, destination and allowed test ERP endpoint are needed to validate deployment. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

CAP persistence owns commitment status and note; ERP owns order and item; destination/API supplies read-only fields; buyer and approver roles separated.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Run the repository's illustrative CAP module against a mock and define a destination boundary.
2. Store only the ERP keys and extension-owned facts
3. project remote read fields without copying unnecessary data.
4. Simulate ERP read timeout and stale references
5. present a recoverable status without asserting ERP writes.
6. Add role tests and create a deployment/rollback checklist covering data migrations, retention and logging.

## Acceptance criteria

- One commitment referenced per documented business key.
- timeout never triggers ERP write.
- unauthorized role sees none.
- local and remote evidence are explicitly separated.

## Troubleshooting and portfolio evidence

Show mock-to-target architecture and justify why both transaction ownership and failure handling cross a boundary. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

See [illustrative CAP service](../30-Code-Examples/cap/supplier-commitments/srv/commitment-service.js) and [existing tests](../30-Code-Examples/cap/supplier-commitments/test/commitment-service.test.js). **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [Building a CAP service with SAP HANA Cloud: HDI, hybrid testing and deployment](../09-CAP-Fullstack/03-cap-service-with-hana-cloud.md) (SAP-CAP-HANA-SERVICE-001)
- [Consuming S/4HANA APIs and events from CAP: remote services, SAP Cloud SDK, mocking and hybrid testing](../09-CAP-Fullstack/04-cap-consuming-s4hana-apis.md) (SAP-CAP-REMOTE-S4-001)
- [BTP connectivity: destinations, Cloud Connector and principal propagation](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [Security basics on SAP Business AI Platform (BTP) for ABAP developers - identity, roles, communication and connectivity](../16-Security/04-btp-security-for-developers.md) (SAP-SEC-BTP-001)

## Sources

- [CAP documentation (capire): Using SAP HANA Cloud for Production](https://cap.cloud.sap/docs/guides/databases/hana) (SRC-CAP-009)
- [CAP documentation (capire): Deploy to Cloud Foundry](https://cap.cloud.sap/docs/guides/deploy/to-cf) (SRC-CAP-010)
- [CAP documentation source: Consuming Services (guides/services/consuming-services.md)](https://github.com/cap-js/docs/blob/main/guides/services/consuming-services.md) (SRC-CAP-008)
- [CAP documentation (capire): CAP-Level Service Integration (the 'Calesi' pattern)](https://cap.cloud.sap/docs/guides/integration/calesi) (SRC-CAP-007)
- [What is SAP BTP Connectivity? (SAP BTP Connectivity documentation)](https://github.com/SAP-docs/btp-connectivity/blob/main/docs/1-connectivity-documentation/what-is-sap-btp-connectivity-e54cc8f.md) (SRC-BTP-016)
- [Connectivity Entities (SAP BTP Connectivity documentation)](https://github.com/SAP-docs/btp-connectivity/blob/main/docs/1-connectivity-documentation/connectivity-entities-e723277.md) (SRC-BTP-017)
- [Overview of security concepts and architecture (CAP documentation, capire)](https://cap.cloud.sap/docs/guides/security/overview) (SRC-SEC-019)
- [Authentication (CAP documentation, capire)](https://cap.cloud.sap/docs/guides/security/authentication) (SRC-SEC-020)
