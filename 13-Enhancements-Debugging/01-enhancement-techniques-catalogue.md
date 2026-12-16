---
id: SAP-ENH-CATALOGUE-001
title: Enhancement Techniques Catalogue with Clean Core Levels
domain: ENH
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-ENH-FINDING-001
  - SAP-ENH-DEBUGGER-001
  - SAP-ENH-RCA-001
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
  - SAP-CC-LEVELS-001
  - SAP-CC-ATC-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-BROWNFIELD-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-ONPREM-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Kernel BAdIs and the Enhancement Framework: SAP NetWeaver 7.0 (general knowledge). Released BAdIs in ABAP Cloud on-stack: S/4HANA 2022."
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 10
tags: [enhancements, badi, user-exit, customer-exit, bte, enhancement-framework, enhancement-spot, implicit-enhancement, explicit-enhancement, modification, key-user, released-badi, switch-framework, clean-core]
aliases: [enhancement catalogue, BAdI vs user exit, kernel BAdI, new BAdI, classic BAdI, enhancement point, enhancement section, CMOD, SMOD, SE18, SE19, custom logic]
sources: [SRC-ENH-002, SRC-ENH-003, SRC-ENH-005, SRC-ENH-009, SRC-ENH-010, SRC-ENH-011, SRC-CC-001, SRC-CC-002, SRC-CC-018, SRC-CC-022]
---

# Enhancement Techniques Catalogue with Clean Core Levels

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate (each technique is simple; choosing the right one in a grown system is advanced) |
| Estimated effort | 10 hours (at 10 h/week: about 1 week) |
| Market relevance | High - every S/4HANA conversion and every RISE project asks "which exits do we have, and how clean are they?" |
| Future relevance | High for released BAdIs and key user logic; declining for user exits, customer exits and enhancement points |
| Clean Core relevance | Central: the enhancement technique chosen often decides the level of the whole extension |
| Products and releases | SAP ECC 6.0, S/4HANA on-premise and Private Edition (all techniques); S/4HANA Public Edition and BTP ABAP environment (released extension points only) |
| Deployment models | ECC, on-premise, private cloud (all); public cloud and BTP ABAP environment (Level A techniques only) |

> **SAP official:** The level of an extension is defined in [Clean Core Levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001). This module does not repeat the level definitions. It maps each enhancement technique to the level it usually produces and explains what makes the level move.

## 1. Executive summary

SAP offers more than a dozen ways to change standard behaviour without copying a program. They were added over thirty years, and each generation solved the weaknesses of the previous one:

| Generation | Techniques | Typical level |
| --- | --- | --- |
| R/2 and early R/3 | User exits (form routines in SAP includes), modifications | D (with an SD exception, see 4.2) |
| R/3 3.x-4.x | Customer exits (SMOD/CMOD), Business Transaction Events | B when SAP still recommends the exit and the code uses classic APIs (verify per exit) |
| R/3 4.6-ECC | Classic BAdIs (SE18/SE19) | B, or C if the implementation reads internal objects |
| NetWeaver 7.0+ | Enhancement Framework: kernel (new) BAdIs, enhancement spots, implicit and explicit enhancement points and sections, class and function module enhancements, Switch Framework | Kernel BAdI implementations: B or C. Enhancement points and sections: D |
| S/4HANA | Key user extensibility (custom fields, custom logic), released BAdIs, RAP BO and CDS extensions, business events | A |

Three rules carry most of the value:

1. **Prefer the newest technique that offers a hook at the right place**: key user custom logic or a released BAdI first, then a classic or kernel BAdI, then a customer exit or BTE. An enhancement point or a modification is the last resort.
2. **The technique sets a floor, the code inside sets the rest.** A released BAdI implementation that reads `EKKO` directly is not Level A. A classic BAdI that calls only classic APIs can be Level B.
3. **Implicit and explicit enhancement points and sections are both Level D**, according to an SAP author (SRC-CC-001). Treating explicit points as "SAP-prepared and therefore clean" is a common and costly mistake.

## 2. Learning objectives

After this module you can:

1. Name every SAP enhancement technique and explain how it is called at runtime.
2. Assign the usual clean core level to each technique and explain what raises or lowers it.
3. Choose a technique for a new requirement with a defensible order of preference.
4. Write the caller and implementer side of a kernel BAdI and implement a released BAdI in ABAP Cloud.
5. Recognise enhancement implementations in an ATC result and propose a cleaner replacement.
6. Explain the Switch Framework and why an implementation can exist but never run.
7. Answer interview questions comparing user exits, customer exits, classic BAdIs and kernel BAdIs.

## 3. Prerequisites

- [Clean Core Levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001): the level definitions.
- Classic ABAP experience: function modules, classes and interfaces, includes, transport requests.
- Helpful: [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001) for the checks that report enhancement technologies.

## 4. Conceptual explanation

### 4.1 Vocabulary

| Term | Meaning |
| --- | --- |
| Enhancement option | A place in SAP code where customer code may be added: a call to an exit, a BAdI call, an enhancement point or an implicit position |
| Definition (provider) side | What SAP (or a framework developer) builds: the exit, the BAdI definition, the enhancement spot |
| Implementation (consumer) side | What the customer builds: the exit include, the BAdI implementation, the enhancement implementation |
| Explicit | SAP placed the hook in the source code on purpose |
| Implicit | The hook exists automatically at technically defined positions (for example start and end of a function module or method), without SAP preparing anything (SRC-ENH-009) |
| Single use / multiple use | Whether one or several implementations may run for one call (SRC-ENH-002) |
| Filter | A value that selects which BAdI implementation runs (for example a country or a sales organisation) |
| Released extension point | An extension option released for ABAP Cloud under the extension contract, such as a released BAdI or an extensible RAP business object |

### 4.2 User exits (form routines in SAP includes)

User exits are empty `FORM` routines that SAP placed in includes reserved for customers. The best known are the sales document exits in program `SAPMV45A`, for example include `MV45AFZZ` with routines such as `USEREXIT_SAVE_DOCUMENT_PREPARE` (general knowledge; verify the routine list in your release). To change them you edit the SAP include, which needs an object key registration, so technically each change is a modification.

- **How it runs:** SAP code calls `PERFORM userexit_...` at a fixed point. All customer logic for all sales organisations sits in one include.
- **Strengths:** full access to all global data of the program (the order header and items in work areas and internal tables).
- **Weaknesses:** no interface, no encapsulation, one include for everybody, side effects on global data, conflicts in multi-team landscapes, adjustment in SPAU after upgrades.
- **Level:** formally a modification, so Level D. SAP Note 3589866 treats the SD user exits as meeting the clean core requirements, and SAP Note 3679781 lets these technical modifications be excluded from the clean core ATC check (SRC-CC-001, SRC-CC-022). Code added inside the exit is graded by what it calls, as usual. Details and caveats are in SAP-CC-LEVELS-001.

> **Expert judgment:** The SD exception makes the *technique* acceptable; it does not make 3,000 lines of global-data manipulation inside `MV45AFZZ` maintainable. Move logic out of the include into a class with a clear interface and keep the exit routine as a thin call.

### 4.3 Customer exits (SMOD/CMOD)

Customer exits were SAP's first structured answer. SAP defines an **enhancement** (transaction `SMOD`) that groups components; the customer activates them in an **enhancement project** (transaction `CMOD`) (general knowledge; transaction names not re-verified for this module).

| Component | Mechanism |
| --- | --- |
| Function module exit | SAP code calls `CALL CUSTOMER-FUNCTION '001'`; the runtime calls function module `EXIT_<program>_001`, whose body is a `Z` include the customer writes |
| Screen exit | A subscreen area in which the customer places a subscreen |
| Menu exit | A reserved menu entry with a function code |
| Table / structure exit | Customer include (`CI_*`) in an SAP table or structure |

- **Strengths:** a defined interface (the function module parameters), only active when the project is active.
- **Weaknesses:** one active project per enhancement, so all business units share it; no filter; no multiple implementations.
- **Level:** customer exits are a classic technology. Whether SAP still recommends a given exit is classified in SAP Note 3578329, which is restricted (SRC-CC-018). Where recommended and the code uses only classic APIs, Level B; with internal objects, Level C. **Unverified:** the exact classification per exit and of customer includes; check the note or the ATC result in your system.

### 4.4 Business Transaction Events (BTEs)

BTEs were introduced in FI and neighbouring applications as a publish and subscribe mechanism. SAP publishes an interface (event) and delivers a sample function module; the customer copies the sample, implements it and registers it for the event in Customizing (SRC-ENH-010). SAP distinguishes Publish and Subscribe interfaces (notify, several subscribers possible) and Process interfaces (replace standard logic, one active implementation).

- **How it runs:** the application calls a framework function module that reads the registration and calls the customer function module. Well-known names are transaction `FIBF` and function modules starting `OPEN_FI_PERFORM_` (general knowledge; **Unverified** in the retrieved source text).
- **Level:** classic technology; same reasoning as customer exits (B or C, depending on SAP Note 3578329 and on the code inside).

### 4.5 Classic BAdIs (SE18/SE19)

Classic Business Add-Ins introduced object orientation: SAP defines an interface and a BAdI definition (transaction `SE18`), customers create implementations as classes (transaction `SE19`). SAP code gets an adapter object through `CL_EXITHANDLER=>GET_INSTANCE` and calls interface methods on it (general knowledge).

- **Multiple use** BAdIs allow several active implementations; **filter-dependent** BAdIs select implementations by a filter value.
- **Weaknesses:** the call through the exit handler costs more than a kernel BAdI call; the definition object is not part of the Enhancement Framework, so classic BAdIs were later migrated by SAP into enhancement spots in many applications.
- **Level:** B if the implementation uses only classic APIs and SAP still recommends the BAdI; C if it reads internal tables or calls non-API objects. The purchase order BAdI `ME_PROCESS_PO_CUST` is the standard example in SAP-CC-LEVELS-001.

### 4.6 The Enhancement Framework and kernel (new) BAdIs

The Enhancement Framework unified the hooks under one model with three ideas (SRC-ENH-009):

1. **Enhancement options** are explicit (prepared by SAP in an enhancement spot) or implicit (always present at defined positions).
2. **Enhancement spots** are containers for explicit options. A *simple* spot holds BAdI definitions or explicit points of one kind; a *composite* spot groups spots. There is no standalone kernel BAdI: every BAdI definition lives in an enhancement spot.
3. **Enhancement implementations** are separate transport objects (object type `ENHO`), owned by the customer. They are not overwritten by an upgrade, unlike modifications.

**Kernel BAdIs** (often called "new BAdIs") are BAdI definitions inside enhancement spots, called with dedicated ABAP statements (SRC-ENH-002):

| Element | Behaviour |
| --- | --- |
| BAdI interface | Must include the tag interface `IF_BADI_INTERFACE` |
| `GET BADI` | Creates a BAdI handle. The runtime selects active implementations whose filter conditions match, else a default implementation, else the fallback class |
| `CALL BADI` | Calls the method on all selected implementations (multiple use) or on the one selected (single use) |
| Single use | Exactly one implementation per call; a fallback class is advisable, otherwise `GET BADI` raises `CX_BADI_NOT_IMPLEMENTED` when none is active |
| Multiple use | Methods may have only importing and changing parameters, because several implementations run |
| Filters | Declared in the definition; `GET BADI ... FILTERS` is mandatory when the BAdI has filters |
| Instantiation | New instance per `GET BADI`, reuse of an instance, or context-dependent via `IF_BADI_CONTEXT` |
| Dynamic variants | `GET BADI` with a name at runtime (reference typed `CL_BADI_BASE`, filters as `BADI_FILTER_BINDINGS`) and `CALL BADI ... ->(method)` with a parameter table |

Kernel BAdIs are faster than classic BAdIs because the call is compiled into the program, and the Switch Framework can switch implementations on and off.

- **Level:** the implementation of an SAP kernel BAdI in Standard ABAP is B or C, by the same reasoning as classic BAdIs. If SAP has **released** the BAdI for ABAP Cloud and you implement it in ABAP Cloud language version, it is A (see 4.10). Your own BAdI definitions in your own enhancement spots are custom code; they are not enhancements of SAP at all.

### 4.7 Explicit enhancement points and sections

SAP placed `ENHANCEMENT-POINT` and `ENHANCEMENT-SECTION` statements in its source code and grouped them in enhancement spots. A **point** lets you insert code at that position; a **section** lets you replace the SAP code between `ENHANCEMENT-SECTION` and `END-ENHANCEMENT-SECTION` with your own (general knowledge of the statements; see the ABAP keyword documentation).

- **Strength:** placed where SAP expected a need, with full access to the local and global context.
- **Weakness:** no interface. Your code depends on variable names and the program flow at that point, which SAP may change in any release.
- **Level:** **D.** The ATC check *Allowed SAP enhancement technologies* reports enhancement implementations using enhancement points and sections (SRC-CC-002), and an SAP author confirmed that explicit as well as implicit enhancements are Level D (SRC-CC-001).

### 4.8 Implicit enhancements

Implicit enhancement options exist without any preparation (SRC-ENH-009), at positions such as:

- start and end of a function module, method, form routine and include;
- end of the parameter list of a function module (additional parameters) and of a method;
- class enhancements: additional attributes and methods, pre-, post- and overwrite-exit methods;
- certain declaration areas (for example the end of a structure type definition in source code).

The availability of each position is general knowledge and depends on the object type; show them in the editor with the enhancement mode (SE80) or in ADT, and verify in your release.

- **Level:** **D**, for the same reasons as explicit points. An overwrite-exit method that replaces an SAP method is the most fragile form of all.

> **Technical restriction:** Implicit enhancements are not available in ABAP Cloud. ABAP Cloud development uses only released extension points (SRC-ENH-005).

### 4.9 Modifications

A modification changes an SAP repository object directly: source code, screens, Dictionary objects. The Modification Assistant records changes so they can be compared after an upgrade in `SPAU` (and `SPDD` for Dictionary objects), see [Custom code migration process](../17-Migration/02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001).

- **Level:** **D**, reported by the ATC check *Search for customer modifications* (SRC-CC-002). The SD user exit exception in 4.2 is the only SAP-documented relaxation found for this module.
- Modifications need an object key (SSCR registration) on-premise and are not possible in S/4HANA Public Edition or the BTP ABAP environment.

### 4.10 Released BAdIs and other released extension points (Level A)

In ABAP Cloud, only objects released for the purpose may be used. For enhancements the relevant contract is the extension contract (C0): SAP releases BAdIs, RAP behavior definitions, CDS views and structures for extension (see [Released APIs and release contracts](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md), SAP-CLOUD-RELEASED-APIS-001).

| Released extension point | Typical use |
| --- | --- |
| Released BAdI (developer extensibility) | Validation, determination or field control in an SAP business process, implemented in ABAP Cloud in ADT |
| Released BAdI (key user, *Custom Logic* app) | The same BAdIs, or a subset, implemented in the browser in "ABAP for Key Users" |
| RAP BO extension | Additional determinations, validations, actions or fields on an extensible SAP RAP business object |
| CDS view and data model extension | Custom fields on released CDS views, `EXTEND VIEW ENTITY` on views released for extension |
| Business events | Reacting asynchronously, on-stack or side-by-side, instead of hooking into the transaction |

SAP lists developer extensibility content on the SAP Business Accelerator Hub: for S/4HANA Cloud the developer extensibility page shows released BAdIs, classes, interfaces, CDS views, behavior definitions and authorization objects; key user extensibility shows BAdIs and CDS views (SRC-ENH-005). In ADT, released BAdIs appear in the **Released Objects** tree, for example `MM-PUR-REQ` > *Enhancements* > *Enhancement Spots* > `MM_PUR_S4_PR` with BAdI `MM_PUR_S4_PR_CHECK` (SRC-ENH-003). Finding them systematically is covered in [Finding released BAdIs and extension points](02-finding-extension-points-and-troubleshooting.md) (SAP-ENH-FINDING-001).

- **Level:** **A**, provided the implementation is written in ABAP Cloud language version and uses only released APIs inside. On-premise and in Private Edition, released BAdIs are available on S/4HANA 2022 and later (see [Developer extensibility on-premise and private cloud](../04-ABAP-Cloud/03-developer-extensibility-on-premise-and-private-cloud.md), SAP-CLOUD-ONPREM-001).

### 4.11 Key user extensibility

Key user tools (custom fields, custom logic, custom CDS views, custom business objects, UI adaptation) produce Level A extensions without ADT (see SAP-CC-LEVELS-001). For enhancement purposes, the **Custom Logic** app lets a key user implement released BAdIs in a restricted ABAP dialect. The limits are deliberate: no access to non-released objects, limited statements, and runtime restrictions. When the logic outgrows the key user dialect, move it to developer extensibility on the same BAdI.

> **Release note:** SAP Notes 3593439 and 3605376 fix false-positive ATC findings for key user objects (SRC-CC-022, as summarised in SAP-CC-ATC-001).

### 4.12 Switch Framework

The Switch Framework controls whether repository objects, including enhancement implementations, are active. It uses business function sets, business functions and switches (SRC-ENH-011). SAP uses it for industry solutions and enhancement packages: an enhancement implementation assigned to a switch runs only when the switch is on. Activation is usually through transaction `SFW5` (general knowledge; **Unverified** in the retrieved source).

For a developer this matters mostly when debugging: an SAP implementation of a BAdI may be inactive because its business function is off, and some business functions cannot be switched off once on.

### 4.13 Summary table

| Technique | Defined by | Interface | Multiple implementations | Filter | Upgrade behaviour | Usual level |
| --- | --- | --- | --- | --- | --- | --- |
| User exit (form in SAP include) | SAP | None (global data) | No (one include) | No | SPAU | D; SD exits accepted per Note 3589866 |
| Customer exit | SAP (SMOD) | Function module parameters | No (one project) | No | Stable | B or C (verify per exit) |
| BTE | SAP | Function module parameters | P/S: yes; process: one | By country/application (Customizing) | Stable | B or C (verify) |
| Classic BAdI | SAP (SE18) | Interface | If multiple use | Optional | Stable | B or C |
| Kernel BAdI (SAP, not released) | SAP (enhancement spot) | Interface | If multiple use | Optional | Stable | B or C |
| Released BAdI in ABAP Cloud | SAP (released, C0) | Interface | If multiple use | Optional | Stable by contract | A |
| Key user custom logic | SAP (released) | Interface | Per BAdI | Per BAdI | Stable by contract | A |
| Explicit enhancement point or section | SAP (enhancement spot) | None | Yes | No | Must be checked after upgrade | D |
| Implicit enhancement | Automatic | None | Yes | No | Must be checked after upgrade | D |
| Modification | Customer | None | n/a | n/a | SPAU / SPDD | D |
| RAP BO / CDS extension (released) | SAP (C0) | RAP / CDS syntax | Yes | n/a | Stable by contract | A |

## 5. Internal working and architecture

### 5.1 How the runtime finds BAdI implementations

For a kernel BAdI, `GET BADI` evaluates (SRC-ENH-002):

1. All **active** implementations of the BAdI. An implementation is active when its enhancement implementation is active and, if assigned to a switch, the switch is on.
2. The **filter conditions** of each implementation against the filter values passed with `FILTERS`.
3. If none matches: an implementation flagged as **default**; if there is none, the **fallback class** of the definition.
4. For single use, exactly one must remain, otherwise an exception is raised.

The handle holds references to the selected implementation instances. `CALL BADI` then calls the interface method on each of them. If the handle is initial or empty, a multiple-use `CALL BADI` does nothing, which is why "the BAdI is not triggered" usually means "no implementation was selected", not "the call was skipped".

### 5.2 Transport and ownership

| Object | Object type (general knowledge) | Owner |
| --- | --- | --- |
| Enhancement spot | `ENHS` | Definer |
| Composite enhancement spot | `ENSC` | Definer |
| Enhancement implementation | `ENHO` | Implementer |
| Composite enhancement implementation | `ENHC` | Implementer |
| Classic BAdI definition / implementation | `SXSD` / `SXCI` | SAP / customer |
| Customer exit project | `CMOD` | Customer |

Enhancement implementations are customer objects in the customer namespace, so they are not overwritten by an SAP upgrade (SRC-ENH-009). This is what makes BAdIs and enhancement points "upgrade-safe" in the narrow sense: they survive. Whether they still *work* after the upgrade depends on whether SAP changed the code around them, which is the real difference between an interface (BAdI) and no interface (enhancement point).

### 5.3 How ATC sees enhancements

| ATC check (SRC-CC-002) | What it reports for enhancements |
| --- | --- |
| *Allowed SAP enhancement technologies* | `ENHO` objects using technologies not allowed for clean core, such as enhancement points and sections |
| *Search for customer modifications* | Modified SAP objects, including user exit includes (exception: SAP Note 3679781 for SD exits) |
| *Usage of APIs* | What the code inside any exit or BAdI calls: released, classic API, internal object, no API |

The level of an enhancement is therefore the worst of two findings: the technique (enhancement technologies or modification check) and the content (API usage).

## 6. Business use cases

| Requirement | Natural technique |
| --- | --- |
| Reject a purchase requisition for a blocked supplier category | Released BAdI `MM_PUR_S4_PR_CHECK` (where available) or classic purchasing BAdI |
| Default a custom field in the sales order | Key user custom field plus custom logic, or the SD user exits on older releases |
| Add a substitution in FI posting | Substitution rules or a BTE, depending on release and requirement |
| Add a field to a Fiori app and its OData service | Key user custom field (extends the released CDS view and the UI) |
| Notify a warehouse system when a goods movement is posted | Business event (Level A) instead of a synchronous exit |
| Change a value in a retail article listing run | Classic BAdI of the retail application, if no released extension point exists |

## 7. Technical use cases

- **Inventory:** list all enhancement implementations, exits and modifications of a system as input to a conversion (see SAP-MIG-CUSTOM-CODE-001).
- **Refactoring:** move code from an implicit enhancement into a BAdI implementation at the same or a nearby point.
- **Own frameworks:** define your own enhancement spot and BAdI in a reusable custom component so that country variants plug in without modifying the core (the caller side example in section 9.1).
- **Testing:** use BAdI test doubles (`CL_ABAP_BADI_TEST_DOUBLE`-style frameworks exist; **Unverified** for this module, see [ABAP Unit and test doubles](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md), SAP-ABAP-UNIT-001).

## 8. Step-by-step: choosing an enhancement technique

1. **Write down the requirement in business terms** and when it must happen (before save, on save, after save, asynchronously).
2. **Check whether it must be synchronous.** If "after the document is saved" is enough, prefer a business event (Level A).
3. **Search released extension points** in this order: Custom Logic app (key user), ADT Released Objects tree, SAP Business Accelerator Hub (SAP-ENH-FINDING-001).
4. **If none fits, search classic hooks**: kernel or classic BAdIs of the application, customer exits, BTEs. Check SAP Note 3578329 or the ATC result for the technology's status.
5. **Check the data the hook offers.** If you need more data, read it through released or classic APIs inside the BAdI; do not jump to an enhancement point just to reach a global variable.
6. **Only if nothing exists**, consider an implicit or explicit enhancement. Document it as Level D, obtain approval with an expiry date, and isolate the logic in a class so that the enhancement is one line.
7. **Never modify** unless a business-critical requirement cannot be met otherwise; record the reason in the clean core exception log.
8. **Implement, test and run ATC** with the clean core variant (see SAP-CC-ATC-001).

## 9. Code examples

### 9.1 Defining and calling your own kernel BAdI (caller side)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (any) or BTP ABAP environment |
| Target release | S/4HANA 2022 or later for ABAP Cloud; any NetWeaver 7.0+ release for Standard ABAP |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects: enhancement spot `ZES_SUPPLIER_RULES`, BAdI `ZBADI_SUPPLIER_RULE` (multiple use, filter `COUNTRY`), interface `ZIF_SUPPLIER_RULE`, fallback class `ZCL_SUPPLIER_RULE_FALLBACK` |
| Required released APIs | None (custom objects only) |
| Clean Core | Level A in ABAP Cloud; it is custom code, not an enhancement of SAP |
| Known limitations | Enhancement spot and BAdI definition are created in the form-based editor; only the code is shown |
| Verification | Illustrative or pseudocode |

```abap
" Interface of the BAdI. Including IF_BADI_INTERFACE is mandatory.
INTERFACE zif_supplier_rule PUBLIC.
  INTERFACES if_badi_interface.
  TYPES: BEGIN OF ty_result,
           blocked TYPE abap_boolean,
           reason  TYPE string,
         END OF ty_result.
  METHODS check
    IMPORTING iv_supplier TYPE zsupplier_id
    CHANGING  cs_result   TYPE ty_result.
ENDINTERFACE.

CLASS zcl_supplier_check DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS is_blocked
      IMPORTING iv_supplier      TYPE zsupplier_id
                iv_country       TYPE zcountry_code
      RETURNING VALUE(rs_result) TYPE zif_supplier_rule=>ty_result.
ENDCLASS.

CLASS zcl_supplier_check IMPLEMENTATION.
  METHOD is_blocked.
    DATA lo_badi TYPE REF TO zbadi_supplier_rule.

    " Filters are mandatory because the BAdI defines filter COUNTRY.
    GET BADI lo_badi FILTERS country = iv_country.

    " Multiple use: every matching implementation is called in turn.
    CALL BADI lo_badi->check
      EXPORTING iv_supplier = iv_supplier
      CHANGING  cs_result   = rs_result.
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Implementing a released BAdI in ABAP Cloud (implementer side)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Cloud Public Edition; S/4HANA on-premise or Private Edition 2022+ where the BAdI is released |
| Target release | Check the release state of `MM_PUR_S4_PR_CHECK` in your system |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_PUBLIC_CLOUD, S4HANA_PRIVATE_CLOUD, S4HANA_ON_PREMISE |
| Required objects | Enhancement spot `MM_PUR_S4_PR`, BAdI `MM_PUR_S4_PR_CHECK`, interface `IF_MM_PUR_S4_PR_CHECK` (SRC-ENH-003); example implementation class `ZCL_PR_CHECK_DELIV_DATE` |
| Required released APIs | `CL_ABAP_CONTEXT_INFO` |
| Clean Core | Level A |
| Known limitations | Component names of the item table row type and of message structure `MMPUR_S_MESSAGES` are not reproduced here; open them in ADT (F2) before coding |
| Verification | Requires target-system verification |

```abap
CLASS zcl_pr_check_deliv_date DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_badi_interface.
    INTERFACES if_mm_pur_s4_pr_check.
ENDCLASS.

CLASS zcl_pr_check_deliv_date IMPLEMENTATION.
  METHOD if_mm_pur_s4_pr_check~check.
    " Released API for the system date (no sy-datum in ABAP Cloud style)
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    LOOP AT purchaserequisitionitem_table ASSIGNING FIELD-SYMBOL(<ls_item>).
      " <delivery date component> : look up the real component name in ADT
      " IF <ls_item>-<delivery date component> < lv_today.
      "   APPEND VALUE #( " <message components of MMPUR_S_MESSAGES>
      "                 ) TO messages.
      " ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
```

> **Unverified:** The commented lines are placeholders on purpose. The tutorial (SRC-ENH-003) shows that the method `CHECK` receives the item table `purchaserequisitionitem_table` and returns `messages`; the exact component names were not reproduced from the source and must be read in ADT.

The enhancement implementation itself is created in ADT with *New > Other ABAP Repository Object > BAdI Enhancement Implementation*, then the BAdI implementation is added with the class above (SRC-ENH-003). The tutorial tests it in the Fiori app *Manage Purchase Requisitions (Professional)*.

### 9.3 The same hook in four generations (reading comparison)

| Attribute | Value |
| --- | --- |
| SAP product | SAP ECC 6.0 or S/4HANA on-premise |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Hypothetical SAP program and exit names, used only to compare call styles |
| Required released APIs | None |
| Clean Core | See the comment on each block |
| Known limitations | Not a runnable program; four fragments that SAP code (not customer code) would contain |
| Verification | Illustrative or pseudocode |

```abap
" 1) User exit: SAP calls an empty FORM in a customer-modifiable include (D, SD exception)
PERFORM userexit_check_item USING ls_item.

" 2) Customer exit: runtime calls EXIT_<program>_001 if the CMOD project is active
CALL CUSTOMER-FUNCTION '001'
  EXPORTING is_item  = ls_item
  IMPORTING ev_error = lv_error.

" 3) Classic BAdI: adapter object from the exit handler
DATA lo_classic TYPE REF TO if_ex_<classic_badi>.
CALL METHOD cl_exithandler=>get_instance
  CHANGING instance = lo_classic.
lo_classic->check_item( is_item = ls_item ).

" 4) Kernel BAdI: compiled call, filter-based selection
DATA lo_badi TYPE REF TO <kernel_badi>.
GET BADI lo_badi FILTERS bukrs = ls_item-bukrs.
CALL BADI lo_badi->check_item EXPORTING is_item = ls_item.
```

### 9.4 What an explicit enhancement looks like (Level D, for recognition only)

| Attribute | Value |
| --- | --- |
| SAP product | SAP ECC 6.0 or S/4HANA on-premise |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Hypothetical enhancement spot `ES_<SAP_PROGRAM>` and enhancement implementation `ZEI_ITEM_DEFAULTS` |
| Required released APIs | None |
| Clean Core | Level D: reported by *Allowed SAP enhancement technologies* |
| Known limitations | Shows the pattern to recognise in an inventory, not a recommendation |
| Verification | Illustrative or pseudocode |

```abap
" SAP source (provider side):
ENHANCEMENT-POINT ep_item_defaults SPOTS es_sap_program.

" Customer enhancement implementation, shown inline by the editor:
ENHANCEMENT 1 zei_item_defaults.
  " Depends on SAP's local variable names - breaks silently if SAP renames them
  IF ls_vbap-pstyv = 'ZTAN'.
    ls_vbap-zz_route_hint = zcl_route_hint=>for_item( ls_vbap ).  " keep logic in a class
  ENDIF.
ENDENHANCEMENT.
```

## 10. Explanation of the code

- **9.1** shows that BAdIs are also a design tool for your own code. The caller does not know the implementations; country teams add implementations in their own packages. `GET BADI` with `FILTERS` is required because the BAdI defines a filter; a multiple-use BAdI method has only importing and changing parameters (SRC-ENH-002).
- **9.2** shows the implementer side for a released BAdI: the class implements `IF_BADI_INTERFACE` and the BAdI interface, and uses only released APIs (`CL_ABAP_CONTEXT_INFO`). The placeholders mark where you must read the real component names.
- **9.3** contrasts how SAP calls each generation. This helps when reading SAP code in the debugger: `PERFORM userexit_`, `CALL CUSTOMER-FUNCTION`, `CL_EXITHANDLER` and `GET BADI`/`CALL BADI` are the four patterns to search for.
- **9.4** shows why enhancement points are fragile: the customer code refers to `ls_vbap`, a variable of SAP's program. If SAP renames it or moves the point, the enhancement either fails to compile or, worse, runs on different data.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    R["Requirement to change<br/>SAP standard behaviour"] --> A{"Can it be asynchronous?"}
    A -- yes --> EV["Business event<br/>(Level A)"]
    A -- no --> K{"Released BAdI in<br/>Custom Logic app?"}
    K -- yes --> KU["Key user custom logic<br/>(Level A)"]
    K -- no --> D{"Released BAdI or RAP/CDS<br/>extension point?"}
    D -- yes --> DE["Developer extensibility<br/>in ABAP Cloud (Level A)"]
    D -- no --> C{"Classic/kernel BAdI,<br/>customer exit or BTE?"}
    C -- yes --> CL["Classic hook, classic APIs<br/>(Level B, C if internal objects)"]
    C -- no --> U{"SD user exit<br/>(SAPMV45A etc.)?"}
    U -- yes --> UE["User exit, thin call to a class<br/>(Note 3589866)"]
    U -- no --> E["Enhancement point / implicit<br/>(Level D, approval + expiry)"]
    E --> M["Modification only as<br/>last resort (Level D)"]
```

```mermaid
sequenceDiagram
    participant SAP as SAP program
    participant RT as ABAP runtime
    participant I1 as Impl. (filter DE)
    participant FB as Fallback class
    SAP->>RT: GET BADI lo_badi FILTERS country = 'DE'
    RT->>RT: select active implementations<br/>matching filter (switch on?)
    alt implementation found
        RT-->>SAP: handle with I1
        SAP->>I1: CALL BADI lo_badi->check
    else none found
        RT-->>SAP: handle with fallback (or empty)
        SAP->>FB: CALL BADI lo_badi->check
    end
```

## 12. Best practices

- Keep every exit, BAdI method or enhancement to a thin call into a class you own. The class is testable with ABAP Unit; the hook is not.
- One implementation per business purpose. Ten unrelated rules in one BAdI implementation recreate the "one include for everybody" problem of user exits.
- Use filters where the BAdI offers them instead of `IF` statements on organisational units.
- Name implementations after the requirement (`ZEI_PR_BLOCK_SUPPLIER_CAT`), not after the developer or ticket.
- Record the level of each enhancement in the inventory and review Level C and D items at every upgrade.
- For your own frameworks, define kernel BAdIs with a fallback class so that `GET BADI` never fails for single-use BAdIs.
- In ABAP Cloud, check the release state of a BAdI before designing around it; a BAdI visible in the Custom Logic app is the strongest signal of stability.

## 13. Common mistakes

| Mistake | Consequence | Better |
| --- | --- | --- |
| Treating explicit enhancement points as clean | Level D findings, upgrade breakage | Use a BAdI; accept D only with approval (SRC-CC-001) |
| Writing business logic directly in `MV45AFZZ` | Untestable, merge conflicts between teams | Thin form calling a class |
| Activating a second CMOD project for the same enhancement | Not possible; teams overwrite each other | Coordinate one project, or move to a BAdI |
| Forgetting `FILTERS` on a filtered BAdI | Syntax error in the caller | Pass all filters |
| Single-use BAdI without fallback | Exception when no implementation is active | Provide a fallback class |
| Implementing a released BAdI in Standard ABAP and reading `EKKO` | Not Level A despite the released BAdI | ABAP Cloud language version and released views |
| Assuming the implementation runs because it is active | Filter mismatch or switch off | Debug `GET BADI` (SAP-ENH-FINDING-001) |

## 14. Anti-patterns

- **The "god exit":** one user exit or BAdI implementation with hundreds of `IF vkorg = ...` branches.
- **Enhancement as patch:** an implicit enhancement at the end of an SAP function module that silently corrects SAP results instead of fixing the root cause or raising an SAP incident.
- **Overwrite-exit methods** that replace SAP methods entirely; after an upgrade nobody notices that SAP fixed bugs in the original.
- **Copy-and-modify:** copying an SAP program to `Z` to avoid an exit. The copy no longer receives SAP corrections and is not an extension at all.
- **Database writes to SAP tables** inside any hook: Level D whatever the technique.

## 15. Performance considerations

- Kernel BAdI calls are compiled into the program and cheaper than classic BAdI calls through the exit handler (SRC-ENH-002 describes the statements; the relative cost is general knowledge).
- Many hooks are called per item or per field (for example screen field control). A `SELECT` inside a per-item exit multiplies quickly; buffer reads per document, not per item.
- Multiple-use BAdIs call every matching implementation; ten implementations of a per-item BAdI cost ten calls per item.
- Measure with the ABAP profiler and SQL trace (see [Runtime analysis and traces](04-runtime-analysis-and-traces.md), SAP-ENH-TRACES-001).

## 16. Security considerations

- Hooks run in the user's context; an exit that reads HR or pricing data must perform its own authority checks where the standard program would not.
- A modification or an enhancement section can switch off standard checks unnoticed. Review every `ENHANCEMENT-SECTION` replacement for removed `AUTHORITY-CHECK` statements.
- Key user custom logic is restricted by design; do not ask for broader authorisations to work around that.
- Treat changes to enhancement implementations like code changes: same review and transport rules.

## 17. Testing strategies

- Unit-test the class behind the hook with ABAP Unit; the hook itself only maps parameters.
- For BAdIs you define, test the caller with test doubles for the BAdI (see SAP-ABAP-UNIT-001).
- For released BAdIs, test through the Fiori app or the RAP BO (for example with EML in a test class; see [RAP testing](../06-RAP/10-rap-testing.md), SAP-RAP-TESTING-001).
- After each upgrade, re-run the business test cases touching Level C and D enhancements first; they are the most likely to break.

## 18. Debugging and troubleshooting

| Symptom | First check |
| --- | --- |
| BAdI implementation never runs | Implementation active? Filter values match? Business function switch on? Right BAdI (several similar names)? |
| Customer exit never runs | CMOD project active? Correct component (function exit number)? |
| User exit runs but changes are lost | Changed a copy of the work area instead of the global data, or a later SAP step overwrites the value |
| Enhancement code runs twice | Several enhancement implementations at the same point, or a multiple-use BAdI with two matching implementations |
| Runs in dialog but not in background or update task | Different user, different code path, or update task processing (SAP-ENH-DEBUGGER-001) |

The full systematic workflow is in [Finding released BAdIs and extension points](02-finding-extension-points-and-troubleshooting.md) (SAP-ENH-FINDING-001), section 8.

## 19. Alternatives and trade-offs

| Option | Gain | Cost |
| --- | --- | --- |
| Released BAdI | Level A, contract-stable | May not exist at the needed point or offer the needed data |
| Business event and side-by-side | Decoupled, Level A | Asynchronous; cannot block the save |
| Classic BAdI | Available almost everywhere | Level B or C; no contract |
| Enhancement point | Reaches any data at any point | Level D; manual re-check at each upgrade |
| Process change | No code | Needs business agreement |
| SAP influence request | Future released extension point | Slow; no guarantee |

> **Expert judgment:** Many enhancement points in brownfield systems exist because a BAdI "did not provide the field". In most such cases the missing data can be read with a released or classic API inside the BAdI, which keeps the extension at B or better.

## 20. Real-world enterprise scenarios

1. **Fashion retailer, purchase order checks.** Season validation ran in an implicit enhancement in a purchasing function module. The team moved it to classic BAdI `ME_PROCESS_PO_CUST`, reading season data through a wrapper (see [Wrapper pattern](../03-Clean-Core/04-wrapper-pattern.md), SAP-CC-WRAPPER-001): from D to B, with an ABAP Unit test for the first time.
2. **Sales order defaults in a multi-country rollout.** Each country had its own block in `MV45AFZZ`. The team kept the user exit as one line calling a kernel BAdI they defined with a filter on sales organisation; each country now owns its implementation.
3. **FI substitution via BTE.** A BTE implementation read a custom table and changed the posting. It stayed a BTE (classic, recommended at the time of assessment) and was documented as Level C because of an internal table read.
4. **Public cloud project.** A requirement for purchase requisition validation was implemented in the Custom Logic app on a released BAdI by a key user, then moved to ADT when the logic required a released API call that the key user dialect did not support.

## 21. Hands-on exercises

1. In a system you can use, list five enhancement implementations (`ENHO`) and classify each as BAdI implementation, explicit enhancement or implicit enhancement.
2. Find the CMOD projects of the system and the SMOD enhancements they contain. Which are active?
3. In ADT, open the Released Objects tree and find one released BAdI for the purchasing application component.
4. Define your own enhancement spot with a multiple-use, filter-dependent BAdI and a fallback class, and call it from a test class.

## 22. Exercises with reference solutions

**Exercise 1.** A classic BAdI implementation calls BAPI `BAPI_PO_CHANGE` and reads table `EKBE`. What level, and how do you improve it?

*Solution:* The BAdI technique and the BAPI allow Level B; the direct `EKBE` read is an internal object, so the extension is Level C. Replace the read with a released CDS view if one exists, or wrap it (SAP-CC-WRAPPER-001); then it can reach B.

**Exercise 2.** A colleague says: "The point is explicit, SAP put it there, so it is safe." Respond.

*Solution:* Explicit enhancement points have no interface; customer code depends on SAP's local variables and flow. The ATC check *Allowed SAP enhancement technologies* reports them, and an SAP author confirms they are Level D like implicit ones (SRC-CC-001, SRC-CC-002).

**Exercise 3.** Your single-use custom BAdI raises an exception in production after a transport. Why?

*Solution:* For single use, `GET BADI` requires exactly one implementation. Either none is active in production (implementation not transported or switched off) and there is no fallback class, or two are active. Add a fallback class and check the transports.

**Exercise 4.** Classify: SD user exit in `MV45AFZZ` that calls a Z class, which uses only released CDS views.

*Solution:* The technique is formally a modification, but SAP Note 3589866 accepts SD user exits and Note 3679781 allows excluding the modification finding (SRC-CC-022). The content uses released APIs. The result is a clean extension in the level sense; confirm how your ATC version reports it.

## 23. Interview questions and answers

1. **What is the difference between a user exit and a customer exit?** A user exit is an empty form routine in an SAP include that you change directly (technically a modification). A customer exit is called with `CALL CUSTOMER-FUNCTION`, has a function module interface and is activated in a CMOD project.
2. **Classic BAdI versus kernel BAdI?** Classic BAdIs (SE18/SE19) are called through `CL_EXITHANDLER`; kernel BAdIs live in enhancement spots, are called with `GET BADI`/`CALL BADI`, are faster, and integrate with the Switch Framework.
3. **What does single use mean?** Exactly one implementation runs per call; without an active implementation and without fallback, `GET BADI` raises an exception.
4. **Why may multiple-use BAdI methods not have exporting parameters?** Several implementations run in sequence; exporting results from each would overwrite each other, so only importing and changing parameters are allowed (SRC-ENH-002).
5. **What is an enhancement spot?** A container for explicit enhancement options (BAdI definitions or enhancement points and sections). Every kernel BAdI belongs to one.
6. **Implicit versus explicit enhancement?** Explicit options are prepared by SAP in the code; implicit ones exist automatically at defined positions such as the start and end of a function module. Both are Level D for clean core.
7. **Which level is a released BAdI implementation?** Level A if written in ABAP Cloud language version using only released APIs; the technique alone does not guarantee A.
8. **How does ATC detect enhancement technologies?** The check *Allowed SAP enhancement technologies* reports `ENHO` objects that use not allowed technologies; *Search for customer modifications* reports modifications; *Usage of APIs* grades the code inside.
9. **Why are BAdI implementations not overwritten during an upgrade?** They are separate customer transport objects in the customer namespace (SRC-ENH-009). Modifications, by contrast, are changes to SAP objects and must be adjusted in SPAU.
10. **What is the Switch Framework's role?** It switches repository objects, including enhancement implementations, on or off via business functions and switches (SRC-ENH-011). An inactive switch is a common reason why an SAP implementation does not run.
11. **What is a BTE?** A Business Transaction Event: an FI-originated publish and subscribe or process interface where a customer function module, copied from an SAP sample, is registered for an event in Customizing (SRC-ENH-010).
12. **When would you still use an enhancement point today?** When no BAdI, exit, event or process change can meet a business-critical requirement, with the logic isolated in a class, documented as Level D with an expiry date, and approved by the clean core board.
13. **How do you find out whether a BAdI is released?** Released Objects tree in ADT, API state in the object's properties, the Custom Logic app, or the SAP Business Accelerator Hub (SRC-ENH-003, SRC-ENH-005).

## 24. Mastery checklist

- [ ] I can name the four generations of enhancement techniques and their call patterns.
- [ ] I can assign a level to each technique and name the ATC check that reports it.
- [ ] I can explain why both implicit and explicit enhancements are Level D.
- [ ] I can write caller and implementer code for a kernel BAdI, including filters and fallback.
- [ ] I can implement a released BAdI in ABAP Cloud and verify its release state.
- [ ] I can explain the SD user exit exception and its limits.
- [ ] I can choose a technique for a requirement and justify it with the decision flow in section 11.

## 25. Related topics

- [Finding released BAdIs and extension points, and when an enhancement does not trigger](02-finding-extension-points-and-troubleshooting.md) (SAP-ENH-FINDING-001)
- [ABAP debugger in ADT](03-abap-debugger-in-adt.md) (SAP-ENH-DEBUGGER-001)
- [Root cause analysis and SAP incident preparation](06-root-cause-analysis-and-incident-preparation.md) (SAP-ENH-RCA-001)
- [Custom code migration process](../17-Migration/02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001)
- [From classic ABAP to ABAP Cloud over time](../17-Migration/04-classic-to-abap-cloud-over-time.md) (SAP-MIG-ABAP-CLOUD-PATH-001)
- [Clean Core Levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001), [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001), [Clean core decision trees](../03-Clean-Core/03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001), [Brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [Extension architecture](../01-SAP-Architecture/03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)

## 26. Official documentation and references

- SRC-ENH-002: ABAP cheat sheet on BAdIs (SAP samples): `GET BADI`, `CALL BADI`, filters, single and multiple use, dynamic variants.
- SRC-ENH-003: SAP tutorial implementing released BAdI `MM_PUR_S4_PR_CHECK`.
- SRC-ENH-005: developer extensibility content on the SAP Business Accelerator Hub.
- SRC-ENH-009, SRC-ENH-010, SRC-ENH-011: SAP Help on the Enhancement Framework, Business Transaction Events and the Switch Framework.
- SRC-CC-001, SRC-CC-002, SRC-CC-018, SRC-CC-022: clean core levels, ATC checks, SAP Note 3578329 classification, SD user exit notes.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for kernel BAdI behaviour, the Enhancement Framework concept and the levels of enhancement points and modifications; Medium for the levels of customer exits, BTEs and customer includes (SAP Note 3578329 is restricted).
- Verified against: SRC-ENH-002, SRC-ENH-003, SRC-ENH-005, SRC-ENH-009, SRC-ENH-010, SRC-ENH-011, SRC-CC-001, SRC-CC-002, SRC-CC-022.
- Not verified: transaction names `SMOD`, `CMOD`, `SE18`, `SE19`, `FIBF`, `SFW5` and function module prefix `OPEN_FI_PERFORM_` (general knowledge, not seen in retrieved text); `CL_EXITHANDLER=>GET_INSTANCE` signature; the user exit routine names of `MV45AFZZ` in current releases; object type codes in 5.2; component names of `IF_MM_PUR_S4_PR_CHECK~CHECK` parameters; availability of a BAdI test double framework; per-exit classification in SAP Note 3578329. No code was executed, syntax-checked or activated.
