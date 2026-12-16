---
id: SAP-RAP-ODATA-001
title: Services, OData V4 and SAP Fiori elements for RAP
domain: RAP
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-RAP-MANAGED-001
  - SAP-CDS-ANNOTATIONS-001
related_topics:
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-MANAGED-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-DRAFT-001
  - SAP-RAP-EVENTS-001
  - SAP-RAP-PROJECTS-001
  - SAP-RAP-TESTING-001
  - SAP-RAP-EML-001
  - SAP-RAP-UNMANAGED-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CAP-UI5-FIORI-001
  - SAP-INT-OVERVIEW-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-DATA-SAC-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "OData V4 service bindings for RAP: requires_verification per on-premise release; this module assumes S/4HANA 2022+ or BTP ABAP environment"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 8
tags: [rap, odata, odata-v4, odata-v2, service-definition, service-binding, fiori-elements, ui-annotations, metadata-extension, list-report, object-page, value-help, web-api]
aliases: [RAP service binding, RAP OData V4, Fiori elements preview, UI annotations, metadata extension]
sources: [SRC-RAP-006, SRC-RAP-007, SRC-RAP-001, SRC-RAP-018, SRC-RAP-019, SRC-RAP-016]
---

# Services, OData V4 and SAP Fiori elements for RAP

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - every RAP project ends in a service binding; Fiori elements is SAP's default UI technology for transactional apps. |
| Future relevance | High - OData V4 is SAP's recommended protocol for RAP services (SRC-RAP-006). |
| Clean Core relevance | Level A - services and annotations are part of the ABAP Cloud model. |
| Products and releases | S/4HANA 2022+, S/4HANA Cloud Public Edition, BTP ABAP environment |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

A RAP business object becomes usable from outside ABAP through a
**business service**: a **service definition** lists the projection
entities to expose, and a **service binding** binds that definition to a
protocol and a purpose (SRC-RAP-006):

| Binding type | Protocol | Purpose |
| --- | --- | --- |
| OData V4 - UI | OData V4 | Fiori elements and other UIs |
| OData V4 - Web API | OData V4 | APIs for other systems (no UI-specific metadata) |
| OData V2 - UI / Web API | OData V2 | Compatibility with older consumers |
| InA - UI | InA | Analytical queries (for example SAP Analytics Cloud) |
| SQL - Web API | SQL | SQL access by external tools |

> **SAP official:** SAP Help recommends using OData V4 wherever possible
> (SRC-RAP-006).

**SAP Fiori elements** generates list report and object page apps from
OData metadata plus **UI annotations**. In RAP, UI annotations live in
**metadata extensions** on the projection views, so the base BO stays free
of UI concerns. ADT can preview a Fiori elements app directly from the
service binding; a deployable app is generated with SAP Fiori tools in SAP
Business Application Studio (BAS) or Visual Studio Code.

This module covers service definition and binding (including V2 versus V4,
UI versus Web API, publishing and on-premise specifics), the essential UI
annotations for list report and object page, actions and side effects in
the UI, value helps, and the tooling split between ADT and BAS/VS Code.

## 2. Learning objectives

After this module you can:

- Write a service definition and create, publish and test service bindings.
- Decide between OData V4 and V2 and between UI and Web API bindings.
- Annotate projection views with metadata extensions for a list report and
  object page, including facets, actions, value helps and text.
- Explain how feature control, side effects and messages appear in the UI.
- Preview the app in ADT and describe how to generate and deploy a Fiori
  elements app with SAP Fiori tools.
- Handle versioning of services.

## 3. Prerequisites

- [SAP-RAP-MANAGED-001](02-managed-business-objects.md) - projections.
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md) - actions, feature
  control, side effects.
- [SAP-CDS-ANNOTATIONS-001](../05-CDS/03-annotations.md) - CDS annotation basics.
- Basic OData knowledge (entity sets, `$metadata`, `$batch`, ETags).

## 4. Conceptual explanation

### 4.1 Service definition

A service definition is a short CDS source that exposes projection entities
under external names:

```
define service ZUI_PRA_REQUEST {
  expose ZC_PRA_Request as Request;
  expose ZC_PRA_Item    as Item;
}
```

Expose every entity the UI needs, including value help views. Different
consumers get different service definitions on the same BO - for example
`ZUI_PRA_REQUEST` for the requester app and `ZAPI_PRA_REQUEST` for a Web
API that exposes interface-layer projections.

### 4.2 Service binding

The binding chooses protocol and purpose. Key facts from SAP Help
(SRC-RAP-006):

- After creating a binding you **publish** it; on-premise this registers
  the service in SAP Gateway. The service URL of an OData V4 binding follows
  the pattern `/sap/opu/odata4/...`; for V2 `/sap/opu/odata/sap/<binding>`
  - check the URL that ADT shows after publishing.
- A binding can have several **service versions**: you add service
  definitions as new versions to the same binding.
- **Feature control** information is exposed only for UI bindings.
- **Value help, side effects and PDF export** are available only with
  OData V4.
- The Fiori elements **preview** exists only for UI bindings.

> **Recommended practice:** A service that other teams or systems rely on
> should be released with a release contract. Release contracts (C1 for
> system-internal use, C2 for remote API use) are explained in
> [SAP-CLOUD-RELEASED-APIS-001](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md).
> Which binding types accept which contract was not checked for this module.

> **Technical restriction:** On-premise, the service binding cannot be
> transported together with its generated Gateway artifacts. You transport
> the binding, then publish it in each system (SAP Help describes using the
> Gateway tools for V2 and the service development tools for V4 to manage
> publication) (SRC-RAP-006). Plan this step into your deployment checklist.

### 4.3 OData V4 versus V2

| Aspect | OData V4 | OData V2 |
| --- | --- | --- |
| SAP recommendation | Preferred (SRC-RAP-006) | Compatibility |
| Side effects | Yes | No (SRC-RAP-006) |
| Value help from annotations | Yes | Limited (SRC-RAP-006) |
| Fiori elements floorplans | Current Fiori elements for OData V4 | Older Fiori elements for OData V2 |
| Typical consumers | New Fiori apps, modern clients | Existing apps, older middleware |

> **Expert judgment:** Choose V2 only when a consumer requires it (for
> example an integration platform adapter that supports only V2, or an
> existing V2 Fiori app you extend). The same BO can be exposed through V2
> and V4 at the same time (SRC-RAP-001).

### 4.4 UI versus Web API

A **UI** binding contains UI-specific metadata (annotations, feature
control). A **Web API** binding is for system-to-system use: no UI
annotations, typically consumed with technical users through communication
arrangements (cloud) or Gateway service activation (on-premise). Use a
separate projection and service definition for APIs so UI changes never
break API consumers.

### 4.5 Fiori elements floorplans

| Floorplan | Annotations that drive it |
| --- | --- |
| List report (search, filter bar, table) | `@UI.lineItem`, `@UI.selectionField`, `@UI.presentationVariant`, `@Search.searchable` |
| Object page (header, sections, tables) | `@UI.headerInfo`, `@UI.facet`, `@UI.identification`, `@UI.fieldGroup`, `@UI.lineItem` on child entities |
| Actions | `@UI.lineItem` / `@UI.identification` entries with `type: #FOR_ACTION, dataAction: '<action>'` |

### 4.6 Metadata extensions and layers

A projection view annotated with `@Metadata.allowExtensions: true` can have
**metadata extensions** (`annotate entity ... with { ... }`). Metadata
extensions carry a layer (`#CORE`, `#LOCALIZATION`, `#INDUSTRY`, `#PARTNER`,
`#CUSTOMER`); higher layers override lower ones. Custom apps use
`#CUSTOMER`.

> **Recommended practice:** Keep UI annotations in metadata extensions,
> semantic annotations (`@Semantics`, `@ObjectModel.text.element`,
> `@Consumption.valueHelpDefinition`) in the projection view, and nothing
> UI-related in the base BO.

### 4.7 How behavior shows up in the UI

| Behavior | UI effect |
| --- | --- |
| `use create/update/delete` | Create, Edit, Delete buttons |
| `field ( readonly / mandatory )` | Read-only fields, mandatory markers |
| Instance feature control | Buttons enabled/disabled, fields editable/read-only per instance |
| Actions with `#FOR_ACTION` | Buttons in table toolbar or object page header |
| Action parameters (abstract entity) | Parameter dialog |
| Messages in `reported` | Message popover; field highlighting with `%element` |
| Draft | Edit/Save/Discard flow, "Draft" indicator, Resume dialog |
| Side effects | Partial refresh after changes (OData V4) |

## 5. Internal working and architecture

### 5.1 Request path

```mermaid
sequenceDiagram
  participant B as Browser (Fiori elements V4)
  participant GW as ICF / SAP Gateway (OData V4)
  participant SB as Service binding ZUI_PRA_REQUEST_O4
  participant P as Projection ZC_ + projection BDEF
  participant BO as Base BO ZR_ + behavior pool
  B->>GW: GET $metadata
  GW->>SB: metadata from CDS + annotations + BDEF
  SB-->>B: entity types, actions, annotations
  B->>GW: GET Request?$filter=...&$top=30
  GW->>P: query on projection (DCL applied)
  P-->>B: rows + ETags + feature control
  B->>GW: POST $batch (draft PATCH, action)
  GW->>P: projection behavior
  P->>BO: base behavior (handlers, save)
  BO-->>B: data, messages, side-effect targets
```

### 5.2 Tooling split

| Task | Tool |
| --- | --- |
| CDS, BDEF, behavior pool, service definition and binding, metadata extensions | ADT (Eclipse or VS Code) |
| Quick preview of a Fiori elements app | ADT service binding editor - Preview |
| Generate a deployable Fiori elements app (manifest, i18n, adaptations) | SAP Fiori tools - in SAP Business Application Studio or VS Code |
| Deploy the UI app | Fiori tools deployment to the ABAP repository (on-premise / Private Cloud) or to the BTP ABAP environment |
| Launchpad tile | On-premise: Fiori launchpad content (catalogs, groups/spaces); cloud: IAM app and business catalog |

> **Expert judgment:** For a backend-focused ABAP developer, ADT preview is
> enough during development. Production apps should be generated with SAP
> Fiori tools so that the manifest, translations and flexible programming
> model extensions are under version control. The exact deployment steps
> differ by product and have not been walked through for this module.

## 6. Business use cases

- Requester and approver apps on the same BO with different services.
- Mass maintenance list reports with inline actions.
- Web APIs for third-party portals (supplier portal, e-commerce) on the same
  BO as the internal app.

## 7. Technical use cases

- Versioned APIs (service versions in one binding).
- V2 bindings for legacy consumers alongside V4 for new apps.
- InA bindings for analytical queries on the same data model (outside the
  transactional scope of this module).

## 8. Step-by-step implementation

1. Annotate the projection views: `@Metadata.allowExtensions: true`,
   `@Search.searchable: true`, search elements, semantic key
   ([`zc_pra_request.asddls`](../30-Code-Examples/rap/zc_pra_request.asddls)).
2. Create the metadata extension with header info, facets, line items,
   identification, selection fields and action buttons
   ([`zc_pra_request.asddlxs`](../30-Code-Examples/rap/zc_pra_request.asddlxs)).
3. Create the item metadata extension (line items for the object page
   table, identification for the item object page).
4. Create the service definition `ZUI_PRA_REQUEST`.
5. Create the service binding `ZUI_PRA_REQUEST_O4`, type OData V4 - UI.
6. Publish (local service endpoint).
7. Select the root entity set and click *Preview*.
8. Test: create (draft), add items, observe side effects on the total,
   save, submit, approve as a second user.
9. For production: generate the app with SAP Fiori tools from the service,
   deploy it, create launchpad content.
10. For an API: create projection `ZA_PRA_Request` (or an interface
    projection), service definition `ZAPI_PRA_REQUEST`, binding OData V4 -
    Web API.

## 9. Code examples

### 9.1 Service definition

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | `ZC_PRA_Request`, `ZC_PRA_Item` |
| Required released APIs | Value help view, if exposed (see 9.3) |
| Clean Core | Level A |
| Known limitations | None |
| Verification | Illustrative or pseudocode |

```abap
@EndUserText.label: 'PRA - requester UI service'
define service ZUI_PRA_REQUEST {
  expose ZC_PRA_Request as Request;
  expose ZC_PRA_Item    as Item;
}
```

### 9.2 Metadata extension (excerpt)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | `ZC_PRA_Request` with `@Metadata.allowExtensions: true` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Annotation names follow common SAP usage; check the UI annotation reference of your release. Full file linked. |
| Verification | Illustrative or pseudocode |

```abap
@Metadata.layer: #CUSTOMER
@UI: {
  headerInfo: { typeName: 'Requisition', typeNamePlural: 'Requisitions',
                title: { type: #STANDARD, value: 'RequestID' },
                description: { type: #STANDARD, value: 'Description' } }
}
annotate entity ZC_PRA_Request with
{
  @UI.facet: [
    { id: 'General', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE,
      label: 'General Information', position: 10 },
    { id: 'Items', purpose: #STANDARD, type: #LINEITEM_REFERENCE,
      label: 'Items', position: 20, targetElement: '_Item' } ]

  @UI: { lineItem: [ { position: 10, importance: #HIGH } ],
         identification: [ { position: 10 } ],
         selectionField: [ { position: 10 } ] }
  RequestID;

  @UI: { lineItem: [ { position: 50, importance: #HIGH },
                     { type: #FOR_ACTION, dataAction: 'approve', label: 'Approve' },
                     { type: #FOR_ACTION, dataAction: 'reject',  label: 'Reject' } ],
         identification: [ { position: 50 },
                           { type: #FOR_ACTION, dataAction: 'submit', label: 'Submit' } ] }
  OverallStatus;
}
```

Full file: [`zc_pra_request.asddlxs`](../30-Code-Examples/rap/zc_pra_request.asddlxs).

### 9.3 Value help and text in the projection

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | Released company code value help view (name assumed `I_CompanyCodeStdVH`), association `_CompanyCode` to `I_CompanyCode` |
| Required released APIs | `I_CompanyCodeStdVH`, `I_CompanyCode` - release state and names to be confirmed |
| Clean Core | Level A |
| Known limitations | Not part of the example files; view names unverified. Expose the value help view in the service definition. |
| Verification | Requires target-system verification |

```abap
define root view entity ZC_PRA_Request
  provider contract transactional_query
  as projection on ZR_PRA_Request
{
  ...
  @Consumption.valueHelpDefinition: [ { entity: { name: 'I_CompanyCodeStdVH',
                                                  element: 'CompanyCode' } } ]
  @ObjectModel.text.element: [ 'CompanyCodeName' ]
  @UI.textArrangement: #TEXT_FIRST
  CompanyCode,
  _CompanyCode.CompanyCodeName as CompanyCodeName,
  ...
}
```

### 9.4 Status with criticality (virtual or calculated field)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2022+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, BTP ABAP environment |
| Required objects | `ZC_PRA_Request` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Calculated with a CASE in the projection; criticality values 1 (red), 2 (yellow), 3 (green) as commonly used. |
| Verification | Illustrative or pseudocode |

```abap
  case OverallStatus
    when 'A' then 3
    when 'R' then 1
    when 'S' then 2
    else 0
  end as StatusCriticality,

  @UI.lineItem: [ { position: 50, criticality: 'StatusCriticality' } ]
  OverallStatus,
```

## 10. Explanation of the code

- **9.1**: external names (`Request`, `Item`) become entity set names in
  OData. Choose stable, English names; they are part of the API.
- **9.2**: `headerInfo` builds the object page title; `facet` defines
  sections (identification reference for the header fields, line item
  reference for the item table through `targetElement: '_Item'`);
  `lineItem` and `identification` with `#FOR_ACTION` create buttons for
  actions. The `dataAction` must match the action name in the projection
  BDEF.
- **9.3**: `@Consumption.valueHelpDefinition` gives a value help dialog;
  `@ObjectModel.text.element` pairs a code with its text; with OData V4 the
  value help comes from the annotation (SRC-RAP-006).
- **9.4**: criticality colours the status; the field could also be a virtual
  element in the base BO if several projections need it.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  BO[Base BO ZR_PRA_Request] --> P1[Projection ZC_PRA_Request + MDE]
  BO --> P2[Projection ZA_PRA_Request API]
  P1 --> SD1[Service definition ZUI_PRA_REQUEST]
  P2 --> SD2[Service definition ZAPI_PRA_REQUEST]
  SD1 --> SB1[Binding ZUI_PRA_REQUEST_O4 - OData V4 UI]
  SD1 --> SB1b[Binding ZUI_PRA_REQUEST_O2 - OData V2 UI optional]
  SD2 --> SB2[Binding ZAPI_PRA_REQUEST_O4 - OData V4 Web API]
  SB1 --> FE[Fiori elements list report / object page]
  SB2 --> EXT[External system]
```

## 12. Best practices

- OData V4 for new services (SRC-RAP-006).
- Separate UI and API projections and service definitions.
- All UI annotations in metadata extensions with `#CUSTOMER` layer.
- Use `@ObjectModel.semanticKey` so that Fiori shows the readable ID rather
  than the UUID.
- Hide technical fields (`@UI.hidden: true`): UUIDs, ETag fields.
- Name bindings with a protocol suffix (`_O4`, `_O2`).
- Version APIs with service versions instead of changing published
  contracts.

## 13. Common mistakes

- Action button missing: `dataAction` name typo, action not in the
  projection BDEF, or feature control disables it.
- Value help not working in V2 as expected - check the V2/V4 comparison.
- Exposing base (`ZR_`) entities directly in the service definition: no
  projection BDEF, no service-specific behavior control.
- Forgetting to publish the binding after transport on-premise.
- Annotating the base BO with UI annotations - every projection inherits
  them.

## 14. Anti-patterns

- **One service for everything** (UI, API, analytics) - changes for one
  consumer break others.
- **Logic in the UI** (freestyle UI5 code to compute what the BO should
  compute) - API consumers miss it.
- **Annotation copy-paste** across apps instead of reusable metadata
  extensions on a shared projection.

## 15. Performance considerations

- List reports query the projection with `$top`, `$filter`, `$orderby`;
  make sure CDS views can push filters to the database (no calculated
  fields in frequent filters without care).
- `$expand` of large item tables on the list report is expensive; show
  items on the object page.
- Search with `@Search.fuzzinessThreshold` costs more than exact search; use
  it on few fields.
- Side effects in V4 reduce reload volume compared to full refresh.

## 16. Security considerations

- On-premise: the published service must be assigned to users through
  roles (start authorization for the service, for example authorization
  object `S_SERVICE`) in addition to the BO's own checks.
- Cloud: business catalogs and IAM apps grant access; communication
  arrangements govern Web API access.
- Web APIs: technical users with minimum authorizations; DCL and
  authorization control still apply.

## 17. Testing strategies

- Preview in ADT after every behavior change.
- Test `$metadata` for expected entity sets, actions and annotations.
- Use the browser developer tools to inspect `$batch` requests and
  responses, ETag headers and messages.
- API tests with an HTTP client against the Web API binding.
- Automated UI tests are possible with OPA5 / wdi5 in the generated Fiori
  app (outside the scope of this module).

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| 403 on service call (on-premise) | Service start authorization; Gateway service activation |
| 412 Precondition Failed | ETag mismatch - concurrent change, or ETag field not updated |
| Field not shown | `@UI.lineItem` / `identification` missing; field not in projection |
| Fields not refreshed after change | Missing side effect (V4) |
| Preview button missing | Binding is Web API, not UI |

## 19. Alternatives and trade-offs

| Option | Pros | Cons |
| --- | --- | --- |
| Fiori elements | Fast, consistent, SAP-maintained floorplans, draft support | Less layout freedom |
| Fiori elements + flexible programming model | Custom sections and controls inside elements apps | More frontend skills |
| Freestyle SAPUI5 | Full freedom | Much more code, must implement draft handling patterns |
| OData V2 | Older consumers | No side effects, limited value help (SRC-RAP-006) |

## 20. Real-world enterprise scenarios

- **PRA**: requester app (create, submit), approver app (approve/reject
  only), Web API for a procurement portal - one BO, three projections.
- **Article enrichment**: object page with many sections (basic data,
  marketing texts, variant attributes) and a completeness indicator with
  criticality.
- **Exception cockpit**: list report with criticality, mass actions on
  selected rows, and an OData V4 Web API for the planning tool.

## 21. Hands-on exercises

1. Create the service definition and an OData V4 UI binding for the PRA BO
   and preview it.
2. Add a second binding of type OData V2 - UI on the same service
   definition and compare `$metadata`.
3. Add a field group "Approval" with Approver and ApprovalComment as an
   object page section.
4. Create a Web API projection and binding that exposes only read and the
   `approve` action.

## 22. Exercises with reference solutions

**Exercise 1.** Why does the approve button not appear although the
action is implemented?

*Solution.* Check in order: action in the projection BDEF (`use action
approve`), `#FOR_ACTION` annotation with the exact `dataAction` name,
feature control result, authorization result.

**Exercise 2.** A partner's middleware supports only OData V2. Do you build
a second BO?

*Solution.* No. Create an OData V2 binding (Web API) for an API service
definition on the same BO; the same BO can be exposed through V2 and V4
(SRC-RAP-001, SRC-RAP-006).

**Exercise 3.** Which binding properties prevent a Fiori preview?

*Solution.* Web API bindings have no preview; only UI bindings do
(SRC-RAP-006).

## 23. Interview questions and answers

1. **Service definition versus service binding?**
   The definition lists exposed entities; the binding chooses protocol (V2,
   V4, InA, SQL) and purpose (UI, Web API) and is published.
2. **Why OData V4?**
   SAP's recommendation; supports side effects and annotation-based value
   help (SRC-RAP-006).
3. **Where should UI annotations go?**
   Metadata extensions on projection views.
4. **What does `#FOR_ACTION` do?**
   Renders an action button bound to a BO action via `dataAction`.
5. **How does instance feature control appear in Fiori?**
   Buttons and fields are enabled, disabled or read-only per instance; only
   in UI bindings.
6. **What is special about transporting service bindings on-premise?**
   The generated artifacts are not transported with the binding; publish in
   each system (SRC-RAP-006).
7. **How do you version a service?**
   Add a new service definition as a new version in the binding.
8. **UI binding versus Web API binding?**
   UI bindings include UI-specific metadata and preview; Web API bindings
   are for system integration.
9. **What drives the object page sections?**
   `@UI.facet` entries (identification references, field groups, line item
   references to compositions).
10. **What is the role of BAS or VS Code with Fiori tools?**
    Generating, adapting and deploying the actual Fiori app; ADT is for
    backend artefacts and quick preview.

## 24. Mastery checklist

- [ ] I can create, publish and preview an OData V4 UI service.
- [ ] I can explain V2 versus V4 and UI versus Web API.
- [ ] I can build a list report and object page with metadata extensions.
- [ ] I know how behavior (feature control, actions, messages, draft, side effects) appears in the UI.
- [ ] I can plan service versioning and on-premise publishing.

## 25. Related topics

- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md)
- [SAP-RAP-MANAGED-001](02-managed-business-objects.md)
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md)
- [SAP-RAP-DRAFT-001](04-draft-handling.md)
- [SAP-RAP-EVENTS-001](07-business-events.md)
- [SAP-RAP-PROJECTS-001](09-rap-enterprise-projects.md)
- [SAP-RAP-TESTING-001](10-rap-testing.md)
- [SAP-RAP-EML-001](05-eml.md)
- [SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md)
- [SAP-CLOUD-RELEASED-APIS-001](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)

## 26. Official documentation and references

- SRC-RAP-006 - SAP Help, Service Binding (types, V2/V4 comparison, publishing, on-premise transport).
- SRC-RAP-007 - SAP Help, Side Effects.
- SRC-RAP-001 - SAP Help, RAP overview.
- SRC-RAP-018, SRC-RAP-019 - RAP100 and RAP110 workshops (UI annotations in practice).
- SRC-RAP-016 - ABAP cheat sheet, RAP BDL.

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | High for service binding facts (SAP Help read in full); medium for UI annotation details (common usage, not checked against the annotation reference in this session) |
| Verified against | SRC-RAP-006, SRC-RAP-007, SRC-RAP-001 |
| Not verified | Exact UI annotation syntax and value help view names; OData V4 URL pattern per release; Fiori tools deployment steps; minimum on-premise release for OData V4 RAP bindings. No code was executed. |
