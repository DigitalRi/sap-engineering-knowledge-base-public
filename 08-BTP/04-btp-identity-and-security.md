---
id: SAP-BTP-IDENTITY-SECURITY-001
title: "BTP identity and security: Cloud Identity Services, XSUAA vs IAS, role collections"
domain: BTP
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-BTP-ACCOUNT-MODEL-001
related_topics:
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-BTP-SERVICES-001
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-HANA-SERVICE-001
  - SAP-CDS-DCL-001
  - SAP-INT-SECURITY-001
deployment_models:
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Cloud services (continuous delivery); CAP 10.x for the CAP examples"
clean_core_status: not_applicable
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 6
tags: [btp, security, identity, sap-cloud-identity-services, identity-authentication, ias, identity-provisioning, xsuaa, authorization-and-trust-management, ams, role-collection, role-template, scope, xs-security-json, app-router, oauth2, oidc, saml, jwt, cap-authorization]
aliases: [XSUAA vs IAS, SAP Cloud Identity Services, BTP role collections, xs-security.json, Authorization Management Service, BTP authentication]
sources: [SRC-BTP-013, SRC-BTP-014, SRC-BTP-015, SRC-BTP-021, SRC-CAP-004, SRC-CAP-005, SRC-CAP-006, SRC-BTP-001, SRC-CAP-013, SRC-CAP-015]
---

# BTP identity and security: Cloud Identity Services, XSUAA vs IAS, role collections

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 6 hours |
| Market relevance | High - security design is mandatory in every project and a frequent interview topic |
| Future relevance | High - SAP is moving new development toward SAP Cloud Identity Services; XSUAA remains for existing apps |
| Clean Core relevance | Indirect |
| Products and releases | SAP Cloud Identity Services (Identity Authentication, Identity Provisioning, Identity Directory, Authorization Management Service), SAP Authorization and Trust Management service (XSUAA) |
| Deployment models | BTP Cloud Foundry, Kyma, ABAP environment |

## 1. Executive summary

Two families of identity services matter for BTP developers (SRC-BTP-013):

- **SAP Cloud Identity Services**: Identity Authentication (often called
  **IAS**: authentication, single sign-on, MFA, risk-based authentication,
  federation with corporate IdPs over SAML or OpenID Connect), Identity
  Provisioning (user and group synchronisation), Identity Directory (SCIM-based
  user store) and the **Authorization Management Service (AMS)** for policy-based
  authorisations. Customers are entitled to at least two tenants: test and
  production.
- **SAP Authorization and Trust Management service (XSUAA)**: the OAuth 2.0
  authorisation server long used by Cloud Foundry apps; it issues JWTs that carry
  **scopes**, which come from **role templates** defined in `xs-security.json`
  (SRC-BTP-015).

At subaccount level, administrators group **roles** into **role collections** and
assign them to users or, better, map them to identity provider **groups**
(SRC-BTP-014).

For new CAP projects, the capire guide recommends: "Start new projects with
IAS" (SRC-CAP-004); XSUAA remains supported for existing applications, and a
hybrid mode helps migration. Inside the application, CAP expresses authorisation
declaratively with `@requires` and `@restrict` (SRC-CAP-005).

## 2. Learning objectives

1. Distinguish platform users from business users and explain trust
   configuration.
2. Explain XSUAA scopes, role templates, roles and role collections.
3. Compare XSUAA and IAS for new applications, including AMS.
4. Secure a CAP service declaratively and test it with mock users.
5. Explain the app router's role in authentication.

## 3. Prerequisites

- [Account model](01-btp-account-model.md).
- OAuth 2.0 basics (authorisation code flow, client credentials, JWT).
- Comparison point from ABAP: PFCG roles, authorisation objects and
  [CDS access control](../05-CDS/04-access-control.md).

## 4. Conceptual explanation

### 4.1 Users and trust

- **Platform users** are developers and administrators working on the
  subaccount, CF spaces or Kyma namespaces.
- **Business users** use the applications.
- Both come from an identity provider. SAP strongly recommends connecting your
  own SAP Cloud Identity Services tenant, itself federated with the corporate IdP,
  rather than relying on the default SAP ID service for business users
  (SRC-BTP-014).
- When a user logs on through a trusted IdP, BTP keeps a **shadow user** in the
  subaccount to which role collections can be assigned.

### 4.2 XSUAA model

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  XS["xs-security.json<br/>(scopes, attributes,<br/>role templates)"] --> RT["Role templates<br/>(deployed with the app)"]
  RT --> R["Roles<br/>(instances of templates,<br/>attribute values)"]
  R --> RC["Role collections<br/>(subaccount)"]
  RC --> G["IdP groups"]
  G --> U["Users"]
  U --> JWT["JWT with scopes"]
```

- **Scope**: a permission string checked by the app.
- **Attribute**: a value-based restriction (for example plant or purchasing
  organisation), similar in spirit to an authorisation field value in ABAP.
- **Role template**: combines scopes and attributes; deployed with the app.
- **Role**: an instance of a template with concrete attribute values.
- **Role collection**: what administrators assign to users or groups
  (SRC-BTP-014, SRC-BTP-015).

Each application usually has its own XSUAA instance (plan `application`); the
**app router** handles the OAuth login flow and forwards the JWT to back-end
services (SRC-BTP-015, SRC-BTP-021).

### 4.3 IAS and AMS model

With IAS, the application gets an **identity service** instance (CAP: service
type `identity`, plan `application`) and validates tokens issued by the IAS
tenant. Authorisations can be modelled with **AMS policies**, which SAP Cloud
Identity Services manages and which CAP integrates with; libraries exist for
Java, Node.js and Go (SRC-BTP-013). CAP's IAS integration uses mutual TLS
between app components, and an app can have at most one IAS binding
(SRC-CAP-004). IAS also supports **App-to-App** communication between
applications in the same tenant (SRC-CAP-006).

### 4.4 Comparison

| Aspect | XSUAA | IAS (+ AMS) |
| --- | --- | --- |
| Status for new CAP projects | Supported, recommended only for existing apps | Recommended start ("Start new projects with IAS", SRC-CAP-004) |
| Authorisation model | Scopes, attributes, role templates in `xs-security.json`; role collections | AMS policies (or CAP roles mapped from IAS groups) |
| Token issuer | XSUAA per subaccount | IAS tenant |
| Cross-app and cross-product SSO | Within the subaccount's trust | Across SAP cloud products using the same tenant |
| CAP command | `cds add xsuaa` | `cds add ias` (plus AMS set-up) |
| Migration | - | Hybrid mode allows both during transition (SRC-CAP-004) |

> **Expert judgment:** Many customer projects and tutorials still use XSUAA,
> so you must be fluent in both. For greenfield designs, check the current capire
> security guide and your organisation's identity strategy before choosing.

### 4.5 CAP authorisation in the model

CAP annotates services and entities (SRC-CAP-005):

- `@requires: 'Buyer'` - only users with role `Buyer`.
- `@restrict: [{ grant: 'READ', to: 'Supplier', where: 'supplierId = $user.supplierId' }]`
  - instance-based restriction using a user attribute.
- `@readonly`, `@insertonly` - limit operations.
- Pseudo roles such as `authenticated-user` and `any`.

This is conceptually close to ABAP CDS access control (DCL): declarative,
next to the model, with conditions on user attributes.

## 5. Internal working and architecture

```mermaid
sequenceDiagram
  participant B as Browser
  participant AR as App router
  participant IdP as XSUAA / IAS (federated with corporate IdP)
  participant S as CAP service
  B->>AR: GET /app
  AR->>IdP: Redirect (authorization code flow)
  IdP-->>B: Login page / SSO
  B->>AR: Callback with code
  AR->>IdP: Exchange code for JWT
  AR->>S: Forward request + Authorization: Bearer JWT
  S->>S: Validate JWT (signature, audience), map scopes/policies to CAP roles
  S-->>AR: Data filtered by @restrict
```

CAP Node.js uses the `@sap/xssec` library for token validation (4.16.0 observed
on npm on 2026-12-15).

## 6. Business use cases

- Buyers in S/4HANA and external suppliers use the same BTP app with different
  role collections; suppliers see only their own records via an attribute.
- Store managers get access through a corporate IdP group mapped to a role
  collection; joiners and leavers are handled in the IdP, not in BTP.

## 7. Technical use cases

- Machine-to-machine calls with client credentials (no user).
- Token exchange to call another app as the same user.
- Value-based restrictions (plant, purchasing organisation) via XSUAA
  attributes or AMS attributes.

## 8. Step-by-step implementation (CAP with XSUAA)

1. Annotate the CDS service with `@requires` / `@restrict`.
2. Test locally with mock users (configured in `package.json` / `.cdsrc.json`).
3. Run `cds add xsuaa`; this generates `xs-security.json` from the model
   (`cds compile srv --to xsuaa` shows the result) (SRC-CAP-004).
4. Deploy; create role collections from the generated role templates.
5. Map role collections to IdP groups in the subaccount trust configuration.
6. Test with real users in a TEST subaccount.

For IAS: `cds add ias`, configure the IAS application and groups or AMS
policies, and follow the capire guide for the current steps.

## 9. Code examples

### Example 1: CAP service with declarative authorisation

| Attribute | Value |
| --- | --- |
| SAP product | CAP (CDS) |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY, BTP_KYMA |
| Required objects | Entity `Commitments` with element `supplierId` (see 30-Code-Examples/cap) |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | User attribute `supplierId` must be provided by the IdP or AMS; names are examples |
| Verification | Documentation-verified but unexecuted |

```cds
using { scm.commit as db } from '../db/schema';

@requires: 'authenticated-user'
service CommitmentService {
  @restrict: [
    { grant: '*',    to: 'Buyer' },
    { grant: 'READ', to: 'Supplier', where: 'supplierId = $user.supplierId' },
    { grant: 'UPDATE', to: 'Supplier', where: 'supplierId = $user.supplierId' }
  ]
  entity Commitments as projection on db.Commitments;
}
```

### Example 2: xs-security.json fragment (what `cds add xsuaa` derives)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Authorization and Trust Management service (XSUAA) |
| Target release | Current |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | XSUAA instance, plan `application` |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Hand-written sketch; generate with `cds compile srv --to xsuaa` and compare; `xsappname` and tenant mode depend on your app |
| Verification | Illustrative or pseudocode |

```json
{
  "xsappname": "supplier-commitments",
  "tenant-mode": "dedicated",
  "scopes": [
    { "name": "$XSAPPNAME.Buyer", "description": "Buyer" },
    { "name": "$XSAPPNAME.Supplier", "description": "Supplier" }
  ],
  "attributes": [
    { "name": "supplierId", "description": "Supplier number", "valueType": "string" }
  ],
  "role-templates": [
    { "name": "Buyer", "scope-references": ["$XSAPPNAME.Buyer"] },
    { "name": "Supplier", "scope-references": ["$XSAPPNAME.Supplier"],
      "attribute-references": ["supplierId"] }
  ]
}
```

### Example 3: mock users for local testing

| Attribute | Value |
| --- | --- |
| SAP product | CAP Node.js |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | Local development |
| Required objects | `package.json` of the CAP project |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Mock authentication is for development only; check the capire guide for the exact configuration keys of your version |
| Verification | Documentation-verified but unexecuted |

```json
{
  "cds": {
    "requires": {
      "auth": {
        "kind": "mocked",
        "users": {
          "anna": { "password": "dev", "roles": ["Buyer"] },
          "sam":  { "password": "dev", "roles": ["Supplier"], "attr": { "supplierId": "17300001" } }
        }
      }
    }
  }
}
```

## 10. Explanation of the code

- Roles in `@restrict` become scopes and role templates when generating
  `xs-security.json`; `$user.supplierId` becomes an attribute.
- The `where` clause is pushed into the database query, so suppliers never
  receive other suppliers' rows, similar to how CDS access control adds
  conditions in ABAP.
- Mock users let you test both roles locally with `cds watch` and HTTP files.

## 11. Diagrams

See sections 4.2 and 5.

## 12. Best practices

- Assign role collections to **IdP groups**, not individuals.
- Keep **authorisation in the model** (`@restrict`), not scattered in handlers.
- Separate **test and production** identity tenants (SRC-BTP-013).
- Use **instance-based** restrictions for external users.
- Review `xs-security.json` changes like code; they change who can do what.
- Never log tokens.

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| Testing only with an all-powerful admin user | Authorisation bugs found in production |
| Assigning role collections to individual users at scale | Admin effort, leavers keep access |
| Calling the CAP service directly instead of via app router in production | Missing login flow, 401 |
| Forgetting attributes for external users | Empty results or over-exposure |

## 14. Anti-patterns

- **Checking roles in custom JavaScript everywhere** instead of declarative
  `@restrict`.
- **One role "User" for everything**: no separation of duties.

## 15. Performance considerations

Instance-based `where` conditions become SQL predicates; index the columns you
filter on. Token validation is cached by libraries; avoid custom token
introspection calls per request.

## 16. Security considerations

- Validate tokens with SAP's libraries (`@sap/xssec`, CAP built-ins).
- Use MFA and risk-based authentication in IAS for privileged users.
- Monitor audit logs (SAP Audit Log service) for security-relevant events; CAP
  offers an audit logging plugin (SRC-CAP-013 via the CAP plugins page).
- Treat external users as untrusted: always restrict by attributes.

## 17. Testing strategies

- Unit tests with mock users per role (`cds.test` with authenticated requests).
- Negative tests: supplier A must not read supplier B's data.
- In TEST subaccount, test role collection assignments end to end.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| 401 Unauthorized | Token missing or invalid, wrong audience, app not bound to the same XSUAA/IAS |
| 403 Forbidden | User lacks role collection; group mapping in trust configuration |
| Empty result for supplier | Attribute missing in token |
| Works locally, fails in BTP | Mock users used locally; real role collections not assigned |

Decode the JWT (in a safe, offline tool) to see scopes and attributes.

## 19. Alternatives and trade-offs

- XSUAA: mature, widely documented, per-subaccount.
- IAS + AMS: SAP's direction for new apps, cross-product SSO, policy-based
  authorisations; check feature availability for your scenario.
- Custom authorisation tables: only for business-data-driven rules that cannot be
  expressed in roles and attributes.

## 20. Real-world enterprise scenarios

1. **Supplier portal:** corporate IdP for buyers, IAS user store for supplier
   users, role collections Buyer and Supplier, attribute supplierId.
2. **Internal planning app:** only employees, IAS federated with the corporate
   IdP, groups mapped to role collections; no external users.

## 21. Hands-on exercises

1. Add `@restrict` to a CAP sample and test with two mock users.
2. Generate `xs-security.json` and compare it with your annotations.
3. In a trial subaccount, create a role collection and assign it to yourself.

## 22. Exercises with reference solutions

**Exercise A.** Map ABAP concepts to XSUAA concepts.

*Solution:* Authorisation object field value ~ XSUAA attribute; PFCG single role
~ role (instance of a role template); composite role ~ role collection; user
assignment in SU01/PFCG ~ role collection assignment or group mapping; DCL
condition ~ CAP `@restrict where`.

**Exercise B.** A supplier sees no data after go-live. Locally it worked.

*Solution:* Locally the mock user had `supplierId`. In production the attribute
is not delivered in the token: configure the attribute mapping in the IdP/IAS
or in the role, and assign the correct role collection.

## 23. Interview questions and answers

1. **XSUAA vs IAS?** XSUAA is the OAuth server of the Authorization and Trust
   Management service with scopes and role templates; IAS is Identity
   Authentication in SAP Cloud Identity Services, recommended for new CAP
   projects (SRC-CAP-004).
2. **What is a role collection?** A group of roles that administrators assign to
   users or IdP groups (SRC-BTP-014).
3. **What does the app router do?** Serves UI content, handles login and
   forwards the user token to back-end destinations (SRC-BTP-021).
4. **How does CAP restrict data per user?** `@restrict` with `where` conditions
   using `$user` attributes (SRC-CAP-005).
5. **What is AMS?** The Authorization Management Service of SAP Cloud Identity
   Services for policy-based authorisations (SRC-BTP-013).
6. **Why two Cloud Identity tenants?** To separate test and production
   (SRC-BTP-013).
7. **Platform vs business users?** Platform users administer and develop;
   business users use the apps.
8. **What is `xs-security.json`?** The security descriptor defining scopes,
   attributes and role templates for an XSUAA instance (SRC-BTP-015).
9. **How do you test authorisation locally in CAP?** Mock users with roles and
   attributes.
10. **What is a shadow user?** A subaccount-level user record for an IdP user,
    used to hold role collection assignments.

## 24. Mastery checklist

- [ ] I can explain XSUAA and IAS and choose between them.
- [ ] I can write `@restrict` rules with attributes.
- [ ] I can trace a 401/403 to its cause.

## 25. Related topics

- [Account model](01-btp-account-model.md) (SAP-BTP-ACCOUNT-MODEL-001)
- [Connectivity](03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [Core developer services](05-btp-core-developer-services.md) (SAP-BTP-SERVICES-001)
- [CAP overview](../09-CAP-Fullstack/01-cap-overview.md) (SAP-CAP-OVERVIEW-001)
- [CAP service with HANA Cloud](../09-CAP-Fullstack/03-cap-service-with-hana-cloud.md) (SAP-CAP-HANA-SERVICE-001)
- [CDS access control](../05-CDS/04-access-control.md) (SAP-CDS-DCL-001)

## 26. Official documentation and references

SRC-BTP-013, SRC-BTP-014, SRC-BTP-015, SRC-BTP-021, SRC-CAP-004, SRC-CAP-005,
SRC-CAP-006.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for concepts; Medium for exact configuration keys.
- Verified against: SRC-BTP-013 to SRC-BTP-015, SRC-CAP-004 to SRC-CAP-006.
- Not verified: AMS set-up steps in CAP (only summarised); mock user configuration
  keys for the newest CAP version.
