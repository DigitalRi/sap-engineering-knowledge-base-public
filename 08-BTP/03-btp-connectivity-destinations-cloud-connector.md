---
id: SAP-BTP-CONNECTIVITY-001
title: "BTP connectivity: destinations, Cloud Connector and principal propagation"
domain: BTP
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-RUNTIMES-001
related_topics:
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-RUNTIMES-001
  - SAP-BTP-IDENTITY-SECURITY-001
  - SAP-BTP-SERVICES-001
  - SAP-CAP-REMOTE-S4-001
  - SAP-BTP-EXTENSION-DECISION-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-INT-SUITE-001
  - SAP-INT-SECURITY-001
  - SAP-PATTERN-INTEGRATION-001
deployment_models:
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
minimum_release: "Cloud services (continuous delivery); Cloud Connector current 2.x line - check the release notes"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 8
tags: [btp, connectivity, destination-service, connectivity-service, cloud-connector, principal-propagation, x509, oauth2samlbearerassertion, oauth2clientcredentials, oauth2jwtbearer, on-premise, location-id, connectivity-proxy, transparent-proxy, rfc, sap-cloud-sdk, communication-arrangement]
aliases: [BTP destinations, SAP Cloud Connector, SCC, principal propagation, on-premise connectivity, Destination service, Connectivity service]
sources: [SRC-BTP-016, SRC-BTP-017, SRC-BTP-018, SRC-BTP-019, SRC-BTP-020, SRC-BTP-015, SRC-CAP-006, SRC-CAP-008, SRC-CAP-010, SRC-CLOUD-006]
---

# BTP connectivity: destinations, Cloud Connector and principal propagation

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours, plus a Cloud Connector lab (3 hours) |
| Market relevance | Very high - almost every side-by-side project with S/4HANA on-premise or Private Cloud depends on it, and it is where most go-live problems appear |
| Future relevance | High - hybrid landscapes will persist for many years |
| Clean Core relevance | High - side-by-side extensions stay clean only if they call released remote APIs through governed connectivity |
| Products and releases | SAP Destination service, SAP Connectivity service, SAP Cloud Connector, Connectivity Proxy and Transparent Proxy for Kubernetes |
| Deployment models | BTP Cloud Foundry, Kyma, ABAP environment; back ends S/4HANA on-premise and Private Cloud |

## 1. Executive summary

A BTP application that calls another system needs three answers: **where** is
the target, **how** do I authenticate, and **through which network path** do I
reach it. SAP splits these answers across services (SRC-BTP-016):

| Need | Service |
| --- | --- |
| Store target URL, authentication and properties outside the code | **Destination service** |
| Reach systems in a private network (on-premise, private cloud) | **Connectivity service** together with **SAP Cloud Connector** |
| Do the same from Kubernetes workloads | **Connectivity Proxy** and **Transparent Proxy** for Kubernetes |
| Call cloud systems over the internet | Destination service alone (ProxyType Internet) |

The **Cloud Connector** is a small Java application installed in the customer
network. It opens an outbound TLS tunnel to the subaccount, so no inbound
firewall port is needed, and it exposes only the back-end hosts, ports and URL
paths or RFC function modules that an administrator explicitly allows
(SRC-BTP-019).

**Principal propagation** forwards the identity of the logged-on cloud user to
the back end: the Cloud Connector receives the user token through the
Connectivity service, validates it and issues a short-lived X.509 certificate
(or uses Kerberos) that the ABAP back end maps to a user (SRC-BTP-018). Every
authorisation check then runs against the real business user, not a technical
user.

The ABAP environment uses the same infrastructure but configures it through
**communication arrangements** rather than application-level destinations (see
[BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md)).

## 2. Learning objectives

1. Explain the roles of the Destination service, Connectivity service, Cloud
   Connector, Connectivity Proxy and Transparent Proxy.
2. Configure a destination for an S/4HANA OData API, choosing the right
   ProxyType and authentication type.
3. Explain principal propagation end to end and list what must be configured
   in BTP, Cloud Connector and the ABAP back end.
4. Consume a destination from CAP (Node.js and Java) and from the SAP Cloud SDK.
5. Troubleshoot the most common connectivity errors.

## 3. Prerequisites

- [Account model](01-btp-account-model.md) and [Runtimes](02-btp-runtimes-compared.md).
- Basic OAuth 2.0, SAML and X.509 concepts (see
  [Identity and security](04-btp-identity-and-security.md)).
- ABAP side: SICF, SM59, STRUST and user administration (SU01) basics.

## 4. Conceptual explanation

### 4.1 Destinations

A **destination** is a named configuration that holds the target URL, the
authentication method and additional properties. Applications refer to it by
name; administrators can change it without redeploying (SRC-BTP-017). Related
entities managed by the Destination service:

- **Destination fragments**: reusable partial configurations merged into a
  destination at runtime.
- **Certificates**: key stores and trust stores used by destinations.
- **Trust**: the subaccount's signing key pair used for SAML or JWT assertions
  issued by the Destination service.

Destinations can be defined at **subaccount level** (visible to all apps in the
subaccount) or at **service instance level** (visible only to apps bound to that
destination service instance).

Important properties (SRC-BTP-020):

| Property | Meaning |
| --- | --- |
| `Name`, `Type` | Unique name; type HTTP, RFC, LDAP, TCP or MAIL |
| `URL` | Target URL. For on-premise, the **virtual host** exposed by the Cloud Connector |
| `ProxyType` | `Internet`, `OnPremise` or `PrivateLink` |
| `Authentication` | See 4.2 |
| `CloudConnectorLocationId` | Selects one of several Cloud Connectors attached to the same subaccount |
| `URL.headers.<name>`, `URL.queries.<name>` | Headers and query parameters added to each request, for example `sap-client` |

### 4.2 Authentication types (HTTP destinations)

SAP documents a long list; the ones a developer meets most (SRC-BTP-020):

| Type | Typical use | User context |
| --- | --- | --- |
| `NoAuthentication` | Public endpoints, or when the app adds its own headers | None |
| `BasicAuthentication` | Technical user against simple back ends; avoid in production where better options exist | Technical |
| `ClientCertificateAuthentication` | Mutual TLS with a client certificate | Technical |
| `PrincipalPropagation` | On-premise back end via Cloud Connector, user identity forwarded | Business user |
| `OAuth2SAMLBearerAssertion` | Cloud-to-cloud with user propagation, for example S/4HANA Cloud Public Edition or SuccessFactors | Business user |
| `OAuth2ClientCredentials` | Service-to-service with a technical client | Technical |
| `OAuth2UserTokenExchange` | Exchange the user's token for one valid at the target (same identity zone family) | Business user |
| `OAuth2JWTBearer` | Exchange the user's JWT for an access token at the target authorisation server | Business user |
| `OAuth2Password` | Legacy password grant; avoid unless the target requires it | Technical |

> **Recommended practice:** Prefer user propagation (PrincipalPropagation for
> on-premise, SAML bearer or JWT bearer for cloud) for user-facing scenarios so
> that back-end authorisations, audit trails and change documents show the real
> user. Use technical users only for background processing, and document why.

### 4.3 Connectivity service and Cloud Connector

The Connectivity service is the cloud half of the tunnel. Apps bound to it
receive proxy coordinates and use the `ProxyType=OnPremise` destination to route
traffic through the tunnel (SRC-BTP-016). The Cloud Connector is the on-premise
half (SRC-BTP-019):

- Works as a **reverse invoke proxy**: it initiates the connection outward, so the
  company firewall needs no inbound rule.
- Exposes back ends under **virtual host and port** names, hiding the real host
  names.
- **Access control** lists which hosts, protocols (HTTP, HTTPS, RFC, RFC SNC,
  TCP, LDAP) and which URL paths or RFC function modules are allowed.
- Supports **high availability** (master and shadow instance), **audit logging**
  and monitoring.
- One Cloud Connector can serve several subaccounts; one subaccount can use
  several Cloud Connectors, distinguished by **location ID**.
- Communication happens through TLS; the Cloud Connector authenticates to the
  subaccount with a certificate obtained during set-up.

Typical set-up sequence: install, initial configuration (administrator
password, UI certificate), add subaccount, configure access control (system
mapping and resources), then consume from the cloud (SRC-BTP-019).

### 4.4 Principal propagation

```mermaid
sequenceDiagram
  participant B as Browser (business user)
  participant AR as App router / Work Zone
  participant APP as CAP app on BTP
  participant DS as Destination service
  participant CS as Connectivity service
  participant SCC as Cloud Connector
  participant S4 as S/4HANA on-premise (ICM)
  B->>AR: Log on via IdP (SAML/OIDC)
  AR->>APP: Request with user JWT
  APP->>DS: Get destination "S4HANA" (PrincipalPropagation)
  DS-->>APP: URL (virtual host), ProxyType OnPremise
  APP->>CS: HTTP via proxy + user token
  CS->>SCC: Tunnel, user token
  SCC->>SCC: Validate token, create short-lived X.509 cert (subject from user)
  SCC->>S4: HTTPS with client certificate
  S4->>S4: Map certificate to ABAP user (rule-based mapping)
  S4-->>APP: Response, checked with the user's authorisations
```

What has to be configured (SRC-BTP-018):

| Where | What |
| --- | --- |
| BTP subaccount | Trust to the identity provider; destination with `Authentication=PrincipalPropagation` and `ProxyType=OnPremise` |
| Cloud Connector | Trust to the subaccount's identity provider; a CA certificate to sign short-lived certificates; subject pattern (for example `CN=${email}` or `CN=${user_name}`); access control for the back end with principal type X.509 |
| ABAP back end | Trust the Cloud Connector's system certificate and the CA; ICM parameters for certificate forwarding from the Cloud Connector; certificate-to-user mapping (rule-based); SSL client PSE configuration |

> **Technical restriction:** Principal propagation requires that the
> identifier in the cloud token (for example e-mail or user name) can be mapped
> unambiguously to exactly one back-end user. Fix user master data quality before
> go-live.

Cloud-to-cloud user propagation uses OAuth flows instead (SAML bearer, JWT
bearer, token exchange), without a Cloud Connector (SRC-BTP-018).

### 4.5 Kubernetes: Connectivity Proxy and Transparent Proxy

In Kyma and other Kubernetes clusters, the **Connectivity Proxy** provides the
tunnel to Cloud Connectors, and the **Transparent Proxy** lets workloads call
destinations as if they were plain Kubernetes services, so code does not need
destination lookup logic (SRC-BTP-016).

### 4.6 ABAP environment

The ABAP environment uses communication scenarios, communication systems and
communication arrangements. Outbound calls to on-premise systems still travel
through the Cloud Connector; the communication system references the
Cloud Connector location. The configuration is done in Fiori apps of the ABAP
system rather than in BTP destinations from application code. Details are in
[BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md)
(SAP-CLOUD-BTP-ABAP-001).

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph BTP["BTP subaccount"]
    APP["App (CAP / Cloud SDK)"]
    DS["Destination service"]
    CS["Connectivity service"]
  end
  subgraph CORP["Corporate network"]
    SCC["Cloud Connector<br/>(location ID: DC1)"]
    S4["S/4HANA<br/>virtual host s4-api:443"]
    ECC["ECC (RFC)<br/>virtual host ecc-rfc:sapgw00"]
  end
  APP -->|"1. read destination"| DS
  APP -->|"2. HTTP via proxy"| CS
  SCC ==>|"outbound TLS tunnel<br/>(established by SCC)"| CS
  SCC -->|"3. allowed paths only"| S4
  SCC -->|"allowed function modules"| ECC
```

Behaviour worth knowing:

- Destination lookups are usually **cached** by client libraries; changes in the
  cockpit can take effect only after the cache expires or the app restarts.
  CAP exposes `destinationOptions` such as `useCache` and
  `selectionStrategy` for the SAP Cloud SDK lookup (SRC-CAP-008).
- **Subscriber vs provider destinations** in multitenant apps: the
  `selectionStrategy` decides whether the destination is looked up in the
  consumer (subscriber) subaccount or the provider subaccount.
- **RFC** destinations through the Cloud Connector are supported, but most
  modern side-by-side apps use OData or SOAP.

## 6. Business use cases

| Scenario | Connectivity pattern |
| --- | --- |
| Supplier portal on BTP reads purchase orders from S/4HANA on-premise | Destination, ProxyType OnPremise, principal propagation for buyers; technical user for supplier-facing reads if suppliers are not S/4 users |
| Store app writes stock corrections to S/4HANA Retail | Principal propagation so that change documents show store users |
| Nightly reconciliation job | OAuth2ClientCredentials or BasicAuthentication with technical user, scheduled job |
| Call S/4HANA Cloud Public Edition API | OAuth2SAMLBearerAssertion or communication arrangement-based technical user |
| IBP integration | Usually through SAP Integration Suite / Cloud Integration rather than app-level destinations |

## 7. Technical use cases

- Expose only `/sap/opu/odata/sap/API_PURCHASEORDER_PROCESS_SRV` (example path)
  in Cloud Connector instead of `/` for the whole host.
- Add `sap-client` with a `URL.headers.sap-client` or `URL.queries.sap-client`
  property instead of hard-coding it.
- Use location IDs to route DEV and PRD destinations to different Cloud
  Connectors in different network zones.

## 8. Step-by-step implementation

End-to-end set-up for a CAP app on Cloud Foundry calling an S/4HANA
on-premise OData API with principal propagation:

1. **Cloud Connector**: install on a dedicated host in the network zone that can
   reach S/4HANA; configure HA for production.
2. **Connect** the Cloud Connector to the subaccount (subaccount ID, region,
   administrator user); optionally set a location ID.
3. **Access control**: add a system mapping (back-end type ABAP, protocol HTTPS,
   internal host, virtual host and port, principal type X.509 certificate), then
   add resources (URL path prefixes) for the APIs you need.
4. **Principal propagation**: in the Cloud Connector, configure trust and the
   CA certificate, and choose the subject pattern.
5. **ABAP back end**: import certificates (STRUST), set ICM parameters for
   trusted reverse proxy and certificate forwarding, define rule-based
   certificate mapping, activate the OData service (for released APIs it is
   usually available but check SICF / service activation).
6. **Destination** in the BTP subaccount (see Example 1).
7. **Bind** the app to destination, connectivity and XSUAA (or IAS) service
   instances.
8. **Code**: configure CAP to use the destination (Example 2).
9. **Test** with a business user whose back-end authorisations you know; check
   the Cloud Connector audit log and the back-end security log.

## 9. Code examples

### Example 1: destination for S/4HANA on-premise (JSON export format)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Destination service |
| Target release | Cloud service, current |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY, back end S4HANA_ON_PREMISE |
| Required objects | Cloud Connector connected to the subaccount with virtual host `s4-api` port 443 and location ID `DC1`; principal propagation configured |
| Required released APIs | The S/4HANA API you call, for example API_BUSINESS_PARTNER (released OData API) |
| Clean Core | Level A (calls a released remote API) |
| Known limitations | Property names follow SAP documentation; the client value and path are examples |
| Verification | Documentation-verified but unexecuted |

```json
{
  "Name": "S4HANA",
  "Type": "HTTP",
  "URL": "https://s4-api:443",
  "ProxyType": "OnPremise",
  "Authentication": "PrincipalPropagation",
  "CloudConnectorLocationId": "DC1",
  "URL.headers.sap-client": "100",
  "Description": "S/4HANA on-premise via Cloud Connector, user propagated"
}
```

### Example 2: CAP Node.js configuration using the destination

| Attribute | Value |
| --- | --- |
| SAP product | CAP Node.js (@sap/cds) with SAP Cloud SDK connectivity |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | Imported model `srv/external/API_BUSINESS_PARTNER.cds` (via `cds import`); destination `S4HANA`; bindings to destination, connectivity and xsuaa |
| Required released APIs | API_BUSINESS_PARTNER (OData V2) |
| Clean Core | Level A |
| Known limitations | Configuration keys follow the capire "Consuming Services" guide; check them against your CAP version |
| Verification | Documentation-verified but unexecuted |

```json
{
  "cds": {
    "requires": {
      "API_BUSINESS_PARTNER": {
        "kind": "odata-v2",
        "model": "srv/external/API_BUSINESS_PARTNER",
        "[production]": {
          "credentials": {
            "destination": "S4HANA",
            "path": "/sap/opu/odata/sap/API_BUSINESS_PARTNER"
          }
        }
      }
    }
  }
}
```

### Example 3: SAP Cloud SDK for JavaScript, explicit call

| Attribute | Value |
| --- | --- |
| SAP product | SAP Cloud SDK for JavaScript (@sap-cloud-sdk/http-client) |
| Target release | 4.x (4.10.0 observed on npm 2026-12-15) |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | Destination `S4HANA`; bound destination and connectivity services; incoming user JWT |
| Required released APIs | API_BUSINESS_PARTNER |
| Clean Core | Level A |
| Known limitations | Error handling and CSRF handling simplified; prefer CAP remote services when you use CAP |
| Verification | Illustrative or pseudocode |

```javascript
const { executeHttpRequest } = require('@sap-cloud-sdk/http-client');

async function readSuppliers(userJwt) {
  const response = await executeHttpRequest(
    { destinationName: 'S4HANA', jwt: userJwt },   // user token enables principal propagation
    {
      method: 'GET',
      url: "/sap/opu/odata/sap/API_BUSINESS_PARTNER/A_Supplier?$top=10&$format=json"
    }
  );
  return response.data;
}
module.exports = { readSuppliers };
```

## 10. Explanation of the code

- The destination's `URL` uses the **virtual** host from the Cloud Connector, not
  the real S/4HANA host name.
- `ProxyType: OnPremise` tells the client library to route through the
  Connectivity service.
- In Example 2, the `[production]` profile makes CAP use the destination only in
  production; locally, CAP can mock the remote service or use hybrid bindings
  (`cds bind`) (SRC-CAP-008).
- In Example 3, passing the **user JWT** is what enables principal propagation;
  without it the SDK cannot forward the user.

## 11. Diagrams

Choosing the authentication type (expert judgment):

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Outbound call from BTP app] --> B{Target in private network?}
  B -->|Yes| C{Act as the business user?}
  C -->|Yes| PP[PrincipalPropagation + Cloud Connector]
  C -->|No| TU[BasicAuthentication or ClientCertificate<br/>with technical user, via Cloud Connector]
  B -->|No, cloud| D{Act as the business user?}
  D -->|Yes| SB[OAuth2SAMLBearerAssertion /<br/>OAuth2JWTBearer / token exchange]
  D -->|No| CC[OAuth2ClientCredentials]
```

## 12. Best practices

- Expose the **narrowest URL paths** in Cloud Connector access control; never
  expose `/` of a production S/4HANA.
- Use **principal propagation** for dialogue scenarios.
- Keep **one destination name** across stages; only the content differs per
  subaccount. Code stays identical from DEV to PRD.
- Use **location IDs** when several Cloud Connectors exist.
- Run the Cloud Connector in **HA mode** for production and monitor it.
- Keep Cloud Connector **up to date**; read its release notes.
- Do not store passwords in code or `package.json`; use destinations or the
  Credential Store (see [Core services](05-btp-core-developer-services.md)).

## 13. Common mistakes

| Mistake | Symptom | Fix |
| --- | --- | --- |
| Using the real host instead of the virtual host | 404/503 from Cloud Connector, "host not found" | Use virtual host and port from system mapping |
| Path not allowed in access control | 403 "Access denied to system" in Cloud Connector log | Add resource path prefix |
| Missing connectivity binding | Request goes to internet, times out | Bind connectivity service |
| Location ID mismatch | Tunnel not found | Align `CloudConnectorLocationId` with Cloud Connector setting |
| No user token passed | Principal propagation fails, anonymous call | Forward the JWT (CAP does it for remote services in user context) |
| Certificate mapping missing in back end | 401 from S/4HANA | Configure rule-based certificate mapping |

## 14. Anti-patterns

- **One technical "super user" for all cloud apps** in the back end: no
  traceability, excessive authorisations.
- **Exposing the whole back end** "for now" in Cloud Connector.
- **Hard-coding URLs and clients** in application code.
- **Bypassing the Cloud Connector** with an internet-facing reverse proxy to
  S/4HANA without a security review.

## 15. Performance considerations

- Each call through the tunnel adds network latency; batch OData requests where
  the API supports `$batch`, and use `$select` to reduce payloads.
- Cache destination lookups (client libraries do this by default) and
  reference data in the app.
- Size the Cloud Connector host for peak concurrent connections; monitor it in
  the Cloud Connector UI.
- Prefer events (see [Core services](05-btp-core-developer-services.md)) over
  polling S/4HANA for changes.

## 16. Security considerations

- The Cloud Connector is a security-relevant component: restrict administrator
  access, enable audit logging, protect the host and patch it.
- Principal propagation needs a correct **trust chain**; review it with the
  security team, including certificate lifetimes and renewal.
- Short-lived certificates reduce risk compared to long-lived technical
  passwords.
- In multitenant apps, ensure tenant isolation: subscriber destinations must
  never be visible to other tenants.
- See [Identity and security](04-btp-identity-and-security.md) for token
  handling.

## 17. Testing strategies

- **Locally:** mock the remote service (CAP does this automatically when no
  credentials are configured) and test business logic (SRC-CAP-008).
- **Hybrid:** run the app locally but bound to real BTP destination and
  connectivity instances with `cds bind` and `cds watch --profile hybrid`. For
  on-premise targets, this needs extra set-up because the tunnel only exists in
  the cloud; SAP documents options in the capire guide.
- **In BTP:** deploy to a TEST subaccount and test with real users; verify the
  Cloud Connector audit log and the back-end user recorded in change documents.

## 18. Debugging and troubleshooting

| Step | Tool |
| --- | --- |
| 1. Check destination | Cockpit "Check Connection" for the destination |
| 2. Check tunnel | Cloud Connector UI: subaccount connected, location ID |
| 3. Check access control | Cloud Connector log "access denied" messages |
| 4. Check back end | ICM trace (SMICM), security audit log, certificate mapping, SU53 for authorisation failures |
| 5. Check app | `cf logs` (CF) or pod logs (Kyma), CAP debug logging for remote calls (`DEBUG=remote` in Node.js) |

> **Unverified:** The exact name of CAP's debug logger for remote calls may
> differ between versions; check the capire logging documentation.

## 19. Alternatives and trade-offs

| Option | Use when | Trade-off |
| --- | --- | --- |
| Cloud Connector + Connectivity service | Default for on-premise and private cloud | Extra component to operate |
| SAP Private Link service (ProxyType PrivateLink) | Back end runs on a supported hyperscaler with private networking | Provider-specific set-up |
| SAP Integration Suite as middle layer | Mapping, orchestration, many systems, B2B | More latency and licence; central governance |
| Events instead of synchronous calls | Back end publishes changes | Eventual consistency; event infrastructure needed |
| Communication arrangements (ABAP environment) | RAP apps on BTP ABAP | Only inside the ABAP environment |

## 20. Real-world enterprise scenarios

1. **Supplier commitment portal (Procurement).** CAP app on CF reads purchase
   order items through a released OData API. Buyers use principal propagation;
   supplier users are IAS users without S/4HANA accounts, so supplier-facing
   reads use a separate destination with a technical user that has read-only
   authorisations restricted to the purchasing organisation. Both destinations
   are documented and reviewed.
2. **Retail returns app.** Store staff post returns; principal propagation lets
   S/4HANA change documents record the store user. The Cloud Connector exposes
   only two API paths.
3. **Migration from a VPN-based integration.** A legacy cloud app reached the
   ERP through a site-to-site VPN. Moving to Cloud Connector removed the inbound
   firewall rule and added per-path access control.

## 21. Hands-on exercises

1. Install the Cloud Connector on a local machine (developer use only), connect
   it to a trial subaccount, and expose a public test HTTP service on your
   machine through a virtual host.
2. Create a destination with ProxyType OnPremise and use "Check Connection".
3. In a CAP project, import an EDMX for a released S/4HANA API from the SAP
   Business Accelerator Hub and configure the destination as in Example 2.

## 22. Exercises with reference solutions

**Exercise A.** A CAP app gets HTTP 403 from the Cloud Connector when calling
`/sap/opu/odata/sap/API_BUSINESS_PARTNER/A_Supplier`. The system mapping exists.
What is the most likely cause?

*Solution:* The resource path is not allowed in access control, or it was added
with "exact path" instead of "path and all sub-paths". Add
`/sap/opu/odata/sap/API_BUSINESS_PARTNER` with sub-paths allowed.

**Exercise B.** Users complain that changes made in the BTP app appear in
S/4HANA under a technical user. What must change?

*Solution:* Switch the destination to `PrincipalPropagation`, configure the
Cloud Connector for principal propagation (trust, CA, subject pattern, principal
type X.509 in the system mapping) and the back end (certificate trust, ICM
forwarding, certificate-to-user mapping). Make sure the app forwards the user
token.

**Exercise C.** Why does the destination URL not contain the S/4HANA host name?

*Solution:* The Cloud Connector maps a virtual host to the internal host. The
cloud only knows the virtual host, which hides internal network topology.

## 23. Interview questions and answers

1. **What does the Destination service do?** Stores target URLs, authentication
   and properties centrally so applications refer to targets by name
   (SRC-BTP-017).
2. **Why is the Cloud Connector needed?** To reach systems in a private network
   without opening inbound firewall ports; it builds an outbound tunnel and
   enforces access control (SRC-BTP-019).
3. **What is a virtual host?** The name under which the Cloud Connector exposes
   an internal system to the cloud.
4. **What is principal propagation?** Forwarding the cloud user's identity to the
   back end, typically via a short-lived X.509 certificate issued by the Cloud
   Connector (SRC-BTP-018).
5. **Which authentication type for cloud-to-cloud user propagation?**
   OAuth2SAMLBearerAssertion, OAuth2JWTBearer or token exchange, depending on the
   target (SRC-BTP-020).
6. **What is a location ID?** An identifier to select a specific Cloud Connector
   when several are connected to one subaccount.
7. **How do Kyma workloads reach on-premise systems?** Connectivity Proxy plus
   Cloud Connector; Transparent Proxy for transparent destination use
   (SRC-BTP-016).
8. **How does the ABAP environment configure outbound calls?** Communication
   scenarios, systems and arrangements; on-premise targets still go through the
   Cloud Connector.
9. **Where would you look first when a call fails?** Destination check in the
   cockpit, then Cloud Connector logs, then back-end ICM and security logs.
10. **Why avoid BasicAuthentication with a shared technical user?** No user
    traceability, broad authorisations, password rotation burden.
11. **What is a destination fragment?** A reusable partial destination
    configuration merged at runtime (SRC-BTP-017).
12. **Does CAP need custom code to call a remote S/4HANA API?** No for standard
    CRUD: configure the remote service with a destination and use
    `cds.connect.to`; CAP uses the SAP Cloud SDK connectivity under the hood
    (SRC-CAP-008).

## 24. Mastery checklist

- [ ] I can draw the connectivity components and the tunnel direction.
- [ ] I can choose an authentication type for a scenario.
- [ ] I can list the principal propagation configuration in all three places.
- [ ] I can configure a CAP remote service with a destination.
- [ ] I can troubleshoot a failing call step by step.

## 25. Related topics

- [Account model](01-btp-account-model.md) (SAP-BTP-ACCOUNT-MODEL-001)
- [Runtimes compared](02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [Identity and security](04-btp-identity-and-security.md) (SAP-BTP-IDENTITY-SECURITY-001)
- [Core developer services](05-btp-core-developer-services.md) (SAP-BTP-SERVICES-001)
- [Consuming S/4HANA APIs from CAP](../09-CAP-Fullstack/04-cap-consuming-s4hana-apis.md) (SAP-CAP-REMOTE-S4-001)
- [BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md) (SAP-CLOUD-BTP-ABAP-001)
- [Landscape overview](../01-SAP-Architecture/04-landscape-overview.md) (SAP-ARCH-LANDSCAPE-001)

## 26. Official documentation and references

- SRC-BTP-016 What is SAP Connectivity; SRC-BTP-017 Managing destinations,
  fragments, certificates and trust; SRC-BTP-018 Principal propagation;
  SRC-BTP-019 Cloud Connector; SRC-BTP-020 HTTP destinations and
  authentication types.
- SRC-CAP-006 Outbound authentication; SRC-CAP-008 Consuming services;
  SRC-CAP-010 Deploy to Cloud Foundry.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for concepts and authentication types; Medium for the ABAP
  back-end configuration steps (summarised, not walked through on a system).
- Verified against: SRC-BTP-016 to SRC-BTP-020, SRC-CAP-008.
- Not verified: exact CAP debug logger name; Cloud Connector UI labels in the
  current version; `A_Supplier` entity set name used in Example 3 (taken from
  general knowledge of API_BUSINESS_PARTNER - check the API on the SAP Business
  Accelerator Hub).
