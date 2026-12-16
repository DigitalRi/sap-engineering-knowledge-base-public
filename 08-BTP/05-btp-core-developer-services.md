---
id: SAP-BTP-SERVICES-001
title: "BTP core developer services: what an ABAP developer should master, understand or learn later"
domain: BTP
type: reference
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-RUNTIMES-001
related_topics:
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-RUNTIMES-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-BTP-IDENTITY-SECURITY-001
  - SAP-BTP-COMMERCIAL-001
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-TOOLING-001
  - SAP-CAP-REMOTE-S4-001
  - SAP-CAP-UI5-FIORI-001
  - SAP-RAP-EVENTS-001
  - SAP-AI-BUSINESS-AI-001
  - SAP-INT-SUITE-001
  - SAP-INT-EVENTS-001
deployment_models:
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Cloud services (continuous delivery); state as of 2026-12-15"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 5
tags: [btp, event-mesh, advanced-event-mesh, cloud-application-event-hub, build-work-zone, html5-application-repository, app-router, credential-store, job-scheduling, business-application-studio, sap-build, build-process-automation, hana-cloud, ai-core, generative-ai-hub, integration-suite, cloud-transport-management, multitenancy, saas]
aliases: [BTP service catalogue for developers, SAP Event Mesh, SAP Advanced Event Mesh, SAP Build Work Zone, HTML5 repo, Job Scheduling service, Credential Store]
sources: [SRC-BTP-021, SRC-BTP-022, SRC-BTP-023, SRC-BTP-024, SRC-BTP-026, SRC-BTP-027, SRC-BTP-029, SRC-BTP-025, SRC-CAP-012, SRC-CAP-013, SRC-CAP-019, SRC-RAP-025, SRC-CAP-010, SRC-CAP-015]
---

# BTP core developer services: what an ABAP developer should master, understand or learn later

> **Release note:** Service names change frequently. SAP Build Work Zone,
> standard edition was formerly the SAP Launchpad service; the advanced edition
> was formerly SAP Work Zone (SRC-BTP-026). Messaging offerings were reorganised:
> the CAP documentation now calls **SAP Cloud Application Event Hub** "the new
> default offering for messaging", while SAP Event Mesh and SAP Integration
> Suite, advanced event mesh remain supported (SRC-CAP-012). Check the SAP
> Discovery Center before designing.

## 1. Purpose

The platform lists hundreds of services. This reference groups the ones a
developer meets in CAP, RAP-on-BTP and Fiori projects, explains each in a few
lines, and classifies them for the learner profile of this knowledge base (an
S/4HANA ABAP developer heading for clean core and solution architecture):

- **Master**: you will configure or code against it in most projects.
- **Understand**: you must explain it in architecture discussions and know when
  to use it.
- **Learn when required**: specialist; know it exists.

## 2. Classification overview

| Service | What it does | Level |
| --- | --- | --- |
| Destination service | Central target configuration | Master ([Connectivity](03-btp-connectivity-destinations-cloud-connector.md)) |
| Connectivity service + Cloud Connector | On-premise access | Master |
| Authorization and Trust Management (XSUAA) / SAP Cloud Identity Services | Authentication and authorisation | Master ([Identity](04-btp-identity-and-security.md)) |
| SAP HANA Cloud | Database for CAP and the ABAP environment | Master (HDI basics), Understand (administration) |
| HTML5 Application Repository + app router | Hosting UI5 apps | Master |
| SAP Build Work Zone (standard) | Launchpad, managed app router | Master |
| SAP Business Application Studio (BAS) | Cloud IDE for CAP and Fiori | Master (or VS Code locally) |
| SAP Cloud Application Event Hub / Event Mesh / Advanced Event Mesh | Messaging and events | Understand, Master if event-driven |
| Job Scheduling service | Scheduled HTTP calls and CF tasks | Understand |
| Credential Store | Secrets, keys | Understand |
| SAP Cloud Transport Management + CI/CD service | Promotion and pipelines | Understand |
| SAP Cloud Logging / Alert Notification / Audit Log | Operations | Understand |
| SAP Integration Suite | Integration platform (Cloud Integration, API Management, Event Mesh capabilities) | Understand (see 10-Integration) |
| SAP Build (Apps, Process Automation) | Low-code apps and workflows | Understand |
| SAP Build Code | Pro-code bundle with Joule | Understand ([Tooling](../09-CAP-Fullstack/06-fiori-tools-and-sap-build-code.md)) |
| SAP AI Core and generative AI hub | Run AI models, access to LLMs | Understand; learn when required |
| SAP Mobile Services | Native mobile | Learn when required |
| SaaS Provisioning service (multitenancy) | Subscription of SaaS apps | Learn when required (SRC-CAP-019) |
| SAP Private Link service | Private hyperscaler connectivity | Learn when required |

> **Expert judgment:** The classification reflects the target profile (S/4HANA
> ABAP developer becoming a clean core / solution architect). A full-stack BTP
> developer would move Event Hub, Job Scheduling and CI/CD up to "Master".

## 3. UI hosting: HTML5 repository, app router, Work Zone

- **HTML5 Application Repository** stores static UI content centrally so that
  UIs do not need their own runtime. Content is uploaded with the HTML5 deployer
  during MTA deployment (plan `app-host`) and served at runtime (plan
  `app-runtime`). Documented limits include 100 MB per app-host instance and
  rate limits on deployments and requests (SRC-BTP-021); check current values.
- **App router** (`@sap/approuter`, 23.5.0 observed on npm 2026-12-15) is the
  single entry point: it serves static content, handles authentication and
  routes requests to back-end destinations. It can be **standalone** (your own
  Node.js app) or **managed**, provided by SAP Build Work Zone or SAP Cloud
  Portal service, which saves you from running it (SRC-BTP-021).
- **SAP Build Work Zone, standard edition** provides a Fiori launchpad-like
  central entry point for cloud apps; **advanced edition** adds workspaces,
  content and collaboration features (SRC-BTP-026). Standard edition is
  available in free tier and trial; advanced edition is available under
  consumption models (SRC-BTP-026, read via a summarising fetch).
- CAP generates the matching configuration: `cds add workzone` (managed app
  router), `cds add html5-repo`, `cds add approuter`, `cds add portal`
  (SRC-CAP-010).

## 4. Messaging and events

| Offering | Characteristics | When |
| --- | --- | --- |
| SAP Cloud Application Event Hub | Described in capire as the new default offering for messaging; CAP plugin `@cap-js/event-broker` | Default for SAP-to-SAP events, for example S/4HANA business events to CAP (SRC-CAP-012) |
| SAP Event Mesh | Established message broker; CAP kind `enterprise-messaging`; no free plan any more per capire | Existing projects (SRC-CAP-012) |
| SAP Integration Suite, advanced event mesh (AEM) | Enterprise-grade, distributed event broker mesh (based on Solace technology), for high volume and hybrid landscapes; CAP plugins for Node.js and Java | Large-scale, multi-site event streaming (SRC-BTP-029, SRC-CAP-012) |

S/4HANA publishes **business events** (RAP business events in ABAP Cloud, see
[RAP business events](../06-RAP/07-business-events.md)). CAP can consume them
by importing the event definitions (AsyncAPI) from the SAP Business Accelerator
Hub with `cds import` and subscribing with `srv.on('EventName', ...)`
(SRC-CAP-012). SAP-authored material describes S/4HANA integration with AEM
(SRC-RAP-025).

> **Recommended practice:** Use events to react to changes in S/4HANA instead
> of polling OData APIs; keep synchronous calls for user-driven reads and
> writes.

## 5. Job Scheduling service

Runs actions on a schedule: **HTTP endpoint jobs** (calls an app URL) and
**Cloud Foundry task jobs**. Schedules support cron expressions, `repeatAt`,
`repeatInterval` and one-time runs. Long-running endpoints can use asynchronous
mode and report status back. Authentication works with XSUAA or IAS
(SRC-BTP-022). Comparable to SM36/SM37 background jobs in ABAP, but jobs call
application endpoints rather than ABAP reports. In the ABAP environment, use
application jobs instead.

## 6. Credential Store

Stores passwords, keys and keyrings, accessed through a REST API from CF and
Kyma apps; supports encryption with customer-managed keys through Data Custodian
(SRC-BTP-023). Use it for secrets that are not part of a destination (for
example an API key for a non-SAP service). Destinations remain the first choice
for outbound HTTP configuration.

## 7. Development tools

- **SAP Business Application Studio**: a cloud IDE based on Code-OSS with **dev
  spaces** preconfigured for CAP, Fiori and other scenarios, including MTA
  tooling and deployment (SRC-BTP-024).
- **SAP Build Code**: SAP's pro-code offering bundling BAS-based development
  for Java and JavaScript, CAP, SAPUI5, Fiori elements, Mobile Services and
  Joule assistance, positioned next to SAP Build low-code tools and the ABAP
  environment (SRC-BTP-027). Details in
  [Fiori tools and SAP Build Code](../09-CAP-Fullstack/06-fiori-tools-and-sap-build-code.md).
- **SAP Build Apps and SAP Build Process Automation**: low-code app building and
  workflow/robotic automation. An ABAP developer should understand them because
  business teams build approval workflows there that call S/4HANA APIs or BTP
  services. Not covered in depth here.

## 8. Data and AI

- **SAP HANA Cloud**: managed HANA database. CAP uses HDI containers in it; the
  ABAP environment has its own HANA Cloud database per system. See
  [CAP service with HANA Cloud](../09-CAP-Fullstack/03-cap-service-with-hana-cloud.md).
- **SAP AI Core and generative AI hub**: run AI workloads and access large
  language models under SAP's governance. CAP offers an AI plugin that integrates
  with SAP AI Core (SRC-CAP-013). See
  [SAP Business AI overview](../18-AI-Engineering/06-sap-business-ai-overview.md)
  for the AI landscape. The platform's 2026 branding as SAP Business AI Platform
  emphasises this layer (SRC-BTP-025).

> **Unverified:** Exact current names, plans and region availability of the AI
> services were not checked in this pass; verify in the SAP Discovery Center.

## 9. Integration Suite (pointer)

SAP Integration Suite combines Cloud Integration (iFlows), API Management,
Integration Advisor, Open Connectors and event capabilities. For an ABAP
developer working with IBP or retail integrations it is important to
**understand** where iFlows sit versus application-level destinations. It is
covered in the [Integration folder](../10-Integration/README.md).

## 10. Lifecycle: transport, CI/CD and observability

- **MTA** deployments (`cf deploy`) are the unit of delivery on CF.
- **SAP Cloud Transport Management** moves MTA archives (and ABAP software
  component transports) between subaccounts along a defined route, similar in
  spirit to a TMS transport route.
- **SAP Continuous Integration and Delivery** offers predefined pipelines for
  CAP and Fiori; alternatively use GitHub Actions or other CI tools with the
  cf CLI and `mbt`.
- **Observability:** SAP Cloud Logging, Alert Notification and the CAP telemetry
  plugin (OpenTelemetry, with exporters for SAP Cloud Logging and Dynatrace)
  (SRC-CAP-013).

> **Unverified:** Plan names and current feature scope of Cloud Transport
> Management, CI/CD and Cloud Logging were not re-read in this pass.

## 11. Multitenancy and SaaS

CAP supports multitenant SaaS applications: `cds add multitenancy` adds the
MTX sidecar, tenant onboarding through the SaaS Provisioning service, tenant
isolation with separate HDI containers per tenant, and extensibility for
subscribers (SRC-CAP-019). Subscribers subscribe from their own subaccount.
This is "learn when required" unless you work for a partner building SaaS.

## 12. Checklist for a typical CAP + Fiori project

1. HANA Cloud instance and HDI container per stage.
2. XSUAA or IAS instance.
3. Destination and connectivity instances; Cloud Connector.
4. HTML5 repository (app-host) and Work Zone standard (managed app router).
5. Optional: Event Hub / Event Mesh, Job Scheduling, Credential Store.
6. Cloud Logging and alerting.
7. Cloud Transport Management or CI/CD pipeline.

## 13. Interview questions and answers

1. **What is the HTML5 Application Repository for?** Central storage and serving
   of static UI content without a dedicated runtime per app (SRC-BTP-021).
2. **Standalone vs managed app router?** Standalone is your own app router
   application; managed is provided by Build Work Zone or Cloud Portal, so you
   operate less (SRC-BTP-021).
3. **Which messaging service is CAP's default now?** SAP Cloud Application Event
   Hub, per the capire events guide (SRC-CAP-012).
4. **When would you use Advanced Event Mesh?** High-volume, distributed,
   hybrid event streaming across many systems and sites.
5. **What is the ABAP equivalent of the Job Scheduling service?** Background
   jobs (SM36/SM37) on-premise, application jobs in ABAP Cloud; the BTP service
   calls application endpoints or CF tasks.
6. **Where do you keep an API key for a non-SAP service?** Destination (if
   HTTP) or Credential Store, never in code.
7. **What does SAP Build Code add to BAS?** A bundled pro-code offering with
   Joule-based assistance and templates for CAP, Fiori and mobile (SRC-BTP-027).

## 14. Related topics

- [Account model](01-btp-account-model.md) (SAP-BTP-ACCOUNT-MODEL-001)
- [Runtimes](02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [Connectivity](03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [Identity and security](04-btp-identity-and-security.md) (SAP-BTP-IDENTITY-SECURITY-001)
- [Commercial models](06-btp-commercial-models-and-cost.md) (SAP-BTP-COMMERCIAL-001)
- [CAP overview](../09-CAP-Fullstack/01-cap-overview.md) (SAP-CAP-OVERVIEW-001)
- [Fiori tools and SAP Build Code](../09-CAP-Fullstack/06-fiori-tools-and-sap-build-code.md) (SAP-CAP-TOOLING-001)
- [RAP business events](../06-RAP/07-business-events.md) (SAP-RAP-EVENTS-001)
- [SAP Business AI overview](../18-AI-Engineering/06-sap-business-ai-overview.md) (SAP-AI-BUSINESS-AI-001)

## 15. Verification

- Last verification date: 2026-12-15
- Confidence: High for HTML5 repo, app router, Job Scheduling, Credential Store,
  BAS and CAP messaging statements; Medium for Work Zone editions (FAQ read
  through a summarising fetch); Low to Medium for AI, CI/CD, transport and
  logging details (not re-read).
- Verified against: SRC-BTP-021 to SRC-BTP-024, SRC-BTP-026, SRC-BTP-027,
  SRC-CAP-012, SRC-CAP-013, SRC-CAP-019.
- Not verified: current HTML5 repository limits; AEM product details beyond the
  product page snippet (SRC-BTP-029); AI Core plan names.
