---
id: SAP-INTV-IBP-RETAIL-AND-ANALYTICS-001
title: IBP Retail and analytics
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-RETAIL-ARTICLE-001
- SAP-IBP-MODEL-001
- SAP-IBP-INTEGRATION-001
- SAP-DATA-DATASPHERE-001
- SAP-DATA-REPLICATION-001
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
- interview
- question-bank
sources:
- SRC-RETAIL-016
- SRC-RETAIL-012
- SRC-RETAIL-001
- SRC-RETAIL-002
- SRC-DATA-004
- SRC-DATA-006
---

# IBP Retail and analytics

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q07.1.1 · Generic and variant articles

**Question:** What is a generic article in a variant model?

**Model answer:** A parent describing a family; operational variants distinguish attributes such as size or color.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q07.1.2 · Generic and variant articles

**Question:** Why retain variant and site separately?

**Model answer:** An individual variant can have distinct stock and replenishment at each site.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q07.2.1 · Planning grains and units

**Question:** What does a planning grain describe?

**Model answer:** The level at which a fact is identified, such as product/location/time bucket in a given model.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q07.2.2 · Planning grains and units

**Question:** Can counts in cases and pieces be added directly?

**Model answer:** No. Use verified conversions and semantics to a common unit before summing.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q07.3.1 · IBP integration routes

**Question:** What should determine an IBP integration route?

**Model answer:** Planning scenario, source/deployment, supported tools, data semantics and operational SLA.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q07.3.2 · IBP integration routes

**Question:** Is a flow for order-based planning automatically valid for time series?

**Model answer:** No. Check target planning model and supported integration procedure for that use case.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q07.4.1 · Extraction and analytics

**Question:** How does reporting differ from transactional processing?

**Model answer:** Reporting reads and aggregates; transactions enforce business invariants and persist state.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q07.4.2 · Extraction and analytics

**Question:** What is data lineage for?

**Model answer:** To trace report facts through definitions, transformations and source ownership.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q07.5.1 · Planning reconciliation

**Question:** What is a reject queue for a data feed?

**Model answer:** To make records that fail validation traceable and repairable rather than disappearing silently.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q07.5.2 · Planning reconciliation

**Question:** What should a reconciliation show beyond count?

**Model answer:** Keys, measures by unit and scope, missing/extra records and cutoff/processing time.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q07.1.3 · Generic and variant articles

**Question:** How would you test a parent-child mapping feed?

**Model answer:** Seed multiple variants, duplicate input and a missing parent, then reconcile keys and quarantine broken relationships.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q07.2.3 · Planning grains and units

**Question:** How would you test calendar and unit conversions?

**Model answer:** Seed period boundaries and invalid unit mappings, then reconcile output per base unit and bucket.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q07.3.3 · IBP integration routes

**Question:** How do you validate a required field in a feed?

**Model answer:** Trace it from authoritative source through mapping and subscriber to planning result, including rejects.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q07.4.3 · Extraction and analytics

**Question:** When would embedded reporting be preferable?

**Model answer:** When the consumption is within ERP and near-real-time process context is important, if load, authorization and feature gates pass.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q07.5.3 · Planning reconciliation

**Question:** How check data quality for season rollout?

**Model answer:** Seed valid/invalid dates, duplicates and unknown styles, then compare effective-dated key mappings and reject reasons.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q07.1.4 · Generic and variant articles

**Question:** Demand doubled after adding an attribute dimension. What is a likely cause?

**Model answer:** A one-to-many relationship or incorrect grain; reconcile facts before aggregation and model attributes at correct level.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q07.2.4 · Planning grains and units

**Question:** Existing key figure disagrees across levels. Where do you look?

**Model answer:** Check aggregation/disaggregation rules, missing master keys, unit/date conversion and original fact grain.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q07.3.4 · IBP integration routes

**Question:** A delta misses changed sourcing terms but stock arrives. What next?

**Model answer:** Confirm the source object and delta contract for sourcing, subscriber scope, mapping and reconciliation evidence.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q07.4.4 · Extraction and analytics

**Question:** A replicated KPI lags its ERP counterpart. What evidence matters?

**Model answer:** Compare source watermark, transport lag, application lag and KPI definitions rather than assuming data corruption.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q07.5.4 · Planning reconciliation

**Question:** A correction arrives after planning cutoff. What should happen?

**Model answer:** Apply the documented late-arrival process, audit revised data and publish which planning run reflects it.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q07.1.5 · Generic and variant articles

**Question:** How do you assign master data ownership?

**Model answer:** Assign ownership by attribute and business grain, not merely by system. For example, product stewardship governs generic-to-variant relationships and unit conversions; the site process owner validates location assignments and overrides. Document which team corrects a rejected variant, who approves a temporary exception and how consumers are notified. Test ownership with a synthetic conflict involving parent and variant attributes, and check that correction reaches the planning consumer.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q07.2.5 · Planning grains and units

**Question:** How design effective-dated mappings?

**Model answer:** Define the time basis and whether interval endpoints are inclusive; enforce one active mapping per business key unless you deliberately model a split. Separate stable external identifiers from labels that change. Decide how backdated corrections affect already-planned periods. Test boundary dates, overlapping rows, missing conversions and late-arriving changes, then reconcile totals by variant, site and unit on both sides of the rollover.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q07.3.5 · IBP integration routes

**Question:** How design rollback for a replacement feed?

**Model answer:** Run the candidate feed into an isolated staging target, or compare without publishing if the production destination cannot support parallel writes. Reconcile representative keys, quantities, rejects and cutover checkpoints. Specify who can resume the old route, where it resumes and how writes from the new route will be corrected or replayed. An old job that can still start is not proof that enabling it again is safe.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q07.4.5 · Extraction and analytics

**Question:** How choose live versus replicated analytics?

**Model answer:** Choose per decision, not per dashboard. Live access may fit operational freshness and minimize copies, but test source load, identity and query latency. Replication can support isolated workloads and cross-source history, but creates freshness, delete and governance obligations. Compare a peak workload and a source outage, and check supported connectivity for the target. Set an explicit latency or load threshold that would reverse the recommendation.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q07.5.5 · Planning reconciliation

**Question:** How backfill six months without burying daily updates?

**Model answer:** Define a fixed historical cutoff and keep daily processing independent. Process the backfill in bounded partitions with throttling and checkpoints; keep each run auditable and repeatable. For the overlap near the cutoff, use business keys and a documented precedence rule rather than whichever update arrives last. Reconcile counts, quantities and rejected keys by period, and stop the backfill if daily lag crosses the operational limit.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q07.1.6 · Generic and variant articles

**Question:** When can aggregation at generic level be appropriate?

**Model answer:** Use generic-level totals for decisions that do not require variant detail, such as sizing a family-level demand envelope. Keep variant-level constraints visible where they affect allocation, stock or eligibility. Document assortment rules, allocation weights and rounding residuals; verify that allocatable totals balance after disaggregation. Reject generic-only planning if it would conceal a material variant shortage or if the inputs cannot support a defensible allocation.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q07.2.6 · Planning grains and units

**Question:** Which model choices require sign-off?

**Model answer:** Have business and technical owners approve the planning grain, calendar and time zone, unit conversions and aggregation rules before building mappings. Decide whether blanks represent no data, zero or a blocked result; assign ownership of the backfill or exception. Validate the relevant capabilities in the actual tenant and release. Use a boundary-period and mixed-unit fixture to show how those decisions change figures before sign-off.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q07.3.6 · IBP integration routes

**Question:** How assess deprecation of an existing integration product?

**Model answer:** Record the exact integration service, adapter, source and IBP tenant scenario before comparing dates or alternatives. Verify lifecycle and successor guidance for that combination against current SAP sources; distinguish announced direction from a confirmed support deadline. Prototype the replacement against full load, delta, rejects and recovery. Plan consolidation only after the two outputs reconcile; an alternative visible in a product overview may not cover the specific planning model.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q07.4.6 · Extraction and analytics

**Question:** How do you prevent conflicting KPI definitions?

**Model answer:** Assign a steward and version the semantic definition: grain, unit, time basis, filters, exclusions and treatment of late corrections. For example, two stock availability measures cannot share a name if one includes blocked stock. Publish reference inputs and expected results across consumers, and reconcile them as a release check. Use separately named variations when decisions differ, with owners, migration windows and retirement rules.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q07.5.6 · Planning reconciliation

**Question:** What is acceptable incomplete data?

**Model answer:** Set tolerance by the decision using the measure. A delayed descriptive attribute may tolerate a warning, but missing stock for a priority site may block allocation. Measure gaps by business impact as well as record count, and distinguish missing from zero. Agree with the planner on thresholds, expiry and fallback. Test a deliberately incomplete feed to prove the condition is detected and blocked or flagged before downstream use.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [Retail article master data model: generic and variant articles, characteristics, segmentation, seasons, assortments and released APIs](../12-IBP-Retail-Fashion/02-article-master-data-model.md) (SAP-RETAIL-ARTICLE-001)
- [SAP IBP planning model for developers: planning areas, levels, master data types, key figures, time profiles, order-based vs time-series planning](../12-IBP-Retail-Fashion/04-ibp-planning-model-for-developers.md) (SAP-IBP-MODEL-001)
- [S/4HANA and SAP IBP integration in depth: CI-DS, SAP Cloud Integration with the supply chain add-on, Real-Time Integration, OData, extension points and retail specifics](../12-IBP-Retail-Fashion/05-s4hana-ibp-integration.md) (SAP-IBP-INTEGRATION-001)
- [SAP Datasphere and SAP HANA Cloud: spaces, semantic modeling, replication and transformation flows, catalog, governance, quality and lineage](../11-Data-Analytics/02-sap-datasphere.md) (SAP-DATA-DATASPHERE-001)
- [Extraction and replication from SAP: ODP, CDS extraction and CDC, SLT, Datasphere replication flows, data products and APIs - decision matrix](../11-Data-Analytics/05-extraction-and-replication-decision-matrix.md) (SAP-DATA-REPLICATION-001)

## Sources

- [Creating a Generic Article (SAP Learning, Configuring Master Data in SAP S/4HANA Cloud Private Edition, Retail)](https://learning.sap.com/courses/configuring-master-data-in-sap-s-4hana-cloud-private-edition-retail/creating-a-generic-article-1-1) (SRC-RETAIL-016)
- [Using Configuration to Model a Business (SAP Learning, Discovering the Main Configuration for SAP IBP)](https://learning.sap.com/courses/discovering-the-main-configuration-for-sap-ibp/using-configuration-to-model-a-business_d15c4572-9b17-4a65-9e09-dab288b2882b) (SRC-RETAIL-012)
- [SAP IBP Help - Data Integration Scenarios (version 2611)](https://help.sap.com/docs/SAP_INTEGRATED_BUSINESS_PLANNING/da797ae2bf6246d58abd417f24915d55/0d507124752549d1aee1eb36388a3934.html) (SRC-RETAIL-001)
- [SAP IBP Help - Integration with SAP S/4HANA Cloud Private Edition or SAP S/4HANA or SAP ERP (SAP Cloud Integration, 2611)](https://help.sap.com/docs/SAP_INTEGRATED_BUSINESS_PLANNING/da797ae2bf6246d58abd417f24915d55/1eee047de9db490cab837ab90cd22285.html) (SRC-RETAIL-002)
- [Empowering SAP Datasphere users with SAP Business Data Cloud innovations (SAP webinar deck, 2026)](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/260219_empowering_sap_datasphere_users_with_sap_business_data_cloud_innovations.pdf) (SRC-DATA-004)
- [Working with Replication Flows (SAP Learning, Exploring SAP Datasphere)](https://learning.sap.com/courses/exploring-sap-datasphere-1/working-with-replication-flows_f38ca7cf-56b7-43a0-a8ae-62da2e0613b2) (SRC-DATA-006)
