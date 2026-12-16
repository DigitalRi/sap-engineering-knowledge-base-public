---
id: SAP-DM-SYNCHRONOUS-VS-ASYNCHRONOUS-INTEGRATION-001
title: Synchronous vs asynchronous integration
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-INT-OVERVIEW-001
- SAP-INT-PATTERNS-001
- SAP-EA-NFR-001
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
- decision-matrix
- sync-async
sources:
- SRC-INT-001
- SRC-INT-002
- SRC-PHASE-001
- SRC-CC-002
---

# Synchronous vs asynchronous integration

## Scenario and assumptions

> **Assumption:** An operator needs to see whether shipment submission was accepted, but downstream processing has a minute-long tail. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Define acknowledgment vs final outcome, retry ownership and an SLO for each. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Synchronous completion | simpler mental model for fast bounded operations | coupling and timeout ambiguity | 2 / 1 / 3 / 2 | 1.90 |
| Asynchronous job plus status | absorbs peaks and decouples downstream outages | state, recovery screens and lag monitoring | 3 / 3 / 2 / 3 | 2.80 |
| Sync acceptance with async completion | returns correlation key and truthful status quickly | boundary must survive network loss after acceptance | 3 / 3 / 2 / 2 | 2.65 |

## Decision and reversal condition

> **Recommendation:** Acknowledge durable acceptance quickly and show pending until confirmation; never call an accepted message a completed shipment.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Take the receiver offline, submit twice with the same operation ID, restart and verify eventual completion or actionable failure.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [SAP integration technology landscape and decision guide: RFC, BAPI, IDoc, SOAP, REST, OData V2/V4, events, files and APIs with their Clean Core level](../10-Integration/01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001)
- [Integration patterns, retries, idempotency, ordering, consistency, error handling and monitoring with realistic SAP architecture examples](../10-Integration/07-integration-patterns-error-handling-monitoring.md) (SAP-INT-PATTERNS-001)
- [Non-functional requirements for SAP extensions: performance, scalability, availability, reliability, security, upgrade stability, operability and cost](../19-Enterprise-Architecture/04-non-functional-requirements.md) (SAP-EA-NFR-001)

## Sources

- [Exploring SAP Integration Suite Capabilities (SAP Learning, Exploring SAP Business AI Platform Architecture)](https://learning.sap.com/courses/exploring-sap-business-ai-platform-architecture/exploring-sap-integration-suite-capabilities_a9b6721a-dcdf-4d52-baca-36579a919c76) (SRC-INT-001)
- [Understanding the Event Mesh Capability in SAP Integration Suite (SAP Learning, integration developer course)](https://learning.sap.com/courses/integration-developer/understanding-the-event-mesh-capability-in-sap-integration-suite_a436e2ab-c040-412f-b05a-9f2f7b9d5cf2) (SRC-INT-002)
- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
