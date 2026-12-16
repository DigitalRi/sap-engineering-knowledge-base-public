---
id: SAP-PLAN-THREE-MONTH-ROADMAP-001
title: Three-month SAP engineering roadmap
domain: PLAN
type: plan
difficulty: intermediate
priority: P1
prerequisites: [SAP-ARCH-DEPLOYMENT-001, SAP-ABAP-SYNTAX-001]
deployment_models: [ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: [learning-plan, roadmap, abap, clean-core, portfolio]
sources: [SRC-ABAP-003, SRC-RAP-001, SRC-CAP-001]
---

# Three-month SAP engineering roadmap

**Outcome:** One reviewable vertical slice and an honest account of where it
can run. This is a focused portfolio route for an experienced ABAP developer,
not a compressed tour of every module. Use the [twelve-week plan](01-twelve-week-learning-and-evidence-plan.md)
for weekly exercises; use the gates here to decide what to keep, substitute,
or defer.

## Set your target

1. Record the intended product, edition, release, ABAP language version, and
   permitted development environment. If already known, record access to a
   non-production SAP system or BTP subaccount separately.
2. Use the [skill rubric](../00-Assessment/01-skill-rubric-and-gap-assessment.md)
   to choose one technical gap and one evidence gap. Pick one track below.
3. Use a fictional request, procurement item, or inventory case throughout.
   Save artifacts and test results privately; strip system identifiers and
   business data before sharing.

| Track | Month 3 slice | Boundary to verify |
| --- | --- | --- |
| Modern ABAP | [Managed RAP purchase request](../23-Hands-On-Projects/04-managed-rap-purchase-request.md), one entity and one operation | Check projection/binding and both positive and denied access on the target. Defer draft or richer UI until the basic slice is sound. |
| Legacy modernization | [Report modernization](../23-Hands-On-Projects/01-report-modernization.md), one report with characterization cases | Keep output and authorization semantics; distinguish SAP R/3 from ECC. No RAP or ABAP Cloud assumption on the source release. |
| BTP side-by-side | [CAP supplier commitments](../23-Hands-On-Projects/08-cap-side-by-side-supplier-commitments.md), one synthetic upstream and one consumer | Separate local CAP execution, remote API release evidence, and BTP deployment evidence. Use mock connectivity until access exists. |

## Monthly gates

| Month | Read and practise | Evidence gate | Interview drill |
| --- | --- | --- | --- |
| 1: Choose and baseline | [Test design](../14-Software-Engineering/02-test-strategy-and-test-pyramid.md), [Clean Core levels](../03-Clean-Core/01-clean-core-levels.md), and the [released API/wrapper matrix](../25-Decision-Matrices/12-released-api-vs-wrapper-vs-redesign.md). Describe two valid behaviors and one failure case before writing the slice. | Dated target sheet, dependency list, and before/after oracle using synthetic inputs. Identify which claims still need SAP access. | [Clean Core and ABAP Cloud](../22-Interview-Preparation/01-clean-core-and-abap-cloud.md): answer Q01.1.4 and explain what target evidence could change the call. |
| 2: Model, then test | Modern: [CDS associations](../05-CDS/02-associations-and-path-expressions.md) and [season model](../23-Hands-On-Projects/02-season-master-data-model.md). Legacy: [refactoring legacy ABAP](../14-Software-Engineering/04-refactoring-legacy-abap.md). BTP: [CAP remote APIs](../09-CAP-Fullstack/04-cap-consuming-s4hana-apis.md). Implement or specify only the contract needed by the chosen slice. | Produce a dependency diagram, fixture, expected outputs, and one negative test that fails for the intended reason. For a model-only attempt, label tests designed, not passed. | [Modern ABAP and testing](../22-Interview-Preparation/02-modern-abap-and-testing.md): Q02.2.4. |
| 3: Deliver and defend | Complete the chosen slice. Compare the next extension option against the [on-stack vs side-by-side matrix](../25-Decision-Matrices/10-on-stack-vs-side-by-side.md), then apply the [pre-copy verification checklist](../30-Code-Examples/01-target-verification.md). | In a compatible sandbox, record syntax/activation separately from two behavior outcomes (one positive, one denied or failed). Without access, provide an offline review package and a target test script with expected results; leave SAP execution unverified. | Modern: [RAP/OData/Fiori](../22-Interview-Preparation/04-rap-odata-and-fiori.md); legacy: [migration/debugging](../22-Interview-Preparation/09-migration-debugging-and-architecture.md); BTP: [platform operations](../22-Interview-Preparation/05-btp-cap-and-platform-operations.md). Pick one Advanced prompt and defend your alternative. |

## Weekly budget

| Available | Use | Reduce scope before reducing evidence |
| --- | --- | --- |
| 5 hours | 1 hour read, 3 build or model, 1 validate and record | One entity/report/endpoint; carry open gates into the next month. |
| 10 hours | 2 hours read, 5 build or model, 3 test/review | Keep the same slice; add a second negative case and peer review. |
| 15 hours | 3 hours read, 8 build or model, 4 validate/review | Add one representative constraint, such as duplicates or denied access; compare alternatives with the same fixture. |

> **Unverified:** The roadmap was not run in a named SAP system. An offline
> mock demonstrates only the behavior exercised by that mock, not SAP
> activation, standard API availability, authorization, or BTP routing.

## Sources

- [SAP-samples: ABAP Unit tests](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-ABAP-003).
- [SAP Help: RAP development guide](https://help.sap.com/docs/abap-cloud/abap-rap/abap-restful-application-programming-model) (SRC-RAP-001).
- [SAP CAP documentation: Getting Started](https://cap.cloud.sap/docs/get-started/) (SRC-CAP-001).
