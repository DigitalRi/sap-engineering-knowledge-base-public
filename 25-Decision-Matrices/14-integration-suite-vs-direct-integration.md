---
id: SAP-DM-INTEGRATION-SUITE-VS-DIRECT-INTEGRATION-001
title: Integration Suite vs direct integration
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-INT-SUITE-001
- SAP-INT-PATTERNS-001
- SAP-INT-SECURITY-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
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
- decision-matrix
- suite-direct
sources:
- SRC-INT-001
- SRC-INT-002
- SRC-INT-003
- SRC-INT-006
---

# Integration Suite vs direct integration

## Scenario and assumptions

> **Assumption:** A planning landscape will grow from one data partner to eight with different mapping and audit needs. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Central governance, data residency, allowed endpoints and operational ownership. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Direct published API | lowest hop count and quick for one stable peer | duplicated adapters and monitoring as peers grow | 2 / 3 / 3 / 2 | 2.50 |
| Integration Suite | reusable routing, mapping and monitoring boundaries | entitlement, platform skills and another outage domain | 3 / 3 / 2 / 3 | 2.80 |
| Queue and minimal custom adapter | fine for a narrow asynchronous contract | team owns schema, support, alerts and replay | 2 / 2 / 2 / 2 | 2.00 |

## Decision and reversal condition

> **Recommendation:** Prefer Integration Suite when mappings and operations repeat across peers; direct is credible for one consumer with straightforward SLOs.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Benchmark end-to-end latency, simulate endpoint failure and agree redrive controls, service metering, certificates and cost owner.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [SAP Integration Suite capabilities and current naming: Cloud Integration, API Management, Event Mesh, advanced event mesh, Integration Advisor, Edge Integration Cell](../10-Integration/02-sap-integration-suite.md) (SAP-INT-SUITE-001)
- [Integration patterns, retries, idempotency, ordering, consistency, error handling and monitoring with realistic SAP architecture examples](../10-Integration/07-integration-patterns-error-handling-monitoring.md) (SAP-INT-PATTERNS-001)
- [Integration security and identity: OAuth 2.0, OpenID Connect, JWT, mutual TLS, principal propagation, technical vs business users](../10-Integration/06-integration-security-and-identity.md) (SAP-INT-SECURITY-001)

## Sources

- [Exploring SAP Integration Suite Capabilities (SAP Learning, Exploring SAP Business AI Platform Architecture)](https://learning.sap.com/courses/exploring-sap-business-ai-platform-architecture/exploring-sap-integration-suite-capabilities_a9b6721a-dcdf-4d52-baca-36579a919c76) (SRC-INT-001)
- [Understanding the Event Mesh Capability in SAP Integration Suite (SAP Learning, integration developer course)](https://learning.sap.com/courses/integration-developer/understanding-the-event-mesh-capability-in-sap-integration-suite_a436e2ab-c040-412f-b05a-9f2f7b9d5cf2) (SRC-INT-002)
- [Call an External API and Parse the Response / Business Partner outbound call (SAP Developers tutorial abap-environment-business-partner-outbound-call)](https://developers.sap.com/tutorials/abap-environment-business-partner-outbound-call.html) (SRC-INT-003)
- [Create an HTTP service (SAP Developers tutorial abap-environment-create-http-service)](https://developers.sap.com/tutorials/abap-environment-create-http-service.html) (SRC-INT-006)
