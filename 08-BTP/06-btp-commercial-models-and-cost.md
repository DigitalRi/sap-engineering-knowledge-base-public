---
id: SAP-BTP-COMMERCIAL-001
title: "BTP commercial models and cost estimation: CPEA, BTPEA, Pay-As-You-Go, subscription, free tier"
domain: BTP
type: reference
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-BTP-ACCOUNT-MODEL-001
related_topics:
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-SERVICES-001
  - SAP-BTP-EXTENSION-DECISION-001
  - SAP-CLOUD-BTP-ABAP-001
deployment_models:
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
minimum_release: "Commercial terms as documented on 2026-12-15"
clean_core_status: not_applicable
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 2
tags: [btp, commercial-model, cpea, btpea, pay-as-you-go, subscription, cloud-credits, free-tier, trial, discovery-center, estimator, cost-control, finops]
aliases: [Cloud Platform Enterprise Agreement, BTP Enterprise Agreement, BTP pricing models, BTP free tier, BTP cost estimation]
sources: [SRC-BTP-003, SRC-BTP-004, SRC-BTP-005, SRC-BTP-006, SRC-BTP-007, SRC-BTP-002, SRC-BTP-001]
---

# BTP commercial models and cost estimation

> **Technical restriction:** This document deliberately contains **no prices**.
> Prices, credit conversion rates, discounts and minimum investments depend on
> region, contract and date. Use the SAP Discovery Center estimator and your SAP
> account team. Everything here is conceptual and may change; re-check quarterly.

## 1. Why a developer should care

In consumption-based contracts every gigabyte of runtime memory, every HANA
Cloud compute unit and every service plan instance turns into cost. Architects
are expected to estimate run costs, choose plans and set guardrails (quotas,
directories, labels) before go-live.

## 2. The models

SAP documents two families (SRC-BTP-003):

| Family | Variant | Key characteristics (SRC-BTP-004, SRC-BTP-005) |
| --- | --- | --- |
| Consumption-based | **SAP BTP Enterprise Agreement (BTPEA)** and **Cloud Platform Enterprise Agreement (CPEA)** | Prepaid **cloud credits** with an annual commitment; usage is charged against the credits; monthly balance statements; a minimum investment applies; overage is invoiced in arrears at list price; top-ups possible; access to all eligible services |
| Consumption-based | **Pay-As-You-Go for SAP BTP** | No upfront commitment; usage invoiced monthly in arrears; prices are not discountable; you can later move to CPEA |
| Subscription-based | Fixed-price subscription | Fixed fee for specific services and quantities over a term (typically one to three years), paid in advance; predictable cost; quota is fixed |

Rules worth knowing:

- A global account has **one** commercial model; consumption-based flavours
  cannot be mixed within one global account (SRC-BTP-004).
- Subscription contracts typically come with **fixed quotas**; consumption
  contracts with **unlimited quotas** and usage-based billing (SRC-BTP-002).
- In consumption-based accounts, a default Cloud Foundry runtime memory quota
  (documented as 200 GB, standard plan) is assigned per subaccount and can be
  changed by an administrator (SRC-BTP-004).

> **Unverified:** The exact difference between BTPEA and CPEA (for example which
> services or credit types each covers) was not described in detail in the pages
> read. Ask the account team or check the current contract documentation.

## 3. Trial, free tier and the difference

| Option | What it is | Limits (SRC-BTP-006) |
| --- | --- | --- |
| **Trial account** | Personal sandbox | 90 days; suspended after 30 days without sign-in; not for production or team development; reduced quotas (for example limited app memory, routes, services, two Cloud Connector systems); applications stopped daily; some services only in specific trial regions |
| **Free tier** | Free service plans inside an enterprise account (Pay-As-You-Go or CPEA) | No time limit for most free plans, community support only, no SLA; some plans limited (for example the Kyma free plan once per global account for a limited period); upgrade to paid plans keeps your work |

The SAP Discovery Center marks services with "Free Tier" and "Always Free"
tags.

> **Recommended practice:** For a team proof of concept, open a Pay-As-You-Go
> account and use free tier plans with numeric quotas, rather than sharing a
> personal trial account.

## 4. Estimating cost (method, not numbers)

1. **List the services and plans** the architecture uses (from your MTA or
   Helm chart and the account design).
2. **Choose metrics** per service: for example CF runtime GB memory per month,
   HANA Cloud compute and storage units, number of Work Zone users, messages
   per month, ABAP environment sizing units (ACU/HCU, see
   [BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md)).
3. **Estimate volumes per stage** (DEV, TEST, PROD). Non-production stages often
   run smaller sizes or only during working hours.
4. **Use the SAP Discovery Center estimator** to convert metrics into credits or
   price for your contract type and region.
5. **Add operations services** (logging, alerting, transport, CI/CD).
6. **Review** with the account team; check whether a subscription would be
   cheaper for stable, predictable workloads.

## 5. Cost controls

| Control | Mechanism |
| --- | --- |
| Limit per team | Directory with Manage Entitlements and numeric quotas (SRC-BTP-001, SRC-BTP-002) |
| Limit per space | Cloud Foundry space quota plans |
| Visibility | Labels (cost centre, stage), usage analytics per directory and subaccount |
| Avoid idle cost | Stop non-production apps outside working hours; HANA Cloud instances can be stopped when not used (verify for your plan) |
| Right-sizing | Review memory allocation of CF apps regularly; CAP Node.js services often need less than default |

## 6. Common mistakes

- Treating trial as free production: data loss after expiry.
- Ignoring HANA Cloud minimum sizes when estimating small apps.
- No owner per subaccount, so nobody notices growing consumption.
- Comparing BTP cost with on-premise without including operations effort.

## 7. Interview questions and answers

1. **CPEA vs Pay-As-You-Go?** CPEA: prepaid credits with annual commitment and
   minimum investment; PAYG: no commitment, monthly billing in arrears, not
   discountable (SRC-BTP-004).
2. **Subscription vs consumption?** Subscription is fixed price for fixed
   quantities and term; consumption bills actual usage (SRC-BTP-003).
3. **Trial vs free tier?** Trial is a time-limited personal sandbox; free tier
   is free plans in an enterprise account without the 90-day limit
   (SRC-BTP-006).
4. **How do you prevent cost surprises?** Numeric quotas via directories, space
   quotas, labels, monitoring, and a cost owner per subaccount.
5. **Where do you estimate cost?** SAP Discovery Center estimator plus the
   account team.

## 8. Related topics

- [Account model](01-btp-account-model.md) (SAP-BTP-ACCOUNT-MODEL-001)
- [Core developer services](05-btp-core-developer-services.md) (SAP-BTP-SERVICES-001)
- [On-stack vs side-by-side](07-on-stack-vs-side-by-side-decision-guide.md) (SAP-BTP-EXTENSION-DECISION-001)
- [BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md) (SAP-CLOUD-BTP-ABAP-001)

## 9. Verification

- Last verification date: 2026-12-15
- Confidence: High for the structure of models and trial/free tier rules;
  conceptual only for estimation.
- Verified against: SRC-BTP-002 to SRC-BTP-007.
- Not verified: BTPEA versus CPEA detail; current trial quota numbers beyond
  those listed in SRC-BTP-006; whether HANA Cloud stop/start applies to every
  plan.
