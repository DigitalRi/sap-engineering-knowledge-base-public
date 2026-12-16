---
id: SAP-DATA-BW-001
title: "SAP BW/4HANA and its future: maintenance dates, private cloud edition, Data Product Generator and modernisation paths"
domain: DATA
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-DATA-BDC-001
related_topics:
  - SAP-DATA-BDC-001
  - SAP-DATA-DATASPHERE-001
  - SAP-DATA-REPLICATION-001
  - SAP-DATA-EMBEDDED-001
  - SAP-CDS-CDC-001
  - SAP-ARCH-RELEASES-001
  - SAP-DATA-SAC-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - ECC
minimum_release: "BW 7.5 and BW/4HANA 2023 (current release per SRC-DATA-003)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 6
tags: [bw4hana, bw, bw-modernisation, private-cloud-edition, data-product-generator, datasphere, business-data-cloud, odp, abap-in-bw, amdp, maintenance]
aliases: [BW/4HANA, SAP BW, BW on HANA, BW PCE, Data Product Generator, BW modernization, BW bridge]
sources: [SRC-DATA-003, SRC-DATA-007, SRC-DATA-002, SRC-ARCH-012]
---

# SAP BW/4HANA and its future

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours |
| Market relevance | High - large installed base; modernisation projects through 2030 |
| Future relevance | Medium - BW continues, but new investments go to Datasphere/BDC |
| Products | SAP BW 7.5 (on any DB / on HANA), SAP BW/4HANA, SAP BW private cloud edition |

## 1. Executive summary

| Product | Maintenance (as published) | Source |
| --- | --- | --- |
| SAP BW 7.5 (NetWeaver 7.5) | Mainstream maintenance until end of 2027; extended maintenance until end of 2030 | SRC-DATA-007, SRC-ARCH-012 |
| SAP BW/4HANA | Maintained until at least 2040 (2020 announcement) | SRC-DATA-007 |
| SAP BW private cloud edition (on NetWeaver) | Maintenance until end of 2030 (2026 deck) | SRC-DATA-003 |

SAP's 2026 modernisation deck describes three paths (SRC-DATA-003):

1. **Lift** BW (7.5 or BW/4HANA) to **SAP BW private cloud edition** inside the BDC context.
2. **Convert** to **BW/4HANA private cloud edition** for maintenance beyond 2030.
3. **Move to Datasphere / BDC**, using the **Data Product Generator** to publish InfoObjects, aDSOs,
   CompositeProviders, MultiProviders, InfoCubes and queries as data products in the Datasphere object store;
   the deck plans delta for CompositeProvider/MultiProvider in Q1 2026 and hierarchy support in Q2 2026.

BW/4HANA 2023 is the current release named in the deck.

> **Expert judgment:** BW is not "dead". It remains a supported, mature EDW until at least 2040 in its BW/4HANA
> form. But SAP's innovation (data products, AI, zero-copy) happens in Datasphere and BDC. Plan a
> **coexistence** period: keep stable BW content, publish it as data products, and build new scenarios in
> Datasphere/BDC.

> **Unverified:** The status of **SAP Datasphere, SAP BW bridge** (a BW runtime inside Datasphere offered earlier
> as a migration aid) was not confirmed from 2026 sources. Check before recommending it.

## 2. Learning objectives

1. State the maintenance dates and what they mean for planning.
2. Compare the three modernisation paths.
3. Explain the Data Product Generator.
4. Describe ABAP skills used in BW and how they transfer.

## 3. Prerequisites

- [SAP Business Data Cloud](01-sap-business-data-cloud.md) (SAP-DATA-BDC-001).

## 4. Conceptual explanation

### 4.1 BW/4HANA architecture recap

- **Objects:** InfoObjects, advanced DataStore objects (aDSO), CompositeProviders, Open ODS views, BW queries.
- **Data acquisition:** ODP source systems (CDS views, extractors, SLT, BW), HANA source systems, files.
- **Transformation:** transformations with formulas, ABAP routines or **AMDP** routines (SQLScript pushdown);
  data transfer processes; process chains.
- **Consumption:** BW queries via SAC (live), Analysis for Office, BI tools.

### 4.2 Modernisation paths compared

| Path | Effort | Benefit | Risk |
| --- | --- | --- | --- |
| Lift to BW PCE | Low-medium | Cloud operations, BDC connection, publish via Data Product Generator | Maintenance horizon end of 2030 on NetWeaver |
| Convert to BW/4HANA PCE | Medium-high (conversion of classic objects) | Horizon beyond 2030 | Conversion effort; still a separate EDW |
| Move to Datasphere/BDC | High (redesign) | Strategic platform, data products, AI | Rebuild effort; feature gaps for complex BW logic |

### 4.3 Data Product Generator

The generator pushes BW data (InfoProviders and queries as listed above) to the Datasphere object store as
data products, so that Datasphere, SAC and SAP Databricks can use BW content without rebuilding it (SRC-DATA-003).
BDC decks also list it as part of the BDC offering (SRC-DATA-002).

### 4.4 Relevance for ABAP developers and technical architects

| Role | Relevance |
| --- | --- |
| ABAP developer | BW transformations use ABAP and AMDP routines; extractor enhancements and custom extractors are ABAP; CDS extraction views replace extractors in S/4HANA sources; HANA pushdown skills (SAP-HANA-PUSHDOWN-001) transfer directly |
| Technical architect | Timeline planning (2027/2030/2040), path choice, coexistence with Datasphere/BDC, source-side changes in S/4HANA conversions (extractors versus CDS) |

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  S4[S/4HANA] -->|ODP CDS / extractors| BW[BW/4HANA or BW PCE]
  BW -->|Data Product Generator| OS[(Datasphere object store)]
  OS --> DSP[Datasphere models]
  OS --> DBX[SAP Databricks]
  BW -->|live| SAC[SAC]
  DSP --> SAC
```

## 6. Business use cases

- Retail: long-history sales EDW in BW with season comparisons; new AI demand models in SAP Databricks fed by BW
  data products.
- Finance: consolidated reporting staying in BW during transition.

## 7. Technical use cases

- Replacing classic extractors with CDS-based ODP providers during S/4HANA conversion.
- Moving ABAP routines to AMDP for performance.
- Publishing aDSOs as data products.

## 8. Step-by-step implementation (modernisation assessment)

1. Inventory BW objects, usage statistics, data volumes, custom ABAP/AMDP code.
2. Classify content: retire, keep in BW, publish via generator, rebuild in Datasphere.
3. Map maintenance dates to the S/4HANA programme.
4. Choose path per content area; plan coexistence.
5. Pilot the Data Product Generator for one area.

## 9. Code examples

### 9.1 AMDP end routine in a BW/4HANA transformation (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP BW/4HANA |
| Target release | BW/4HANA 2.0 or later (verify) |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE (BW system on ABAP platform) |
| Required objects | Generated routine class of a transformation (name generated by BW) |
| Required released APIs | None (BW generated framework) |
| Clean Core | n/a (BW system) |
| Known limitations | BW generates the class and method signature; only the method body is written by the developer. Field names invented |
| Verification | Illustrative or pseudocode |

```abap
METHOD procedure BY DATABASE PROCEDURE FOR HDB LANGUAGE SQLSCRIPT
                 OPTIONS READ-ONLY.
  -- Derive season code from posting date and drop cancelled lines
  outtab = SELECT
             *,
             CASE WHEN MONTH("CALDAY") BETWEEN 2 AND 7 THEN 'SS' ELSE 'AW' END
               || RIGHT(YEAR("CALDAY"), 2)            AS "ZSEASON",
             "RECORD", "SQL__PROCEDURE__SOURCE__RECORD"
           FROM :intab
           WHERE "ZCANCELLED" <> 'X';
  errortab = SELECT '' AS "ERROR_TEXT", '' AS "SQL__PROCEDURE__SOURCE__RECORD" FROM DUMMY WHERE 1 = 0;
END METHOD.
```

## 10. Explanation of the code

The routine pushes the derivation to HANA. The `RECORD` and `SQL__PROCEDURE__SOURCE__RECORD` columns are required
by the BW framework for error handling; check the generated signature in your system. Equivalent logic in Datasphere
would sit in a transformation flow or view.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[BW system] --> B{Release?}
  B -- BW 7.5 --> C{Need horizon beyond 2030?}
  C -- no --> D[Lift to BW PCE + Data Product Generator]
  C -- yes --> E[Convert to BW/4HANA PCE or move to Datasphere]
  B -- BW/4HANA --> F[Keep; publish via generator; new scenarios in Datasphere/BDC]
```

## 12. Best practices

1. Retire unused BW content before any migration.
2. Use CDS-based sources from S/4HANA where available.
3. Push logic down (AMDP) and avoid row-by-row ABAP routines.
4. Plan coexistence explicitly.

## 13. Common mistakes

| Mistake | Fix |
| --- | --- |
| Assuming BW ends in 2027 | BW 7.5 mainstream ends 2027; BW/4HANA continues |
| 1:1 rebuild of BW in Datasphere | Rationalise and use the generator |

## 14. Anti-patterns

- New large BW projects without a modernisation plan.
- Parallel, unreconciled KPI definitions in BW and Datasphere.

## 15. Performance considerations

- AMDP routines, aDSO partitioning, query design; data tiering.

## 16. Security considerations

- Map BW analysis authorizations to Datasphere data access controls when moving content.

## 17. Testing strategies

- KPI regression between BW queries and new models; reconciliation.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Delta missing from S/4HANA | ODQMON, CDC jobs (SAP-CDS-CDC-001) |
| Routine errors | Error stack of the DTP, generated class |

## 19. Alternatives and trade-offs

See section 4.2 and SAP-DATA-DATASPHERE-001.

## 20. Real-world enterprise scenarios

**Retail group on BW 7.5.** Lifted to BW PCE to gain time, published key sales aDSOs as data products for SAP
Databricks demand forecasting, and rebuilt new omnichannel reporting directly in Datasphere.

## 21. Hands-on exercises

1. Inventory a BW system's top 20 queries by usage and classify them by path.
2. Convert an ABAP end routine to AMDP in a sandbox.

## 22. Exercises with reference solutions

**Exercise A.** A CFO asks if the BW investment is lost. Answer?
*Solution:* No. BW/4HANA is maintained until at least 2040, BW content can be published as data products, and
modernisation can be gradual.

## 23. Interview questions and answers

1. **When does BW 7.5 mainstream maintenance end?** End of 2027, extended to end of 2030.
2. **BW/4HANA maintenance?** Until at least 2040 (2020 announcement).
3. **What is the Data Product Generator?** Publishes BW objects as data products into the Datasphere object store.
4. **Which ABAP skills are used in BW?** Routines, AMDP, extractor enhancements, CDS extraction views on the source.
5. **What is BW private cloud edition?** BW operated as a private cloud offering in the BDC context.

## 24. Mastery checklist

- [ ] I know the maintenance dates.
- [ ] I can recommend a modernisation path.
- [ ] I can explain the Data Product Generator.

## 25. Related topics

- [SAP Business Data Cloud](01-sap-business-data-cloud.md) (SAP-DATA-BDC-001)
- [SAP Datasphere](02-sap-datasphere.md) (SAP-DATA-DATASPHERE-001)
- [Release strategy](../01-SAP-Architecture/02-release-strategy.md) (SAP-ARCH-RELEASES-001)

## 26. Official documentation and references

- BW modernisation deck 2026 (SRC-DATA-003); BW maintenance blog 2020 (SRC-DATA-007); BDC deck 2026 (SRC-DATA-002);
  NetWeaver 7.5 maintenance (SRC-ARCH-012).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-high for dates; medium for generator features and timing.
- Not verified: BW bridge status; BW/4HANA PCE maintenance end date; generator delta and hierarchy features
  after Q2 2026; AMDP routine signature details.
