# Glossary

Start with the term you met in a guide or incident. The linked module explains
the concept and its limits. A definition here is not a release, entitlement,
or authorization guarantee; check the [release matrix](36-Release-Compatibility/01-release-compatibility-matrix.md)
and the actual target.

## ABAP, CDS and RAP

| Term | Meaning |
| --- | --- |
| ABAP Cloud | SAP's development model for upgrade-stable ABAP. Uses the restricted language version, released APIs and supported extension techniques. [Development model](04-ABAP-Cloud/01-abap-cloud-development-model.md) |
| ABAP SQL | ABAP's SQL language for accessing data sources. It is not ABAP CDS DDL or HANA SQLScript. [ABAP SQL](02-Modern-ABAP/02-abap-sql.md) |
| ABAP Unit | In-system ABAP testing framework for automated test methods and assertions. A mock test does not prove live integration. [Tests and doubles](02-Modern-ABAP/04-abap-unit-and-test-doubles.md) |
| ADT | ABAP Development Tools. SAP provides tools for Eclipse and for VS Code; available features depend on the client and backend. [Tooling](04-ABAP-Cloud/05-abap-cloud-tooling.md) |
| AMDP | ABAP Managed Database Procedure. ABAP methods manage database procedures or functions implemented in a database language such as SQLScript. [AMDP](07-HANA-Performance/03-amdp.md) |
| ATC | ABAP Test Cockpit. Runs configured static checks; a pass does not attest to functional behavior. [ATC](03-Clean-Core/02-atc-clean-core-governance.md) |
| BAdI | Business Add-In. A defined enhancement interface with implementations. Only a released BAdI in the intended scope is evidence for ABAP Cloud. [Enhancements](13-Enhancements-Debugging/01-enhancement-techniques-catalogue.md) |
| BC object | Business Configuration Maintenance Object. Metadata connecting a configuration maintenance service to the maintenance UI. [Reference check](26-Replacement-Catalogue/01-replacement-catalogue.md) |
| BDEF / BDL | A behavior definition (BDEF) uses the RAP Behavior Definition Language (BDL) to declare operations and behavior. [Behavior cheat sheet](27-Cheat-Sheets/03-rap-behavior-definitions.md) |
| BO | Business object. In RAP, a root and associated structures with defined transaction behavior. [RAP foundations](06-RAP/01-rap-overview-and-architecture.md) |
| CDS | Core Data Services. Here “ABAP CDS” means the ABAP-platform data modeling languages, not CAP CDS. [CDS view entities](05-CDS/01-cds-view-entities.md) |
| CDS association | A modeled relationship with an on-condition and cardinality. It can be followed as a path; it does not itself fix incorrect row grain. [Associations](05-CDS/02-associations-and-path-expressions.md) |
| CDS table function | A CDS data source whose result is implemented by an AMDP database function. Check database, client and release constraints. [Table functions](05-CDS/08-cds-table-functions.md) |
| DCL / DDL | Data Control Language defines CDS access rules; Data Definition Language defines data models. A DCL role is not a general substitute for operation authorization. [Access control](05-CDS/04-access-control.md) |
| Determination | RAP behavior that derives or adjusts data at configured trigger points. Distinguish it from a validation that rejects invalid state. [Behavior implementation](06-RAP/03-behavior-implementation.md) |
| Draft | Persisted working state separate from an active RAP business object instance. Activation applies the draft as part of the business transaction. [Draft](06-RAP/04-draft-handling.md) |
| EML | Entity Manipulation Language. ABAP statements to read or change RAP business objects in a defined transactional context. [EML](06-RAP/05-eml.md) |
| ETag | A representation/version indicator used for conditional requests and optimistic concurrency; stale values indicate conflicts, not permission. [OData and Fiori](06-RAP/08-odata-v4-and-fiori-elements.md) |
| LUW | Logical unit of work. A transaction boundary; ABAP and database LUWs are related but not interchangeable. [Landscapes and runtime](01-SAP-Architecture/04-landscape-overview.md) |
| OData service binding | Exposes a service definition in a particular protocol/binding type. Publishing a service and granting access are separate steps. [RAP OData](06-RAP/08-odata-v4-and-fiori-elements.md) |
| RAP | ABAP RESTful Application Programming Model. Combines CDS data models, business object behavior, services and consumers. [RAP](06-RAP/01-rap-overview-and-architecture.md) |
| SAP GUI transaction | A classic transaction identified by a transaction code. Do not assume access in restricted cloud editions. [Tools and transactions](27-Cheat-Sheets/06-transactions-and-tools.md) |
| SQLScript | SAP HANA's database programming language. Its syntax and execution layer differ from ABAP SQL. [AMDP](07-HANA-Performance/03-amdp.md) |
| VDM | Virtual Data Model. A layered set of CDS views over business data; being in the VDM does not automatically make a view a released API. [VDM and release](05-CDS/05-vdm-and-released-cds-views.md) |
| XCO | Extension Components library. Supplies APIs for selected capabilities; verify the exact class, signature and release on your target. [ABAP Cloud tooling](04-ABAP-Cloud/05-abap-cloud-tooling.md) |

## Landscape, Clean Core and release evidence

| Term | Meaning |
| --- | --- |
| ADR | Architecture Decision Record. Captures options, decision, consequences, and what would trigger review. [Architecture](19-Enterprise-Architecture/README.md) |
| Clean Core levels A–D | SAP guidance for classifying extension dependencies and techniques by upgrade stability; not a release entitlement. [Levels](03-Clean-Core/01-clean-core-levels.md) |
| Cloudification Repository | SAP-published object release state, successor and classification data used by ATC. Pick the right edition/snapshot. Not a live tenant inventory. [Successors](26-Replacement-Catalogue/02-how-to-find-successors.md) |
| ECC / R/3 | ERP Central Component is not the same release family as the earlier R/3 product. Check installed release and transition eligibility instead of treating the names as synonyms. [Legacy transitions](17-Migration/06-sap-r-3-and-ecc-maintenance-and-transition.md) |
| EhP / FPS / SPS | Enhancement package, feature package stack, and support package stack. State the exact product designation and level instead of assuming these layers are interchangeable. [Release strategy](01-SAP-Architecture/02-release-strategy.md) |
| gCTS | Git-enabled Change and Transport System. A transport approach that uses Git; not the same as a generic Git commit or every cloud transport mechanism. [Git and SAP transports](15-DevOps/02-git-abapgit-and-gcts.md) |
| On-stack / side-by-side | Extension in the same SAP system versus a separate runtime connected through explicit interfaces. [Decision matrix](25-Decision-Matrices/10-on-stack-vs-side-by-side.md) |
| Public Edition / Private Edition / on-premise | Different SAP S/4HANA deployment models. Feature reach, operations and extension rules vary; the product name alone is not enough. [Deployment models](01-SAP-Architecture/01-deployment-models.md) |
| Released API | An API with release state, a contract and intended scope that govern how it may be consumed or extended. A remote listing or documentation mention is not permission to use it locally. [Contracts](04-ABAP-Cloud/02-released-apis-and-release-contracts.md) |
| Release contracts C0–C4 | C0 extend; C1 system-internal use; C2 remote API; C3 configuration content; C4 AMDP reuse. C1 visibility differentiates developer and key-user scenarios. [Released API lookup](27-Cheat-Sheets/05-released-api-lookup.md) |
| Simplification item | A documented SAP change relevant to readiness/conversion. It needs a scoped impact assessment; it does not automatically apply to every system. [Migration patterns](17-Migration/03-simplification-remediation-patterns.md) |
| Transport | An SAP delivery unit and process for moving changes between systems. Source changes, dependencies, customizing and data recovery are distinct concerns. [Transport management](15-DevOps/01-transport-management.md) |
| Wrapper | A boundary that exposes a constrained interface around a dependency; it does not make the wrapped dependency released. [Clean Core wrapper pattern](03-Clean-Core/04-wrapper-pattern.md) |

## Platform, security and operations

| Term | Meaning |
| --- | --- |
| BTP | SAP Business Technology Platform. Platform of services and runtimes, not a synonym for SAP's ABAP environment. [Account model](08-BTP/01-btp-account-model.md) |
| CAP | SAP Cloud Application Programming Model. A Node.js/Java development model; its CDS dialect is not ABAP CDS. [CAP](09-CAP-Fullstack/01-cap-overview.md) |
| CDC | Change data capture. A method to identify data changes for extraction; a full load or timestamp filter alone isn't proof that updates and deletes arrive. [CDS extraction](05-CDS/06-cds-extraction-and-cdc.md) |
| Cloud Foundry / Kyma | Different BTP runtime environments. Cloud Foundry is app-platform based; Kyma is Kubernetes based. [BTP runtimes](08-BTP/02-btp-runtimes-compared.md) |
| Cloud Connector | Controlled connectivity from supported BTP scenarios to selected private resources. It does not by itself grant business permissions. [Connectivity](08-BTP/03-btp-connectivity-destinations-cloud-connector.md) |
| Destination | Named outbound connection configuration that decouples endpoint/authentication from caller code. A successful connection check alone does not prove operation authorization. [Connectivity](08-BTP/03-btp-connectivity-destinations-cloud-connector.md) |
| Event Mesh | Event/message broker capabilities on BTP; producer, broker and receiver have distinct delivery guarantees and recovery tasks. [Events](10-Integration/04-event-driven-architecture.md) |
| Fiori elements | Metadata-driven UI framework using layouts and application patterns; behavior depends on the service and annotations. [RAP and Fiori](06-RAP/08-odata-v4-and-fiori-elements.md) |
| iFlow / MPL | Integration flow and Message Processing Log in SAP Cloud Integration. MPL is diagnostic evidence, not proof that a downstream business transaction completed. [Integration Suite](10-Integration/02-sap-integration-suite.md) |
| Idempotency | Repeating the logical operation has no additional business effect. Usually requires a stable business key, receiver-side design and recovery logic. [Integration recovery](10-Integration/07-integration-patterns-error-handling-monitoring.md) |
| IDoc / RFC | Intermediate Document for structured exchange; Remote Function Call for invoking server-side functions. They are different integration mechanisms, not interchangeable transports. [Classic integration](10-Integration/05-idoc-rfc-in-a-clean-core-world.md) |
| Joule for Developers | SAP developer assistance with product-, entitlement- and client-specific capabilities. [Joule in ABAP](18-AI-Engineering/01-joule-for-developers-and-abap-ai.md) |
| MCP | Model Context Protocol, a standard for exposing tools and resources to agents. SAP's public discovery MCP and local ADT MCP have different data and trust boundaries. [Agentic ABAP](18-AI-Engineering/02-abap-mcp-and-agentic-development.md) |
| ODP / ODQ | Operational Data Provisioning and Operational Delta Queue. Provisioning and subscription state matter independently of source extraction syntax. [Extraction](05-CDS/06-cds-extraction-and-cdc.md) |
| PFCG | Classic ABAP role maintenance. Business authorization is not inferred from role presence or successful logon alone. [Authorization](16-Security/01-authorization-concept.md) |
| Principal propagation | Passing a user identity across system boundaries so the target can authorize that user; not the same as using a technical identity for everyone. [Identity and security](10-Integration/06-integration-security-and-identity.md) |
| RTO / RPO | Recovery time objective and recovery point objective: tolerable recovery time and data loss. A successful redeploy does not prove either. [Architecture patterns](31-Architecture-Patterns/README.md) |
| SLI / SLO | Service-level indicator is a measurement; service-level objective is the target for that measurement over a defined period. [Architecture](19-Enterprise-Architecture/README.md) |
| Subaccount / entitlement | A BTP subaccount is a scope for services, regions and access; an entitlement allocates the right to use a plan. Neither is proof of successful configuration. [BTP account model](08-BTP/01-btp-account-model.md) |
