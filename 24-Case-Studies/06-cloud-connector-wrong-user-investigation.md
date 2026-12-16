---
id: SAP-CASE-CLOUD-CONNECTOR-WRONG-USER-INVESTIGATION-001
title: Cloud Connector wrong user investigation
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites:
- SAP-BTP-CONNECTIVITY-001
- SAP-INT-SECURITY-001
- SAP-SEC-AUTH-001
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
- case-study
- cross-edition
sources:
- SRC-EDITION-005
- SRC-EDITION-006
- SRC-BTP-016
- SRC-INT-003
- SRC-SEC-010
---

# Cloud Connector wrong user investigation

## Context

> **Illustrative case, not a customer account:** A BTP application reaches a private S/4 service, yet two different employee accounts receive the same permission result. No coordinates, hostnames or business data represent a live project.

## Invariant and alternatives

**Non-negotiable:** A working tunnel validates reachability only. Audit and backend roles must reflect the intended principal or an explicitly approved service identity.

**Options:** Continue with a purpose-limited technical role for a service integration; configure supported user propagation for per-user authorization; redesign if the environment cannot carry that trust.

## Decision

> **Recommendation:** Trace identity across incoming issuer, destination configuration, Cloud Connector/trust, target user mapping and backend roles. Collect only authorized redacted traces.

## Acceptance and failure drill

Synthetic employee A may read plant 0100; B may not. Prove failed, unmapped and expired identity does not fall back to a more privileged technical user.

Define success in terms of persisted business state and audit evidence, not merely an HTTP status or green index check.

## When to change the decision

If service identity is genuinely appropriate, change the declared auth design, narrow operation scope and audit separately; no silent fallbacks.

## Evidence required before implementation

Certificate rollover, tenant, location and endpoint mappings, audit identity, negative roles, token audience and approved eligibility. Record actual edition, release/FPS/SPS, language version if relevant and who owns verification. The design judgment and acceptance fixtures are not execution claims.

> **Unverified:** No SAP target-system, real operational workload or deployed configuration was tested.

## Practise or review these modules

- [BTP connectivity: destinations, Cloud Connector and principal propagation](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [Integration security and identity: OAuth 2.0, OpenID Connect, JWT, mutual TLS, principal propagation, technical vs business users](../10-Integration/06-integration-security-and-identity.md) (SAP-INT-SECURITY-001)
- [ABAP authorization concept - authorization objects, roles, AUTHORITY-CHECK, and the ABAP Cloud IAM model](../16-Security/01-authorization-concept.md) (SAP-SEC-AUTH-001)

## Sources

- [Extending Existing SAP Solutions Using SAP BTP](https://help.sap.com/docs/btp/btp-developers-guide/extending-existing-sap-solutions-using-sap-btp) (SRC-EDITION-005)
- [Principal Propagation](https://help.sap.com/docs/CP_CONNECTIVITY/cca91383641e40ffbe03bdc78f00f681/e2cbb48def4342048362039cc157b12e.html) (SRC-EDITION-006)
- [What is SAP BTP Connectivity? (SAP BTP Connectivity documentation)](https://github.com/SAP-docs/btp-connectivity/blob/main/docs/1-connectivity-documentation/what-is-sap-btp-connectivity-e54cc8f.md) (SRC-BTP-016)
- [Call an External API and Parse the Response / Business Partner outbound call (SAP Developers tutorial abap-environment-business-partner-outbound-call)](https://developers.sap.com/tutorials/abap-environment-business-partner-outbound-call.html) (SRC-INT-003)
- [ABAP Keyword Documentation - Insufficient Authorization Checks](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap) (SRC-SEC-010)
