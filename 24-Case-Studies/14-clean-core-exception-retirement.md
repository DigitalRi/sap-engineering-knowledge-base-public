---
id: SAP-CASE-CLEAN-CORE-EXCEPTION-RETIREMENT-001
title: "Retiring a Clean Core exception without widening its scope"
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites: ["SAP-CC-LEVELS-001","SAP-CC-ATC-001","SAP-CC-WRAPPER-001","SAP-CLOUD-RELEASED-APIS-001"]
deployment_models: ["S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: ["case-study","clean-core","atc","exceptions","classic-api"]
sources: ["SRC-CASE-020","SRC-CASE-021","SRC-EDITION-001","SRC-CLOUD-001"]
---

# Retiring a Clean Core exception without widening its scope

## Context

> **Illustrative case, not a customer account:** In a synthetic Private Edition landscape, a confirmed internal dependency supplies eligibility information used by a purchasing extension. A newly found released API looks promising but does not yet show parity for all document states.

## Invariant and alternatives

Protect the eligibility decision and keep the exception visible. An approved exception, wrapper or ATC waiver is not a release contract; a dependency marked not allowed by policy cannot be assumed eligible merely because it is technically reachable.

| Option | Cost and risk |
| --- | --- |
| Keep direct use | Little immediate work, persistent change risk and wider spread of the dependency. |
| Isolate, time-box and replace | Adds wrapper and comparator effort but contains the scope and provides measurable exit evidence. |
| Change the business rule or wait for a supported feature | Reduces problematic dependency; requires business acceptance rather than a silent behavior change. |

## Decision

> **Recommendation:** Where policy explicitly allows, register a bounded exception with owner, inventory, exact dependency classification, expiry, monitoring and next-release check. The wrapper implementation retains the classification of the dependency it calls. Use ATC findings and applicable SAP changelog guidance; keep the check active and review any narrowly approved exception record. Verify the replacement’s exact release, contract and visibility in the target.

Run both read-only decision paths in a synthetic environment, publishing only the old path's chosen outcome until comparison is accepted. Do not dual-write a business document to compare implementations.

## Acceptance and failure drill

- Compare eligible, ineligible and unevaluable fixtures across relevant document lifecycle states. Record expected decision and reason, not just response equality.
- Simulate a replacement that omits one status. The comparator flags the gap; test sign-off blocks retirement rather than changing purchasing behavior.
- When parity is approved, migrate all callers to the verified alternative. Confirm the obsolete dependency and waiver are gone from repository scans, target ATC evidence and the exception register; re-run boundary tests.
- Agree a sunset trigger in advance: by the next measured release review, either retire, obtain a fresh approval supported by new evidence, or disable/redesign the unsupported feature.

## When to change the decision

If classification disallows the dependency or the actual business need is already covered by configuration, do not extend the exception. Remove or redesign the feature under product ownership.

## Evidence required before implementation

Identify target ATC check/variant, exact object and classifications, target API state/contract, supported behaviors, permitted exception policy, and sign-off from process and extension owners. No object release or ATC finding was confirmed in a tenant.

## Practise or review these modules

- [Clean Core Levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001)
- [Wrapper pattern for non-released SAP APIs](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [Released APIs, release contracts and API discovery](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) (SAP-CLOUD-RELEASED-APIS-001)

## Sources

- [Extensibility in SAP Cloud ALM](https://help.sap.com/docs/cloud-alm/applicationhelp/extensibility) (SRC-CASE-020)
- [Setting Up For Clean Core Development](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/creating-tier-2-cloud-apis_a75bf2cd-815c-42bb-8d3b-2bba4931ecad) (SRC-CASE-021)
- [Finding Released APIs and Deprecated Objects](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/finding-released-apis-and-deprecated-objects) (SRC-EDITION-001)
- [ABAP Keyword Documentation - glossary entry 'release contract' (ABAP Cloud)](https://help.sap.com/docs/abap-cloud/abap-keyword/release-contract) (SRC-CLOUD-001)
