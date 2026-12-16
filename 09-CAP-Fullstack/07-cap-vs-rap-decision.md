---
id: SAP-CAP-RAP-DECISION-001
title: "CAP vs RAP: decision matrix for ABAP developers, and when to learn JavaScript, TypeScript, Java and Python"
domain: CAP
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-CAP-OVERVIEW-001
  - SAP-RAP-OVERVIEW-001
related_topics:
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-CDS-VS-ABAP-CDS-001
  - SAP-CAP-REMOTE-S4-001
  - SAP-CAP-UI5-FIORI-001
  - SAP-CAP-TOOLING-001
  - SAP-BTP-RUNTIMES-001
  - SAP-BTP-EXTENSION-DECISION-001
  - SAP-RAP-OVERVIEW-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-CAREER-PATHS-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
minimum_release: "RAP: S/4HANA 2022 or higher / BTP ABAP environment; CAP: @sap/cds 10.x, CAP Java 5.x"
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 6
tags: [cap, rap, decision-matrix, abap-cloud, btp-abap-environment, cloud-foundry, kyma, side-by-side, on-stack, skills, javascript, typescript, java, python, career, architecture-decision-record, clean-core]
aliases: [RAP vs CAP, CAP or RAP, which SAP programming model, ABAP developer learn JavaScript]
sources: [SRC-CAP-001, SRC-CAP-002, SRC-CAP-008, SRC-CAP-013, SRC-CAP-019, SRC-BTP-008, SRC-BTP-011, SRC-BTP-027, SRC-CLOUD-006, SRC-CC-001, SRC-ARCH-010]
---

# CAP vs RAP: decision matrix for ABAP developers

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 6 hours (reading, plus one decision record exercise) |
| Market relevance | Very high - "RAP or CAP?" is asked in nearly every BTP architecture workshop and many interviews |
| Future relevance | High - SAP invests in both and positions them side by side (SRC-BTP-027) |
| Clean Core relevance | High - both can produce Level A extensions when they use released APIs |
| Products and releases | RAP (ABAP Cloud in S/4HANA and the BTP ABAP environment); CAP Node.js and Java on Cloud Foundry and Kyma |
| Deployment models | All S/4HANA editions (RAP on-stack), BTP ABAP environment, Cloud Foundry, Kyma |

> **Expert judgment:** This module is an architecture guide, not SAP policy.
> SAP documents both models as strategic and lets customers choose; the
> criteria and weights here are the author's synthesis from SAP documentation
> (SRC-CAP-001, SRC-CAP-002, SRC-BTP-011, SRC-CC-001) and project experience.

## 1. Executive summary

**RAP** (ABAP RESTful Application Programming Model) and **CAP** (Cloud
Application Programming Model) solve the same class of problem: building
transactional, OData-based business applications and APIs with CDS models,
generic CRUD and draft, declarative authorisation, and Fiori elements UIs. They
differ in **where they run, which languages they use, who operates them, and
how close they are to S/4HANA data**.

| | RAP | CAP |
| --- | --- | --- |
| Runs | Inside S/4HANA (on-stack) or in the BTP ABAP environment | Cloud Foundry or Kyma (any Node.js / Java host) |
| Language | ABAP (ABAP Cloud) | JavaScript/TypeScript or Java |
| Data access to S/4HANA | On-stack: local released CDS views and APIs in the same LUW; ABAP environment: remote | Always remote (released APIs, events) |
| Operations | SAP-operated stack (S/4HANA ops or ABAP environment) | You operate apps on a SAP-managed PaaS |

Short decision rules:

1. Logic that must run **inside the S/4HANA transaction** -> **RAP on-stack**.
2. **ABAP team**, side-by-side app on BTP -> **RAP in the ABAP environment**.
3. **JavaScript or Java team**, external users, non-SAP integrations, open-source
   libraries, SaaS for many customers, or Kubernetes operations -> **CAP**.
4. When both fit, pick the one your **team can build and operate best**, then
   check cost.

For the learner of this knowledge base: master **RAP first** (it builds directly
on S/4HANA and CDS experience and is the clean core default on-stack), then
learn **CAP Node.js** as the second model, because architects must evaluate
both and many BTP projects use CAP.

## 2. Learning objectives

1. Compare RAP and CAP concept by concept.
2. Apply a weighted decision matrix to a scenario and document the result.
3. Identify scenarios where only one of them is suitable.
4. Decide when JavaScript, TypeScript, Java or Python are worth learning for
   your role.

## 3. Prerequisites

- [CAP overview](01-cap-overview.md) and
  [RAP overview](../06-RAP/01-rap-overview-and-architecture.md).
- [Runtimes compared](../08-BTP/02-btp-runtimes-compared.md) and
  [On-stack vs side-by-side](../08-BTP/07-on-stack-vs-side-by-side-decision-guide.md).

## 4. Conceptual explanation

### 4.1 Concept-by-concept comparison

| Concept | RAP | CAP |
| --- | --- | --- |
| Data model | ABAP CDS view entities over DDIC tables | CAP CDS entities generating tables |
| Behaviour | Behavior definition (BDEF) + ABAP behavior pool | Service actions + JS/Java handlers |
| Transactional model | RAP managed/unmanaged with early/late numbering, save sequence, LUW | Request-scoped transactions on the database service; no ABAP LUW |
| Draft | `with draft` in BDEF | `@odata.draft.enabled` |
| Validations / determinations | Declared in BDEF, implemented in ABAP | `before` handlers, `@assert` annotations |
| Authorisation | DCL + authorisation master/instance checks with PFCG | `@requires` / `@restrict`, XSUAA or IAS/AMS |
| Service exposure | Service definition + binding (OData V2/V4, Web API) | Service definition + protocol adapters (OData V4 default, REST, others) |
| Events | RAP business events, event bindings | `emit` / `on` with messaging services |
| Calling other systems | Communication scenarios/arrangements, released client proxies | Remote services via `cds import` and destinations |
| Testing | ABAP Unit, CDS test double framework, EML-based tests | `cds.test` (Jest/Mocha), JUnit, mocking of remote services |
| Tooling | ADT in Eclipse | VS Code / BAS, cds-dk, Fiori tools |
| Lifecycle | Transports / gCTS / software components | Git, CI/CD, MTA or Helm |
| Extensibility for customers | C0 extension points, key-user and developer extensibility | `extend` in SaaS extension projects (MTX) |
| Multitenancy | ABAP environment multitenancy for SaaS (see SAP-CLOUD-BTP-ABAP-001) | Built-in multitenancy with MTX (SRC-CAP-019) |
| Ecosystem | ABAP, SAP-released classes and APIs | npm / Maven ecosystems, plugins (SRC-CAP-013) |

### 4.2 When an ABAP developer benefits from JavaScript, TypeScript, Java and Python

| Language | Benefit | Learn when | Priority for this learner profile |
| --- | --- | --- | --- |
| **JavaScript** | CAP Node.js handlers, UI5 controllers and extensions, Fiori elements extensions, app router customisation, many SAP samples and tutorials | As soon as you touch BTP side-by-side or Fiori extensions | **High** - learn the language basics listed in the CAP overview (section 4.8) |
| **TypeScript** | Type safety for larger CAP and UI5 code bases; CAP generates types (`cds-typer`), UI5 supports TypeScript | After JavaScript basics, when code grows beyond small handlers or the team mandates it | **Medium** |
| **Java** | CAP Java, SAP Cloud SDK for Java, enterprise Java teams, some SAP products and integration adapters | When your organisation or partner team standardises on Java, or you join a CAP Java project | **Low to medium** (as needed) |
| **Python** | AI and data work: SAP AI Core workloads, data science, notebooks, scripting automation, many AI SDKs; CF buildpack available | When you work on AI scenarios, data analysis, or automation around SAP (for example test data generation, API scripting) | **Medium** for architects interested in AI; low for pure application work |
| **SQL (HANA)** | Understanding push-down, HDI artefacts, analysing performance | Always useful; you already have a base from ABAP SQL | **Medium** |

> **Expert judgment:** For a path toward clean core architect or solution
> architect, the most valuable order is: RAP and ABAP Cloud (deepen), then
> JavaScript with CAP Node.js and Fiori elements, then enough Python to
> prototype AI and automation, then TypeScript. Learn Java only when a concrete
> project needs it. Architects do not need to be experts in every language, but
> they must read the code, estimate effort and judge risks in each model. See
> [Career paths](../20-Career-Market-Research/05-career-paths.md).

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph S4["S/4HANA"]
    RAPON["RAP on-stack<br/>(ABAP Cloud)"] --- S4DB[("S/4 DB:<br/>released CDS views")]
    API["Released OData APIs<br/>+ business events"]
  end
  subgraph BTP["SAP BTP"]
    RAPENV["RAP in ABAP environment"] --- HC1[("HANA Cloud<br/>(system DB)")]
    CAP["CAP on CF / Kyma"] --- HC2[("HANA Cloud<br/>HDI")]
  end
  RAPENV -->|"communication arrangement<br/>(remote, released APIs)"| API
  CAP -->|"remote service + destination<br/>(released APIs)"| API
  API -->|"events"| CAP
  API -->|"events"| RAPENV
```

Key observation: **RAP on-stack is the only option with local, same-LUW
access to S/4HANA business objects**. RAP in the ABAP environment and CAP are
both side-by-side and both integrate through released remote APIs and events.

## 6. Business use cases

| Use case | Recommendation | Reason |
| --- | --- | --- |
| Custom check during purchase order save | RAP on-stack (or released BAdI) | Same transaction |
| New custom business object closely tied to S/4 master data (for example quality notes on materials), internal users | RAP on-stack | Data proximity, S/4 roles, no extra platform |
| Supplier portal for external users | CAP or RAP in ABAP environment | External users and scaling; choose by skills |
| App combining S/4HANA, a carrier REST API and an ML model | CAP | Non-SAP libraries, REST, Python/AI integration |
| SaaS add-on for many S/4HANA customers | CAP (multitenancy) or ABAP environment SaaS | Both possible; CAP often chosen by JavaScript/Java partners |
| Central ATC / custom code analysis | ABAP environment | Only ABAP |
| Mobile-first app with offline needs | CAP + SAP Mobile Services, or SAP Build | Mobile ecosystem |

## 7. Technical use cases

- High read volume with caching and custom scaling -> CAP on Kyma or CF.
- Complex numbering, locking and save sequence identical to S/4 behaviour ->
  RAP.
- Event-driven microservice reacting to S/4HANA business events -> CAP (or RAP
  in the ABAP environment with event consumption).

## 8. Step-by-step decision procedure

1. **Placement first**: on-stack or side-by-side? Use
   [On-stack vs side-by-side](../08-BTP/07-on-stack-vs-side-by-side-decision-guide.md).
   On-stack means RAP; stop here.
2. **Check API availability**: list the released APIs and events the
   side-by-side app needs. If they do not exist, reconsider on-stack or a
   wrapper (see clean core decision trees).
3. **Score** the side-by-side options (RAP in ABAP environment, CAP Node.js, CAP
   Java) with the matrix in section 19.
4. **Check operations and cost**: who runs it, which runtime cost model (ABAP
   environment sizing units vs CF memory and HANA Cloud).
5. **Prototype the riskiest part** (for example principal propagation to the
   back end, or an event subscription) in the chosen model.
6. **Write an architecture decision record** with the matrix, risks and the
   exit strategy.

## 9. Code examples

### Example 1: the same action in RAP and CAP

| Attribute | Value |
| --- | --- |
| SAP product | RAP (ABAP Cloud) and CAP Node.js |
| Target release | S/4HANA 2022 or higher / BTP ABAP environment; @sap/cds 10.x |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT (RAP); BTP_CLOUD_FOUNDRY (CAP) |
| Required objects | RAP: BO `ZR_SCM_Commitment` with action `confirm` and parameter structure `ZD_SCM_CONFIRM` (example names, not SAP objects); CAP: service from 30-Code-Examples/cap |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Simplified; RAP part assumes a managed BO with field names as shown and `result [1] $self` |
| Verification | Illustrative or pseudocode |

RAP behavior definition excerpt and implementation:

```abap
" Behavior definition excerpt (managed BO)
" action confirm parameter ZD_SCM_CONFIRM result [1] $self;

METHOD confirm.
  READ ENTITIES OF zr_scm_commitment IN LOCAL MODE
    ENTITY Commitment FIELDS ( StatusCode ) WITH CORRESPONDING #( keys )
    RESULT DATA(commitments).

  LOOP AT commitments INTO DATA(commitment).
    IF commitment-StatusCode <> 'O'.
      APPEND VALUE #( %tky = commitment-%tky ) TO failed-commitment.
      APPEND VALUE #( %tky = commitment-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = 'Only open commitments can be confirmed' ) )
        TO reported-commitment.
      CONTINUE.
    ENDIF.
    DATA(param) = keys[ KEY id %tky = commitment-%tky ]-%param.
    MODIFY ENTITIES OF zr_scm_commitment IN LOCAL MODE
      ENTITY Commitment UPDATE FIELDS ( ConfirmedQuantity ConfirmedDate StatusCode )
      WITH VALUE #( ( %tky = commitment-%tky
                      ConfirmedQuantity = param-quantity
                      ConfirmedDate     = param-confirm_date
                      StatusCode        = 'C' ) ).
  ENDLOOP.

  READ ENTITIES OF zr_scm_commitment IN LOCAL MODE
    ENTITY Commitment ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(updated).
  result = VALUE #( FOR u IN updated ( %tky = u-%tky %param = u ) ).
ENDMETHOD.
```

CAP handler:

```javascript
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
```

## 10. Explanation of the code

- Both implement the same rule: only open commitments can be confirmed.
- RAP works on **sets of keys** with EML (`READ ENTITIES`, `MODIFY ENTITIES`)
  and reports problems through `failed` and `reported`; the framework controls
  the save sequence and the LUW.
- CAP works on **one request** with CQL; `req.reject` returns an HTTP error and
  the request transaction is rolled back.
- The RAP version is longer but gives mass-enabled, transactional behaviour
  aligned with S/4HANA; the CAP version is concise and runs anywhere CAP runs.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[New application or extension] --> B{Must run in S/4HANA<br/>transaction / LUW?}
  B -->|Yes| RON[RAP on-stack]
  B -->|No| C{Released remote APIs /<br/>events available?}
  C -->|No| D[Revisit: on-stack RAP, wrapper,<br/>or request API from SAP]
  C -->|Yes| E{Team skills}
  E -->|ABAP| F{Needs non-ABAP libraries,<br/>Kubernetes or Python?}
  F -->|No| RENV[RAP in ABAP environment]
  F -->|Yes| CAPN
  E -->|JavaScript| CAPN[CAP Node.js]
  E -->|Java| CAPJ[CAP Java]
```

## 12. Best practices

- Decide **placement before framework**.
- Use **one framework per application**; mixing RAP and CAP inside one app
  doubles skills and pipelines.
- Keep **released APIs** as the contract between S/4HANA and side-by-side apps,
  whichever framework you choose.
- Record the decision and revisit it when team skills or requirements change.

## 13. Common mistakes

| Mistake | Consequence |
| --- | --- |
| Choosing CAP for logic that must run in the S/4 transaction | Asynchronous workarounds, inconsistent data |
| Choosing RAP in the ABAP environment when the team only knows JavaScript | Slow delivery, poor quality |
| Assuming the ABAP environment can read S/4HANA tables directly | It cannot; it is remote like CAP |
| Ignoring operations | Nobody owns CF apps or Kyma workloads after go-live |
| "CAP is the future, RAP is legacy" (or vice versa) | Both are strategic; decide per scenario |

## 14. Anti-patterns

- **Duplicate implementation**: the same business object built once in RAP and
  once in CAP for different UIs.
- **Framework by fashion**: picking a model because of a conference keynote.
- **Distributed monolith**: many CAP microservices calling each other
  synchronously for what is one business object.

## 15. Performance considerations

- RAP on-stack avoids network hops and benefits from local push-down on S/4HANA
  data.
- CAP and the ABAP environment add remote latency for S/4HANA data; mitigate with
  batching, caching and events.
- CAP scales horizontally on CF/Kyma independently of S/4HANA; RAP on-stack
  shares S/4HANA capacity.

## 16. Security considerations

- RAP uses PFCG roles and DCL; users are S/4HANA users.
- CAP uses XSUAA/IAS; external users are possible without S/4HANA accounts, but
  then back-end calls need technical users or careful identity mapping.
- Both need authorisation tests per role.

## 17. Testing strategies

| | RAP | CAP |
| --- | --- | --- |
| Unit | ABAP Unit with test doubles for CDS and EML | `cds.test`, Jest, JUnit |
| Integration | Service consumption tests in the system | Hybrid tests against cloud services |
| UI | Fiori elements tests | Same |
| Pipeline | ATC, ABAP Unit in transport release or gCTS pipelines | CI with npm/Maven tests, MTA build |

## 18. Debugging and troubleshooting

RAP: ADT debugger, ABAP traces (ST05/SAT equivalents in ADT), RAP feature
checks. CAP: Node.js / Java debuggers in VS Code or BAS, `cf logs`, telemetry
plugin. A team must be fluent in the tools of the chosen model.

## 19. Alternatives and trade-offs: detailed decision matrix

Scores 1 (poor fit) to 5 (strong fit). Weights are examples for a typical
side-by-side or extension decision; adjust per project.

| # | Criterion | Weight | RAP on-stack | RAP in ABAP environment | CAP Node.js | CAP Java |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Same-LUW access to S/4HANA business data | 3 | 5 | 1 | 1 | 1 |
| 2 | Uses existing ABAP team skills | 3 | 5 | 5 | 2 | 2 |
| 3 | Uses JavaScript / Java team skills | 2 | 1 | 1 | 5 | 5 |
| 4 | External users (suppliers, customers) | 2 | 2 | 4 | 5 | 5 |
| 5 | Non-SAP and open-source libraries, REST APIs | 2 | 2 | 2 | 5 | 5 |
| 6 | Independent scaling from S/4HANA | 2 | 1 | 4 | 5 | 5 |
| 7 | Operational simplicity for an SAP basis/ABAP organisation | 2 | 5 | 4 | 3 | 3 |
| 8 | Multitenant SaaS for many customers | 1 | 1 | 4 | 5 | 5 |
| 9 | Alignment with S/4HANA lifecycle and transports | 1 | 5 | 3 | 2 | 2 |
| 10 | Kubernetes / container operations option | 1 | 1 | 1 | 5 | 5 |
| 11 | Strong static typing and enterprise Java tooling | 1 | 4 | 4 | 2 (3 with TypeScript) | 5 |
| 12 | Time to first prototype for a newcomer | 1 | 3 | 3 | 5 | 3 |
| 13 | AI-assisted development tooling maturity (Joule, MCP servers) | 1 | 3 | 3 | 4 | 4 |
| 14 | Platform cost when S/4HANA capacity already exists | 2 | 5 | 2 | 3 | 3 |

> **Expert judgment:** Scores reflect typical situations in December 2026; for
> example criterion 13 depends on fast-moving AI tooling (SAP Joule for ABAP and
> Build Code, CAP and Fiori MCP servers) and should be re-scored at each
> review. A weighted total gives guidance, not a verdict.

Worked example: an ABAP-only team building an internal approval app tightly
bound to S/4 purchasing data will score RAP on-stack highest; a mixed team
building an external supplier portal with a carrier API will score CAP Node.js
highest.

### 19.1 Coexistence and exit strategies

Most landscapes end up with both models, used for different applications. Three
rules keep that manageable (expert judgment):

1. **Released APIs and events are the seam.** Whether a side-by-side app is
   built in RAP (ABAP environment) or CAP, its contract with S/4HANA is the same
   set of released OData APIs and business events. Replacing one framework with
   the other later then changes only the side-by-side app, not S/4HANA.
2. **Keep the domain model documented in a neutral form.** CDS concepts
   (entities, associations, compositions, actions, annotations) map well between
   the two dialects (see [CAP CDS vs ABAP CDS](02-cap-cds-vs-abap-cds.md)), so a
   rewrite is a translation effort, not a redesign. Keep a diagram and glossary
   of the model in the architecture records.
3. **Standardise the UI layer on Fiori elements with OData V4.** Both models
   deliver it, so users see the same patterns and UI skills transfer.

A useful test in architecture reviews: "If this team changes in two years, can
the organisation still operate and extend this app?" If the answer is no for the
chosen model, either invest in skills or reconsider the choice.

## 20. Real-world enterprise scenarios

1. **Retail chain, ABAP team of eight, S/4HANA Private Cloud.** Store allocation
   requests by internal store managers who already have S/4 users. Decision:
   RAP on-stack with a Fiori elements app. CAP rejected: no JavaScript skills,
   no external users, data proximity needed for stock checks.
2. **Manufacturer, mixed team, supplier collaboration.** 2,000 external
   suppliers, integration with a supplier rating service via REST. Decision: CAP
   Node.js on CF, IAS for suppliers, principal propagation for buyers.
3. **Partner building an add-on product.** Team of Java developers, product sold
   to many customers. Decision: CAP Java, multitenant, on Kyma because the
   partner standardises on Kubernetes.
4. **Clean core programme.** Central decision guideline: on-stack RAP for
   process-coupled logic, ABAP environment for ABAP-skilled side-by-side apps,
   CAP for external-facing and integration-heavy apps.

## 21. Hands-on exercises

1. Implement the `confirm` action in both models (use a trial ABAP environment
   or S/4HANA sandbox for RAP and a local CAP project).
2. Fill the matrix for one real requirement you know and write a one-page
   decision record.
3. List the released APIs your side-by-side option would need and check their
   availability on the SAP Business Accelerator Hub.

## 22. Exercises with reference solutions

**Exercise A.** "Build a check that blocks saving a purchase order when the
supplier has an open quality issue stored in a new custom table." RAP or CAP?

*Solution:* The check must run during the purchase order save in S/4HANA, so it
must be on-stack: a released BAdI for purchase order checks (if available for
the release) reading the custom table, which itself can be a RAP BO. CAP cannot
block the S/4 save synchronously.

**Exercise B.** "Suppliers upload delivery confirmations with attachments; the
data later updates S/4HANA via a released API." Team: three JavaScript
developers, one ABAP developer.

*Solution:* CAP Node.js on CF: external users (IAS), attachments plugin
(SRC-CAP-013), released API calls via destination. The ABAP developer owns the
S/4HANA side (API activation, authorisations, Cloud Connector access, possibly
events).

**Exercise C.** Why is "RAP in the ABAP environment" not equivalent to "RAP
on-stack"?

*Solution:* Both use RAP, but the ABAP environment is a separate system with its
own database; S/4HANA data is accessed remotely via released APIs like in CAP.
Only on-stack RAP has local access to S/4HANA business objects.

## 23. Interview questions and answers

1. **What do RAP and CAP have in common?** CDS-based models, generic CRUD and
   draft, declarative authorisation, OData V4 for Fiori elements, service-centric
   design.
2. **Main difference?** RAP runs on ABAP platforms (on-stack or ABAP
   environment) in ABAP; CAP runs on CF/Kyma in JavaScript/TypeScript or Java.
3. **When must you use RAP on-stack?** When logic must run inside the S/4HANA
   transaction or needs same-LUW access to S/4 data.
4. **When is CAP the better choice?** JavaScript/Java teams, external users,
   open-source libraries, non-SAP integrations, SaaS, Kubernetes.
5. **Is a CAP app automatically clean core compliant?** Only if it uses released
   APIs and events; it cannot modify S/4HANA, but it can still depend on
   unreleased custom RFCs, which is not clean.
6. **How do both consume S/4HANA?** RAP on-stack locally; ABAP environment via
   communication arrangements; CAP via remote services and destinations
   (SRC-CAP-008).
7. **How do you justify the choice to management?** A decision record with
   placement, API availability, weighted matrix, operations and cost.
8. **Can you mix them?** Yes across applications in a landscape; avoid it within
   one application.
9. **What does an ABAP developer need to learn for CAP?** JavaScript basics,
   Node.js/npm, CAP CDS dialect, BTP deployment, XSUAA/IAS.
10. **What is the biggest risk when an ABAP team adopts CAP?** Operating
    non-ABAP applications (dependencies, Node.js updates, pipelines) without
    experience.

## 24. Mastery checklist

- [ ] I can compare RAP and CAP concept by concept.
- [ ] I can decide placement first and framework second.
- [ ] I can fill and defend the matrix for a scenario.
- [ ] I can name scenarios where only one option works.
- [ ] I know which languages to learn next for my role (section 4.2).

## 25. Related topics

- [CAP overview](01-cap-overview.md) (SAP-CAP-OVERVIEW-001)
- [CAP CDS vs ABAP CDS](02-cap-cds-vs-abap-cds.md) (SAP-CAP-CDS-VS-ABAP-CDS-001)
- [Consuming S/4HANA APIs](04-cap-consuming-s4hana-apis.md) (SAP-CAP-REMOTE-S4-001)
- [SAPUI5 and Fiori elements](05-sapui5-and-fiori-elements.md) (SAP-CAP-UI5-FIORI-001)
- [Fiori tools and SAP Build Code](06-fiori-tools-and-sap-build-code.md) (SAP-CAP-TOOLING-001)
- [Runtimes compared](../08-BTP/02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [On-stack vs side-by-side](../08-BTP/07-on-stack-vs-side-by-side-decision-guide.md) (SAP-BTP-EXTENSION-DECISION-001)
- [RAP overview](../06-RAP/01-rap-overview-and-architecture.md) (SAP-RAP-OVERVIEW-001)
- [BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md) (SAP-CLOUD-BTP-ABAP-001)
- [Career paths](../20-Career-Market-Research/05-career-paths.md) (SAP-CAREER-PATHS-001)

## 26. Official documentation and references

- SRC-CAP-001, SRC-CAP-002 (CAP concepts), SRC-CAP-008 (consuming services),
  SRC-CAP-013 (plugins), SRC-CAP-019 (multitenancy).
- SRC-BTP-008, SRC-BTP-011 (environments, ABAP environment), SRC-BTP-027 (SAP
  Build Code positioning), SRC-CLOUD-006 (ABAP environment), SRC-CC-001 (clean
  core).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium (expert judgment based on documented capabilities).
- Verified against: SRC-CAP-001, SRC-CAP-002, SRC-CAP-008, SRC-CAP-013,
  SRC-CAP-019, SRC-BTP-008, SRC-BTP-011, SRC-BTP-027.
- Not verified: matrix scores are opinions; the RAP snippet was not activated
  (EML syntax follows the RAP modules of this knowledge base); availability of a
  released purchase order check BAdI depends on the S/4HANA release.
