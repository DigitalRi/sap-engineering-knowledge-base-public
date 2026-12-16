---
id: SAP-REL-RELEASE-API-EVIDENCE-001
title: Phase 4 review of release compatibility and open API claims
domain: REL
type: report
difficulty: advanced
priority: P0
prerequisites:
- SAP-REL-MATRIX-001
- SAP-CLOUD-RELEASED-APIS-001
deployment_models:
- ECC
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
- BTP_ABAP_ENVIRONMENT
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: volatile
tags:
- evidence
- releases
- api
- release-matrix
sources:
- SRC-REL-P4-007
- SRC-REL-P4-008
- SRC-REL-P4-009
- SRC-CC-006
- SRC-CC-021
- SRC-REL-006
- SRC-REL-P4-003
- SRC-REL-009
- SRC-REL-P4-001
- SRC-REL-P4-010
- SRC-RAP-005
- SRC-REL-P4-002
- SRC-REL-001
- SRC-REL-002
- SRC-REL-P4-005
- SRC-REL-P4-006
- SRC-REL-P4-004
- SRC-REL-005
- SRC-REL-008
- SRC-REL-P4-011
- SRC-REL-P4-012
- SRC-REL-P4-013
- SRC-REL-P4-014
- SRC-REL-P4-015
- SRC-REL-P4-016
- SRC-REL-P4-017
- SRC-REL-007
- SRC-REL-P4-018
- SRC-REL-P4-019
- SRC-AI-001
- SRC-REL-P4-020
- SRC-REL-P4-021
- SRC-REL-003
- SRC-REL-P4-022
- SRC-REL-P4-023
- SRC-REL-P4-024
- SRC-REL-P4-025
- SRC-REL-P4-026
- SRC-REL-P4-027
- SRC-REL-P4-028
- SRC-API-P4-001
- SRC-API-P4-002
- SRC-API-P4-003
- SRC-API-P4-004
- SRC-API-P4-005
- SRC-API-P4-006
- SRC-API-P4-007
- SRC-API-P4-008
- SRC-API-P4-009
- SRC-API-P4-010
- SRC-API-P4-011
- SRC-API-P4-012
- SRC-API-P4-013
- SRC-API-P4-014
- SRC-API-P4-015
- SRC-API-P4-016
- SRC-API-P4-017
- SRC-API-P4-018
- SRC-API-P4-019
- SRC-API-P4-020
- SRC-API-P4-021
- SRC-API-P4-022
- SRC-API-P4-023
---

# Release compatibility and open API evidence

**2026-12-16.** Review of the [release matrix](01-release-compatibility-matrix.md)
and open entries in the [replacement catalogue](../26-Replacement-Catalogue/01-replacement-catalogue.md).
The checked cells did not stand for all 270 cells. The platform release charts
and the cited source entries distinguish indexed excerpts from readable pages.
Neither class of documentary evidence is execution. This review did not
activate objects or exercise a tenant, permissions, a binding, or a contract.

## Release compatibility: all 38 original open cells

Documentary outcomes: 22 available, 7 partial, 7 not available in the compared scope, 2 still unverified.

“Not available” on a roadmap-backed row means not documented as shipped for the compared older release, not that the planned future release is guaranteed.
Cells with any target or component limits retain them in the reason. The prior
matrix had broader shorthand for some features; the notes are now scoped to
this evidence. Existing cells outside this list were not comprehensively re-audited.

| Matrix ID | Edition | Result | Evidence and boundaries | SAP sources |
| --- | --- | --- | --- | --- |
| REL-KEY-USER-BEHAVIOR-EXT | Public Edition | Yes | Both parts are documented for Public Edition 2602: Custom Logic implements behavior extensions for eligible SAP-released BOs, and new RAP-based Custom Business Objects app generates a Fiori elements UI. Rename 'one-click' to 'generated'; authorization and BO scope still apply. | [SRC-REL-P4-007](https://help.sap.com/docs/SAP_S4HANA_CLOUD/0f69f8fb28ac4bf48d2b57b9637e81fa/3aa57e5b9a9f46218ef8cc38d703c8f4.html?q=Maintain+Communication+Systems&version=2602.500), [SRC-REL-P4-008](https://help.sap.com/doc/ce01d82756b947a1a043a5d5a3204226/2602.00/en-US/WN_CE2602_EN.pdf#page=74), [SRC-REL-P4-009](https://help.sap.com/docs/PRODUCT_ID/0f69f8fb28ac4bf48d2b57b9637e81fa/96a293310bbe4472b3cfccff2c7ad644.html?locale=en-US&state=PRODUCTION&version=2602.500) |
| REL-CHANGELOG-SAP-OBJECTS | 2023 OP/Private | Partial | SAP documents local 2023 OP/Private setup for the 2023 to 2025 upgrade path after applying the relevant SAP Note and loading the Simplification Database changelog. Only covered object/deletion scopes, not general incompatibility or a base install guarantee. | [SRC-CC-006](https://community.sap.com/t5/technology-blog-posts-by-sap/changelog-for-sap-objects-verify-clean-core-level-c-compliance-of-your/ba-p/14509473), [SRC-CC-021](https://me.sap.com/notes/3758771) |
| REL-CHANGELOG-SAP-OBJECTS | 2025 OP/Private | Unverified | SAP 2025 is a documented target when checking 2023 to 2025, not evidence of a validated outgoing upgrade or FPS-to-FPS path from 2025. SAP-authored setup announcement says 2025 FPS/future scope will follow. Look for a versioned changelog for the originating and target release before upgrading status. | [SRC-CC-006](https://community.sap.com/t5/technology-blog-posts-by-sap/changelog-for-sap-objects-verify-clean-core-level-c-compliance-of-your/ba-p/14509473) |
| REL-CHANGELOG-SAP-OBJECTS | ABAP environment | No | SAP Central ATC on BTP lacks this changelog capability in the setup announcement; SAP roadmap currently plans comparable Level C impact analysis for BTP 2702. Generic central Usage of APIs is not changelog support. | [SRC-CC-006](https://community.sap.com/t5/technology-blog-posts-by-sap/changelog-for-sap-objects-verify-clean-core-level-c-compliance-of-your/ba-p/14509473), [SRC-REL-006](https://community.sap.com/t5/technology-blog-posts-by-sap/sap-business-ai-platform-abap-environment-release-2611/ba-p/14523181), [SRC-REL-P4-003](https://help.sap.com/docs/abap-cross-product/roadmap-info/sap-btp-abap-environment-roadmap-information?locale=en-US&source=redirect) |
| REL-CDS-SIMPLE-ENUM-TYPES | Public Edition | Yes | SAP release table lists Public Edition 2302 for CDS DEFINE TYPE and 2308 for DEFINE TYPE ... ENUM. Both supported from 2308 for this combined row. | [SRC-REL-009](https://help.sap.com/doc/abapdocu_816_index_htm/8.16/en-US/ABENCDS_LANGUAGE_ELEMENTS.html), [SRC-REL-P4-001](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/abencds_language_elements.html) |
| REL-CDS-SIMPLE-ENUM-TYPES | ABAP environment | Yes | SAP release table lists BTP ABAP environment 2302 for CDS DEFINE TYPE and 2308 for DEFINE TYPE ... ENUM. Both supported from 2308 for this combined row. | [SRC-REL-009](https://help.sap.com/doc/abapdocu_816_index_htm/8.16/en-US/ABENCDS_LANGUAGE_ELEMENTS.html), [SRC-REL-P4-001](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/abencds_language_elements.html) |
| REL-CDS-SCALAR-FUNCTIONS | Public Edition | Yes | SAP release table lists Public Edition 2308 for DEFINE SCALAR FUNCTION with parameters and returns. This identifies the language feature, not all engines or function implementation privileges. | [SRC-REL-009](https://help.sap.com/doc/abapdocu_816_index_htm/8.16/en-US/ABENCDS_LANGUAGE_ELEMENTS.html), [SRC-REL-P4-001](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/abencds_language_elements.html) |
| REL-CDS-SCALAR-FUNCTIONS | ABAP environment | Yes | SAP release table lists BTP ABAP environment 2308 for DEFINE SCALAR FUNCTION with parameters and returns. This identifies the language feature, not all engines or function implementation privileges. | [SRC-REL-009](https://help.sap.com/doc/abapdocu_816_index_htm/8.16/en-US/ABENCDS_LANGUAGE_ELEMENTS.html), [SRC-REL-P4-001](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/abencds_language_elements.html) |
| REL-CDS-UPDATABLE-VIEW-ENTITIES | 2023 OP/Private | No | SAP feature table first lists WRITABLE on ABAP platform 8.16; SAP identifies that platform with both S/4HANA 2025 and Private Edition 2025. 2023's 7.58 support for regular view entities is not evidence for writable ones. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-002](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-for-sap-s-4hana-2023/ba-p/13573791), [SRC-REL-P4-001](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/abencds_language_elements.html) |
| REL-CDS-UPDATABLE-VIEW-ENTITIES | Public Edition | Yes | SAP release table lists Public Edition 2502 for the WRITABLE addition on CDS view entities; not a way to bypass RAP-owned write semantics. | [SRC-REL-P4-001](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/abencds_language_elements.html), [SRC-REL-P4-010](https://help.sap.com/docs/abap-cloud/abap-rap/what-s-new) |
| REL-CDS-UPDATABLE-VIEW-ENTITIES | ABAP environment | Yes | SAP release table lists BTP ABAP environment 2502 for the WRITABLE addition on CDS view entities; not a way to bypass RAP-owned write semantics. | [SRC-REL-P4-001](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/abencds_language_elements.html), [SRC-REL-P4-010](https://help.sap.com/docs/abap-cloud/abap-rap/what-s-new) |
| REL-CDS-STATIC-EXTERNAL-ENTITIES | 2023 OP/Private | No | Static form PROVIDED BY first listed on ABAP Platform 8.16, corroborated for S/4HANA 2025 and Private Edition 2025. S/4HANA 2023 is ABAP Platform 7.58. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-002](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-for-sap-s-4hana-2023/ba-p/13573791), [SRC-REL-P4-001](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/abencds_language_elements.html) |
| REL-CDS-STATIC-EXTERNAL-ENTITIES | Public Edition | Yes | Static PROVIDED BY is listed from Public Edition 2508. Base external-entity syntax and dynamic PROVIDED AT RUNTIME have earlier 2408 support; federation and remote communication still depend on the target. | [SRC-REL-P4-001](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/abencds_language_elements.html) |
| REL-RAP-COLLABORATIVE-DRAFT | Public Edition | Yes | SAP RAP BDL feature table lists Public Edition 2508 for with collaborative draft; this is the base feature, not all cross-BO refinements or catalog assignments. | [SRC-RAP-005](https://help.sap.com/docs/abap-cloud/abap-rap/collaborative-draft), [SRC-REL-P4-002](https://help.sap.com/docs/abap-cloud/abap-keyword/abenrap_feature_table.html) |
| REL-RAP-COLLABORATIVE-DRAFT | ABAP environment | Yes | SAP RAP BDL feature table lists BTP ABAP environment 2508 for with collaborative draft; this is the base feature, not all cross-BO refinements or catalog assignments. | [SRC-RAP-005](https://help.sap.com/docs/abap-cloud/abap-rap/collaborative-draft), [SRC-REL-P4-002](https://help.sap.com/docs/abap-cloud/abap-keyword/abenrap_feature_table.html) |
| REL-RAP-BUSINESS-EVENTS | Public Edition | Yes | SAP Public Edition 2608.3 release notes explicitly identify SAP RAP BO events enabled for local consumption. Evidence is release-specific for selected events; does not imply all BO events or arbitrary remote publishing. | [SRC-REL-P4-005](https://help.sap.com/doc/ce01d82756b947a1a043a5d5a3204226/2608.06/en-US/WN_CE2608.3_EN.pdf#page=14) |
| REL-RAP-BUSINESS-EVENTS | ABAP environment | Yes | SAP Developers tutorial explicitly uses a local handler for a RAP event in a BTP ABAP environment; source does not assert a minimum release and is not independently executed. | [SRC-REL-P4-006](https://developers.sap.com/tutorials/abap-environment-create-rap-business-events) |
| REL-RAP-EVENT-DRIVEN-SIDE-EFFECTS | Public Edition | Yes | SAP RAP BDL feature table lists Public Edition 2502 for the event for side effects syntax. Compatible UI, binding and notification setup still need checking. | [SRC-REL-P4-002](https://help.sap.com/docs/abap-cloud/abap-keyword/abenrap_feature_table.html) |
| REL-RAP-EVENT-DRIVEN-SIDE-EFFECTS | ABAP environment | Yes | SAP RAP BDL feature table lists BTP ABAP environment 2502 for the event for side effects syntax. Compatible UI, binding and notification setup still need checking. | [SRC-REL-P4-002](https://help.sap.com/docs/abap-cloud/abap-keyword/abenrap_feature_table.html) |
| REL-RAP-GLOBAL-SIDE-EFFECTS | 2023 OP/Private | No | Exact global refresh syntax is listed at on-premise ABAP 8.24, and SAP roadmap explicitly places the same capability in S/4HANA and Private Edition 2027. Earlier regular and event-driven side effects do not establish global refresh availability. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-002](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-for-sap-s-4hana-2023/ba-p/13573791), [SRC-REL-P4-002](https://help.sap.com/docs/abap-cloud/abap-keyword/abenrap_feature_table.html), [SRC-REL-P4-004](https://help.sap.com/docs/abap-cross-product/roadmap-info/ui-services) |
| REL-RAP-GLOBAL-SIDE-EFFECTS | 2025 OP/Private | No | Exact global refresh syntax is listed at on-premise ABAP 8.24, and SAP roadmap explicitly places the same capability in S/4HANA and Private Edition 2027. Earlier regular and event-driven side effects do not establish global refresh availability. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-002](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-for-sap-s-4hana-2023/ba-p/13573791), [SRC-REL-P4-002](https://help.sap.com/docs/abap-cloud/abap-keyword/abenrap_feature_table.html), [SRC-REL-P4-004](https://help.sap.com/docs/abap-cross-product/roadmap-info/ui-services) |
| REL-RAP-GLOBAL-SIDE-EFFECTS | Public Edition | Yes | SAP RAP BDL exact product row lists Public Edition 2602 for executed on global, corroborated by RAP What's New. Distinguish from event-driven refresh and verify supported UI/binding. | [SRC-REL-P4-002](https://help.sap.com/docs/abap-cloud/abap-keyword/abenrap_feature_table.html), [SRC-REL-P4-010](https://help.sap.com/docs/abap-cloud/abap-rap/what-s-new) |
| REL-RAP-CROSS-BO-TREE | Public Edition | Yes | SAP's RAP What's New identifies cross-BO transactional enablement in Public Edition 2508; the RAP BDL table documents editable treeview instance hierarchy as of Public 2502. These are modeled RAP capabilities, not automatic support for each delivered BO. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-P4-010](https://help.sap.com/docs/abap-cloud/abap-rap/what-s-new), [SRC-REL-P4-002](https://help.sap.com/docs/abap-cloud/abap-keyword/abenrap_feature_table.html) |
| REL-RAP-CROSS-BO-TREE | ABAP environment | Yes | SAP's RAP What's New identifies transactional cross-BO enablement in ABAP environment 2508; the RAP BDL feature table gives editable treeview instance hierarchy as of ABAP environment 2502. The two capabilities have different baselines. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-P4-010](https://help.sap.com/docs/abap-cloud/abap-rap/what-s-new), [SRC-REL-P4-002](https://help.sap.com/docs/abap-cloud/abap-keyword/abenrap_feature_table.html) |
| REL-RAP-CHANGE-OPERATIONS | Public Edition | Yes | Public Edition release note APPL-RAP-0009 marks READ ENTITY ... WITH CHANGES GA in 2602. It returns change operations inside the current RAP transaction; this is not CDC or an audit history. | [SRC-REL-005](https://community.sap.com/t5/technology-blog-posts-by-sap/sap-btp-abap-environment-release-2511/ba-p/14257787), [SRC-REL-008](https://help.sap.com/docs/SAP_S4HANA_CLOUD/a098626518824cfe80907fd6f51b069b/ddbdbaafcbc54e26b23ca566698240ab.html), [SRC-REL-P4-011](https://help.sap.com/docs/SAP_S4HANA_CLOUD/a098626518824cfe80907fd6f51b069b/ddbdbaafcbc54e26b23ca566698240ab.html?locale=ja-JP) |
| REL-BGPF | Public Edition | Yes | The 2608 Public Edition developer-extensibility guide explicitly documents bgPF under RAP transactional control. Exact first Public Edition release and any AIF/monitoring entitlement are not established. | [SRC-REL-002](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-for-sap-s-4hana-2023/ba-p/13573791), [SRC-REL-P4-012](https://help.sap.com/docs/SAP_S4HANA_CLOUD/6aa39f1ac05441e5a23f484f31e477e7/0ad13bd0fafb46f08d3f5174d5fd01f9.html) |
| REL-BGPF | ABAP environment | Yes | SAP Help dates bgPF to BTP ABAP environment 2308 and documents RAP transactional control; the RAP release history identifies 2308 as initial shipment, not a claim of final-feature parity with later releases. | [SRC-REL-002](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-for-sap-s-4hana-2023/ba-p/13573791), [SRC-REL-P4-013](https://help.sap.com/docs/ABAP_PLATFORM_NEW/8132142fd1a144a59303663a03a7c2d4/e1fbe70d8dd54a2db2df3a208b2cb68e.html), [SRC-REL-P4-010](https://help.sap.com/docs/abap-cloud/abap-rap/what-s-new) |
| REL-BOPF-CDS-BASED | ECC EhP8 | Partial | ECC 6.0 EHP8 is based on NetWeaver 7.50. The NetWeaver guide explicitly documents generation of a CDS-based BOPF object and specifies 7.5 SP01+ for the guide, with Gateway setup if exposing OData. Check the exact support package, installed components, and object; this does not imply RAP or an ECC BOPF-to-RAP migration wizard. | [SRC-REL-002](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-for-sap-s-4hana-2023/ba-p/13573791), [SRC-REL-P4-014](https://learning.sap.com/courses/technical-implementation-and-operation-ii-of-sap-s-4hana-and-sap-business-suite/maintaining-sap-systems-1), [SRC-REL-P4-015](https://help.sap.com/docs/SAP_NETWEAVER_750/cc0c305d2fab47bd808adcad3ca7ee9d/38126a6ef7cc4a02b8ffc812b5c11b38.html), [SRC-REL-P4-016](https://help.sap.com/docs/SAP_NETWEAVER_750/cc0c305d2fab47bd808adcad3ca7ee9d/c2c06a64950844f89024fd16eac6f179.html) |
| REL-FIORI-ANALYTICAL-TABLE | 2023 OP/Private | No | SAP's roadmap lists this specific read-only RAP/OData V4 analytical-table capability for an intended S/4HANA and Private Edition 2027 release, not 2023. This does not rule out generic UI5 tables or separate analytical services. | [SRC-REL-005](https://community.sap.com/t5/technology-blog-posts-by-sap/sap-btp-abap-environment-release-2511/ba-p/14257787), [SRC-REL-P4-004](https://help.sap.com/docs/abap-cross-product/roadmap-info/ui-services), [SRC-REL-P4-017](https://help.sap.com/docs/abap-cloud/abap-rap/using-aggregate-data-in-sap-fiori-apps) |
| REL-FIORI-ANALYTICAL-TABLE | 2025 OP/Private | No | SAP's roadmap lists the RAP/OData V4 read-only analytical table for planned S/4HANA and Private Edition 2027. No earlier 2025 FPS delivery of this specific capability is evidenced in SAP's product RAP release history; the 2027 plan is not a commitment. | [SRC-REL-005](https://community.sap.com/t5/technology-blog-posts-by-sap/sap-btp-abap-environment-release-2511/ba-p/14257787), [SRC-REL-P4-004](https://help.sap.com/docs/abap-cross-product/roadmap-info/ui-services), [SRC-REL-P4-017](https://help.sap.com/docs/abap-cloud/abap-rap/using-aggregate-data-in-sap-fiori-apps), [SRC-REL-P4-010](https://help.sap.com/docs/abap-cloud/abap-rap/what-s-new) |
| REL-FIORI-ANALYTICAL-TABLE | Public Edition | Yes | Public Edition release note APPL-RAP-0008 records the read-only RAP analytical table as GA in 2602; SAP Help describes an OData V4 list-report use case. Do not infer editable support or equivalence to generic analytical tables. | [SRC-REL-005](https://community.sap.com/t5/technology-blog-posts-by-sap/sap-btp-abap-environment-release-2511/ba-p/14257787), [SRC-REL-008](https://help.sap.com/docs/SAP_S4HANA_CLOUD/a098626518824cfe80907fd6f51b069b/ddbdbaafcbc54e26b23ca566698240ab.html), [SRC-REL-P4-011](https://help.sap.com/docs/SAP_S4HANA_CLOUD/a098626518824cfe80907fd6f51b069b/ddbdbaafcbc54e26b23ca566698240ab.html?locale=ja-JP), [SRC-REL-P4-017](https://help.sap.com/docs/abap-cloud/abap-rap/using-aggregate-data-in-sap-fiori-apps) |
| REL-ADT-VSCODE | ECC EhP8 | Partial | SAP's joint ADT backend configuration guide covers NetWeaver 7.5 SP00+, the family underlying ECC EHP8. Basic IDE compatibility is supported; confirm authentication, installed extension, configured services and required object types. Do not infer parity with Eclipse or introduce RAP into ECC. | [SRC-REL-007](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-development-tools-for-visual-studio-code-is-now-available-on-the-vs/ba-p/14402120), [SRC-REL-P4-018](https://help.sap.com/doc/2e65ad9a26c84878b1413009f8ac07c3/202510.002/en-US/config_guide_system_backend_abap_development_tools.pdf#page=3), [SRC-REL-P4-014](https://learning.sap.com/courses/technical-implementation-and-operation-ii-of-sap-s-4hana-and-sap-business-suite/maintaining-sap-systems-1), [SRC-REL-P4-019](https://help.sap.com/docs/abap-cloud/abap-development-tools-for-visual-studio-code/supported-object-types) |
| REL-ADT-MCP-SERVER | ECC EhP8 | Partial | The SAP-authored MCP update documents an ADT server compatibility floor of NetWeaver 7.31 SP04, covering the NetWeaver 7.50 family used by ECC EHP8. This is compatibility of the client-bundled MCP path only, not a promise of individual tool/backend endpoints, role access, supported agent setup or SAP Joule entitlement. | [SRC-REL-006](https://community.sap.com/t5/technology-blog-posts-by-sap/sap-business-ai-platform-abap-environment-release-2611/ba-p/14523181), [SRC-REL-007](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-development-tools-for-visual-studio-code-is-now-available-on-the-vs/ba-p/14402120), [SRC-AI-001](https://community.sap.com/t5/technology-blog-posts-by-sap/sapphire-2026-recap-joule-for-developers-agentic-abap-ai-is-generally/ba-p/14405739), [SRC-REL-P4-014](https://learning.sap.com/courses/technical-implementation-and-operation-ii-of-sap-s-4hana-and-sap-business-suite/maintaining-sap-systems-1), [SRC-REL-P4-020](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-development-tools-mcp-server-major-update-available/bc-p/14510165), [SRC-REL-P4-021](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/model-context-protocol-tools?locale=en-US) |
| REL-TYPED-LITERALS | ABAP environment | Unverified | The implementation roadmap names ABAP environment 2611 as planned for typed literals in general ABAP. The 2611 release announcement did not corroborate shipment and the current glossary still distinguishes general ABAP from SQL/CDS literals. Seek a versioned shipped keyword change note or syntax-test the exact tenant; never substitute existing SQL/CDS typed literals for this row. | [SRC-REL-003](https://help.sap.com/docs/abap-cross-product/roadmap-info/implementation), [SRC-REL-006](https://community.sap.com/t5/technology-blog-posts-by-sap/sap-business-ai-platform-abap-environment-release-2611/ba-p/14523181), [SRC-REL-P4-022](https://help.sap.com/docs/abap-cloud/abap-keywords/character-literal?locale=en-US&state=PRODUCTION&version=latest) |
| REL-EVENT-MESH-INTEGRATION | ECC EhP8 | Partial | SAP documents separately installed Event Add-On for ERP publishing ECC events to SAP Integration Suite, advanced event mesh. Confirm compatible installed add-on/support package, broker plan and supported triggers. This is not native S/4HANA Enterprise Event Enablement or proof that all Event Mesh variants are interchangeable. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-002](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-for-sap-s-4hana-2023/ba-p/13573791), [SRC-REL-P4-023](https://community.sap.com/t5/technology-blog-posts-by-sap/the-e-in-event-driven-architecture-introducing-sap-s-new-event-add-on-for/bc-p/14161018) |
| REL-OAUTH-PKCE-TLS13 | 2023 OP/Private | Partial | SAP documents PKCE in 2023 FPS02 HTTP-client SSO and 2023 outbound type-G SM59 HTTP TLS 1.3 activation. These narrower use cases do not establish every PKCE role or TLS transport, kernel level or patch. The 2025 broader outbound protocol release is separate. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-P4-024](https://help.sap.com/docs/ABAP_PLATFORM_2020/e815bb97839a4d83be6c4fca48ee5777/f77b5ae9483c40a6ab439d15e0c2eabe.html?locale=en-US&state=PRODUCTION&version=202310.002), [SRC-REL-P4-025](https://help.sap.com/docs/ABAP_PLATFORM/738e09d24ccb4fc59a4243a83572426c/7ed63c23567143bfbd65d5c26d398270.html), [SRC-REL-P4-010](https://help.sap.com/docs/abap-cloud/abap-rap/what-s-new) |
| REL-OAUTH-PKCE-TLS13 | Public Edition | Yes | Public Edition 2602 documentation explicitly shows public OAuth-client PKCE for supported inbound communication scenarios; 2502 What's New records TLS 1.3 for outbound HTTP, WebSocket RFC and SMTP. These are separately scoped capabilities, not a universal end-to-end configuration or earliest PKCE baseline. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-008](https://help.sap.com/docs/SAP_S4HANA_CLOUD/a098626518824cfe80907fd6f51b069b/ddbdbaafcbc54e26b23ca566698240ab.html), [SRC-REL-P4-011](https://help.sap.com/docs/SAP_S4HANA_CLOUD/a098626518824cfe80907fd6f51b069b/ddbdbaafcbc54e26b23ca566698240ab.html?locale=ja-JP), [SRC-REL-P4-026](https://help.sap.com/docs/SAP_S4HANA_CLOUD/0f69f8fb28ac4bf48d2b57b9637e81fa/d62e16c461de4e09aaa5f50147a7eabb.html?locale=nl-NL&version=2602.500) |
| REL-OAUTH-PKCE-TLS13 | ABAP environment | Partial | SAP's ABAP environment 2411 announcement confirms TLS 1.3 for outbound HTTP, WebSocket RFC and SMTP. BTP ABAP's inbound guide confirms OAuth by communication scenario, but not the grant-specific PKCE scope and delivery boundary; do not substitute generic BTP Destination or Cloud Foundry documentation. | [SRC-REL-001](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/abap-platform-in-sap-s-4hana-cloud-private-edition-and-sap-s-4hana-2025/ba-p/14289979), [SRC-REL-P4-027](https://community.sap.com/t5/technology-blog-posts-by-sap/sap-btp-abap-environment-release-2411/ba-p/13940790), [SRC-REL-P4-028](https://help.sap.com/docs/btp/sap-business-technology-platform/secure-communication-for-inbound-integration?version=Cloud) |

## Open API and catalogue claims

This pass records what could be established for all 15 entries explicitly
marked `requires_verification` in the catalogue at baseline. It does not
reclassify every field in those entries or re-audit the other 149 entries.
The four release files and separate classic file below were queried at the
same SAP Git revision using exact object keys. Latest files are discovery
snapshots; a missing record is not an availability result. Check ADT API
State, applicable contract, signatures, explicit visibility and installed
API catalogue in the target system.

| Catalogue ID | Documentary finding | What is still unverified | Evidence |
| --- | --- | --- | --- |
| REPL-004 | SAP documents classic macros and favors clearer alternatives. | Exact treatment of DEFINE in the restricted syntax of the selected release. Do not port unchecked. | [SRC-API-P4-006](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/ABENMACROS_GUIDL.html), [SRC-API-P4-007](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-obsolete-language-elements) |
| REPL-028 | SAP lists the ON control structure and ENDON in its ABAP overview. Prefer explicit grouping where it preserves the same order and boundary semantics. | Exact obsolete construct page and a documented minimum for the chosen replacement remain to be confirmed for the target. | [SRC-API-P4-023](https://help.sap.com/docs/SUPPORT_CONTENT/abapfaq/3353526147.html), [SRC-API-P4-007](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-obsolete-language-elements) |
| REPL-031 | SAP documents classic EXPORT data-cluster syntax. | Check the precise FROM/TO medium and language version. A classic data cluster is not evidence for an ABAP Cloud storage pattern. | [SRC-API-P4-008](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/ABAPEXPORT_DATA_CLUSTER.html), [SRC-API-P4-007](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-obsolete-language-elements) |
| REPL-051 | SAP documents classic CDS auto-exposure and SADL/Gateway artifacts. | Do not assume @OData.publish transfers to all view types or ABAP Cloud. Check the target annotation and choose a supported RAP binding where appropriate. | [SRC-API-P4-009](https://help.sap.com/docs/ABAP_PLATFORM_NEW/cc0c305d2fab47bd808adcad3ca7ee9d/30c8170900b6433e9d21a6a94373a148.html) |
| REPL-079 | None of MAKT, T001W, MBEW, MVKE, NAST, STXH, TVARVC or ADRC matched these five downloaded files by exact object key. | Absence is neither proof of nonexistence nor of no supported successor. Check fields, access contract, and installed API catalogue. | [SRC-API-P4-001](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfoLatest.json), [SRC-API-P4-002](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfo_PCE2023_3.json), [SRC-API-P4-003](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfo_PCE2025_2.json), [SRC-API-P4-004](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfo_BTPLatest.json), [SRC-API-P4-005](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectClassifications_SAP.json) |
| REPL-084 | SAP documents a RAP business-configuration generator in Public Edition including transport integration. | Confirm availability of the wizard, transport recording and role at the exact deployment; not a universal SM30 drop-in. | [SRC-API-P4-010](https://help.sap.com/docs/SAP_S4HANA_CLOUD/6aa39f1ac05441e5a23f484f31e477e7/047e01c3bcdd4303a60b61364bd5b31d.html) |
| REPL-108 | Pinned release data lists XCO_CP_TIME and CL_EXCHANGE_RATES as released in the four product snapshots; the three legacy function names were not found. | The candidates are not proven named successors. CL_EXCHANGE_RATES is documented for exchange-rate data; conversion semantics, rate type and rounding must be verified separately. | [SRC-API-P4-011](https://help.sap.com/docs/btp/sap-business-technology-platform/currency-conversion?locale=en-US), [SRC-API-P4-012](https://help.sap.com/docs/sap-btp-abap-environment/abap-environment/time-library?locale=en-US), [SRC-API-P4-001](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfoLatest.json), [SRC-API-P4-004](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfo_BTPLatest.json) |
| REPL-113 | SAP documents output control for applications that use it. | Check the actual business document and configured framework. Do not predict removal of NAST or direct table use from an application guide. | [SRC-API-P4-013](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/8308e6d301d54584a33cd04a9861bc52/05e1f995c35e4716b99ce6d8a04d1473.html) |
| REPL-131 | SAP ERP documentation establishes BTE as an event/interface mechanism. | No general released replacement or blanket Clean Core classification was confirmed. Verify the exact event and independent contract. | [SRC-API-P4-014](https://help.sap.com/docs/SAP_ERP/7d1c8b8d3cdb420498de0e83a4d8c0aa/9601c5536a51204be10000000a174cb4.html) |
| REPL-132 | The ADT guide documents append structures as a technique. | It does not make an arbitrary SAP table C0-extensible. Confirm extension scope, released field behavior and consumers. | [SRC-API-P4-015](https://help.sap.com/docs/ABAP_PLATFORM_NEW/c238d694b825421f940829321ffa326a/8a6ce9cf5b6e4c3d94adba3dfa1e298a.html) |
| REPL-133 | SAP names ME_GUI_PO_CUST in classic purchasing. No match in the four release snapshots or current Classic API classification file. | No Level B or ABAP Cloud release evidence found. Check the exact object/classification on the target; no blanket rating. | [SRC-API-P4-016](https://help.sap.com/docs/SUPPORT_CONTENT/spmm/3362167798.html), [SRC-API-P4-005](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectClassifications_SAP.json) |
| REPL-137 | SAP’s 1909 simplification list describes LSMW restrictions in the migration context. | Verify the target simplification item, migration object and support scope; the historic list is not a current blanket removal notice. | [SRC-API-P4-017](https://help.sap.com/doc/ea2ced59a5d24f6989a7c7ee86cddb5b/1909.002/en-US/SIMPL_OP1909_LATEST.pdf#page=83) |
| REPL-146 | SAP defines S_TCODE as a classic transaction-start check. It does not stand in for operation and row authorization. | Do not infer Cloud authorization status from absence in object data or treat a start check as an IAM design. | [SRC-API-P4-018](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/c6c3ffd90792427a9fee1a19df5b0925/d1cf702a575146e6b5eefc44c5962d00.html) |
| REPL-159 | SAP’s current FIND keyword page marks POSIX obsolete and describes PCRE. The four snapshots list CL_ABAP_REGEX as released. | Verify exact method availability and prove semantic parity before changing a production expression. | [SRC-API-P4-019](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/ABAPFIND_PATTERN.html), [SRC-API-P4-001](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfoLatest.json), [SRC-API-P4-004](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfo_BTPLatest.json) |
| REPL-164 | The pinned classic file lists SAP_WAPI_CREATE_EVENT and SAP_WAPI_START_WORKFLOW as classicAPI; SAP documents Flexible Workflow for named procurement scenarios. | Classic classification does not mean C1 release, and one workflow scenario is not proof of an equivalent replacement for a custom workflow. | [SRC-API-P4-020](https://help.sap.com/docs/SAP_S4HANA_CLOUD/0e602d466b99490187fcbb30d1dc897c/10e7e36908184328aab7d5007d9ecb13.html), [SRC-API-P4-005](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectClassifications_SAP.json) |

### Internal and remote purchase-order interfaces

The published purchase-order item CDS view is listed as released in the
Public Edition, 2023 FPS03 and 2025 FPS02 downloads, and is documented in
SAP's S/4HANA 2023 CDS help ([SRC-API-P4-021](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/ee6ff9b281d8448f96b4fe6c89f2bdc8/33192c1211354eed9e40fac66e55fcc1.html?locale=en-US&state=PRODUCTION&version=2023.latest)). The lookup didn't find it in the stand-alone
ABAP environment snapshot; this is not evidence for a C1 contract or the
same business data there. SAP separately documents the `API_PURCHASEORDER_2`
remote OData V4 service, including the 2025 on-premise/Private Edition
changes ([SRC-API-P4-022](https://help.sap.com/docs/PRODUCTS/f5d3e1005efd4e86acf9a65abf428082/909fcc49003842c8bfff73417e00448c.html?locale=en-US&version=2025.000)). Service activation, operation permissions, communication
arrangement, view-field coverage and C1 visibility are separate target checks.
Do not replace a read-only CDS lookup with a remote write or assume field
parity.

**Pinned datasets:** [SRC-API-P4-001](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfoLatest.json), [SRC-API-P4-002](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfo_PCE2023_3.json), [SRC-API-P4-003](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfo_PCE2025_2.json), [SRC-API-P4-004](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectReleaseInfo_BTPLatest.json), [SRC-API-P4-005](https://github.com/SAP/abap-atc-cr-cv-s4hc/blob/b59b7b986098db4d7fb385f90ad4a0fca18dfe7d/src/objectClassifications_SAP.json).
