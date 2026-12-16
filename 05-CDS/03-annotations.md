---
id: SAP-CDS-ANNOTATIONS-001
title: CDS annotations and metadata extensions
domain: CDS
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-CDS-VIEW-ENTITIES-001
related_topics:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ASSOCIATIONS-001
  - SAP-CDS-DCL-001
  - SAP-CDS-ANALYTICS-001
  - SAP-CDS-CDC-001
  - SAP-CDS-VDM-001
  - SAP-CAP-CDS-VS-ABAP-CDS-001
  - SAP-CAP-UI5-FIORI-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Metadata extensions since ABAP 7.51; view entity annotation set as documented for 8.16"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 8
tags: [cds, annotations, metadata-extension, ui-annotations, objectmodel, semantics, search, analytics, consumption, fiori-elements]
aliases: [CDS annotation, metadata extension, MDE, annotate entity, UI annotations, ObjectModel annotations]
sources: [SRC-CDS-001, SRC-CDS-002, SRC-CDS-007, SRC-CDS-008, SRC-CDS-012, SRC-CDS-013]
---

# CDS annotations and metadata extensions

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours (at 10 h/week: about 1 week) |
| Market relevance | High - Fiori elements, RAP, analytics and extraction are all driven by annotations |
| Future relevance | High - SAP keeps adding framework annotations; expect new ones each release |
| Clean Core relevance | Context dependent - annotations on custom views are Level A; metadata extensions of SAP views depend on release state |
| Products and releases | All CDS releases; metadata extensions from 7.51 |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

A CDS annotation adds metadata to an entity, element, parameter or association. Some annotations change
how the ABAP runtime builds or checks the object (ABAP annotations such as `@AbapCatalog` or
`@AccessControl`). Most are framework-specific: they mean nothing to the database but tell a consumer such
as Fiori elements, the analytic engine, enterprise search or the extraction framework what to do.

At your level, three things matter more than memorizing names:

1. **Who evaluates an annotation.** The ABAP runtime, the OData exposure, the analytic manager or an
   extractor. If no consumer reads it, it does nothing.
2. **Where it lives.** In the DDL source, propagated from a lower view, or in a metadata extension
   (`annotate entity`) with a layer.
3. **Which annotations are stable contracts.** Annotations like `@Analytics.dataExtraction.*` and
   `@ObjectModel.*` define behaviour that consumers depend on; changing them breaks extractions or apps.

> **Recommended practice:** Keep technical and semantic annotations (`@ObjectModel`, `@Semantics`,
> `@Analytics`, `@AccessControl`) in the DDL source, and put UI annotations in a metadata extension.

## 2. Learning objectives

1. Classify annotations as ABAP annotations or framework-specific annotations and name the consumer.
2. Use core, ObjectModel, Semantics, Search, UI, Consumption and Analytics annotations correctly.
3. Write metadata extensions with layers and explain the layer priority.
4. Explain annotation propagation and how `@Metadata.ignorePropagatedAnnotations` controls it.
5. Find the annotation reference for your release and verify an annotation before using it.

## 3. Prerequisites

- [CDS view entities](01-cds-view-entities.md).
- Basic Fiori elements concepts (list report, object page) help for the UI part.

## 4. Conceptual explanation

### 4.1 Syntax

```text
@Domain.subDomain.property: value
@Domain: { property1: value, property2: value }
@Domain.arrayProperty: [ { a: 1 }, { a: 2 } ]
```

Values are literals, enumerations (`#CHECK`), booleans, arrays or structures. Element annotations are
placed before the element. CDS DDL also has a postfix form with `@<` after the element; the prefix form
is the usual style.

### 4.2 Kinds of annotations

| Kind | Evaluated by | Examples |
| --- | --- | --- |
| ABAP annotations | ABAP runtime and syntax check | `@AbapCatalog.*`, `@AccessControl.authorizationCheck`, `@ClientHandling.*` (not in view entities), `@Environment.*`, `@Metadata.*`, `@EndUserText.*` |
| Framework-specific | The named framework | `@UI.*`, `@Consumption.*`, `@Search.*`, `@Analytics.*`, `@AnalyticsDetails.*`, `@ObjectModel.*` (partly), `@Semantics.*`, `@OData.*`, `@VDM.*` |

The keyword documentation lists which annotations view entities accept (SRC-CDS-001). Some DDIC-based view
annotations are not allowed in view entities: client handling, `compareFilter`, `@AbapCatalog.dbHints`
(use `@Consumption.dbHints` instead) and `@AbapCatalog.sqlViewName`.

### 4.3 Core entity annotations you will use in every view

| Annotation | Purpose |
| --- | --- |
| `@EndUserText.label` | Short description, also used as UI label |
| `@AccessControl.authorizationCheck` | `#CHECK`, `#NOT_REQUIRED`, `#NOT_ALLOWED`, `#MANDATORY`, `#PRIVILEGED_ONLY` |
| `@Metadata.allowExtensions` | Allows metadata extensions for this entity |
| `@Metadata.ignorePropagatedAnnotations` | Stops inheriting element annotations from data sources |
| `@ObjectModel.usageType.serviceQuality` | Expected load profile (`#A` to `#D`, `#X`, `#P`) |
| `@ObjectModel.usageType.sizeCategory` | Expected data volume (`#S` to `#XXL`) |
| `@ObjectModel.usageType.dataClass` | `#MASTER`, `#TRANSACTIONAL`, `#CUSTOMIZING`, `#ORGANIZATIONAL`, `#META`, `#MIXED` |
| `@VDM.viewType` | `#BASIC`, `#COMPOSITE`, `#CONSUMPTION` (and others) in VDM-style models |

### 4.4 Semantics annotations

| Annotation | Meaning |
| --- | --- |
| `@Semantics.amount.currencyCode: 'Field'` | Amount field and its currency reference (required for CURR in view entities) |
| `@Semantics.quantity.unitOfMeasure: 'Field'` | Quantity field and its unit (required for QUAN) |
| `@Semantics.currencyCode: true` / `@Semantics.unitOfMeasure: true` | Marks the reference field |
| `@Semantics.text: true` | Text element |
| `@Semantics.language: true` | Language element |
| `@Semantics.businessDate.from` / `.to` | Validity interval |
| `@Semantics.systemDateTime.lastChangedAt`, `@Semantics.user.createdBy` | Administrative fields (used by RAP for ETags and admin data) |

### 4.5 ObjectModel annotations

| Annotation | Meaning |
| --- | --- |
| `@ObjectModel.representativeKey` | The key element that represents the entity (for example the article in a text view) |
| `@ObjectModel.text.element` / `.text.association` | Which element or association provides the text |
| `@ObjectModel.foreignKey.association` | Which association is the foreign key relation of an element |
| `@ObjectModel.dataCategory` | `#TEXT`, `#HIERARCHY`, `#VALUE_HELP` |
| `@ObjectModel.query.implementedBy` | Query class of a custom entity |
| `@ObjectModel.virtualElementCalculatedBy` | ABAP class for a virtual element in a projection |
| `@ObjectModel.semanticKey` | Human-readable key of a RAP entity |

> **Unverified:** Newer ObjectModel annotations such as `@ObjectModel.supportedCapabilities` and
> `@ObjectModel.modelingPattern` appear in recent SAP-delivered views. Their allowed values were not
> checked for this module; look them up in the annotation reference of your release.

### 4.6 Search annotations

| Annotation | Meaning |
| --- | --- |
| `@Search.searchable: true` | Entity supports free-text search (entity level) |
| `@Search.defaultSearchElement: true` | Element is searched by default |
| `@Search.fuzzinessThreshold: 0.8` | Fuzzy match threshold (0 to 1) |
| `@Search.ranking: #HIGH` | Weight of the element in ranking |

### 4.7 UI and Consumption annotations

UI annotations (`@UI.headerInfo`, `@UI.lineItem`, `@UI.selectionField`, `@UI.identification`,
`@UI.facet`, `@UI.fieldGroup`, `@UI.hidden`) drive Fiori elements. Consumption annotations describe how a
consumer should use an element: `@Consumption.valueHelpDefinition`, `@Consumption.filter.*`,
`@Consumption.semanticObject`, `@Consumption.hidden`, `@Consumption.defaultValue`.

### 4.8 Analytics annotations

`@Analytics.dataCategory` (`#DIMENSION`, `#FACT`, `#CUBE`, `#AGGREGATIONLEVEL`),
`@Analytics.dataExtraction.*` for extraction and delta, `@Analytics.query` for the older query views,
`@Aggregation.default` for measures, `@AnalyticsDetails.query.*` for queries. They are covered in
[extraction and CDC](06-cds-extraction-and-cdc.md) and [analytical models](07-analytical-cds-models.md).
The reference is the help page *Analytics Annotations* (SRC-CDS-008).

### 4.9 Metadata extensions

A metadata extension (DDLX object) is a separate source that adds annotations to an entity:

```text
@Metadata.layer: #CUSTOMER
annotate entity ZC_PurOrdItemEx with
{
  @UI.lineItem: [ { position: 10 } ] PurchaseOrder;
}
```

Rules:

- The entity must have `@Metadata.allowExtensions: true`.
- Each extension has a layer: `#CORE`, `#LOCALIZATION`, `#INDUSTRY`, `#PARTNER`, `#CUSTOMER`. For the
  same annotation, the higher layer wins (customer is highest).
- Metadata extensions add framework-specific metadata. ABAP annotations that change the runtime object
  (for example `@AbapCatalog`, `@AccessControl`) cannot be set there.
- They do not change the SQL view, so they need no database activation and are cheap to transport.

### 4.10 Propagation

Element annotations are inherited from the data source element when you select it unchanged. That is why
a field from `I_Product` arrives with its label and semantics. Expressions (CASE, CAST, arithmetic) break
propagation for that element. `@Metadata.ignorePropagatedAnnotations: true` stops inheritance for the whole
view. During migration, UNION views need this annotation and must carry annotations only in the first
branch (SRC-CDS-007).

## 5. Internal working and architecture

Annotations are stored in the CDS metadata repository when the DDL or DDLX is activated. Frameworks read
them through APIs, not from the database view. The OData exposure of RAP, for example, computes the
service metadata (`$metadata`) by merging: element annotations from the DDL, propagated annotations, and
metadata extensions by layer.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  Src[DDL source annotations] --> Merge[Annotation merge]
  Prop[Propagated element annotations] --> Merge
  MDE1[MDE layer CORE] --> Merge
  MDE2[MDE layer CUSTOMER] --> Merge
  Merge --> OData[OData $metadata / Fiori elements]
  Merge --> AE[Analytic engine]
  Merge --> ODP[ODP / CDC extraction]
  Src --> RT[ABAP runtime: catalog, DCL, buffering]
```

Because frameworks interpret annotations at runtime, a typo in an enumeration value may pass activation
with only a warning and then silently do nothing. ADT code completion and the annotation documentation
(F2 on the annotation) reduce this risk.

## 6. Business use cases

- A purchasing list report built with Fiori elements without UI code: `@UI.lineItem`, `@UI.selectionField`,
  value helps.
- Article search by description with fuzzy matching for store users.
- Extraction of purchase order items to SAP Datasphere with CDC (`@Analytics.dataExtraction`).
- A cube for buyer KPIs consumed by SAP Analytics Cloud.

## 7. Technical use cases

- Defining amount and quantity semantics so currency conversion and unit display work.
- Declaring texts and foreign keys so analytics and value helps resolve descriptions automatically.
- Setting usage type annotations so ATC performance checks and readers know the expected load.
- Separating UI annotations per app with metadata extensions on the same base projection.

## 8. Step-by-step implementation

1. Add header annotations: label, access control, `allowExtensions`, usage type.
2. Add semantics to every amount, quantity, currency, unit, language and text element.
3. Add text and foreign key associations with `@ObjectModel.text.association` and
   `@ObjectModel.foreignKey.association`.
4. Add search annotations if the consumer offers free-text search.
5. Create a metadata extension (*New > Other > Core Data Services > Metadata Extension*) for UI annotations
   with `@Metadata.layer: #CUSTOMER`.
6. Preview the service (service binding preview) and adjust positions and facets.
7. Check the final merged annotations with the *Active Annotations* view in ADT (right-click the entity).

## 9. Code examples

### 9.1 Interface view with semantic annotations

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_PurOrdItemEx`, `ZI_ArticleEx`, `ZI_PlantEx`, `ZI_PurOrdItemAnnEx` |
| Required released APIs | None |
| Clean Core | Level C through its sources |
| Known limitations | `@VDM.viewType` is used here only as documentation; VDM annotations on customer views have no runtime effect (verify) |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PO item with semantics (example)'
@Metadata.allowExtensions: true
@ObjectModel.usageType: { serviceQuality: #B, sizeCategory: #L, dataClass: #TRANSACTIONAL }
@VDM.viewType: #COMPOSITE
define view entity ZI_PurOrdItemAnnEx
  as select from ZI_PurOrdItemEx
  association of many to one ZI_ArticleEx as _Article on _Article.Article = $projection.Material
  association of many to one ZI_PlantEx   as _Plant   on _Plant.Plant     = $projection.Plant
{
  key PurchaseOrder,
  key PurchaseOrderItem,
      @ObjectModel.foreignKey.association: '_Article'
      Material,
      @ObjectModel.foreignKey.association: '_Plant'
      Plant,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      OrderQuantity,
      @Semantics.unitOfMeasure: true
      OrderQuantityUnit,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      NetAmount,
      @Semantics.currencyCode: true
      DocumentCurrency,
      _Article,
      _Plant
}
```

### 9.2 Text and search annotations on a value help view

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_ArticleEx`, `ZI_ArticleTextEx`, `ZI_ArticleVHEx` |
| Required released APIs | None |
| Clean Core | Level C through its sources |
| Known limitations | Search behaviour depends on the consumer (Fiori value help, enterprise search) |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Article value help (example)'
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'Article'
@Search.searchable: true
define view entity ZI_ArticleVHEx
  as select from ZI_ArticleEx
{
      @Search.defaultSearchElement: true
      @Search.ranking: #HIGH
      @ObjectModel.text.element: ['ArticleName']
  key Article,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Semantics.text: true
      _Text[ Language = $session.system_language ].ArticleName as ArticleName,
      MerchandiseCategory
}
```

### 9.3 Consumption view with value help and filter annotations

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 2020 or higher |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom objects `ZI_PurOrdItemAnnEx`, `ZI_ArticleVHEx`, `ZC_PurOrdItemEx` |
| Required released APIs | None |
| Clean Core | Level A if sources are custom or released |
| Known limitations | No UI annotations here; they are in the metadata extension 9.4 |
| Verification | Documentation-verified but unexecuted |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Purchase order items - app (example)'
@Metadata.allowExtensions: true
define root view entity ZC_PurOrdItemEx
  provider contract transactional_query
  as projection on ZI_PurOrdItemAnnEx
{
  key PurchaseOrder,
  key PurchaseOrderItem,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_ArticleVHEx', element: 'Article' } } ]
      Material,
      @Consumption.filter.selectionType: #SINGLE
      Plant,
      OrderQuantity,
      OrderQuantityUnit,
      NetAmount,
      DocumentCurrency
}
```

### 9.4 Metadata extension with UI annotations

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 7.51 or higher for metadata extensions |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom object `ZC_PurOrdItemEx` and its metadata extension |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Facets and object page omitted |
| Verification | Documentation-verified but unexecuted |

```sql
@Metadata.layer: #CUSTOMER
@UI.headerInfo: { typeName: 'Purchase Order Item',
                  typeNamePlural: 'Purchase Order Items',
                  title: { value: 'PurchaseOrder' } }
annotate entity ZC_PurOrdItemEx with
{
  @UI.lineItem:       [ { position: 10, importance: #HIGH } ]
  @UI.selectionField: [ { position: 10 } ]
  PurchaseOrder;
  @UI.lineItem:       [ { position: 20 } ]
  PurchaseOrderItem;
  @UI.lineItem:       [ { position: 30 } ]
  @UI.selectionField: [ { position: 20 } ]
  Material;
  @UI.lineItem:       [ { position: 40 } ]
  OrderQuantity;
  @UI.lineItem:       [ { position: 50 } ]
  NetAmount;
}
```

### 9.5 Extraction annotations (preview)

```sql
@Analytics.dataCategory: #FACT
@Analytics.dataExtraction.enabled: true
@Analytics.dataExtraction.delta.changeDataCapture.automatic: true
```

These three lines make a simple projection view on one table extractable with CDC. Full treatment, including
mapping for joins, is in [extraction and CDC](06-cds-extraction-and-cdc.md).

## 10. Explanation of the code

- **9.1** shows semantics on both sides (the amount and its currency) and foreign key associations that
  let analytics and value helps find the master data view.
- **9.2** marks the view as a value help, sets the representative key and enables fuzzy search on the
  description. `@ObjectModel.text.element` tells consumers which element holds the text for `Article`.
- **9.3** keeps the projection technical: value help and filter, no UI layout.
- **9.4** puts all layout in a customer-layer metadata extension. Another app can reuse `ZC_` with a
  different metadata extension only if it uses a different projection; one entity has one merged set of
  annotations per layer.
- **9.5** shows that extraction is configured by annotation, not by a separate extractor object.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph DDL[DDL source]
    A1[AccessControl, AbapCatalog, Metadata]
    A2[Semantics, ObjectModel, Analytics]
  end
  subgraph DDLX[Metadata extensions]
    L1[CORE]
    L2[LOCALIZATION]
    L3[INDUSTRY]
    L4[PARTNER]
    L5[CUSTOMER - highest priority]
  end
  DDL --> M[Merged annotations]
  DDLX --> M
  M --> F[Fiori elements UI]
```

## 12. Best practices

> **Recommended practice:** Treat annotations that consumers depend on (`@Analytics.dataExtraction`,
> `@ObjectModel.text`, key and semantics annotations) as part of the interface contract. Change them only
> with the same care as removing a field.

- Put semantic annotations in the lowest reusable view so they propagate upward.
- Put UI annotations only in metadata extensions on consumption views.
- Always set `@EndUserText.label` (it appears in UIs, value helps and analytics).
- Use ADT's *Active Annotations* view to see the final merged result before you debug a UI.
- Look up each annotation in the documentation of your release; the set grows every release.

## 13. Common mistakes

| Mistake | Result |
| --- | --- |
| UI annotation on a view without `allowExtensions` and no MDE | Layout hard-wired in DDL; harder to adapt |
| `@Semantics.amount.currencyCode` pointing to a field not in the view | Activation error |
| Annotation in the MDE that needs the runtime (`@AccessControl`) | Not allowed in metadata extensions |
| Expecting propagation through a CAST | Labels and semantics lost; re-annotate |
| Typo in enumeration value | Warning only; feature silently missing |
| Two MDEs in the same layer for one entity | Conflict; avoid |

## 14. Anti-patterns

- **Annotation soup:** hundreds of UI annotations in the DDL source of an interface view used by many
  consumers.
- **Copying annotations by hand** from SAP views instead of letting them propagate.
- **Extraction flags on consumption views:** extraction should read interface-level views that do not
  change with UI needs.

## 15. Performance considerations

- Annotations do not change SQL execution, with a few exceptions that do influence runtime behaviour:
  buffering annotations, `@Consumption.dbHints`, and analytic annotations that make the analytic engine
  generate different queries.
- Search annotations cause fuzzy search queries, which are more expensive than equality filters; restrict
  `defaultSearchElement` to the fields users really search.
- `@ObjectModel.usageType` does not tune anything by itself but documents expectations; ATC and reviewers
  can use it to judge whether a view is suitable for a high-frequency consumer.

## 16. Security considerations

- `@AccessControl.authorizationCheck` decides whether DCL applies. `#NOT_REQUIRED` with no role means every
  user with access to the consumer sees all rows. Treat it as a security decision, not a formality.
- `#NOT_ALLOWED` switches DCL off even if a role exists; use it only for technical views that are never
  exposed directly.
- UI annotations such as `@UI.hidden` hide a field from the screen but do not protect it; the field is
  still in the OData response. Use field-level authorization or remove the field.

## 17. Testing strategies

- Check `$metadata` of the service for expected annotations (labels, value lists, semantics).
- Unit test value help and text views with CDS test doubles.
- For extraction annotations, test delta with a test subscriber in a sandbox (see the CDC module).

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Column missing in Fiori list | `@UI.lineItem` in the active MDE; layer conflict; field present in projection |
| Description not shown next to key | `@ObjectModel.text.element` or `.text.association` missing |
| Value help empty | `@Consumption.valueHelpDefinition` entity name and element; DCL on value help view |
| Amount shown without currency | Semantics reference missing or wrong |
| Extraction not offered in ODP | `@Analytics.dataExtraction.enabled` missing or view not active |

## 19. Alternatives and trade-offs

| Need | Annotation approach | Alternative |
| --- | --- | --- |
| UI layout | MDE with `@UI` | Freestyle UI5 (more code, more control) |
| Value help | `@Consumption.valueHelpDefinition` | Collective search help (classic only) |
| Texts | `@ObjectModel.text.*` | Join text table in the view (fixed language) |
| Extraction | `@Analytics.dataExtraction` | Classic BW extractors (not for ABAP Cloud) |

## 20. Real-world enterprise scenarios

**Two apps on one purchasing model.** A buyer app and a store app both need PO items. Both use the same
interface view with semantics and foreign keys. Each app has its own projection (`ZC_PurOrdItemBuyerEx`,
`ZC_PurOrdItemStoreEx`) with its own metadata extension. Changes to the buyer layout never affect the store
app.

**Annotation-driven extraction change.** A team adds a new element to an extraction view and changes its
`dataCategory`. The downstream SAP Datasphere replication must be re-initialized because the structure and
semantics changed. Lesson: version extraction views and communicate annotation changes like API changes.

## 21. Hands-on exercises

1. Build 9.1 to 9.4 and preview them with a service binding.
2. Move all UI annotations of an existing Z consumption view into a metadata extension.
3. Use *Active Annotations* to find which layer provides a label on an SAP `C_` view.

## 22. Exercises with reference solutions

**Exercise 1.** A field from `I_Product` loses its label after you wrap it in `cast( ... as abap.char(40) )`.
Why, and what do you do? *Solution:* expressions break annotation propagation. Add `@EndUserText.label`
(and other needed annotations) to the element, or avoid the cast.

**Exercise 2.** Which layer wins if CORE sets `position: 10` and CUSTOMER sets `position: 30` for the same
`@UI.lineItem`? *Solution:* CUSTOMER, the highest layer.

**Exercise 3.** Can you put `@AccessControl.authorizationCheck` in a metadata extension? *Solution:* no.
It is an ABAP annotation evaluated by the runtime and must be in the DDL source.

## 23. Interview questions and answers

1. **What is the difference between ABAP annotations and framework-specific annotations?** ABAP
   annotations are evaluated by the ABAP runtime (catalog, access control, buffering); framework-specific
   annotations are interpreted by consumers such as Fiori elements or the analytic engine.
2. **What is a metadata extension?** A separate DDLX source that adds framework annotations to an entity
   with `annotate entity`, assigned to a layer.
3. **What are the layers and their priority?** CORE, LOCALIZATION, INDUSTRY, PARTNER, CUSTOMER, increasing
   priority.
4. **What does `@Metadata.allowExtensions` do?** Allows metadata extensions for the entity.
5. **Why are amount and quantity semantics mandatory in view entities?** So that every amount and quantity
   has a defined currency or unit reference, which conversions, UIs and analytics need.
6. **What is annotation propagation?** Element annotations are inherited from the source element when
   selected unchanged; `@Metadata.ignorePropagatedAnnotations: true` turns it off.
7. **How do you make a view searchable in a Fiori value help?** `@Search.searchable: true` on the entity
   and `@Search.defaultSearchElement: true` on the fields.
8. **Which annotation enables extraction?** `@Analytics.dataExtraction.enabled: true`, with delta
   annotations for delta.
9. **Does `@UI.hidden` protect data?** No, it only hides it in the UI.
10. **Where do you check the final effective annotations?** ADT *Active Annotations* view or the service
    `$metadata`.
11. **Which annotation replaces `@AbapCatalog.dbHints` in view entities?** `@Consumption.dbHints`
    (according to the keyword documentation list of disallowed annotations).
12. **What does `@ObjectModel.foreignKey.association` do?** Declares which association represents the
    foreign key relation for an element, used by value helps and analytics.

## 24. Mastery checklist

- [ ] I can name the consumer of every annotation domain.
- [ ] I can write a metadata extension and explain layers.
- [ ] I can annotate amounts, quantities, texts and foreign keys correctly.
- [ ] I know which annotations cannot go into metadata extensions.
- [ ] I treat extraction and semantic annotations as interface contracts.

## 25. Related topics

- [CDS view entities](01-cds-view-entities.md)
- [Associations](02-associations-and-path-expressions.md)
- [Access control](04-access-control.md)
- [VDM and released views](05-vdm-and-released-cds-views.md)
- [Extraction and CDC](06-cds-extraction-and-cdc.md)
- [Analytical models](07-analytical-cds-models.md)

## 26. Official documentation and references

- ABAP keyword documentation: view entity annotations and entity annotations (SRC-CDS-001).
- Analytics annotations reference (SRC-CDS-008).
- VDM documentation (SRC-CDS-012).
- Migration blog with annotation rules for UNION views (SRC-CDS-007).
- ABAP cheat sheet on CDS view entities (SRC-CDS-013).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for ABAP annotation lists, layers and analytics annotations; Medium for UI, Search and
  Consumption annotations (well-known, but the full framework annotation reference was not reread for
  this module).
- Verified against: SRC-CDS-001, SRC-CDS-007, SRC-CDS-008, SRC-CDS-012, SRC-CDS-013.
- Not verified: allowed values of `@ObjectModel.supportedCapabilities` and `@ObjectModel.modelingPattern`;
  runtime effect of `@VDM` annotations on customer views; whether the postfix `@<` annotation form is
  accepted in every position in view entities. No code was executed, syntax-checked or activated.
