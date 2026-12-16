---
id: SAP-SEC-BTP-001
title: Security basics on SAP Business AI Platform (BTP) for ABAP developers - identity, roles, communication and connectivity
domain: SEC
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-SEC-AUTH-001
related_topics:
  - SAP-SEC-AUTH-001
  - SAP-SEC-SECRETS-001
  - SAP-DEVOPS-BTP-CAP-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-ARCH-EXTENSIONS-001
deployment_models:
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
  - S4HANA_PUBLIC_CLOUD
minimum_release: "Current cloud services (names and recommendations change; review quarterly)"
clean_core_status: level_a
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 6
tags: [btp-security, identity-authentication, ias, xsuaa, oauth, role-collection, communication-arrangement, communication-scenario, destination, principal-propagation, mtls, cap-security]
aliases: [SAP Cloud Identity Services, Identity Authentication service, SAP Authorization and Trust Management service, XSUAA, communication management]
sources: [SRC-SEC-019, SRC-SEC-020, SRC-SEC-014, SRC-SEC-018, SRC-ARCH-010]
---

# Security basics on SAP Business AI Platform (BTP) for ABAP developers - identity, roles, communication and connectivity

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours |
| Market relevance | High for architects - every side-by-side extension and every ABAP environment integration needs identity and communication design. |
| Future relevance | High - SAP's platform (renamed SAP Business AI Platform in 2026, formerly SAP BTP) is the extension and integration hub. |
| Clean Core relevance | Level A - cloud extensions communicate through released APIs and managed communication objects. |
| Products and releases | SAP Business AI Platform (formerly SAP BTP): ABAP environment, Cloud Foundry, Kyma; S/4HANA Cloud communication management |
| Deployment models | ABAP environment, Cloud Foundry, Kyma, S/4HANA Cloud Public Edition |

## 1. Executive summary

On-premise ABAP security is mostly "user plus roles inside one system". On the platform, every call crosses a boundary: a browser to an app, an app to a service, a service to S/4HANA. Four questions structure the design:

1. **Who is the user?** Identity comes from **SAP Cloud Identity Services - Identity Authentication** (IAS), often federated with the corporate identity provider. IAS supports SAML 2.0 and OpenID Connect, single sign-on and multifactor authentication, and separates platform users from business users (SRC-SEC-019).
2. **What may the user do?** In Cloud Foundry applications, the **SAP Authorization and Trust Management service** (XSUAA) manages technical roles at application level, aggregated into business-level **role collections** (SRC-SEC-019). In the ABAP environment, business roles built from business catalogs and IAM apps apply (see [SAP-SEC-AUTH-001](01-authorization-concept.md)).
3. **How do systems talk?** In ABAP Cloud, through **communication scenarios, communication systems, communication users and communication arrangements**; HTTP clients obtain destinations from a communication arrangement instead of hard-coded URLs and credentials (SRC-SEC-018). In Cloud Foundry apps, through the **destination** and **connectivity** services (SAP BTP Connectivity), including the Cloud Connector for on-premise systems.
4. **Where are secrets?** In platform services (bindings, destinations, communication arrangements, **SAP Credential Store**), never in code or repositories (SRC-SEC-019; see [SAP-SEC-SECRETS-001](05-secrets-privacy-and-audit-logging.md)).

For CAP applications, the CAP documentation recommends **IAS for new projects**; XSUAA supports existing applications, and a hybrid mode supports migration from XSUAA to IAS. With IAS, mTLS with client certificates is mandatory for token requests (SRC-SEC-020).

## 2. Learning objectives

1. Explain the roles of IAS and XSUAA and the current CAP recommendation.
2. Explain role templates, role collections and business roles.
3. Configure outbound and inbound communication in ABAP Cloud with communication arrangements.
4. Describe destinations, the Cloud Connector and principal propagation at concept level.
5. Apply secure defaults from the CAP security guide to development and deployment.

## 3. Prerequisites

[SAP-SEC-AUTH-001](01-authorization-concept.md); overview of the ABAP environment in [SAP-CLOUD-BTP-ABAP-001](../04-ABAP-Cloud/04-btp-abap-environment.md).

## 4. Conceptual explanation

### 4.1 Identity

| Service | Role (SRC-SEC-019, SRC-SEC-020) |
| --- | --- |
| SAP Cloud Identity Services - Identity Authentication (IAS) | User base, login, SSO, MFA, federation with corporate IdP; OpenID Connect; preferred for new CAP apps |
| SAP Authorization and Trust Management service (XSUAA) | OAuth 2.0 authorization server for applications in a landscape; roles and role collections; supports existing apps |

> **Unverified:** SAP is moving authorization management for new scenarios toward services in SAP Cloud Identity Services (for example an authorization management service used with IAS). The exact product names, availability and recommendations for ABAP-adjacent scenarios were not verified in this session; check current SAP documentation before choosing.

### 4.2 Roles in Cloud Foundry applications

Developers define scopes and role templates in the application security descriptor (for XSUAA, `xs-security.json`); administrators assign role collections to users or groups. CAP models authorization declaratively in CDS (for example `@requires` and `@restrict` annotations) and maps roles to the platform's role concept.

### 4.3 Communication management in ABAP Cloud

| Object | Purpose |
| --- | --- |
| Communication scenario | Developer-defined (or SAP-delivered) description of inbound services and/or outbound services an integration needs |
| Communication system | The remote partner (host, authentication method, users) |
| Communication user | Technical user for inbound calls |
| Communication arrangement | Administrator activates a scenario for a communication system; credentials live here |

The released HTTP client classes create destinations from a communication arrangement or from a plain URL; the plain URL variant is meant only for public services or tests (SRC-SEC-018).

> **Unverified:** The exact factory method name and parameters for creating an HTTP destination from a communication arrangement (in class `CL_HTTP_DESTINATION_PROVIDER`) were not verified; see the class documentation and SAP tutorials.

### 4.4 Connectivity and principal propagation

Cloud applications reach on-premise systems through SAP BTP Connectivity and the Cloud Connector (SRC-SEC-019). **Principal propagation** forwards the identity of the business user to the backend so backend authorizations apply, instead of a shared technical user. Technical users are acceptable for system-to-system processes (for example scheduled extraction) when their authorizations are minimal.

### 4.5 Secure defaults from the CAP guide (SRC-SEC-019)

- Bind local HTTP endpoints to `localhost`.
- Use `cds bind` instead of copying bindings into local files such as `default-env.json`.
- Do not write sensitive data to logs, including debug logs.
- Do not test with real business data copied from production.
- Source repositories must not contain secrets or personal data; rotate credentials regularly.
- Secure the deployment process (technical users for CI/CD, tests for secured endpoints).

## 5. Internal working and architecture

```mermaid
sequenceDiagram
    participant U as Business user (browser)
    participant IAS as Identity Authentication (IAS)
    participant APP as CAP app / approuter
    participant DEST as Destination + Connectivity
    participant S4 as S/4HANA (released API)
    U->>APP: open app
    APP->>IAS: redirect to login (OIDC)
    IAS-->>APP: token
    APP->>APP: check roles (@requires/@restrict)
    APP->>DEST: get destination (principal propagation or technical user)
    DEST->>S4: call API with propagated identity or technical credentials
    S4-->>APP: data filtered by backend authorizations
```

## 6. Business use cases

- Supplier portal extension: external users authenticated by IAS, restricted to their own documents.
- Purchasing approval app: approvers' identity propagated to S/4HANA so release authorizations apply.
- Nightly replication from S/4HANA to a cloud app with a technical communication user.

## 7. Technical use cases

- Outbound call from the ABAP environment to S/4HANA via a communication arrangement.
- Inbound OData service in the ABAP environment exposed to an external system with a communication user.
- CAP app using IAS with hybrid XSUAA support during migration.

## 8. Step-by-step implementation

### 8.1 Outbound call from ABAP Cloud (outline)

1. Define a communication scenario with an outbound service in ADT.
2. Administrator creates a communication system for the target and a communication arrangement for the scenario.
3. In code, obtain the destination from the arrangement and create the HTTP client (example 9.1).
4. Handle errors without exposing response details to users.

### 8.2 CAP app identity (outline)

1. Start new projects with IAS (SRC-SEC-020); configure the IAS tenant trust.
2. Model roles with CDS annotations.
3. Use mock users locally; never real users or data.
4. Configure role collections or IAS groups with administrators.

## 9. Code examples

### 9.1 HTTP client from a communication arrangement (ABAP Cloud)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Business AI Platform ABAP environment; S/4HANA Cloud |
| Target release | Current |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | ABAP environment, Public Cloud |
| Required objects | Communication scenario `ZRETAIL_PRICING_OUT` with outbound service `ZRETAIL_PRICING_REST`; communication arrangement |
| Required released APIs | `CL_HTTP_DESTINATION_PROVIDER`, `CL_WEB_HTTP_CLIENT_MANAGER`, `IF_WEB_HTTP_CLIENT` |
| Clean Core | Level A |
| Known limitations | Factory method name and parameters for the arrangement-based destination not verified |
| Verification | Requires target-system verification |

```abap
TRY.
    " Destination from the communication arrangement - no URL or credentials in code
    DATA(destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                          comm_scenario = 'ZRETAIL_PRICING_OUT'
                          service_id    = 'ZRETAIL_PRICING_REST' ).
    DATA(client) = cl_web_http_client_manager=>create_by_http_destination( destination ).
    DATA(response) = client->execute( if_web_http_client=>get ).
    IF response->get_status( )-code <> 200.
      RAISE EXCEPTION NEW zcx_pricing_unavailable( ).
    ENDIF.
    DATA(body) = response->get_text( ).
    client->close( ).
  CATCH cx_http_dest_provider_error cx_web_http_client_error INTO DATA(error).
    RAISE EXCEPTION NEW zcx_pricing_unavailable( previous = error ).
ENDTRY.
```

### 9.2 CAP authorization annotations (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | CAP on SAP Business AI Platform (formerly SAP BTP) |
| Target release | Current CAP |
| ABAP language version | Not applicable (CDS for CAP) |
| Deployment model | Cloud Foundry, Kyma |
| Required objects | CAP service `ApprovalService` with entity `Requisitions` |
| Required released APIs | Not applicable |
| Clean Core | Level A |
| Known limitations | CAP authorization guide not re-read in this session |
| Verification | Illustrative or pseudocode |

```cds
service ApprovalService @(requires: 'authenticated-user') {
  @restrict: [
    { grant: 'READ',    to: 'Approver', where: 'approver = $user' },
    { grant: 'approve', to: 'Approver' }
  ]
  entity Requisitions as projection on db.Requisitions actions {
    action approve();
  };
}
```

## 10. Explanation of the code

Example 9.1 shows the key principle: the ABAP code names a scenario and service, and the administrator decides where it points and with which credentials. Moving from test to production changes the arrangement, not the code. The error handling wraps technical exceptions so that callers do not leak details. Example 9.2 shows CAP's declarative authorization: authenticated users only, approvers see only their own requisitions and may execute the action.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    DEVR[Developer] -->|defines| CS[Communication scenario]
    ADM[Administrator] -->|creates| SYS[Communication system]
    ADM -->|activates| CA[Communication arrangement]
    CS --> CA
    SYS --> CA
    CA -->|destination + credentials| CODE[ABAP Cloud code]
```

## 12. Best practices

1. Separate duties: developers define scenarios and roles; administrators bind systems, credentials and users.
2. Prefer principal propagation for user-driven calls; minimal technical users for system processes.
3. No URLs, users or passwords in code - use communication arrangements, destinations, bindings.
4. Follow the CAP "do and don't" list for local development (SRC-SEC-019).
5. Rotate credentials and certificates; prefer certificate-based or token-based authentication over passwords.

## 13. Common mistakes

- Using `create_by_url` style destinations with embedded credentials in productive code.
- One technical user with broad authorizations for all integrations.
- Copying service keys into local files and committing them.
- Testing with production data in development subaccounts.

## 14. Anti-patterns

| Anti-pattern | Better |
| --- | --- |
| Shared "integration" user for all apps | One communication user per scenario with minimal roles |
| Authorization only in the UI | Enforce in service layer and backend |

## 15. Performance considerations

Token acquisition and certificate handshakes add latency; reuse clients and tokens where the framework allows, and avoid per-item remote calls.

## 16. Security considerations

The whole module is security; remember that cloud apps are internet-facing by default, so authentication, authorization in the service layer, input validation and output encoding all apply (see [SAP-SEC-CODING-001](02-secure-abap-coding.md)).

## 17. Testing strategies

Use mock users locally (CAP), test role combinations in a test subaccount, and include negative tests for unauthenticated and unauthorized calls in CI (SRC-SEC-019 recommends integration tests for secured endpoints).

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| 401 Unauthorized | Token missing or from the wrong identity tenant; trust configuration |
| 403 Forbidden | Role collection or business role not assigned |
| Outbound call fails in ABAP Cloud | Communication arrangement inactive or wrong system/credentials |
| IAS token request fails | Client certificate (mTLS) required (SRC-SEC-020) |

## 19. Alternatives and trade-offs

| Choice | Trade-off |
| --- | --- |
| IAS vs XSUAA for CAP | IAS recommended for new apps; XSUAA for existing apps; hybrid during migration (SRC-SEC-020) |
| Principal propagation vs technical user | Propagation keeps user-level authorizations but needs trust setup; technical users are simpler but need tight scoping |

## 20. Real-world enterprise scenarios

A purchasing approval app on Cloud Foundry authenticates approvers with IAS federated to the corporate IdP, propagates the approver identity to S/4HANA so release strategy authorizations apply, and uses a separate technical user only for nightly status replication.

## 21. Hands-on exercises

1. In an ABAP environment trial, create a communication scenario with an outbound service and call a public test API.
2. Deploy a CAP sample with IAS and test with two users and different roles.
3. List all technical users in one of your integrations and their authorizations.

## 22. Exercises with reference solutions

**Exercise.** Why should ABAP Cloud code not use a plain-URL destination for a partner API?

*Solution:* URL and credentials would be in code or configuration that developers control and transport; the communication arrangement separates them, lets administrators manage credentials per system, and the URL-based variant is intended only for public services or tests (SRC-SEC-018).

## 23. Interview questions and answers

1. **IAS or XSUAA for a new CAP app?** IAS, per the CAP documentation; XSUAA for existing apps; hybrid mode for migration (SRC-SEC-020).
2. **What is a role collection?** A business-level grouping of application roles assigned to users or groups (SRC-SEC-019).
3. **What is a communication arrangement?** The administrator's activation of a communication scenario for a communication system, holding the technical details and credentials.
4. **What is principal propagation?** Forwarding the business user's identity to the backend so backend authorizations apply.
5. **Where should secrets live?** In bindings, destinations, communication arrangements or SAP Credential Store - never in code or Git.
6. **What does mTLS mean for IAS token requests?** A client certificate is required (SRC-SEC-020).

## 24. Mastery checklist

- [ ] I can explain the identity and authorization services and their roles.
- [ ] I can design communication scenarios and arrangements.
- [ ] I can apply CAP secure defaults.

## 25. Related topics

- [SAP-SEC-AUTH-001](01-authorization-concept.md)
- [SAP-SEC-SECRETS-001](05-secrets-privacy-and-audit-logging.md)
- [SAP-DEVOPS-BTP-CAP-001](../15-DevOps/05-devops-for-btp-and-cap.md)
- [SAP-CLOUD-BTP-ABAP-001](../04-ABAP-Cloud/04-btp-abap-environment.md)
- [SAP-ARCH-EXTENSIONS-001](../01-SAP-Architecture/03-extension-architecture.md)

## 26. Official documentation and references

- SRC-SEC-019 - CAP: Overview of security concepts and architecture
- SRC-SEC-020 - CAP: Authentication
- SRC-SEC-018 - ABAP cheat sheet: Released ABAP Classes (HTTP client, destinations)
- SRC-SEC-014 - ABAP environment authorization tutorial
- SRC-ARCH-010 - SAP Business AI Platform, ABAP environment naming

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | Medium - CAP recommendations verified; ABAP Cloud communication objects described from established practice |
| Verified against | SRC-SEC-019, SRC-SEC-020, SRC-SEC-018 |
| Not verified | `CREATE_BY_COMM_ARRANGEMENT` signature and exception class names in example 9.1; CAP annotation details in example 9.2; current SAP Cloud Identity Services authorization offerings; principal propagation configuration steps. No code was executed. |
