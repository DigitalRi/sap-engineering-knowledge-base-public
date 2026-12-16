---
id: SAP-RAP-PROJECTS-001
title: Three enterprise-grade RAP projects - article enrichment, purchasing approval, supply-chain exception cockpit
domain: RAP
type: project
difficulty: advanced
priority: P0
prerequisites:
  - SAP-RAP-MANAGED-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-DRAFT-001
  - SAP-RAP-EML-001
related_topics:
  - SAP-RAP-OVERVIEW-001
  - SAP-RAP-MANAGED-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-RAP-DRAFT-001
  - SAP-RAP-EML-001
  - SAP-RAP-UNMANAGED-001
  - SAP-RAP-EVENTS-001
  - SAP-RAP-ODATA-001
  - SAP-RAP-TESTING-001
  - SAP-CLOUD-MODEL-001
  - SAP-INT-PATTERNS-001
  - SAP-RETAIL-ARTICLE-001
  - SAP-SCM-PROCESSES-001
  - SAP-IBP-MODEL-001
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Designed for S/4HANA 2023+ (on-premise/private cloud) or BTP ABAP environment; per-project limits stated in each project"
clean_core_status: context_dependent
verification_status: illustrative
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 60
tags: [rap, project, portfolio, retail, fashion, generic-article, variant, purchasing, approval, draft, business-events, supply-chain, exception-management, ibp, clean-core]
aliases: [RAP portfolio projects, RAP capstone, article enrichment app, purchase requisition approval app, exception cockpit]
sources: [SRC-RAP-001, SRC-RAP-002, SRC-RAP-004, SRC-RAP-006, SRC-RAP-007, SRC-RAP-008, SRC-RAP-016, SRC-RAP-019, SRC-RAP-020, SRC-RAP-022, SRC-RAP-023, SRC-RAP-024, SRC-CC-001, SRC-CC-002]
---

# Three enterprise-grade RAP projects

> **Illustrative, not activated or tested in SAP.** The listed editions and release are design targets, not proven minimums. Check [exact syntax, dependencies and target evidence](../30-Code-Examples/01-target-verification.md) before copying.

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | About 60 hours for all three (P1 15 h, P2 20 h, P3 25 h); at 10 h/week about 6 weeks |
| Market relevance | High - the three domains (retail master data, procurement, supply chain) are where S/4HANA customers build most custom transactional apps. |
| Future relevance | High - the scenarios teach ABAP Cloud patterns. Moving one to another edition or BTP requires a separate check of release state, available APIs, behavior features, bindings and authorization. |
| Clean Core relevance | Level A by design; one deliberate Level B variant in project 2 for releases without the released purchase requisition BO. |
| Products and releases | S/4HANA 2023+ on-premise/private cloud; BTP ABAP environment for the parts that do not need S/4HANA data |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment (per project) |

## How to use this document

The three projects grow in complexity. Each one uses a different mix of RAP
features so that, together, they cover the RAP scope in section 4.6 of the
specification:

| Feature | P1 Article enrichment | P2 Purchasing approval | P3 Exception cockpit |
| --- | --- | --- | --- |
| Implementation type | Managed | Managed with additional save | Managed + unmanaged query part |
| Hierarchy | 3 levels (generic, variant, attribute) | 2 levels | 2 levels + read-only source data |
| Draft | Yes | Yes | No (deliberately) |
| Numbering | Managed UUID + semantic key | Managed UUID + number range in late phase | Managed UUID |
| Actions | Instance, internal | Instance with parameter, factory, internal | Instance, static, repeated mass actions |
| Feature control | Instance | Instance + global authorization | Instance |
| Determine action | Completeness check | Prepare | - |
| Side effects | Yes | Yes | - |
| Business events | Released | Approved, Rejected | AlertCreated, AlertResolved |
| Event consumption | - | Local handler (follow-up PR) | External (Event Mesh) |
| Services | OData V4 UI | OData V4 UI | OData V4 UI + OData V4 Web API |
| Integration with standard | Read released product views | Released PR BO or BAPI wrapper | Inbound from planning (IBP) via API |
| Background processing | - | - | Application job + background processing |

Every project section uses the same structure, matching the project
checklist of the specification: business requirement, functional and
technical specification, architecture, data model, object inventory,
prerequisites, implementation steps, source code, tests and synthetic test
data, edge cases, security, performance, Clean Core assessment, deployment,
troubleshooting, acceptance criteria, improvements and portfolio guidance.

> **Recommended practice:** Build P2 first if you have only one evening a
> week: its complete source is already in
> [`30-Code-Examples/rap/`](../30-Code-Examples/rap/zr_pra_request.asbdef)
> and the other modules explain it line by line.

### Environment availability

| Project | Free or trial environment | Licensed S/4HANA needed |
| --- | --- | --- |
| P1 Article enrichment | Core BO with own tables runs in the BTP ABAP environment trial | Reading real generic/variant articles and the S/4HANA product master |
| P2 Purchasing approval | BO, draft, actions, events and tests run in the BTP ABAP environment trial | Creating real purchase requisitions (released PR BO or BAPI) |
| P3 Exception cockpit | BO, actions, Web API and synthetic alert feed run in the trial | Reading real stock/supply data; IBP connectivity; Event Mesh / Advanced Event Mesh |

> **Unverified:** Trial feature scope changes. Check the current SAP BTP
> trial terms for the ABAP environment before planning (no source read on
> this in the session).

### Code labelling

All code in this document and in `30-Code-Examples/rap/` is **illustrative**:
written against SAP documentation and SAP sample repositories, **never
executed, syntax-checked or activated**. Names of SAP-delivered objects that
were not checked against a system are marked *requires verification*.

---

## Project 1 - Retail article enrichment app (generic and variant articles)

### P1.1 Business requirement

A fashion retailer creates generic articles (style) with variants (colour x
size) in S/4HANA. Before a season, merchandisers enrich each style with
marketing texts, sustainability attributes and channel-specific data. Today
this happens in spreadsheets and is loaded with a custom program. The
business wants an app where merchandisers enrich a style and its variants,
see a completeness score, and **release** the style to the e-commerce team.

### P1.2 Functional specification

- List report of enrichment documents with filters: season, brand,
  merchandise category, status, completeness.
- Object page: header (style number, description, season, status,
  completeness with criticality), sections for marketing text, sustainability
  attributes, and a variant table.
- Variant object page: colour, size, EAN (read-only, from article master),
  channel availability flags, variant-specific attributes.
- Attribute table per variant (attribute code, value, unit), with value help
  from a custom attribute catalogue.
- Actions: *Check completeness* (shows missing items), *Release* (only when
  completeness = 100 %), *Reopen* (only for released styles, only for
  merchandising leads).
- Draft so that a merchandiser can work over several days.
- Event *Released* for the e-commerce integration.

### P1.3 Technical specification

- Managed BO `ZR_AEN_Style` (root) - `ZR_AEN_Variant` (child) -
  `ZR_AEN_Attribute` (grandchild, association to root for lock and
  authorization dependency).
- Managed UUID keys; semantic key = style article number (`StyleArticle`),
  which references the generic article in S/4HANA.
- The enrichment BO does **not** change the article master. It stores
  enrichment data in custom tables and reads master data through released
  CDS views (*requires verification* of view names, for example
  `I_Product` and related released product views).
- Completeness is calculated by a determination on save and by a determine
  action `checkCompleteness` that the UI calls on demand.
- Draft with total ETag on the root, `lock master` on the root,
  `lock dependent` on children.

> **Expert judgment:** Storing enrichment separately is the Clean Core
> choice. Writing directly into article master tables (MARA, MAKT and so on)
> would be Level D. If the enriched data must later flow into the standard
> article, use a released API for product/article maintenance in a separate,
> asynchronous step - which API is suitable for retail articles in your
> release *requires verification*.

### P1.4 Architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph S4[S/4HANA]
    ART[Generic and variant articles<br/>standard master data]
    RV[Released product CDS views<br/>requires verification]
    BO[ZR_AEN_Style BO<br/>managed + draft]
    T[(ZAEN_* tables)]
    EV[Event Released]
  end
  UI[Fiori elements V4<br/>Merchandiser app] --> SRV[ZUI_AEN_STYLE_O4]
  SRV --> BO
  BO --> T
  BO -->|read| RV
  RV --> ART
  BO --> EV
  EV --> EM[Event Mesh / Advanced Event Mesh]
  EM --> ECOM[E-commerce platform]
```

### P1.5 Data model

| Entity | Table | Key | Main fields |
| --- | --- | --- | --- |
| Style (root) | `zaen_style` | `style_uuid` | `style_article`, `season`, `brand`, `matkl_group`, `status` (N new, C checked, R released), `completeness` (0-100), `marketing_text` (string), `care_text`, `recycled_share`, admin fields, `local_last_changed_at`, `last_changed_at` |
| Variant | `zaen_variant` | `variant_uuid` | `parent_uuid`, `variant_article`, `colour`, `size`, `ean`, `online_flag`, `store_flag` |
| Attribute | `zaen_attr` | `attr_uuid` | `variant_uuid`, `root_uuid`, `attr_code`, `attr_value`, `unit` |
| Attribute catalogue | `zaen_attr_cat` | `attr_code` | `description`, `mandatory`, `data_type` |

Draft tables: `zaen_style_d`, `zaen_variant_d`, `zaen_attr_d` (generated
from ADT, with the draft admin include).

> **Expert judgment:** `root_uuid` on the attribute avoids a two-step path
> for lock and authorization dependency (`lock dependent by _Style`). SAP's
> RAP documentation requires an association to the lock master for
> grandchildren; the denormalised key keeps that association simple.

### P1.6 Object inventory

| Object | Name | Type |
| --- | --- | --- |
| Tables | `ZAEN_STYLE`, `ZAEN_VARIANT`, `ZAEN_ATTR`, `ZAEN_ATTR_CAT` + draft tables | DDIC tables |
| Base views | `ZR_AEN_Style`, `ZR_AEN_Variant`, `ZR_AEN_Attribute` | CDS view entities |
| Value help | `ZI_AEN_AttrCatalogVH` | CDS view entity |
| Projections | `ZC_AEN_Style`, `ZC_AEN_Variant`, `ZC_AEN_Attribute` | CDS projection views |
| Metadata extensions | one per projection | DDLX |
| BDEF | `ZR_AEN_STYLE`, `ZC_AEN_STYLE` | Behavior definitions |
| Behavior pool | `ZBP_R_AEN_STYLE` | ABAP class |
| Event parameter | `ZD_AEN_ReleasedEvt` | Abstract entity |
| Service | `ZUI_AEN_STYLE`, binding `ZUI_AEN_STYLE_O4` | Service definition / binding |
| Authorization | `ZAEN_BRAND` (field BRAND, ACTVT), DCL `ZR_AEN_STYLE` | Authorization object, access control |

### P1.7 Development prerequisites

- S/4HANA 2023+ with retail article data for the full scope, or BTP ABAP
  environment for the BO with synthetic article numbers.
- ADT; a package in a software component with ABAP for Cloud Development.
- Knowledge from [SAP-RAP-MANAGED-001](02-managed-business-objects.md),
  [SAP-RAP-DRAFT-001](04-draft-handling.md),
  [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md).

### P1.8 Implementation steps

1. Create tables; generate draft tables later from the BDEF quick fix.
2. Create base views with compositions `_Variant` and `_Attribute`; add
   `_Style` association on the attribute view.
3. Write the BDEF (below); let ADT generate the behavior pool.
4. Implement `setInitialValues` (status N), `calcCompleteness`
   (determination on save and inside the determine action), validations
   `validateSeason`, `validateMandatoryAttributes`.
5. Implement actions `release` and `reopen`, instance feature control.
6. Raise `Released` in `save_modified` (additional save).
7. Projections, metadata extensions (criticality on completeness), service,
   binding, preview.
8. Write ABAP Unit tests (handler tests and EML tests with a transactional
   buffer double, see [SAP-RAP-TESTING-001](10-rap-testing.md)).
9. Create event binding and channel binding for `Released` (see
   [SAP-RAP-EVENTS-001](07-business-events.md)).

### P1.9 Source code (excerpts)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud, BTP ABAP environment |
| Required objects | Tables and views from the object inventory |
| Required released APIs | Product CDS views (names require verification) |
| Clean Core | Level A |
| Known limitations | Excerpt; the draft determine action syntax follows the BDL cheat sheet (SRC-RAP-016) |
| Verification | Illustrative or pseudocode |

```abap
managed with additional save implementation in class zbp_r_aen_style unique;
strict ( 2 );
with draft;

define behavior for ZR_AEN_Style alias Style
persistent table zaen_style
draft table zaen_style_d
etag master LocalLastChangedAt
lock master total etag LastChangedAt
authorization master ( instance )
{
  create; update ( features : instance ); delete ( features : instance );
  association _Variant { create ( features : instance ); with draft; }

  field ( numbering : managed, readonly ) StyleUUID;
  field ( readonly ) Status, Completeness, LocalLastChangedAt, LastChangedAt;
  field ( mandatory ) StyleArticle, Season;

  determination setInitialValues on modify { create; }
  determination calcCompleteness on save { create; update; }
  validation validateSeason on save { create; field Season; }
  validation validateMandatoryAttributes on save { create; update; }

  action ( features : instance ) release result [1] $self;
  action ( features : instance ) reopen  result [1] $self;

  draft action Resume; draft action Edit; draft action Activate optimized; draft action Discard;
  draft determine action checkCompleteness
  {
    determination calcCompleteness;
    validation validateSeason;
    validation validateMandatoryAttributes;
    validation Attribute~validateValue;
  }

  event Released parameter ZD_AEN_ReleasedEvt;

  side effects { field MarketingText affects field Completeness;
                 action release affects field Status, permissions ( action reopen ); }

  mapping for zaen_style corresponding;
}

define behavior for ZR_AEN_Variant alias Variant
persistent table zaen_variant
draft table zaen_variant_d
lock dependent by _Style
authorization dependent by _Style
etag master LocalLastChangedAt
{
  update; delete;
  field ( readonly ) StyleUUID, VariantArticle, Ean;
  association _Style { with draft; }
  association _Attribute { create; with draft; }
  mapping for zaen_variant corresponding;
}

define behavior for ZR_AEN_Attribute alias Attribute
persistent table zaen_attr
draft table zaen_attr_d
lock dependent by _Style
authorization dependent by _Style
etag master LocalLastChangedAt
{
  update; delete;
  field ( readonly ) VariantUUID, StyleUUID;
  validation validateValue on save { create; field AttrCode, AttrValue; }
  association _Style { with draft; }
  association _Variant { with draft; }
  mapping for zaen_attr corresponding;
}
```

Completeness calculation (handler excerpt):

```abap
METHOD calccompleteness.
  READ ENTITIES OF zr_aen_style IN LOCAL MODE
    ENTITY Style FIELDS ( MarketingText CareText RecycledShare ) WITH CORRESPONDING #( keys )
      RESULT DATA(styles)
    ENTITY Style BY \_Variant FIELDS ( VariantUUID ) WITH CORRESPONDING #( keys )
      RESULT DATA(variants) LINK DATA(variant_links).

  LOOP AT styles ASSIGNING FIELD-SYMBOL(<style>).
    DATA(score) = 0.
    score += COND #( WHEN <style>-MarketingText IS NOT INITIAL THEN 40 ).
    score += COND #( WHEN <style>-CareText      IS NOT INITIAL THEN 20 ).
    score += COND #( WHEN <style>-RecycledShare IS NOT INITIAL THEN 10 ).
    score += COND #( WHEN line_exists( variant_links[ source-%tky = <style>-%tky ] ) THEN 30 ).

    MODIFY ENTITIES OF zr_aen_style IN LOCAL MODE
      ENTITY Style UPDATE FIELDS ( Completeness )
      WITH VALUE #( ( %tky = <style>-%tky  Completeness = score ) ).
  ENDLOOP.
ENDMETHOD.
```

> **Expert judgment:** The scoring rule is a placeholder. In a real project,
> drive mandatory attributes from the attribute catalogue per merchandise
> category so that business users, not developers, change the rules.

### P1.10 Test cases and synthetic test data

| ID | Case | Data | Expected |
| --- | --- | --- | --- |
| P1-T1 | Create style, no variants | Style `STY-1001`, season `SS27` | Completeness 70 or less, status N |
| P1-T2 | Release incomplete style | `STY-1001` with completeness 70 | `release` disabled by feature control; EML call gets `failed` |
| P1-T3 | Release complete style | `STY-1002` with texts, 3 variants (`RED/S`, `RED/M`, `BLUE/S`) | Status R, `Released` raised once |
| P1-T4 | Invalid season | season `XX99` | Validation message on field Season |
| P1-T5 | Mandatory attribute missing | Catalogue `FIBRE` mandatory, variant without it | Validation message on attribute path |
| P1-T6 | Reopen without lead authorization | User without ACTVT 'reopen' | Action disabled; authorization failure |
| P1-T7 | Concurrent edit | Two users edit `STY-1002` | Second user gets lock/draft message |

All article numbers, EANs and brands are synthetic.

### P1.11 Edge cases

- A variant is deleted in the article master after enrichment started -
  show it as obsolete (read-only), do not delete enrichment silently.
- Very large styles (hundreds of variants in some categories): paging in the
  variant table; avoid per-variant reads in loops.
- Translation of marketing text: one language in this version; plan a text
  child entity per language as an improvement.

### P1.12 Security requirements

- Authorization object `ZAEN_BRAND` (brand, activity) checked in instance
  authorization and in DCL for reads.
- Release and reopen as separate activities.
- No direct write to standard article tables.

### P1.13 Performance considerations

- Read master data via released views with filters on style; avoid joining
  all variants of all styles in the list report.
- Calculate completeness on save, store it - do not calculate it in a CDS
  view for the list report.

### P1.14 Clean Core assessment

| Aspect | Level | Note |
| --- | --- | --- |
| Custom BO, tables, service | A | ABAP Cloud |
| Reading article master | A if released views are used; C if classic tables are read | Check released view coverage for retail-specific fields |
| Writing back to article master | Out of scope; would need a released API | Never by table update |

### P1.15 Deployment approach

Transport via gCTS or classic CTS (on-premise); deploy the Fiori app with
SAP Fiori tools; event binding and channel configuration per landscape.

### P1.16 Troubleshooting

| Symptom | Cause |
| --- | --- |
| Release button always disabled | Feature control reads draft completeness before the determine action ran |
| Attributes not saved | Missing `with draft` on the association |
| Event not received | Event binding not created or channel not active |

### P1.17 Acceptance criteria

- All P1 test cases pass in ABAP Unit or manual tests.
- A merchandiser can enrich and release a style with three variants in
  under five minutes.
- ATC with the Clean Core check variant reports no findings above Level A
  for the custom objects (see [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)).

### P1.18 Possible improvements

Multi-language texts; image links; AI-assisted text suggestions (keep the
human release step); mass release action for a season.

### P1.19 Portfolio presentation guidance

Show the three-level composition, the completeness determine action in the
UI, and the Clean Core argument for separate enrichment storage. Explain the
retail domain (generic versus variant article) in two sentences; reviewers
outside retail need that context.

---

## Project 2 - Purchasing approval app with draft and events

### P2.1 Business requirement

Requesters in a company need a simple app to request goods and services.
Requests above a value limit need approval by a purchasing manager. After
approval, the system creates a purchase requisition in S/4HANA so that
purchasing can continue in the standard process. Requesters must be able to
save incomplete requests and continue later.

### P2.2 Functional specification

- Requester list report and object page; items table with quantity, price,
  material or free text.
- Actions: *Submit* (requester), *Approve* and *Reject* with comment
  (approver), *Copy request* (requester).
- Status flow: Open -> Submitted -> Approved or Rejected.
- Total amount recalculated when items change (side effect in the UI).
- Draft for the requester.
- After approval: purchase requisition created asynchronously; requisition
  number stored on the request; failure visible in the app.

### P2.3 Technical specification

This is the reference BO used across the RAP modules:

- Managed with additional save, strict mode 2, draft; root `ZR_PRA_Request`,
  child `ZR_PRA_Item` ([BDEF](../30-Code-Examples/rap/zr_pra_request.asbdef)).
- Managed UUID plus readable `RequestID` drawn from a number range in the
  late phase (`setRequestId` on save).
- Events `Approved` and `Rejected` raised in `save_modified`.
- A local event handler consumes `Approved` and creates the purchase
  requisition:
  - **Level A variant**: through the released purchase requisition BO
    (`I_PurchaseRequisitionTP`) with EML (SRC-RAP-024).
  - **Level B variant**: through a wrapper around `BAPI_PR_CREATE`
    (SRC-RAP-022, SRC-RAP-023), described in
    [SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md).

> **Unverified:** Whether a local event handler may call a second BO with
> `MODIFY ENTITIES` and `COMMIT ENTITIES` must be checked against the rules
> for local event handlers in your release. SAP documentation describes that
> handlers run after the commit of the raising BO and that they need
> `cl_abap_tx` phase control before database changes
> (SRC-RAP-002, SRC-RAP-013). If committing another BO there is not
> allowed, start a background process (bgPF) from the handler instead.

### P2.4 Architecture

```mermaid
sequenceDiagram
  participant R as Requester (Fiori V4)
  participant BO as ZR_PRA_Request
  participant A as Approver (Fiori V4)
  participant H as Local event handler
  participant PR as Released PR BO or BAPI wrapper
  R->>BO: create draft, add items, Prepare, Activate
  R->>BO: submit
  A->>BO: approve(comment)
  BO->>BO: save_modified: RAISE ENTITY EVENT Approved
  BO-->>H: after commit: on_approved
  H->>PR: create purchase requisition
  PR-->>H: PR number or messages
  H->>BO: store PR number / error status (separate LUW)
```

### P2.5 Data model

See [`zpra_tables.astabl`](../30-Code-Examples/rap/zpra_tables.astabl):
request header (`zpra_req`), items (`zpra_item`), draft tables, and a log
table (`zpra_log`). Add two fields for this project: `pr_number` and
`pr_status` (blank, C created, E error) on the header.

### P2.6 Object inventory

All files in [`30-Code-Examples/rap/`](../30-Code-Examples/rap/zr_pra_request.asbdef):

| Object | File |
| --- | --- |
| Tables | `zpra_tables.astabl` |
| Base views | `zr_pra_request.asddls`, `zr_pra_item.asddls` |
| Access control | `zr_pra_request.asdcls` |
| Abstract entities | `zd_pra_parameters.asddls` |
| Projections + MDE | `zc_pra_request.asddls`, `zc_pra_request.asddlxs` |
| BDEFs | `zr_pra_request.asbdef`, `zc_pra_request.asbdef` |
| Behavior pool | `zbp_r_pra_request.abap`, `zbp_r_pra_request.locals_imp.abap` |
| Tests | `zbp_r_pra_request.testclasses.abap` |
| Event handler | `zcl_pra_event_handler.abap` |
| EML consumer demo | `zcl_pra_eml_demo.abap` |
| Level B wrapper | `zcl_pra_pr_wrapper.abap` |
| Unmanaged-save variant | `zbp_r_pra_cart.locals_imp.abap` |

### P2.7 Development prerequisites

- S/4HANA 2023+ for the released PR BO variant (availability of
  `I_PurchaseRequisitionTP` and its fields in your release *requires
  verification*); any S/4HANA release with RAP for the BAPI variant.
- Authorizations for purchase requisitions (SRC-RAP-024 names
  `M_BANF_BSA`, `M_BANF_EKG`, `M_BANF_EKO`).
- Number range object `ZPRA_REQ` (customer object).

### P2.8 Implementation steps

1. Build the BO as in [SAP-RAP-MANAGED-001](02-managed-business-objects.md).
2. Add behavior as in [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md).
3. Enable draft as in [SAP-RAP-DRAFT-001](04-draft-handling.md).
4. Build the service as in [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md).
5. Add events and the handler as in [SAP-RAP-EVENTS-001](07-business-events.md).
6. Implement PR creation in the handler:
   - Level A: EML `MODIFY ENTITIES OF I_PurchaseRequisitionTP ... CREATE`
     with `%cid` and items, then commit; late numbering returns a `%pid`
     that is converted to the final key in the save phase (SRC-RAP-024).
   - Level B: call `ZCL_PRA_PR_WRAPPER` with `test_run = abap_false` in a
     context that allows a commit.
7. Store the PR number and status back on the request through EML in the
   handler's own LUW (or through the background process).
8. Tests: handler tests, EML tests, event test environment.

### P2.9 Source code

See the linked files. Excerpt of the Level A PR creation in the handler:

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | S/4HANA 2023+ (requires verification) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud |
| Required objects | `ZR_PRA_Request`, handler `ZCL_PRA_EVENT_HANDLER` |
| Required released APIs | `I_PurchaseRequisitionTP` (BO), child entity and field names require verification |
| Clean Core | Level A |
| Known limitations | Field names follow SRC-RAP-024 as read; whether this may run in a local event handler requires verification (see note above) |
| Verification | Requires target-system verification |

```abap
METHOD create_pr_for_request.
  " items = items of the approved request (read before). Plant and
  " PurchasingGroup are item fields added for this project; the PR field
  " names on the right side require verification.
  MODIFY ENTITIES OF i_purchaserequisitiontp
    ENTITY PurchaseRequisition
      CREATE FIELDS ( PurchaseRequisitionType )
      WITH VALUE #( ( %cid = 'PR1'  PurchaseRequisitionType = 'NB' ) )
      CREATE BY \_PurchaseRequisitionItem
      FIELDS ( Material Plant RequestedQuantity BaseUnit
               PurchasingGroup PurReqnItemCurrency ItemNetAmount )
      WITH VALUE #( ( %cid_ref = 'PR1'
                      %target  = VALUE #( FOR i IN items INDEX INTO idx
                                   ( %cid              = |ITEM{ idx }|
                                     Material          = i-Material
                                     Plant             = i-Plant
                                     RequestedQuantity = i-Quantity
                                     BaseUnit          = i-Unit
                                     PurchasingGroup   = i-PurchasingGroup
                                     PurReqnItemCurrency = i-CurrencyCode
                                     ItemNetAmount     = i-NetPrice ) ) ) )
    MAPPED DATA(mapped) FAILED DATA(failed) REPORTED DATA(reported).

  IF failed IS INITIAL.
    COMMIT ENTITIES BEGIN RESPONSE OF i_purchaserequisitiontp
      FAILED DATA(failed_late) REPORTED DATA(reported_late).
    " Final PR number: CONVERT KEY OF i_purchaserequisitiontp FROM %pid ... (SRC-RAP-024)
    COMMIT ENTITIES END.
  ENDIF.
ENDMETHOD.
```

### P2.10 Test cases and synthetic test data

| ID | Case | Data | Expected |
| --- | --- | --- | --- |
| P2-T1 | Submit with items | Request in company code `1010`, 2 items, total 1,200.00 EUR | Status S |
| P2-T2 | Submit without items | Empty request | Validation `validateHasItems` fails |
| P2-T3 | Reject without comment | Submitted request | Action fails, message on ApprovalComment |
| P2-T4 | Approve | Submitted request | Status A, event `Approved` raised once with total and currency |
| P2-T5 | Invalid company code | `9999` | Validation message on CompanyCode |
| P2-T6 | Copy request | Approved request | New request in status O with copied items, draft or active per `%is_draft` |
| P2-T7 | PR creation fails | Plant not in company code | `pr_status = E`, message visible on request |
| P2-T8 | Approver without authorization | User without `ZPRA_APPR` | approve disabled / authorization failure |

Company code `1010` and all materials are synthetic; replace with
values from your sandbox. Automated versions of T1, T3, T4 and T5 are in
[`zbp_r_pra_request.testclasses.abap`](../30-Code-Examples/rap/zbp_r_pra_request.testclasses.abap).

### P2.11 Edge cases

- Approver edits the request (should not be possible: feature control makes
  the request read-only after submit).
- Request approved twice by two approvers at the same time: ETag and lock
  prevent the second approval.
- PR creation succeeds but storing the PR number fails: the handler must
  be idempotent - check for an existing PR (for example by a reference on
  the PR item) before creating another.
- Currency change on a draft with items: side effect recalculates total.

### P2.12 Security requirements

- Global authorization for create (`ZPRA_CC`), instance authorization for
  update/delete/approve (`ZPRA_APPR`), DCL for read.
- Segregation of duties: approver must not be the requester - add a
  validation on `approve` (improvement listed below).
- PR creation runs with the authorizations of the user in whose context the
  handler runs; document that context for auditors.

### P2.13 Performance considerations

- Total recalculation reads items once per request, not per item.
- Event handler work is asynchronous; the approver's save does not wait for
  PR creation.

### P2.14 Clean Core assessment

| Variant | Level | Reason |
| --- | --- | --- |
| Released PR BO via EML | A | Released API, ABAP Cloud |
| BAPI wrapper | B | Classic API via wrapper, Standard ABAP (SRC-CC-001) |
| Direct table insert into PR tables | D | Never |

### P2.15 Deployment approach

Number range object and authorization objects in the transport; roles
per landscape; event binding activated per system; Fiori app deployed via
Fiori tools.

### P2.16 Troubleshooting

| Symptom | Cause |
| --- | --- |
| `RequestID` empty after save | `setRequestId` not triggered on create or number range interval missing |
| Event raised but no PR | Handler class not registered for the event or dumps - check the application log you write in the handler |
| Dump "COMMIT ENTITIES not allowed" | Commit inside RAP handler or save phase - move it out (see [SAP-RAP-EML-001](05-eml.md)) |

### P2.17 Acceptance criteria

- T1-T8 pass.
- PR number visible on the request within a minute after approval in a
  normal system load.
- No COMMIT WORK in behavior code (ATC check).

### P2.18 Possible improvements

Approval thresholds from configuration; segregation-of-duties validation;
workflow (SAP Build Process Automation or flexible workflow) instead of a
single approver; notification to requester.

### P2.19 Portfolio presentation guidance

Present the same BO in two Clean Core variants (A and B) and explain why
you would choose each. This is the most common interview discussion for
S/4HANA developers moving to ABAP Cloud.

---

## Project 3 - Supply-chain exception cockpit

### P3.1 Business requirement

Supply planners receive exceptions from several sources: planning runs in
SAP IBP (for example projected stock below safety stock), late purchase
orders, and quality blocks in S/4HANA. They want one cockpit where
exceptions are collected, prioritised, assigned, worked on and resolved,
with a history. The planning tool and a data platform must be able to
create and read exceptions through an API, and other systems must be
notified when critical exceptions appear or are resolved.

### P3.2 Functional specification

- List report with KPIs per priority; filters by plant, product, planner,
  source, status, priority.
- Object page with exception details, source data snapshot (read-only),
  and an activity log (comments, status changes).
- Actions: *Assign to me*, *Assign* (parameter: planner), *Acknowledge*,
  *Resolve* (parameter: resolution code), *Escalate*; mass execution on
  several selected rows.
- Static action *Create manual exception*.
- Automatic priority based on days to impact and value at risk.
- Nightly job closes exceptions whose cause disappeared; deduplication of
  exceptions with the same source key.
- Web API for create and read; events `AlertCreated` (critical only) and
  `AlertResolved`.

### P3.3 Technical specification

- Managed BO `ZR_SCX_Alert` (root) with child `ZR_SCX_Activity`
  (activity log, create-only via internal action).
- **No draft**: actions are short, single-step operations; mass actions on
  many rows work better without draft.
- Source key (`SourceSystem`, `SourceType`, `SourceKey`) with a unique
  index; deduplication in a validation plus a database constraint.
- Inbound API: OData V4 Web API binding on a separate projection
  `ZA_SCX_Alert` that allows create and read and exposes only the fields
  the API needs.
- Background processing: an application job (job catalog entry and
  template) runs a class that reads open alerts and calls the action
  `closeIfObsolete` via EML; heavy follow-up work started from the save
  phase uses the background processing framework (bgPF).

> **Unverified:** The class names of the bgPF API (for example
> `CL_BGMC_PROCESS_FACTORY`) and of the application job API, and their
> release state per product version, were not checked in this session.
> Treat them as *requires verification*.

- Priority calculation in a determination on modify; the source snapshot
  (projected stock, required date) is stored as fields at creation time so
  that the cockpit does not depend on the source system for display.

### P3.4 Architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  IBP[SAP IBP<br/>planning run alerts] -->|integration flow<br/>requires verification| API
  DP[Data platform] -->|OData V4 Web API| API[ZAPI_SCX_ALERT_O4]
  subgraph S4[S/4HANA]
    API --> BO[ZR_SCX_Alert<br/>managed, no draft]
    UI[ZUI_SCX_ALERT_O4] --> BO
    JOB[Application job<br/>nightly close] -->|EML action| BO
    BO --> T[(zscx_alert, zscx_activity)]
    BO --> EV[AlertCreated / AlertResolved]
  end
  EV --> EM[Event Mesh / Advanced Event Mesh]
  EM --> NOTIF[Notification service / data platform]
  PL[Planner - Fiori V4] --> UI
```

> **Expert judgment:** For IBP, the usual route is an integration flow on
> SAP Integration Suite or a data integration tool that calls the Web API.
> Which IBP interface exposes alert data in your landscape requires
> verification with the IBP team; this project only defines the receiving
> API.

### P3.5 Data model

| Entity | Table | Key | Main fields |
| --- | --- | --- | --- |
| Alert (root) | `zscx_alert` | `alert_uuid` | `alert_id` (readable), `source_system`, `source_type` (IBP, PO_LATE, QM_BLOCK, MANUAL), `source_key`, `plant`, `product`, `impact_date`, `value_at_risk`, `currency`, `priority` (1-3), `status` (N new, A acknowledged, W in work, R resolved, C closed automatically), `planner`, `resolution_code`, `projected_stock`, `safety_stock`, admin and ETag fields |
| Activity | `zscx_activity` | `activity_uuid` | `alert_uuid`, `activity_type`, `text`, `created_by`, `created_at` |

Unique index on `source_system, source_type, source_key` for open alerts
(enforced in the validation; a full unique DB index only if closed alerts
are archived or keyed with a counter).

### P3.6 Object inventory

| Object | Name |
| --- | --- |
| Tables | `ZSCX_ALERT`, `ZSCX_ACTIVITY` |
| Base views | `ZR_SCX_Alert`, `ZR_SCX_Activity` |
| UI projection | `ZC_SCX_Alert`, `ZC_SCX_Activity` + MDE |
| API projection | `ZA_SCX_Alert` |
| Abstract entities | `ZD_SCX_AssignParam`, `ZD_SCX_ResolveParam`, `ZD_SCX_ManualParam`, `ZD_SCX_AlertEvt` |
| BDEFs | `ZR_SCX_ALERT`, `ZC_SCX_ALERT`, `ZA_SCX_ALERT` |
| Behavior pool | `ZBP_R_SCX_ALERT` |
| Services | `ZUI_SCX_ALERT` (UI V4), `ZAPI_SCX_ALERT` (Web API V4) |
| Job class | `ZCL_SCX_CLOSE_JOB` + application job catalog entry / template |
| Authorization | `ZSCX_PLANT` (plant, activity) |

### P3.7 Development prerequisites

- BTP ABAP environment or S/4HANA 2023+ for the BO with synthetic data.
- For live sources: S/4HANA with released views on stock and purchase
  orders (*requires verification* of view names), IBP tenant and
  integration platform, Event Mesh or Advanced Event Mesh.

### P3.8 Implementation steps

1. Tables, base views, composition to activity.
2. BDEF with actions, static action, feature control, events (below).
3. Determinations: `setDefaults` (status N, alert ID), `calcPriority`.
4. Validations: `validateSourceUnique`, `validatePlant`, `validateImpactDate`.
5. Actions and internal action `addActivity` (every status change writes an
   activity through this action).
6. Events raised in `save_modified`: `AlertCreated` only for priority 1,
   `AlertResolved` for resolved alerts.
7. UI projection + MDE (criticality by priority, mass actions in the list
   report), service, UI binding.
8. API projection with a restricted BDEF (`use create; use action resolve;`
   only), service, Web API binding; communication scenario (cloud) or
   Gateway activation (on-premise).
9. Job class and application job.
10. Tests: handler tests for priority and deduplication, EML tests for
    actions, API test with an HTTP client, event test environment.

### P3.9 Source code (excerpts)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, SAP BTP ABAP environment |
| Target release | S/4HANA 2023+; BTP ABAP environment |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | On-premise, Private Cloud, Public Cloud, BTP ABAP environment |
| Required objects | Object inventory above |
| Required released APIs | None for the core BO |
| Clean Core | Level A |
| Known limitations | Static action syntax per BDL cheat sheet (SRC-RAP-016); `static` actions have no instance key |
| Verification | Illustrative or pseudocode |

```abap
managed with additional save implementation in class zbp_r_scx_alert unique;
strict ( 2 );

define behavior for ZR_SCX_Alert alias Alert
persistent table zscx_alert
lock master
total etag LastChangedAt
authorization master ( instance )
etag master LocalLastChangedAt
{
  create; update ( features : instance ); delete ( features : instance );
  association _Activity { internal create; }

  field ( numbering : managed, readonly ) AlertUUID;
  field ( readonly ) AlertID, Priority, Status, LocalLastChangedAt, LastChangedAt;
  field ( mandatory : create ) SourceSystem, SourceType, SourceKey, Plant, Product, ImpactDate;
  field ( readonly : update ) SourceSystem, SourceType, SourceKey;

  determination setDefaults  on modify { create; }
  determination calcPriority on modify { create; field ImpactDate, ValueAtRisk; }
  validation validateSourceUnique on save { create; }
  validation validatePlant on save { create; field Plant; }

  action ( features : instance ) assignToMe  result [1] $self;
  action ( features : instance ) assign      parameter ZD_SCX_AssignParam  result [1] $self;
  action ( features : instance ) acknowledge result [1] $self;
  action ( features : instance ) resolve     parameter ZD_SCX_ResolveParam result [1] $self;
  action ( features : instance ) escalate    result [1] $self;
  static action createManual parameter ZD_SCX_ManualParam result [1] $self;
  internal action closeIfObsolete;
  internal action addActivity parameter ZD_SCX_ActivityParam;

  event AlertCreated  parameter ZD_SCX_AlertEvt;
  event AlertResolved parameter ZD_SCX_AlertEvt;

  mapping for zscx_alert corresponding;
}

define behavior for ZR_SCX_Activity alias Activity
persistent table zscx_activity
lock dependent by _Alert
authorization dependent by _Alert
{
  field ( readonly ) AlertUUID;
  association _Alert;
  mapping for zscx_activity corresponding;
}
```

Note: the abstract entity `ZD_SCX_ActivityParam` must be added to the
object inventory; the job class calls `closeIfObsolete`, which is internal,
so the class must call it with `IN LOCAL MODE` from inside the BO or the
action must be made non-internal with feature control - decide during
design.

> **Expert judgment:** Making `closeIfObsolete` a non-internal action
> exposed only in a technical projection (not in the UI service) is the
> cleaner choice: EML from a job class cannot use `IN LOCAL MODE`, because
> local mode is only available inside the BO's own implementation
> (see [SAP-RAP-EML-001](05-eml.md)).

Priority calculation:

```abap
METHOD calcpriority.
  READ ENTITIES OF zr_scx_alert IN LOCAL MODE
    ENTITY Alert FIELDS ( ImpactDate ValueAtRisk ) WITH CORRESPONDING #( keys )
    RESULT DATA(alerts).

  DATA(today) = cl_abap_context_info=>get_system_date( ).

  MODIFY ENTITIES OF zr_scx_alert IN LOCAL MODE
    ENTITY Alert UPDATE FIELDS ( Priority )
    WITH VALUE #( FOR a IN alerts
      LET days = a-ImpactDate - today IN
      ( %tky     = a-%tky
        Priority = COND #( WHEN days <= 2 OR a-ValueAtRisk >= 100000 THEN 1
                           WHEN days <= 7                            THEN 2
                           ELSE 3 ) ) ).
ENDMETHOD.
```

Mass action from the job (consumer outside the BO):

```abap
" in ZCL_SCX_CLOSE_JOB - illustrative; job API names require verification
SELECT AlertUUID FROM zr_scx_alert
  WHERE Status IN ( 'N', 'A', 'W' ) AND ImpactDate < @today
  INTO TABLE @DATA(open_alerts)
  UP TO 1000 ROWS.

MODIFY ENTITIES OF zr_scx_alert
  ENTITY Alert EXECUTE closeIfObsolete
  FROM VALUE #( FOR a IN open_alerts ( %key-AlertUUID = a-AlertUUID ) )
  FAILED DATA(failed) REPORTED DATA(reported).

COMMIT ENTITIES RESPONSE OF zr_scx_alert FAILED DATA(failed_c) REPORTED DATA(reported_c).
```

### P3.10 Test cases and synthetic test data

| ID | Case | Data | Expected |
| --- | --- | --- | --- |
| P3-T1 | Create via API | Source IBP, key `IBP-PLAN-000123`, plant `P100`, product `FG-2001`, impact in 1 day | Priority 1, status N, `AlertCreated` raised |
| P3-T2 | Duplicate via API | Same source key, first alert open | Validation fails, HTTP 400 with message |
| P3-T3 | Duplicate after resolution | Same key, first alert resolved | Created |
| P3-T4 | Resolve without code | Alert in W | Action fails |
| P3-T5 | Mass assign 200 alerts | 200 synthetic alerts in plant `P100` | All assigned, one activity each, runtime recorded |
| P3-T6 | Unauthorized plant | User for `P100` only, alert in `P200` | Not visible (DCL), actions fail |
| P3-T7 | Concurrent resolve | Two planners resolve same alert | Second gets ETag/lock failure |
| P3-T8 | Nightly job | 50 alerts with impact date in the past | Status C, activity "closed automatically" |

### P3.11 Edge cases

- Source sends the same alert with an updated impact date: decide whether
  the API updates the open alert (upsert) - implement as an action
  `refreshFromSource` on the API projection rather than relying on create.
- Time zones: impact date is a date; value at risk in different currencies
  - convert for priority only with a released conversion API (*requires
  verification*).
- Burst of thousands of alerts after a planning run: the API should accept
  `$batch` changesets of limited size; events only for priority 1 to avoid
  flooding subscribers.

### P3.12 Security requirements

- Authorization object `ZSCX_PLANT` in instance authorization and DCL.
- Web API: technical user with create/read only; no delete.
- Event payload: no personal data except planner ID if needed; prefer
  alert key only and let consumers read details via API.

### P3.13 Performance considerations

- Mass actions: process keys in one EML call, not in a loop of single calls.
- Determinations triggered by fields, not on every update.
- List report on hundreds of thousands of rows: indexes on status, plant,
  priority; avoid calculated fields in the default filter.
- Archive or delete closed alerts after a retention period.

### P3.14 Clean Core assessment

| Aspect | Level | Note |
| --- | --- | --- |
| BO, services, events, job | A | ABAP Cloud |
| Reading S/4HANA stock/PO data for snapshots | A with released views; C with classic tables | Check coverage |
| IBP integration | Side-by-side via integration platform | No modification in either system |

### P3.15 Deployment approach

Communication scenario and arrangement for the Web API (cloud) or Gateway
activation with technical user (on-premise); application job scheduled per
system; event channel and binding per landscape; UI via Fiori tools.

### P3.16 Troubleshooting

| Symptom | Cause |
| --- | --- |
| API create returns 403 | Communication arrangement / user authorization |
| Mass action slow | Determinations triggered per field change in a loop; reads per instance |
| Job closes nothing | Internal action called from outside the BO (not allowed) |

### P3.17 Acceptance criteria

- T1-T8 pass; T5 within an agreed runtime on the sandbox.
- API contract documented (entity, fields, error format).
- Events received by a test subscriber.

### P3.18 Possible improvements

Machine-learning prioritisation (side-by-side); analytical query on alert
history (InA binding); integration with situation handling if available in
your product (*requires verification*).

### P3.19 Portfolio presentation guidance

Explain why you chose no draft, how deduplication works, and how the same
BO serves UI, API, job and events. This shows architect-level thinking
beyond a single Fiori app.

---

## Cross-project test plan summary

| Level | P1 | P2 | P3 |
| --- | --- | --- | --- |
| Handler unit tests (txbuf double) | completeness, validations | features, validations, actions | priority, deduplication |
| EML integration tests | release flow | submit-approve flow | API create, mass actions |
| Event tests (`CL_RAP_EVENT_TEST_ENVIRONMENT`) | Released | Approved | AlertCreated |
| Manual UI tests | draft, side effects | draft, side effects, copy | mass actions |
| API tests | - | - | Web API create/read |
| ATC (Clean Core variant) | yes | yes (B variant documented) | yes |

See [SAP-RAP-TESTING-001](10-rap-testing.md) for the techniques.

## Interview questions and answers

1. **Why no draft in the exception cockpit?**
   Actions are single-step and often mass operations; draft adds a second
   table and edit flow without benefit.
2. **How do you keep the article enrichment Clean Core?**
   Separate custom BO and tables; read master data via released views; no
   writes to standard tables.
3. **Why a grandchild association to the root?**
   Lock and authorization dependency must point to the lock and
   authorization master.
4. **How does PR creation stay out of the approver's transaction?**
   Through a business event and a handler that runs after the commit.
5. **How do you make the event handler idempotent?**
   Check whether a PR already exists for the request reference before
   creating one; store status.
6. **When would you choose the BAPI wrapper over the released PR BO?**
   When the released BO is not available in the release or lacks needed
   fields; accept Level B and plan the switch.
7. **How does the Web API differ from the UI service?**
   Separate projection and BDEF with fewer operations, no UI annotations,
   technical-user access.
8. **How do mass actions perform well?**
   One EML call for all keys; set-based reads in handlers.
9. **Where are priority rules computed and why?**
   Determination on modify, stored - fast list reports and consistent API
   results.
10. **What decides between a static and an instance action?**
    Whether the action needs an existing instance key; manual creation does
    not.

## Related topics

- [SAP-RAP-OVERVIEW-001](01-rap-overview-and-architecture.md)
- [SAP-RAP-MANAGED-001](02-managed-business-objects.md)
- [SAP-RAP-BEHAVIOR-001](03-behavior-implementation.md)
- [SAP-RAP-DRAFT-001](04-draft-handling.md)
- [SAP-RAP-EML-001](05-eml.md)
- [SAP-RAP-UNMANAGED-001](06-unmanaged-and-legacy-wrapping.md)
- [SAP-RAP-EVENTS-001](07-business-events.md)
- [SAP-RAP-ODATA-001](08-odata-v4-and-fiori-elements.md)
- [SAP-RAP-TESTING-001](10-rap-testing.md)
- [SAP-CLOUD-MODEL-001](../04-ABAP-Cloud/01-abap-cloud-development-model.md)

## Official documentation and references

- SRC-RAP-001, SRC-RAP-002, SRC-RAP-004, SRC-RAP-006, SRC-RAP-007, SRC-RAP-008 - SAP Help RAP chapters.
- SRC-RAP-016 - BDL cheat sheet.
- SRC-RAP-019, SRC-RAP-020 - RAP110 workshop and flight reference scenario (patterns for actions, events, draft).
- SRC-RAP-022, SRC-RAP-023, SRC-RAP-024 - developers.sap.com tutorials on wrapping `BAPI_PR_CREATE` and replacing it with the released PR BO.
- SRC-CC-001, SRC-CC-002 - Clean Core levels and ATC checks.

## Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | Medium - designs are expert judgment; RAP syntax follows SAP documentation and samples; nothing executed |
| Verified against | SRC-RAP-001, -002, -004, -006, -007, -016, -022, -023, -024 |
| Not verified | Released product and stock view names; `I_PurchaseRequisitionTP` field names per release; whether a local event handler may commit another BO; bgPF and application job class names; IBP alert interfaces; trial scope. No code was executed, syntax-checked or activated. |
