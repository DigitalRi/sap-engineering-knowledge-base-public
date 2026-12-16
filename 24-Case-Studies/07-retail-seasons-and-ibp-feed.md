---
id: SAP-CASE-RETAIL-SEASONS-AND-IBP-FEED-001
title: Retail seasons and IBP feed
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites:
- SAP-RETAIL-ARTICLE-001
- SAP-CDS-CDC-001
- SAP-IBP-INTEGRATION-001
deployment_models:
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
- SRC-EDITION-007
- SRC-RETAIL-016
- SRC-CDS-008
- SRC-RETAIL-001
---

# Retail seasons and IBP feed

## Context

> **Illustrative case, not a customer account:** Planning wants current and next retail seasons, effective-dated labels and variant-level sourcing, including removals when a season or variant is withdrawn. No coordinates, hostnames or business data represent a live project.

## Invariant and alternatives

**Non-negotiable:** Planning grain, change/delete semantics, key mapping and age of accepted data must be explicit. A language join can multiply rows.

**Options:** Full snapshot for a small season dimension; generic delta for a reliable change contract with deletion handling; CDC for qualified larger extraction with supported mapping and subscriber.

## Decision

> **Recommendation:** Prototype small dimension as a bounded snapshot and variants separately. Confirm the chosen IBP route by planning model and tenant rather than assuming one connector for all feeds.

## Acceptance and failure drill

Seed two colors, three sizes, two locations, two languages and a withdrawal. Validate one expected row per grain, negative unauthorized request, and reconciled deletion/reload after simulated outage.

Define success in terms of persisted business state and audit evidence, not merely an HTTP status or green index check.

## When to change the decision

Reroute to snapshots/reconciliation if text-only or deleted changes cannot be captured reliably or the consumer does not support the needed semantic.

## Evidence required before implementation

Available annotations and mapping, master data validity, unit conversion ownership, tenant entitlement and target-side reconciliation. Record actual edition, release/FPS/SPS, language version if relevant and who owns verification. The design judgment and acceptance fixtures are not execution claims.

> **Unverified:** No SAP target-system, real operational workload or deployed configuration was tested.

## Practise or review these modules

- [Retail article master data model: generic and variant articles, characteristics, segmentation, seasons, assortments and released APIs](../12-IBP-Retail-Fashion/02-article-master-data-model.md) (SAP-RETAIL-ARTICLE-001)
- [CDS-based extraction, ODP and change data capture (CDC)](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001)
- [S/4HANA and SAP IBP integration in depth: CI-DS, SAP Cloud Integration with the supply chain add-on, Real-Time Integration, OData, extension points and retail specifics](../12-IBP-Retail-Fashion/05-s4hana-ibp-integration.md) (SAP-IBP-INTEGRATION-001)

## Sources

- [Data Integration Scenarios for SAP Integrated Business Planning](https://help.sap.com/docs/SAP_INTEGRATED_BUSINESS_PLANNING/feae3cea3cc549aaa9d9de7d363a83e6/40fc8154fcd0e530e10000000a44538d.html) (SRC-EDITION-007)
- [Creating a Generic Article (SAP Learning, Configuring Master Data in SAP S/4HANA Cloud Private Edition, Retail)](https://learning.sap.com/courses/configuring-master-data-in-sap-s-4hana-cloud-private-edition-retail/creating-a-generic-article-1-1) (SRC-RETAIL-016)
- [Analytics Annotations (ABAP Platform, CDS annotation reference)](https://help.sap.com/docs/ABAP_PLATFORM_NEW/cc0c305d2fab47bd808adcad3ca7ee9d/c2dd92fb83784c4a87e16e66abeeacbd.html) (SRC-CDS-008)
- [SAP IBP Help - Data Integration Scenarios (version 2611)](https://help.sap.com/docs/SAP_INTEGRATED_BUSINESS_PLANNING/da797ae2bf6246d58abd417f24915d55/0d507124752549d1aee1eb36388a3934.html) (SRC-RETAIL-001)
