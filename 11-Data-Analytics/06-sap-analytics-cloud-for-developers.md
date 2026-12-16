---
id: SAP-DATA-SAC-001
title: "SAP Analytics Cloud for developers: connections, scripting, custom widgets, planning integration, embedding and APIs"
domain: DATA
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-DATA-EMBEDDED-001
related_topics:
  - SAP-DATA-EMBEDDED-001
  - SAP-DATA-DATASPHERE-001
  - SAP-DATA-BDC-001
  - SAP-DATA-BW-001
  - SAP-DATA-REPLICATION-001
  - SAP-CDS-ANALYTICS-001
  - SAP-RAP-ODATA-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - NOT_APPLICABLE
minimum_release: "SAP Analytics Cloud (SaaS, quarterly releases); optimized story experience required for current scripting features (verify)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 6
tags: [sap-analytics-cloud, sac, live-connection, import-connection, optimized-story-experience, scripting, custom-widgets, analytics-designer, planning, data-actions, multi-actions, seamless-planning, embedding, data-export-service, odata]
aliases: [SAC, SAP Analytics Cloud, analytic application, custom widget, SAC planning, Seamless Planning, Data Export Service]
sources: [SRC-DATA-009, SRC-DATA-010, SRC-DATA-001]
---

# SAP Analytics Cloud for developers

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours |
| Market relevance | High - SAC is SAP's BI and planning front end and part of BDC |
| Future relevance | High |
| Products | SAP Analytics Cloud (SaaS) |

## 1. Executive summary

SAP Analytics Cloud (SAC) combines **BI (stories)**, **planning** and **predictive** functions in one SaaS
product and is a component of SAP Business Data Cloud (SRC-DATA-001). For developers it offers (SRC-DATA-009):

| Capability | What a developer does with it |
| --- | --- |
| **Live connections** to SAP HANA, HANA Cloud, S/4HANA, BW, BPC embedded, universes and Datasphere | Build stories on data that stays in the source |
| **Import connections** | Load data into SAC models (required for some planning and blending cases) |
| **Optimized story experience with scripting** | Script interactions (filters, navigation, dynamic content) in stories; analytic application capabilities (formerly analytics designer) |
| **Custom widgets and widget add-ons** | Extend visualisations with own web components |
| **OData calls from scripts** | Call OData services (for example S/4HANA actions) from planning applications |
| **Embedding** | Embed stories in other web applications; post message APIs for communication |
| **Planning** | Planning models, data actions, multi actions, version management; **Seamless Planning** stores planning data in Datasphere |
| **Export** | Export planning data to S/4HANA, BW/4HANA, BPC, IBP (OData-based); **Data Export Service** API for model data (SRC-DATA-010, title only) |

## 2. Learning objectives

1. Choose live or import connections for a scenario.
2. Write story scripts and understand custom widget structure.
3. Integrate SAC planning with S/4HANA.
4. Explain the ABAP developer's touchpoints with SAC.

## 3. Prerequisites

- [Embedded analytics](04-embedded-analytics-in-s4hana.md) (SAP-DATA-EMBEDDED-001).

## 4. Conceptual explanation

### 4.1 Live versus import

| Aspect | Live | Import |
| --- | --- | --- |
| Data location | Source | SAC (or Datasphere with Seamless Planning) |
| Freshness | Real time | Scheduled |
| Modelling | In the source (CDS queries, BW queries, Datasphere analytic models) | In SAC models |
| Planning | Limited (BPC embedded, Seamless Planning) | Full SAC planning |
| Security | Source authorizations (user propagation) | SAC roles and data access control |

### 4.2 Scripting

Scripts are written in a JavaScript-like language against SAC's scripting API (widgets, data sources, planning,
navigation). Events such as `onClick` or `onSelect` trigger scripts. Scripting runs in the browser and calls SAC
APIs; it is not general-purpose JavaScript with arbitrary network access.

### 4.3 Custom widgets

A custom widget consists of a **JSON metadata file** (id, version, properties, methods, events, references to
web component files) and **JavaScript web components** hosted on a web server reachable by SAC. Widget add-ons
extend standard SAC charts instead of replacing them (SRC-DATA-009).

### 4.4 Planning integration with S/4HANA

- Read actuals via live or import from S/4HANA (CDS queries) or Datasphere.
- Plan in SAC; run data actions and multi actions.
- Write back to S/4HANA through export jobs (OData-based) or OData calls from planning scripts; the S/4HANA side
  needs a suitable released or custom API (RAP-based for custom targets) (SRC-DATA-009).

### 4.5 Relevance for ABAP developers and technical architects

| Role | Relevance |
| --- | --- |
| ABAP developer | Builds the analytical CDS queries SAC reads live (SAP-CDS-ANALYTICS-001); builds RAP OData services that SAC planning calls or exports into; ensures DCL works with user propagation |
| Technical architect | Chooses live versus import and Datasphere as semantic layer; designs SSO and user propagation; governs content (Content Network, transport between tenants) |

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  S4[S/4HANA analytical queries] -->|live InA| SAC[SAC stories + scripts]
  DSP[Datasphere analytic models] -->|live| SAC
  BW[BW queries] -->|live| SAC
  SAC -->|planning export / OData| S4API[S/4HANA OData API]
  SAC -->|Seamless Planning| DSP
  SAC -->|embed + post message| PORTAL[Web application]
  CW[Custom widget host] --> SAC
```

## 6. Business use cases

- **Retail:** open-to-buy and merchandise financial planning, written back to S/4HANA budgets.
- **Purchasing:** spend dashboards on Datasphere models.
- **Supply chain:** service level dashboards with drill to S/4HANA apps.

## 7. Technical use cases

- Planning application with an OData-based write-back.
- Custom widget for a domain-specific visual (for example a store map).
- Embedding a story into a partner portal.

## 8. Step-by-step implementation

1. Decide the data path (live from S/4HANA, Datasphere, or import).
2. Model in the source (CDS query or analytic model); test authorizations.
3. Build the story; add scripts for interaction.
4. For planning: model, data actions, write-back path, error handling.
5. Transport content between SAC tenants (Content Network or export/import; verify current options).

## 9. Code examples

### 9.1 Story script: filter by selected chart member (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Analytics Cloud, optimized story experience |
| Target release | Current |
| ABAP language version | n/a |
| Deployment model | NOT_APPLICABLE |
| Required objects | Example widgets `Chart_Spend`, `Table_Items`; dimension `Supplier` |
| Required released APIs | SAC scripting API (method names per SAC API reference) |
| Clean Core | n/a |
| Known limitations | Method names (`getSelections`, `getDataSource`, `setDimensionFilter`) follow the SAC scripting API reference as known to the author; verify in the current API reference |
| Verification | Illustrative or pseudocode |

```javascript
// onSelect event of Chart_Spend
var selections = Chart_Spend.getSelections();
if (selections.length > 0) {
    var supplier = selections[0]["Supplier"];
    Table_Items.getDataSource().setDimensionFilter("Supplier", supplier);
} else {
    Table_Items.getDataSource().removeDimensionFilter("Supplier");
}
```

### 9.2 Custom widget metadata (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Analytics Cloud |
| Target release | Current |
| ABAP language version | n/a |
| Deployment model | NOT_APPLICABLE |
| Required objects | Example web component `store-heatmap.js` hosted on a company web server |
| Required released APIs | SAC custom widget framework |
| Clean Core | n/a |
| Known limitations | Field names reflect the commonly documented metadata format; verify against the current custom widget developer guide |
| Verification | Illustrative or pseudocode |

```json
{
  "id": "com.example.storeheatmap",
  "version": "1.0.0",
  "name": "Store heatmap",
  "description": "Shows KPI values per store location",
  "vendor": "Example",
  "webcomponents": [
    { "kind": "main", "tag": "com-example-storeheatmap", "url": "https://widgets.example.com/store-heatmap.js", "integrity": "", "ignoreIntegrity": true }
  ],
  "properties": {
    "kpiName": { "type": "string", "default": "Sales" }
  },
  "methods": {
    "setKpiName": { "description": "Sets the KPI label", "parameters": [ { "name": "value", "type": "string" } ], "body": "this.kpiName = value;" }
  },
  "events": {
    "onStoreClick": { "description": "Fired when a store is clicked" }
  }
}
```

## 10. Explanation of the code

- **9.1** reacts to a chart selection and filters a table; scripts operate on widgets and their data sources.
- **9.2** declares a widget; in production set integrity hashes instead of `ignoreIntegrity` and host files on a
  controlled server.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[SAC scenario] --> B{Planning with write-back?}
  B -- yes --> C[Import or Seamless Planning model<br/>+ export/OData to S/4HANA]
  B -- no --> D{Data in one SAP source, real time?}
  D -- yes --> E[Live connection to S/4HANA / BW / Datasphere]
  D -- no --> F[Datasphere analytic model, live]
```

## 12. Best practices

1. Model semantics in the source or Datasphere; keep SAC models thin for BI.
2. Use live connections where possible to avoid copies.
3. Keep scripts small; reuse script objects.
4. Govern custom widget hosting and security.
5. Define write-back APIs with validations in S/4HANA, not in SAC scripts.

## 13. Common mistakes

| Mistake | Fix |
| --- | --- |
| Business logic in scripts | Move to source models |
| Import connections everywhere | Prefer live or Datasphere |
| Write-back into custom tables via generic services | Use RAP-based APIs with validation |

## 14. Anti-patterns

- Story sprawl without content ownership.
- Hosting custom widgets on uncontrolled public servers.

## 15. Performance considerations

- Live performance depends on source queries; optimise CDS queries and Datasphere models.
- Limit widgets per page; use filters and lazy loading options.

## 16. Security considerations

- SSO and user propagation for live connections; DCL in S/4HANA.
- Content security for custom widgets; CORS settings.

## 17. Testing strategies

- KPI regression against source reports; planning write-back tests with validation errors.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Live connection error | SSO, CORS, connection configuration |
| Script errors | Browser console, script editor errors |
| Export to S/4HANA fails | OData service, authorizations, API error messages |

## 19. Alternatives and trade-offs

Fiori analytical apps (embedded, operational), third-party BI on Datasphere (company standard), SAP Business
Planning and Consolidation (existing installations).

## 20. Real-world enterprise scenarios

**Fashion merchandise planning.** Open-to-buy planning in SAC with seasonal versions; actuals from S/4HANA via
Datasphere; approved budgets exported to S/4HANA through an OData API.

## 21. Hands-on exercises

1. Build a story on a live connection and add the filter script (9.1).
2. Create a minimal custom widget from SAP's samples in a trial tenant.

## 22. Exercises with reference solutions

**Exercise A.** Planners need to write back budgets to S/4HANA. Which S/4HANA artefact do you build?
*Solution:* A released or RAP-based OData API with validations (SAP-RAP-ODATA-001), called by an SAC export job or
planning script.

## 23. Interview questions and answers

1. **Live versus import?** Live keeps data in the source and is real time; import copies data into SAC.
2. **What is Seamless Planning?** SAC planning with data stored in Datasphere.
3. **What are custom widgets?** Web components with a JSON metadata file extending SAC visualisations.
4. **How does SAC write back to S/4HANA?** Export jobs or OData calls to S/4HANA APIs.
5. **What does the ABAP developer provide for SAC?** CDS analytical queries, RAP APIs for write-back, DCL.

## 24. Mastery checklist

- [ ] I can choose connection types.
- [ ] I can script story interactions.
- [ ] I can design an S/4HANA write-back.

## 25. Related topics

- [Embedded analytics](04-embedded-analytics-in-s4hana.md) (SAP-DATA-EMBEDDED-001)
- [SAP Datasphere](02-sap-datasphere.md) (SAP-DATA-DATASPHERE-001)
- [OData V4 and Fiori elements](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)

## 26. Official documentation and references

- SAC Feature Scope Description (SRC-DATA-009); Data Export Service help page title (SRC-DATA-010); BDC product page
  (SRC-DATA-001).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium.
- Not verified: exact scripting API method names; custom widget metadata fields; Data Export Service details;
  content transport options; Seamless Planning prerequisites.
