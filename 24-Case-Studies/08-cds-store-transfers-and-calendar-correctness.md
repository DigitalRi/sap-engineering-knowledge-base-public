---
id: SAP-CASE-CDS-STORE-TRANSFERS-AND-CALENDAR-CORRECTNESS-001
title: CDS store transfers and calendar correctness
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites:
- SAP-CDS-ASSOCIATIONS-001
- SAP-CDS-DCL-001
- SAP-HANA-SQL-ANALYSIS-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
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
- SRC-EDITION-008
- SRC-CDS-001
- SRC-HANA-006
---

# CDS store transfers and calendar correctness

## Context

> **Illustrative case, not a customer account:** A distribution team wants daily outbound transfers by receiving store, controller and packaging category; one product may have plant-dependent attributes. No coordinates, hostnames or business data represent a live project.

## Invariant and alternatives

**Non-negotiable:** Determine the business date, grain, access roles and currency/unit aggregation before choosing the model.

**Options:** One local ABAP SQL/report query; a reusable CDS model and separate consumption; specialized AMDP only for a measured verified gap.

## Decision

> **Recommendation:** Start CDS if shared by planning and store ops. Join at the exact plant/item grain and isolate historical packaging; reconcile totals as an independent ABAP query or fixture.

## Acceptance and failure drill

Seed two plants sharing the same item number within distinct documents, missing classifications and a replacement PO. Prove no doubled totals and proper store-role filtering.

Define success in terms of persisted business state and audit evidence, not merely an HTTP status or green index check.

## When to change the decision

If the target has no released field/source with equivalent semantics, keep scope explicit or redesign, not use a guessed name or rely on table existence.

## Evidence required before implementation

Product/API state, date definition, field-level semantics, authorization in the exposed view, exact filter parity, trace overhead and representative volume. Record actual edition, release/FPS/SPS, language version if relevant and who owns verification. The design judgment and acceptance fixtures are not execution claims.

> **Unverified:** No SAP target-system, real operational workload or deployed configuration was tested.

## Practise or review these modules

- [CDS associations, compositions and path expressions](../05-CDS/02-associations-and-path-expressions.md) (SAP-CDS-ASSOCIATIONS-001)
- [CDS access control (DCL roles and PFCG aspects)](../05-CDS/04-access-control.md) (SAP-CDS-DCL-001)
- [SQL performance analysis for ABAP on SAP HANA](../07-HANA-Performance/02-sql-performance-analysis.md) (SAP-HANA-SQL-ANALYSIS-001)

## Sources

- [Finding Released APIs and Deprecated Objects](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/finding-released-apis-and-deprecated-objects) (SRC-EDITION-001)
- [ABAP Keyword Documentation: Release Contract](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/release-contract?locale=en-US&state=PRODUCTION&version=latest) (SRC-EDITION-008)
- [ABAP Keyword Documentation (latest) - ABAP CDS chapters](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/index.htm) (SRC-CDS-001)
- [Tools for performance analysis (ABAP Data Models guide, ABAP Cloud documentation)](https://help.sap.com/docs/abap-cloud/abap-data-models/tools-for-performance-analysis) (SRC-HANA-006)
