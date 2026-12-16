---
id: SAP-PROJECT-RETAIL-VARIANT-AND-IBP-FEED-001
title: Retail variant and IBP feed
domain: PROJECT
type: project
difficulty: expert
priority: P1
prerequisites:
- SAP-RETAIL-ARTICLE-001
- SAP-IBP-MODEL-001
- SAP-IBP-INTEGRATION-001
- SAP-CDS-CDC-001
deployment_models:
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
- expert
sources:
- SRC-RETAIL-016
- SRC-RETAIL-012
- SRC-RETAIL-001
- SRC-RETAIL-002
- SRC-CDS-008
estimated_hours: 18
---

# Retail variant and IBP feed

## Goal and scope

Map a generic article, variants, site and pack units to a planning feed with explainable conversion and recovery. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

Synthetic CSV and mapping offline; live proof needs licensed/non-production S/4 and IBP and a supported integration route. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

Generic product→variant→product/location/time and planning measures; document source and currency/unit conversion ownership.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Seed three sizes, two colors and three sites
2. introduce an unmapped unit, withdrawn variant and a changed sourcing attribute.
3. Agree planning grain, mandatory attributes, units and whether planning is order- or time-series-based first.
4. Use explicit crosswalks and quarantine unmapped or ambiguous records
5. compare output against an independent totals fixture.
6. Rehearse full initialization, incremental changes and stale-data recovery
7. request tenancy proof before any connector choice.

## Acceptance criteria

- No variants collapse into a generic total unless the aggregation is explicit.
- unmapped records are visible and excluded.
- withdrawals correct the target.
- totals reconcile by base UoM.

## Troubleshooting and portfolio evidence

Present a data mapping and exception queue with owner responsibilities and a cutover reconciler. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

No production-system code or connector configuration supplied. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [Retail article master data model: generic and variant articles, characteristics, segmentation, seasons, assortments and released APIs](../12-IBP-Retail-Fashion/02-article-master-data-model.md) (SAP-RETAIL-ARTICLE-001)
- [SAP IBP planning model for developers: planning areas, levels, master data types, key figures, time profiles, order-based vs time-series planning](../12-IBP-Retail-Fashion/04-ibp-planning-model-for-developers.md) (SAP-IBP-MODEL-001)
- [S/4HANA and SAP IBP integration in depth: CI-DS, SAP Cloud Integration with the supply chain add-on, Real-Time Integration, OData, extension points and retail specifics](../12-IBP-Retail-Fashion/05-s4hana-ibp-integration.md) (SAP-IBP-INTEGRATION-001)
- [CDS-based extraction, ODP and change data capture (CDC)](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001)

## Sources

- [Creating a Generic Article (SAP Learning, Configuring Master Data in SAP S/4HANA Cloud Private Edition, Retail)](https://learning.sap.com/courses/configuring-master-data-in-sap-s-4hana-cloud-private-edition-retail/creating-a-generic-article-1-1) (SRC-RETAIL-016)
- [Using Configuration to Model a Business (SAP Learning, Discovering the Main Configuration for SAP IBP)](https://learning.sap.com/courses/discovering-the-main-configuration-for-sap-ibp/using-configuration-to-model-a-business_d15c4572-9b17-4a65-9e09-dab288b2882b) (SRC-RETAIL-012)
- [SAP IBP Help - Data Integration Scenarios (version 2611)](https://help.sap.com/docs/SAP_INTEGRATED_BUSINESS_PLANNING/da797ae2bf6246d58abd417f24915d55/0d507124752549d1aee1eb36388a3934.html) (SRC-RETAIL-001)
- [SAP IBP Help - Integration with SAP S/4HANA Cloud Private Edition or SAP S/4HANA or SAP ERP (SAP Cloud Integration, 2611)](https://help.sap.com/docs/SAP_INTEGRATED_BUSINESS_PLANNING/da797ae2bf6246d58abd417f24915d55/1eee047de9db490cab837ab90cd22285.html) (SRC-RETAIL-002)
- [Analytics Annotations (ABAP Platform, CDS annotation reference)](https://help.sap.com/docs/ABAP_PLATFORM_NEW/cc0c305d2fab47bd808adcad3ca7ee9d/c2dd92fb83784c4a87e16e66abeeacbd.html) (SRC-CDS-008)
