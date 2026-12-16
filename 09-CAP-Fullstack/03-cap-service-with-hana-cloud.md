---
id: SAP-CAP-HANA-SERVICE-001
title: "Building a CAP service with SAP HANA Cloud: HDI, hybrid testing and deployment"
domain: CAP
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-CAP-OVERVIEW-001
related_topics:
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-CDS-VS-ABAP-CDS-001
  - SAP-CAP-REMOTE-S4-001
  - SAP-BTP-RUNTIMES-001
  - SAP-BTP-IDENTITY-SECURITY-001
  - SAP-HANA-PUSHDOWN-001
deployment_models:
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
minimum_release: "@sap/cds 10.x with @cap-js/hana 3.x; SAP HANA Cloud"
clean_core_status: not_applicable
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 6
tags: [cap, hana-cloud, hdi, hdi-container, cds-build, cds-deploy, hybrid-testing, cds-bind, mta, cds-up, sqlite, postgresql, schema-evolution, deployment]
aliases: [CAP HANA Cloud, HDI container, cds deploy to hana, hybrid testing, CAP deployment to Cloud Foundry]
sources: [SRC-CAP-009, SRC-CAP-010, SRC-CAP-001, SRC-CAP-004, SRC-CAP-013, SRC-CAP-015, SRC-BTP-002, SRC-BTP-021]
---

# Building a CAP service with SAP HANA Cloud

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours, plus a deployment lab |
| Market relevance | High - HANA Cloud is the default production database for CAP on BTP |
| Future relevance | High |
| Clean Core relevance | Indirect - keeps custom data off the S/4HANA database |
| Products and releases | SAP HANA Cloud; `@cap-js/hana` 3.2.0 observed (SRC-CAP-015) |
| Deployment models | BTP Cloud Foundry, Kyma |

## 1. Executive summary

CAP runs on SQLite during development and on **SAP HANA Cloud** in production
(PostgreSQL is also supported). The move is mostly configuration (SRC-CAP-009):

1. `cds add hana` adds the `@cap-js/hana` database service and configuration.
2. `cds build` generates **HDI artefacts** (`.hdbtable`, `.hdbview`,
   `.hdiconfig`, `.hdinamespace` and others) into `gen/db`.
3. An **HDI container** (service `hana`, plan `hdi-shared`) receives the
   artefacts through the HDI deployer, either directly (`cds deploy --to hana`)
   or as part of an MTA deployment.
4. For **hybrid testing**, the local app binds to the cloud HDI container
   (`cds bind` / `--profile hybrid`), so you can test against real HANA before
   deploying.
5. `cds add mta` and `cds up` build and deploy the whole application to Cloud
   Foundry (SRC-CAP-010).

For an ABAP developer: an **HDI container** is roughly a schema with its own
technical users and design-time objects, deployed as a unit; it is the
closest equivalent to "my package's tables and views", but owned by the app,
not by a central DDIC.

## 2. Learning objectives

1. Configure a CAP project for HANA Cloud and explain the generated HDI
   artefacts.
2. Deploy the database model to an HDI container directly and via MTA.
3. Run hybrid tests against HANA Cloud from the local machine.
4. Understand schema evolution and native HANA artefacts in `db/src`.
5. Deploy the full application to Cloud Foundry.

## 3. Prerequisites

- [CAP overview](01-cap-overview.md).
- A HANA Cloud instance in the subaccount (created through the HANA Cloud
  tooling, entitled per [account model](../08-BTP/01-btp-account-model.md)).
- cf CLI with MultiApps plugin and `mbt` (Cloud MTA Build Tool) installed
  (SRC-CAP-010).

## 4. Conceptual explanation

### 4.1 Database services in CAP

CAP's database layer is pluggable: `@cap-js/sqlite` for development,
`@cap-js/hana` for HANA Cloud (using the `hdb` driver), `@cap-js/postgres` for
PostgreSQL. The application code uses CQL and stays the same (SRC-CAP-009).

### 4.2 HDI

HANA Deployment Infrastructure deploys design-time artefacts into **containers**.
Each container has a runtime schema, a deployer, and technical users created
through service bindings. CAP generates the artefacts from CDS entities.
Custom native artefacts (for example `.hdbfunction`, `.hdbcalculationview`,
synonyms to other schemas) go into `db/src` and are deployed together
(SRC-CAP-009).

### 4.3 Schema evolution

When entities change, the HDI deployer computes the changes. Adding elements is
straightforward; renaming or changing types can require migration steps.
Read the capire HANA guide section on schema evolution before changing
production models; test changes on a copy of production data.

> **Technical restriction:** HDI deploys what is in the container's design-time
> content. Removing an entity removes its table and data unless you configure
> otherwise. Treat model changes in production like DDIC changes with
> conversions: review them.

### 4.4 Hybrid testing

`cds bind` stores a reference to cloud service instances (not the secrets) in
`.cdsrc-private.json`; with `cds watch --profile hybrid` the local server uses
the cloud HDI container, XSUAA, destinations and so on (SRC-CAP-009). This is
the fastest feedback loop for HANA-specific behaviour.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  CDS["db/*.cds<br/>srv/*.cds"] -->|"cds build"| GEN["gen/db<br/>.hdbtable .hdbview<br/>.hdiconfig"]
  SRC["db/src<br/>native artefacts"] --> GEN
  GEN -->|"HDI deployer<br/>(cds deploy --to hana<br/>or MTA hdb module)"| HDI[("HDI container<br/>in SAP HANA Cloud")]
  APP["CAP service app<br/>(@cap-js/hana)"] -->|"service binding<br/>(runtime user)"| HDI
  DEV["Local cds watch<br/>--profile hybrid"] -->|"cds bind"| HDI
```

## 6. Business use cases

- Persist supplier confirmations, notes and attachments metadata outside
  S/4HANA.
- Store store-level requests and their workflow states.
- Cache reference data from S/4HANA for fast lookups.

## 7. Technical use cases

- HANA-specific features: full-text search, spatial or vector types, calculation
  views exposed through CAP (as facades), table functions for complex logic.
- Shared HANA Cloud instance with separate HDI containers per app or tenant.

## 8. Step-by-step implementation

1. **Add HANA**: `cds add hana` (SRC-CAP-009). This adds `@cap-js/hana` and
   sets HANA as the production database.
2. **Build**: `cds build --production` and inspect `gen/db/src/gen`.
3. **Deploy DB only (optional)**: log in with `cf login`, then
   `cds deploy --to hana` creates an `hdi-shared` service instance (if missing),
   deploys the artefacts and binds the project for hybrid use.
4. **Hybrid test**: `cds watch --profile hybrid`. Check that your CSV initial
   data appears (initial data in `db/data` is deployed; decide whether this is
   wanted in production).
5. **Add security and MTA**: `cds add xsuaa,mta` (or `ias`), optionally
   `cds add workzone` / `html5-repo` for UIs (SRC-CAP-010).
6. **Deploy all**: `cds up` (runs `mbt build` and `cf deploy`), or call those
   tools yourself in a CI pipeline.
7. **Verify**: open the service URL through the app router or Work Zone; test
   with real role collections.

## 9. Code examples

### Example 1: commands for the HANA path

| Attribute | Value |
| --- | --- |
| SAP product | CAP CLI (@sap/cds-dk), cf CLI, mbt |
| Target release | @sap/cds-dk 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | HANA Cloud instance; entitlement for `hana` / `hdi-shared`; logged-in cf CLI |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Command options change between CAP versions; check `cds help` |
| Verification | Documentation-verified but unexecuted (SRC-CAP-009, SRC-CAP-010) |

```bash
cds add hana                    # adds @cap-js/hana and production config
cds build --production          # generates gen/db with HDI artefacts
cds deploy --to hana            # deploy DB model to an hdi-shared container
cds watch --profile hybrid      # run locally against the HANA Cloud container

cds add xsuaa,mta               # security and MTA descriptor
cds up                          # mbt build + cf deploy of the whole app
```

### Example 2: package.json database configuration (excerpt)

| Attribute | Value |
| --- | --- |
| SAP product | CAP Node.js |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | `@cap-js/hana`, `@cap-js/sqlite` |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | `cds add hana` writes the canonical form; this is a hand-written sketch |
| Verification | Illustrative or pseudocode |

```json
{
  "dependencies": { "@sap/cds": "^10", "@cap-js/hana": "^3" },
  "devDependencies": { "@cap-js/sqlite": "^3" },
  "cds": {
    "requires": {
      "[production]": { "db": "hana" }
    }
  }
}
```

### Example 3: native HANA artefact next to CDS (sketch)

| Attribute | Value |
| --- | --- |
| SAP product | SAP HANA Cloud HDI with CAP |
| Target release | HANA Cloud current |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | Table generated for `scm.commit.Commitments` (HDI name `SCM_COMMIT_COMMITMENTS`) |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | To use it from CAP, declare a matching entity with `@cds.persistence.exists` (see capire); exact naming rules depend on CAP configuration |
| Verification | Illustrative or pseudocode |

```sql
-- db/src/OPEN_QTY_BY_SUPPLIER.hdbview
VIEW "OPEN_QTY_BY_SUPPLIER" AS
  SELECT "SUPPLIERID",
         SUM("REQUESTEDQUANTITY") AS "OPENQUANTITY"
    FROM "SCM_COMMIT_COMMITMENTS"
   WHERE "STATUS_CODE" = 'O'
   GROUP BY "SUPPLIERID"
```

## 10. Explanation of the code

- `cds deploy --to hana` is convenient for development; production deployments
  should run through MTA (or Helm on Kyma) so database and app versions move
  together.
- The `[production]` profile keeps SQLite for local runs and HANA in the cloud.
- Native artefacts are a last resort: they bind you to HANA. Prefer CDS views
  and CQL; use native artefacts for features CDS cannot express.

## 11. Diagrams

See section 5.

## 12. Best practices

- One HDI container per app and stage (and per tenant in SaaS).
- Use hybrid testing before every model change that touches HANA-specific
  behaviour.
- Keep initial data (CSV) for code lists; do not deploy test data to
  production.
- Review schema changes like DDIC changes; plan migrations.
- Stop non-production HANA Cloud instances when idle if your plan allows it
  (cost; see [commercial models](../08-BTP/06-btp-commercial-models-and-cost.md)).

## 13. Common mistakes

| Mistake | Correction |
| --- | --- |
| Committing `.cdsrc-private.json` or `default-env.json` | Add to `.gitignore`; they reference or contain credentials |
| Production CSV test data | Move test data to `test/data` |
| Different behaviour SQLite vs HANA (collation, functions) | Hybrid-test before release |
| HANA Cloud instance stopped | Start it in HANA Cloud Central before deployment |

## 14. Anti-patterns

- Writing raw SQL strings in handlers for things CQL can express.
- Sharing one HDI container between unrelated apps.
- Using HANA Cloud as a copy of the S/4HANA database.

## 15. Performance considerations

CQL is pushed down to HANA; avoid N+1 loops in handlers; select only required
columns; add indexes only after measuring (HANA column store needs fewer
secondary indexes than row stores). See
[code push-down](../07-HANA-Performance/01-code-pushdown.md) for the same
principle in ABAP.

## 16. Security considerations

- Runtime access uses technical users from the service binding; end users never
  connect to HANA directly.
- Row-level security is enforced by CAP (`@restrict`), not by HANA analytic
  privileges, unless you add them deliberately.
- Keep `cds bind` references and generated credential files out of Git.

## 17. Testing strategies

Unit tests on SQLite for speed; selected integration tests in hybrid mode
against HANA; end-to-end tests after MTA deployment.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Deployment fails in the `db-deployer` module | Deployer logs (`cf logs <db-deployer> --recent`), artefact errors, container privileges |
| Table not found at runtime | Wrong binding, artefact not deployed, naming mismatch for native objects |
| Hybrid run uses SQLite | Profile not active; check `cds env get requires.db --profile hybrid` |

## 19. Alternatives and trade-offs

| Database | When |
| --- | --- |
| HANA Cloud | Default for SAP-centric production apps, HANA features, SAP integration |
| PostgreSQL (BTP resource provider / hyperscaler) | Cost or skill reasons, no HANA-specific needs |
| SQLite | Development and tests only |

## 20. Real-world enterprise scenarios

The supplier commitments app uses one HANA Cloud instance per landscape stage
with one HDI container per app; planners query open quantities through a CDS
view, and a native view supports a reporting tool that reads the container
through a dedicated read-only binding.

## 21. Hands-on exercises

1. Take the CAP project from the overview, run `cds build --production` and read
   the generated `.hdbtable` files.
2. Deploy to an HDI container in a trial or free tier account and run in hybrid
   mode.
3. Add an element to an entity, redeploy, and observe the change.

## 22. Exercises with reference solutions

**Exercise A.** Why does the app work locally but fail with "no database" in
Cloud Foundry?

*Solution:* The production profile expects `db: hana`, but the app is not bound
to an HDI container (MTA resource missing or deployment of the hdb module
failed). Check the MTA resources and bindings.

**Exercise B.** Where would you put a HANA calculation view used by the app?

*Solution:* In `db/src` as a native artefact deployed into the same HDI
container, then expose it in CAP through an entity annotated with
`@cds.persistence.exists`.

## 23. Interview questions and answers

1. **What is an HDI container?** An isolated deployment target in HANA with its
   own schema and technical users, filled with design-time artefacts by the HDI
   deployer.
2. **How does CAP create HANA tables?** `cds build` generates HDI artefacts from
   CDS entities; the deployer creates them (SRC-CAP-009).
3. **What is hybrid testing?** Running the app locally while bound to cloud
   services such as the HDI container (`cds bind`, `--profile hybrid`).
4. **How is the database deployed in production?** As the `hdb` module of an MTA
   (or a job in Kyma), together with the app.
5. **Why not use SQLite in production?** It is for development; production needs
   a managed, scalable database such as HANA Cloud or PostgreSQL.

## 24. Mastery checklist

- [ ] I can switch a CAP project from SQLite to HANA Cloud.
- [ ] I can explain HDI containers and generated artefacts.
- [ ] I can run hybrid tests and deploy with MTA.

## 25. Related topics

- [CAP overview](01-cap-overview.md) (SAP-CAP-OVERVIEW-001)
- [CAP CDS vs ABAP CDS](02-cap-cds-vs-abap-cds.md) (SAP-CAP-CDS-VS-ABAP-CDS-001)
- [Consuming S/4HANA APIs](04-cap-consuming-s4hana-apis.md) (SAP-CAP-REMOTE-S4-001)
- [Runtimes compared](../08-BTP/02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [Identity and security](../08-BTP/04-btp-identity-and-security.md) (SAP-BTP-IDENTITY-SECURITY-001)
- [Code push-down](../07-HANA-Performance/01-code-pushdown.md) (SAP-HANA-PUSHDOWN-001)

## 26. Official documentation and references

SRC-CAP-009 (Using SAP HANA Cloud), SRC-CAP-010 (Deploy to Cloud Foundry),
SRC-CAP-001, SRC-CAP-004, SRC-CAP-015.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the flow and commands; Medium for native artefact
  integration details.
- Verified against: SRC-CAP-009, SRC-CAP-010.
- Not verified: generated HDI object naming for the example; whether every HANA
  Cloud plan can be stopped.
