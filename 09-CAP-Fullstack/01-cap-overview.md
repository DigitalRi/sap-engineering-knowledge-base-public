---
id: SAP-CAP-OVERVIEW-001
title: "SAP Cloud Application Programming Model (CAP) overview for ABAP developers: Node.js and Java"
domain: CAP
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-BTP-RUNTIMES-001
  - SAP-CDS-VIEW-ENTITIES-001
related_topics:
  - SAP-CAP-CDS-VS-ABAP-CDS-001
  - SAP-CAP-HANA-SERVICE-001
  - SAP-CAP-REMOTE-S4-001
  - SAP-CAP-UI5-FIORI-001
  - SAP-CAP-TOOLING-001
  - SAP-CAP-RAP-DECISION-001
  - SAP-BTP-RUNTIMES-001
  - SAP-BTP-IDENTITY-SECURITY-001
  - SAP-BTP-SERVICES-001
  - SAP-RAP-OVERVIEW-001
  - SAP-AI-MCP-001
deployment_models:
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
minimum_release: "@sap/cds 10.x (Node.js), CAP Java 5.x; versions observed 2026-12-15"
clean_core_status: not_applicable
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 12
tags: [cap, cds, cdl, cql, node-js, java, spring-boot, typescript, odata-v4, event-handlers, services, aspects, cds-watch, cds-test, hybrid-testing, telemetry, plugins, calesi, grow-as-you-go]
aliases: [CAP, Cloud Application Programming Model, CAP Node.js, CAP Java, cds-dk, capire]
sources: [SRC-CAP-001, SRC-CAP-002, SRC-CAP-003, SRC-CAP-004, SRC-CAP-005, SRC-CAP-007, SRC-CAP-008, SRC-CAP-009, SRC-CAP-010, SRC-CAP-012, SRC-CAP-013, SRC-CAP-014, SRC-CAP-015, SRC-CAP-016, SRC-AI-015]
---

# SAP Cloud Application Programming Model (CAP) overview for ABAP developers

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate (for an ABAP developer with CDS and RAP experience) |
| Estimated effort | 12 hours, plus 10 hours of practice with the code example |
| Market relevance | High - CAP is SAP's recommended framework for side-by-side applications on Cloud Foundry and Kyma |
| Future relevance | High - actively developed; CAP received major versions in 2025 and 2026 (10.x on npm in December 2026) |
| Clean Core relevance | High - CAP apps are a main way to build clean side-by-side extensions that call released APIs |
| Products and releases | CAP Node.js (`@sap/cds` 10.2.2, `@sap/cds-dk` 10.2.1), CAP Java (`com.sap.cds` 5.2.0), observed 2026-12-15 (SRC-CAP-015, SRC-CAP-016) |
| Deployment models | BTP Cloud Foundry, Kyma (also any Node.js or Java host for development) |

## 1. Executive summary

The **SAP Cloud Application Programming Model (CAP)** is a framework of
languages, libraries and tools for building enterprise services and
applications (SRC-CAP-001). It has two runtimes with the same concepts:
**CAP Node.js** (JavaScript or TypeScript) and **CAP Java** (Spring Boot based).
Both use **CDS**: you model the domain and the services in CDS, and CAP serves
them as OData V4 (and other protocols) with generic handlers for create, read,
update and delete, draft, authorisation, localisation and more. You only write
code where your business logic differs from the generic behaviour.

The capire documentation describes CAP with an analogy that ABAP developers will
appreciate: "CAP is like ABAP for the non-ABAP world" (SRC-CAP-002, short
quote). The analogy holds in spirit: a model-driven approach, a database
abstraction with push-down, and a framework that handles the technical plumbing.

Core ideas (SRC-CAP-002):

- **Domain models** in CDS (entities, associations, aspects).
- **Services** as facades on the domain model; everything is a service, also
  remote systems and messaging.
- **Events and handlers**: every request is an event; you register `before`,
  `on` and `after` handlers.
- **Queries as objects** (CQL), pushed down to the database.
- **Grow as you go**: start with SQLite and mocks locally, add HANA Cloud,
  authentication, messaging and multitenancy when needed, mostly by
  configuration (`cds add ...`).
- **Late-cut microservices**: start as one deployable unit, split later.

For the learner of this knowledge base, CAP is the main **second programming
model** next to RAP: it opens BTP side-by-side projects that are not built in
ABAP, and it is a frequent requirement in clean core architect roles.

## 2. Learning objectives

1. Explain CAP's concepts (models, services, events, handlers, CQL) and how they
   map to RAP concepts.
2. Set up a CAP Node.js project, run it locally with `cds watch` and test it with
   `cds.test`.
3. Write a domain model, a service with authorisation, and handlers for
   validation and actions.
4. Explain the differences between CAP Node.js and CAP Java and choose one.
5. Explain how CAP grows from local development to HANA Cloud, XSUAA/IAS,
   remote services and deployment.
6. Know the plugin ecosystem (telemetry, audit logging, change tracking,
   attachments, AI) and the role of tooling and AI assistants.

## 3. Prerequisites

- [Runtimes compared](../08-BTP/02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- ABAP CDS view entities (SAP-CDS-VIEW-ENTITIES-001) - you will see similar
  syntax with important differences, see
  [CAP CDS vs ABAP CDS](02-cap-cds-vs-abap-cds.md).
- Basic JavaScript (variables, functions, objects, `async`/`await`, modules).
  Section 4.8 lists what you need.

## 4. Conceptual explanation

### 4.1 Project layout

A CAP project follows conventions (SRC-CAP-001):

```text
supplier-commitments/
  app/        UI content (Fiori elements apps, UI annotations)
  db/         domain model (schema.cds), initial data (data/*.csv)
  srv/        service definitions (*.cds) and implementations (*.js / Java classes)
  test/       tests
  package.json   (Node.js) or pom.xml (Java) and CAP configuration
```

The complete example used in this folder lives in
[30-Code-Examples/cap/supplier-commitments](../30-Code-Examples/cap/supplier-commitments/package.json).

### 4.2 Domain model in CDS

You define entities with types, keys and associations. Reusable **aspects** add
standard fields: `cuid` (UUID key), `managed` (createdAt/By, modifiedAt/By),
`CodeList` for code tables (SRC-CAP-003). Compositions model document
structures (header-item), like RAP compositions.

### 4.3 Services

A service exposes projections of entities, plus **actions** and **functions**
(bound or unbound) and **events**. Services are the API boundary; the domain
model stays internal. One domain model can have several services for different
consumers (for example a buyer service and a supplier service) (SRC-CAP-002).

### 4.4 Generic providers and event handlers

Without any code, CAP serves CRUD, `$filter`, `$expand`, `$search`, pagination,
draft (when annotated), input validation from annotations and authorisation from
`@requires` / `@restrict`. You add handlers in phases (SRC-CAP-014):

| Phase | Purpose | RAP analogy |
| --- | --- | --- |
| `before` | Validate, enrich input | Validations, determinations on save |
| `on` | Replace or implement the operation (actions, custom reads) | Action implementation, unmanaged save |
| `after` | Post-process results | Virtual elements, result shaping |

Requests carry `req.data`, `req.user`, `req.subject` (the targeted entity
instance for bound actions), and `req.error` / `req.warn` / `req.reject` for
messages, similar in purpose to RAP's `failed` and `reported` structures.

### 4.5 CQL and database push-down

Queries are objects: `SELECT.from(Commitments).where({ status_code: 'O' })`.
They are translated to SQL for the configured database (SQLite, HANA Cloud,
PostgreSQL), so filtering, joins via path expressions and aggregation run in
the database, matching the ABAP code push-down idea
([code push-down](../07-HANA-Performance/01-code-pushdown.md)).

### 4.6 Everything is a service: remote systems and messaging

Remote APIs (S/4HANA OData, REST) are imported into CDS and consumed through the
same service API: `const bupa = await cds.connect.to('API_BUSINESS_PARTNER')`.
Locally they are mocked automatically (SRC-CAP-008). Messaging uses the same
pattern: `srv.emit` and `srv.on` (SRC-CAP-012). The capire "Calesi" guide
describes this approach of CAP-level service integration (SRC-CAP-007). Details
in [Consuming S/4HANA APIs](04-cap-consuming-s4hana-apis.md).

### 4.7 Node.js vs Java

| Aspect | CAP Node.js | CAP Java |
| --- | --- | --- |
| Language | JavaScript or TypeScript | Java (Spring Boot) |
| Set-up | Node.js + `npm i -g @sap/cds-dk` | Java (SAP recommends SapMachine) + Maven, plus cds-dk for CDS tooling (SRC-CAP-001) |
| Handler style | `this.on('READ', Entity, fn)` | Annotated handler classes (`@On`, `@Before`, `@After`) with typed CDS accessors |
| Typing | Optional via TypeScript and generated types (`cds-typer`) | Strong typing, generated interfaces |
| Typical teams | Web / full-stack developers, fast prototyping | Enterprise Java teams, existing Spring know-how |
| Feature parity | Most features in both; some plugins appear first in one runtime (for example the AI plugin is alpha for Java per SRC-CAP-013) | |

> **Expert judgment:** For an ABAP developer starting CAP alone, Node.js with
> JavaScript is the shortest path (fewer files, `cds watch` live reload, most
> samples). Move to TypeScript once comfortable. Choose Java when the team or
> organisation standard is Java.

### 4.8 What JavaScript you need for CAP Node.js

You do not need front-end frameworks. You need: `const`/`let`, arrow functions,
objects and arrays (destructuring, spread), modules (`require` / `import`),
classes (`extends cds.ApplicationService`), **promises and `async`/`await`**,
error handling with `try`/`catch`, and npm basics (`package.json`, scripts,
dependencies). The decision guide in
[CAP vs RAP](07-cap-vs-rap-decision.md) explains when TypeScript, Java and
Python are worth learning.

### 4.9 Plugins

CAP has an ecosystem of plugins added with `npm add` and usually zero code
(SRC-CAP-013): telemetry (OpenTelemetry, SAP Cloud Logging, Dynatrace), audit
logging, change tracking, attachments, an AI plugin integrating SAP AI Core,
messaging plugins, a CAP Operator for Kubernetes, and others. Check the plugin
page for status (released, beta, alpha) before using one in production.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  REQ["HTTP request<br/>(OData V4 / REST)"] --> PA["Protocol adapter"]
  PA --> EV["CAP event<br/>(READ/CREATE/UPDATE/DELETE/action)"]
  EV --> B["before handlers"] --> O["on handlers<br/>(generic or custom)"] --> A["after handlers"]
  O -->|"CQL"| DB[("Database service<br/>SQLite / HANA Cloud / PostgreSQL")]
  O -->|"cds.connect.to"| RS["Remote service<br/>(S/4HANA via destination)"]
  O -->|"emit"| MS["Messaging service"]
  A --> RES["Response"]
```

Points worth knowing:

- **Hexagonal architecture.** Services are ports; protocol adapters and database
  or remote services are adapters. Business logic in handlers does not depend on
  the protocol (SRC-CAP-002).
- **Configuration profiles.** `[development]`, `[production]`, `[hybrid]` and
  custom profiles switch databases, authentication and remote targets without
  code changes.
- **Build.** `cds build` produces deployable artefacts in `gen/` (for example
  HDI artefacts for HANA) (SRC-CAP-009).

## 6. Business use cases

- Supplier collaboration portal (external users, S/4HANA purchasing data).
- Store or field-service apps for users without S/4HANA licences.
- Applications combining SAP and non-SAP data (for example a carrier API and
  S/4HANA deliveries).
- SaaS products by SAP partners (multitenancy).
- Event-driven side-by-side logic reacting to S/4HANA business events.

## 7. Technical use cases

- OData V4 back end for Fiori elements apps on BTP.
- API facade over S/4HANA APIs with caching and enrichment.
- Event consumers and producers.
- Small persistence for data that should not live in S/4HANA.

## 8. Step-by-step implementation

1. Install Node.js (an LTS version) and the CAP tools:
   `npm i -g @sap/cds-dk` (SRC-CAP-001). Check with `cds version`.
2. Create a project: `cds init supplier-commitments`.
3. Model the domain in `db/schema.cds` (Example 1).
4. Define the service in `srv/commitment-service.cds` (Example 2).
5. Run `cds watch`: CAP starts with in-memory SQLite and serves the service at
   `http://localhost:4004`, reloading on change.
6. Add sample data as CSV in `db/data/` (file names follow
   `<namespace>-<Entity>.csv`).
7. Add handlers in `srv/commitment-service.js` (Example 3).
8. Add tests with `cds.test` (Example 4) and run them.
9. Add a Fiori elements UI (see [SAPUI5 and Fiori elements](05-sapui5-and-fiori-elements.md)).
10. Grow: `cds add hana`, `cds add xsuaa` (or `ias`), `cds add mta`, then
    `cds up` to deploy to Cloud Foundry (SRC-CAP-010).

## 9. Code examples

### Example 1: domain model

| Attribute | Value |
| --- | --- |
| SAP product | CAP (CDS), Node.js |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY, BTP_KYMA; SQLite locally |
| Required objects | `@sap/cds/common` (cuid, managed, CodeList) |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Simplified; full file in 30-Code-Examples/cap/supplier-commitments/db/schema.cds |
| Verification | Illustrative or pseudocode |

```cds
namespace scm.commit;
using { cuid, managed, sap.common.CodeList } from '@sap/cds/common';

entity CommitmentStatus : CodeList {
  key code : String(1);   // O = open, C = confirmed, R = rejected
}

entity Commitments : cuid, managed {
  purchaseOrder     : String(10) @mandatory;
  purchaseOrderItem : String(5)  @mandatory;
  supplierId        : String(10) @mandatory;
  requestedQuantity : Decimal(13, 3);
  confirmedQuantity : Decimal(13, 3);
  status            : Association to CommitmentStatus default 'O';
  notes             : Composition of many CommitmentNotes on notes.commitment = $self;
}

entity CommitmentNotes : cuid, managed {
  commitment : Association to Commitments;
  text       : String(1000);
}
```

### Example 2: service definition with authorisation and actions

| Attribute | Value |
| --- | --- |
| SAP product | CAP (CDS) |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY, BTP_KYMA |
| Required objects | Example 1 |
| Required released APIs | None in this excerpt |
| Clean Core | Not applicable |
| Known limitations | Remote supplier projection omitted here; see the full file |
| Verification | Documentation-verified but unexecuted |

```cds
using { scm.commit as db } from '../db/schema';

@requires: 'authenticated-user'
service CommitmentService @(path: '/commitments') {
  @restrict: [
    { grant: '*',      to: 'Buyer' },
    { grant: 'READ',   to: 'Supplier', where: 'supplierId = $user.supplierId' },
    { grant: 'UPDATE', to: 'Supplier', where: 'supplierId = $user.supplierId' }
  ]
  entity Commitments as projection on db.Commitments
    actions {
      action confirm(quantity : Decimal(13, 3), date : Date) returns Commitments;
      action reject(reason : String(255));
    };
  @readonly entity CommitmentStatus as projection on db.CommitmentStatus;
}
```

### Example 3: handlers (Node.js)

| Attribute | Value |
| --- | --- |
| SAP product | CAP Node.js |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY, BTP_KYMA |
| Required objects | Examples 1 and 2 |
| Required released APIs | None in this excerpt |
| Clean Core | Not applicable |
| Known limitations | No retry, no localisation of messages |
| Verification | Illustrative or pseudocode (handler API per SRC-CAP-014) |

```javascript
const cds = require('@sap/cds');

module.exports = class CommitmentService extends cds.ApplicationService {
  async init() {
    const { Commitments } = this.entities;

    this.before(['CREATE', 'UPDATE'], Commitments, (req) => {
      const { confirmedQuantity } = req.data;
      if (confirmedQuantity != null && confirmedQuantity < 0)
        req.error(400, 'Confirmed quantity must not be negative', 'confirmedQuantity');
    });

    this.on('confirm', Commitments, async (req) => {
      const current = await SELECT.one.from(req.subject);
      if (current.status_code !== 'O')
        return req.reject(409, 'Only open commitments can be confirmed');
      await UPDATE(req.subject).with({
        confirmedQuantity: req.data.quantity,
        confirmedDate: req.data.date,
        status_code: 'C'
      });
      return SELECT.one.from(req.subject);
    });

    return super.init();
  }
};
```

### Example 4: tests with cds.test

| Attribute | Value |
| --- | --- |
| SAP product | CAP Node.js, Jest |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | Local |
| Required objects | Project with mock users (see package.json in the code folder) |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Test helpers (`expect`, `rejectedWith`) per capire testing guide; check your version |
| Verification | Illustrative or pseudocode |

```javascript
const cds = require('@sap/cds');
const { GET, expect } = cds.test(__dirname + '/..');

describe('CommitmentService', () => {
  it('lets a supplier read only own commitments', async () => {
    const { data } = await GET('/commitments/Commitments',
      { auth: { username: 'sam', password: 'dev' } });
    for (const c of data.value) expect(c.supplierId).to.equal('17300001');
  });

  it('rejects anonymous access', async () => {
    await expect(GET('/commitments/Commitments')).to.be.rejectedWith(/401/);
  });
});
```

### Example 5: the same action in CAP Java

| Attribute | Value |
| --- | --- |
| SAP product | CAP Java |
| Target release | CAP Java 5.x (cds-services-api 5.2.0 observed) |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY, BTP_KYMA |
| Required objects | Generated accessor interfaces from the CDS model (names depend on the model and generator settings) |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Generated class and method names (`ConfirmContext`, `Commitments_`) are assumptions; generate and check |
| Verification | Illustrative or pseudocode |

```java
@Component
@ServiceName(CommitmentService_.CDS_NAME)
public class CommitmentHandler implements EventHandler {

  private final PersistenceService db;

  CommitmentHandler(PersistenceService db) { this.db = db; }

  @On(entity = Commitments_.CDS_NAME)
  public void confirm(ConfirmContext context) {
    CqnSelect target = context.getCqn();               // the bound instance
    Commitments current = db.run(target).single(Commitments.class);
    if (!"O".equals(current.getStatusCode())) {
      throw new ServiceException(ErrorStatuses.CONFLICT, "Only open commitments can be confirmed");
    }
    // update and return the instance (omitted for brevity)
    context.setCompleted();
  }
}
```

## 10. Explanation of the code

- **Aspects** (`cuid`, `managed`) save boilerplate in the same way as RAP's
  standard administrative fields and UUID keys.
- **`@restrict` with `$user.supplierId`** makes CAP add a filter to every query
  for suppliers: declarative row-level security, comparable to ABAP CDS access
  control.
- **`req.subject`** identifies the instance on which the bound action was
  called; `SELECT.one.from(req.subject)` reads it.
- **`req.error`** collects errors and continues validation; **`req.reject`**
  stops immediately. Both result in HTTP errors.
- **`cds.test`** starts the server in-process with an in-memory database; the
  remote S/4HANA service is mocked automatically.
- In **Java**, handlers are Spring beans annotated with `@On`, `@Before`,
  `@After`, and work with generated, typed accessor interfaces.

## 11. Diagrams

RAP-to-CAP concept map:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph RAP["RAP (ABAP Cloud)"]
    R1[CDS view entity / table] --> R2[Behavior definition]
    R2 --> R3[Behavior implementation<br/>ABAP class]
    R2 --> R4[Service definition + binding]
    R5[DCL access control]
  end
  subgraph CAP["CAP"]
    C1[CDS entity db/] --> C2[Service definition srv/*.cds]
    C2 --> C3[Handlers srv/*.js or Java]
    C2 --> C4[Protocol adapter<br/>OData V4 by default]
    C5["@restrict / @requires"]
  end
  R1 -. similar .- C1
  R3 -. similar .- C3
  R4 -. similar .- C4
  R5 -. similar .- C5
```

## 12. Best practices

> **Recommended practice:** Model first, code last. Use generic providers and
> annotations as far as possible and add handlers only for real business logic
> (SRC-CAP-002).

- One domain model, several **use-case-specific services**.
- Put **authorisation in CDS** (`@requires`, `@restrict`).
- Use **CQL** instead of string SQL; it stays database-agnostic.
- Use **profiles** for environment-specific configuration; never hard-code URLs
  or credentials.
- Keep **CSV test data** in `db/data` (dev) or `test/data`.
- Start as **one deployment unit**; split only for real reasons.
- Pin major versions in `package.json` and upgrade deliberately; read the CAP
  release notes for each major version.

## 13. Common mistakes

| Mistake | Correction |
| --- | --- |
| Writing a custom READ handler for every entity | Use generic providers; customise with `before`/`after` |
| Business logic in the UI | Put it in the service layer |
| Mixing domain model and service API | Projections in services; domain model stays internal |
| Forgetting `return super.init()` in `init()` | Generic handlers are not registered |
| Testing only with admin users | Test every role, including negative tests |
| Treating CAP CDS like ABAP CDS | Read [CAP CDS vs ABAP CDS](02-cap-cds-vs-abap-cds.md) |

## 14. Anti-patterns

- **"ABAP in JavaScript"**: one huge handler with procedural code and string
  SQL.
- **Replicating S/4HANA master data** into CAP tables without need; prefer
  remote reads, events or caches.
- **Microservice sprawl** from day one.

## 15. Performance considerations

- Push filtering and aggregation into CQL; avoid loading all rows into memory.
- Use `$select` and `$expand` deliberately; deep expands can be expensive.
- For remote services, minimise round trips (filters, `$top`, batching) and cache
  reference data.
- Use HANA Cloud for production; SQLite is for development and tests.
- Measure with the telemetry plugin (SRC-CAP-013).

## 16. Security considerations

- Authentication via XSUAA or IAS; authorisation declaratively. See
  [Identity and security](../08-BTP/04-btp-identity-and-security.md).
- Input validation via annotations (`@mandatory`, `@assert.range`,
  `@assert.format`) plus custom checks.
- Keep dependencies up to date (`npm audit`, Dependabot or similar).
- Do not log personal data; use the audit logging plugin where required.

## 17. Testing strategies

| Level | Tool |
| --- | --- |
| Unit / API tests | `cds.test` with Jest or Mocha (Node.js); JUnit with Spring Boot test support (Java) |
| HTTP exploration | `.http` files (REST Client) during `cds watch` |
| Hybrid | `cds bind` to cloud services and `cds watch --profile hybrid` (SRC-CAP-008, SRC-CAP-009) |
| UI | Fiori elements preview, OPA5 / wdi5 tests for UI5 |
| End to end | Deploy to a TEST subaccount via pipeline |

## 18. Debugging and troubleshooting

- `cds watch` shows compile errors immediately; `cds compile srv --to sql` or
  `--to edmx` shows what CAP generates.
- Debug Node.js with the VS Code / BAS debugger (`cds debug` or a launch
  configuration).
- Enable debug logging for specific modules via the `DEBUG` environment
  variable (module names per capire logging guide).
- In Cloud Foundry, `cf logs <app> --recent`.

## 19. Alternatives and trade-offs

| Alternative | When |
| --- | --- |
| RAP in the ABAP environment | ABAP team, RAP reuse; see [CAP vs RAP](07-cap-vs-rap-decision.md) |
| RAP on-stack in S/4HANA | Logic close to S/4 data and transactions |
| Plain Express / Spring Boot without CAP | Non-SAP-centric services where CAP features add little |
| SAP Build Apps | Simple apps by business developers |

## 20. Real-world enterprise scenarios

1. **Supplier commitments (Procurement).** Buyers in S/4HANA send purchase
   order items; suppliers confirm quantities and dates in a CAP + Fiori elements
   app; confirmations go back to S/4HANA via a released API. Suppliers are
   external IAS users restricted by `supplierId`.
2. **Retail store requests.** Store managers request extra allocation for
   fashion items; the CAP app stores requests, enriches them with S/4HANA
   article data, and notifies planners through events.
3. **Partner SaaS.** A partner builds a multitenant quality-inspection add-on on
   CAP and sells it to several S/4HANA customers.

## 21. Hands-on exercises

1. Create the project from section 8, add CSV data and explore the OData service
   in the browser.
2. Add an action `reject` with a mandatory reason and validate it.
3. Write tests for both roles (Buyer, Supplier), including a negative test.
4. Compile the service to EDMX and compare it with a RAP service's metadata.
5. Optional: re-implement the action in CAP Java.

## 22. Exercises with reference solutions

**Exercise A.** Map these RAP artefacts to CAP: root view entity, behavior
definition with validation, action implementation, service binding, DCL role.

*Solution:* Root view entity -> CDS entity in `db/` (and projection in the
service); validation -> `before` handler or `@assert` annotations; action ->
`action` in the service CDS plus `on` handler; service binding -> the service
definition plus protocol (OData V4 by default, `@path`); DCL role ->
`@restrict` with `where`.

**Exercise B.** Why does the supplier never see another supplier's rows, even
without code?

*Solution:* `@restrict ... where: 'supplierId = $user.supplierId'` makes CAP add
the condition to the generated query for users in role `Supplier`.

**Exercise C.** You must run the same app against SQLite locally and HANA Cloud
in production. What changes?

*Solution:* Only configuration: `@cap-js/sqlite` as dev dependency and
`@cap-js/hana` for production, with a `[production]` profile setting `db` to
HANA (or `cds add hana`). The code stays the same because queries are CQL.

## 23. Interview questions and answers

1. **What is CAP?** SAP's framework of languages, libraries and tools for
   enterprise services and apps, with Node.js and Java runtimes based on CDS
   (SRC-CAP-001).
2. **What are generic providers?** Built-in handlers that implement CRUD, draft,
   paging, search and authorisation from the model without custom code.
3. **What are before, on and after handlers?** Phases of event processing for
   validation, implementation and post-processing (SRC-CAP-014).
4. **How does CAP consume S/4HANA APIs?** Import the API with `cds import`,
   configure it under `cds.requires` with a destination, and use
   `cds.connect.to`; it is mocked locally (SRC-CAP-008).
5. **Node.js or Java?** Same concepts; choose by team skills and standards;
   Node.js is lighter to start, Java offers strong typing and Spring ecosystem.
6. **What is CQL?** CAP's query language and query objects, translated to SQL of
   the target database.
7. **How does CAP implement row-level security?** `@restrict` with `where`
   conditions using `$user` attributes (SRC-CAP-005).
8. **What does "grow as you go" mean?** Start minimal (SQLite, mocks) and add
   HANA, auth, messaging, multitenancy mainly via configuration and `cds add`.
9. **How is CAP similar to RAP?** Model-driven, CDS-based, generic CRUD and
   draft, declarative authorisation, OData V4 for Fiori elements.
10. **How does CAP differ from RAP?** Runs on CF/Kyma not ABAP; open languages;
    different CDS dialect; different lifecycle and tooling; no direct access to
    S/4HANA internals.
11. **How do you test CAP services?** `cds.test` with Jest/Mocha, mock users,
    automatic mocking of remote services; hybrid testing against cloud services.
12. **What are CAP plugins?** npm packages that extend CAP with features such as
    telemetry, audit logging, change tracking, attachments and AI integration
    (SRC-CAP-013).

## 24. Mastery checklist

- [ ] I can create, run and test a CAP project locally.
- [ ] I can model entities with aspects, associations and compositions.
- [ ] I can write services with actions and declarative authorisation.
- [ ] I can implement before/on handlers and use CQL.
- [ ] I can explain Node.js vs Java and the RAP-CAP mapping.
- [ ] I can grow the project to HANA Cloud and deployment.

## 25. Related topics

- [CAP CDS vs ABAP CDS](02-cap-cds-vs-abap-cds.md) (SAP-CAP-CDS-VS-ABAP-CDS-001)
- [CAP service with HANA Cloud](03-cap-service-with-hana-cloud.md) (SAP-CAP-HANA-SERVICE-001)
- [Consuming S/4HANA APIs from CAP](04-cap-consuming-s4hana-apis.md) (SAP-CAP-REMOTE-S4-001)
- [SAPUI5 and Fiori elements](05-sapui5-and-fiori-elements.md) (SAP-CAP-UI5-FIORI-001)
- [Fiori tools and SAP Build Code](06-fiori-tools-and-sap-build-code.md) (SAP-CAP-TOOLING-001)
- [CAP vs RAP decision](07-cap-vs-rap-decision.md) (SAP-CAP-RAP-DECISION-001)
- [Runtimes compared](../08-BTP/02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [RAP overview](../06-RAP/01-rap-overview-and-architecture.md) (SAP-RAP-OVERVIEW-001)
- [ABAP MCP and agentic development](../18-AI-Engineering/02-abap-mcp-and-agentic-development.md) (SAP-AI-MCP-001) - includes the CAP MCP server (SRC-AI-015)

## 26. Official documentation and references

- SRC-CAP-001 Getting started; SRC-CAP-002 Core concepts; SRC-CAP-003 CDL and
  common types; SRC-CAP-004/005 security; SRC-CAP-007 Calesi; SRC-CAP-008
  Consuming services; SRC-CAP-009 HANA; SRC-CAP-010 Deploy; SRC-CAP-012 Events;
  SRC-CAP-013 Plugins; SRC-CAP-014 Event handlers.
- SRC-CAP-015 and SRC-CAP-016 for version numbers (npm and Maven Central).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for concepts and Node.js API; Medium for Java snippet names
  and testing helper details.
- Verified against: capire pages SRC-CAP-001 to SRC-CAP-014; package registries
  SRC-CAP-015, SRC-CAP-016.
- Not verified: no code compiled or executed; generated Java accessor names;
  exact `cds.test` assertion helpers in CAP 10.
