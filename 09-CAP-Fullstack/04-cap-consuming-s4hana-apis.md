---
id: SAP-CAP-REMOTE-S4-001
title: "Consuming S/4HANA APIs and events from CAP: remote services, SAP Cloud SDK, mocking and hybrid testing"
domain: CAP
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-CAP-OVERVIEW-001
  - SAP-BTP-CONNECTIVITY-001
related_topics:
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-HANA-SERVICE-001
  - SAP-CAP-RAP-DECISION-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-BTP-SERVICES-001
  - SAP-CLOUD-RELEASED-APIS-001
  - SAP-RAP-EVENTS-001
deployment_models:
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "@sap/cds 10.x; SAP Cloud SDK JS 4.x / Java 5.x; S/4HANA with released OData APIs"
clean_core_status: level_a
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 6
tags: [cap, remote-services, cds-import, odata-v2, odata-v4, openapi, asyncapi, sap-cloud-sdk, destination, business-accelerator-hub, api-business-partner, mocking, hybrid-testing, events, s4hana-business-events, resilience, side-by-side]
aliases: [CAP remote service, cds import, consuming S/4HANA from CAP, SAP Cloud SDK, CAP mock remote services]
sources: [SRC-CAP-008, SRC-CAP-007, SRC-CAP-006, SRC-CAP-010, SRC-CAP-012, SRC-CAP-016, SRC-CAP-017, SRC-BTP-018, SRC-BTP-020, SRC-RAP-025]
---

# Consuming S/4HANA APIs and events from CAP

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 6 hours |
| Market relevance | Very high - this is the core of every CAP side-by-side extension |
| Future relevance | High |
| Clean Core relevance | Very high - only released APIs and events keep the extension Level A |
| Products and releases | CAP remote services; SAP Cloud SDK for JavaScript 4.x (4.10.0 observed) and for Java 5.x (5.35.0 observed) (SRC-CAP-017, SRC-CAP-016) |
| Deployment models | BTP Cloud Foundry, Kyma; S/4HANA any edition as back end |

## 1. Executive summary

CAP treats an external API exactly like a local service. The workflow
(SRC-CAP-008):

1. **Find a released API** on the SAP Business Accelerator Hub (for S/4HANA:
   OData V2/V4, SOAP, events) and download its metadata (EDMX for OData,
   OpenAPI JSON for REST, AsyncAPI for events).
2. **Import** it: `cds import <file> --as cds`. CAP writes a CDS model to
   `srv/external/` and registers the service under `cds.requires` with the right
   `kind` (`odata-v2`, `odata`, `rest`).
3. **Use it** with `cds.connect.to('<name>')` and CQL, or project remote
   entities into your own service and delegate reads.
4. **Develop with mocks**: without credentials, CAP mocks the remote service
   locally (optionally with CSV data), so you can build without an S/4HANA
   system.
5. **Bind to the real system** through a **destination** in production, and in
   hybrid mode for tests. Under the hood CAP uses the **SAP Cloud SDK**
   connectivity layer, which handles destinations, the Connectivity service and
   principal propagation.

Events work the same way: import the event definitions, subscribe with
`srv.on('<event>')`, and configure a messaging service (SRC-CAP-012).

## 2. Learning objectives

1. Find and import a released S/4HANA API into CAP.
2. Configure profiles so the app uses mocks locally and destinations in the
   cloud.
3. Delegate queries to the remote service and combine remote and local data.
4. Explain where the SAP Cloud SDK fits and when to use it directly.
5. Consume S/4HANA business events in CAP.

## 3. Prerequisites

- [CAP overview](01-cap-overview.md).
- [Connectivity](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md)
  for destinations, Cloud Connector and principal propagation.
- [Released APIs](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)
  for what "released" means on the S/4HANA side.

## 4. Conceptual explanation

### 4.1 Remote service kinds

| Kind | Protocol | Import from |
| --- | --- | --- |
| `odata-v2` | OData V2 (many classic S/4HANA APIs, for example API_BUSINESS_PARTNER) | EDMX |
| `odata` | OData V4 (newer RAP-based S/4HANA APIs) | EDMX |
| `rest` | REST/OpenAPI | `cds import --openapi` / OpenAPI JSON |
| messaging | Events | `cds import --asyncapi` |

`cds import` also has options for data products and RFC (with the `@sap/cds-rfc`
plugin) according to the current capire documentation (SRC-CAP-008).

### 4.2 Three integration patterns

| Pattern | Description | Use |
| --- | --- | --- |
| Delegation | Your service exposes a projection on the remote entity; an `on('READ')` handler forwards the query | Value helps, read-only remote data in your UI |
| Mash-up | Your entity has an association to a remote entity; you read local data and enrich it with remote data | Commitments enriched with supplier names |
| Replication / caching | Events or scheduled jobs copy needed remote data into local tables | High read volume, offline needs, joins in the database |

> **Recommended practice:** Start with delegation and mash-up. Replicate only
> when performance or availability requires it, and then prefer event-driven
> replication of the minimum fields needed.

### 4.3 Where the SAP Cloud SDK fits

The SAP Cloud SDK (Java and JavaScript) provides destination retrieval,
connectivity (including on-premise and principal propagation), resilience
(timeouts, retries, circuit breakers) and typed clients generated from API
metadata. CAP uses its connectivity modules internally for remote services. Use
the SDK **directly** when you call APIs outside CAP's remote service model (for
example a non-OData API with special headers), or in non-CAP applications.
CAP's deploy guide lists the Cloud SDK packages for remote calls
(`@sap-cloud-sdk/connectivity`, `http-client`, `resilience`) (SRC-CAP-010).

### 4.4 Authentication to the back end

The destination decides how CAP authenticates: principal propagation for
on-premise user propagation, OAuth flows for cloud targets, technical users
otherwise (SRC-BTP-018, SRC-BTP-020, SRC-CAP-006). CAP forwards the user token
when the call happens in a user request context.

### 4.5 Events from S/4HANA

S/4HANA publishes business events (in ABAP Cloud as RAP business events, see
[RAP business events](../06-RAP/07-business-events.md)). CAP imports the
AsyncAPI description and handles events in `srv.on('<EventName>', msg => ...)`.
The messaging service is configured under `cds.requires.messaging`; capire
names SAP Cloud Application Event Hub as the default offering, with Event Mesh
and Advanced Event Mesh as alternatives (SRC-CAP-012). SAP has published how
S/4HANA integrates with Advanced Event Mesh (SRC-RAP-025).

## 5. Internal working and architecture

```mermaid
sequenceDiagram
  participant UI as Fiori elements
  participant SRV as CommitmentService (CAP)
  participant DB as HANA Cloud
  participant RS as Remote service API_BUSINESS_PARTNER
  participant SDK as Cloud SDK connectivity
  participant S4 as S/4HANA (via destination / Cloud Connector)
  UI->>SRV: GET Commitments?$expand=supplier
  SRV->>DB: SELECT commitments
  SRV->>RS: SELECT A_Supplier where Supplier in (...)
  RS->>SDK: resolve destination, add auth
  SDK->>S4: OData V2 GET (principal propagation)
  S4-->>SRV: suppliers
  SRV-->>UI: commitments + supplier names
```

## 6. Business use cases

- Show supplier names and addresses from S/4HANA in a supplier portal.
- Create a confirmation in S/4HANA when a supplier confirms (through a released
  API that supports the write operation).
- React to "purchase order changed" events to update local commitment records.

## 7. Technical use cases

- Value help for suppliers with delegation.
- Combined list of local and remote data via mash-up.
- Event-driven cache of S/4HANA master data fields.

## 8. Step-by-step implementation

1. On the SAP Business Accelerator Hub, find the API (for example "Business
   Partner (A2X)", technical name API_BUSINESS_PARTNER) and download the EDMX.
   Check that the API is available for your S/4HANA edition and release.
2. `cds import API_BUSINESS_PARTNER.edmx --as cds` (SRC-CAP-008).
3. Inspect `srv/external/API_BUSINESS_PARTNER.cds` and the generated
   `cds.requires` entry in `package.json`.
4. Add a projection or association in your service (Example 2).
5. Run `cds watch`: the remote service is mocked; add CSV files in
   `srv/external/data/` for mock data (path per capire).
6. Configure the destination for production (Example 1) and create the
   destination in the subaccount (see Connectivity module).
7. Hybrid test: `cds bind -2 <xsuaa-instance>,<destination-instance>` and
   `cds watch --profile hybrid`, against a reachable system (cloud systems are
   easiest; on-premise needs the connectivity tunnel, see capire for options).
8. Add `cds add destination connectivity` (with `xsuaa` or `ias`) for the MTA
   resources, then deploy (SRC-CAP-008, SRC-CAP-010).

## 9. Code examples

### Example 1: remote service configuration with profiles

| Attribute | Value |
| --- | --- |
| SAP product | CAP Node.js |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | `srv/external/API_BUSINESS_PARTNER.cds` from `cds import`; destination `S4HANA` |
| Required released APIs | API_BUSINESS_PARTNER |
| Clean Core | Level A |
| Known limitations | `destinationOptions` keys per capire; verify for your version |
| Verification | Documentation-verified but unexecuted (SRC-CAP-008) |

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
          },
          "destinationOptions": { "selectionStrategy": "alwaysProvider", "useCache": true }
        }
      }
    }
  }
}
```

### Example 2: delegation and mash-up in a CAP service

| Attribute | Value |
| --- | --- |
| SAP product | CAP Node.js |
| Target release | @sap/cds 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY, BTP_KYMA |
| Required objects | Service `CommitmentService` with entities `Commitments` and `Suppliers` (see 30-Code-Examples/cap) |
| Required released APIs | API_BUSINESS_PARTNER |
| Clean Core | Level A |
| Known limitations | `A_Supplier`, `Supplier`, `SupplierName` per the API metadata as commonly documented; check your EDMX. No paging of the `in` list for very large result sets. |
| Verification | Illustrative or pseudocode |

```javascript
const cds = require('@sap/cds');

module.exports = class CommitmentService extends cds.ApplicationService {
  async init() {
    const { Commitments, Suppliers } = this.entities;
    const bupa = await cds.connect.to('API_BUSINESS_PARTNER');

    // Delegation: value help / list of suppliers comes straight from S/4HANA
    this.on('READ', Suppliers, (req) => bupa.run(req.query));

    // Mash-up: add supplier names to commitments after reading them locally
    this.after('READ', Commitments, async (rows) => {
      const list = Array.isArray(rows) ? rows : [rows];
      const ids = [...new Set(list.map(r => r.supplierId).filter(Boolean))];
      if (!ids.length) return;
      const suppliers = await bupa.run(
        SELECT.from('API_BUSINESS_PARTNER.A_Supplier')
              .columns('Supplier', 'SupplierName')
              .where({ Supplier: { in: ids } })
      );
      const names = Object.fromEntries(suppliers.map(s => [s.Supplier, s.SupplierName]));
      for (const r of list) r.supplierName = names[r.supplierId];   // needs a virtual element in the model
    });

    return super.init();
  }
};
```

### Example 3: consuming an S/4HANA business event

| Attribute | Value |
| --- | --- |
| SAP product | CAP Node.js with a messaging service |
| Target release | @sap/cds 10.x; messaging plugin per capire (for example @cap-js/event-broker) |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | Imported AsyncAPI model for the purchase order events; messaging configuration |
| Required released APIs | The S/4HANA business event you subscribe to (look up its exact name and payload on the SAP Business Accelerator Hub) |
| Clean Core | Level A |
| Known limitations | Service and event names below are placeholders, not verified SAP names |
| Verification | Illustrative or pseudocode |

```javascript
const cds = require('@sap/cds');

module.exports = async () => {
  // Placeholder names: replace with the service and event names created by 'cds import --asyncapi'
  const poEvents = await cds.connect.to('PurchaseOrderEvents');
  const { Commitments } = cds.entities('scm.commit');

  poEvents.on('PurchaseOrderChanged', async (msg) => {
    const { PurchaseOrder } = msg.data;                // payload field per the AsyncAPI spec
    await UPDATE(Commitments).set({ status_code: 'O' }).where({ purchaseOrder: PurchaseOrder });
  });
};
```

## 10. Explanation of the code

- The `[production]` block means: locally there are no credentials, so CAP
  mocks the service; in production the destination is used.
- `bupa.run(req.query)` forwards the incoming CQL query (already translated to
  the remote entity) to S/4HANA: filters, `$top` and `$select` are passed on.
- The mash-up reads all supplier IDs in one remote call instead of one call per
  row, avoiding the classic N+1 problem.
- Event handlers receive `msg.data` with the event payload; do idempotent
  updates because events can be delivered more than once.

## 11. Diagrams

See section 5. Pattern choice:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Need S/4HANA data in CAP] --> B{Read-only, on demand?}
  B -->|Yes| C{Shown together with local data?}
  C -->|No| DEL[Delegation]
  C -->|Yes| MASH[Mash-up in after handler]
  B -->|No, frequent joins or offline| REP[Event-driven replication of minimal fields]
  A --> W{Need to write?}
  W -->|Yes| API[Call released API write operation;<br/>handle errors and compensation]
```

## 12. Best practices

- Use **released APIs only** (Business Accelerator Hub); check the API state
  (released, deprecated) and the edition.
- **One destination name** across stages.
- Batch remote reads; use `$select`.
- Add **resilience** (timeouts, retries with backoff) for remote calls,
  especially writes; the Cloud SDK resilience package helps.
- Make event handlers **idempotent**.
- Keep **mock data** realistic and in Git for fast tests.

## 13. Common mistakes

| Mistake | Correction |
| --- | --- |
| Calling S/4HANA once per row | Collect keys and read with `in` |
| Using an API that is not released for the edition | Check the Business Accelerator Hub |
| Hard-coding `sap-client` in code | Destination property `URL.headers.sap-client` or query |
| No user context for principal propagation (background job) | Use a technical destination for jobs |
| Ignoring CSRF for writes in direct SDK calls | CAP remote services handle CSRF for OData writes; check when using the SDK directly |

## 14. Anti-patterns

- Building a custom RFC in S/4HANA to read tables for CAP: not clean.
- Copying whole S/4HANA tables into HANA Cloud "for performance" without a
  replication design.
- Synchronous chains of several remote calls in one user request.

## 15. Performance considerations

Remote calls dominate latency. Reduce round trips, cache reference data with
expiry, use `$batch` where supported, and monitor with the telemetry plugin.

## 16. Security considerations

Prefer user propagation for dialogue scenarios; restrict technical users;
validate remote data before persisting; never expose remote credentials to the
UI. See [Identity and security](../08-BTP/04-btp-identity-and-security.md).

## 17. Testing strategies

- Mock-based unit tests (automatic).
- Contract tests: keep the imported EDMX in Git and re-import when the API
  changes; review diffs.
- Hybrid tests against a sandbox S/4HANA or the Business Accelerator Hub
  sandbox where available.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Remote service returns mock data in the cloud | `[production]` profile not active or credentials missing |
| 401/403 from S/4HANA | Destination authentication, user mapping, back-end authorisations |
| 404 | Wrong `path` or service not active in the back end |
| Timeouts | Cloud Connector, network, large payloads; add `$top`/`$select` |

## 19. Alternatives and trade-offs

| Option | When |
| --- | --- |
| CAP remote services | Default in CAP apps |
| SAP Cloud SDK directly | Special APIs, non-CAP apps, typed clients |
| Integration Suite in between | Mapping, orchestration, many consumers, B2B |
| Events | Change notifications, decoupling |

## 20. Real-world enterprise scenarios

1. **Supplier portal:** delegation for supplier value help, mash-up for names,
   writes of confirmations to S/4HANA through a released purchase order API
   (verify which API and operation support the confirmation in your release).
2. **Retail:** article master attributes cached in CAP via events; store requests
   joined locally with cached attributes.

## 21. Hands-on exercises

1. Import API_BUSINESS_PARTNER, run with mock data, and build a value help.
2. Implement the mash-up and verify that only one remote call is made per list
   request (use debug logging).
3. Configure a destination to a sandbox system and test in hybrid mode.

## 22. Exercises with reference solutions

**Exercise A.** Why does the app return mock suppliers after deployment?

*Solution:* The remote service has no credentials in production: the
`[production]` profile is not set (NODE_ENV / CDS_ENV), or the destination
configuration or bindings are missing. Check `cds env get requires.API_BUSINESS_PARTNER`
in the running app.

**Exercise B.** Choose a pattern: planners need to filter commitments by
supplier country (stored in S/4HANA) across 50,000 commitments.

*Solution:* Delegation or mash-up cannot filter efficiently across that volume.
Replicate the supplier country (minimal fields) into a local table via events
or a scheduled job and filter in the database.

## 23. Interview questions and answers

1. **How do you add an S/4HANA API to CAP?** Download the metadata from the
   Business Accelerator Hub and run `cds import` (SRC-CAP-008).
2. **What happens locally without an S/4HANA system?** CAP mocks the remote
   service automatically.
3. **How does CAP know where the system is in production?** Through a
   destination configured under `credentials.destination`.
4. **What is the SAP Cloud SDK's role?** Connectivity, destination handling,
   resilience and typed clients; used by CAP internally and usable directly.
5. **Delegation vs mash-up vs replication?** On-demand forwarding, enrichment
   of local data, or local copies for volume and joins.
6. **How do you keep the extension clean core compliant?** Use only released
   APIs and events; no custom access to S/4HANA tables.
7. **How do you consume S/4HANA events?** Import AsyncAPI, configure messaging,
   subscribe with `srv.on` (SRC-CAP-012).

## 24. Mastery checklist

- [ ] I can import, mock and configure a remote service.
- [ ] I can implement delegation and mash-up without N+1 calls.
- [ ] I can explain the destination and authentication path.
- [ ] I can consume an event.

## 25. Related topics

- [CAP overview](01-cap-overview.md) (SAP-CAP-OVERVIEW-001)
- [CAP with HANA Cloud](03-cap-service-with-hana-cloud.md) (SAP-CAP-HANA-SERVICE-001)
- [CAP vs RAP decision](07-cap-vs-rap-decision.md) (SAP-CAP-RAP-DECISION-001)
- [Connectivity](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [Core developer services](../08-BTP/05-btp-core-developer-services.md) (SAP-BTP-SERVICES-001)
- [Released APIs](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) (SAP-CLOUD-RELEASED-APIS-001)
- [RAP business events](../06-RAP/07-business-events.md) (SAP-RAP-EVENTS-001)

## 26. Official documentation and references

SRC-CAP-008 (Consuming Services), SRC-CAP-007 (Calesi), SRC-CAP-006 (outbound
auth), SRC-CAP-010 (deploy), SRC-CAP-012 (events), SRC-BTP-018, SRC-BTP-020,
SRC-RAP-025.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the import/mock/destination flow; Medium for event
  configuration details.
- Verified against: SRC-CAP-008, SRC-CAP-010, SRC-CAP-012.
- Not verified: field names of API_BUSINESS_PARTNER in the example; exact event
  names; whether the SRC-CAP-008 GitHub page mirrors the current capire page
  exactly.
