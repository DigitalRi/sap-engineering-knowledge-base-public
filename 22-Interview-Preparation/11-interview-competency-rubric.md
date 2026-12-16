---
id: SAP-INTV-INTERVIEW-COMPETENCY-RUBRIC-001
title: Interview competency rubric
domain: INTV
type: assessment
difficulty: mixed
priority: P1
prerequisites:
- SAP-SWE-REVIEW-001
- SAP-EA-ROLE-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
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
- competency
sources:
- SRC-ABAP-006
- SRC-ABAP-007
- SRC-EA-001
---

# Interview competency rubric

## Evidence rubric

Use the same synthetic scenario at consecutive levels. Seniority is assessed by the evidence and reasoning, not a memorized object name.

| Level | Competency | Evidence |
| --- | --- | --- |
| 0 | No exposure | Cannot explain the concept yet; identify a foundational module to study. |
| 1 | Conceptual | Explains the concept and one constraint against a real edition or illustrative flow. |
| 2 | Guided implementation | Completes the relevant lab with help, documents steps and preserves test evidence. |
| 3 | Independent implementation | Produces working evidence in the correct environment and handles the normal negative path. |
| 4 | Design and troubleshooting | Explains competing designs, diagnoses a seeded failure and measures trade-offs. |
| 5 | Architecture, review and mentoring | Defends the decision and exit conditions, reviews peer evidence, and defines support and risk ownership. |

## Interview use

Use one question per level per topic. Start with a short answer, ask for counter-evidence and a concrete target-system test, then record the highest level actually demonstrated. Do not equate quiz performance with production expertise.


## Practise or review these modules

- [Code review practice and static analysis for ABAP teams](../14-Software-Engineering/03-code-review-and-static-analysis.md) (SAP-SWE-REVIEW-001)
- [Solution and enterprise architect roles in SAP programmes, and how an ABAP developer grows into them](../19-Enterprise-Architecture/01-architect-roles-and-growth-path.md) (SAP-EA-ROLE-001)

## Sources

- [Clean ABAP style guide (SAP/styleguides)](https://github.com/SAP/styleguides/blob/main/clean-abap/CleanABAP.md) (SRC-ABAP-006)
- [ABAP cleaner (SAP/abap-cleaner) README](https://github.com/SAP/abap-cleaner) (SRC-ABAP-007)
- [Investigating the SAP Enterprise Architecture Methodology (SAP Learning, SAP Enterprise Architecture Framework foundation)](https://learning.sap.com/courses/sap-enterprise-architecture-framework-foundation-introduction/investigating-the-sap-enterprise-architecture-methodology) (SRC-EA-001)
