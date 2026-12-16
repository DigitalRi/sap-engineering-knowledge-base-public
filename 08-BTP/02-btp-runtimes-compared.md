---
id: SAP-BTP-RUNTIMES-001
title: "BTP runtimes compared: ABAP environment, Cloud Foundry and Kyma"
domain: BTP
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-BTP-ACCOUNT-MODEL-001
related_topics:
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-BTP-SERVICES-001
  - SAP-BTP-EXTENSION-DECISION-001
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-HANA-SERVICE-001
  - SAP-CAP-RAP-DECISION-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-RAP-OVERVIEW-001
deployment_models:
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
minimum_release: "Cloud service (continuous delivery); state as of 2026-12-15"
clean_core_status: not_applicable
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 6
tags: [btp, runtime, cloud-foundry, kyma, kubernetes, abap-environment, steampunk, neo, buildpack, mta, multitarget-application, helm, environment-instance, cap, rap]
aliases: [BTP environments, Cloud Foundry vs Kyma, Kyma runtime, Cloud Foundry runtime, ABAP environment vs Cloud Foundry, BTP runtime decision]
sources: [SRC-BTP-008, SRC-BTP-009, SRC-BTP-010, SRC-BTP-011, SRC-BTP-012, SRC-BTP-026, SRC-BTP-002, SRC-CAP-001, SRC-CAP-010, SRC-CAP-019, SRC-ARCH-010, SRC-CLOUD-006]
---

# BTP runtimes compared: ABAP environment, Cloud Foundry and Kyma

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours, plus 3 hours of trial deployments |
| Market relevance | High - choosing the runtime is the first architecture decision of every side-by-side project |
| Future relevance | High - Cloud Foundry, Kyma and the ABAP environment are SAP's strategic multi-cloud environments; Neo is being retired |
| Clean Core relevance | High - all three host side-by-side extensions that keep the core clean when they use released remote APIs |
| Products and releases | SAP BTP environments (branding: "... runtime on SAP platform", "SAP Business AI Platform, ABAP environment") |
| Deployment models | BTP ABAP environment, Cloud Foundry, Kyma |

> **Release note (naming):** SAP documentation pages now call the runtimes
> "Cloud Foundry runtime on SAP platform" and "Kyma runtime on SAP platform", and
> the ABAP environment "SAP Business AI Platform, ABAP environment"
> (SRC-BTP-009, SRC-BTP-010, SRC-BTP-011, SRC-ARCH-010). The older names
> (SAP BTP, Cloud Foundry environment, Kyma environment, SAP BTP ABAP environment,
> informally "Steampunk") are still everywhere in tutorials and job adverts.
> Treat them as synonyms.

## 1. Executive summary

SAP BTP offers three strategic runtime environments in its multi-cloud
foundation, plus the legacy Neo environment (SRC-BTP-008, SRC-BTP-012):

| Runtime | One-line description | Typical workload |
| --- | --- | --- |
| **ABAP environment** | A managed ABAP platform with its own SAP HANA Cloud database, restricted to ABAP Cloud and released objects | RAP applications, ABAP-skilled teams, central ATC, ABAP-based SaaS |
| **Cloud Foundry** | A platform-as-a-service where you push applications and SAP runs them in containers, using buildpacks | CAP (Node.js or Java), SAPUI5 apps via app router and HTML5 repository, most SAP samples |
| **Kyma** | A managed Kubernetes runtime based on SAP Gardener, extended with SAP modules | Container workloads, microservices, Helm-based delivery, event-driven functions, teams with Kubernetes skills |
| **Neo** (legacy) | SAP's original, SAP-data-centre-only environment | Existing apps only; migrate to the multi-cloud foundation. A community FAQ from SAP states end of maintenance on 31 December 2028 (SRC-BTP-026). |

The decision is driven by **skills**, **operations model** and **what the
application needs to do**, not by technical fashion. For an experienced ABAP
developer the ABAP environment is the shortest path to productivity; Cloud
Foundry is the default for CAP and is where most SAP reference applications
start; Kyma is the right choice when you genuinely need Kubernetes.

## 2. Learning objectives

1. Describe each environment's programming model, scaling and operational
   responsibilities.
2. Explain how environments relate to the account model (CF org 1:1, Kyma
   clusters 1:n, ABAP system per subaccount).
3. Choose a runtime for a scenario and defend the choice in an architecture
   review.
4. Describe what deployment looks like in each environment (abapGit / gCTS /
   software components, MTA, Helm or Kubernetes manifests).
5. Explain why Neo is not a target and what migration to the multi-cloud
   foundation means.

## 3. Prerequisites

- [Account model](01-btp-account-model.md) (SAP-BTP-ACCOUNT-MODEL-001)
- [BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md)
  (SAP-CLOUD-BTP-ABAP-001), which this module does not repeat.
- Basic container concepts help for Kyma.

## 4. Conceptual explanation

### 4.1 Environments and the multi-environment subaccount

Environments are the PaaS part of the platform and are enabled per subaccount.
One subaccount can host several environments; users, authorisations and
entitlements are then managed once for all of them (SRC-BTP-008). Enabling an
environment creates an **environment instance**.

### 4.2 Cloud Foundry

Cloud Foundry is the open-source Cloud Foundry Application Runtime operated by
SAP on several infrastructure providers (SRC-BTP-009). Key ideas:

- **Org and spaces.** Enabling CF creates one org per subaccount; spaces
  separate applications and services inside it.
- **Buildpacks.** You push source or build output; a buildpack (Node.js, Java,
  Python, Go, and others) prepares the container. You do not write Dockerfiles in
  the standard flow.
- **Service broker model.** Platform services (HANA Cloud HDI containers,
  XSUAA, destination, connectivity, HTML5 repository) are created as service
  instances and **bound** to apps; credentials arrive in `VCAP_SERVICES`.
- **Multitarget applications (MTA).** An `mta.yaml` describes modules (apps,
  database deployer, UI content) and resources (service instances) that are
  built with the Cloud MTA Build Tool (`mbt`) and deployed with `cf deploy`.
  CAP generates this for you (`cds add mta`) (SRC-CAP-010).
- **Scaling.** Horizontal by instance count and vertical by memory; app
  memory consumes the CF runtime entitlement (SRC-BTP-002).

### 4.3 Kyma

Kyma is a managed Kubernetes runtime: SAP provisions a Kubernetes cluster
through the open-source project Gardener and adds SAP-maintained **Kyma
modules** (for example API exposure, eventing, serverless functions, telemetry,
the SAP BTP service operator) that you enable as needed, with release channels
(SRC-BTP-010). Key ideas:

- **Clusters and namespaces.** A subaccount can have one or more Kyma clusters;
  namespaces separate workloads (SRC-BTP-001).
- **Entitlement needed.** Kyma must be entitled before enablement; Cloud Foundry
  needs no entitlement (SRC-BTP-002).
- **Containers and Helm.** You build OCI images, push them to a registry and
  deploy with Kubernetes manifests or Helm charts. CAP supports this with
  `cds add helm` and related tooling (SRC-CAP-019).
- **BTP services from Kubernetes.** The SAP BTP service operator lets you create
  service instances and bindings as Kubernetes resources.
- **Connectivity.** On-premise access uses the Connectivity Proxy, and
  destinations can be consumed transparently through the Transparent Proxy
  (SRC-BTP-016). See [Connectivity](03-btp-connectivity-destinations-cloud-connector.md).
- **Who operates what.** SAP manages the cluster and the modules; you are
  responsible for your workloads, images, resource requests, scaling rules and
  security of what you deploy. This is a larger share of responsibility than in
  Cloud Foundry.

### 4.4 ABAP environment

The ABAP environment provides an ABAP system as a service, with RAP as the
programming model and only released objects available (ABAP Cloud). Each system
has its own SAP HANA Cloud database, and SAP operates the stack (SRC-BTP-011).
Integration uses communication scenarios and arrangements rather than
destinations in application code. Development uses ABAP development tools in
Eclipse. Lifecycle uses software components, abapGit / gCTS and SAP Cloud
Transport Management. All of this is covered in depth in
[BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md); this module
only compares it.

### 4.5 Neo

Neo was SAP's first platform environment and runs only in SAP data centres.
SAP's guidance is to migrate to the multi-cloud foundation (SRC-BTP-012). A
community FAQ published by SAP gives 31 December 2028 as the end date
(SRC-BTP-026).

> **Unverified:** The Neo end date comes from an SAP community FAQ, not from the
> SAP Help Portal. Confirm it against your contract and the official
> announcement before planning.

## 5. Internal working and architecture

### 5.1 Where a typical CAP + UI5 application runs on Cloud Foundry

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  U[Browser] --> WZ["SAP Build Work Zone<br/>(managed app router)"]
  WZ --> H5["HTML5 Application<br/>Repository (UI content)"]
  WZ -->|"/odata/v4 via destination"| SRV["CAP service app<br/>(Node.js or Java buildpack)"]
  SRV --> HDI[("SAP HANA Cloud<br/>HDI container")]
  SRV --> AUTH["XSUAA or IAS<br/>(token validation)"]
  SRV --> DEST["Destination +<br/>Connectivity service"]
  DEST --> CC["Cloud Connector"] --> S4["S/4HANA on-premise"]
```

### 5.2 The same application on Kyma

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  U[Browser] --> GW["API Gateway / APIRule<br/>(Kyma module)"]
  GW --> AR["App router Deployment<br/>(or Work Zone)"]
  AR --> SRV["CAP Deployment<br/>(container image, Helm)"]
  SRV --> HDI[("SAP HANA Cloud<br/>HDI container")]
  SRV --> SO["BTP service operator<br/>(service bindings as Secrets)"]
  SRV --> CP["Connectivity Proxy /<br/>Transparent Proxy"]
  CP --> CC["Cloud Connector"] --> S4["S/4HANA on-premise"]
```

### 5.3 The same business need on the ABAP environment

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  U[Browser] --> FLP["Fiori launchpad<br/>of the ABAP system"]
  FLP --> RAP["RAP BO + OData V4<br/>service binding"]
  RAP --> DB[("SAP HANA Cloud<br/>(system database)")]
  RAP --> CA["Communication arrangement<br/>(outbound)"]
  CA --> CC["Cloud Connector"] --> S4["S/4HANA on-premise"]
```

Observation: the integration layer (Cloud Connector, identity, HANA Cloud) is the
same family of services in all three; what changes is the programming model and
who operates which layer.

## 6. Business use cases

| Business need | Good fit | Why |
| --- | --- | --- |
| Supplier self-service portal reading purchase orders from S/4HANA | CF + CAP, or ABAP environment + RAP | Both deliver Fiori elements over OData V4; choose by team skills |
| High-volume event processing from S/4HANA with custom scaling | Kyma, or CF with CAP | Kyma when you need custom container tuning and Kubernetes tooling |
| ABAP team builds extensions with no JavaScript skills | ABAP environment | Uses ABAP, RAP, ADT |
| Central ATC for on-premise custom code migration | ABAP environment | Only the ABAP environment offers it as part of a BTP ABAP system |
| SaaS product sold to many SAP customers | CF or Kyma with CAP multitenancy, or ABAP environment multitenancy | Both ecosystems support SaaS; CAP has built-in multitenancy (SRC-CAP-019) |
| Python-based machine learning microservice | CF (Python buildpack) or Kyma | ABAP environment does not run Python |

## 7. Technical use cases

- Run a **CAP Node.js** service with a **HANA Cloud** HDI container on CF.
- Run a **CAP Java** service on Kyma, packaged as a container image, deployed
  with a Helm chart.
- Run a **RAP** business object in the ABAP environment that calls an S/4HANA
  on-premise API through a communication arrangement and the Cloud Connector.
- Run a **scheduled job** as a CF task triggered by the Job Scheduling service.
- Run a **serverless function** in Kyma for a small event handler.

## 8. Step-by-step implementation

Choosing and preparing a runtime:

1. Answer the decision questions in section 19.
2. Ensure the subaccount has the entitlements: CF runtime memory (if CF), Kyma
   plan (if Kyma), ABAP environment plan (if ABAP), plus HANA Cloud where needed.
3. Enable the environment (cockpit or `btp create accounts/environment-instance`)
   (SRC-BTP-008).
4. Set up developer access: CF Space Developer role, Kyma namespace roles via
   Kubernetes RBAC, ABAP business roles.
5. Set up the delivery pipeline: MTA build and `cf deploy` (CF), image build and
   Helm (Kyma), software components and transports (ABAP).
6. Connect the identity provider and the Cloud Connector (see related modules).
7. Deploy a "hello world" end to end before writing business logic.

## 9. Code examples

### Example 1: minimal mta.yaml for a CAP application on Cloud Foundry

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP Cloud Foundry runtime, CAP (Node.js) |
| Target release | @sap/cds 10.x (latest observed 10.2.2 on 2026-12-15) |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | SAP HANA Cloud instance in the space; entitlements for hana (hdi-shared) and xsuaa |
| Required released APIs | None |
| Clean Core | Not applicable (BTP side) |
| Known limitations | Hand-written sketch; generate the real file with `cds add mta` and compare. Module and resource names, parameters and build steps are examples. |
| Verification | Illustrative or pseudocode |

```yaml
_schema-version: "3.1"
ID: supplier-commitments
version: 1.0.0
modules:
  - name: supplier-commitments-srv
    type: nodejs
    path: gen/srv
    parameters:
      buildpack: nodejs_buildpack
      memory: 256M
    requires:
      - name: supplier-commitments-db
      - name: supplier-commitments-auth
    provides:
      - name: srv-api
        properties:
          srv-url: ${default-url}
  - name: supplier-commitments-db-deployer
    type: hdb
    path: gen/db
    requires:
      - name: supplier-commitments-db
resources:
  - name: supplier-commitments-db
    type: com.sap.xs.hdi-container
    parameters:
      service: hana
      service-plan: hdi-shared
  - name: supplier-commitments-auth
    type: org.cloudfoundry.managed-service
    parameters:
      service: xsuaa
      service-plan: application
      path: ./xs-security.json
build-parameters:
  before-all:
    - builder: custom
      commands:
        - npx cds build --production
```

### Example 2: deploying the same app with CAP's helpers

| Attribute | Value |
| --- | --- |
| SAP product | CAP CLI (@sap/cds-dk), Cloud MTA Build Tool, cf CLI with MultiApps plugin |
| Target release | @sap/cds-dk 10.x |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY (first block), BTP_KYMA (second block) |
| Required objects | Logged-in cf CLI session (CF) or kubeconfig and container registry (Kyma) |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Kyma commands depend on registry, cluster and chart configuration; read the current capire Kyma guide before use |
| Verification | Documentation-verified but unexecuted (CF commands from SRC-CAP-010); Requires target-system verification (Kyma) |

```bash
# Cloud Foundry (SRC-CAP-010)
cds add hana,xsuaa,mta      # adds configuration and generates mta.yaml
cds up                      # builds with mbt and deploys with 'cf deploy'

# Kyma (sketch; see SRC-CAP-019 and the capire Kyma deployment guide)
cds add helm                # generates a Helm chart for the CAP app
# build and push container images to your registry, then
# install or upgrade the chart in your namespace with helm
```

## 10. Explanation of the code

- The **mta.yaml** shows the CF pattern: modules (the service and the database
  deployer) require resources (the HDI container and the XSUAA instance), which
  the MTA deployer creates and binds. `com.sap.xs.hdi-container` is the resource
  type for HDI containers; `org.cloudfoundry.managed-service` creates a normal
  managed service instance.
- `gen/srv` and `gen/db` are output folders of `cds build`.
- `cds up` is a convenience that runs the MTA build and deploy commands for you
  (SRC-CAP-010).
- On Kyma, the unit of delivery is a container image plus a Helm chart; the CAP
  CLI can scaffold the chart, but registry and cluster set-up are your
  responsibility.

## 11. Diagrams

Decision flow (expert judgment, summarising section 19):

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[New side-by-side app] --> B{Team skills?}
  B -->|ABAP only| C{Needs non-ABAP libraries<br/>or languages?}
  C -->|No| ABAP[ABAP environment + RAP]
  C -->|Yes| CF
  B -->|JavaScript / Java| D{Need Kubernetes-level control,<br/>custom containers, Helm, sidecars?}
  D -->|No| CF[Cloud Foundry + CAP]
  D -->|Yes, and team can operate it| KY[Kyma + CAP or other stacks]
  D -->|Yes, but no K8s skills| CF
```

## 12. Best practices

> **Recommended practice:** Default to **Cloud Foundry for CAP** and the
> **ABAP environment for RAP** unless you have a concrete requirement that only
> Kyma meets and a team that can run Kubernetes workloads.

- Keep one runtime per application where possible; mixing runtimes inside one
  app increases operational complexity.
- Use MTA (CF) or Helm (Kyma) from the first day, not manual `cf push` or
  `kubectl apply` from laptops.
- Define memory and instance counts explicitly; on consumption contracts they
  translate directly into cost.
- For Kyma, enable only the modules you need and keep up with release channels.
- Plan Neo migrations now; do not start new work on Neo.

## 13. Common mistakes

| Mistake | Effect | Correction |
| --- | --- | --- |
| Choosing Kyma because "Kubernetes is modern" | Team spends time on cluster topics instead of business logic | Choose CF unless a concrete requirement needs Kyma |
| Assuming the ABAP environment can call any SAP object | Unreleased objects are not available | Use released APIs; see [ABAP Cloud model](../04-ABAP-Cloud/01-abap-cloud-development-model.md) |
| Running everything in one big CF app | Scaling and deployment coupled | Separate service, UI content and jobs into MTA modules |
| Forgetting the Kyma entitlement | Cannot enable Kyma | Entitle first (SRC-BTP-002) |
| Treating Neo knowledge as current | Outdated architecture | Learn the multi-cloud foundation |

## 14. Anti-patterns

- **"Lift and shift ABAP thinking to Kyma":** building a monolith in a container
  without health checks, resource limits or readiness probes.
- **"Microservices first":** splitting a small CAP app into many services before
  there is a reason. CAP explicitly recommends starting with one deployment unit
  and cutting microservices late (SRC-CAP-002).
- **"Developer laptop deployment":** production deployments from personal
  machines instead of a pipeline.

## 15. Performance considerations

- On CF, scale horizontally by instances; set memory to what the app needs (CAP
  Node.js apps typically start small; measure).
- On Kyma, you control resource requests and limits, autoscaling and pod
  placement; misconfiguration causes throttling or evictions.
- In the ABAP environment, performance work is ABAP and CDS work: push-down,
  buffering, avoiding N+1 calls (see
  [code push-down](../07-HANA-Performance/01-code-pushdown.md) material).
- In all runtimes, the slowest link is usually the remote call to S/4HANA; batch
  requests, cache reference data and avoid chatty OData calls.

No numbers are given here; benchmark with your own data.

## 16. Security considerations

- **CF:** apps are isolated in containers; secrets come from service bindings;
  restrict Space Developer roles in production.
- **Kyma:** you own Kubernetes RBAC, network policies, image provenance and
  secret handling. Do not run containers as root unless required; scan images.
- **ABAP environment:** SAP manages the stack; you manage business roles,
  communication users and arrangements.
- Authentication and authorisation for CAP apps is the same concept on CF and
  Kyma (XSUAA or IAS); see [Identity and security](04-btp-identity-and-security.md).

## 17. Testing strategies

| Runtime | Unit | Integration | End to end |
| --- | --- | --- | --- |
| CF + CAP | `cds.test` / Jest, JUnit for Java | Hybrid testing with `cds watch --profile hybrid` against real services | Deploy to a TEST subaccount via pipeline |
| Kyma + CAP | Same as CF | Same, plus container-level tests | Helm install into a test namespace |
| ABAP environment | ABAP Unit, CDS test double framework | RAP BO tests with EML | Fiori launchpad in test system |

See [RAP testing](../06-RAP/10-rap-testing.md) for the ABAP side.

## 18. Debugging and troubleshooting

| Symptom | Runtime | First checks |
| --- | --- | --- |
| App crashes on start | CF | `cf logs <app> --recent`, memory limit, missing binding |
| Pod in CrashLoopBackOff | Kyma | `kubectl logs`, `kubectl describe pod`, image tag, Secret names |
| 401 from service | CF/Kyma | Token audience, XSUAA/IAS binding, route via app router |
| Outbound call to S/4 times out | All | Cloud Connector access control, destination, location ID |
| Feature not available in ABAP | ABAP | Object not released; check released API lists |

## 19. Alternatives and trade-offs

Detailed comparison (expert judgment based on SRC-BTP-009, SRC-BTP-010,
SRC-BTP-011, SRC-CAP-001):

| Criterion | ABAP environment | Cloud Foundry | Kyma |
| --- | --- | --- | --- |
| Languages | ABAP (ABAP Cloud) | Node.js, Java, Python, Go and more via buildpacks | Anything in a container |
| SAP programming model | RAP | CAP (Node.js or Java), plain apps | CAP, plain apps, functions |
| Database | Own HANA Cloud per system | HANA Cloud (HDI), PostgreSQL via resource provider | Same as CF |
| Operations effort for the team | Lowest | Low | Highest |
| Scaling control | Sizing of system (ACU/HCU) | Instances and memory | Full Kubernetes control |
| Delivery | Software components, gCTS, transports | MTA + `cf deploy` | Images + Helm / manifests |
| Entitlement | ABAP environment plan | CF runtime memory (default access) | Kyma plan required |
| Cost model shape | System sizing units (see SAP-CLOUD-BTP-ABAP-001) | Memory consumption | Cluster size and nodes |
| Free / trial option | Free tier plan and trial exist (check current terms) | Free tier and trial | Free plan limited in time (SRC-BTP-006) |
| Best for an ABAP developer | Immediate productivity | Second skill, most SAP samples | Only with Kubernetes interest |

> **Expert judgment:** For an experienced S/4HANA ABAP developer moving toward
> a clean core architect role, learn the ABAP environment first (shortest
> distance from current skills), then CAP on Cloud Foundry (covers most
> customer side-by-side projects), and treat Kyma as "understand conceptually,
> learn when required".

## 20. Real-world enterprise scenarios

1. **Purchasing approvals app.** The company already runs Fiori on S/4HANA
   on-premise and has strong ABAP skills. Decision: ABAP environment with RAP,
   consuming S/4 APIs through a communication arrangement. Alternative
   considered: on-stack RAP in S/4HANA (see
   [On-stack vs side-by-side](07-on-stack-vs-side-by-side-decision-guide.md)).
2. **Retail store-level demand signals.** Thousands of events per hour from POS
   systems feed a planning integration. Decision: CAP on Cloud Foundry with SAP
   Cloud Application Event Hub or Advanced Event Mesh; Kyma considered but not
   needed.
3. **Platform team with Kubernetes standard.** The company runs all custom
   workloads on Kubernetes with central observability. Decision: Kyma for CAP
   apps to reuse the company's operational tooling.

## 21. Hands-on exercises

1. In a trial account, deploy a CAP "bookshop" sample to Cloud Foundry with
   `cds add mta` and `cds up`, then inspect the created service instances.
2. Write a one-page runtime decision record for a fictional supplier portal.
3. Compare the generated `mta.yaml` with Example 1 and list the differences.

## 22. Exercises with reference solutions

**Exercise A.** A team of four ABAP developers must build a vendor
collaboration app on BTP within three months. No one knows JavaScript. Which
runtime and why?

*Solution:* ABAP environment with RAP. It uses existing skills, gives Fiori
elements UIs over OData V4, and SAP operates the stack. Integration to S/4HANA
uses communication arrangements. Risk: only released APIs are available, so
verify that needed S/4HANA APIs exist before committing.

**Exercise B.** Name two reasons to pick Kyma over Cloud Foundry.

*Solution:* (1) Need for Kubernetes-native features such as custom container
images, sidecars, Helm-based delivery, or the company standardising on
Kubernetes operations; (2) workloads that do not fit buildpacks (for example a
third-party container product) or event-driven serverless functions using Kyma
modules. A team able to operate it is a precondition.

**Exercise C.** Why does the CAP mta.yaml contain a separate `hdb` module?

*Solution:* The HDI deployer module deploys the generated database artefacts
into the HDI container during deployment, separately from the runtime service
module.

## 23. Interview questions and answers

1. **What runtimes does BTP offer?** ABAP environment, Cloud Foundry and Kyma in
   the multi-cloud foundation; Neo as a legacy environment to migrate from
   (SRC-BTP-008, SRC-BTP-012).
2. **How does a subaccount relate to CF and Kyma?** 1:1 with the CF org; 1:n
   with Kyma clusters (SRC-BTP-001).
3. **What is a buildpack?** The CF mechanism that turns your application code
   into a runnable container for a given language.
4. **What is an MTA?** A multitarget application: a descriptor-based package of
   modules and resources that is built with `mbt` and deployed in one step.
5. **What is Kyma built on?** Kubernetes clusters provisioned by Gardener plus
   SAP-maintained Kyma modules (SRC-BTP-010).
6. **Why might an ABAP team choose the ABAP environment over CAP?** Existing
   skills, RAP, ADT tooling, SAP-operated stack, same programming model as ABAP
   Cloud on S/4HANA.
7. **What is the main limitation of the ABAP environment?** Only released objects
   and ABAP Cloud language version are allowed; no classic ABAP and no direct
   access to S/4HANA tables.
8. **Is Kyma available by default?** No, it must be entitled first; CF is
   available by default (SRC-BTP-002).
9. **How do CF apps receive service credentials?** Through service bindings,
   exposed in the `VCAP_SERVICES` environment variable.
10. **How does a Kyma workload reach an on-premise system?** Through the
    Connectivity Proxy (and optionally the Transparent Proxy) and the Cloud
    Connector (SRC-BTP-016).
11. **What is the status of Neo?** Legacy; migrate to the multi-cloud foundation.
    An SAP community FAQ states end of maintenance on 31 December 2028
    (SRC-BTP-026), to be confirmed against official notices.
12. **Where does CAP run?** On CF and Kyma (Node.js or Java); not inside the ABAP
    environment.

## 24. Mastery checklist

- [ ] I can explain the three environments and Neo in two minutes.
- [ ] I can draw the CF and Kyma deployment of a CAP app.
- [ ] I can read and explain an mta.yaml.
- [ ] I can defend a runtime choice with skills, operations and requirements.
- [ ] I know which runtime topics I should master, understand or learn later.

## 25. Related topics

- [Account model](01-btp-account-model.md) (SAP-BTP-ACCOUNT-MODEL-001)
- [Connectivity](03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [Core developer services](05-btp-core-developer-services.md) (SAP-BTP-SERVICES-001)
- [On-stack vs side-by-side](07-on-stack-vs-side-by-side-decision-guide.md) (SAP-BTP-EXTENSION-DECISION-001)
- [CAP overview](../09-CAP-Fullstack/01-cap-overview.md) (SAP-CAP-OVERVIEW-001)
- [CAP vs RAP decision](../09-CAP-Fullstack/07-cap-vs-rap-decision.md) (SAP-CAP-RAP-DECISION-001)
- [BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md) (SAP-CLOUD-BTP-ABAP-001)
- [RAP overview](../06-RAP/01-rap-overview-and-architecture.md) (SAP-RAP-OVERVIEW-001)

## 26. Official documentation and references

- SRC-BTP-008 Environments; SRC-BTP-009 Cloud Foundry environment; SRC-BTP-010
  Kyma environment; SRC-BTP-011 ABAP environment; SRC-BTP-012 BTP guide entry
  and Neo; SRC-BTP-026 Neo FAQ (community).
- SRC-CAP-001 Getting started; SRC-CAP-010 Deploy to Cloud Foundry; SRC-CAP-019
  Multitenancy and Kyma deployment.

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for environment concepts; Medium for Kyma deployment steps;
  Medium for the Neo end date.
- Verified against: SRC-BTP-001, SRC-BTP-002, SRC-BTP-008 to SRC-BTP-012,
  SRC-CAP-010, SRC-CAP-019.
- Not verified: exact generated `mta.yaml` content for the current CAP version;
  current Kyma module list; the Neo end date in official SAP Help text.
