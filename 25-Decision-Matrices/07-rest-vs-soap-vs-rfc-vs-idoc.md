---
id: SAP-DM-REST-VS-SOAP-VS-RFC-VS-IDOC-001
title: REST vs SOAP vs RFC vs IDoc
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-INT-OVERVIEW-001
- SAP-INT-IDOC-RFC-001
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
- interface-protocol
sources:
- SRC-INT-001
- SRC-INT-002
- SRC-PHASE-001
- SRC-CC-002
- SRC-INT-003
- SRC-INT-006
---

# REST vs SOAP vs RFC vs IDoc

## Scenario and assumptions

> **Assumption:** A warehouse needs current inventory queries and an existing partner needs asynchronous deliveries. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Use an interface supported for the deployment, partner contract, authentication and payload semantics. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| REST or OData | friendly for query and modern clients | protect against latency and ambiguous retries | 3 / 2 / 3 / 3 | 2.70 |
| SOAP | fits a required enterprise message contract | generated schema and fault handling add coupling | 2 / 2 / 2 / 2 | 2.00 |
| RFC | reasonable for an approved ABAP-specific contract | network and release restrictions, narrow consumers | 1 / 2 / 1 / 1 | 1.30 |
| IDoc | supports an established asynchronous distribution flow | mapping, statuses and reprocessing are operational work | 2 / 3 / 2 / 2 | 2.30 |

## Decision and reversal condition

> **Recommendation:** Use a published API for inventory reads and retain the supported IDoc for deliveries if the partner contract requires it. One protocol need not solve two problems.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Test fallback, duplicate delivery, schema evolution and message repair; do not infer interface release from an object merely existing.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [SAP integration technology landscape and decision guide: RFC, BAPI, IDoc, SOAP, REST, OData V2/V4, events, files and APIs with their Clean Core level](../10-Integration/01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001)
- [IDoc, ALE, RFC (sRFC, tRFC, qRFC, bgRFC), BAPIs and bgPF in a clean core world](../10-Integration/05-idoc-rfc-in-a-clean-core-world.md) (SAP-INT-IDOC-RFC-001)
- [Integration security and identity: OAuth 2.0, OpenID Connect, JWT, mutual TLS, principal propagation, technical vs business users](../10-Integration/06-integration-security-and-identity.md) (SAP-INT-SECURITY-001)

## Sources

- [Exploring SAP Integration Suite Capabilities (SAP Learning, Exploring SAP Business AI Platform Architecture)](https://learning.sap.com/courses/exploring-sap-business-ai-platform-architecture/exploring-sap-integration-suite-capabilities_a9b6721a-dcdf-4d52-baca-36579a919c76) (SRC-INT-001)
- [Understanding the Event Mesh Capability in SAP Integration Suite (SAP Learning, integration developer course)](https://learning.sap.com/courses/integration-developer/understanding-the-event-mesh-capability-in-sap-integration-suite_a436e2ab-c040-412f-b05a-9f2f7b9d5cf2) (SRC-INT-002)
- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [Call an External API and Parse the Response / Business Partner outbound call (SAP Developers tutorial abap-environment-business-partner-outbound-call)](https://developers.sap.com/tutorials/abap-environment-business-partner-outbound-call.html) (SRC-INT-003)
- [Create an HTTP service (SAP Developers tutorial abap-environment-create-http-service)](https://developers.sap.com/tutorials/abap-environment-create-http-service.html) (SRC-INT-006)
