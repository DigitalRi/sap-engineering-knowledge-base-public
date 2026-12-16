---
id: SAP-TRBL-CDS-DATA-001
title: "CDS data, access and extraction troubleshooting"
domain: TRBL
type: guide
difficulty: intermediate
priority: P1
prerequisites: ["SAP-CDS-VIEW-ENTITIES-001","SAP-CDS-ASSOCIATIONS-001"]
related_topics: []
deployment_models: ["S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD","S4HANA_PUBLIC_CLOUD","BTP_ABAP_ENVIRONMENT"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
estimated_hours: 1
tags: ["cds","dcl","cardinality","odqmon","cdc"]
aliases: ["CDS row multiplication","CDS empty results","delta missing"]
sources: ["SRC-TRBL-005","SRC-TRBL-006","SRC-TRBL-007","SRC-CDS-003","SRC-HANA-002","SRC-CDS-017"]
---

# CDS data, access and extraction troubleshooting

Find the failing boundary first: activation, read, authorization or extraction. A correct interactive preview does not establish the consumer's observed cardinality, access or delta contract.

> **Unverified:** These are generic diagnosis playbooks, not incident records. Tool access, feature support, release boundaries and the proposed checks were not tested in an SAP system. Use the documentation for the target release.

## Activation fails after a syntax or entity change

- **Symptom:** ADT activation underlines a clause, expression, annotation, or dependency.
- **Likely causes:** Wrong dialect or release (ABAP CDS DDIC-based view versus CDS view entity), incompatible result types, or inactive dependency.
- **Diagnose:** Start with the first activation diagnostic, not the last cascade. Match the actual DDL kind and target backend release to versioned Keyword Documentation. In ADT inspect the declared operand and result types, and check that each upstream dependency activated in the target package.
- **Fix:** Use a statement or operand combination supported by the target. Make conversions intentional and adjust the public field contract only when consumers are reviewed; do not convert every value to text just to activate.
- **Validate:** Activate in dependency order on the target, then check representative values, null behavior and downstream field types. Keep migration to a different DDL kind a separate decision.

## Rows are duplicated or totals change when a field is added

- **Symptom:** A header list gains rows or a total inflates once a field from an associated entity is selected.
- **Likely causes:** The target is genuinely to-many, a join condition excludes a disambiguating key, or aggregation is performed at the wrong grain.
- **Diagnose:** Write the intended result key and expected multiplicity. Compare a no-path projection to a projection that traverses the association. Count target matches per key for a zero-match, one-match and two-match fixture. Use scoped ADT SQL analysis where supported to inspect the resulting access.
- **Fix:** Correct the modeled join to match unique keys, or expose the to-many association and aggregate deliberately at the requested grain. Do not declare a false to-one cardinality or use `DISTINCT` as a blanket repair.
- **Validate:** Assert per-key row counts and sums at the intended grain, including the no-target case. See source SRC-CDS-003 for documented optimizer implications of cardinality.

## The same CDS read shows different rows across users or layers

- **Symptom:** No results, or more results than expected, appear for one user or in an OData projection.
- **Likely causes:** Active DCL filters the query entity, the business role or restriction differs, or a higher-layer entity was assumed to inherit a lower entity's access control.
- **Diagnose:** Identify the exact selected CDS entity and user/client at the backend. Check the DCL on that entity, including any explicit inheritance, and compare the service's projection with ADT cases for authorized test identities. Run an authorization trace only where appropriate and permitted. Separate a DCL filter from normal application predicates.
- **Fix:** Apply the correct access control to the consuming entity or correct the user's least-privilege restriction after review. Do not disable access control for diagnosis; tests against designed permitted and denied identities can distinguish the cases.
- **Validate:** Use identical filters with synthetic allowed and denied records at each consumed layer. Confirm intended reads and retention of negative cases; RAP write authorization is a separate check.

## Full extraction works, but later changes are missing

- **Symptom:** The initial load works, but updates or deletes never arrive downstream or are delayed.
- **Likely causes:** Wrong extraction capability or consumer route, inactive or stalled subscription, invalid CDC key/join mapping, or a consumer applying records with the wrong key or delete semantics.
- **Diagnose:** Confirm provider, consumer, edition and supported delta mechanism first. For an ODP path where available, inspect subscriber and requests in `ODQMON`; also inspect the consumer's checkpoint. Test one insert, update and delete in approved non-production, and reconcile source change, extraction delivery and downstream state independently.
- **Fix:** Repair the broken boundary; adjust only supported key mappings or consumption modes. If request retention or initialization is lost, plan a reconciled full-load/resume procedure with data owners; resetting subscriptions is not a first step.
- **Validate:** Compare subscriber progress and final downstream state for every test record across two cycles. For CDC, exact edition, join support and deployment-specific monitor remain target checks.

See [CDS performance](../07-HANA-Performance/04-cds-performance.md), [CDS access control](../05-CDS/04-access-control.md), and [CDS extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md).

## Sources

- SRC-TRBL-005: [Access Control for ABAP Data Models](https://help.sap.com/docs/abap-cloud/abap-data-models/cds-authorization-concept)
- SRC-TRBL-006: [Monitoring Delta Queues](https://help.sap.com/docs/ABAP_PLATFORM_NEW/f1afe2b5ff9d4b5d82d2c58051ffefc5/7b5bce89037f4897a69b02ecda028517.html?locale=en-US)
- SRC-TRBL-007: [Loading and Replicating Data from ABAP CDS Views](https://help.sap.com/docs/SAP_LANDSCAPE_TRANSFORMATION_REPLICATION_SERVER_FOR_SAP_S4HANA/6c1517d53535498181a2c12d31d1b54a/369eff37c3144f5b894d84d8dc7ff645.html)
- SRC-CDS-003: [ABAP Keyword Documentation - CDS View Entity, cardinality](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENCDS_CARDINALITY_V2.html)
- SRC-HANA-002: [Analyzing SQL statements (ABAP Development Tools user guide)](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/analyzing-sql-statements)
- SRC-CDS-017: [Loading and replicating data from ABAP CDS views in SAP S/4HANA (SAP Data Intelligence ABAP integration guide)](https://help.sap.com/docs/data-intelligence-cloud/sap-data-intelligence-abap-integration-guide/loading-and-replicating-data-from-abap-cds-views-in-sap-s-4hana)
