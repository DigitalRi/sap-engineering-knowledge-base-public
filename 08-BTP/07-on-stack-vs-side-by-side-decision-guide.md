---
id: SAP-BTP-EXTENSION-DECISION-001
title: "Decision guide: on-stack vs side-by-side extensions on SAP BTP"
domain: BTP
type: guide
difficulty: advanced
priority: P1
prerequisites:
  - SAP-ARCH-EXTENSIONS-001
  - SAP-BTP-RUNTIMES-001
related_topics:
  - SAP-BTP-RUNTIMES-001
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-BTP-COMMERCIAL-001
  - SAP-CAP-RAP-DECISION-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-LEVELS-001
  - SAP-CLOUD-ONPREM-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
minimum_release: "S/4HANA 2022 or higher for on-stack ABAP Cloud; BTP cloud services current"
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 3
tags: [extension-architecture, on-stack, side-by-side, developer-extensibility, abap-cloud, btp, cap, rap, clean-core, decision-matrix, architecture-decision-record]
aliases: [on-stack vs side-by-side, in-app vs side-by-side extension, where to build an S/4HANA extension]
sources: [SRC-CC-001, SRC-CC-002, SRC-CLOUD-007, SRC-CLOUD-008, SRC-BTP-008, SRC-BTP-016, SRC-CAP-001, SRC-ARCH-010]
---

# Decision guide: on-stack vs side-by-side extensions on SAP BTP

> **Expert judgment:** This guide combines SAP's extensibility guidance
> (summarised in [Extension architecture](../01-SAP-Architecture/03-extension-architecture.md),
> SAP-ARCH-EXTENSIONS-001) with practical project experience. The criteria and
> weights are opinions to be adapted, not SAP rules. SAP's own framing is that
> both on-stack developer extensibility (ABAP Cloud inside S/4HANA) and
> side-by-side extensions on BTP can be clean when they use released APIs
> (SRC-CC-001, SRC-CC-002).

## 1. The question

You have a requirement that standard S/4HANA and key-user extensibility do not
cover. Should you build it:

- **On-stack**: inside S/4HANA with ABAP Cloud (RAP, released APIs, released
  BAdIs), also called developer extensibility; or
- **Side-by-side**: on BTP, with the ABAP environment (RAP), CAP on Cloud
  Foundry or Kyma, or SAP Build, calling S/4HANA through released remote APIs
  and events?

This guide does not repeat the extension families; it helps you choose.

## 2. Decision criteria

| # | Criterion | Points to on-stack | Points to side-by-side |
| --- | --- | --- | --- |
| 1 | Data proximity | Needs transactional consistency with S/4 data in the same LUW, heavy joins on S/4 tables via released CDS views | Works on its own data, reads S/4 data occasionally |
| 2 | Process coupling | Enhances a standard process step (validation, determination, field derivation via released BAdIs) | Separate process or app that uses S/4 as one of several back ends |
| 3 | Users | Internal S/4 users with S/4 roles | External users (suppliers, customers, stores) or users without S/4 accounts |
| 4 | Lifecycle | Should follow S/4 release and transport cycle | Needs independent release cadence and scaling |
| 5 | Technology | ABAP team, RAP | Needs JavaScript/Java/Python libraries, non-SAP integrations, AI services |
| 6 | Multiple back ends | Only this S/4 system | Combines several SAP and non-SAP systems |
| 7 | Load profile | Runs with S/4 workload | Spiky or internet-scale traffic that must not affect S/4 |
| 8 | Availability of released APIs | Released local APIs and BAdIs exist | Released remote APIs (OData, SOAP) and events exist |
| 9 | Cost and operations | No additional platform cost; uses existing operations | BTP consumption and operations, but isolates risk |
| 10 | Deployment model | Private Cloud / on-premise: on-stack is available; Public Cloud: developer extensibility available within its rules | Any S/4HANA deployment |

> **Recommended practice:** Ask criterion 1 and 2 first. If the logic must run
> inside the S/4HANA transaction (for example a validation during purchase
> order save), side-by-side cannot do it synchronously; on-stack with a
> released BAdI or a RAP extension is the answer. If the requirement is a
> separate application, side-by-side is usually better.

## 3. Decision tree

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Requirement not covered by standard or key-user tools] --> B{Must run inside the<br/>S/4HANA transaction / LUW?}
  B -->|Yes| C{Released BAdI or<br/>RAP extension point exists?}
  C -->|Yes| ON[On-stack ABAP Cloud - Level A]
  C -->|No| D[See clean core decision trees:<br/>wrapper, Level B/C with justification]
  B -->|No| E{External users, multiple back ends,<br/>independent scaling or non-ABAP tech?}
  E -->|Yes| SBS[Side-by-side on BTP]
  E -->|No| F{Team skills and operations<br/>prefer S/4 stack?}
  F -->|Yes| ON
  F -->|No| SBS
  SBS --> G{Team skills}
  G -->|ABAP| ABAPENV[BTP ABAP environment + RAP]
  G -->|JS / Java| CAP[CAP on Cloud Foundry or Kyma]
  G -->|Business users, simple| BUILD[SAP Build Apps / Process Automation]
```

For "no released API" cases follow the
[clean core decision trees](../03-Clean-Core/03-clean-core-decision-trees.md)
(SAP-CC-DECISIONS-001) and the [clean core levels](../03-Clean-Core/01-clean-core-levels.md)
(SAP-CC-LEVELS-001).

## 4. Weighted scoring template

Use this in an architecture decision record. Weights are examples.

| Criterion | Weight | On-stack score (1-5) | Side-by-side score (1-5) |
| --- | --- | --- | --- |
| Data proximity / transactional need | 3 | | |
| Process coupling | 3 | | |
| User population | 2 | | |
| Lifecycle independence | 2 | | |
| Skills available | 2 | | |
| Released APIs available | 3 | | |
| Run cost and operations | 2 | | |
| Security and compliance | 2 | | |
| **Weighted total** | | | |

A score difference below roughly 10 percent means either is acceptable; then
prefer the option your team can operate best.

## 5. Typical outcomes for the learner's domains

| Scenario | Typical choice | Reason |
| --- | --- | --- |
| Additional check when a purchase order is saved | On-stack (released BAdI or RAP extension) | Must run in the transaction |
| Custom field on purchase order with derivation | Key-user extensibility plus on-stack logic | Standard extensibility first |
| Supplier confirmation portal for external suppliers | Side-by-side (CAP or ABAP environment) | External users, independent scaling |
| Store-level allocation request app (Retail/Fashion) | Side-by-side if many store users without S/4 licences, otherwise on-stack Fiori RAP app | User population and licensing |
| Feeding IBP with changes | Neither app pattern: CDS-based extraction / Integration Suite | See [CDS extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md) |
| Analytics over S/4 and non-SAP data | Side-by-side data platform (for example SAP Datasphere / Business Data Cloud) | Multiple sources |
| Approval workflow spanning S/4 and HR | SAP Build Process Automation or a CAP app | Multiple back ends, business-user workflow |
| Mass data correction tool used by IT | On-stack ABAP Cloud application job | Data proximity |

## 6. Risks per option

| Option | Main risks | Mitigation |
| --- | --- | --- |
| On-stack | Load on S/4; coupling to upgrades if unreleased objects creep in; limited technology choice | ABAP Cloud language version, ATC clean core checks, performance testing |
| Side-by-side | Network latency and availability dependency; data replication and consistency; extra cost and operations; identity mapping | Events, caching, principal propagation, monitoring, cost guardrails |

## 7. Anti-patterns

- **"Side-by-side because it is modern"** when the logic needs the S/4 LUW; it
  leads to asynchronous workarounds and inconsistent data.
- **"On-stack because it is cheaper"** for an internet-facing supplier portal;
  it exposes S/4 to external load and users.
- **Side-by-side app that reads S/4 tables through custom unreleased RFCs**:
  technically side-by-side but not clean (Level C or D in effect).
- **Replicating all master data** to BTP without a reason.

## 8. Interview questions and answers

1. **When is side-by-side not possible?** When logic must run synchronously
   inside the S/4HANA transaction, for example a save validation; then use
   released BAdIs or RAP extensions on-stack.
2. **Is side-by-side automatically clean core?** No. It is clean only if it uses
   released remote APIs or events; custom RFCs reading SAP tables are not clean.
3. **Why might you choose the ABAP environment over CAP for side-by-side?** ABAP
   team skills and RAP reuse; CAP when JavaScript/Java skills, non-SAP libraries
   or Kyma operations are preferred.
4. **What are the cost implications?** On-stack uses existing system capacity;
   side-by-side adds BTP consumption and operations but isolates load.
5. **How do you document the decision?** An architecture decision record with
   criteria, weights, scores, risks and the chosen option.

## 9. Related topics

- [Runtimes compared](02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [Account model](01-btp-account-model.md) (SAP-BTP-ACCOUNT-MODEL-001)
- [Connectivity](03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [Commercial models](06-btp-commercial-models-and-cost.md) (SAP-BTP-COMMERCIAL-001)
- [CAP vs RAP decision](../09-CAP-Fullstack/07-cap-vs-rap-decision.md) (SAP-CAP-RAP-DECISION-001)
- [Extension architecture](../01-SAP-Architecture/03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)
- [Developer extensibility on-premise and private cloud](../04-ABAP-Cloud/03-developer-extensibility-on-premise-and-private-cloud.md) (SAP-CLOUD-ONPREM-001)

## 10. Verification

- Last verification date: 2026-12-15
- Confidence: Medium (expert judgment built on documented SAP extensibility
  options).
- Verified against: SRC-CC-001, SRC-CC-002, SRC-CLOUD-007, SRC-CLOUD-008 (via
  the linked documents), SRC-BTP-008, SRC-CAP-001.
- Not verified: weights and thresholds are opinions; SAP product names for data
  platforms change often.
