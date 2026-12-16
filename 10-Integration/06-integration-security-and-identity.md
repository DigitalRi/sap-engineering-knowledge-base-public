---
id: SAP-INT-SECURITY-001
title: "Integration security and identity: OAuth 2.0, OpenID Connect, JWT, mutual TLS, principal propagation, technical vs business users"
domain: INT
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-INT-OVERVIEW-001
  - SAP-INT-API-CONSUMPTION-001
related_topics:
  - SAP-INT-OVERVIEW-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-INT-SUITE-001
  - SAP-INT-EVENTS-001
  - SAP-INT-PATTERNS-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-BTP-IDENTITY-SECURITY-001
  - SAP-AI-GOVERNANCE-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
  - ECC
minimum_release: "Standards-based; ABAP-side features depend on SAP_BASIS release (verify OAuth 2.0 server and SAML bearer support per release)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 8
tags: [oauth2, openid-connect, jwt, mtls, x509, principal-propagation, saml-bearer, technical-user, communication-user, communication-arrangement, cloud-connector, certificate-mapping, api-security]
aliases: [OAuth 2.0, OIDC, JWT, mutual TLS, client certificate, principal propagation, communication user, technical user vs business user, STRUST, CERTRULE]
sources: [SRC-INT-003, SRC-INT-006, SRC-INT-015, SRC-INT-016, SRC-INT-009]
---

# Integration security and identity

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours |
| Market relevance | High - security design is part of every integration architecture review |
| Future relevance | High - certificates and token-based auth replace passwords; AI agents add new identity questions |
| Clean Core relevance | Not applicable (configuration), but communication management is the Level A way to configure it |
| Deployment models | All |

> **Scope note:** BTP destinations, Cloud Connector setup and principal propagation configuration on BTP are
> covered in [BTP connectivity](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md)
> (SAP-BTP-CONNECTIVITY-001); XSUAA and IAS in [BTP identity](../08-BTP/04-btp-identity-and-security.md)
> (SAP-BTP-IDENTITY-SECURITY-001). This module focuses on integration-level decisions.

## 1. Executive summary

Every interface answers two questions: **who is calling** (authentication) and **on whose behalf**
(identity propagation). The options:

| Pattern | Identity seen by the receiver | Typical mechanism | Use when |
| --- | --- | --- | --- |
| **Technical user** | A system or communication user | Basic auth, X.509 client certificate, OAuth 2.0 client credentials | System-to-system processes, batch, events |
| **Business user (principal propagation)** | The real end user | OAuth 2.0 SAML bearer assertion, Cloud Connector short-lived X.509 certificates, JWT exchange | Receiver must apply the user's authorizations and audit the user |
| **Delegated consent** | User via a client app | OAuth 2.0 authorization code (with PKCE) | Third-party apps acting for a user |

The standards behind them: OAuth 2.0 (RFC 6749) for delegated authorization, JSON Web Tokens (RFC 7519) as
the token format, OpenID Connect Core 1.0 for authentication on top of OAuth 2.0, and OAuth 2.0 mutual TLS
(RFC 8705) for certificate-bound clients and tokens (SRC-INT-016).

In ABAP Cloud the **communication scenario** declares the allowed methods (for example basic, X.509 and OAuth
2.0 SAML bearer for an outbound service, SRC-INT-003); the **communication arrangement** selects one. Inbound,
the **communication user** of the arrangement is the technical identity (SRC-INT-006).

## 2. Learning objectives

1. Choose between technical users and principal propagation, and justify the choice.
2. Explain OAuth 2.0 grant types used in SAP integration and what a JWT contains.
3. Explain mutual TLS and certificate-based authentication with ABAP systems.
4. Describe the principal propagation chain from a BTP application to S/4HANA on-premise.
5. Configure secure inbound and outbound communication in ABAP Cloud conceptually.

## 3. Prerequisites

- [ABAP Cloud API consumption](03-abap-cloud-api-consumption.md) (SAP-INT-API-CONSUMPTION-001).
- Basic TLS and certificate knowledge.

## 4. Conceptual explanation

### 4.1 OAuth 2.0 grant types in SAP integrations

| Grant | Flow | SAP usage |
| --- | --- | --- |
| **Client credentials** | Client authenticates with id and secret or certificate, receives a token for itself | Cloud Integration, API Management, Event Mesh clients, system-to-system |
| **Authorization code** (+ PKCE) | User logs in at the authorization server and consents; client exchanges code for token | Fiori/BTP apps, third-party apps |
| **SAML 2.0 bearer assertion** (RFC 7522) | Client presents a signed SAML assertion about the user, receives a token for that user | Principal propagation into ABAP systems and S/4HANA Cloud |
| **JWT bearer** (RFC 7523) | Client presents a JWT about the user | Token exchange scenarios on BTP (verify per service) |
| **Refresh token** | Renew access without new login | Long-running sessions |

### 4.2 JSON Web Token

A JWT has header, payload (claims such as `iss`, `sub`, `aud`, `exp`, `scope`) and signature. Receivers must
validate the signature against the issuer's keys, the audience, the expiry and the scopes (RFC 7519). Never
accept unsigned tokens or tokens for another audience.

### 4.3 OpenID Connect

OIDC adds an **ID token** (a JWT about the authenticated user) and a user info endpoint to OAuth 2.0. SAP Cloud
Identity Services - Identity Authentication (IAS) acts as an OIDC provider for BTP applications (see
SAP-BTP-IDENTITY-SECURITY-001).

### 4.4 Mutual TLS and X.509

In mutual TLS both sides present certificates. For ABAP systems:

- Import the partner's CA certificate into the right PSE (transaction **STRUST**).
- Map the client certificate to a user with rule-based mapping (transaction **CERTRULE**) when parameter
  `login/certificate_mapping_rulebased = 1` is set (SRC-INT-015).
- Require client certificates in the ICM (`icm/HTTPS/verify_client`, or `VCLIENT` in the HTTPS port
  definition) (SRC-INT-015).

RFC 8705 also defines **certificate-bound access tokens**: a stolen token is useless without the private key
(SRC-INT-016).

### 4.5 Principal propagation to on-premise via Cloud Connector

The chain documented in an SAP Community guide (SRC-INT-015):

1. BTP application holds the user's JWT.
2. The destination uses authentication type **PrincipalPropagation**.
3. Cloud Connector creates a **short-lived X.509 certificate** for the user, signed by its CA, and sends it in
   an HTTP header to the backend.
4. The backend trusts the Cloud Connector as reverse proxy (`icm/trusted_reverse_proxy_0` with subject and
   issuer), imports its CA in STRUST, and maps the certificate subject to a user with CERTRULE.
5. ICM is restarted (SMICM) after parameter changes.

> **Recommended practice:** Use principal propagation when the receiving system must enforce the user's own
> authorizations or legal audit requires the real user. Use technical users for events, batch, and
> integration flows that act on behalf of the company, not of a person.

### 4.6 Communication management and users in ABAP Cloud

| Object | Security role |
| --- | --- |
| Communication scenario | Declares allowed authentication methods per service |
| Communication system | Holds the remote endpoint, certificates, outbound users and inbound users |
| Communication user | Technical user for inbound calls; gets exactly the authorizations of the scenario |
| Communication arrangement | Activates the scenario for a system with one chosen method |

### 4.7 API keys

API keys (for example in API Management or the Business Accelerator Hub sandbox) **identify** an application
for quota and analytics. They are not strong authentication on their own; combine them with OAuth.

## 5. Internal working and architecture

```mermaid
sequenceDiagram
  participant U as User (browser)
  participant IAS as Identity provider (IAS / corporate IdP)
  participant APP as BTP app
  participant DS as Destination service
  participant CC as Cloud Connector
  participant S4 as S/4HANA on-premise
  U->>IAS: login (OIDC / SAML)
  IAS-->>APP: user JWT
  APP->>DS: get destination (PrincipalPropagation) with user JWT
  DS-->>APP: connection info
  APP->>CC: request + user token through connectivity proxy
  CC->>CC: issue short-lived X.509 for user
  CC->>S4: HTTPS with user certificate (trusted reverse proxy)
  S4->>S4: CERTRULE maps subject -> user, checks authorizations
  S4-->>U: response through the chain
```

## 6. Business use cases

- **Purchasing approvals from a BTP app:** approvals must be recorded under the approver's own user -> principal
  propagation.
- **Nightly price import from a pricing engine:** technical user with client certificate.
- **Supplier portal API:** partners authenticate with OAuth client credentials via API Management; partner id
  claim limits data to that supplier.
- **Retail store app:** store manager's plant authorizations must apply -> principal propagation.

## 7. Technical use cases

- Rotating from basic authentication to certificates for all communication arrangements.
- Exposing a RAP API to Integration Suite with OAuth client credentials.
- Validating JWTs in a CAP service that calls S/4HANA.

## 8. Step-by-step implementation (ABAP Cloud inbound, OAuth or certificate)

1. Developer: inbound scenario lists the service; publish.
2. Administrator: create a communication user (or upload the caller's certificate) and a communication system
   for the caller.
3. Create the communication arrangement; note the service URL and token endpoint where OAuth is offered.
4. Caller: configure client credentials or certificate; test with a minimal call.
5. Document owner, certificate expiry date and rotation procedure.

## 9. Code examples

### 9.1 Decoded JWT payload (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | Any OAuth-based integration (BTP, API Management) |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | None |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Claim names vary by issuer (XSUAA versus IAS); values invented |
| Verification | Illustrative or pseudocode |

```json
{
  "iss": "https://example-tenant.authentication.eu10.hana.ondemand.com/oauth/token",
  "sub": "sb-partner-orders!t1234",
  "aud": ["partner-orders"],
  "scope": ["partner-orders.read"],
  "client_id": "sb-partner-orders!t1234",
  "grant_type": "client_credentials",
  "iat": 1765790000,
  "exp": 1765793600
}
```

### 9.2 Security decision record (template)

| Attribute | Value |
| --- | --- |
| SAP product | Any |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | All |
| Required objects | None |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Team template |
| Verification | Illustrative or pseudocode |

```markdown
Interface: INT-0042 Store app -> S/4HANA stock correction API
Identity: business user (principal propagation)
Reason: S/4HANA must apply plant authorizations; audit requires the store manager's user
Mechanism: BTP destination PrincipalPropagation -> Cloud Connector -> X.509 -> CERTRULE
Fallback: none (no technical user fallback, to avoid privilege escalation)
Certificates: Cloud Connector CA, expiry tracked in certificate register, rotation 30 days before expiry
Logging: S/4HANA change documents show the real user; Cloud Connector audit log enabled
Review: security architect, 2026-12-15
```

## 10. Explanation of the code

- **9.1** shows what a receiver must check: issuer, audience, expiry, scope. A client credentials token has no
  end user; `sub` is the client.
- **9.2** makes identity decisions explicit, including the forbidden fallback that would otherwise creep in
  ("if propagation fails, use the technical user").

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[New interface] --> B{Must receiver enforce<br/>the end user's authorizations or audit?}
  B -- yes --> C{Caller has a user session?}
  C -- yes --> D[Principal propagation<br/>SAML bearer / Cloud Connector X.509]
  C -- no --> E[Redesign: approval in the receiving system or user-triggered call]
  B -- no --> F{Partner or internal system?}
  F -- partner --> G[OAuth client credentials via API Management<br/>+ mTLS where possible]
  F -- internal --> H[X.509 client certificate or OAuth client credentials<br/>basic auth only as legacy exception]
```

## 12. Best practices

1. Prefer **certificates or OAuth** over basic authentication; set rotation dates.
2. **One technical user per integration**, never shared.
3. Grant scopes and authorizations per scenario only.
4. Keep tokens short-lived; use certificate-bound tokens where available.
5. Log identity, correlation id and outcome; never log tokens or secrets.
6. Track certificate expiry centrally (Cloud ALM, monitoring tools or a register).

## 13. Common mistakes

| Mistake | Fix |
| --- | --- |
| Shared "INTEGRATION" user for all interfaces | One user per integration |
| Technical user with SAP_ALL-like roles | Scenario-based roles only |
| Not validating JWT audience | Validate `aud`, `iss`, `exp`, signature |
| Certificate expiry discovered in production | Expiry monitoring and alerts |
| Principal propagation without user mapping maintenance | Automated mapping rules (CERTRULE), user provisioning |

## 14. Anti-patterns

- **Silent fallback** from user propagation to a powerful technical user.
- **Passwords in iFlow scripts or code.**
- **One OAuth client for many partners** - makes revocation and auditing impossible.

## 15. Performance considerations

- Cache tokens until shortly before expiry (runtimes such as communication management and Cloud Integration do
  this); avoid a token request per message.
- TLS handshakes cost time; reuse connections.

## 16. Security considerations

This entire module is a security topic. Additional points: segregate duties between developers (scenarios) and
administrators (arrangements, users); review the SAP API Policy so that agent or third-party access uses only
published APIs (SRC-INT-009); treat AI agents as distinct identities with least privilege (SAP-AI-GOVERNANCE-001).

## 17. Testing strategies

- Negative tests: expired token, wrong audience, missing scope, revoked certificate.
- Verify that the receiving system shows the correct user in change documents for propagated calls.
- Penetration tests for exposed APIs.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| 401 with certificate auth | STRUST trust, CERTRULE mapping, ICM `verify_client` |
| Principal propagation user not found | Certificate subject pattern versus CERTRULE rule; user exists |
| 403 with OAuth | Missing scope or role in the receiving system |
| Works in test, fails in production | Different PSE, missing CA, different IdP trust |

## 19. Alternatives and trade-offs

| Option | Strength | Weakness |
| --- | --- | --- |
| Basic auth | Simple | Weakest; passwords rotate manually |
| X.509 | Strong, no shared secret | Certificate lifecycle work |
| OAuth client credentials | Standard, scopes, revocation | Needs authorization server and token handling |
| Principal propagation | Real user, real authorizations | Complex setup, user mapping |

## 20. Real-world enterprise scenarios

**Retail store operations.** Store apps on BTP use principal propagation into S/4HANA on-premise so that store
managers see only their plants. Event-driven replenishment flows use technical users with certificates. A
quarterly review removed three shared integration users.

**Partner API.** Each supplier has its own OAuth client in API Management; the supplier number is a claim used
to filter data in the RAP API.

## 21. Hands-on exercises

1. Decode a JWT from a trial BTP application and identify issuer, audience and scopes.
2. Draw the principal propagation chain for your own landscape and list every certificate involved.
3. Write security decision records (9.2) for three interfaces.

## 22. Exercises with reference solutions

**Exercise A.** An iFlow posts goods receipts in S/4HANA for a warehouse provider. Technical or business user?
*Solution:* Technical user per integration with certificate or OAuth; the warehouse provider is not an S/4HANA
user, and the posting is a company process.

**Exercise B.** A BTP approval app must post purchase order approvals. Which identity?
*Solution:* Principal propagation so that the approval is recorded with the approver's user and authorization
checks apply.

## 23. Interview questions and answers

1. **Technical vs business user?** Technical identifies a system; business user identifies the person whose
   authorizations and audit trail apply.
2. **What is principal propagation?** Forwarding the end user's identity across systems so the receiver logs on
   as that user.
3. **Which OAuth grant for system-to-system?** Client credentials.
4. **What does SAML bearer assertion grant do?** Exchanges a signed SAML assertion about a user for an OAuth
   token for that user.
5. **What must you validate in a JWT?** Signature, issuer, audience, expiry, scopes.
6. **What is mTLS?** TLS where both sides present certificates.
7. **What do STRUST and CERTRULE do?** Manage trust (PSEs, certificates) and map certificates to users.
8. **What is a communication user?** The inbound technical user of a communication arrangement in ABAP Cloud
   systems.
9. **Why are API keys not enough?** They identify an application but are easily leaked and not bound to a user
   or certificate.
10. **What is RFC 8705 about?** OAuth client authentication with mutual TLS and certificate-bound tokens.

## 24. Mastery checklist

- [ ] I can choose and justify identity propagation per interface.
- [ ] I can explain OAuth grants, JWT validation and mTLS.
- [ ] I can trace a principal propagation failure.

## 25. Related topics

- [BTP connectivity](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [BTP identity and security](../08-BTP/04-btp-identity-and-security.md) (SAP-BTP-IDENTITY-SECURITY-001)
- [ABAP Cloud API consumption](03-abap-cloud-api-consumption.md) (SAP-INT-API-CONSUMPTION-001)

## 26. Official documentation and references

- SAP Developers tutorials on communication scenarios (SRC-INT-003, SRC-INT-006).
- Principal propagation guide (SRC-INT-015, SAP Community, 2021; verify against current documentation).
- RFC 8705 (SRC-INT-016); RFC 6749, RFC 7519, OIDC Core 1.0 are referenced as standards and were not
  registered as separate sources.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for standards; medium for SAP configuration specifics (community source from 2021).
- Not verified: JWT bearer support per BTP service; current claim names in IAS tokens; OAuth 2.0 server
  options in on-premise ABAP per release; certificate-bound token support in SAP services.
