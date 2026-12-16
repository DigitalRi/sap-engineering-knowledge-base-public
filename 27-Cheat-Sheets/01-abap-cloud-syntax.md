---
id: SAP-CHEAT-ABAP-CLOUD-SYNTAX-001
title: ABAP Cloud syntax quick reference
domain: CHEAT
type: reference
difficulty: intermediate
priority: P0
prerequisites: [SAP-CLOUD-MODEL-001, SAP-ABAP-SYNTAX-001]
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: documentation_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
tags: [cheat-sheet, abap-cloud, abap-sql, expressions]
sources: [SRC-CLOUD-003, SRC-ABAP-001, SRC-ABAP-002, SRC-ABAP-005, SRC-ABAP-011, SRC-CHEAT-001]
---

# ABAP Cloud syntax

> **Technical restriction:** The object's ABAP language version governs syntax and allowed dependencies. **ABAP for Cloud Development** and **ABAP for Key Users** are distinct. Check both backend release and language version; editor completion is not an activation result. The tokens below are notation, not tested programs.

| Goal | Reach for | Check |
| --- | --- | --- |
| Declare or infer a local value | `DATA`, `DATA(…)`, `FINAL(…)` | Use an explicit type where inference obscures intent; confirm newer forms on target. |
| Construct or convert | `VALUE`, `NEW`, `CONV`, `CORRESPONDING` | `#` needs an inferable target type. Check component names, truncation and mapping. |
| Choose or accumulate | `COND`, `SWITCH`, `REDUCE` | Prefer readable loops when the expression hides branching or error handling. |
| Read an internal table | Table expressions, `line_exists( … )`, or `READ TABLE` | Decide what a missing row means. A bare table expression can raise an exception. |
| Query a CDS entity or custom table | ABAP SQL with `@host_variable`, explicit columns and restrictive predicates | Check data-source eligibility, types, authorization and result size. ABAP SQL is not CDS DDL or SQLScript. |
| Handle failures | `TRY`, `CATCH`, class-based exceptions | Catch at the boundary that can recover; keep technical details separate from user messages. |

**Before transport:** Check the language version in ADT, verify each external dependency's API state, activate in the target development system, then run ABAP Unit and applicable ATC checks. If a classic technique fails the language check, find a supported substitute rather than switching language versions to silence the error.

**References:** [SAP Cloud-Optimized ABAP Language](https://help.sap.com/docs/abap-cloud/abap-cloud-background-concepts-and-overview/cloud-optimized-abap-language) · [SAP Keywords](https://help.sap.com/docs/abap-cloud/abap-keyword) · [ABAP SQL module](../02-Modern-ABAP/02-abap-sql.md) · [Pre-copy checks](../30-Code-Examples/01-target-verification.md)
