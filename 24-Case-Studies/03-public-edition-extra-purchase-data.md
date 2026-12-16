---
id: SAP-CASE-PUBLIC-EDITION-EXTRA-PURCHASE-DATA-001
title: Public Edition extra purchase data
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites:
- SAP-CLOUD-RELEASED-APIS-001
- SAP-ARCH-EXTENSIONS-001
- SAP-RAP-ODATA-001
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
- SRC-EDITION-001
- SRC-EDITION-002
- SRC-EDITION-004
- SRC-CLOUD-001
- SRC-RAP-006
---

# Public Edition extra purchase data

## Context

> **Illustrative case, not a customer account:** A Public Edition buyer wants a new supplier-note field for viewing and a conditional mandatory rule when orders cross a threshold. No coordinates, hostnames or business data represent a live project.

## Invariant and alternatives

**Non-negotiable:** The exact app context, edit channel and exposed communication contract must support the field. Threshold/value permissions must withstand service access.

**Options:** Use standard fields/configuration if they fit; supported key-user field/adaptation for a small addition; developer extensibility when the required validation point is released; side view for secondary notes only.

## Decision

> **Recommendation:** Fit-to-standard each read/write entry point. Inspect appropriate visibility before adding the field; if the legal rule is unsupported, redesign or escalate, not retrofit a classic modification.

## Acceptance and failure drill

Create normal/high-threshold orders as buyer and read-only roles; use UI and the allowed integration path. Restricted user must not override the rule or expose private notes.

Define success in terms of persisted business state and audit evidence, not merely an HTTP status or green index check.

## When to change the decision

A key-user field is not exposed in an essential integration path, or the mandatory rule cannot be enforced centrally; change the requirement or review an allowed developer extension.

## Evidence required before implementation

Verify tenant landscape, business context, transport path, usage visibility, field exposure, roles and negative endpoint tests. Record actual edition, release/FPS/SPS, language version if relevant and who owns verification. The design judgment and acceptance fixtures are not execution claims.

> **Unverified:** No SAP target-system, real operational workload or deployed configuration was tested.

## Practise or review these modules

- [Released APIs, release contracts and API discovery](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) (SAP-CLOUD-RELEASED-APIS-001)
- [S/4HANA extension architecture: key-user, on-stack developer, side-by-side and classic extensibility, mapped to Clean Core Levels A-D](../01-SAP-Architecture/03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)
- [Services, OData V4 and SAP Fiori elements for RAP](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)

## Sources

- [Finding Released APIs and Deprecated Objects](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/finding-released-apis-and-deprecated-objects) (SRC-EDITION-001)
- [Released APIs in SAP S/4HANA Cloud Public Edition](https://help.sap.com/docs/ABAP_Cloud/bbcee501b99848bdadecd4e290db3ae4/c479660d07374c15a1a5fe83fdbb1337.html?version=s4hana_cloud) (SRC-EDITION-002)
- [Developer Extensibility in SAP S/4HANA Cloud Public Edition](https://help.sap.com/docs/SAP_S4HANA_CLOUD/6aa39f1ac05441e5a23f484f31e477e7/657285a09f7148d894c27bb8e17827cf.html) (SRC-EDITION-004)
- [ABAP Keyword Documentation - glossary entry 'release contract' (ABAP Cloud)](https://help.sap.com/docs/abap-cloud/abap-keyword/release-contract) (SRC-CLOUD-001)
- [Service Binding (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/service-binding) (SRC-RAP-006)
