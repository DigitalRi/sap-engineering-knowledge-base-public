---
id: SAP-MIG-PATHS-001
title: ECC to SAP S/4HANA Transition Paths for Developers - New Implementation, System Conversion and Selective Data Transition
domain: MIG
type: module
difficulty: intermediate
priority: P1
prerequisites: []
related_topics:
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-MIG-REMEDIATION-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
  - SAP-MIG-PLAN-001
  - SAP-ARCH-RELEASES-001
  - SAP-ARCH-DEPLOYMENT-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CC-LEVELS-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "Source SAP ERP 6.0; target S/4HANA on-premise, Private Edition or Public Edition (reference: 2025)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 6
tags: [migration, transition-paths, greenfield, brownfield, selective-data-transition, system-conversion, new-implementation, readiness-check, sum, dmo, migration-cockpit, business-partner, cvi, compatibility-scope, upgrade]
aliases: [greenfield, brownfield, bluefield, SDT, shell conversion, mix and match, Software Update Manager, Database Migration Option, Migrate Your Data, upgrade impact analysis]
sources: [SRC-MIG-003, SRC-MIG-004, SRC-MIG-010, SRC-MIG-013, SRC-MIG-014, SRC-MIG-015, SRC-CC-006, SRC-ENH-005]
---

# ECC to SAP S/4HANA Transition Paths for Developers

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours |
| Market relevance | Very high - every ECC customer chooses one of these paths, and the choice decides what happens to custom code |
| Future relevance | High until the ECC base has moved; afterwards the same tools serve S/4HANA upgrades |
| Clean Core relevance | The path decides whether custom code is carried over (conversion) or rebuilt (new implementation) |
| Products and releases | Source SAP ERP 6.0; target S/4HANA on-premise, Private Edition, Public Edition |
| Deployment models | Conversion and SDT: on-premise and Private Edition; Public Edition: new implementation only (general knowledge) |

## 1. Executive summary

SAP describes three transition paths to SAP S/4HANA (SRC-MIG-013):

| Path | Also called | What moves | Custom code consequence |
| --- | --- | --- | --- |
| New implementation | Greenfield | New system; master data and open items migrated; history usually not | Rebuild what is needed, ideally clean (Level A/B); old code is reference only |
| System conversion | Brownfield | The existing system is converted in place, including all data and custom code | All used custom code must be adapted (SAP-MIG-CUSTOM-CODE-001) |
| Selective data transition | SDT, often called bluefield | A new target system built from a shell of the old one or from a template, then data selected by company code, period or other criteria | Custom code is carried over selectively; adaptation as in conversion for what is kept |

For developers, the path determines the work: adaptation and remediation (conversion), selection plus adaptation (SDT), or rebuild plus data migration objects (new implementation). In all cases the same analysis tools tell you what your current custom code means for S/4HANA.

## 2. Learning objectives

1. Describe the three transition paths and their developer workload.
2. Name the tools of each path: Readiness Check, simplification item check, Software Update Manager with DMO, Migration Cockpit.
3. Explain Business Partner conversion as a prerequisite for conversion.
4. Explain the impact of deployment model (on-premise, Private Edition, Public Edition) on custom code.
5. Apply the same tools to S/4HANA-to-S/4HANA upgrades.

## 3. Prerequisites

- [Release strategy](../01-SAP-Architecture/02-release-strategy.md) (SAP-ARCH-RELEASES-001) and [Deployment models](../01-SAP-Architecture/01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001).
- [Clean Core Levels](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001).

## 4. Conceptual explanation

### 4.1 System conversion

The existing ERP system is converted with the **Software Update Manager (SUM)**. If the source database is not SAP HANA, the **Database Migration Option (DMO)** of SUM combines the database migration with the conversion in one procedure (SRC-MIG-013). Before the conversion, prerequisites are checked: simplification item checks (report `/SDF/RC_START_CHECK`, SRC-MIG-010), add-on compatibility, Business Partner conversion, and finance preparation steps (general knowledge).

Developer tasks: usage analysis and deletion, readiness checks, adaptation, `SPDD`/`SPAU`/`SPAU_ENH` during and after the conversion, performance tuning (SAP-MIG-CUSTOM-CODE-001).

### 4.2 New implementation

A new S/4HANA system is configured, ideally close to SAP's best practices; data is migrated. For data migration SAP provides the **SAP S/4HANA Migration Cockpit** with the Fiori app *Migrate Your Data* (SRC-MIG-014):

| Approach | Description |
| --- | --- |
| Staging tables | Data is loaded into staging tables, either from templates (XML or CSV) in a local schema, or from a remote SAP HANA schema filled by other tools (SRC-MIG-014) |
| Direct transfer | Data is transferred directly from an SAP ERP source system via RFC (SRC-MIG-014) |
| Migration Object Modeler | App to adjust predefined migration objects or create own ones; custom fields are added to migration objects automatically (SRC-MIG-014) |

Developer tasks: rebuild needed extensions on released extension points, adjust or create migration objects, write mapping and cleansing logic, interface rebuilds. Old custom code is analysed for requirements, not converted.

### 4.3 Selective data transition

SDT approaches (SRC-MIG-013) include a **shell conversion** (a copy of the system without application data is converted, then selected data is migrated) and **mix and match** (combining elements of a new configuration with selected parts of the old system). SDT relies on specialised tooling and services; according to SRC-MIG-013 SAP does not certify third-party SDT products. For developers, SDT combines conversion-style adaptation of the kept custom code with migration-style data work.

### 4.4 Decision factors relevant to developers

| Factor | Points to |
| --- | --- |
| Large, valuable, well-structured custom code | Conversion or SDT |
| Custom code mostly unused or poorly understood | New implementation, or conversion with aggressive decommissioning |
| Need to keep history in the system | Conversion or SDT |
| Target Public Edition | New implementation; only released extension points (SRC-ENH-005 lists the extension types) |
| Several ERP systems to consolidate | SDT or new implementation |
| Strong clean core goal | New implementation, or conversion plus a remediation programme (SAP-CC-BROWNFIELD-001) |

> **Expert judgment:** The path is a business decision with many non-technical drivers (history, process redesign, timeline, budget). Developers contribute the custom code facts: usage share, readiness findings by category, clean core level distribution. Present them as numbers from the tools, not as opinions.

### 4.5 Analysis tools used in every path

| Tool | Gives |
| --- | --- |
| SAP Readiness Check for SAP S/4HANA | Overview of simplification items, add-ons, custom code (with ATC-based analysis), sizing and more (SRC-MIG-015) |
| Simplification Item Catalog | Searchable list of simplification items with notes (SRC-MIG-004) |
| Simplification List (PDF per release) | Complete list per release, grouped by application (SRC-MIG-003) |
| Simplification item check `/SDF/RC_START_CHECK` | Technical prerequisites in the source system, including compatibility scope usage (SRC-MIG-010) |
| Custom Code Migration app and ATC readiness variant | Custom code work list (SAP-MIG-CUSTOM-CODE-001) |

### 4.6 Business Partner conversion

In S/4HANA, customer and supplier master data is maintained through the Business Partner; the customer-vendor integration (CVI) synchronises the classic tables. Before a conversion, every customer and supplier must have a Business Partner (simplification item *Business Partner Approach*, SRC-MIG-003; CVI FAQ SAP Note 2713963, SRC-MIG-004). Developer contributions: data quality reports, mapping of custom fields, replacement of batch input on customer and supplier transactions (see [Simplification remediation patterns](03-simplification-remediation-patterns.md), SAP-MIG-REMEDIATION-001).

### 4.7 Compatibility scope and obsolete functions

Some ERP functions run in S/4HANA only under the compatibility scope, with usage rights that ended for most items on 31 December 2025 and for a few on 31 December 2030 (SRC-MIG-010). Custom code depending on such functions needs a replacement plan in the transition project, not later.

### 4.8 Cloud deployment considerations

| Target | Custom code options |
| --- | --- |
| S/4HANA on-premise | All levels technically possible; clean core is a choice |
| S/4HANA Cloud Private Edition (often via RISE with SAP) | Classic ABAP allowed; SAP's clean core expectations and the operations model favour Level A/B; modifications remain possible but are discouraged |
| S/4HANA Cloud Public Edition | Only released extension points (Level A); conversion of ERP custom code is not possible, so requirements are rebuilt |
| Side-by-side on SAP BTP | Extensions that do not need to run in the core, with released APIs |

See [Deployment models](../01-SAP-Architecture/01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001) and [From classic ABAP to ABAP Cloud over time](04-classic-to-abap-cloud-over-time.md) (SAP-MIG-ABAP-CLOUD-PATH-001).

### 4.9 Upgrade impact analysis (S/4HANA to S/4HANA)

After the first conversion, every upgrade repeats a smaller version of the same work:

- run the readiness variant for the target release (simplifications between S/4HANA releases are in the same list, SRC-MIG-003);
- check Level C code against the **changelog for SAP objects**, which lists incompatible changes of internal SAP objects between releases (SRC-CC-006);
- plan `SPDD`, `SPAU` and `SPAU_ENH` for modifications and enhancements;
- re-test extensions on non-released hooks first.

## 5. Internal working: how a conversion treats custom code

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    P["Prepare (ECC)<br/>usage, readiness checks,<br/>CVI, prerequisites"] --> R["Realize: SUM (+DMO)<br/>conversion of a copy"]
    R --> S1["SPDD during<br/>Dictionary phase"]
    S1 --> S2["SPAU / SPAU_ENH<br/>after conversion"]
    S2 --> A["Adapt custom code<br/>(ATC findings)"]
    A --> T["Test and rehearse"]
    T --> G["Production conversion<br/>(transports replay adjustments)"]
    G --> PT["Performance tuning<br/>(SQLM, SWLT)"]
```

Custom code is converted as it is: the repository objects are kept, Dictionary objects are adjusted, and anything that refers to removed objects becomes a syntax error or runtime problem until adapted. This is why the analysis must happen before the conversion.

## 6. Business and technical use cases

- Business case preparation: Readiness Check plus a scoped custom code analysis.
- A retail company converting ECC with SAP Retail to S/4HANA must read the retail chapter of the Simplification List (SAP-MIG-REMEDIATION-001 section 4.12).
- A group consolidating three ERP systems into one S/4HANA system via SDT keeps only the custom code of the template system.
- A new implementation on Public Edition rebuilds a purchase requisition check on a released BAdI (see [Enhancement techniques catalogue](../13-Enhancements-Debugging/01-enhancement-techniques-catalogue.md), SAP-ENH-CATALOGUE-001).

## 7. Step-by-step: the developer's contribution to the path decision

1. Start usage collection (`SCMON`/`SUSG`) as early as possible.
2. Run SAP Readiness Check and a custom code analysis for the intended target release.
3. Produce a fact sheet: number of custom objects, share used, findings by simplification family, clean core level distribution, modifications and enhancements count.
4. Identify custom code depending on compatibility scope or removed functions.
5. Estimate adaptation effort for conversion and rebuild effort for new implementation (SAP-MIG-PLAN-001).
6. Present the facts; let the programme decide the path.

## 8. Code example: inventory query for the fact sheet

| Attribute | Value |
| --- | --- |
| SAP product | SAP ERP 6.0 |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | ECC |
| Required objects | Repository directory table `TADIR` (SAP internal) |
| Required released APIs | None |
| Clean Core | Analysis tool only; not for production use |
| Known limitations | Counts objects in customer namespaces `Z*`/`Y*` only; registered namespaces, enhancements and modifications need separate counts; prefer the tool reports where available |
| Verification | Illustrative or pseudocode |

```abap
" Rough count of custom repository objects by type for a fact sheet
SELECT object, COUNT(*) AS cnt
  FROM tadir
  WHERE pgmid = 'R3TR'
    AND ( obj_name LIKE 'Z%' OR obj_name LIKE 'Y%' )
    AND delflag = @abap_false
  GROUP BY object
  ORDER BY cnt DESCENDING
  INTO TABLE @DATA(lt_counts).

cl_demo_output=>display( lt_counts ).
```

The tool-based numbers from the Custom Code Migration app are preferable because they include usage and findings; this query only gives an order of magnitude early on.

## 9. Best practices

- Base the path decision on tool results, not on custom object counts alone.
- Whatever the path, keep one source of truth for custom code facts (the app or a central ATC).
- In a conversion, run at least one full rehearsal with production-like data.
- In a new implementation, document which old developments are intentionally not rebuilt.

## 10. Common mistakes

| Mistake | Better |
| --- | --- |
| Assuming a new implementation means "no custom code work" | Requirements analysis of old code and data migration objects are substantial |
| Choosing conversion and planning no decommissioning | Usage-based deletion first |
| Starting CVI late | Business Partner conversion is a prerequisite; start early |
| Ignoring compatibility scope dates | Plan replacements in the transition project |
| Planning Public Edition while relying on modifications | Public Edition only allows released extension points |

## 11. Exercises with reference solutions

**Exercise 1.** A company wants to keep ten years of history and has heavily used custom pricing logic. Which paths are realistic?

*Solution:* System conversion or SDT keep history in the system; both require adapting the pricing code to `PRCD_ELEMENTS` (SAP-MIG-REMEDIATION-001). A new implementation would need history in an archive or separate system.

**Exercise 2.** What changes for developers between the first conversion and later S/4HANA upgrades?

*Solution:* Same tools on a smaller scale: readiness variant for the new release, changelog for SAP objects for Level C code (SRC-CC-006), `SPAU`/`SPAU_ENH`, and regression tests focused on non-released hooks.

## 12. Interview questions and answers

1. **Name the three transition paths.** New implementation, system conversion, selective data transition (SRC-MIG-013).
2. **What is DMO?** The Database Migration Option of SUM, combining migration to SAP HANA with the conversion.
3. **Which tool migrates data in a new implementation?** SAP S/4HANA Migration Cockpit (*Migrate Your Data*), via staging tables or direct transfer (SRC-MIG-014).
4. **What is a shell conversion?** Converting a copy of the system without application data, then migrating selected data.
5. **Why is Business Partner conversion a prerequisite?** S/4HANA maintains customers and suppliers as Business Partners; all must exist before conversion.
6. **Can ECC custom code move to Public Edition?** No; Public Edition allows only released extension points, so requirements are rebuilt.
7. **What does `/SDF/RC_START_CHECK` do?** Runs the simplification item checks in the source system.
8. **How do you assess upgrade impact on Level C code?** Changelog for SAP objects and ATC (SRC-CC-006).

## 13. Mastery checklist

- [ ] I can explain the three paths and their developer workload.
- [ ] I can name the tools of each path.
- [ ] I can prepare a custom code fact sheet for a path decision.
- [ ] I can explain the deployment model constraints on custom code.

## 14. Related topics

- [Custom code migration process](02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001)
- [Simplification remediation patterns](03-simplification-remediation-patterns.md) (SAP-MIG-REMEDIATION-001)
- [From classic ABAP to ABAP Cloud over time](04-classic-to-abap-cloud-over-time.md) (SAP-MIG-ABAP-CLOUD-PATH-001)
- [Migration project plan and estimation](05-migration-project-plan-and-estimation.md) (SAP-MIG-PLAN-001)
- [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)

## 15. Official documentation and references

- SRC-MIG-013: SAP Learning on transition paths (new implementation, system conversion, SDT, SUM, DMO).
- SRC-MIG-014: SAP Learning on the Migration Cockpit.
- SRC-MIG-015: SAP Readiness Check custom code analysis.
- SRC-MIG-003, SRC-MIG-004: Simplification List and catalog. SRC-MIG-010: compatibility scope.
- SRC-CC-006: changelog for SAP objects.

## 16. Verification

- Last verification date: 2026-12-15
- Confidence: High for path definitions and Migration Cockpit approaches; Medium for deployment model constraints and prerequisite lists (partly general knowledge).
- Verified against: SRC-MIG-003, SRC-MIG-004, SRC-MIG-010, SRC-MIG-013, SRC-MIG-014, SRC-MIG-015.
- Not verified: full list of conversion prerequisites; Maintenance Planner role; SDT tool landscape; `TADIR` field names in the example (general knowledge). No code was executed.
