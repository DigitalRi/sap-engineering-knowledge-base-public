---
id: SAP-RETAIL-FUTURE-001
title: "Where the SAP retail, fashion and supply chain planning stack is heading (labelled forecast)"
domain: RETAIL
type: report
difficulty: advanced
priority: P2
prerequisites:
  - SAP-RETAIL-LANDSCAPE-001
related_topics:
  - SAP-RETAIL-LANDSCAPE-001
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-RETAIL-INTEGRATION-001
  - SAP-IBP-MODEL-001
  - SAP-RADAR-OVERVIEW-001
  - SAP-ARCH-RELEASES-001
  - SAP-AI-ASSISTANTS-001
  - SAP-RETAIL-ARTICLE-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "Snapshot as of 2026-12-15"
clean_core_status: not_applicable
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 2
tags: [forecast, roadmap, retail, fashion, ibp, public-cloud, private-cloud, rti, ci-ds, sdi, car, ai, clean-core, career]
aliases: [retail roadmap, IBP roadmap, future of SAP retail]
sources: [SRC-RETAIL-008, SRC-RETAIL-009, SRC-RETAIL-015, SRC-RETAIL-017, SRC-RETAIL-020, SRC-RETAIL-022, SRC-RETAIL-023, SRC-RETAIL-024, SRC-RETAIL-025, SRC-RETAIL-026, SRC-RETAIL-027, SRC-RETAIL-003]
---

# Where the SAP retail, fashion and supply chain planning stack is heading

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 2 hours |
| Market relevance | High for career and architecture decisions |
| Future relevance | This document is about the future; review quarterly |
| Clean Core relevance | Indirect - every trend below increases the value of clean extensions |
| Products and releases | Snapshot 2026-12-15 |
| Deployment models | All |

This document separates **what SAP has stated** (with sources) from **forecasts** (labelled, expert
judgment). Forecasts are not SAP statements and can be wrong.

## 1. Executive summary

SAP has stated: retail, fashion and vertical business is generally available in the public edition
since January 2025 (SRC-RETAIL-023) and gets per-release highlights in SAP Cloud ERP (SRC-RETAIL-026,
SRC-RETAIL-027); fashion functions moved from FMS and AFS into S/4HANA over several releases
(SRC-RETAIL-020); in IBP, RTI is the primary integration for order-based planning (SRC-RETAIL-003),
CI-DS is not being sunset but moves to Kyma (SRC-RETAIL-008), the harmonized planning area combines
order-based and time-series planning (SRC-RETAIL-009). A consultant source reports the end of SDI for
order-based planning after 2027 (SRC-RETAIL-015).

Forecasts: integration consolidates on RTI plus SAP Cloud Integration; public edition retail grows into
mid-size retailers while large retailers stay on private cloud for years; released API coverage for
retail objects grows but variant configuration and seasons remain gaps for a while; AI features appear
first in planning and merchandising user experience, not in the core data model.

## 2. Learning objectives

- Distinguish stated direction from forecast.
- Decide which skills to invest in for the next three years.

## 3. Prerequisites

- [S/4HANA Retail and fashion landscape](01-retail-fashion-product-landscape.md) (SAP-RETAIL-LANDSCAPE-001).

## 4. Conceptual explanation

### 4.1 Stated by SAP (with sources)

| Area | Statement | Source |
| --- | --- | --- |
| Public edition retail | Retail, fashion and vertical business generally available, announced at NRF 2025 | SRC-RETAIL-023 |
| Release cadence | Per-release retail highlights for SAP Cloud ERP 2602 and public edition 2508 | SRC-RETAIL-026, SRC-RETAIL-027 (titles only) |
| Fashion history | AFS (1996), FMS (2014), S/4HANA for fashion (2017), private cloud, AI features (2025) in SAP Learning's history overview | SRC-RETAIL-020 |
| IBP integration | RTI primary for order-based planning | SRC-RETAIL-003 |
| CI-DS | No plan to sunset; moving to Kyma | SRC-RETAIL-008 |
| Harmonized planning | `SAPIBP2` with RTI for orders and master data; Cloud Integration/CI-DS for time series; no RTI for time series planned | SRC-RETAIL-009 |
| SDI for OBP | End of support after 2027-12-31 (consultant source, verify) | SRC-RETAIL-015 |
| CAR | Product page lists current capabilities; no roadmap statement found | SRC-RETAIL-025 |

### 4.2 Forecasts

> **Forecast:** Within two to three years most new S/4HANA-IBP integrations will use RTI for orders and
> master data and SAP Cloud Integration for key figures; CI-DS will remain in existing landscapes but
> will not get major new retail-specific content. Basis: SRC-RETAIL-008, SRC-RETAIL-009 and the general
> shift of SAP integration content to Integration Suite. Confidence: medium.

> **Forecast:** Public edition retail will be chosen mainly by small and mid-size retailers and
> vertical brands; large grocery and fashion retailers with heavy POS, allocation and custom logic will
> stay on private cloud for the rest of the decade. Basis: scope differences in SAP Learning
> (SRC-RETAIL-017, SRC-RETAIL-022) and the volume characteristics of large retail. Confidence: medium.

> **Forecast:** SAP will keep adding released CDS views and RAP BOs for products and purchasing; the
> gaps most likely to remain longest are variant configuration values of generic articles, season
> assignments and retail customising objects (supply sources, listing procedures). Basis: the release
> state on 2026-12-15 (SRC-RETAIL-024 as used in SAP-RETAIL-ARTICLE-001). Confidence: medium-low.

> **Forecast:** AI features will appear first in planning (forecasting, exception explanation),
> merchandising (product descriptions, attribute enrichment) and store/consumer UX. For developers this
> means more work on clean data feeds and APIs, and less on custom algorithms inside S/4HANA. Basis:
> SAP's general AI messaging and the NRF 2025 announcement of an AI shopping assistant
> (SRC-RETAIL-023). Confidence: medium.

> **Forecast:** Demand signals from POS and e-commerce will increasingly bypass S/4HANA and go from a
> sales repository or data platform directly to planning. Whether that platform is CAR, SAP Business
> Data Cloud or a third-party platform is open. Confidence: low.

### 4.3 Implications for a retail developer

| Skill | Why it gains value |
| --- | --- |
| Released API research (Cloudification Repository, ADT API state) | Every extension starts with "is it released?" |
| RAP and ABAP Cloud | Purchasing, product and allocation extensions move to released BAdIs and BOs |
| CDS extraction and CDC | Planning and analytics feeds |
| IBP model reading and RTI | Order-based planning integration |
| SAP Cloud Integration | Time-series integration and outbound |
| Event-driven integration | Decoupling stores, e-commerce and planning |
| Wrapper discipline | Retail gaps will exist for years |

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph Today[2026]
    A1[S/4HANA Retail private cloud] --> B1[CI-DS / Cloud Integration / RTI / SDI]
    B1 --> C1[IBP time series and OBP]
    D1[CAR] --> A1
  end
  subgraph Forecast[Forecast 2028-2029]
    A2[S/4HANA private cloud or public edition] --> B2[RTI + Cloud Integration]
    B2 --> C2[IBP harmonized]
    D2[Sales repository / data platform] --> C2
    A2 --> E2[Released APIs and events] --> F2[Side-by-side apps and AI services]
  end
```

## 6. Business use cases

- Deciding whether a new retail implementation starts on public edition or private cloud.
- Planning the migration of an SDI-based OBP integration.

## 7. Technical use cases

- Roadmap check before building a custom feed: is a released or standard alternative expected?
- Skill planning for a retail developer team.

## 8. Step-by-step implementation: quarterly review

1. Re-check the IBP integration help pages and SAP blogs for changes (sources above).
2. Re-run the released-object query for retail components (`LO-RFM*`, `MM-PUR*`, `CA-CL*`).
3. Check the SAP Road Map Explorer for retail, fashion, CAR and IBP.
4. Update forecasts and confidence in this document.

## 9. Code examples

No code. This is a report.

## 10. Explanation of the code

Not applicable.

## 11. Diagrams

See section 5.

## 12. Best practices

- Base architecture decisions on stated direction; use forecasts only to choose between equally valid
  options.
- Record the source and date of every roadmap claim in design documents.

## 13. Common mistakes

- Treating a blog or partner article as an SAP commitment.
- Delaying a necessary integration because "SAP will deliver it next release".

## 14. Anti-patterns

- Building on SDI for new OBP integrations.
- Investing in large custom planning algorithms inside S/4HANA.

## 15. Performance considerations

Not applicable.

## 16. Security considerations

Not applicable.

## 17. Testing strategies

Not applicable.

## 18. Debugging and troubleshooting

Not applicable.

## 19. Alternatives and trade-offs

| Decision | Wait for SAP | Build now | Trade-off |
| --- | --- | --- | --- |
| Missing released API | Influence request, temporary wrapper | Wrapper with retirement trigger | Both usually combined |
| Integration technology | Target technology | Existing technology | Migration later vs now |

## 20. Real-world enterprise scenarios

Not included; forecasts are not backed by project evidence.

## 21. Hands-on exercises

1. Write your own three forecasts with basis and confidence; revisit in six months.

## 22. Exercises with reference solutions

**Exercise.** Is SDI a good choice for a new order-based integration?
*Solution:* No. SAP names RTI as the primary method (SRC-RETAIL-003) and a consultant source reports
the end of SDI support for OBP (SRC-RETAIL-015).

## 23. Interview questions and answers

1. **Is CI-DS being retired?** SAP says no; it moves to Kyma (SRC-RETAIL-008).
2. **What is SAP's direction for order-based IBP integration?** RTI (SRC-RETAIL-003).
3. **Is retail available in the public edition?** Yes, generally available since January 2025
   (SRC-RETAIL-023).
4. **What would you invest in as a retail developer?** Released APIs, RAP, CDS extraction, RTI and
   Cloud Integration (expert judgment).

## 24. Mastery checklist

- [ ] I can separate SAP statements from forecasts.
- [ ] I review this document quarterly.

## 25. Related topics

SAP-RETAIL-LANDSCAPE-001, SAP-IBP-INTEGRATION-001, SAP-RADAR-OVERVIEW-001, SAP-ARCH-RELEASES-001,
SAP-AI-ASSISTANTS-001.

## 26. Official documentation and references

See section 4.1 sources.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the cited statements; forecasts are expert judgment
- Verified against: SRC-RETAIL-003, SRC-RETAIL-008, SRC-RETAIL-009, SRC-RETAIL-020, SRC-RETAIL-023
- Not verified: SDI end date in SAP's own deprecation notes; content of SRC-RETAIL-026 and SRC-RETAIL-027 (titles only); CAR roadmap.
