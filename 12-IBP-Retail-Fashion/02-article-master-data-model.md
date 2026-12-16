---
id: SAP-RETAIL-ARTICLE-001
title: "Retail article master data model: generic and variant articles, characteristics, segmentation, seasons, assortments and released APIs"
domain: RETAIL
type: module
difficulty: expert
priority: P0
prerequisites:
  - SAP-RETAIL-LANDSCAPE-001
  - SAP-CDS-VDM-001
  - SAP-CLOUD-RELEASED-APIS-001
related_topics:
  - SAP-RETAIL-LANDSCAPE-001
  - SAP-SCM-PROCESSES-001
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-RETAIL-FUTURE-001
  - SAP-CDS-CDC-001
  - SAP-CDS-VDM-001
  - SAP-RAP-PROJECTS-001
  - SAP-CC-WRAPPER-001
  - SAP-HANA-CDS-PERF-001
  - SAP-IBP-MODEL-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "Data model valid for all S/4HANA releases; released API states taken from the Cloudification Repository PCE list on 2026-12-15"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 16
tags: [retail, fashion, article-master, generic-article, variant, characteristics, classification, segmentation, season, assortment, listing, structured-article, prepack, i-product, released-api, clean-core, mara, satnr, attyp]
aliases: [article master, generic article, variant article, style colour size, variant matrix, MARA-SATNR, ATTYP, I_ProductRetail, class type 300, class type 026]
sources: [SRC-RETAIL-016, SRC-RETAIL-017, SRC-RETAIL-018, SRC-RETAIL-019, SRC-RETAIL-021, SRC-RETAIL-024, SRC-RETAIL-020]
---

# Retail article master data model: generic and variant articles, characteristics, segmentation, seasons, assortments and released APIs

| Attribute | Value |
| --- | --- |
| Difficulty | Expert |
| Estimated effort | 16 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | High in retail and fashion projects - every interface, report and planning feed starts from the article; the generic/variant model is the most frequent source of design errors (expert judgment) |
| Future relevance | High - the same model runs in private cloud and the public edition; released API coverage is growing but still has gaps for variant characteristics |
| Clean Core relevance | Context dependent - reading through released `I_Product*`, `I_Site` and classification views is Level A; reading `MARA`/`IBIN`/`AUSP` directly is Level C; writing article tables is Level D |
| Products and releases | S/4HANA Retail for merchandise management, S/4HANA for fashion and vertical business, public edition retail, fashion and vertical business |
| Deployment models | On-premise, private cloud, public cloud (with API restrictions) |

## 1. Executive summary

The retail article is the S/4HANA material master with an **article category** (`MARA-ATTYP`) that
changes its meaning. A **generic article** (category `01`) is an abstract style; its **variants**
(category `02`) are the real, stockable articles and point back to the generic article through
`MARA-SATNR`. Variants are created from **variant-creating characteristics** (for example colour and
size) held in a configuration class of class type `300`, while the merchandise category and
informative characteristics use class type `026` (SRC-RETAIL-016).

Three facts that matter more for a developer than for a functional consultant:

1. **Variant characteristic values are not stored like normal classification values.** SAP Learning
   states that variants are configuration object instances (tables `IBIN`, `IBINOWN`, `IBST`, `IBIB`),
   and `AUSP` holds only the value restrictions of the generic article for variant-creating
   characteristics (SRC-RETAIL-016). A query on `AUSP` for a variant's colour returns nothing.
2. **Released API coverage is uneven.** `I_Product`, `I_ProductRetail`, `I_ProductPlantBasic`,
   `I_Site`, `I_StrucdArticleExplsnRlvtAppl` and the `I_ClfnObject*` classification views are released
   in the PCE list. No released view for variant-creating characteristic values was found by name
   search on 2026-12-15 (SRC-RETAIL-024). The classic retail maintenance BAPI
   `BAPI_MATERIAL_MAINTAINDATA_RT` is classified *not to be released* with successor `I_ProductTP_2`.
3. **Public edition rule:** retail articles can be created only through the Product SOAP API, not the
   OData Product API (SAP KBA 3761515, SRC-RETAIL-018).

The module covers the data model (article categories, structured articles, classification, variant
matrix, EAN and units), the fashion extensions (segmentation, seasons), assortments and listing, how
business partner and material master fit, and the released APIs with code that reads articles in an
ABAP Cloud-compatible way.

## 2. Learning objectives

After this module you can:

- Explain every article category and the data each one carries.
- Describe how variants are generated and where colour/size values are physically stored.
- Read generic articles and variants with released CDS views and name the gaps.
- Design an article feed (for IBP, e-commerce or a data platform) at the right grain.
- Explain segmentation structures and strategies and their effect on stock, MRP and ATP.
- Explain season, collection and theme fields and how they influence purchasing and allocation.
- Explain assortments, listing and why article x site volumes explode.
- Pick the right API to create or change articles in each deployment model.

## 3. Prerequisites

- [S/4HANA Retail and fashion landscape](01-retail-fashion-product-landscape.md) (SAP-RETAIL-LANDSCAPE-001).
- [VDM and released CDS views](../05-CDS/05-vdm-and-released-cds-views.md) (SAP-CDS-VDM-001).
- [Released APIs and release contracts](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) (SAP-CLOUD-RELEASED-APIS-001).
- Practical use of `MM41`/`MM42`/`MM43` and the classification system (`CT04`, `CL02`).

## 4. Conceptual explanation

### 4.1 Article categories

| Category (`ATTYP`) | Name | Physical? | Key data | Source |
| --- | --- | --- | --- | --- |
| `00` | Single article | Yes | Normal article; informative characteristics only | SRC-RETAIL-017 |
| `01` | Generic article | No (header, "style") | Configuration class (class type 300), merchandise category, variant matrix, pricing profile | SRC-RETAIL-016, SRC-RETAIL-017 |
| `02` | Variant | Yes | Link `SATNR` to the generic article; configuration instance with colour/size values | SRC-RETAIL-016 (link); code value is standard retail knowledge - verify domain values |
| `10` | Sales set | Yes | Bill of material of components | SRC-RETAIL-017 |
| `11` | Prepack | Yes | BOM; often variants of one generic article in fixed quantities | SRC-RETAIL-017 |
| `12` | Display | Yes | BOM of different articles for promotion or display | SRC-RETAIL-017 |
| `20`, `21` | Full product, empties | Yes | Empties BOM for deposit handling | SRC-RETAIL-017 mentions empties BOMs; codes require verification |

> **SAP official:** SAP Learning describes the generic article as an abstract header whose variants
> differ only in characteristic values such as colour or size, and the structured articles (display,
> sales set, prepack) as built from components in a bill of material (SRC-RETAIL-017).

### 4.2 Generic articles and variants

**How variants are created** (SRC-RETAIL-016):

1. A configuration class of **class type 300** holds the variant-creating characteristics (for example
   colour, size, size 2).
2. When the generic article is created, you select this class and optionally restrict values (for
   example only sizes S to XL for this style).
3. The system builds a **variant matrix**: two characteristics as a grid; a third characteristic adds a
   tab per value. SAP recommends at most three variant-creating characteristics; the system allows up to
   five. Fashion typically uses colour/size or colour/size 1/size 2.
4. Each selected cell becomes a variant (`ATTYP = 02`) with an article number derived from the generic
   number plus a three-digit suffix. User exit `EXIT_SAPLMGNK_003` can influence numbering
   (IMG: Logistics General > Material Master > Enhancements > Influence Number Assignment).
5. A variant listing check prevents duplicate variants.

**Where the data sits** (SRC-RETAIL-016):

| Table | Content for retail articles |
| --- | --- |
| `MARA` | One row per generic article and per variant; `SATNR` on the variant points to the generic article |
| `INOB` | Object numbers for classification: generic and variants for class type 026, generic only for class type 300 |
| `KSSK` | Class assignments: generic and variants to the merchandise category class (026); generic to the configuration class (300) |
| `AUSP` | Characteristic values; for variant-creating characteristics only the **value restrictions** of the generic article |
| `IBIN`, `IBINOWN`, `IBST`, `IBIB` | Variants as configuration instances (installed base) |
| `KLAH` | Class headers for 026 and 300 classes |

> **Technical restriction:** Because variants are configuration instances, their colour and size
> values are read through the configuration (IBase) layer, not through `AUSP` (SRC-RETAIL-016). In
> classic code this is usually done with a configuration read function or by joining the IBase value
> tables. The exact value table names (`IBINVALUES`, `IBSYMBOL`) are common practice but were not
> confirmed in the sources for this module.

**Pricing profile** of the generic article controls variant sales prices (SRC-RETAIL-016):
`0` variants priced separately without proposing the generic article as reference, `1` separately with
the generic article proposed, `2` all variants use the generic article's sales price. A pricing
reference article on the variant can point to the generic article or another variant, and references
can be set per characteristic value (for example by size). The pricing profile affects sales prices,
not purchase prices.

**Application variants** restrict which variants can be used in purchasing or sales documents in a
given period (SRC-RETAIL-016).

### 4.3 Characteristics: variant-creating vs informative

| Kind | Class type | Purpose | Typical examples |
| --- | --- | --- | --- |
| Variant-creating | 300 (configuration class) | Generate variants; part of the variant identity | Colour, size, cup size, length |
| Informative | 026 (merchandise category / characteristics profile) | Describe the article; reporting, search, e-commerce | Material composition, fit, sleeve length |

Relevancy indicators in characteristics profiles: blank or `1` informative, `2` variant-creating for
migrated profiles; a characteristics profile can be chosen at creation only if the compatibility check
is switched off (SRC-RETAIL-016).

> **Expert judgment:** Keep variant-creating characteristics minimal and stable. Every new value of a
> variant-creating characteristic creates new articles, new listings, new planning objects in IBP and
> new rows in every feed. Attributes that change during the season belong in informative
> characteristics or in custom fields, never in the variant identity.

### 4.4 Units of measure, EAN/GTIN and logistics data

- Units of measure and EANs are maintained per article (and per variant): tables `MARM` and `MEAN`
  (classic); released successors `I_ProductUnitsOfMeasure` and `I_ProductUnitOfMeasureEAN`
  (SRC-RETAIL-024). SAP still uses "EAN" widely although GTIN has succeeded it (SRC-RETAIL-017).
- Standard values for entering variant EANs (alternative unit, EAN category, internal assignment) are
  configured centrally (SRC-RETAIL-016).
- Logistical rounding profiles and UoM groups have released views (`I_LogisticalRoundingUoMGroup`,
  `I_LoglRoundingProfileStdVH`) under `LO-RFM-MD-ART` (SRC-RETAIL-024).

### 4.5 Structured articles

Sales sets, prepacks and displays are articles with a **bill of material**. Business processes decide
whether they are exploded into components (for example in the store or at goods receipt). The released
view `I_StrucdArticleExplsnRlvtAppl` (`LO-RFM-MD-ART`) describes explosion relevance per application
(SRC-RETAIL-024); its exact fields require verification in ADT. Fashion uses prepacks heavily: a
prepack of one generic article in a size curve (for example 1 S, 2 M, 2 L, 1 XL) bought from the
supplier and broken down at the DC or store. S/4HANA for fashion adds prepack handling in contracts
(SRC-RETAIL-021).

### 4.6 Segmentation (fashion and vertical business)

Segmentation splits **requirements and stock** by segment values without creating extra articles
(SRC-RETAIL-019):

- Business function `LO_SEGMENTATION` must be active; it is not limited to fashion.
- Characteristics are defined in `CT04` and combined into a **segmentation structure** in `SGT_SETUP`.
- **Scope 1:** requirement and stock segments, both considered in MRP. **Scope 2:** requirement segments
  only; all requirements draw on common stock.
- A **segmentation strategy** defines which stock segments may cover which requirement segments:
  1:1, N:1, 1:N, N:M or pool. Coverage can differ for ATP, MRP, supply assignment (ARun), stock
  transfer and PIR consumption.
- Default segment values can be derived from document fields (SAP example: customer group field
  `KVGR1` of the sales order header defaulting a channel segment).
- Segmentation is assigned in the article master (Basic Data 2 and Logistics DC 2 views) and **cannot be
  changed once the article is in use**.

> **Release note:** SAP Learning's comparison with FMS says advanced ATP supports fewer segmentation
> strategies than MRP and supply assignment, but the lesson is internally inconsistent on the exact
> list (SRC-RETAIL-021). Verify for your release before designing aATP-dependent custom logic.

Developer consequences:

- Every custom stock, availability or open-quantity report must carry the stock segment and
  requirement segment, or it will disagree with MRP and aATP.
- IBP feeds must decide whether segments become an IBP attribute (for example a quality grade) or are
  aggregated away.
- Segment fields appear on purchasing, sales, stock and planning documents; extensions on those
  documents must preserve them.

### 4.7 Seasons, collections and themes

Fashion articles carry **season year, season, collection and theme**. Released data elements in the
PCE list include `FSH_SAISJ` (season year), `FSH_SAISO` (season), `FSH_COLLECTION` and `FSH_THEME`
under `LO-RFM-CA-SE` (SRC-RETAIL-024). SAP Learning confirms season, collection, theme and the Season
Workbench in S/4HANA for fashion and vertical business, and season completeness checks
(SRC-RETAIL-021).

- An article can be assigned to several seasons (for example a carry-over basic).
- Season data is used in purchasing (season-specific POs and contracts), allocation and planning.
- Season fields also participate in product allocation (SRC-RETAIL-021 notes that segmentation and
  season fields are used in PAL).

> **Unverified:** The table holding article-season assignments (commonly cited as `FSH_SEASONS_MAT`)
> was not confirmed in the sources for this module, and no released CDS view for article seasons was
> found by name search. Verify in your system before building on it.

### 4.8 Merchandise categories, assortments and listing

| Object | Purpose | Developer notes |
| --- | --- | --- |
| Merchandise category | Classification of articles (material group, class type 026 class) and hierarchy for reporting and pricing | `ProductGroup` in `I_Product`; hierarchy levels are their own objects |
| Site | Store or DC (plant) with a site profile and assigned customer/supplier business partners | `I_Site` is released (SRC-RETAIL-024) |
| Assortment | Group of sites that receive the same articles | Assortment users link sites to assortments |
| Listing | Assignment of articles to assortments for a validity period; creates listing conditions and site-level article data | Listing conditions are a large table; module listing and layout modules control what is listed |
| Discontinuation | End of life of an article at site or company level | Public edition apps `WRF_DIS_SEL`, `WSE8`, `WRF_DIS_MON` (SRC-RETAIL-017) |

> **Expert judgment:** Listing is the moment article x site data is created. A retailer with
> 100,000 articles and 500 stores has a theoretical 50 million combinations. Every design that creates
> or reads site-level article data (planning feeds, store apps, price checks) must filter by listing
> validity, or it will read and transfer data for articles the store will never sell.

### 4.9 Material master and business partner context

- In S/4HANA the article is the material master (40-character `MATNR`) and appears in the VDM as
  **product** (`I_Product` and its plant, sales, storage and valuation views).
- Suppliers and customers are **business partners** (customer-vendor integration). A site needs a
  customer for store supply and, for DCs that supply stores, a supplier role. Read suppliers through
  `I_Supplier` and partners through `I_BusinessPartner` (both released, SRC-RETAIL-024).
- Purchasing info records link article and supplier; the released `I_PurchasingInfoRecordTP` BO and
  `I_PurchasingInfoRecordAPI01` view exist (SRC-RETAIL-024). Public edition uses the Manage Purchasing
  Info Records app (F1982) (SRC-RETAIL-017).

### 4.10 APIs to read and write articles

| Need | On-premise / private cloud | Public edition | Clean core |
| --- | --- | --- | --- |
| Read article header | `I_Product` (released) | Same | Level A |
| Read retail-specific article data | `I_ProductRetail` (released; field list to verify in ADT) | Same | Level A |
| Read site-level article data | `I_ProductPlantBasic`, `I_ProductPlantMRP`, `I_ProductPlantSales` and others | Same | Level A |
| Read sites | `I_Site` | Same | Level A |
| Read informative characteristics | `I_ClfnObjectCharcValue`, `I_ClfnObjectClass`, `I_ClfnCharacteristic`, `I_ClfnCharcValue` | Same | Level A |
| Read variant-creating values | No released view found (2026-12-15) - wrapper over the configuration layer | Check API Hub for your release | Level B/C wrapper |
| Create or change articles | Classic: `BAPI_MATERIAL_MAINTAINDATA_RT`, IDoc `ARTMAS`; released successor named: `I_ProductTP_2` (check retail article support in your release) | Product SOAP API only (KBA 3761515, SAP_COM_0009) | BAPI: classic (not to be released); RAP BO: Level A |
| Replicate article master | IDoc `ARTMAS`, SOAP product replication, DRF | Product SOAP API | Depends on channel |

> **Release note:** The Cloudification Repository lists `BAPI_MATERIAL_MAINTAINDATA_RT` as
> `notToBeReleased` with successor `I_ProductTP_2` (SRC-RETAIL-024). That successor statement does not
> prove that `I_ProductTP_2` supports generic articles and variant generation. In the public edition,
> SAP states that retail articles can only be created with the Product SOAP API (SRC-RETAIL-018).
> Verify generic article support of the RAP BO for your release before replacing the BAPI.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
classDiagram
  class GenericArticle {
    MATNR
    ATTYP = 01
    MATKL merchandise category
    configuration class (300)
    value restrictions (AUSP)
    pricing profile
  }
  class Variant {
    MATNR
    ATTYP = 02
    SATNR -> generic
    config instance (IBIN...)
    EAN, UoM
  }
  class MerchCategory {
    MATKL
    class type 026
  }
  class SiteData {
    WERKS site
    MRP, replenishment, listing
  }
  class Segmentation {
    structure (SGT_SETUP)
    strategy
  }
  class Season {
    season year, season
    collection, theme
  }
  GenericArticle "1" --> "many" Variant : variant matrix
  GenericArticle --> MerchCategory
  Variant --> MerchCategory
  Variant "1" --> "many" SiteData : listing
  GenericArticle --> Segmentation
  GenericArticle --> Season
```

### 5.1 Variant creation sequence

```mermaid
sequenceDiagram
  participant U as Article maintenance (MM41 / app)
  participant MM as Article master
  participant CL as Classification
  participant IB as Configuration (IBase)
  U->>MM: Create generic article (ATTYP 01), choose config class (type 300)
  U->>CL: Restrict values (colours, sizes) -> AUSP on generic object
  U->>MM: Select matrix cells
  MM->>MM: Create variant articles (ATTYP 02, SATNR = generic)
  MM->>IB: Create configuration instance per variant with its values
  MM->>CL: Assign generic and variants to merchandise category (type 026)
  U->>MM: Maintain EANs, units, site data, listing
```

### 5.2 Where the article grain matters

| Consumer | Typical grain | Why |
| --- | --- | --- |
| Purchasing | Variant (with generic-level contracts in fashion) | You order what you receive |
| Stock and IM | Variant, site, storage location, segment | Physical stock |
| Sales pricing | Generic (profile 2) or variant | Pricing profile |
| IBP demand planning | Generic, colour or variant, by decision | Forecast quality vs volume |
| E-commerce | Generic as product page, variants as SKUs | Customer experience |
| Analytics | Variant facts, generic and merchandise category hierarchy | Roll-up |

## 6. Business use cases

- **Fashion style creation:** create a generic article with 8 colours x 10 sizes, restrict to the
  colours bought this season, generate 60 variants, maintain EANs from the supplier file.
- **Grocery single articles:** create single articles with informative characteristics (organic,
  origin) for search and labelling.
- **Prepack buying:** buy prepacks of a generic article and break them down at the DC.
- **Carry-over:** assign an existing generic article to a new season without new variants.
- **Discontinuation:** discontinue a generic article and all variants at the end of the season.

## 7. Technical use cases

- Article feed to SAP IBP at colour level (aggregate variants of the same colour).
- Article and variant export to an e-commerce platform with colour and size values.
- Custom Fiori app for article enrichment (see project P1 in SAP-RAP-PROJECTS-001).
- Data quality checks: variants without EAN, generic articles without variants, variants not listed.
- Clean core remediation of reports that read `MARA`, `MARC`, `AUSP` and IBase tables directly.

## 8. Step-by-step implementation: building a clean article read layer

1. **Inventory the consumers** and their grain (section 5.2).
2. **Check released views** for each field: start with `I_Product`, `I_ProductRetail`,
   `I_ProductPlantBasic`, `I_ProductSales`, `I_ProductUnitsOfMeasure`, `I_ProductUnitOfMeasureEAN`,
   `I_Site` and the classification views. Use ADT (API state) or the Cloudification Repository.
3. **Build one custom interface view per grain** on top of released views (generic, variant,
   variant x site), in ABAP Cloud where possible.
4. **Fill the gaps with a documented wrapper** for data without a released view (variant-creating
   values, season assignments), following SAP-CC-WRAPPER-001. Keep the wrapper small and released for
   your own ABAP Cloud code.
5. **Add authorisation** (merchandise category, site) through access control on your views.
6. **Test with CDS test doubles** and synthetic articles.
7. **Expose** through a RAP service or as an extraction view (see SAP-CDS-CDC-001).

## 9. Code examples

### 9.1 Variant with its generic article through released views

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail / fashion and vertical business |
| Target release | S/4HANA 2022 or higher (verify element names) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object: `ZI_RtlVariant` (CDS view entity) |
| Required released APIs | `I_Product`, `I_ProductDescription` (released in PCE list, SRC-RETAIL-024) |
| Clean Core | Level A: released views only |
| Known limitations | Element names `CrossPlantConfigurableProduct` (generic article link, `MARA-SATNR`) and the article category element require verification in ADT; the article category may be exposed in `I_ProductRetail` instead of `I_Product` |
| Verification | Requires target-system verification |

```cds
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Retail variant with generic article (example)'
define view entity ZI_RtlVariant
  as select from I_Product as Variant
    inner join   I_Product as Generic
      on Generic.Product = Variant.CrossPlantConfigurableProduct   -- verify: maps MARA-SATNR
  association [0..1] to I_ProductDescription as _VariantText
    on  _VariantText.Product  = $projection.Variant
    and _VariantText.Language = $session.system_language
{
  key Variant.Product         as Variant,
      Generic.Product         as GenericArticle,
      Variant.ProductGroup    as MerchandiseCategory,
      Variant.ProductType     as ProductType,
      Variant.BaseUnit        as BaseUnit,
      Variant.ProductStandardID as Gtin,                     -- verify: main EAN/GTIN element
      _VariantText
}
where Variant.CrossPlantConfigurableProduct <> ''
```

### 9.2 Generic article with variant count (aggregation for planning grain)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail / fashion and vertical business |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom objects: `ZI_RtlVariant` (9.1), `ZI_RtlGenericSummary` |
| Required released APIs | Through `ZI_RtlVariant` only |
| Clean Core | Level A |
| Known limitations | Counts variants that exist in the article master, not listed or active variants |
| Verification | Illustrative or pseudocode |

```cds
@AccessControl.authorizationCheck: #NOT_REQUIRED   -- inherits nothing; add DCL in real code
@EndUserText.label: 'Generic article summary (example)'
define view entity ZI_RtlGenericSummary
  as select from ZI_RtlVariant
{
  key GenericArticle,
      MerchandiseCategory,
      count( distinct Variant ) as VariantCount
}
group by GenericArticle, MerchandiseCategory
```

### 9.3 Informative characteristics of a variant (class type 026)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (classification) |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object: `ZI_RtlArticleInfoCharc` |
| Required released APIs | `I_ClfnObjectCharcValue`, `I_ClfnCharacteristic` (released, SRC-RETAIL-024) |
| Clean Core | Level A |
| Known limitations | Element names of the classification views (`ClfnObjectID`, `ClfnObjectTable`, `ClassType`, `CharcInternalID`, `CharcValue`, `Characteristic`) require verification in ADT; returns class type 026 values only, not variant-creating values |
| Verification | Requires target-system verification |

```cds
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Informative article characteristics (example)'
define view entity ZI_RtlArticleInfoCharc
  as select from I_ClfnObjectCharcValue as Val
    inner join   I_ClfnCharacteristic   as Charc
      on Charc.CharcInternalID = Val.CharcInternalID
{
  key Val.ClfnObjectID            as Article,        -- verify object key format for MARA objects
  key Charc.Characteristic        as Characteristic,
  key Val.CharcValuePositionNumber as ValuePosition, -- verify element name
      Val.CharcValue              as CharacteristicValue
}
where Val.ClfnObjectTable = 'MARA'
  and Val.ClassType       = '026'
```

### 9.4 Wrapper for variant-creating values (classic layer, released to your own code)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail / fashion and vertical business |
| Target release | S/4HANA 2022 or higher, on-premise or private cloud |
| ABAP language version | Standard ABAP (wrapper), consumed from ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects: `ZIF_RTL_VARIANT_VALUES`, `ZCL_RTL_VARIANT_VALUES` |
| Required released APIs | None available for this data (2026-12-15) |
| Clean Core | Level C inside the wrapper (reads internal configuration tables); consumers stay Level A if the wrapper is released for cloud development in your namespace |
| Known limitations | Table and field names `IBIN`, `IBINVALUES`, `IBSYMBOL`, `ATINN`, `ATWRT`, `INSTANCE`, `OBJKEY` are common practice and require verification; check SAP's own configuration read APIs first |
| Verification | Illustrative or pseudocode |

```abap
INTERFACE zif_rtl_variant_values PUBLIC.
  TYPES: BEGIN OF ty_value,
           variant        TYPE matnr,
           characteristic TYPE c LENGTH 30,
           value          TYPE c LENGTH 70,
         END OF ty_value,
         tt_value TYPE STANDARD TABLE OF ty_value WITH EMPTY KEY,
         tt_matnr TYPE STANDARD TABLE OF matnr WITH EMPTY KEY.

  "! Returns variant-creating values (for example colour, size) of variants
  METHODS get_values
    IMPORTING it_variants      TYPE tt_matnr
    RETURNING VALUE(rt_values) TYPE tt_value.
ENDINTERFACE.

CLASS zcl_rtl_variant_values DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_rtl_variant_values.
ENDCLASS.

CLASS zcl_rtl_variant_values IMPLEMENTATION.
  METHOD zif_rtl_variant_values~get_values.
    " Illustrative only: verify the configuration tables and keys in your release.
    " Prefer an SAP configuration read API if one exists in your system.
    CHECK it_variants IS NOT INITIAL.
    SELECT ib~objkey   AS variant,
           ca~atnam    AS characteristic,
           sy~atwrt    AS value
      FROM ibin AS ib
      INNER JOIN ibinvalues AS iv ON iv~in_recno = ib~in_recno
      INNER JOIN ibsymbol   AS sy ON sy~symbol_id = iv~symbol_id
      INNER JOIN cabn       AS ca ON ca~atinn     = sy~atinn
      FOR ALL ENTRIES IN @it_variants
      WHERE ib~objkey = @it_variants-table_line
      INTO TABLE @rt_values.
  ENDMETHOD.
ENDCLASS.
```

### 9.5 Reading generic articles and variants in ABAP Cloud

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail / fashion and vertical business |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom objects: `ZI_RtlVariant`, `ZCL_RTL_STYLE_READER` |
| Required released APIs | Through `ZI_RtlVariant` |
| Clean Core | Level A |
| Known limitations | No paging; large generic articles are fine, full scans of all articles are not |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_rtl_style_reader DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_style,
             generic_article TYPE c LENGTH 40,
             variants        TYPE STANDARD TABLE OF zi_rtlvariant WITH EMPTY KEY,
           END OF ty_style.
    METHODS read_style
      IMPORTING iv_generic      TYPE ty_style-generic_article
      RETURNING VALUE(rs_style) TYPE ty_style.
ENDCLASS.

CLASS zcl_rtl_style_reader IMPLEMENTATION.
  METHOD read_style.
    rs_style-generic_article = iv_generic.
    SELECT FROM zi_rtlvariant
      FIELDS *
      WHERE genericarticle = @iv_generic
      ORDER BY variant
      INTO TABLE @rs_style-variants.
  ENDMETHOD.
ENDCLASS.
```

### 9.6 Classic anti-example for remediation

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Tables `MARA`, `MAKT` |
| Required released APIs | None (this is what to replace) |
| Clean Core | Level C (direct table read); replace with 9.1 |
| Known limitations | Language hard-coded; no authorisation |
| Verification | Illustrative or pseudocode |

```abap
" Typical legacy code found in retail systems: replace with ZI_RtlVariant
SELECT m~matnr, m~satnr, m~matkl, t~maktx
  FROM mara AS m
  LEFT OUTER JOIN makt AS t ON t~matnr = m~matnr AND t~spras = 'E'
  WHERE m~satnr = @lv_generic
    AND m~attyp = '02'
  INTO TABLE @DATA(lt_variants).
```

## 10. Explanation of the code

- **9.1** joins `I_Product` to itself. The variant's generic link (`SATNR`) is the only relationship
  you need for the style hierarchy. The `where` clause keeps only articles with a generic article, which
  for retail means variants; single articles are excluded. If your release exposes the article category
  in `I_ProductRetail`, add an association and filter on the variant category instead.
- **9.2** shows the aggregation you need before deciding the IBP grain: styles with hundreds of
  variants are candidates for colour-level planning.
- **9.3** reads only informative characteristics, because variant-creating values are not in the
  classification value table for variants (SRC-RETAIL-016).
- **9.4** isolates the classic access to the configuration layer in one wrapper with a narrow
  interface, so the rest of the code can stay ABAP Cloud. This follows SAP-CC-WRAPPER-001.
- **9.5** is the consumer side: plain ABAP SQL on a custom view built on released views.
- **9.6** is the pattern to find with ATC and replace: direct reads of `MARA` are classified
  `notToBeReleased` with `I_Product*` successors (SRC-RETAIL-024).

## 11. Diagrams

See section 5 (class diagram and variant creation sequence). The read layer:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph SAP[SAP released]
    P[I_Product]
    PR[I_ProductRetail]
    PP[I_ProductPlantBasic]
    CL[I_ClfnObjectCharcValue]
    S[I_Site]
  end
  subgraph CUST[Custom read layer]
    W[ZCL_RTL_VARIANT_VALUES<br/>wrapper, Level C inside]
    V1[ZI_RtlVariant]
    V2[ZI_RtlGenericSummary]
    V3[ZI_RtlArticleInfoCharc]
  end
  P --> V1 --> V2
  PR -.-> V1
  CL --> V3
  W --> APP[RAP service / IBP feed / e-commerce export]
  V1 --> APP
  V3 --> APP
  PP --> APP
  S --> APP
```

## 12. Best practices

- Model the grain explicitly: generic, variant, variant x site, variant x site x segment.
- Use released views first; isolate every gap in a small, documented wrapper.
- Never write article tables; use the BAPI or IDoc in classic code, the RAP BO where it supports retail
  articles, and the Product SOAP API in the public edition.
- Keep variant-creating characteristics minimal; put volatile attributes in informative
  characteristics or custom fields.
- Filter site-level article data by listing validity.
- Treat segmentation fields as part of the key in any stock or availability logic.
- Document which article categories each custom object supports, and reject the others explicitly.

## 13. Common mistakes

- Reading variant colour and size from `AUSP` and getting empty results (SRC-RETAIL-016).
- Treating the generic article as stockable; it has no stock, only its variants do.
- Ignoring structured articles: prepack quantities counted twice (prepack and components).
- Sending all article x site combinations to a planning system instead of listed ones.
- Using the generic article's sales price for variants without checking the pricing profile.
- Changing segmentation assignment on articles in use (the system prevents it for a reason,
  SRC-RETAIL-019).

## 14. Anti-patterns

- A custom "style" table duplicating generic article data.
- Generating variants through direct table inserts or unreleased internal function modules.
- One giant custom CDS view joining article, site, listing, classification, prices and stock for every
  consumer.
- Copying the material master into a side-by-side database without a change-event or delta strategy.

## 15. Performance considerations

- `MARA` with variants grows with the variant matrix; `MARC`-like site data grows with listing.
- Push filters to the database: article category, merchandise category, listing validity, site.
- For counts and roll-ups, aggregate in CDS (9.2) rather than looping in ABAP.
- For extraction, prefer CDC-enabled views at a stable grain (SAP-CDS-CDC-001).
- Avoid `FOR ALL ENTRIES` with very large driver tables in the wrapper (9.4); chunk the input.
- See SAP-HANA-CDS-PERF-001 for join cardinality and view stacking.

## 16. Security considerations

- Authorisation objects for article maintenance and display typically use merchandise category and
  site; custom views must carry equivalent DCL rules.
- Supplier article data (purchase prices, info records) is commercially sensitive.
- E-commerce exports should never include purchase conditions.

## 17. Testing strategies

- Use the CDS test double framework for 9.1 to 9.3 with synthetic generic articles, variants and
  single articles (see SAP-ABAP-UNIT-001).
- Test each article category explicitly, including prepacks and displays.
- Test segmented articles in stock and availability logic.
- For the wrapper (9.4), test against a sandbox with real configuration data, because the internal
  tables cannot be doubled in ABAP Cloud.

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Check |
| --- | --- | --- |
| Variant attributes empty in a custom report | Reading `AUSP` for variant-creating values | Configuration instance tables, wrapper |
| Generic article shows stock | Report not filtering article category | `ATTYP` |
| Duplicate quantities | Structured articles exploded and counted | Explosion relevance, BOM |
| Missing articles in a store feed | Listing validity or listing procedure | Listing conditions, assortment users |
| Segment mismatch with MRP | Custom logic ignores segments | Segmentation strategy |
| Public edition article creation fails with OData API | Retail article not supported by OData Product API | SAP KBA 3761515 |

## 19. Alternatives and trade-offs

| Decision | Option A | Option B | Trade-off |
| --- | --- | --- | --- |
| Planning grain | Variant | Colour (aggregate sizes) | Accuracy vs volume and forecast noise |
| Variant values in feeds | Wrapper on configuration layer | Replicate to a custom table on change | Freshness vs simplicity and clean core |
| Article maintenance from external PIM | IDoc `ARTMAS` (classic) | Product SOAP API / RAP BO | Maturity vs clean core |
| Fashion attributes | Informative characteristics | Custom fields | Standard search and classification vs simpler extension |

## 20. Real-world enterprise scenarios

**E-commerce feed with colour and size (illustrative).** A retailer exports articles to its web shop.
The first version read `AUSP` for colour and size and produced empty values for all variants. The fix
was a wrapper on the configuration layer (9.4) plus a released-view-based layer for the rest (9.1, 9.3);
during the clean core review the wrapper was the only Level C object in the feed.

**Season carry-over (illustrative).** Basics were re-created every season as new generic articles to
get new season codes. Planning lost history every season. The redesign assigned existing generic
articles to additional seasons and kept article numbers stable; IBP history stayed intact.

## 21. Hands-on exercises

1. In a sandbox, create a generic article with two variant-creating characteristics and six variants;
   locate each row in `MARA`, `KSSK`, `AUSP` and the configuration tables.
2. Build `ZI_RtlVariant` and verify the element names in ADT (Element Info).
3. Write a data quality query that finds variants without a GTIN.
4. Classify five existing custom reports that read articles by clean core level.

## 22. Exercises with reference solutions

**Exercise 1.** Why can `AUSP` not give you a variant's size?
*Solution:* Variant-creating values belong to the variant's configuration instance; `AUSP` holds only
the generic article's value restrictions for those characteristics (SRC-RETAIL-016).

**Exercise 2.** A planner wants IBP forecasts by colour. What grain do you send, and how?
*Solution:* Send variant-level history with a colour attribute derived from the variant values (or
aggregate to colour in the feed), and model colour as an attribute in IBP so that planning can happen
at generic x colour while disaggregation to size uses proportional factors.

**Exercise 3.** The public edition rejects article creation through the OData Product API. What do you
use?
*Solution:* The Product SOAP API with communication arrangement SAP_COM_0009 (SRC-RETAIL-018).

**Exercise 4.** A report shows double stock for prepacks. Why?
*Solution:* It counts both the prepack article and its exploded components; use the explosion relevance
per application and count one level only.

## 23. Interview questions and answers

1. **What is the difference between a generic article and a variant?** The generic article is an
   abstract style with the configuration class and value restrictions; variants are the physical
   articles with their own numbers, linked by `SATNR` (SRC-RETAIL-016).
2. **Which class types are involved?** 300 for the configuration class (variant-creating
   characteristics) and 026 for merchandise categories and informative characteristics.
3. **Where are variant colour and size values stored?** In the configuration instance (IBase) of the
   variant, not in `AUSP` (SRC-RETAIL-016).
4. **How many variant-creating characteristics should you use?** SAP recommends at most three; the
   system allows five (SRC-RETAIL-016).
5. **Which released views do you use to read articles?** `I_Product`, `I_ProductRetail`,
   `I_ProductPlantBasic` and related views, `I_Site`, classification views (SRC-RETAIL-024).
6. **What is the successor of `BAPI_MATERIAL_MAINTAINDATA_RT`?** The Cloudification Repository names
   `I_ProductTP_2`; whether it supports all retail article functions must be verified (SRC-RETAIL-024).
7. **How do you create retail articles in the public edition?** Only with the Product SOAP API (SAP KBA
   3761515).
8. **What is segmentation and why must a developer care?** Splitting requirements and stock by segment
   values; custom stock and availability logic must respect segments or it will disagree with MRP and
   aATP (SRC-RETAIL-019).
9. **Explain segmentation scopes 1 and 2.** Scope 1 segments requirements and stock; scope 2 segments
   only requirements and uses common stock (SRC-RETAIL-019).
10. **What does the pricing profile do?** Controls whether variants are priced individually or inherit
    the generic article's sales price (SRC-RETAIL-016).
11. **Why does listing matter for interfaces?** It defines which article x site combinations exist;
    feeds must filter on it to keep volumes realistic.
12. **What are structured articles?** Sales sets, prepacks and displays, built from BOM components
    (SRC-RETAIL-017).
13. **How do you read informative characteristics in ABAP Cloud?** Through released `I_ClfnObject*`
    and `I_ClfnCharacteristic` views.
14. **What would you do if no released API covers a field?** Build a small wrapper following SAP
    guidance, release it for cloud development in your namespace, document it and track it for
    replacement.

## 24. Mastery checklist

- [ ] I can list all article categories and their data.
- [ ] I can find the tables for a generic article and its variants in a real system.
- [ ] I can build a variant view on released APIs and name its verification points.
- [ ] I can explain segmentation scopes and strategies.
- [ ] I can explain season fields and where they are used.
- [ ] I can choose the article creation API per deployment model.

## 25. Related topics

SAP-RETAIL-LANDSCAPE-001, SAP-SCM-PROCESSES-001, SAP-IBP-INTEGRATION-001, SAP-RETAIL-COOKBOOK-001,
SAP-CDS-VDM-001, SAP-CDS-CDC-001 (article per site extraction example), SAP-RAP-PROJECTS-001
(article enrichment project), SAP-CC-WRAPPER-001.

## 26. Official documentation and references

- SAP Learning, Creating a Generic Article (SRC-RETAIL-016).
- SAP Learning, Creating Products for Retail (3I1) (SRC-RETAIL-017).
- SAP KBA 3761515 (SRC-RETAIL-018).
- SAP Learning, Explaining Segmentation (SRC-RETAIL-019).
- SAP Learning, Comparing with FMS (SRC-RETAIL-021).
- Cloudification Repository, PCE list (SRC-RETAIL-024).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-High for the data model and API states; Medium for element names
- Verified against: SRC-RETAIL-016, SRC-RETAIL-017, SRC-RETAIL-018, SRC-RETAIL-019, SRC-RETAIL-021, SRC-RETAIL-024
- Not verified: element names in `I_Product`, `I_ProductRetail` and classification views; IBase value table names (`IBINVALUES`, `IBSYMBOL`); article-season table; `I_ProductTP_2` support for generic articles; article category codes `02`, `20`, `21` against domain values. No code was executed, syntax-checked or activated.
