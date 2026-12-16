---
id: SAP-INT-SUITE-001
title: "SAP Integration Suite capabilities and current naming: Cloud Integration, API Management, Event Mesh, advanced event mesh, Integration Advisor, Edge Integration Cell"
domain: INT
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-INT-OVERVIEW-001
related_topics:
  - SAP-INT-OVERVIEW-001
  - SAP-INT-EVENTS-001
  - SAP-INT-PATTERNS-001
  - SAP-INT-SECURITY-001
  - SAP-INT-IDOC-RFC-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-BTP-SERVICES-001
  - SAP-AI-MCP-001
  - SAP-ARCH-LANDSCAPE-001
deployment_models:
  - BTP_CLOUD_FOUNDRY
  - S4HANA_PUBLIC_CLOUD
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_ON_PREMISE
  - ECC
minimum_release: "SAP Integration Suite (cloud service, continuous delivery); SAP Learning course content version 2610 used for naming"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 8
tags: [integration-suite, cloud-integration, cpi, api-management, event-mesh, advanced-event-mesh, integration-advisor, trading-partner-management, edge-integration-cell, open-connectors, migration-assessment, pi-po-migration, mcp-gateway, agent-gateway]
aliases: [CPI, SAP Cloud Platform Integration, HCI, SAP Integration Suite, AEM, Edge Integration Cell, ISA-M, PI/PO migration]
sources: [SRC-INT-001, SRC-INT-002, SRC-ARCH-010, SRC-ARCH-012, SRC-INT-009, SRC-INT-010]
---

# SAP Integration Suite: capabilities and current naming

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours |
| Market relevance | Very high - PI/PO migration and cloud integration projects create strong demand for Integration Suite skills |
| Future relevance | High - SAP's strategic integration platform |
| Clean Core relevance | Indirect: middleware keeps mappings and partner logic out of the ERP core |
| Products and releases | SAP Integration Suite (cloud), Edge Integration Cell (customer-managed runtime) |
| Deployment models | BTP (Cloud Foundry environment); integrates all S/4HANA editions and ECC |

> **Release note:** At Sapphire 2026 SAP renamed SAP BTP to **SAP Business AI Platform** (SRC-ARCH-010).
> Integration Suite is delivered as a service of that platform. Older material says "SAP BTP"; both names
> refer to the same platform in this knowledge base.

## 1. Executive summary

SAP Integration Suite is SAP's integration platform as a service. It bundles several **capabilities** that a
customer activates in one tenant (SRC-INT-001):

| Capability | Former / informal names | Purpose |
| --- | --- | --- |
| **Cloud Integration** | CPI, HCI, SAP Cloud Platform Integration | Process integration: integration flows (iFlows) with adapters, routing, mapping, scripting |
| **API Management** | APIM | Expose, secure, throttle, analyse and publish APIs; developer portal (API Business Hub Enterprise) |
| **Event Mesh** (capability) | - | Broker for queues and topics inside the Integration Suite tenant (SRC-INT-002) |
| **Integration Advisor** | - | Machine-learning assisted B2B message implementation guidelines (MIG) and mapping guidelines (MAG) |
| **Trading Partner Management** | TPM | Partner profiles and agreements for B2B scenarios (works with Integration Advisor) |
| **Open Connectors** | - | Pre-built connectors to third-party SaaS APIs (SAP Learning states more than 170) |
| **Integration Assessment** | ISA-M based | Methodology and tool to pick the right integration style and technology |
| **Migration Assessment** and **Migration Tool** | - | Analyse SAP PI/PO content and migrate it to Cloud Integration |

Related but separate services (SRC-INT-001):

- **SAP Event Mesh** (standalone service) and **SAP Integration Suite, advanced event mesh** (distributed broker
  mesh) - see SAP-INT-EVENTS-001.
- **SAP Edge Integration Cell**: a **hybrid deployment option** of Integration Suite. Design and monitoring
  stay in the cloud; execution runs in a customer-managed private landscape (Kubernetes) close to on-premise
  systems.

New in 2025-2026 (SRC-INT-001): an **MCP Gateway** that creates customer-managed MCP servers from APIs and an
**Agent Gateway** for agent-to-agent (A2A) scenarios with Joule agents and customer agents. Both are young;
verify availability and licensing before planning.

The main business driver is the end of SAP Process Orchestration maintenance: SAP NetWeaver 7.5
(including PI/PO) has mainstream maintenance until end of 2027 with optional extended maintenance until end
of 2030 (SRC-ARCH-012).

## 2. Learning objectives

1. Name each Integration Suite capability and its purpose with current naming.
2. Decide when to use Cloud Integration, API Management, Event Mesh or advanced event mesh.
3. Explain Edge Integration Cell and when it is required.
4. Plan a PI/PO migration with Migration Assessment and the Migration Tool.
5. Explain where an ABAP developer touches Integration Suite.

## 3. Prerequisites

- [Integration landscape and decision guide](01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001).
- Basic BTP account model (SAP-BTP-ACCOUNT-MODEL-001 in 08-BTP) is helpful.

## 4. Conceptual explanation

### 4.1 Cloud Integration

Integration flows connect a **sender** to one or more **receivers** through steps: content modifier, router,
splitter, aggregator, message mapping, XSLT, Groovy or JavaScript scripts, request-reply, idempotent process
call, exception subprocess, data store and JMS queues. Adapters include SOAP, IDoc, RFC (receiver), OData,
HTTP(S), AMQP, SFTP, Mail, SuccessFactors, Ariba and many more. Quality of service options: **Best Effort**,
**Exactly Once** and **Exactly Once In Order** (SRC-INT-001).

> **Recommended practice:** Use JMS queues (or the Event Mesh capability) to decouple sender from receiver
> for asynchronous scenarios; this is how Cloud Integration achieves retries and exactly-once semantics.
> JMS capacity is limited per tenant; the Migration Tool's pipeline concept uses a small number of shared
> queues for that reason (SRC-INT-001).

### 4.2 API Management

API Management places an **API proxy** in front of a backend (S/4HANA OData, REST service, iFlow). Policies
add authentication, quota, spike arrest, caching, transformation and logging. **Products** bundle APIs for
consumers; the **developer portal** (API Business Hub Enterprise) lets developers discover APIs and obtain keys.
Analytics show usage and errors.

Typical S/4HANA use: expose a RAP OData V4 API to partners with OAuth, quotas and a partner-facing portal,
without opening the S/4HANA system directly.

### 4.3 Event Mesh capability versus standalone services

| Offering | Where it lives | Note |
| --- | --- | --- |
| Event Mesh capability | Inside the Integration Suite tenant | Same functionality as the standalone service, different implementation (SRC-INT-002) |
| SAP Event Mesh | Standalone service | Queues, topics, AMQP, MQTT, REST |
| Advanced event mesh | Standalone service | Distributed broker mesh across hybrid and multi-cloud |

### 4.4 Integration Advisor and Trading Partner Management

Integration Advisor uses **type systems** (for example UN/EDIFACT, ANSI X12, SAP IDoc, SAP S/4HANA APIs) to
build **message implementation guidelines** (MIG) per partner and **mapping guidelines** (MAG) between them,
with machine-learning proposals from a crowd-based knowledge base. Results can be exported as runtime
artefacts for Cloud Integration (and for PI/PO) (SRC-INT-001). Trading Partner Management stores partner
profiles and agreements and generates the runtime configuration for B2B flows.

### 4.5 Edge Integration Cell

Edge Integration Cell is a **runtime** that customers operate in their own Kubernetes environment (on-premise
or a private cloud). Integration content is designed, deployed and monitored from the cloud tenant, but
messages are processed inside the customer network (SRC-INT-001). Reasons to use it:

- Data must not leave the corporate network (regulation, data residency).
- On-premise to on-premise integration (A2A) where routing through the public cloud adds latency and risk.
- Replacement of PI/PO for ground-to-ground scenarios.

> **Technical restriction:** Edge Integration Cell needs a supported Kubernetes platform and operations skills
> in the customer team. Check the supported platforms and the capability scope (not every adapter or
> capability may be available on the edge runtime) in current SAP documentation.

### 4.6 PI/PO migration

| Step | Tool | Output |
| --- | --- | --- |
| Inventory and evaluate | Migration Assessment | Each integration scenario rated "Ready to migrate", "Adjustment required" or "Evaluation required" (SRC-INT-001) |
| Choose target style | Integration Assessment (ISA-M) | Integration style and technology per interface |
| Migrate | Migration Tool | iFlows generated from PI/PO integrated configurations using templates |
| Test | Partner tools (SAP Learning names INT4 and Figaf, offered free for up to 12 months during migration) | Regression evidence |
| Decide runtime | Cloud or Edge Integration Cell | Deployment per scenario |

> **Expert judgment:** Treat a PI/PO migration as an **interface rationalisation** project, not a 1:1 copy.
> Typically a large share of legacy interfaces can be replaced by standard APIs, events or removed altogether.
> The other share migrates technically. Run the assessment early because the 2027 deadline drives
> consultant availability.

### 4.7 MCP Gateway and Agent Gateway

SAP Learning describes an **MCP Gateway** in Integration Suite that turns APIs into customer-managed MCP servers
for AI agents, with governance aligned to the SAP API Policy, and an **Agent Gateway** for agent-to-agent
communication that exposes Joule agents and lets customers bring their own agents (SRC-INT-001). The SAP API
Policy restricts AI agents that plan and run API call sequences to SAP-endorsed architectures (SRC-INT-009,
SRC-INT-010), so these gateways are the endorsed route for agent access to SAP APIs.
See [ABAP and MCP](../18-AI-Engineering/02-abap-mcp-and-agentic-development.md) (SAP-AI-MCP-001).

> **Forecast:** Expect fast change in agent-related capabilities through 2027. Re-verify before every design
> decision.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph Cloud[Integration Suite tenant - cloud]
    DES[Design and monitoring UI]
    CI[Cloud Integration runtime]
    APIM[API Management]
    EMC[Event Mesh capability]
    IA[Integration Advisor + TPM]
  end
  subgraph Customer[Customer network]
    EIC[Edge Integration Cell runtime]
    CC[Cloud Connector]
    S4[S/4HANA on-premise / PCE]
    LEG[Legacy systems]
  end
  DES --> CI
  DES -. deploy and monitor .-> EIC
  CI -- via Cloud Connector --> CC --> S4
  EIC --> S4
  EIC --> LEG
  APIM --> CI
  APIM -- via Cloud Connector --> CC
  EXT[Partners and SaaS] --> APIM
  EXT --> CI
```

The **Cloud Connector** is the reverse-invoke tunnel from BTP to on-premise systems; its configuration is
covered in [BTP connectivity](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md)
(SAP-BTP-CONNECTIVITY-001).

## 6. Business use cases

- **Retail:** POS transactions from stores to S/4HANA and to a customer data platform; article and price
  distribution to e-commerce.
- **Purchasing:** EDI orders and invoices with suppliers using Integration Advisor and TPM.
- **Supply chain:** carrier status updates via APIs; logistics service provider integration.
- **HR and finance:** SuccessFactors to S/4HANA employee replication; bank statement and payment file
  exchange.

## 7. Technical use cases

- Protocol mediation (SOAP to REST, IDoc to JSON).
- API facade with OAuth and quotas in front of S/4HANA.
- Fan-out of events to non-SAP systems.
- Replacement of PI/PO integrated configurations.

## 8. Step-by-step implementation

1. Provision Integration Suite in a subaccount and **activate capabilities** needed (Cloud Integration, API
   Management, and so on).
2. Set up **Cloud Connector** for on-premise backends.
3. Create **credentials and keystore entries** in the tenant (security material).
4. Build the iFlow from a **prepackaged integration content** package where available (many SAP-to-SAP
   scenarios exist on the Business Accelerator Hub); otherwise design your own.
5. Add **exception subprocesses**, idempotency and logging policy.
6. Deploy, test, then transport through tenants (TMS or CTS+; verify current options).
7. Monitor in the tenant's Monitor and in SAP Cloud ALM integration monitoring (SAP-INT-PATTERNS-001).

## 9. Code examples

### 9.1 Groovy script for a Cloud Integration step (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Integration Suite, Cloud Integration |
| Target release | Current |
| ABAP language version | n/a |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | Example iFlow with a Groovy script step |
| Required released APIs | Cloud Integration script API (`com.sap.gateway.ip.core.customdev.util.Message`) |
| Clean Core | n/a (middleware) |
| Known limitations | Script API classes and available libraries depend on the runtime version; verify |
| Verification | Illustrative or pseudocode |

```groovy
import com.sap.gateway.ip.core.customdev.util.Message
import groovy.json.JsonSlurper

// Reads the CloudEvent body, stores id and source as properties for an idempotent process call
Message processData(Message message) {
    def body  = message.getBody(String)
    def event = new JsonSlurper().parseText(body)

    if (!event?.id || !event?.source) {
        throw new IllegalArgumentException("Not a CloudEvent: id or source missing")
    }
    message.setProperty("eventKey", "${event.source}:${event.id}")
    message.setProperty("businessPartner", event?.data?.BusinessPartner ?: "")
    return message
}
```

### 9.2 API proxy policy outline (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Integration Suite, API Management |
| Target release | Current |
| ABAP language version | n/a |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | Example API proxy `PartnerOrders_v1` in front of a RAP OData V4 service |
| Required released APIs | None on S/4HANA beyond the exposed service |
| Clean Core | Level A on the S/4HANA side if the exposed service is a released or custom RAP API |
| Known limitations | Policy XML syntax is not reproduced; this is a design outline |
| Verification | Illustrative or pseudocode |

```text
Proxy:        /partner/orders/v1  ->  target: S/4HANA OData V4 service (via Cloud Connector)
PreFlow:      VerifyOAuthToken (client credentials, scope orders.read)
              Quota: 1,000 calls per partner per hour
              SpikeArrest: 20 per second
              AssignMessage: add header x-correlation-id if missing
Conditional:  GET only for partners with product "Orders-Read"; POST requires scope orders.write
PostFlow:     Remove backend headers (server, sap-* debug headers)
FaultRules:   Map backend 5xx to 502 with a neutral error body; log correlation id
Analytics:    Report per partner, per operation, error rate
```

## 10. Explanation of the code

- **9.1** prepares data for the idempotent process call step; it validates the envelope and fails fast on
  malformed input so that the exception subprocess can route it to an error queue.
- **9.2** shows the typical policy chain: authenticate, limit, normalise, and hide backend details.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Integration requirement] --> B{API exposure to many consumers?}
  B -- yes --> C[API Management in front of backend]
  B -- no --> D{Mapping, routing, protocol change, partner B2B?}
  D -- yes --> E[Cloud Integration iFlow]
  D -- no --> F{Fan-out of business events?}
  F -- yes --> G[Event Mesh capability / standalone / AEM]
  F -- no --> H[Direct API call from the application]
  E --> I{Must run inside customer network?}
  I -- yes --> J[Edge Integration Cell]
  I -- no --> K[Cloud runtime]
```

## 12. Best practices

1. Start from **prepackaged content** before building iFlows.
2. Keep **business logic in the application**, mappings and routing in the middleware.
3. Standardise **exception subprocesses**, logging levels and error queues across iFlows.
4. Use API Management for any API exposed outside the company.
5. Version iFlows and APIs; never break consumers silently.
6. Store credentials only in the tenant's security material.

## 13. Common mistakes

| Mistake | Fix |
| --- | --- |
| Copying every PI/PO interface 1:1 | Assess and rationalise first |
| Logging full payloads in production | Use trace only temporarily; data protection |
| Business rules in Groovy scripts | Move rules to the owning application |
| Ignoring JMS limits | Pipeline concept, Event Mesh, or AEM for volume |

## 14. Anti-patterns

- **Integration Suite as a hidden ERP:** long-running stateful processes and master data stores in iFlows.
- **Point-to-point through middleware:** one iFlow per sender-receiver pair with no reuse.
- **Unprotected exposure:** S/4HANA services published to the internet through Cloud Integration without API
  Management policies.

## 15. Performance considerations

- Large payloads: stream, split and avoid DOM parsing of huge XML.
- Tenant sizing and message limits depend on the service plan and licence (verify).
- Use Edge Integration Cell for high-volume ground-to-ground flows.

## 16. Security considerations

- OAuth or certificates for inbound; principal propagation where user context matters (SAP-INT-SECURITY-001).
- Keystore management and certificate expiry monitoring.
- Restrict tenant roles (developer versus operator).
- Data residency: choose region; use Edge Integration Cell when data must stay on-premise.

## 17. Testing strategies

- Simulation and trace in the iFlow designer during development.
- Regression testing for migrations with dedicated tools (SRC-INT-001 names INT4 and Figaf).
- Contract tests for APIs published through API Management.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Message failed in iFlow | Monitor > message processing log; set log level to trace briefly |
| Receiver unreachable on-premise | Cloud Connector resources and location ID |
| 401 from S/4HANA | Credential artefact; communication user; certificate mapping |
| Messages stuck in JMS | Retry settings, receiver errors, queue capacity |

## 19. Alternatives and trade-offs

| Alternative | When |
| --- | --- |
| Direct API calls between applications | Few systems, simple mapping |
| SAP PI/PO | Only until migration (maintenance end 2027, extended to 2030, SRC-ARCH-012) |
| Third-party iPaaS | Company standard; check SAP API Policy compliance and SAP-provided content gaps |
| SAP Build Process Automation | Human workflow, not message integration |

## 20. Real-world enterprise scenarios

**PI/PO to Integration Suite in retail.** A retailer with several hundred PI interfaces ran Migration
Assessment, removed obsolete interfaces, replaced article distribution IDocs with events and APIs for new
channels, migrated store and finance interfaces with the Migration Tool, and placed high-volume POS traffic on
Edge Integration Cell in its own data centre.

**Partner API program.** A wholesaler exposes order status and price APIs from S/4HANA through API Management
with a developer portal for customers, OAuth client credentials and per-customer quotas.

## 21. Hands-on exercises

1. In a trial or sandbox tenant, build an iFlow: HTTPS sender, content modifier, Groovy script (9.1),
   OData receiver.
2. Create an API proxy with a quota policy and test it.
3. Analyse a sample PI/PO scenario list and classify it with the three Migration Assessment outcomes.

## 22. Exercises with reference solutions

**Exercise A.** A bank file exchange must never leave the company network. Which runtime?
*Solution:* Edge Integration Cell; design in the cloud, process on-premise.

**Exercise B.** A partner needs read access to order status. Which capabilities?
*Solution:* RAP or released OData API in S/4HANA, Cloud Connector, API Management proxy with OAuth and quota,
developer portal for onboarding.

## 23. Interview questions and answers

1. **Name the main Integration Suite capabilities.** Cloud Integration, API Management, Event Mesh, Integration
   Advisor, Trading Partner Management, Open Connectors, Integration Assessment, Migration Assessment and
   Migration Tool.
2. **What is Edge Integration Cell?** A customer-managed runtime of Integration Suite; design and monitoring in
   the cloud, processing in the customer landscape.
3. **What are the QoS options?** Best Effort, Exactly Once, Exactly Once In Order.
4. **How do you migrate from PI/PO?** Migration Assessment, ISA-M decisions, Migration Tool, regression tests,
   runtime choice.
5. **When does PI/PO maintenance end?** NetWeaver 7.5 mainstream end of 2027, extended until end of 2030
   (SRC-ARCH-012).
6. **Difference between API Management and Cloud Integration?** APIM governs exposure and consumption of APIs;
   Cloud Integration transforms and routes messages.
7. **What does Integration Advisor produce?** MIGs and MAGs with ML proposals, exportable to runtime artefacts.
8. **What are the MCP Gateway and Agent Gateway?** New capabilities for AI agent access to APIs and
   agent-to-agent communication within SAP-endorsed architectures.
9. **Where does an ABAP developer meet Integration Suite?** Exposing RAP APIs, IDoc and proxy interfaces,
   consuming events, error analysis across ABAP and middleware.
10. **Why not put business rules in iFlows?** They become invisible to application owners, hard to test and
    duplicated.

## 24. Mastery checklist

- [ ] I can name and place every capability.
- [ ] I can explain Edge Integration Cell use cases.
- [ ] I can outline a PI/PO migration.
- [ ] I can design an API Management facade for a RAP service.

## 25. Related topics

- [Integration landscape and decision guide](01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001)
- [Event-driven architecture](04-event-driven-architecture.md) (SAP-INT-EVENTS-001)
- [Patterns, error handling and monitoring](07-integration-patterns-error-handling-monitoring.md) (SAP-INT-PATTERNS-001)
- [BTP connectivity](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)

## 26. Official documentation and references

- SAP Learning: Integration Suite capabilities (SRC-INT-001) and Event Mesh capability (SRC-INT-002).
- SAP API Policy and overview (SRC-INT-009, SRC-INT-010).
- Maintenance strategy for NetWeaver 7.5 (SRC-ARCH-012); platform renaming (SRC-ARCH-010).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-high for capability names (SAP Learning course version 2610); medium for Edge
  Integration Cell scope and new agent gateways.
- Not verified: current adapter scope on Edge Integration Cell, supported Kubernetes platforms, service plan
  limits, transport options, availability and licensing of MCP Gateway and Agent Gateway, Open Connectors
  connector count after the research date.
