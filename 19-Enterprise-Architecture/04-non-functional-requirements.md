---
id: SAP-EA-NFR-001
title: "Non-functional requirements for SAP extensions: performance, scalability, availability, reliability, security, upgrade stability, operability and cost"
domain: EA
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-EA-ROLE-001
  - SAP-ARCH-EXTENSIONS-001
related_topics:
  - SAP-EA-ROLE-001
  - SAP-EA-ADR-001
  - SAP-EA-FRAMEWORKS-001
  - SAP-EA-STAKEHOLDERS-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-EXTENSION-001
  - SAP-PATTERN-INTEGRATION-001
  - SAP-PATTERN-DATA-001
  - SAP-HANA-PUSHDOWN-001
  - SAP-HANA-SQL-ANALYSIS-001
  - SAP-CC-LEVELS-001
  - SAP-INT-PATTERNS-001
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY, BTP_KYMA]
minimum_release: not applicable
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 6
tags: [nfr, non-functional-requirements, performance, scalability, availability, reliability, disaster-recovery, security, upgrade-stability, cost-optimization, operability]
aliases: [NFR, quality attributes, quality requirements, -ilities]
sources: [SRC-CC-001, SRC-CC-002, SRC-CC-006, SRC-PATTERN-001, SRC-PATTERN-002, SRC-PATTERN-014, SRC-HANA-001, SRC-HANA-006, SRC-EA-001]
---

# Non-functional requirements for SAP extensions

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 6 hours |
| Market relevance | High - NFRs, scalability and availability appear in solution architect expectations (judgment) |
| Future relevance | High - cloud subscriptions make cost and upgrade stability explicit requirements |
| Clean Core relevance | High - upgrade stability is an NFR that the Clean Core levels measure (SRC-CC-001) |
| Products and releases | S/4HANA (all editions), SAP Business AI Platform (formerly SAP BTP) runtimes |
| Deployment models | All S/4HANA and platform runtimes |

> **Technical restriction:** No figure in this module is an SAP benchmark or SLA. Example
> targets are labelled as examples. Availability and recovery commitments for SAP cloud
> services are in each service's contract documents; check them for the services you use.

## 1. Executive summary

Functional requirements say **what** an extension does; non-functional requirements (NFRs)
say **how well**: how fast, how much, how often available, how safe, how stable across
upgrades, how expensive to run. Most production problems in SAP extensions are NFR failures:
a batch that no longer fits its window, an interface that duplicates documents after a retry,
an enhancement that breaks in an upgrade, a side-by-side app whose subscription costs
exceed its value.

An NFR is useful only if it is **measurable, owned and tested**. This module gives a
catalogue of NFR categories for SAP extensions, metrics and example targets for each, the SAP
design levers that influence them (code pushdown, asynchronous processing with bgPF, delta
data movement, released APIs, idempotency), and a checklist to review a design.

## 2. Learning objectives

1. Write NFRs as measurable statements with owner and verification method.
2. Name the SAP design levers for each quality attribute.
3. Treat **upgrade stability** and **cost** as first-class NFRs.
4. Review an extension design against an NFR checklist and identify gaps.
5. Explain NFR trade-offs (for example data freshness versus source system load).

## 3. Prerequisites

[SAP-EA-ROLE-001](01-architect-roles-and-growth-path.md);
[SAP-ARCH-EXTENSIONS-001](../01-SAP-Architecture/03-extension-architecture.md).

## 4. Conceptual explanation

### 4.1 Anatomy of a good NFR

Template: **"[Scope] shall [quality] [measure] under [conditions], verified by [method]; owner
[role]."**

Example: "The article enrichment app shall display the worklist of 500 articles in at most
2 seconds for 95 % of requests with 50 concurrent users, verified by a load test in the
quality system with production-like data; owner: technical lead." (Example target.)

Bad: "The app must be fast and highly available."

### 4.2 The NFR catalogue for SAP extensions

| Category | Typical metric | Example target (illustrative) | Main SAP levers |
| --- | --- | --- | --- |
| Response time | p95 latency per operation | Worklist < 2 s at p95 | CDS design, code pushdown, paging, avoid N+1 reads, buffering |
| Throughput / batch window | Documents per hour; job duration | 200,000 items in < 60 min | Parallelisation, application jobs, bgPF, set-based SQL |
| Scalability | Behaviour at 2x/3x volume | Linear up to 3x season peak | Stateless design, partitioned processing, delta instead of full loads |
| Availability | % of agreed service time | Same as S/4HANA for on-stack; documented per service for side-by-side | On-stack shares S/4HANA availability; side-by-side adds dependencies |
| Reliability / data integrity | Lost or duplicated messages; failed processes | 0 duplicates; failed messages visible within 15 min | Transactional consistency (RAP save sequence), idempotency, retries, monitoring |
| Recovery (RPO / RTO) | Max data loss; max restore time | RPO 15 min, RTO 4 h (example) | Platform backup/DR offerings; replay of events or deltas |
| Data freshness | Age of data at consumer | IBP stock by 05:30 on 99 % of days | CDC delta, events, schedules |
| Security | Authorization coverage; findings | No unauthorised read of cost prices | PFCG/CDS access control, principal propagation, technical users |
| Upgrade stability | Findings after upgrade; Clean Core level | Level A by default; 0 unplanned breaks | Released APIs, ABAP Cloud, ATC clean core checks, changelog (SRC-CC-001, SRC-CC-002, SRC-CC-006) |
| Operability / supportability | Mean time to detect and repair | Errors visible in a monitor with business key | Application logs, job monitoring, AIF or similar, alerting |
| Maintainability / testability | Unit test coverage of logic; review findings | Core logic covered by ABAP Unit | Layered design, test doubles, Clean ABAP |
| Cost | Run cost per month; cost per transaction | Within approved budget | On-stack vs side-by-side, message volumes, data storage, licences |
| Compliance | Audit findings | Personal data deletion supported | Data retention, logging, information lifecycle |

### 4.3 Upgrade stability as an NFR

For S/4HANA extensions the most valuable NFR is often: **"No custom object breaks in an SAP
upgrade without a planned change."** The Clean Core level concept measures exactly this
property: Level A extensions use only released APIs with stability contracts, and the risk
rises from B to D (SRC-CC-001). ATC clean core checks and the changelog for SAP objects make
it testable before an upgrade (SRC-CC-002, SRC-CC-006).

| NFR statement | Verification |
| --- | --- |
| New extensions are Level A unless an ADR approves otherwise | ATC clean core variant in blocking mode at transport release |
| Every Level C/D object has an exemption with retirement trigger | Exemption report vs ADR log |
| Upgrade impact of Level C objects is known before the upgrade | Changelog check against used objects |

### 4.4 Availability: on-stack versus side-by-side

An on-stack extension is available exactly when S/4HANA is. A side-by-side extension depends
on the platform runtime, its database, connectivity (for example Cloud Connector for
on-premise systems), identity services and the S/4HANA APIs it calls. The **composite
availability** of a chain of dependencies is roughly the product of their availabilities; a
chain is less available than its weakest link (general reliability engineering principle).

> **Expert judgment:** When a business process must work whenever S/4HANA works (for example
> goods receipt), prefer on-stack, or design the side-by-side part so the core process does
> not wait for it (asynchronous, events). Put side-by-side logic on the critical path only when
> its availability is agreed and monitored.

### 4.5 Reliability: consistency, idempotency and retries

Reliability problems in SAP integrations usually come from three gaps:

1. **Non-atomic side effects:** a message is sent although the database change is rolled back,
   or vice versa. Fix: emit side effects in the save sequence (RAP business events, bgPF
   started in the save sequence; bgPF processes only start after `COMMIT WORK`,
   SRC-PATTERN-001). See [pattern P10](../31-Architecture-Patterns/03-integration-and-event-patterns.md).
2. **Duplicates after retries:** the sender retries after a timeout, the receiver processes
   twice. Fix: idempotency keys ([pattern P12](../31-Architecture-Patterns/03-integration-and-event-patterns.md)).
3. **Silent failures:** failed processing nobody sees. Fix: monitoring with business keys and
   ownership.

### 4.6 Performance and scalability levers

| Lever | Use when | Reference |
| --- | --- | --- |
| Code pushdown (CDS, ABAP SQL, AMDP as last resort) | Data-intensive logic | [SAP-HANA-PUSHDOWN-001](../07-HANA-Performance/01-code-pushdown.md) |
| SQL analysis tools | Finding the real bottleneck before tuning | [SAP-HANA-SQL-ANALYSIS-001](../07-HANA-Performance/02-sql-performance-analysis.md), SRC-HANA-001, SRC-HANA-006 |
| Asynchronous processing (bgPF) | Long work triggered by a user action | SRC-PATTERN-001, [pattern P16](../31-Architecture-Patterns/04-data-and-processing-patterns.md) |
| Application jobs | Scheduled mass processing | SRC-PATTERN-002 |
| Delta instead of full data movement | Recurring extraction and replication | [SAP-CDS-CDC-001](../05-CDS/06-cds-extraction-and-cdc.md), SRC-PATTERN-014 |
| Read models (CDS) | Read-heavy UIs and reports | [pattern P13](../31-Architecture-Patterns/04-data-and-processing-patterns.md) |

### 4.7 Cost as an NFR

Cost drivers differ by pattern (judgment; prices are volatile and not given here):

| Pattern | Cost drivers to estimate |
| --- | --- |
| On-stack ABAP Cloud extension | Development and test effort; no new runtime; shares S/4HANA capacity |
| Side-by-side on the platform | Runtime and database subscriptions, connectivity, identity, operations team skills |
| Event-driven integration | Broker service plan and message volumes; mediation in Cloud Integration |
| Data replication | Target storage and compute; replication capacity (for example Datasphere data integration hours); source load |
| Middleware | Message-based or capacity-based licence metrics |

Always estimate **total cost of ownership over several years**, including operations and the
cost of keeping up with upgrades. A cheap Level D enhancement can be the most expensive option
over five years (judgment).

## 5. Internal working: how NFRs flow through a project

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  BR[Business drivers] --> NFR[NFR catalogue<br/>measurable, owned]
  NFR --> ADR[ADRs<br/>options evaluated against NFRs]
  ADR --> DES[Technical design]
  DES --> TEST[NFR tests<br/>load, failover, security]
  TEST --> MON[Production monitoring<br/>same metrics]
  MON -. feedback .-> NFR
```

The same metric should appear in the NFR, the test and the production monitor. If the NFR is
"data by 05:30", the monitor alerts at 05:00 if the load is not finished.

## 6. Business use cases

- Season peak in fashion retail: three times normal purchase order and goods movement volume;
  batch windows and interfaces must scale.
- Store replenishment: data freshness drives stock-outs; a late IBP feed is a business loss.
- Regulatory audit: security and traceability NFRs (who changed what, when).

## 7. Technical use cases

- Choosing synchronous OData versus events for PIM updates based on freshness and coupling.
- Sizing an application job and its parallelisation for mass article updates.
- Deciding on federation versus replication for analytics based on source load and latency.

## 8. Step-by-step: building an NFR catalogue for an extension

1. Collect business drivers: volumes (normal, peak, growth), timing, criticality.
2. For each category in 4.2, write zero or more NFR statements with the template from 4.1.
3. Assign owners and verification methods.
4. Check feasibility with quick estimates (for example rows times bytes for data volumes; job
   duration from a sample run).
5. Use the NFRs as evaluation criteria in ADRs.
6. Plan NFR tests in the test strategy and monitoring in the operations concept.
7. Review NFRs after go-live with real measurements.

## 9. Example: NFR catalogue for an article enrichment extension

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Private Edition (example) |
| Target release | 2023 or higher (example) |
| ABAP language version | Not applicable (requirements document) |
| Deployment model | S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects only |
| Required released APIs | Not applicable |
| Clean Core | Target Level A |
| Known limitations | All numbers are illustrative |
| Verification | Illustrative or pseudocode |

```text
NFR-01 Response time: worklist of up to 500 generic articles opens in <= 2 s (p95), 50 users.
       Verify: load test in QAS with copy of production article data. Owner: TL.
NFR-02 Throughput: mass upload of 10,000 attribute changes completes in <= 30 min.
       Verify: application job run with 10,000 rows. Owner: TL.
NFR-03 Freshness: approved changes reach the PIM in <= 15 min (p99).
       Verify: end-to-end test with timestamps; production monitor. Owner: integration architect.
NFR-04 Reliability: no change is lost or duplicated in the PIM; failed deliveries visible
       with article number within 15 min. Verify: fault injection test (PIM down 1 h). Owner: IA.
NFR-05 Security: only category managers of the article's merchandise category can edit;
       approvers cannot approve their own changes. Verify: authorization test cases. Owner: security.
NFR-06 Upgrade stability: Level A; ATC clean core variant without findings at release.
       Verify: ATC in blocking mode. Owner: clean core architect.
NFR-07 Operability: every failed job or message has an application log entry with article number.
       Verify: test cases + runbook review. Owner: TL.
NFR-08 Cost: no new runtime subscription; event broker volume within existing plan.
       Verify: architecture review. Owner: solution architect.
```

## 10. Explanation

NFR-03 and NFR-04 together force an asynchronous, idempotent, monitored integration design
(patterns P08-P12). NFR-06 rules out direct table writes and user exits. NFR-08 favours an
on-stack implementation over a new side-by-side runtime. The NFRs therefore make the
architecture decision almost by themselves, which is their purpose.

## 11. Diagrams

Composite availability of a side-by-side chain (conceptual):

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  U[User] --> APP[Side-by-side app]
  APP --> DB[(App database)]
  APP --> ID[Identity service]
  APP --> CC[Connectivity / Cloud Connector]
  CC --> S4[S/4HANA API]
```

Each arrow is a dependency whose failure stops the request unless the design tolerates it.

## 12. Best practices

1. Write NFRs with numbers, conditions, owners and verification methods.
2. Include **upgrade stability** and **cost** in every catalogue.
3. Design for the **peak**, not the average (seasonal retail peaks are predictable).
4. Prefer **asynchronous** designs where the business tolerates latency; they isolate failures.
5. Make every asynchronous step **idempotent and observable**.
6. Test NFRs with production-like data volumes; performance in a nearly empty system proves
   nothing.
7. Align production monitoring with NFR metrics.

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| NFRs copied from a template without numbers | Nobody can test or reject a design |
| Testing performance with small data | Surprises at go-live |
| Ignoring the source system load of extraction | S/4HANA dialog response degrades during loads |
| Treating side-by-side as "free" | Subscription and operations cost appears after go-live |
| No owner for failed messages | Business finds errors weeks later |

## 14. Anti-patterns

- **"Five nines" by default:** demanding extreme availability for non-critical extensions,
  which drives cost without benefit.
- **Retry without idempotency:** retries that create duplicate purchase orders.
- **Synchronous chains:** UI waits for S/4HANA, which waits for an external system.
- **Monitoring by business complaint.**

## 15. Performance considerations

Measure before tuning; most ABAP-on-HANA performance problems are data access problems
(see [SAP-HANA-SQL-ANALYSIS-001](../07-HANA-Performance/02-sql-performance-analysis.md)).
Architecture-level choices (delta vs full, async vs sync, read models) usually have more
effect than micro-optimisation.

## 16. Security considerations

Security NFRs must cover: authentication path (user or technical user), authorization model
(PFCG roles, CDS access control, platform role collections), data classification (personal
data, prices, costs), logging, and secrets handling for side-by-side apps. Replicated data
inherits no S/4HANA authorizations; the target must enforce its own (judgment).

## 17. Testing strategies

| NFR | Test |
| --- | --- |
| Response time, throughput | Load and volume tests with production-like data |
| Scalability | Tests at 2x and 3x expected peak |
| Reliability | Fault injection: target down, duplicate messages, partial failures |
| Recovery | Restore and replay tests |
| Security | Authorization test cases, penetration tests for exposed APIs |
| Upgrade stability | ATC clean core checks; changelog checks before upgrade |
| Operability | Runbook walkthroughs, alert tests |

## 18. Debugging and troubleshooting

| Symptom | NFR gap | Investigation |
| --- | --- | --- |
| Batch overruns at month end | Throughput not designed for peak | Job logs, SQL trace, parallelisation design |
| Duplicates in target system | Idempotency missing | Message IDs, retry configuration |
| Extension broken after upgrade | Level C/D dependency | ATC results, changelog, ADR log |
| Unexpected platform bill | Cost NFR missing | Usage metrics per service |

## 19. Alternatives and trade-offs

| Trade-off | Option A | Option B |
| --- | --- | --- |
| Freshness vs source load | Real-time replication / events | Scheduled delta |
| Consistency vs decoupling | On-stack synchronous logic | Asynchronous events (eventual consistency) |
| Cost vs availability | Single-region side-by-side | Multi-region with failover |
| Speed of delivery vs upgrade stability | Classic enhancement | Released API / ABAP Cloud |

## 20. Real-world enterprise scenario

A retailer's nightly IBP load overran its window during the season peak. The NFR "data by
05:30" had never been written down; the design used full loads sized for average volume. The
remedy: write the NFR, switch stock and purchase order extraction to delta, add parallel
processing, and alert at 05:00. The NFR then became the acceptance criterion for every later
change to the feed. (Illustrative composite scenario.)

## 21. Hands-on exercises

1. Write an NFR catalogue for an interface you support, with at least eight statements.
2. For one side-by-side extension, draw its dependency chain and list what happens when each
   dependency fails.
3. Calculate the yearly run-cost drivers (not prices) for an event-driven versus a polling
   design of the same interface.

## 22. Exercises with reference solutions

**Exercise.** Rewrite "The interface must be reliable" as measurable NFRs.

*Reference solution:* "No purchase order message is lost: every message accepted by the
middleware is either processed or visible as failed within 15 minutes (verified by fault
injection)." "No duplicates: reprocessing the same message ID does not create a second
document (verified by sending each test message twice)." "Failed messages have an owner
(purchasing support) and a documented reprocessing procedure."

**Exercise.** Which NFRs push towards on-stack and which towards side-by-side?

*Reference solution:* On-stack: transactional consistency with core data, availability equal to
S/4HANA, low run cost, low latency to core data. Side-by-side: independent lifecycle and
scaling, non-ABAP skills, multi-system scope, isolation of load from the core.

## 23. Interview questions and answers

1. **Q: What is an NFR?** A: A measurable quality requirement (performance, availability,
   security, upgrade stability, cost) with conditions, owner and verification.
2. **Q: Why is upgrade stability an NFR in S/4HANA projects?** A: Because extensions that use
   non-released objects break in upgrades; Clean Core levels and ATC make the risk measurable
   (SRC-CC-001, SRC-CC-002).
3. **Q: How does a side-by-side extension change availability?** A: It adds dependencies
   (runtime, database, connectivity, identity, APIs); composite availability is lower unless
   the design tolerates failures.
4. **Q: How do you prevent duplicate documents in asynchronous integration?** A: Idempotency
   keys checked by the receiver, plus transactional emission at the sender.
5. **Q: What is RPO and RTO?** A: Recovery point objective (maximum acceptable data loss) and
   recovery time objective (maximum acceptable restore time).
6. **Q: How do you test scalability?** A: Load and volume tests at multiples of expected peak
   with production-like data, watching resource and response curves.
7. **Q: Name three levers to shorten a batch window.** A: Set-based processing and pushdown,
   parallelisation (application jobs, bgPF), delta instead of full processing.
8. **Q: How do you make cost an NFR?** A: Agree a run-cost budget and cost drivers per pattern;
   evaluate options with total cost of ownership over several years.
9. **Q: What is the relation between NFRs and monitoring?** A: The production monitor should
   measure the same metric the NFR states.
10. **Q: Why does replicated data need its own authorization design?** A: The target does not
    inherit S/4HANA authorizations; it must enforce access itself.

## 24. Mastery checklist

- [ ] I write NFRs with numbers, conditions, owners and verification.
- [ ] I include upgrade stability and cost every time.
- [ ] I can name SAP levers for performance, reliability and scalability.
- [ ] I can explain composite availability of side-by-side designs.
- [ ] I have planned NFR tests and matching production monitors.

## 25. Related topics

[SAP-EA-ADR-001](03-architecture-decision-records.md),
[SAP-PATTERN-CATALOGUE-001](../31-Architecture-Patterns/01-pattern-catalogue-overview.md),
[SAP-PATTERN-INTEGRATION-001](../31-Architecture-Patterns/03-integration-and-event-patterns.md),
[SAP-PATTERN-DATA-001](../31-Architecture-Patterns/04-data-and-processing-patterns.md),
[SAP-HANA-PUSHDOWN-001](../07-HANA-Performance/01-code-pushdown.md),
[SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md).

## 26. Official documentation and references

| Source ID | Supports |
| --- | --- |
| SRC-CC-001, SRC-CC-002, SRC-CC-006 | Upgrade stability via Clean Core levels, ATC, changelog |
| SRC-PATTERN-001 | bgPF transactional behaviour, retries |
| SRC-PATTERN-002 | Application jobs |
| SRC-PATTERN-014 | Replication options and their source footprint |
| SRC-HANA-001, SRC-HANA-006 | Performance analysis tools |
| SRC-EA-001 | Requirements and risk catalogues in SAP's EA Methodology |

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. SAP facts are sourced; the catalogue, example targets and trade-offs are
  expert judgment.
- Not verified: SLA values of individual SAP cloud services (deliberately not stated).
