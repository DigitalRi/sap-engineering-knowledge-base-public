# CDS view entities and the modern CDS entity family

Use a CDS view entity (`DEFINE VIEW ENTITY`) for new ABAP CDS read models when
your target release supports it. It does not create the separate DDIC SQL
view that older CDS definitions did.

- **For new development:** Start with a view entity. In ABAP Cloud, check
  that your data sources are released for the intended use on your target.
- **For migration:** An existing DDIC-based view does not have to be
  migrated just because it is older. First check whether consumers depend
  on its generated SQL view name.
- **Release and tooling:** For S/4HANA on-premise or Private Edition, view
  entities start with ABAP Platform 2020 (7.55). Public Edition and BTP
  ABAP follow separate release cycles. Use ADT and check the
  [release compatibility matrix](../36-Release-Compatibility/README.md)
  for features beyond the basic view entity.

**Jump to:** [Architecture](#5-internal-working-and-architecture) ·
[Code examples](#9-code-examples) ·
[Migration before and after](#98-migration-before-and-after) ·
[Sources](#26-official-documentation-and-references)

## From definition to consumption

A DDL source activates an SQL view on SAP HANA. CDS metadata also lets RAP,
analytics and extraction tooling consume the model where the relevant
annotations and prerequisites are in place.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  DDL[DDL source in ADT] --> Check[View entity syntax check]
  Check --> SQLView[(SQL view on SAP HANA)]
  Check --> Meta[CDS metadata: annotations, associations]
  SQLView --> ABAPSQL[ABAP SQL consumer]
  Meta --> OData[RAP / OData service]
  Meta --> Analytics[Analytic engine / InA]
  Meta --> Extraction[ODP and CDC extraction]
  DCL[DCL role] --> ABAPSQL
```

## A minimal definition

This is a **syntax sketch**, not copy-ready code. Replace the placeholders
with objects and fields verified in your target system.

```text
define view entity <view_name>
  as select from <data_source>
{
  key <key_element>,
      <projected_element>
}
```

See the [ABAP Cloud example](#92-the-same-idea-on-released-views-abap-cloud)
for the longer pattern and its verification limits.

## 1. Executive summary

A CDS view entity (`DEFINE VIEW ENTITY`) is the current way to define a CDS view in ABAP. It replaced the
CDS DDIC-based view (`DEFINE VIEW` with `@AbapCatalog.sqlViewName`), which the ABAP keyword
documentation now labels obsolete. View entities do not generate a separate DDIC SQL view, have stricter and
faster syntax checks, handle the client automatically, and are the only kind of view that receives new
features.

You already know DDIC-based views. The point of this module is what changed and why it matters:

- **What is gone:** the extra SQL view, `@AbapCatalog.sqlViewName`, client handling annotations,
  `@AbapCatalog.buffering`, `$extension.*`, `SELECT *`, `DECIMAL_SHIFT` in conversions, compare-filter switch.
- **What is new:** stricter typing (amount and quantity semantics are required), `$parameters.` notation,
  separate buffer objects, cardinality written in words, and since 8.16 table entities, writable view
  entities, external entities and CDS aspects.
- **The wider family:** projection views (the service-facing layer for RAP and analytics), custom entities
  (query implemented in ABAP), abstract entities (typing only) and table entities (persistence).

> **SAP official:** SAP continues to support DDIC-based views. They are not retired and SAP does not migrate
> them for you, but they receive no new features. Migration is voluntary (SRC-CDS-007).

## 2. Learning objectives

After this module you can:

1. Explain the technical difference between a DDIC-based view and a view entity.
2. Write view entities with joins, parameters, session variables, typed literals and semantic annotations.
3. Plan and run a migration of DDIC-based views with the SAP tools, and list the blockers.
4. Choose between a view entity, projection view, custom entity, abstract entity, table entity and table
   function for a given need.
5. Explain what the 8.16 additions (table entities, writable view entities, aspects) mean for an
   S/4HANA 2025 project.

## 3. Prerequisites

- Working knowledge of classic DDIC-based CDS views (you have it).
- ABAP SQL (joins, aggregates, CASE, CAST).
- ABAP Development Tools (ADT) in Eclipse.
- For the Clean Core angle: [Clean Core levels](../03-Clean-Core/01-clean-core-levels.md).

## 4. Conceptual explanation

### 4.1 Two generations of CDS views

| Aspect | DDIC-based view (obsolete) | View entity |
| --- | --- | --- |
| Statement | `DEFINE VIEW` | `DEFINE VIEW ENTITY` |
| Extra DDIC object | Yes, CDS-managed DDIC view (`@AbapCatalog.sqlViewName`) | No |
| Name of the database object | SQL view name (max 16 characters) | Entity name |
| Client handling | `@ClientHandling` annotations, client field in select list | Automatic, via `$session.client`; no client field |
| Parameters in expressions | `:param` or `$parameters.param` | `$parameters.param` only |
| Buffering | `@AbapCatalog.buffering.*` | `@AbapCatalog.entityBuffer.*` plus a separate buffer object |
| Amounts and quantities | Reference optional | `@Semantics.amount.currencyCode` and `@Semantics.quantity.unitOfMeasure` required for CURR and QUAN |
| Extensions | `EXTEND VIEW` (`$extension.*` allowed) | `EXTEND VIEW ENTITY` (no `$extension.*`) |
| Activation | Two objects, slower | One object, faster |
| New features | None | All new CDS features |

> **SAP official:** Using CDS-managed DDIC views (the SQL view behind a DDIC-based view) in ABAP code has
> been obsolete since 7.56 (SRC-CDS-001).

### 4.2 The CDS entity family today

| Entity type | Statement | Purpose | Has a database object |
| --- | --- | --- | --- |
| View entity | `DEFINE [ROOT] VIEW ENTITY` | Read model on tables and other entities | Yes (SQL view) |
| Projection view | `DEFINE [ROOT] VIEW ENTITY ... AS PROJECTION ON` | Service-specific projection with a provider contract | Yes, except analytical query projections (transient) |
| Custom entity | `DEFINE [ROOT] CUSTOM ENTITY` | Shape of data whose query is implemented in ABAP | No |
| Abstract entity | `DEFINE [ROOT] ABSTRACT ENTITY` | Typing only (action parameters, event payloads) | No |
| Table entity (8.16) | `DEFINE TABLE ENTITY` | Persistent table defined in CDS | Yes (table) |
| External entity (8.16) | `DEFINE EXTERNAL ENTITY` | Data in an external schema | Logical |
| Table function | `DEFINE TABLE FUNCTION` | Result implemented in AMDP (SQLScript) | Database function |
| Hierarchy | `DEFINE HIERARCHY` | Parent-child hierarchy | Yes |
| DDIC-based view (obsolete) | `DEFINE VIEW` | Legacy | Yes, two |

### 4.3 What a view entity looks like

The general form from the keyword documentation:

```text
[@entity_annotations]
[DEFINE] [ROOT] VIEW ENTITY name [parameter_list]
  AS select_statement
```

`DEFINE` is optional. `ROOT` marks the root of a RAP business object. The select statement has the
familiar parts: data source with joins, associations, the element list in braces, `WHERE`, `GROUP BY`,
`HAVING`, and set operators (`UNION`, `UNION ALL`, `EXCEPT`, `INTERSECT`).

### 4.4 Table entities (ABAP 8.16, S/4HANA 2025)

A CDS table entity defines a database table in CDS rather than in the ABAP Dictionary. The keyword
documentation for 8.16 describes it as a CDS persistent entity, writable, able to carry DCL roles and
metadata extensions, and positioned as the ABAP Cloud successor of DDIC database tables. A table entity
cannot be used to type DDIC objects (for example a data element or structure component). Buffering uses
`@AbapCatalog.entityBuffer.definitionAllowed` together with `DEFINE TABLE ENTITY BUFFER ON`.

> **Release note:** Table entities, writable view entities, external entities and CDS aspects are listed
> under the CDS news for ABAP 8.16 (ABAP Platform 2025). The SAP BTP ABAP environment received table
> entities earlier through its own release cycle (reported for 2505). Check your release before you plan
> on them; S/4HANA 2023 does not have them.

> **Expert judgment:** On S/4HANA 2025 greenfield custom applications, table entities are worth evaluating
> for new custom persistence because they keep the data model in one language. For brownfield systems
> with existing Z tables there is no reason to convert working DDIC tables.

## 5. Internal working and architecture

When you activate a view entity, the ABAP runtime:

1. Checks the DDL source with the view entity parser (stricter than the DDIC-based parser).
2. Creates one SQL view on SAP HANA named after the entity. There is no second DDIC view object.
3. Adds the client condition automatically for client-dependent sources, using the session client.
4. Stores annotations in the CDS metadata repository for frameworks (OData, analytics, extraction).
5. Registers the entity in the ABAP Dictionary as a structured type, so it can type variables.

Associations are not joins until they are used. A path expression in the element list or in a consumer
becomes a left outer join (with the declared cardinality) in the generated SQL. Associations that are
only exposed (published) cost nothing at runtime until a consumer follows them.

See [From definition to consumption](#from-definition-to-consumption) for the diagram.

Old style for comparison: a DDIC-based view created both the CDS entity and the CDS-managed DDIC view,
and ABAP code could select from either. That double identity is the reason for most migration blockers.

## 6. Business use cases

- **Purchasing worklist:** a view of open purchase order items with supplier, material and delivery date,
  consumed by a Fiori list report.
- **Retail article master read model:** generic articles with their variants and characteristic values for
  a replenishment cockpit.
- **Season-dependent assortment:** articles valid for a season that the user selects through a parameter.
- **Extraction source:** a delta-enabled view feeding SAP Datasphere or SAP IBP.

## 7. Technical use cases

- Replace SELECT-heavy ABAP reports with a view entity plus ABAP SQL (code pushdown).
- Provide the data model for a RAP business object (root view entity with compositions).
- Provide a stable custom interface view on top of released SAP views for other Z objects.
- Type an action parameter with an abstract entity.
- Serve data from a remote API with a custom entity.

## 8. Step-by-step implementation

**Create a view entity in ADT**

1. In the project explorer, right-click the package, choose *New > Other ABAP Repository Object > Core
   Data Services > Data Definition*.
2. Enter the name (for example `ZI_PurOrdItemEx`) and description; choose the template *Define View Entity*.
3. Add the data source, associations, elements and annotations.
4. Activate. Fix every warning about missing semantics references.
5. Open *Data Preview* (F8) to check results. Use *Show SQL CREATE Statement* to inspect generated SQL.
6. Add a DCL role if the view is consumed by users (see [access control](04-access-control.md)).

**Migrate an existing DDIC-based view**

1. List candidates with report `RUTDDLS_MIGRATION_CANDIDATES` (7.56/2021 onward).
2. Check where the CDS-managed DDIC view is used. SAP Note 3201681 delivers report
   `RUT_WHERE_USE_SQLVIEW` for this (SRC-CDS-019; note content not read).
3. Remove usages of the SQL view name in ABAP code and other views; switch them to the entity name.
4. Migrate with report `RUTDDLSV2MIGRATION` or, from 7.58/2023 (cloud 2302), with the ADT wizard
   *Migrate to CDS View Entity*.
5. Retest consumers, especially where compare-filter behaviour or rounding could change.
6. Transport the migrated view and its consumers together.

## 9. Code examples

### 9.1 Purchase order items as a view entity (classic sources)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Tables `EKKO`, `EKPO`; example custom object `ZI_PurOrdItemEx` |
| Required released APIs | None (reads SAP tables directly) |
| Clean Core | Level C: direct read of SAP tables; use example 9.2 for Level A |
| Known limitations | Field selection is illustrative; no DCL role shown |
| Verification | Documentation-verified but unexecuted |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Purchase order item (example)'
define view entity ZI_PurOrdItemEx
  as select from ekpo as Item
    inner join   ekko as Header on Header.ebeln = Item.ebeln
{
  key Item.ebeln  as PurchaseOrder,
  key Item.ebelp  as PurchaseOrderItem,
      Header.bsart as PurchaseOrderType,
      Header.lifnr as Supplier,
      Header.ekorg as PurchasingOrganization,
      Item.matnr   as Material,
      Item.werks   as Plant,
      Item.reswk   as SupplyingPlant,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      Item.menge   as OrderQuantity,
      Item.meins   as OrderQuantityUnit,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      Item.netwr   as NetAmount,
      Header.waers as DocumentCurrency
}
where Item.loekz = ''
```

### 9.2 The same idea on released views (ABAP Cloud)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, S/4HANA Cloud |
| Target release | 2022 or higher (ABAP Cloud on-stack) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object `ZI_PurOrdItemCloudEx` |
| Required released APIs | `I_PurchaseOrderItemAPI01`, `I_PurchaseOrderAPI01` (names known from SAP API documentation; element names must be checked in your system) |
| Clean Core | Level A if both sources are released for ABAP Cloud (C1) |
| Known limitations | Element names of the released views are assumptions |
| Verification | Requires target-system verification |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'PO item on released views (example)'
define view entity ZI_PurOrdItemCloudEx
  as select from I_PurchaseOrderItemAPI01 as Item
  association of many to one I_PurchaseOrderAPI01 as _Header
    on _Header.PurchaseOrder = Item.PurchaseOrder
{
  key Item.PurchaseOrder,
  key Item.PurchaseOrderItem,
      _Header.PurchaseOrderType,
      _Header.Supplier,
      Item.Material,
      Item.Plant,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      Item.OrderQuantity,
      Item.PurchaseOrderQuantityUnit,
      _Header
}
```

The path `_Header.Supplier` becomes a left outer join many-to-one. Exposing `_Header` lets consumers
follow the association without forcing a join when they do not need it.

### 9.3 Parameters, session variables and typed literals

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 (2020) or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZI_PurOrdItemEx`, `ZI_OpenItemsByDateEx`; table `EKET` |
| Required released APIs | None |
| Clean Core | Level C (reads `EKET`) |
| Known limitations | Schedule line logic simplified; one row per schedule line |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Open schedule lines up to a date (example)'
define view entity ZI_OpenItemsByDateEx
  with parameters
    p_KeyDate : abap.dats
  as select from ZI_PurOrdItemEx as Item
    inner join   eket as Line on  Line.ebeln = Item.PurchaseOrder
                              and Line.ebelp = Item.PurchaseOrderItem
{
  key Item.PurchaseOrder,
  key Item.PurchaseOrderItem,
  key Line.etenr as ScheduleLine,
      Line.eindt as DeliveryDate,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      Line.menge - Line.wemng as OpenQuantity,
      Item.OrderQuantityUnit,
      $session.user           as QueriedBy,
      cast( 'X' as abap_boolean preserving type ) as IsOpen
}
where Line.eindt <= $parameters.p_KeyDate
  and Line.menge  >  Line.wemng
```

Consumers call it with `SELECT ... FROM ZI_OpenItemsByDateEx( p_KeyDate = @lv_date )`. A default value can
come from a session variable with `@Environment.systemField: #SYSTEM_DATE` on the parameter, which ABAP
SQL fills when the caller omits it.

### 9.4 Projection view with a provider contract

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 2020 or higher; provider contracts from about 2021 (verify) |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom objects `ZR_SeasonEx`, `ZC_SeasonEx` |
| Required released APIs | None |
| Clean Core | Level A when the base view is custom or released |
| Known limitations | Minimum release of each provider contract not confirmed |
| Verification | Documentation-verified but unexecuted |

```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Season - projection (example)'
@Metadata.allowExtensions: true
define root view entity ZC_SeasonEx
  provider contract transactional_query
  as projection on ZR_SeasonEx
{
  key SeasonYear,
  key SeasonCode,
      SeasonName,
      ValidFrom,
      ValidTo
}
```

Provider contracts: `transactional_query` (RAP service projection), `transactional_interface` (RAP BO
interface for stable reuse), `analytical_query` (transient analytical query, see
[analytical models](07-analytical-cds-models.md)).

### 9.5 Custom entity with an ABAP query provider

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 2020 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom objects `ZCE_SupplierRatingEx`, `ZCL_SupplierRatingQryEx` |
| Required released APIs | `IF_RAP_QUERY_PROVIDER` |
| Clean Core | Level A |
| Known limitations | Paging, sorting and filter handling omitted |
| Verification | Illustrative or pseudocode |

```sql
@EndUserText.label: 'Supplier rating from external service (example)'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_SupplierRatingQryEx'
define custom entity ZCE_SupplierRatingEx
{
  key Supplier    : abap.char(10);
      RatingScore : abap.dec(5,2);
      RatedOn     : abap.dats;
}
```

```abap
CLASS zcl_supplierratingqryex DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
ENDCLASS.

CLASS zcl_supplierratingqryex IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    DATA lt_result TYPE STANDARD TABLE OF zce_supplierratingex.
    " Call the remote service here and fill lt_result (omitted).
    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lines( lt_result ) ).
    ENDIF.
    IF io_request->is_data_requested( ).
      io_response->set_data( lt_result ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

### 9.6 Abstract entity for an action parameter

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | 2020 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom object `ZA_RescheduleParamEx` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Typing only; no data, no DCL |
| Verification | Documentation-verified but unexecuted |

```sql
@EndUserText.label: 'Parameter: reschedule delivery (example)'
define abstract entity ZA_RescheduleParamEx
{
  NewDeliveryDate : abap.dats;
  ReasonText      : abap.char(40);
}
```

### 9.7 Table entity (8.16)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA 2025, BTP ABAP environment |
| Target release | ABAP 8.16 (ABAP Platform 2025) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom object `ZSEASON_TE` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Not available before 8.16 on S/4HANA; cannot type DDIC objects |
| Verification | Documentation-verified but unexecuted (pattern from SRC-CDS-013) |

```sql
@ClientHandling.type: #CLIENT_DEPENDENT
@AbapCatalog.deliveryClass: #APPLICATION_DATA
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Retail season (example)'
define table entity zseason_te
{
  key client      : abap.clnt;
  key season_year : abap.numc(4);
  key season_code : abap.char(4);
      season_name : abap.char(40);
      valid_from  : abap.datn;
      valid_to    : abap.datn;
}
```

> **Unverified:** Whether a client-dependent table entity declares the client field explicitly (as above,
> following DDIC table practice) or derives it from `@ClientHandling.type` alone was not confirmed. The SAP
> cheat sheet example is client-independent. Check the keyword documentation for your release.

### 9.8 Migration before and after

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | Migration tools from 7.56 (2021) |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom object `ZI_PoItemOld` |
| Required released APIs | None |
| Clean Core | Level C |
| Known limitations | `EKPO` has no currency key of its own, so the view entity must join `EKKO` to give `NETWR` a reference field. Entity and DDLS name must be identical. |
| Verification | Illustrative or pseudocode |

Before (DDIC-based, obsolete):

```sql
@AbapCatalog.sqlViewName: 'ZVPOITEMOLD'
@AccessControl.authorizationCheck: #CHECK
define view ZI_PoItemOld with parameters p_date : abap.dats
  as select from ekpo { key ebeln, key ebelp, netwr, :p_date as KeyDate }
```

After (view entity):

```sql
@AccessControl.authorizationCheck: #CHECK
define view entity ZI_PoItemOld with parameters p_date : abap.dats
  as select from ekpo inner join ekko on ekko.ebeln = ekpo.ebeln
{ key ekpo.ebeln, key ekpo.ebelp,
  @Semantics.amount.currencyCode: 'waers' ekpo.netwr, ekko.waers,
  $parameters.p_date as KeyDate }
```

## 10. Explanation of the code

- **9.1** shows the minimum a view entity needs: no `sqlViewName`, aliases for every element, semantics
  references for `MENGE` and `NETWR`. Without the two `@Semantics` annotations, activation reports an
  error or warning (depending on release) for CURR and QUAN fields.
- **9.2** shows the Clean Core variant. A cardinality in words (`of many to one`) is SAP's recommended
  form (SRC-CDS-003). The header fields come through a path, which the optimizer can drop when a consumer
  does not request them.
- **9.3** shows `$parameters.` and `$session.` notation and a typed literal with `cast ... preserving type`.
  The arithmetic `menge - wemng` keeps the QUAN type, so the result still needs its unit reference.
- **9.4** shows that projections only project. Calculations belong in the base (`ZR_`) view; the
  projection adds service-specific annotations, virtual elements and association redirects.
- **9.5** shows that a custom entity has no `AS SELECT`. Its result comes entirely from the class. Filters,
  paging and sorting arrive through `io_request` and you must apply them yourself.
- **9.7** shows the 8.16 table entity syntax: `abap.datn` (the newer date type) and `abap_boolean`-style
  types are typical.
- **9.8** shows the four most common manual migration changes: drop `sqlViewName`, `:p` to
  `$parameters.p`, add currency reference, qualify fields when a join is added.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph Persistence
    T1[(DDIC table EKKO / EKPO)]
    TE[(Table entity, 8.16)]
  end
  subgraph Modelling
    VE[View entity ZI_/ZR_]
    TF[Table function]
    H[Hierarchy]
  end
  subgraph Consumption
    PV[Projection view ZC_ with provider contract]
    CE[Custom entity: ABAP query]
    AE[Abstract entity: typing]
  end
  T1 --> VE
  TE --> VE
  TF --> VE
  VE --> H
  VE --> PV
  PV --> SRV[Service definition / binding]
  CE --> SRV
  AE -. action parameter .-> SRV
```

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  A[List candidates: RUTDDLS_MIGRATION_CANDIDATES] --> B[Find usages of SQL view: RUT_WHERE_USE_SQLVIEW]
  B --> C{Blockers?}
  C -- yes --> D[Fix: rename, remove SELECT *, DECIMAL_SHIFT, external views, buffering]
  D --> C
  C -- no --> E[Migrate: RUTDDLSV2MIGRATION or ADT wizard]
  E --> F[Regression test consumers]
  F --> G[Transport view and consumers together]
```

## 12. Best practices

> **Recommended practice:** Create every new view as a view entity. There is no technical reason to create
> a DDIC-based view on any release that supports view entities.

- Name elements in upper camel case with representation terms (`OrderQuantity`, `DeliveryDate`), following
  the VDM conventions in [VDM and released views](05-vdm-and-released-cds-views.md).
- Always specify cardinality, in words.
- Put reusable logic in an interface or restricted reuse layer (`ZI_`/`ZR_`) and keep projections thin.
- Use `@AccessControl.authorizationCheck: #CHECK` and deliver a DCL role, or `#NOT_REQUIRED` with a
  documented reason (for example a pure value help on customizing data).
- In ABAP Cloud, build on released views only and wrap them in your own view entities so that consumers
  depend on your names, not on SAP field lists.
- Keep `@Metadata.allowExtensions: true` on consumption views so UI annotations can live in metadata
  extensions.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Forgetting currency or unit reference | Activation error or warning | Add `@Semantics.amount.currencyCode` / `@Semantics.quantity.unitOfMeasure` |
| Selecting the client field | Not allowed in view entities | Remove it; client is automatic |
| Using `:param` | Syntax error | Use `$parameters.param` |
| Migrating a view whose SQL view name is used in ABAP | Consumers break | Change consumers first |
| Expecting `compareFilter: false` behaviour | View entities always compare filters; association joins may merge differently | Retest results after migration |
| Calculating in projection views | Logic duplicated per service | Move to the base view |

## 14. Anti-patterns

- **The god view:** one view entity with 30 joins and 200 fields used by every report. It is hard to
  extend, slow for narrow consumers and impossible to secure precisely. Build layered views instead.
- **Copying SAP views:** copying an SAP `I_` view source into a Z view to change one field. You lose
  SAP's fixes. Extend the released view or wrap it.
- **Projection on projection on projection:** each layer adds activation cost and confusion. Two to four
  layers between table and service are normally enough.
- **Custom entity for SQL-capable logic:** if ABAP SQL or a view entity can express it, a custom entity
  only removes pushdown and adds code.

## 15. Performance considerations

- A view entity is not faster or slower than the DDIC-based equivalent at runtime; the generated SQL is
  what matters. The gains are in activation time and in more precise metadata (cardinality, semantics).
- Exposed associations are free until used. Path expressions in the element list create joins for every
  consumer; prefer exposure when only some consumers need the data.
- Correct cardinality lets SAP HANA prune unused to-one joins. Wrong cardinality gives wrong results, not
  just slow ones (SRC-CDS-003).
- View buffering is configured differently: `@AbapCatalog.entityBuffer.definitionAllowed: true` in the
  view, plus a separate `DEFINE VIEW ENTITY BUFFER ON` object. Buffered view entities cannot have
  parameters or session variables other than the client (SRC-CDS-004).
- Deep analysis is in [CDS performance](../07-HANA-Performance/04-cds-performance.md).

## 16. Security considerations

- Migration keeps the `@AccessControl.authorizationCheck` value and the DCL role refers to the entity
  name, so DCL continues to work. Verify after migration with a test user.
- Custom entities have no DCL. Do the authorization check in the query class.
- Abstract entities carry no data and need no DCL.
- Table entities can have DCL roles (8.16).
- See [CDS access control](04-access-control.md).

## 17. Testing strategies

- Unit test view logic with the CDS test double framework (`cl_cds_test_environment`), which replaces the
  view's data sources with test data. See [access control](04-access-control.md) and
  [CDS performance](../07-HANA-Performance/04-cds-performance.md) for examples.
- For migration, capture result sets before and after for a fixed data set (same client, same parameters)
  and compare row counts and key sums.
- Test with a user that has restricted authorizations, not only with a developer user.

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Action |
| --- | --- | --- |
| "Element ... reference field missing" | CURR/QUAN without semantics | Add reference annotation |
| Migration wizard refuses a view | Blocker such as `SELECT *`, external view source, buffering, name mismatch | Fix blocker, rerun |
| Different row count after migration | Compare-filter or join merge behaviour, cardinality | Compare SQL CREATE statements before and after |
| Consumer dump after migration | Program selects from old SQL view name | Switch to entity name |
| Data preview shows other client data | Should not happen; check whether source is cross-client | Review `@ClientHandling` of sources |

Use *Show SQL CREATE Statement* in ADT and the dependency analyzer (*Open With > Dependency Analyzer*) to see
the full stack under a view.

## 19. Alternatives and trade-offs

| Need | Best choice | Why not the others |
| --- | --- | --- |
| Read model on tables | View entity | Custom entity loses pushdown |
| Service-specific shape | Projection view | View entity would mix service annotations into reuse layer |
| Data from remote API | Custom entity | No SQL source exists |
| Parameter or payload type | Abstract entity | Others create database objects |
| New custom persistence on 8.16 | Table entity or DDIC table | Table entity keeps everything in CDS |
| Logic not expressible in CDS SQL | Table function | See [table functions](08-cds-table-functions.md) |

## 20. Real-world enterprise scenarios

**Scenario: brownfield retail system, 600 custom DDIC-based views.** Run the candidate report, classify
views into "no blockers", "fixable blockers" and "SQL view used in code". Migrate the first group in
packages with regression tests, handle the second group per object, and schedule the third group with the
owning teams. Nothing forces a deadline, so tie the migration to other changes (for example when a view
must be extended or exposed in a RAP service).

**Scenario: greenfield S/4HANA 2025 custom app for season planning.** Season master in a table entity,
interface view `ZI_SeasonEx`, RAP BO on top, projection for the Fiori app, abstract entity for the action
"copy season". All objects in ABAP for Cloud Development, Level A.

## 21. Hands-on exercises

1. Create `ZI_PurOrdItemEx` from 9.1 in a sandbox. Add an exposed association to the supplier master
   (`LFA1` on-premise, or a released supplier view) and query it from ABAP SQL with a path expression.
2. Take one of your own DDIC-based views and run it through the migration candidate report.
3. Write a projection view with `transactional_query` on a view of your choice.

## 22. Exercises with reference solutions

**Exercise 1.** Your DDIC-based view uses `:p_plant` in the WHERE clause and selects `mandt`. List the two
changes needed for migration.
*Solution:* change `:p_plant` to `$parameters.p_plant`, and remove `mandt` from the element list (client
handling is implicit in view entities).

**Exercise 2.** A view entity exposes `NETWR` without currency. Activation fails. Why, and what is the fix?
*Solution:* view entities require a currency reference for CURR fields. Join the header to get `WAERS`
and add `@Semantics.amount.currencyCode: 'DocumentCurrency'`.

**Exercise 3.** When would you choose a custom entity over a view entity?
*Solution:* when the data does not exist in the local database (remote API, calculation in ABAP that SQL
cannot express) or when you must combine sources that ABAP SQL cannot reach.

## 23. Interview questions and answers

1. **What is the difference between a DDIC-based view and a view entity?** A DDIC-based view generates an
   additional CDS-managed DDIC SQL view; a view entity does not. View entities have stricter checks,
   implicit client handling and receive all new features. DDIC-based views are obsolete but supported.
2. **Is SAP forcing migration?** No. SAP supports DDIC-based views but adds no new features. Migration is
   voluntary and tool-supported. RAP strict mode requires view entities.
3. **Which tools support migration?** `RUTDDLS_MIGRATION_CANDIDATES`, `RUTDDLSV2MIGRATION` (7.56) and the
   ADT wizard (7.58/2023, cloud 2302). `RUT_WHERE_USE_SQLVIEW` finds usages of the SQL view.
4. **Name three migration blockers.** Entity name different from DDLS name, `SELECT *`, DDIC external
   views as sources, `DECIMAL_SHIFT` in conversions, buffering annotations, SQL view used by other objects.
5. **How is the client handled in a view entity?** Automatically from the session client; no client field
   in the element list and no `@ClientHandling` annotations.
6. **What is a provider contract?** A declaration on a projection view of the scenario it serves
   (`transactional_query`, `transactional_interface`, `analytical_query`); the syntax check enforces the
   rules of that scenario.
7. **When do you use a custom entity?** When the result is computed in ABAP or comes from outside, for
   example a remote service, implemented with `IF_RAP_QUERY_PROVIDER`.
8. **What is a CDS table entity?** An 8.16 feature: a database table defined in CDS, writable, with DCL and
   metadata extension support, positioned as the ABAP Cloud successor of DDIC tables.
9. **How do you buffer a view entity?** Allow it with `@AbapCatalog.entityBuffer.definitionAllowed: true`
   and create a separate buffer definition (`DEFINE VIEW ENTITY BUFFER ON`). Restrictions apply.
10. **Why always specify cardinality?** It documents semantics and lets SAP HANA prune joins; a wrong
    cardinality gives undefined results.
11. **Can a projection view contain calculations?** Limited ones (virtual elements, localized texts), but
    business logic belongs in the base view.
12. **Which version of ABAP must a view entity use to be Level A?** It must be created in ABAP for Cloud
    Development and use only released (C1) sources.

## 24. Mastery checklist

- [ ] I can write a view entity with joins, associations, parameters and semantics from memory.
- [ ] I can explain why `SELECT *` and `:param` fail in view entities.
- [ ] I can plan a migration with the SAP reports and the ADT wizard.
- [ ] I can choose the right entity type for six typical needs.
- [ ] I can state which CDS features arrived in 8.16 and that they are not in 2023.

## 25. Related topics

- [Associations and path expressions](02-associations-and-path-expressions.md)
- [Annotations](03-annotations.md)
- [Access control](04-access-control.md)
- [VDM and released views](05-vdm-and-released-cds-views.md)
- [Table functions](08-cds-table-functions.md)
- [CDS performance](../07-HANA-Performance/04-cds-performance.md)
- [Clean Core levels](../03-Clean-Core/01-clean-core-levels.md)

## 26. Official documentation and references

- ABAP keyword documentation, CDS chapters (SRC-CDS-001) and 8.1x news (SRC-CDS-002).
- Cardinality (SRC-CDS-003) and view entity buffering (SRC-CDS-004).
- SAP blog on migrating to view entities (SRC-CDS-007).
- SAP ABAP cheat sheet on CDS view entities (SRC-CDS-013).
- SAP Note 3201681 (SRC-CDS-019, restricted).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for syntax, obsolete status, migration tools and 8.16 feature list; Medium for minimum
  release of provider contracts and client handling in table entities.
- Verified against: SRC-CDS-001, SRC-CDS-002, SRC-CDS-003, SRC-CDS-004, SRC-CDS-007, SRC-CDS-013.
- Not verified: element names of `I_PurchaseOrderItemAPI01` and `I_PurchaseOrderAPI01`; exact minimum
  release of each provider contract; client field declaration in client-dependent table entities;
  contents of SAP Note 3201681. No code in this module was executed, syntax-checked or activated.

## Module details

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate (advanced for the migration sections) |
| Estimated effort | 10 hours (at 10 h/week: 1 week) |
| Market relevance | High - every S/4HANA 2020+ and ABAP Cloud project builds on view entities |
| Future relevance | High - SAP adds new CDS features only to view entities and the newer entity types |
| Clean Core relevance | Context dependent - view entities on released views are Level A; on SAP tables they are classic (Level C) |
| Products and releases | ABAP Platform 2020 (7.55) onwards; S/4HANA 2025 (8.16) for table entities |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

[Machine-readable metadata (YAML)](01-cds-view-entities.meta.yaml)
