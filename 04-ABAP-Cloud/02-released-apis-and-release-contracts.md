---
id: SAP-CLOUD-RELEASED-APIS-001
title: Released APIs, release contracts and API discovery
domain: CLOUD
type: module
difficulty: intermediate
priority: P0
prerequisites:
- SAP-CLOUD-MODEL-001
related_topics:
- SAP-CLOUD-MODEL-001
- SAP-CLOUD-ONPREM-001
- SAP-CLOUD-BTP-ABAP-001
- SAP-CLOUD-TOOLING-001
- SAP-ABAP-SQL-001
- SAP-ABAP-UNIT-001
- SAP-CC-LEVELS-001
- SAP-CC-WRAPPER-001
- SAP-CDS-VDM-001
- SAP-RAP-ODATA-001
- SAP-CAP-REMOTE-S4-001
- SAP-INT-API-CONSUMPTION-001
- SAP-ENH-CATALOGUE-001
- SAP-ENH-FINDING-001
- SAP-ENH-DUMPS-LOGS-001
- SAP-MIG-ABAP-CLOUD-PATH-001
- SAP-REPL-CATALOGUE-001
- SAP-REPL-SUCCESSORS-001
- SAP-PATTERN-EXTENSION-001
deployment_models:
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
- BTP_ABAP_ENVIRONMENT
minimum_release: S/4HANA 2022 for ABAP for Cloud Development on-stack; API states
  visible in ADT also in classic systems
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 6
tags:
- released-api
- release-contract
- c0
- c1
- c2
- c3
- c4
- api-state
- cloudification-repository
- successor
- business-accelerator-hub
- xco
aliases:
- release contracts
- API state
- released objects
- Cloudification Repository
- successor objects
- C1 contract
sources:
- SRC-CLOUD-001
- SRC-CLOUD-002
- SRC-CLOUD-003
- SRC-CLOUD-004
- SRC-CLOUD-016
- SRC-CLOUD-017
- SRC-CC-001
- SRC-CC-002
- SRC-CC-003
- SRC-EDITION-001
- SRC-EDITION-002
- SRC-EDITION-008
---

# Released APIs, release contracts and API discovery

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours (at 10 h/week: under 1 week) |
| Market relevance | High - "can you find and verify the released API?" is the first practical question in any ABAP Cloud or Clean Core project. |
| Future relevance | High - the same data drives ATC Clean Core checks and AI agents that generate ABAP (SAP publishes an LLM-friendly copy of the lists, SRC-CLOUD-004). |
| Clean Core relevance | Level A depends entirely on released APIs; Level B on classic APIs. |
| Products and releases | All ABAP Cloud products; Cloudification Repository usable from any ECC or S/4HANA release through ATC |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

A **released API** is an SAP repository object (CDS view, class, interface,
BAdI, data element, RAP behavior definition and others) that SAP has
classified with a **release contract**. The contract promises stability for a
specific kind of use. ABAP Cloud code may use only objects released for
*ABAP for Cloud Development*.

The ABAP Keyword Documentation currently lists five release contracts
(SRC-CLOUD-001):

| Contract | Name | Promise |
| --- | --- | --- |
| C0 | Extend | Enhancement fields can be added at specified extension options (stable extension points). |
| C1 | Use system-internally | Stable interface for use within the same AS ABAP. |
| C2 | Use as remote API | Stable interface also for use outside the AS ABAP. |
| C3 | Manage configuration content | Stable persistence for configuration content. |
| C4 | Use in ABAP-Managed Database Procedures | Stable interface of AMDP methods for use in other AMDP methods. |

You find released APIs in ADT (*Released Objects* tree and the *API State*
tab), in SAP's **Cloudification Repository** on GitHub and its viewer, and for
remote APIs on the **SAP Business Accelerator Hub**. Objects that are not
released often name a **successor**. When no released API exists, you check
the roadmap, request one through SAP Customer Influence, and if necessary
wrap a classic API (Clean Core Level B) and release your wrapper for ABAP
Cloud use.

## 2. Learning objectives

- State the five release contracts and pick the right one for a given use.
- Read an object's API state in ADT and interpret release state, contract and
  visibility.
- Find successors for classic tables, function modules and enhancement spots
  in three different ways.
- Query the Cloudification Repository offline (script or viewer) and from ATC.
- Decide what to do when no released API exists, and know the governance
  consequences.
- Release your own objects (for example a wrapper) with a C1 contract.

## 3. Prerequisites

- [SAP-CLOUD-MODEL-001](01-abap-cloud-development-model.md) ABAP Cloud development model.
- Basic CDS reading skills.

## 4. Conceptual explanation

### 4.1 Release contracts in practice

| Contract | Typical object types | What you may do as consumer | Example |
| --- | --- | --- | --- |
| C0 | CDS view entities, projection views, abstract/custom entities, DDIC tables and structures, behavior definitions | Add extension fields or behavior at the marked extension points | Extend a released CDS view with a custom field (rules in SRC-CLOUD-016) |
| C1 | CDS views, classes, interfaces, data elements, BAdI definitions, RAP BO interfaces | Use the object in your ABAP code in the same system | `SELECT` from `I_Product`; call `CL_BALI_LOG` |
| C2 | Published service or remote contract supported by the target product | Call from outside the system | Call a published OData API from a BTP app; RFC-enabled alone does not prove C2 release |
| C3 | Configuration tables/objects | Maintain configuration content in a stable persistence | Business configuration content |
| C4 | AMDP methods | Call from your own AMDP methods | Reuse an SAP AMDP in your AMDP |

> **SAP official:** For C0 release of a CDS entity, mandatory extensibility
> annotations must be present, and the entity's data sources must themselves be
> released under C0 or C1 (SRC-CLOUD-016).

> **Technical restriction:** A release contract is set per object and is the
> prerequisite for its use as a released API. Objects are classified in ADT or
> with special transactions (SRC-CLOUD-001).

### 4.2 API state: release state plus visibility

The *API State* tab in ADT (object *Properties*) shows, per contract:

- **Release state**: for example *Released*, *Deprecated*, *Not Released*.
- **Visibility / use**: whether the object may be used in *Cloud Development*
  (ABAP for Cloud Development) and/or *Key User Apps* (ABAP for Key Users).
- For deprecated objects, the **successor** where SAP has defined one.

**Do not confuse contract with visibility.** *Use in Key User Apps* is a C1
visibility for internal use, not the C3 contract. C3 concerns configuration
content; C4 concerns use in AMDP. A C1 object visible for one use is not
necessarily visible for the other. Check the actual API state and visibility
in the target system (see [SRC-EDITION-001](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/finding-released-apis-and-deprecated-objects) and
[SRC-EDITION-002](https://help.sap.com/docs/ABAP_Cloud/bbcee501b99848bdadecd4e290db3ae4/c479660d07374c15a1a5fe83fdbb1337.html?version=s4hana_cloud)).

SAP's demo example (SRC-CLOUD-003) uses `CL_ABAP_RANDOM_INT`, which shows C1
on the API State tab.

### 4.3 The states in the Cloudification Repository

The Cloudification Repository (`SAP/abap-atc-cr-cv-s4hc`) publishes two
kinds of files (SRC-CLOUD-004):

| File | Content | States found on 2026-12-15 |
| --- | --- | --- |
| `objectReleaseInfoLatest.json` | Released APIs of SAP Cloud ERP (Public Edition) and non-released objects with successors | (not counted) |
| `objectReleaseInfo_PCELatest.json`, `objectReleaseInfo_PCE<release>.json` | Same for SAP Cloud ERP Private / on-premise, per feature pack stack | released 43,611; notToBeReleased 619; notToBeReleasedStable 608; deprecated 310 |
| `objectClassifications_SAP.json` | Classic API classification (Clean Core Level B) | classicAPI 8,505; noAPI 473 |

Counts were produced by downloading the files on 2026-12-15 and change with
every update. The meaning of `notToBeReleasedStable` is not defined in the
README; treat it as "not released, but SAP considers the object stable" and
verify in the viewer's documentation before relying on that interpretation.

> **Unverified:** the precise semantics of `notToBeReleasedStable`.

### 4.4 Successors

A non-released object may carry:

- `successorClassification: oneObject` with one successor,
- `multipleObjects` with a list (for example `MARA` has `I_Product`,
  `I_ProductProcurement`, `I_ProductQM`, `I_ProductSales`,
  `I_ProductStorage_2`),
- `concept` with a named concept (for example the deprecated
  `I_MaintenanceNotificationTP_2` points to `I_MaintenanceNotificationTP_3`).

Successors relevant to a purchasing and supply chain developer, read from
`objectReleaseInfo_PCELatest.json` on 2026-12-15:

| Classic object | State | Successor(s) |
| --- | --- | --- |
| Table `EKKO` | notToBeReleased | `I_PurchaseOrderAPI01` |
| Table `EKPO` | notToBeReleased | `I_PurchaseOrderItemAPI01` |
| Table `EBAN` | notToBeReleased | `I_PurchaseRequisitionItemAPI01` |
| Table `LFA1` | notToBeReleased | `I_Supplier` |
| Table `MARA` | notToBeReleased | `I_Product` and four more |
| Table `MARC` | notToBeReleased | `I_ProductPlantBasic` and eight more |
| Table `MATDOC` | notToBeReleased | `I_MaterialDocumentHeader_2` |
| Table `T001` | notToBeReleased | `I_CompanyCode` |
| Enhancement spot `ME_PROCESS_PO_CUST` | notToBeReleased | Enhancement spot `ES_MMPUR_PROCESS_PO_CLOUD` (BAdIs such as `MM_PUR_S4_PO_MODIFY_ITEM`, `MM_PUR_S4_PO_CHECK_ALL_ITEMS`) |
| Function module `BAPI_PO_CREATE1` | classicAPI (labels remote-enabled, transactional-consistent) | ABAP Cloud: RAP BO interface `I_PurchaseOrderTP_2` (released) |

> **Expert judgment:** A successor is a pointer, not a drop-in replacement. A
> table has hundreds of fields; the successor view may expose a subset with
> different names, and some fields may live in a different successor. Map
> field by field.

### 4.5 Where to look, in order

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  Q[Need: read/change/extend X] --> ADT[1. ADT: API State tab of X and Released Objects tree]
  ADT -->|released| USE[Use it]
  ADT -->|not released| CR[2. Cloudification Repository viewer or JSON: successor?]
  CR -->|successor| MAP[Map fields/behaviour to successor]
  CR -->|none| HUB[3. Business Accelerator Hub: remote API or event?]
  HUB -->|found, remote use ok| REM[Use C2 API]
  HUB -->|none| CL[4. objectClassifications_SAP.json: classic API?]
  CL -->|classicAPI| WRAP[Level B wrapper, release wrapper with C1]
  CL -->|noAPI / not classified| INF[5. Customer Influence request; escalate design decision]
```

1. **ADT.** In the *Project Explorer*, the *Released Objects* tree lists
   released objects by type (SRC-CLOUD-003). The *API State* tab of any
   object shows its contracts. *Ctrl+Shift+A* opens objects by name.
2. **Cloudification Repository viewer** (`https://sap.github.io/abap-atc-cr-cv-s4hc/`)
   with versions for SAP Cloud ERP, SAP Cloud ERP Private and the classic API
   model. Rows with a double arrow show successors (SRC-CLOUD-004).
3. **SAP Business Accelerator Hub** (formerly SAP API Business Hub) for
   remote APIs (OData, SOAP, events) per product: S/4HANA Cloud Public
   Edition, Private Edition, on-premise (SRC-CLOUD-003).
4. **Classic API list** `objectClassifications_SAP.json`, filtered on
   `classicAPI` and label `transactional-consistent`, to find candidates for
   wrappers; SAP points to the generator `SAP-samples/tier2-rfc-proxy` for
   wrapping BAPIs (SRC-CLOUD-004).
5. **SAP Customer Influence** campaigns for new APIs (SRC-CLOUD-003,
   SRC-CLOUD-004).

## 5. Internal working and architecture

- SAP stores API states in the system; ADT reads them for the API State tab
  and the syntax check uses them when compiling objects in ABAP for Cloud
  Development.
- SAP exports the same states to the Cloudification Repository. The ATC check
  *Usage of Released APIs (Cloudification Repository)* and the newer Clean Core
  check *Usage of APIs* read these JSON files, which lets you analyse code in
  ECC or older S/4HANA systems (through ATC on BTP) against the latest release
  states (SRC-CC-002, SRC-CLOUD-004).
- XCO (`XCO_CP_ABAP_REPOSITORY`, `XCO_CP_ABAP_DICTIONARY`) exposes the API
  state programmatically through `get_api_state( )` on repository object
  handles (SRC-CLOUD-017).

```mermaid
sequenceDiagram
  participant SAP as SAP development
  participant SYS as Customer system
  participant GH as Cloudification Repository
  participant ATC as ATC (local or on BTP)
  SAP->>SYS: ships objects with API state (C0-C4)
  SAP->>GH: publishes JSON per product/release
  SYS->>SYS: syntax check enforces states for ABAP for Cloud Development
  ATC->>GH: reads JSON (URL in check attributes)
  ATC->>SYS: analyses Standard ABAP code, reports Level A-D findings
```

## 6. Business use cases

- Assessing how much of a retail customer's purchasing custom code can move to
  Level A: map every `SELECT` on `EKKO`/`EKPO`/`EBAN` to successors.
- Scoping an IBP integration: decide whether data extraction uses released CDS
  views (C1) on-stack or a released OData/C2 API remotely.

## 7. Technical use cases

- Writing ABAP Cloud code against released views.
- Releasing your own wrapper class with C1 so ABAP Cloud packages can use it.
- Building an AI coding-assistant rule set that only proposes released objects
  (feed it the JSON or the TOON version SAP publishes for LLMs, SRC-CLOUD-004).

## 8. Step-by-step implementation

### 8.1 Checking an object in ADT

1. *Ctrl+Shift+A*, type `I_PURCHASEORDERITEMAPI01`, open it.
2. Open the *Properties* view, tab *API State*.
3. Note the release state per contract and whether *Use in Cloud
   Development* is ticked.
4. Repeat for `EKPO`; it shows no release for cloud development.

### 8.2 Releasing your own object (for example a wrapper)

1. Open your class in ADT, *Properties > API State*.
2. Add a release contract *Use System-Internally (Contract C1)*.
3. Tick *Use in Cloud Development*, choose release state *Released*, save
   and assign to a transport.
4. The object can now be used from objects with ABAP for Cloud Development
   in the same system.

> **Unverified:** exact labels of the ADT dialog fields differ slightly
> between ADT versions; follow the dialog in your installation.

## 9. Code examples

### Example 1: reading the API state with XCO

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment, S/4HANA 2022+ |
| Target release | Latest; XCO coverage differs by release |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT, S4HANA_PUBLIC_CLOUD, S4HANA_PRIVATE_CLOUD, S4HANA_ON_PREMISE |
| Required objects | Example custom object: class `ZCL_API_STATE_DEMO` |
| Required released APIs | `XCO_CP_ABAP_DICTIONARY`, `XCO_CP_ABAP_REPOSITORY`, `IF_OO_ADT_CLASSRUN` |
| Clean Core | Level A |
| Known limitations | Method chain copied from SAP's cheat sheet (SRC-CLOUD-017); availability of each XCO module depends on release. |
| Verification | Documentation-verified but unexecuted |

```abap
CLASS zcl_api_state_demo DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_api_state_demo IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " Data element - pattern from SAP's released-classes cheat sheet
    DATA(dtel) = xco_cp_abap_dictionary=>data_element( 'ABAP_BOOLEAN' ).
    IF dtel->exists( ).
      out->write( |ABAP_BOOLEAN release state: {
                   dtel->get_api_state( )->get_release_state( )->value }| ).
    ENDIF.

    " Database table in your own namespace
    DATA(tabl) = xco_cp_abap_repository=>object->tabl->database_table->for( 'ZPO_CHECK_LOG' ).
    IF tabl->exists( ).
      out->write( |ZPO_CHECK_LOG release state: {
                   tabl->get_api_state( )->get_release_state( )->value }| ).
    ELSE.
      out->write( `ZPO_CHECK_LOG does not exist in this system` ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

### Example 2: offline lookup of release states and successors

| Attribute | Value |
| --- | --- |
| SAP product | None (Python script on a workstation) |
| Target release | Python 3.10+ |
| ABAP language version | Not applicable |
| Deployment model | NOT_APPLICABLE |
| Required objects | Example script `cr_lookup.py` |
| Required released APIs | None; reads the public JSON file |
| Clean Core | Governance helper |
| Known limitations | The PCE "Latest" file covers the latest Private Edition feature pack only; use the release-specific file for your system (SRC-CLOUD-004). |
| Verification | Executed and tested in Python 3 on 2026-12-15 against a downloaded copy of `objectReleaseInfo_PCELatest.json` (not an SAP system) |

```python
#!/usr/bin/env python3
"""Look up release state and successors of SAP objects in the
Cloudification Repository JSON (objectReleaseInfo_*.json)."""
import json
import sys
import urllib.request

URL = ("https://raw.githubusercontent.com/SAP/abap-atc-cr-cv-s4hc/"
       "main/src/objectReleaseInfo_PCELatest.json")


def load(path_or_url: str) -> list[dict]:
    if path_or_url.startswith("http"):
        with urllib.request.urlopen(path_or_url) as resp:
            data = json.load(resp)
    else:
        with open(path_or_url, encoding="utf-8") as fh:
            data = json.load(fh)
    return data["objectReleaseInfo"]


def lookup(entries: list[dict], names: list[str]) -> None:
    wanted = {n.upper() for n in names}
    for e in entries:
        name = e.get("tadirObjName", "")
        key = e.get("objectKey", name)
        if name in wanted or key in wanted:
            succ = [s["tadirObjName"] for s in e.get("successors", [])]
            print(f"{e['tadirObject']:5} {key:35} {e['state']:22} "
                  f"{', '.join(succ) or e.get('successorConceptName', '')}")


if __name__ == "__main__":
    source = sys.argv[1] if len(sys.argv) > 1 else URL
    lookup(load(source), sys.argv[2:] or ["EKKO", "EKPO", "MARA", "LFA1"])
```

Output of `python3 cr_lookup.py pce.json EKKO EKPO MATDOC ME_PROCESS_PO_CUST MM_PUR_S4_PO_MODIFY_ITEM`
on 2026-12-15 (abridged):

```text
ENHS  ME_PROCESS_PO_CUST                  notToBeReleased        ES_MMPUR_PROCESS_PO_CLOUD
TABL  EKKO                                notToBeReleased        I_PURCHASEORDERAPI01
TABL  EKPO                                notToBeReleased        I_PURCHASEORDERITEMAPI01
TABL  MATDOC                              notToBeReleased        I_MATERIALDOCUMENTHEADER_2
ENHS  MM_PUR_S4_PO_MODIFY_ITEM            released
```

### Example 3: consuming a released RAP BO interface instead of a BAPI

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA 2022+ (any edition) |
| Target release | Requires verification per release |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Runs inside a released context that allows EML modify, for example an application job or RAP action of your own BO |
| Required released APIs | `I_PurchaseOrderTP_2` (BDEF and CDS state *released* in SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | Entity alias names (`PurchaseOrder`, `_PurchaseOrderItem`), mandatory fields and field names are written from general knowledge and must be checked in the BDEF; `COMMIT ENTITIES` is not allowed inside RAP handler methods. |
| Verification | Illustrative or pseudocode |

```abap
" Create a purchase order through the released RAP BO interface.
" Field and alias names: verify in BDEF I_PURCHASEORDERTP_2 of your release.
MODIFY ENTITIES OF i_purchaseordertp_2
  ENTITY PurchaseOrder
    CREATE FIELDS ( PurchaseOrderType CompanyCode PurchasingOrganization
                    PurchasingGroup Supplier )
    WITH VALUE #( ( %cid                   = 'PO1'
                    PurchaseOrderType      = 'NB'
                    CompanyCode            = '1010'
                    PurchasingOrganization = '1010'
                    PurchasingGroup        = '001'
                    Supplier               = '0010300080' ) )
    CREATE BY \_PurchaseOrderItem
      FIELDS ( Material Plant OrderQuantity )
      WITH VALUE #( ( %cid_ref = 'PO1'
                      %target  = VALUE #( ( %cid          = 'ITEM1'
                                            Material      = 'TG11'
                                            Plant         = '1010'
                                            OrderQuantity = 10 ) ) ) )
  MAPPED   DATA(mapped)
  FAILED   DATA(failed)
  REPORTED DATA(reported).

IF failed IS INITIAL.
  COMMIT ENTITIES RESPONSE OF i_purchaseordertp_2
    FAILED   DATA(commit_failed)
    REPORTED DATA(commit_reported).
ENDIF.
```

## 10. Explanation of the code

- Example 1 shows that the API state is data you can query, which is useful
  for governance reports and for generators.
- Example 2 is the quickest way to answer "what replaces X?" for many
  objects at once, for example as input to a migration estimate. The ATC
  checks use the same files.
- Example 3 replaces `BAPI_PO_CREATE1` (classic API, Level B) with EML on a
  released RAP BO interface (Level A). The RAP framework handles numbering,
  checks and the save sequence; you handle `FAILED` and `REPORTED`.

## 11. Diagrams

Lifecycle of an API state:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
stateDiagram-v2
  [*] --> NotReleased
  NotReleased --> Released: SAP assigns contract (C0-C4)
  Released --> Deprecated: successor provided
  Deprecated --> [*]: removed after deprecation period
  NotReleased --> NotToBeReleased: SAP decides object stays internal<br/>(successor may be named)
```

## 12. Best practices

- Always type against released components; never copy a released view's
  structure into a local type by hand (SAP shows syntax warnings for
  manually created types that may become incompatible, SRC-CLOUD-003).
- Prefer `API01` and `TP` objects (designed for API consumption) over
  analytical or UI-specific views when both are released.
- Record each "no released API" finding with the object, the use case and the
  Influence request ID; review it at each upgrade.
- When releasing your own objects, release as little as possible and only
  with C1 unless remote use is required.
- Pin your ATC check to the release-specific JSON for on-premise systems
  (`objectReleaseInfo_PCE<release>.json`), not only "Latest" (SRC-CLOUD-004).

## 13. Common mistakes

| Mistake | Consequence | Correct approach |
| --- | --- | --- |
| Using a view because it "exists" | Not every `I_*` view is released | Check the API State tab |
| Assuming a released view gives the same rows as the table | Views may filter (for example deleted or draft records) | Compare definitions and test data |
| Ignoring deprecation warnings | Code breaks after the deprecation period | Move to the successor in the next change |
| Releasing a wrapper with C2 "to be safe" | Stronger promise than needed, remote exposure | C1 for on-stack use |
| Treating classic API = released API | Classic APIs are Level B and not usable in ABAP for Cloud Development | Wrap, then release the wrapper |

## 14. Anti-patterns

- Building a "generic table reader" wrapper that selects any table by name;
  it defeats the purpose of released APIs and turns Level C access into an
  apparent Level A.
- Copying SAP CDS view definitions into `Z` views on top of SAP tables.

## 15. Performance considerations

- Successor views can be heavier than the table they replace. For mass reads,
  select only needed fields and measure.
- C4 exists so that AMDP reuse can stay inside the database; do not wrap an
  AMDP in ABAP just to call it from another AMDP.

## 16. Security considerations

- C2 objects are callable from outside; they require communication
  arrangements and technical users. Treat each C2 release of your own objects
  as an external interface with threat modelling.
- Released classes can still perform authority checks internally; do not
  assume either way. Check documentation of the API.

## 17. Testing strategies

- For reads from released views: CDS test double framework or ABAP SQL test
  double framework.
- For RAP BO interfaces: transactional buffer test doubles or EML API mocks
  (`CL_BOTD_TXBUFDBL_BO_TEST_ENV`, `CL_BOTD_MOCKEMLAPI_BO_TEST_ENV`; both
  released per SRC-CLOUD-004). See
  [SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md).

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| "Use of ... is not permitted" in ABAP for Cloud Development | API State tab; successor in Cloudification Repository |
| ATC "Usage of APIs" reports Level C for an object you think is released | JSON file version in the ATC check attributes vs your system release |
| Field missing in successor view | Other successors (multipleObjects), extension via C0, or Influence request |
| Wrapper not visible from ABAP Cloud package | Wrapper not released with C1 and *Use in Cloud Development* |

## 19. Alternatives and trade-offs

| When no released API exists | Benefit | Cost |
| --- | --- | --- |
| Wait for SAP (roadmap, Influence) | Stays Level A | Business delay |
| Level B wrapper around classic API | Uses SAP-tested logic | Upgrade risk moderate; governance exemption needed |
| Level C wrapper around internal object | Possible when nothing else exists | Higher risk; must watch the changelog for SAP objects |
| Side-by-side with a remote C2 API | Decoupled | Latency, data replication |

## 20. Real-world enterprise scenarios

> **Expert judgment:** In an IBP integration built on classic extractors and
> custom function modules reading `MARC` and `EKPO`, a Clean Core assessment
> typically finds that released successors exist for most reads, while delta
> logic (for example change-data-capture-based extraction) needs a separate
> design. Use the Cloudification Repository script to size the mapping work
> before estimating.

## 21. Hands-on exercises

1. Open the Cloudification Repository viewer and find the successor of
   `VBAK`.
2. Download `objectClassifications_SAP.json` and list ten classic BAPIs in
   application component `MM-PUR` with label `transactional-consistent`.
3. In ADT, release an example class `ZCL_PO_FACADE` with C1 and use it from
   an ABAP for Cloud Development class.

## 22. Exercises with reference solutions

**Exercise 1 solution.** On 2026-12-15 the PCE file listed `VBAK` as
notToBeReleased with successor `I_SalesDocument` (SRC-CLOUD-004).

**Exercise 2 solution (approach).** Filter entries where `state ==
"classicAPI"`, `applicationComponent` starts with `MM-PUR`, and
`"transactional-consistent" in labels`. `BAPI_PO_CREATE1` and `BAPI_PO_CHANGE`
are among the results (SRC-CLOUD-004).

**Exercise 3 solution.** Set API State C1 with *Use in Cloud Development*;
without it, the consumer gets a syntax error even though both objects are
yours, because the consumer and wrapper live in different language
versions/software components.

## 23. Interview questions and answers

1. **Name the release contracts.** C0 extend, C1 use system-internally, C2
   use as remote API, C3 manage configuration content, C4 use in AMDP
   (SRC-CLOUD-001).
2. **Which contract does a CDS view need for `SELECT` in ABAP Cloud?** C1 with
   visibility for cloud development.
3. **What does C0 allow, and what is required of the provider?** Adding
   extension fields at defined extension points; the provider must add
   extensibility annotations and use C0/C1 data sources (SRC-CLOUD-016).
4. **Where can you find successors?** API State tab for deprecated objects,
   Cloudification Repository JSON/viewer.
5. **What is the difference between a released API and a classic API?**
   Released APIs have a release contract and are Level A; classic APIs are
   SAP-classified objects (often BAPIs) with stability expectations but no
   release for ABAP Cloud, Level B.
6. **How does ATC know the API states for an ECC system?** It reads the
   Cloudification Repository JSON via URL in the check attributes.
7. **Why are there release-specific PCE files?** Private Edition and
   on-premise customers run different feature pack stacks; the "Latest" file
   reflects only the newest (SRC-CLOUD-004).
8. **What would you do if `ME_PROCESS_PO_CUST` logic must move to Level A?**
   Re-implement it in BAdIs of `ES_MMPUR_PROCESS_PO_CLOUD`, after checking
   the available methods cover the logic.
9. **Can you release your own objects?** Yes, for example a wrapper with C1.
10. **What is the risk of a deprecated API?** It will be removed after the
    deprecation period; plan migration to the successor.

## 24. Mastery checklist

- [ ] I can state all five contracts from memory.
- [ ] I can check an API state in ADT and in the Cloudification viewer.
- [ ] I have run a successor lookup for my most-used tables.
- [ ] I can release a wrapper with C1 and explain why not C2.
- [ ] I can explain the Level A/B/C consequence of each lookup result.

## 25. Related topics

- [SAP-CLOUD-MODEL-001](01-abap-cloud-development-model.md)
- [SAP-CLOUD-ONPREM-001](03-developer-extensibility-on-premise-and-private-cloud.md)
- [SAP-CLOUD-BTP-ABAP-001](04-btp-abap-environment.md)
- [SAP-CLOUD-TOOLING-001](05-abap-cloud-tooling.md)
- [SAP-ABAP-SQL-001](../02-Modern-ABAP/02-abap-sql.md)
- [SAP-ABAP-UNIT-001](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md)
- [SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md)
- [SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)

## 26. Official documentation and references

- SRC-CLOUD-001 ABAP Keyword Documentation: release contract
- SRC-CLOUD-003 SAP cheat sheet: ABAP for Cloud Development (finding released APIs)
- SRC-CLOUD-004 Cloudification Repository files and README
- SRC-CLOUD-016 C0 developer extensibility for CDS data models
- SRC-CLOUD-017 Released ABAP classes cheat sheet
- SRC-CC-002 ATC recommendations for Clean Core governance

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for contracts, states, successors listed; Medium for ADT dialog labels and the EML example.
- Verified against: SRC-CLOUD-001, SRC-CLOUD-003, SRC-CLOUD-004, SRC-CLOUD-016, SRC-CLOUD-017
- Not verified: meaning of `notToBeReleasedStable`; field and alias names of `I_PurchaseOrderTP_2`; exact ADT labels for releasing objects.
