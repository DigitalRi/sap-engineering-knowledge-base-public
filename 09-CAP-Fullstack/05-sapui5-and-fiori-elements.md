---
id: SAP-CAP-UI5-FIORI-001
title: "SAPUI5 and SAP Fiori elements essentials for CAP and RAP developers"
domain: CAP
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-CAP-OVERVIEW-001
related_topics:
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-TOOLING-001
  - SAP-CAP-RAP-DECISION-001
  - SAP-RAP-ODATA-001
  - SAP-RAP-DRAFT-001
  - SAP-CDS-ANNOTATIONS-001
  - SAP-BTP-SERVICES-001
deployment_models:
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
  - BTP_ABAP_ENVIRONMENT
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "SAPUI5 / OpenUI5 1.x current (1.154 observed on npm 2026-12-15); OData V4"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 8
tags: [sapui5, openui5, fiori-elements, fiori, list-report, object-page, flexible-programming-model, building-blocks, ui-annotations, odata-v4, draft, manifest-json, html, css, javascript, mvc, xml-views, app-router, html5-repo]
aliases: [UI5, SAPUI5 basics, Fiori elements, List Report Object Page, Fiori annotations in CAP]
sources: [SRC-CAP-011, SRC-CAP-017, SRC-CAP-018, SRC-CAP-010, SRC-BTP-021, SRC-AI-014, SRC-AI-016]
---

# SAPUI5 and SAP Fiori elements essentials

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours |
| Market relevance | High - Fiori UIs are the default for S/4HANA and BTP apps |
| Future relevance | High; UI5 2.x is announced (SRC-CAP-018) and changes some APIs |
| Clean Core relevance | Indirect - Fiori elements on released or own services |
| Products and releases | SAPUI5 / OpenUI5 1.x (OpenUI5 `@openui5/sap.m` 1.154.0 observed, SRC-CAP-017), SAP Fiori elements for OData V4 |
| Deployment models | Any; on BTP via HTML5 repository and Work Zone; on S/4HANA via the Fiori launchpad |

> **Release note:** SAP has announced OpenUI5 2.x as a major version that
> removes deprecated APIs (SRC-CAP-018, read only from a search snippet). The
> timing for SAPUI5 2.x in S/4HANA and BTP was not confirmed in this research
> pass. Avoid deprecated APIs in new code so the move is easy.

## 1. Executive summary

**SAPUI5** is SAP's JavaScript UI framework (OpenUI5 is its open-source core).
**SAP Fiori elements** is a set of floor plans (List Report, Object Page,
Worklist, Overview Page, Analytical List Page, Form Entry Object Page) built on
UI5 that render a complete UI from **OData metadata and annotations**, with
little or no JavaScript.

For an ABAP or CAP developer the practical rule is:

> **Recommended practice:** Use **Fiori elements** first (annotations in RAP
> metadata extensions or CAP `annotate` files). Add **extensions** or the
> **flexible programming model** (building blocks) for gaps. Write a
> **freestyle UI5** app only when the floor plans truly do not fit.

The same Fiori elements knowledge applies to RAP and CAP: both deliver OData V4
with UI annotations and draft. RAP's side is covered in
[OData V4 and Fiori elements](../06-RAP/08-odata-v4-and-fiori-elements.md)
(SAP-RAP-ODATA-001).

## 2. Learning objectives

1. Explain UI5 architecture (MVC, XML views, controllers, models, manifest,
   component).
2. Build a Fiori elements List Report / Object Page on a CAP service with
   annotations.
3. Enable draft in CAP and explain the draft choreography.
4. Know the HTML, CSS and JavaScript basics needed to read and extend UI5 apps.
5. Deploy a UI to BTP with HTML5 repository and Work Zone.

## 3. Prerequisites

- [CAP overview](01-cap-overview.md) or RAP basics.
- [Annotations](../05-CDS/03-annotations.md) for the annotation concept.

## 4. Conceptual explanation

### 4.1 UI5 building blocks

| Concept | Meaning |
| --- | --- |
| Component and `manifest.json` | The app descriptor: data sources (OData service URL), models, routing, dependencies |
| Views (XML) | Declarative UI layout using controls (`sap.m.Table`, `sap.m.Input`, ...) |
| Controllers (JS/TS) | Event handlers for views |
| Models | Data binding: OData V4 model, JSON model, resource (i18n) model |
| Binding | Property, aggregation and element binding connect controls to model paths |
| Routing | URL hash to views/targets |
| Libraries | `sap.m` (responsive controls), `sap.f`, `sap.ui.table`, `sap.fe.*` (Fiori elements) |

### 4.2 Fiori elements

Fiori elements reads OData `$metadata` including annotations such as
`UI.LineItem` (table columns), `UI.SelectionFields` (filter bar), `UI.HeaderInfo`,
`UI.Facets` and `UI.FieldGroup` (object page sections), `UI.DataFieldForAction`
(action buttons), `Common.ValueList` (value helps), `Common.Text` (text
arrangement). In CAP you write them in CDS with `annotate` (SRC-CAP-011).

### 4.3 Draft

Draft lets users save incomplete work and locks the active document while it is
edited. In CAP: `@odata.draft.enabled` on the entity (or `@fiori.draft.enabled`
variants per capire) and CAP provides the draft tables, actions (edit, activate,
discard) and locking (SRC-CAP-011). In RAP: `with draft` in the behavior
definition (see [RAP draft](../06-RAP/04-draft-handling.md)). Validations in CAP
run on activation (save) of the draft.

### 4.4 Flexible programming model and extensions

Fiori elements apps can be extended with custom sections, columns and actions
(controller extensions), and building blocks (`sap.fe.macros`) can be used in
custom pages to reuse Fiori elements behaviour in freestyle layouts. SAP Fiori
tools offer guided editors for this (see
[Tooling](06-fiori-tools-and-sap-build-code.md)).

### 4.5 HTML, CSS and JavaScript fundamentals you need

| Area | What to know | Why |
| --- | --- | --- |
| HTML | Document structure, `<script>` bootstrapping, DOM basics | Read `index.html` and debug rendering |
| CSS | Selectors, box model, flex layout; UI5 theming and CSS classes (`sapUiSmallMargin`) | Small layout fixes without breaking themes |
| JavaScript | Modules (`sap.ui.define`), promises, `async`/`await`, closures, `this` binding, arrays and objects | Controllers, formatters, extensions |
| Browser tools | Network tab (OData requests), console, UI5 Inspector / Diagnostics (Ctrl+Alt+Shift+S) | Troubleshooting |
| TypeScript (optional) | Types for UI5 controls (UI5 supports TypeScript development) | Larger freestyle apps |

> **Expert judgment:** For Fiori elements on RAP or CAP you can be productive
> with modest JavaScript. Invest in deep UI5 skills only if you will build or
> maintain freestyle apps.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  ANN["CDS annotations<br/>(app/*.cds or DDLX)"] --> META["OData V4 $metadata<br/>+ annotations"]
  META --> FE["Fiori elements runtime<br/>(sap.fe templates)"]
  MAN["manifest.json<br/>(service URL, floor plan, routing)"] --> FE
  FE --> UI["List Report / Object Page"]
  UI -->|"OData V4 requests<br/>(batch, draft actions)"| SRV["CAP or RAP service"]
```

On BTP the app is served from the HTML5 Application Repository through the
managed app router of SAP Build Work Zone, which also routes OData requests to
the service destination (SRC-BTP-021).

## 6. Business use cases

- Buyer worklist of open commitments with filter bar and actions.
- Supplier object page with confirmation fields and notes.
- Store request entry with draft.

## 7. Technical use cases

- Value helps from code lists (`@cds.odata.valuelist` in CAP) or remote services.
- Side effects to refresh fields after changes.
- Custom action buttons bound to CAP actions.

## 8. Step-by-step implementation (CAP + Fiori elements)

1. Annotate the service in `app/<app>/annotations.cds` (Example 1).
2. During `cds watch`, open the generic Fiori preview link offered on the CAP
   index page to see a List Report immediately (SRC-CAP-011).
3. Generate a real app with SAP Fiori tools (Application Generator: List Report
   Page, OData V4, local CAP project) into `app/`.
4. Enable draft if users edit complex documents.
5. Add the UI to the MTA: `cds add html5-repo` and `cds add workzone` (or the
   approuter variant) (SRC-CAP-010).
6. Deploy and add the app to a Work Zone site.

## 9. Code examples

### Example 1: Fiori elements annotations in CAP

| Attribute | Value |
| --- | --- |
| SAP product | CAP with SAP Fiori elements for OData V4 |
| Target release | @sap/cds 10.x; SAPUI5 current |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | `CommitmentService` from 30-Code-Examples/cap/supplier-commitments |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Basic list and object page only |
| Verification | Illustrative or pseudocode |

```cds
using CommitmentService as service from '../../srv/commitment-service';

annotate service.Commitments with @(
  UI.HeaderInfo: {
    TypeName: 'Commitment', TypeNamePlural: 'Commitments',
    Title: { Value: purchaseOrder }, Description: { Value: purchaseOrderItem }
  },
  UI.SelectionFields: [ supplierId, status_code, requestedDate ],
  UI.LineItem: [
    { Value: purchaseOrder,     Label: 'Purchase Order' },
    { Value: supplierId,        Label: 'Supplier' },
    { Value: requestedQuantity, Label: 'Requested Qty' },
    { Value: confirmedQuantity, Label: 'Confirmed Qty' },
    { $Type: 'UI.DataFieldForAction', Action: 'CommitmentService.confirm', Label: 'Confirm' }
  ],
  UI.Facets: [ { $Type: 'UI.ReferenceFacet', Label: 'Commitment', Target: '@UI.FieldGroup#Main' } ],
  UI.FieldGroup #Main: { Data: [ { Value: requestedQuantity }, { Value: confirmedQuantity }, { Value: confirmedDate } ] }
);

annotate service.Commitments with @odata.draft.enabled;   // enable draft for editing
```

### Example 2: manifest.json excerpt for a List Report (OData V4)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Fiori elements for OData V4 |
| Target release | SAPUI5 current |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | Service URL `/commitments/` |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Generated by Fiori tools in practice; this is a reduced excerpt and not a complete descriptor |
| Verification | Illustrative or pseudocode |

```json
{
  "sap.app": {
    "id": "scm.commitments",
    "type": "application",
    "dataSources": {
      "mainService": { "uri": "/commitments/", "type": "OData", "settings": { "odataVersion": "4.0" } }
    }
  },
  "sap.ui5": {
    "models": { "": { "dataSource": "mainService", "settings": { "operationMode": "Server" } } },
    "routing": {
      "targets": {
        "CommitmentsList": {
          "type": "Component", "name": "sap.fe.templates.ListReport",
          "options": { "settings": { "contextPath": "/Commitments" } }
        }
      }
    }
  }
}
```

### Example 3: small freestyle XML view and controller

| Attribute | Value |
| --- | --- |
| SAP product | SAPUI5 / OpenUI5 |
| Target release | 1.x current |
| ABAP language version | Not applicable |
| Deployment model | Any |
| Required objects | OData V4 model bound to `/commitments/` |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Teaching example; no i18n, no error handling |
| Verification | Illustrative or pseudocode |

```xml
<mvc:View controllerName="scm.commitments.controller.Main"
          xmlns:mvc="sap.ui.core.mvc" xmlns="sap.m">
  <Table items="{ path: '/Commitments', parameters: { $select: 'purchaseOrder,supplierId,status_code' } }">
    <columns>
      <Column><Text text="Purchase Order"/></Column>
      <Column><Text text="Supplier"/></Column>
    </columns>
    <items>
      <ColumnListItem type="Navigation" press=".onPress">
        <Text text="{purchaseOrder}"/>
        <Text text="{supplierId}"/>
      </ColumnListItem>
    </items>
  </Table>
</mvc:View>
```

```javascript
sap.ui.define(["sap/ui/core/mvc/Controller", "sap/m/MessageToast"], (Controller, MessageToast) => {
  "use strict";
  return Controller.extend("scm.commitments.controller.Main", {
    onPress(oEvent) {
      const oContext = oEvent.getSource().getBindingContext();
      MessageToast.show(`Selected ${oContext.getProperty("purchaseOrder")}`);
    }
  });
});
```

## 10. Explanation of the code

- Example 1 is all a Fiori elements List Report needs for columns, filters,
  header and a section: no JavaScript.
- `UI.DataFieldForAction` with the bound action name shows a button that calls
  the CAP action `confirm`.
- Example 2 shows how the app is wired: data source, model, and the List Report
  template with its `contextPath`.
- Example 3 shows freestyle basics: binding a table to an entity set, a
  controller event, and the binding context.

## 11. Diagrams

See section 5.

## 12. Best practices

- Fiori elements first; annotations in separate files per app.
- Use i18n for all texts.
- Keep business logic in the service, not in the UI.
- Follow SAP Fiori design guidelines; use standard controls.
- Avoid deprecated UI5 APIs (prepares for UI5 2.x).

## 13. Common mistakes

| Mistake | Correction |
| --- | --- |
| Annotations in the wrong service name | `annotate <Service>.<Entity>` must match the served entity |
| Missing `@odata.draft.enabled` but expecting edit flow | Enable draft or use non-draft editing settings |
| Freestyle app for a simple worklist | Use a List Report |
| Large `$expand` in tables | Select only required fields |

## 14. Anti-patterns

- UI-side validation as the only validation.
- Copying generated manifest files between apps without understanding them.

## 15. Performance considerations

Use server-side operation mode and paging, `$select`, and avoid many expands;
check request counts in the browser network tab; `$batch` is used by the OData
V4 model by default.

## 16. Security considerations

Authorisation is enforced in the service, never only by hiding buttons. Use
`@restrict` (CAP) or RAP authorisation; the UI can use dynamic action
availability for usability only.

## 17. Testing strategies

OPA5 integration tests and QUnit for UI5 code; wdi5 for end-to-end tests;
Fiori elements test libraries for floor plans; manual exploratory tests with
different roles.

## 18. Debugging and troubleshooting

UI5 diagnostics (Ctrl+Alt+Shift+S), support assistant, network tab for OData
errors, `$metadata` inspection for annotations, Fiori tools annotation
language server for errors in CDS annotation files.

## 19. Alternatives and trade-offs

| Option | When |
| --- | --- |
| Fiori elements | Standard business apps (most cases) |
| Flexible programming model | Mostly standard with some custom areas |
| Freestyle UI5 | Highly specific interactions, dashboards, special devices |
| SAP Build Apps | Low-code, citizen developers |
| Non-UI5 frameworks | Only when design system and launchpad integration are not needed |

## 20. Real-world enterprise scenarios

The supplier commitments app uses a List Report for buyers and a separate
Worklist-style app for suppliers, both on the same CAP service with different
annotations and roles; both run in one Work Zone site with separate spaces.

## 21. Hands-on exercises

1. Add Example 1 to the CAP project and open the Fiori preview.
2. Add a value help for `status_code`.
3. Generate an app with Fiori tools and deploy it to a trial account.

## 22. Exercises with reference solutions

**Exercise A.** The confirm button is visible but greyed out. Why?

*Solution:* Bound actions need a selected row (or the object page context); also
check `@Core.OperationAvailable` or CAP authorisation that may disable it.

**Exercise B.** Where do RAP and CAP put UI annotations?

*Solution:* RAP: metadata extensions (DDLX) of projection views; CAP:
`annotate` statements in `.cds` files, usually under `app/`.

## 23. Interview questions and answers

1. **What is Fiori elements?** Template-based UI floor plans driven by OData
   metadata and annotations.
2. **What is `manifest.json`?** The UI5 app descriptor with data sources, models
   and routing.
3. **How do you add a column?** Add a `UI.LineItem` entry for the field.
4. **How is draft enabled in CAP?** `@odata.draft.enabled` on the entity
   (SRC-CAP-011).
5. **When freestyle UI5?** When floor plans and building blocks cannot meet the
   interaction requirements.
6. **What is OpenUI5?** The open-source core of SAPUI5.
7. **How is a UI deployed on BTP?** HTML5 Application Repository plus app router
   (managed by Work Zone or standalone) (SRC-BTP-021).

## 24. Mastery checklist

- [ ] I can build a List Report and Object Page with annotations only.
- [ ] I can read a manifest and a simple XML view and controller.
- [ ] I can enable draft and explain validations on activation.
- [ ] I can deploy a UI to Work Zone.

## 25. Related topics

- [CAP overview](01-cap-overview.md) (SAP-CAP-OVERVIEW-001)
- [Fiori tools and SAP Build Code](06-fiori-tools-and-sap-build-code.md) (SAP-CAP-TOOLING-001)
- [CAP vs RAP decision](07-cap-vs-rap-decision.md) (SAP-CAP-RAP-DECISION-001)
- [RAP OData V4 and Fiori elements](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)
- [RAP draft](../06-RAP/04-draft-handling.md) (SAP-RAP-DRAFT-001)
- [CDS annotations](../05-CDS/03-annotations.md) (SAP-CDS-ANNOTATIONS-001)
- [Core developer services](../08-BTP/05-btp-core-developer-services.md) (SAP-BTP-SERVICES-001)

## 26. Official documentation and references

SRC-CAP-011 (Serving Fiori UIs), SRC-CAP-010, SRC-CAP-017, SRC-CAP-018,
SRC-BTP-021, SRC-AI-014 and SRC-AI-016 (AI-assisted Fiori development).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-high. CAP-side Fiori statements checked in SRC-CAP-011;
  general UI5 knowledge not re-verified against the current UI5 SDK in this
  pass.
- Not verified: manifest excerpt completeness; UI5 2.x timeline; current list
  of Fiori elements floor plans for OData V4.
