---
id: SAP-CLOUD-BTP-ABAP-001
title: SAP BTP ABAP environment (Steampunk)
domain: CLOUD
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-CLOUD-MODEL-001
related_topics:
  - SAP-CLOUD-MODEL-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-CLOUD-ONPREM-001
  - SAP-CLOUD-TOOLING-001
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-RUNTIMES-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-BTP-COMMERCIAL-001
  - SAP-CAP-RAP-DECISION-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-DEVOPS-TRANSPORT-001
  - SAP-DEVOPS-GIT-001
  - SAP-SEC-BTP-001
deployment_models:
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
minimum_release: "All current BTP ABAP environment releases (quarterly)"
clean_core_status: level_a
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 6
tags: [btp, abap-environment, steampunk, side-by-side, communication-arrangement, communication-scenario, free-tier, trial, acu, hcu, landscape-portal]
aliases: [Steampunk, SAP BTP ABAP environment, SAP Business AI Platform ABAP environment, ABAP environment, SAP S/4HANA Cloud ABAP Environment]
sources: [SRC-CLOUD-002, SRC-CLOUD-003, SRC-CLOUD-004, SRC-CLOUD-006, SRC-CLOUD-007, SRC-CLOUD-008, SRC-CLOUD-009, SRC-CLOUD-010, SRC-CLOUD-015, SRC-CLOUD-017, SRC-CLOUD-018, SRC-CC-002, SRC-AI-001]
---

# SAP BTP ABAP environment (Steampunk)

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours reading + 4 hours practice in a trial |
| Market relevance | Medium to high - used for side-by-side extensions, partner SaaS, and as the host of central ATC and custom code migration tools. |
| Future relevance | High - SAP delivers new ABAP features here first (quarterly releases) and positions it inside its AI platform branding. |
| Clean Core relevance | Level A by construction: only ABAP Cloud is possible. |
| Products and releases | SAP BTP ABAP environment, quarterly releases (February, May, August, November per SRC-CLOUD-006) |
| Deployment models | BTP ABAP environment (provisioned from the Cloud Foundry environment of a BTP subaccount) |

> **Release note:** This module is marked `volatile`. Product names, service
> plans, free-tier rules and commercial terms change often. Prices are never
> recorded in this knowledge base; see the SAP Discovery Center for current
> plans and the 36-Release-Compatibility folder for dated facts.

## 1. Executive summary

The SAP BTP ABAP environment ("Steampunk") is SAP's platform-as-a-service for
ABAP. It runs on SAP HANA Cloud on hyperscaler or SAP data centres, is
upgraded by SAP every quarter, and allows **only ABAP Cloud**: the language
version ABAP for Cloud Development, released APIs, ADT, RAP and CDS
(SRC-CLOUD-006, SRC-CLOUD-002).

Typical uses:

- **Side-by-side extensions** to S/4HANA (any edition) or other systems,
  connected through released remote APIs and communication arrangements.
- **Partner SaaS products** and multitenant applications.
- **Central ATC** and the custom code migration tooling for analysing
  on-premise code against Clean Core rules (SRC-CC-002).
- A learning environment for ABAP Cloud (trial and free tier).

Naming: SAP developer pages and SAP's own cheat sheets now label the service
*SAP Business AI Platform, ABAP environment* (SRC-CLOUD-015, SRC-CLOUD-003),
while the sap.com product page still uses *SAP BTP ABAP environment*
(SRC-CLOUD-007). A partner publication reports that SAP announced the SAP
Business AI Platform brand at Sapphire 2026, combining BTP, Business Data
Cloud and Business AI without forced migration (SRC-CLOUD-018). Treat the names
as synonyms and check SAP's current naming before using either in formal
documents.

## 2. Learning objectives

- Describe what the BTP ABAP environment is and is not.
- Explain provisioning: global account, subaccount, service instance, ADT
  connection, Landscape Portal.
- Explain communication scenarios, communication systems, communication
  arrangements and communication users.
- Design a side-by-side extension and compare it with on-stack developer
  extensibility.
- Explain the cost model at a conceptual level (ACU, HCU, hibernation).
- Compare the BTP ABAP trial and free tier as practice options.

## 3. Prerequisites

- [SAP-CLOUD-MODEL-001](01-abap-cloud-development-model.md).
- Basic BTP account model (global account, subaccount, entitlements).

## 4. Conceptual explanation

### 4.1 What the environment is

| Aspect | BTP ABAP environment | S/4HANA with developer extensibility |
| --- | --- | --- |
| Language versions | ABAP for Cloud Development only | Standard ABAP and ABAP for Cloud Development |
| SAP business data and logic | None locally; reached remotely | Local, through released APIs |
| Database | Own SAP HANA Cloud instance per system | S/4HANA's SAP HANA |
| Upgrades | SAP-managed, quarterly; pre-upgrade about four weeks earlier | Customer-controlled (on-premise) or contract-defined (Private Edition) |
| Tools | ADT (Eclipse, VS Code), Fiori launchpad admin apps, Landscape Portal | ADT and SAP GUI |
| UI | Fiori (RAP OData services) | Fiori and classic |
| Typical use | Side-by-side apps, SaaS, central tooling | On-stack extensions |

Source for release rhythm, pre-upgrade and Landscape Portal: SRC-CLOUD-006.

### 4.2 Provisioning (conceptual flow)

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  GA[Global account<br/>entitlements] --> SA[Subaccount<br/>Cloud Foundry env enabled]
  SA --> SI[ABAP environment<br/>service instance = 1 ABAP system]
  SI --> ADM[Administrator user<br/>e-mail at creation]
  ADM --> LP[Landscape Portal:<br/>systems, hibernation, deployment]
  ADM --> FLP[Fiori launchpad of the system:<br/>business users, roles, comm. arrangements]
  SI --> ADT[ADT: ABAP Cloud Project<br/>service key / browser logon]
```

Key points from SAP's FAQ (SRC-CLOUD-006):

- Systems are created and sized in the BTP cockpit; SAP generally recommends
  one system per subaccount.
- Hyperscaler options include AWS, Microsoft Azure, Google Cloud and SAP data
  centres; each system has its own HANA Cloud instance.
- Build the landscape incrementally: development first, then test and
  production as needed.
- The SAP Landscape Portal handles administration tasks such as hibernation
  and deployment of add-ons.

> **Unverified:** The technical service name and plan shown in the BTP
> cockpit (for example "ABAP environment", plan "standard") and the exact
> instance parameters were not checked in this session. Follow the current
> SAP Help "Creating an ABAP System" page.

### 4.3 Communication management

ABAP Cloud does not use SM59 destinations or freely created RFC users.
Integration is configured through a small set of objects:

| Object | Who creates it | Purpose |
| --- | --- | --- |
| Communication scenario | Developer (in ADT) or SAP | Design-time definition of inbound and outbound services that belong together, with authorizations |
| Communication system | Administrator (Fiori app) | Represents the remote system: host, ports, Cloud Connector location for on-premise targets |
| Communication user | Administrator | Technical user for inbound calls |
| Communication arrangement | Administrator | Activates a scenario for a communication system with concrete users, credentials and URLs |

Code refers to the scenario and service ID; credentials stay in the
arrangement. On-premise systems are reached through the SAP Cloud Connector.

```mermaid
sequenceDiagram
  participant App as ABAP Cloud code
  participant Prov as Destination provider (released class)
  participant CA as Communication arrangement
  participant CC as Cloud Connector
  participant S4 as S/4HANA (on-premise)
  App->>Prov: create destination (scenario, service ID)
  Prov->>CA: read URL, auth, location ID
  App->>CC: HTTP/RFC call via destination
  CC->>S4: forward to released API (OData/RFC)
  S4-->>App: response
```

### 4.4 Side-by-side extension patterns

| Pattern | Description | Released APIs used |
| --- | --- | --- |
| Remote read | ABAP app calls S/4HANA OData API (C2) on demand | S/4HANA OData APIs from the Business Accelerator Hub; HTTP client classes |
| Event-driven | S/4HANA raises business events; ABAP app reacts | Event consumption (requires SAP Event Mesh or equivalent; check current scenario) |
| Replicated data | App keeps its own copy of needed data | Data integration APIs or events |
| Own persistence + UI | App owns data; S/4HANA only referenced | Minimal remote calls |
| Central tooling | ATC, custom code migration | ATC remote checks (SRC-CC-002) |

> **Expert judgment:** Choose side-by-side when the extension has its own
> lifecycle, serves several backends, or must scale independently. Choose
> on-stack developer extensibility when the logic needs local, transactional
> access to S/4HANA data (validations at save, BAdIs). The ABAP Cloud FAQ
> warns against compensating missing local APIs with remote Steampunk calls
> (SRC-CLOUD-002).

### 4.5 Cost model (conceptual, no prices)

From SAP's FAQ and product page (SRC-CLOUD-006, SRC-CLOUD-007):

- Price depends on **system size** only: **ABAP Compute Units (ACU)** for
  runtime and **HANA Compute Units (HCU)** for persistence. Users, requests
  and technical objects do not affect price.
- A minimum system size applies (the FAQ states 0.5 ACU and two HCUs).
- **Hibernation** suspends the runtime: ACU costs are waived and a reduced
  share of the HCU cost remains (the FAQ states one eighth).
- Licensing is **subscription** or **consumption-based** (Pay-As-You-Go,
  BTP Enterprise Agreement); plans are listed on the SAP Discovery Center.
- **Elastic scaling** can adjust application servers by utilisation.
- Joule for Developers / ABAP AI features are consumed through **AI Units**
  (SRC-AI-001, SRC-CLOUD-006).

> **Recommended practice:** Hibernate development and test systems outside
> working hours and size production from measured load, not from on-premise
> SAPS figures.

### 4.6 Practising for free

| Option | What you get | Limits (as stated in sources) | Status on 2026-12-16 |
| --- | --- | --- | --- |
| BTP trial with ABAP environment (shared trial system) | Shared ABAP system, set up with the booster "Prepare an Account for ABAP Trial" (SRC-CLOUD-009) | Shared instance; time-limited (SRC-CLOUD-006) | SAP documents onboarding; tenant availability **requires verification** |
| Free tier plan of the ABAP environment | Private instance, one system, consumption-based accounts only; convertible to a standard system | 90-day limit since 3 April 2024 (SRC-CLOUD-008); not for subscription-based partner TDD contracts (SRC-CLOUD-006) | Requires verification |
| Local ABAP Cloud Developer Trial image (retired) | Historical self-hosted ABAP platform option | No new Docker downloads or licence extensions since 2026-11-17 (SRC-CLOUD-010) | Not a setup option for new learners |

> **Recommended practice:** Use the BTP trial, where available, to learn
> RAP and ABAP Cloud constraints. It does not verify classic ABAP or
> S/4HANA APIs and data models; use an authorised sandbox matching the
> target edition and release for those checks.

## 5. Internal working and architecture

- Each system is an ABAP application server stack on SAP-managed
  infrastructure with its own HANA Cloud database.
- Software components are git-based in this environment (managed with the
  *Manage Software Components* app and gCTS-style mechanisms) rather than
  classic transport layers.
- Users and roles are business users with business roles built from IAM
  business catalogs, managed in Fiori apps.
- Upgrades are rolling and SAP-run; the pre-upgrade option lets you test
  against the next release about four weeks early (SRC-CLOUD-006).

> **Unverified:** Details of software component lifecycle (cloning, pulling,
> branches) differ between releases; check SAP Help "Software Component
> Lifecycle Management" for your release.

## 6. Business use cases

- A supplier collaboration app for a fashion retailer: suppliers confirm
  delivery dates; the app stores confirmations and pushes them to S/4HANA
  purchase orders through a released API.
- A planning data staging service that aggregates data from S/4HANA and other
  sources before sending it to a planning system.
- A partner add-on sold to many S/4HANA Cloud customers.

## 7. Technical use cases

- Central ATC for several on-premise systems (Clean Core governance).
- Custom code migration analysis before an ECC to S/4HANA conversion.
- Learning sandbox for ABAP Cloud and RAP.

## 8. Step-by-step implementation (trial)

1. Create or open an SAP BTP trial account.
2. In the trial global account, start the booster *Prepare an Account for
   ABAP Trial* (SRC-CLOUD-009).
3. Copy the service instance link or service key as instructed.
4. In ADT: *File > New > ABAP Cloud Project*, connect with the service
   instance URL, log on in the browser.
5. Create a package under `ZLOCAL` or your own structure package (trial
   systems are shared; use a unique prefix).
6. Create a class implementing `if_oo_adt_classrun` and run it (F9).
7. Continue with the RAP tutorials on developers.sap.com.

## 9. Code examples

### Example 1: outbound HTTP call through a communication arrangement

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP ABAP environment |
| Target release | Current quarterly release |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects: communication scenario `ZCS_SUPPLIER_API` with outbound service `ZOS_SUPPLIER_REST`; communication arrangement created by an administrator |
| Required released APIs | `CL_HTTP_DESTINATION_PROVIDER`, `CL_WEB_HTTP_CLIENT_MANAGER`, `IF_WEB_HTTP_CLIENT` (released in the Public Cloud list, SRC-CLOUD-004) |
| Clean Core | Level A |
| Known limitations | Method `create_by_comm_arrangement` and its parameter names are written from SAP tutorials seen earlier, not re-checked in this session. `CL_HTTP_DESTINATION_PROVIDER` did not appear in the Private Edition JSON on 2026-12-15; verify availability on-premise. |
| Verification | Requires target-system verification |

```abap
CLASS zcl_supplier_api_client DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS get_supplier_json
      IMPORTING supplier      TYPE string
      RETURNING VALUE(result) TYPE string
      RAISING   cx_web_http_client_error
                cx_http_dest_provider_error.
ENDCLASS.

CLASS zcl_supplier_api_client IMPLEMENTATION.
  METHOD get_supplier_json.
    " Credentials and URL come from the communication arrangement, not from code
    DATA(destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                          comm_scenario = 'ZCS_SUPPLIER_API'
                          service_id    = 'ZOS_SUPPLIER_REST' ).

    DATA(client) = cl_web_http_client_manager=>create_by_http_destination( destination ).
    DATA(request) = client->get_http_request( ).
    request->set_uri_path( |/suppliers/{ supplier }| ).
    request->set_header_field( i_name = 'Accept' i_value = 'application/json' ).

    DATA(response) = client->execute( if_web_http_client=>get ).
    IF response->get_status( )-code <> 200.
      client->close( ).
      RETURN.   " real code: raise an own exception with status details
    ENDIF.

    result = response->get_text( ).
    client->close( ).
  ENDMETHOD.
ENDCLASS.
```

### Example 2: classic equivalent (for comparison)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise / ECC |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, ECC |
| Required objects | SM59 destination `ZSUPPLIER_API` (example) |
| Required released APIs | None (`CL_HTTP_CLIENT` is a classic object) |
| Clean Core | Not ABAP Cloud; not usable in the BTP ABAP environment |
| Known limitations | Shown only to contrast configuration models. |
| Verification | Illustrative or pseudocode |

```abap
cl_http_client=>create_by_destination(
  EXPORTING destination = 'ZSUPPLIER_API'
  IMPORTING client      = DATA(client)
  EXCEPTIONS OTHERS     = 1 ).
IF sy-subrc = 0.
  client->request->set_header_field( name = '~request_uri' value = '/suppliers/42' ).
  client->send( ).
  client->receive( ).
  DATA(json) = client->response->get_cdata( ).
ENDIF.
```

## 10. Explanation of the code

- In ABAP Cloud, code names a **scenario and service**, and an administrator
  binds them to a concrete system with credentials. Moving from test to
  production changes the arrangement, not the code.
- The classic example ties code to an SM59 destination name, which works but
  bypasses the scenario-level authorization and lifecycle model.
- Both examples need error handling and logging; ABAP Cloud logging uses
  `CL_BALI_LOG` (released per SRC-CLOUD-004).

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph BTP["BTP subaccount"]
    ABAP["ABAP environment system<br/>(ABAP Cloud only)"]
    HC[(HANA Cloud)]
    ABAP --- HC
  end
  subgraph ONP["Customer network"]
    CC[Cloud Connector]
    S4[S/4HANA on-premise]
  end
  PUB[S/4HANA Cloud Public Edition]
  ABAP -- comm. arrangement --> CC --> S4
  ABAP -- comm. arrangement --> PUB
  USER[Fiori launchpad users] --> ABAP
```

## 12. Best practices

- Define communication scenarios early; they double as documentation of
  integration surfaces.
- Keep one subaccount per system and per stage; automate provisioning where
  possible.
- Use the pre-upgrade system to run ABAP Unit and ATC before each quarterly
  upgrade.
- Hibernate non-productive systems.
- Use released APIs on the S/4HANA side (C2 OData APIs from the Business
  Accelerator Hub), not custom RFC function modules, to keep both sides
  clean.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Treating Steampunk as "S/4HANA in the cloud" | Expecting SAP business tables and BAPIs locally | It has no S/4HANA business content; integrate remotely |
| Hard-coding URLs and credentials | Not transportable; security risk | Communication arrangements |
| Building chatty synchronous integrations | Latency and failures | Batch, events or replication |
| Forgetting quarterly upgrades | Surprises in production | Use pre-upgrade and automated tests |
| Using the free tier for production | Systems are deleted after the limit | Use standard plans |

## 14. Anti-patterns

- Re-implementing S/4HANA business logic side-by-side because the released
  API seemed hard to use.
- One giant software component for everything; it blocks independent
  deployment.

## 15. Performance considerations

- Network round trips dominate side-by-side performance; design coarse APIs.
- Size by ACU/HCU based on measured load; use elastic scaling where offered.

## 16. Security considerations

- Communication users per arrangement; rotate credentials; prefer
  certificate or OAuth-based authentication where the scenario supports it.
- Business roles built from business catalogs; least privilege.
- Data residency depends on the chosen region and hyperscaler.

## 17. Testing strategies

- ABAP Unit and ATC run in the system; use them in a pipeline on every pull.
- Mock outbound HTTP through interfaces (wrap the HTTP client in your own
  interface and inject a test double).

## 18. Debugging and troubleshooting

| Problem | Where to look |
| --- | --- |
| Destination cannot be created | Communication arrangement exists and is active for the scenario; service ID matches |
| 401/403 from S/4HANA | Communication user/role on the S/4HANA side; arrangement on the target system |
| On-premise target unreachable | Cloud Connector mapping and location ID |
| Code behaves differently after upgrade | Release notes; deprecations shown in API State |

## 19. Alternatives and trade-offs

| Option | Pros | Cons |
| --- | --- | --- |
| BTP ABAP environment | ABAP skills reused, RAP, SAP-managed | Cost per system, remote integration only |
| CAP on BTP | Node.js/Java ecosystem, flexible | Different skills, no ABAP reuse |
| On-stack developer extensibility | Local data, no extra system | Tied to S/4HANA lifecycle and release |

## 20. Real-world enterprise scenarios

> **Expert judgment:** A common first BTP ABAP environment in an on-premise
> landscape is not an application at all but central ATC for Clean Core
> governance, because it gives the team hands-on experience with the
> environment, software components and ABAP Cloud while producing immediate
> value for the on-premise code base (SRC-CC-002 recommends central ATC on
> BTP).

## 21. Hands-on exercises

1. Set up the BTP trial ABAP environment and run a console class.
2. Create a communication scenario with one outbound HTTP service and ask an
   administrator (yourself in the trial, if permitted) to create the
   arrangement.
3. Write a class that reads a public test API through the arrangement.

## 22. Exercises with reference solutions

**Exercise 3 key points.** Use the scenario/service ID in
`create_by_comm_arrangement`; check status code; close the client; wrap the
HTTP call behind an interface for testing. In the shared trial, creating
arrangements may be restricted; `cl_http_destination_provider=>create_by_url( )`
(used in SAP's cheat sheets, SRC-CLOUD-017) works for a public URL as a
fallback for learning only.

## 23. Interview questions and answers

1. **What is Steampunk?** The SAP BTP ABAP environment: PaaS for ABAP Cloud
   on HANA Cloud, SAP-managed, quarterly upgrades.
2. **Can you use Standard ABAP there?** No; only ABAP for Cloud Development.
3. **Does it contain S/4HANA business data?** No; it integrates with S/4HANA
   remotely.
4. **What is a communication arrangement?** The runtime configuration that
   activates a communication scenario for a communication system with users
   and credentials.
5. **How is the system priced?** By size in ACU and HCU, subscription or
   consumption-based; hibernation reduces cost (SRC-CLOUD-006).
6. **When would you choose side-by-side over on-stack?** Independent
   lifecycle, multiple backends, separate scaling; not when transactional local
   access is needed.
7. **How can you practise ABAP Cloud without a company system?** Check
   BTP trial availability and the separate free tier eligibility and terms.
   SAP retired the local ABAP Cloud Developer Trial image.
8. **What is the release cycle?** Quarterly, with a pre-upgrade option about
   four weeks earlier (SRC-CLOUD-006).
9. **How do you reach an on-premise system?** Through the SAP Cloud Connector,
   configured in the communication system.
10. **Why is it useful for an on-premise customer?** Central ATC, custom code
    migration analysis, and a place to build Level A side-by-side apps.

## 24. Mastery checklist

- [ ] I can explain the difference between BTP ABAP environment and Embedded Steampunk.
- [ ] I can provision a trial and connect ADT.
- [ ] I can explain scenario, system, user and arrangement.
- [ ] I can explain ACU, HCU and hibernation without quoting prices.
- [ ] I can choose between side-by-side and on-stack for a given requirement.

## 25. Related topics

- [SAP-CLOUD-MODEL-001](01-abap-cloud-development-model.md)
- [SAP-CLOUD-RELEASED-APIS-001](02-released-apis-and-release-contracts.md)
- [SAP-CLOUD-ONPREM-001](03-developer-extensibility-on-premise-and-private-cloud.md)
- [SAP-CLOUD-TOOLING-001](05-abap-cloud-tooling.md)

## 26. Official documentation and references

- SRC-CLOUD-006 BTP ABAP environment FAQ
- SRC-CLOUD-007 SAP product page
- SRC-CLOUD-008 Free tier changes
- SRC-CLOUD-009 Trial onboarding tutorial
- SRC-CLOUD-010 Discontinuation of the local ABAP Cloud Developer Trial
- SRC-CLOUD-015 SAP Developers topic page (current naming)
- SRC-CC-002 Central ATC recommendation

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. Concepts are stable; commercial terms, trial and free tier availability and naming are volatile.
- Verified against: SRC-CLOUD-006, SRC-CLOUD-007, SRC-CLOUD-008, SRC-CLOUD-009, SRC-CLOUD-010, SRC-CLOUD-015
- Not verified: current availability of the BTP trial ABAP environment and the free tier plan; service and plan technical names; `create_by_comm_arrangement` parameter names; official status of the "SAP Business AI Platform, ABAP environment" name.
