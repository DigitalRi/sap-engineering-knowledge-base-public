---
id: SAP-TMPL-CLEAN-CORE-ASSESSMENT-001
title: Clean Core assessment template
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
deployment_models: [NOT_APPLICABLE]
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, clean-core, dependency-inventory, atc]
sources: [SRC-CC-001, SRC-CC-002, SRC-EDITION-008]
---

# Clean Core assessment template

Assess each dependency, including those hidden by wrappers. Keep design-time
classification separate from actual target API state and ATC evidence.

## Copy and fill in

- **Scope:** [objects/process, owner, product/edition/release, language
  version, target Clean Core policy and relevant exception IDs].
- **Evidence baseline:** [inventory/transitive path, reference/version,
  API state/contract/visibility, ATC variant/system/date and findings;
  checks not yet run].
- **Per dependency:** [caller → callee/technique, operation, required contract,
  verified evidence, proposed A/B/C/D or unknown, upgrade risk, owner/action].
- **Recommendation:** [standard/configuration/released alternative, gap,
  target level and checks required to approve or reject].
- **Disposition:** [approval status, remediation owner, upgrade/review gate
  and review date]. Record a real exception separately if permitted.

## Worked example: read-only supplier flag

> **Illustrative:** Fictional dependencies and outcomes; no API state or ATC
> run is claimed.

- **Scope:** Supplier-flag lookup, S/4HANA Cloud Private Edition candidate;
  ABAP Cloud consumer, Level A target. Exact FPS to be captured.
- **Inventory:** Example custom consumer `ZCL_SupplierFlag` calls example
  custom facade `ZCL_SupplierFlagLegacy`; facade reads an internal SAP object
  whose identifier is deliberately not assumed. No writes.
- **Evidence:** API state and ATC not checked. Proposed Level A for consumer
  only if its facade is properly released for that use; underlying internal
  dependency remains non-A and its exact classification is unverified.
- **Recommendation:** Find a released CDS/API with equivalent field and
  access semantics. Confirm C1 visibility for on-stack use. Do not use a
  wrapper to report the whole dependency path as Level A.
- **Disposition:** Build blocked pending API search, target ATC and role
  checks. Clean Core reviewer handles any waiver separately; application
  owner signs the retirement plan if a temporary alternative is permitted.

See [Clean Core levels](../03-Clean-Core/01-clean-core-levels.md),
[ATC governance](../03-Clean-Core/02-atc-clean-core-governance.md)
and [wrapper pattern](../03-Clean-Core/04-wrapper-pattern.md).
