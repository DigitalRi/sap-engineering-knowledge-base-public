---
id: SAP-BTP-ACCOUNT-MODEL-001
title: "SAP BTP account model: global accounts, directories, subaccounts, entitlements and quotas"
domain: BTP
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-ARCH-LANDSCAPE-001
related_topics:
  - SAP-BTP-RUNTIMES-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-BTP-IDENTITY-SECURITY-001
  - SAP-BTP-COMMERCIAL-001
  - SAP-BTP-SERVICES-001
  - SAP-BTP-EXTENSION-DECISION-001
  - SAP-CLOUD-BTP-ABAP-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-ARCH-DEPLOYMENT-001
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
tags: [btp, business-ai-platform, account-model, global-account, directory, subaccount, entitlements, quota, service-plan, region, cloud-foundry-org, kyma-cluster, labels, btp-cli, terraform, governance]
aliases: [BTP account structure, global account, subaccount, BTP directories, entitlements and quotas, SAP Business AI Platform account model]
sources: [SRC-BTP-001, SRC-BTP-002, SRC-BTP-003, SRC-BTP-006, SRC-BTP-007, SRC-BTP-008, SRC-BTP-011, SRC-BTP-012, SRC-BTP-025, SRC-ARCH-010, SRC-CLOUD-006]
---

# SAP BTP account model: global accounts, directories, subaccounts, entitlements and quotas

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours (at 10 h/week: under 1 week), plus 2 hours in a trial or free tier account |
| Market relevance | High - every BTP, CAP, ABAP environment and Integration Suite project starts with an account and entitlement design; technical leads are expected to own it. |
| Future relevance | High - the structure is unchanged by the 2026 platform branding; it is the administrative base for all side-by-side work. |
| Clean Core relevance | Indirect - side-by-side extensions (Level A when they use released remote APIs) live in subaccounts; a clean landscape layout supports clean core governance. |
| Products and releases | SAP BTP (marketed from 2026 under the SAP Business AI Platform brand), all regions and environments |
| Deployment models | BTP ABAP environment, Cloud Foundry, Kyma |

> **Release note (naming, checked 2026-12-15):** At Sapphire 2026 SAP introduced
> the **SAP Business AI Platform** brand. An SAP-authored post states that SAP BTP
> was renamed and that the ABAP environment is now *SAP Business AI Platform, ABAP
> environment*, with no effect on licences or features (SRC-ARCH-010). SAP's
> product page phrases it more cautiously: "SAP Business Technology Platform
> capabilities are a core part of SAP Business AI Platform" (SRC-BTP-025). The
> SAP Help guide for the platform was still titled *SAP Business Technology
> Platform* in its source on the access date, while individual pages already say
> "Cloud Foundry runtime on SAP platform" and "SAP Business AI Platform, ABAP
> environment" (SRC-BTP-012, SRC-BTP-009, SRC-BTP-011). This folder keeps the short
> form **SAP BTP** for the platform layer described here, because the account model,
> cockpit and documentation still use it. Re-check the naming every quarter.

## 1. Executive summary

SAP BTP organises everything you pay for and everything you deploy in a
three-level hierarchy (SRC-BTP-001):

- A **global account** is the realisation of a contract with SAP. It holds the
  purchased **entitlements** (service plans you may use) and **quotas** (how much
  of each). It is independent of region and environment.
- **Directories** (optional) group subaccounts by business or technical criteria
  and can reserve entitlements and delegate administration.
- **Subaccounts** are where work happens: you enable environments (Cloud Foundry,
  Kyma, ABAP), create service instances, subscribe to SaaS applications, set up
  trust to identity providers and assign role collections. Each subaccount lives
  in one **region** and is isolated from the others.

Entitlements flow downward: purchased at global account level, optionally
assigned to directories, and finally assigned to subaccounts, where they are
consumed (SRC-BTP-002). Getting this layout right early determines security
isolation, transport paths, cost visibility and how easily a team can grow from
one CAP prototype to a governed landscape.

For an ABAP developer the mental mapping is: a **global account** is roughly the
contract and licence key, a **subaccount** is roughly a system plus its client
and user administration, and **entitlements** are roughly the licensed
components you may switch on. The mapping is imperfect, and the differences
(regions, environments, role collections, consumption billing) are what this
module explains.

## 2. Learning objectives

After this module you can:

1. Explain global accounts, directories, subaccounts, regions and environments,
   and how they relate (Cloud Foundry org and spaces, Kyma clusters and
   namespaces, ABAP systems).
2. Explain services, service plans, entitlements, and fixed versus unlimited
   quotas; distinguish numeric and non-numeric quota assignments.
3. Design a subaccount layout for a typical S/4HANA extension landscape
   (development, test, production; per business domain).
4. Decide when to use directories with entitlement management and delegated
   authorisations.
5. Automate account set-up with the btp CLI or the Terraform provider for SAP BTP,
   knowing what to verify before running anything.
6. Explain the difference between a trial account, free tier plans and an
   enterprise account.

## 3. Prerequisites

- [SAP landscape overview](../01-SAP-Architecture/04-landscape-overview.md)
  (SAP-ARCH-LANDSCAPE-001) for where the platform sits.
- Basic understanding of OAuth and identity providers helps for section 4.6;
  details are in [Identity and security](04-btp-identity-and-security.md).

## 4. Conceptual explanation

### 4.1 The hierarchy

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  GA["Global account<br/>(contract, entitlements, quotas)"]
  D1["Directory: Procurement"]
  D2["Directory: Retail"]
  S1["Subaccount PROC-DEV<br/>region eu10"]
  S2["Subaccount PROC-PRD<br/>region eu10"]
  S3["Subaccount RET-DEV<br/>region eu20"]
  CF1["CF org (1:1)<br/>spaces: dev, sandbox"]
  K1["Kyma cluster(s) (1:n)<br/>namespaces"]
  A1["ABAP system(s)<br/>service instances"]
  GA --> D1 --> S1
  D1 --> S2
  GA --> D2 --> S3
  S1 --> CF1
  S1 --> A1
  S3 --> K1
```

| Level | What it is | Key facts (SRC-BTP-001) |
| --- | --- | --- |
| Global account | Contract with SAP | Manages subaccounts, members, entitlements and quotas; region- and environment-independent; has a commercial model (consumption- or subscription-based) |
| Directory | Optional grouping | Can contain directories and subaccounts; hierarchy up to 7 levels in total, so at most 5 directory levels between global account and the lowest subaccount; can optionally manage entitlements and authorisations |
| Subaccount | Unit of deployment and isolation | Deploy apps, use services, manage subscriptions, members, authorisations; bound to one region; independent of other subaccounts for security, members, data and integration |
| Cloud Foundry org | Created when CF is enabled | 1:1 with the subaccount; spaces subdivide it |
| Kyma cluster | Created when Kyma is enabled | 1:n per subaccount; namespaces subdivide each cluster |
| ABAP system | Service instance of the ABAP environment | Provisioned in a subaccount; SAP recommends one system per subaccount (SRC-CLOUD-006) |

Global accounts and subaccounts are independent of **user accounts**. Users come
from identity providers; the account model only decides where a user has which
role collections (SRC-BTP-001).

### 4.2 Regions and environments

Each subaccount has exactly one **region**: the data centre (SAP or a
hyperscaler) where its applications, data and services run. The region does
not have to match where you are; a team in India can run a subaccount in a
European region if data residency requires it (SRC-BTP-001). Service
availability differs by region and is listed in the SAP Discovery Center.

**Environments** are the platform-as-a-service part of BTP and are anchored at
subaccount level. A subaccount can host more than one environment
(multi-environment subaccount), which means users, authorisations and
entitlements are managed once for all of them (SRC-BTP-008). Enabling an
environment creates an **environment instance**, through the cockpit, the
service marketplace or the btp CLI (SRC-BTP-008). The runtimes themselves are
compared in [BTP runtimes](02-btp-runtimes-compared.md).

> **Technical restriction:** Before Kyma can be enabled, the Kyma plan must be
> assigned to the subaccount as an entitlement. Cloud Foundry is available to all
> subaccounts by default and is not an entitlement (SRC-BTP-002).

### 4.3 Services, plans, entitlements and quotas

SAP's documentation defines the vocabulary precisely (SRC-BTP-002):

| Term | Meaning |
| --- | --- |
| Service | Any external dependency: database, messaging, identity, and also multitenant SaaS applications and environments |
| Service plan | A variant of a service with its own cost and capabilities ("T-shirt sizes") |
| Entitlement | The right to provision and consume a service plan |
| Quota | The numeric quantity of a plan you may consume |
| Fixed quota | Upper limit across the global account; typical of subscription contracts |
| Unlimited quota | No global upper limit; typical of consumption-based contracts (CPEA, Pay-As-You-Go); usage determines the monthly charge |
| Numeric assignment | The admin assigns a plan and a maximum quantity to a subaccount, useful for cost control |
| Non-numeric assignment | The admin only grants access to the plan; typical for SaaS subscriptions |

Distribution rules (SRC-BTP-002):

- Entitlements are purchased and managed at global account level and consumed
  in subaccounts. Directories cannot consume anything.
- Quota assigned to a directory shows as used even if no subaccount consumes it;
  it is a **reservation**.
- A directory can **auto-assign** a fixed amount of quota to each new subaccount
  created in or moved into it, until the directory quota runs out. Subaccounts
  already in the directory are not auto-assigned.
- Quota freed in a subaccount returns to the global account, or to the
  directory if it was reserved there.
- In Cloud Foundry, **space quota plans** can further limit what each space
  consumes. Without them one space can use the whole subaccount quota.

> **Technical restriction:** In consumption-based global accounts a default
> Cloud Foundry runtime memory quota of 200 GB for the standard plan is assigned
> to every subaccount, and billing follows actual memory consumption. A global
> account administrator can change the default (SRC-BTP-004). Treat this as a
> volatile fact.

### 4.4 Account types

| Type | Purpose | Key restrictions |
| --- | --- | --- |
| Trial account | Personal exploration and learning | 90 days, suspended after 30 days without sign-in, not for production or team development; reduced quotas; applications stop daily (SRC-BTP-006) |
| Enterprise account with free tier plans only | Try services without time limit, upgrade later | Free plans exist only for some services; community support only, no SLA (SRC-BTP-006) |
| Customer enterprise account | Productive use | Commercial model per contract (SRC-BTP-003) |
| Partner account | Build and sell applications | Through the SAP partner programme (SRC-BTP-007) |

The commercial side (CPEA, BTPEA, Pay-As-You-Go, subscription) is covered in
[Commercial models](06-btp-commercial-models-and-cost.md).

### 4.5 Labels

Labels are user-defined key-value tags on directories, subaccounts,
multitenant application subscriptions, service instances and environment
instances. A label has a name and up to 10 values. Labels replaced the older
"custom properties", and the related btp CLI parameter and REST field are
deprecated (SRC-BTP-001). Use them for cost centre, landscape stage and owner.

### 4.6 Who administers what

Administration happens on three levels: global account administrators manage
entitlements and the hierarchy; directory administrators (when the directory has
*Manage Authorizations* enabled) can manage the directory's entitlements;
subaccount administrators manage trust, role collections, instances and
subscriptions in their subaccount. Platform users (developers, administrators)
and business users (end users of applications) are treated differently; see
[Identity and security](04-btp-identity-and-security.md).

## 5. Internal working and architecture

How a typical request is resolved:

```mermaid
sequenceDiagram
  participant Admin as Global account admin
  participant GA as Global account
  participant Dir as Directory (Manage Entitlements)
  participant Sub as Subaccount
  participant Env as CF space / Kyma namespace
  Admin->>GA: Contract provides entitlement (service plan, quota)
  Admin->>Dir: Assign plan + max quota (reservation)
  Dir->>Sub: Auto-assign or manual assignment
  Sub->>Env: Developer creates service instance
  Env-->>Sub: Consumption metered per plan
  Sub-->>GA: Usage rolls up to monthly statement (consumption model)
```

Points that matter in practice:

- **Isolation boundary.** Subaccounts are isolated from each other. A
  destination, trust configuration, role collection or service instance in one
  subaccount is not visible in another. Plan cross-subaccount integration
  explicitly (destinations pointing to the other subaccount's services, or
  instance sharing where a service supports it).
- **Identity per subaccount.** Trust to identity providers is configured per
  subaccount. A production subaccount usually trusts the production tenant of
  SAP Cloud Identity Services; development trusts the test tenant (SRC-BTP-013).
- **Usage and cost.** Directories also let you monitor usage and cost for
  consumption-based contracts per group of subaccounts (SRC-BTP-001).
- **Automation surface.** Everything in the cockpit is also available through the
  btp CLI and the REST APIs of the SAP Cloud Management service (technical name
  `cis`) (SRC-BTP-001), and through the Terraform provider for SAP BTP.

## 6. Business use cases

| Scenario | Account model answer |
| --- | --- |
| Procurement team builds a supplier collaboration app on top of S/4HANA | Directory *Procurement* with DEV, TEST, PROD subaccounts in the same region as the S/4HANA data residency requirement |
| Retail and Fashion team runs separate extensions per brand | Directory per brand, labels for cost centre, shared services in a central subaccount |
| Central ATC and custom code migration for the on-premise landscape | Dedicated subaccount with an ABAP environment system used only for central checks (see [ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md)) |
| Partner builds a SaaS product | Provider subaccount per stage; consumer subaccounts in customer global accounts subscribe |
| Innovation lab with tight cost control | Directory with Manage Entitlements, small numeric quotas, auto-assignment for each new project subaccount |

## 7. Technical use cases

- Separating **Cloud Foundry spaces** inside a subaccount for developer
  sandboxes while sharing the same trust and destinations.
- Creating a **Kyma** cluster only in the subaccount that runs container
  workloads, because Kyma needs an explicit entitlement.
- Assigning the **SAP HANA Cloud** plan only to subaccounts that need a database,
  and sharing one HANA Cloud instance across spaces with HDI containers.
- Using **labels** to drive a nightly cost report per cost centre.

## 8. Step-by-step implementation

A practical set-up for a small S/4HANA extension team. Do the design on paper
first, then use the cockpit or automation.

1. **Decide stages and domains.** Minimum three stages (DEV, TEST, PROD). Group
   by business domain with directories when more than one team shares the global
   account.
2. **Decide the region per stage.** Use the region that satisfies data residency
   and where all needed services (HANA Cloud, Build Work Zone, ABAP environment,
   Integration Suite) are available. Check the Discovery Center.
3. **Create directories** with *Manage Entitlements* if teams should not consume
   from each other's budget; add *Manage Authorizations* if directory admins
   should manage their own entitlements (SRC-BTP-001).
4. **Create subaccounts** with a naming convention such as
   `<domain>-<stage>` and a subdomain that is globally unique and stable (the
   subdomain appears in URLs).
5. **Assign entitlements**: CF runtime memory, HANA Cloud, destination,
   connectivity, XSUAA or identity service, HTML5 repository, Build Work Zone
   standard edition, as needed. Use numeric quotas for cost control.
6. **Enable environments**: Cloud Foundry (org and spaces), Kyma (if entitled),
   ABAP environment instance (if needed).
7. **Configure trust** to the SAP Cloud Identity Services tenant for the stage.
8. **Create role collections** and map them to identity provider groups, not to
   individual users, from day one.
9. **Add labels** (stage, cost centre, owner).
10. **Record the design** (diagram plus table) in the project's architecture
    documentation and review it with security and operations.

## 9. Code examples

### Example 1: account structure with the btp CLI

| Attribute | Value |
| --- | --- |
| SAP product | SAP BTP command line interface (btp CLI) |
| Target release | btp CLI current version (check `btp --version`) |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | A global account where you are global account administrator; example names `proc-dev`, region `eu10` |
| Required released APIs | SAP Cloud Management service (cis) via the CLI |
| Clean Core | Not applicable (platform administration) |
| Known limitations | Command groups and parameter names change between CLI versions; service and plan technical names vary by region |
| Verification | Requires target-system verification - not executed; command shapes taken from SAP documentation where shown (`btp create accounts/environment-instance`, SRC-BTP-008), the rest from general btp CLI usage |

```bash
# Log in to the global account (the CLI URL and SSO option depend on your setup)
btp login --sso

# 1. Directory with entitlement management (feature names: verify with
#    'btp help create accounts/directory')
btp create accounts/directory --display-name "Procurement" \
    --features DEFAULT,ENTITLEMENTS,AUTHORIZATIONS

# 2. Subaccount inside the directory
btp create accounts/subaccount --display-name "proc-dev" \
    --subdomain proc-dev-example --region eu10 --directory <directory-id>

# 3. Entitlement with a numeric quota (service and plan names are examples)
btp assign accounts/entitlement --to-subaccount <subaccount-id> \
    --for-service hana-cloud --plan hana --amount 1

# 4. Enable Cloud Foundry (creates the org)
btp create accounts/environment-instance --subaccount <subaccount-id> \
    --environment cloudfoundry --service cloudfoundry --plan standard \
    --parameters '{"instance_name":"proc-dev"}'

# 5. Label the subaccount (syntax requires verification)
btp update accounts/subaccount <subaccount-id> \
    --labels '{"stage":["dev"],"costCenter":["CC-1000"]}'
```

### Example 2: the same structure with the Terraform provider for SAP BTP

| Attribute | Value |
| --- | --- |
| SAP product | Terraform provider for SAP BTP (registry name SAP/btp) |
| Target release | Provider version current on the day of use; pin it |
| ABAP language version | Not applicable |
| Deployment model | BTP_CLOUD_FOUNDRY |
| Required objects | Global account; Terraform 1.x; credentials of a global account admin (never in code) |
| Required released APIs | SAP Cloud Management service via the provider |
| Clean Core | Not applicable |
| Known limitations | Resource and attribute names must be checked against the provider documentation for your version; only `btp_subaccount_entitlement` was confirmed in this research pass |
| Verification | Illustrative or pseudocode |

```hcl
terraform {
  required_providers {
    btp = { source = "SAP/btp" }   # pin a version in real projects
  }
}

provider "btp" {
  globalaccount = var.globalaccount_subdomain
}

resource "btp_directory" "procurement" {
  name = "Procurement"
  # features and labels: check the provider docs for your version
}

resource "btp_subaccount" "proc_dev" {
  name      = "proc-dev"
  subdomain = "proc-dev-example"
  region    = "eu10"
  parent_id = btp_directory.procurement.id
  labels    = { stage = ["dev"], costCenter = ["CC-1000"] }
}

resource "btp_subaccount_entitlement" "hana" {
  subaccount_id = btp_subaccount.proc_dev.id
  service_name  = "hana-cloud"
  plan_name     = "hana"
  amount        = 1
}
```

## 10. Explanation of the code

- Both examples express the same design: directory, subaccount, entitlement,
  labels. The CLI is imperative and good for one-off tasks and scripts; Terraform
  is declarative, keeps state and is better for repeatable landscapes and review
  in pull requests.
- **Subdomain** must be unique and becomes part of application URLs; choose it
  carefully because changing it later is disruptive.
- **Service and plan technical names** (`hana-cloud` / `hana` above) are
  examples. Always read them from `btp list accounts/entitlement` or the
  Discovery Center for your region.
- Credentials never appear in code. Use SSO login for the CLI and environment
  variables or a secrets store for Terraform.

## 11. Diagrams

Recommended reference layout for an S/4HANA extension team (expert judgment):

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph GA[Global account - consumption-based]
    subgraph SH[Directory: Shared]
      SHP[shared-prd<br/>Integration Suite, central ATC ABAP system]
    end
    subgraph PR[Directory: Procurement - Manage Entitlements]
      PD[proc-dev<br/>CF + HANA Cloud]
      PT[proc-tst<br/>CF + HANA Cloud]
      PP[proc-prd<br/>CF + HANA Cloud]
    end
  end
  IAS1[Cloud Identity Services<br/>test tenant] --> PD
  IAS1 --> PT
  IAS2[Cloud Identity Services<br/>prod tenant] --> PP
  IAS2 --> SHP
```

## 12. Best practices

> **Recommended practice:** One subaccount per stage and domain, not one
> subaccount for everything. Subaccounts are the security and data isolation
> boundary (SRC-BTP-001).

- Map role collections to **identity provider groups**, not users.
- Use **directories with Manage Entitlements** when several teams share a
  consumption-based contract; it turns a shared budget into controllable slices.
- Use **numeric quotas** on expensive plans in non-production subaccounts.
- Apply **labels** consistently (stage, cost centre, owner, data classification).
- Keep the **production subaccount** free of developer sandboxes and trial
  services.
- Automate with Terraform once you have more than a handful of subaccounts.
- Keep the **global account administrator** role to a small, named group and
  review it regularly.

## 13. Common mistakes

| Mistake | Consequence | Correction |
| --- | --- | --- |
| Everything in one subaccount, separated only by CF spaces | Shared trust, shared destinations, accidental cross-stage calls | Separate subaccounts per stage |
| Region chosen by habit | A needed service is not available there; migration later is costly | Check Discovery Center availability first |
| Developers are global account admins | Anyone can redistribute quota or delete subaccounts | Least privilege; directory admins where needed |
| Expecting directories to host services | Directories cannot consume entitlements (SRC-BTP-002) | Create a shared subaccount instead |
| Using the trial account for team development | Violates trial terms; data deleted after 90 days (SRC-BTP-006) | Enterprise account with free tier plans |
| Forgetting that Kyma needs an entitlement | "Enable Kyma" not possible | Assign the Kyma plan first (SRC-BTP-002) |

## 14. Anti-patterns

- **"Sandbox sprawl":** dozens of unlabelled subaccounts with no owner. Leads to
  cost leaks in consumption-based contracts.
- **"Shadow production":** a DEV subaccount that quietly serves real users.
- **Copying ABAP transport thinking literally:** BTP has no client 000 or
  transport directory; promotion between subaccounts happens through MTA
  deployment, CI/CD and SAP Cloud Transport Management, not by moving objects
  between subaccounts.

## 15. Performance considerations

The account model has no runtime performance effect in itself, but **region
choice** does: put the subaccount close to the systems it calls most (for
example the S/4HANA Private Cloud data centre) to reduce latency. Cross-region
calls between subaccounts and back-end systems add network round trips. No
measurements are given here; measure with your own systems.

## 16. Security considerations

- Subaccount isolation is the primary security boundary; design it deliberately.
- Trust configuration per subaccount determines who can log on. SAP strongly
  recommends using your own SAP Cloud Identity Services tenant connected to the
  corporate identity provider rather than the default identity provider
  (SRC-BTP-014).
- Customers are entitled to at least two Cloud Identity Services tenants (test
  and production) (SRC-BTP-013); use them to separate stages.
- Audit who holds Global Account Administrator, Subaccount Administrator and
  Cloud Foundry Org Manager roles.
- Labels can carry personal data (for example contact e-mails, as SAP's own
  example shows). Prefer team mailboxes or group names.

## 17. Testing strategies

- Test the **Terraform plan** in a sandbox global account or a dedicated
  directory before applying it to production structures.
- After set-up, run a **smoke checklist**: can a developer log on with the test
  IdP, create an instance of each entitled plan, and is quota blocked where
  intended?
- Re-run the checklist after any entitlement change.

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Check |
| --- | --- | --- |
| Service not visible in the marketplace | Plan not entitled to this subaccount, or not available in the region | Subaccount Entitlements page; Discovery Center |
| "Quota exceeded" on instance creation | Numeric quota used up, or CF space quota plan too small | Entitlements, space quotas (SRC-BTP-002) |
| New subaccount in a directory has no quota | Auto-assignment set after the subaccount was added, or directory quota exhausted | Directory entitlement settings |
| Cannot enable Kyma | Missing Kyma entitlement | Assign plan first |
| User cannot see subaccount | Not a member / no role collection in that subaccount | Security > Users in the subaccount |

## 19. Alternatives and trade-offs

| Option | When it fits | Trade-off |
| --- | --- | --- |
| Single global account, directories per domain | Most companies | Central contract, delegated control |
| Several global accounts | Different legal entities or commercial models, partner and customer separation | More administration; no quota sharing between global accounts |
| Flat subaccounts without directories | Very small teams | Fine to start; harder to govern later |
| Cockpit only | First steps, learning | Not repeatable |
| btp CLI scripts | Medium landscapes | Imperative, no drift detection |
| Terraform | Larger, governed landscapes | Learning curve; state management |

## 20. Real-world enterprise scenarios

1. **Retail company with Fashion Management on S/4HANA Private Cloud** wants a
   side-by-side app for store-level allocation requests. Design: directory
   *Retail*, three subaccounts in the region of the Private Cloud data centre,
   Cloud Connector registered to each subaccount (see
   [Connectivity](03-btp-connectivity-destinations-cloud-connector.md)), CAP on
   Cloud Foundry, HANA Cloud with one HDI container per stage.
2. **Clean core programme** introduces central ATC on the ABAP environment for
   the whole on-premise estate. Design: shared subaccount with a single ABAP
   system, restricted role collections, its own cost label.
3. **Supply chain planning integration (IBP)**: integration flows run in an
   Integration Suite subaccount owned by the integration team; application teams
   consume its APIs through destinations instead of duplicating the tenant.

## 21. Hands-on exercises

1. In a trial account, create a directory and two subaccounts, enable Cloud
   Foundry in one, and inspect the generated org and spaces.
2. List the entitlements of the trial global account and identify which are
   numeric and which are non-numeric assignments.
3. Draw (Mermaid or paper) the account model for a fictional company with two
   business domains, three stages, and a central integration team.
4. Write the btp CLI commands (do not run them in a production account) that
   would create your design.

## 22. Exercises with reference solutions

**Exercise A.** A project wants one subaccount with three CF spaces DEV, TEST
and PROD to "save effort". Give three reasons against it.

*Solution:* (1) Trust and role collections are per subaccount, so developers
with access to DEV can usually reach PROD artefacts; (2) destinations and
service instances share one subaccount scope, so a DEV app can be pointed at a
PROD destination by mistake; (3) a production incident or quota problem in one
space affects the others, and cost visibility per stage is lost. Subaccounts are
the isolation boundary (SRC-BTP-001).

**Exercise B.** The global account has unlimited quota for a plan under CPEA.
Finance wants to cap a sandbox team. How?

*Solution:* Put the team's subaccounts in a directory with *Manage
Entitlements*, assign a numeric quota to the directory (reservation), optionally
auto-assign a small amount per new subaccount, and use CF space quota plans
inside subaccounts (SRC-BTP-002). Monitor usage per directory.

**Exercise C.** Why can't you consume a HANA Cloud instance "at directory
level" for all subaccounts in it?

*Solution:* Directories only group and reserve; services are consumed in
subaccounts (SRC-BTP-002). Create a shared subaccount or use the service's own
sharing mechanism.

## 23. Interview questions and answers

1. **What is a global account?** The realisation of a contract with SAP; it holds
   entitlements and quotas, manages subaccounts and members, and is region- and
   environment-independent (SRC-BTP-001).
2. **What is a subaccount used for?** Deploying applications, creating service
   instances, subscribing to SaaS, configuring trust and role collections; it is
   bound to one region and isolated from other subaccounts.
3. **Entitlement versus quota?** An entitlement is the right to use a service
   plan; quota is the quantity of that plan you may consume (SRC-BTP-002).
4. **Fixed versus unlimited quota?** Fixed is typical for subscription contracts
   (upper limit across the global account); unlimited is typical for
   consumption-based contracts, with billing based on usage (SRC-BTP-002).
5. **What do directories add?** Grouping and filtering, cost monitoring for
   consumption contracts, optional entitlement reservation and delegated
   authorisation management (SRC-BTP-001).
6. **How deep can the hierarchy be?** Up to 7 levels in total, so at most 5
   directory levels between global account and the lowest subaccount
   (SRC-BTP-001).
7. **How does a subaccount relate to a Cloud Foundry org and a Kyma cluster?**
   1:1 with the CF org; 1:n with Kyma clusters (SRC-BTP-001).
8. **Trial or free tier for a team proof of concept?** Free tier plans in an
   enterprise account; trial accounts are personal, limited to 90 days and not
   for team development (SRC-BTP-006).
9. **How would you prevent one CF space using all memory quota?** Space quota
   plans (SRC-BTP-002).
10. **How do you automate account set-up?** btp CLI, Cloud Management service
    REST APIs, or the Terraform provider for SAP BTP; keep credentials out of
    code and review plans before applying.
11. **What did the 2026 SAP Business AI Platform branding change for the account
    model?** Nothing structural. The SAP-authored announcement says licences and
    features are unchanged (SRC-ARCH-010); the account model documentation is the
    same.
12. **Where do you check whether a service is available in a region and under
    your commercial model?** The SAP Discovery Center service catalogue
    (SRC-BTP-003).

## 24. Mastery checklist

- [ ] I can draw the hierarchy and explain each level's responsibilities.
- [ ] I can explain entitlements, plans, fixed/unlimited quota, numeric and
      non-numeric assignments.
- [ ] I can design a three-stage, multi-domain layout and justify it.
- [ ] I know when to enable Manage Entitlements and Manage Authorizations on a
      directory.
- [ ] I can write btp CLI or Terraform for my design and know what to verify.
- [ ] I can explain trial versus free tier versus enterprise accounts.

## 25. Related topics

- [BTP runtimes compared](02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [Connectivity](03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [Identity and security](04-btp-identity-and-security.md) (SAP-BTP-IDENTITY-SECURITY-001)
- [Core developer services](05-btp-core-developer-services.md) (SAP-BTP-SERVICES-001)
- [Commercial models and cost](06-btp-commercial-models-and-cost.md) (SAP-BTP-COMMERCIAL-001)
- [On-stack vs side-by-side](07-on-stack-vs-side-by-side-decision-guide.md) (SAP-BTP-EXTENSION-DECISION-001)
- [BTP ABAP environment](../04-ABAP-Cloud/04-btp-abap-environment.md) (SAP-CLOUD-BTP-ABAP-001)
- [SAP deployment models](../01-SAP-Architecture/01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001)

## 26. Official documentation and references

- SRC-BTP-001 Account Model; SRC-BTP-002 Entitlements and Quotas; SRC-BTP-003
  Commercial Models; SRC-BTP-006 Trial Accounts and Free Tier; SRC-BTP-007
  Getting a Global Account; SRC-BTP-008 Environments (all SAP Help, read from the
  SAP-docs GitHub sources).
- SRC-ARCH-010 and SRC-BTP-025 for the 2026 naming.
- SRC-CLOUD-006 for ABAP environment sizing guidance (one system per subaccount).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the hierarchy, entitlement and quota rules; Medium for CLI
  and Terraform syntax.
- Verified against: SRC-BTP-001, SRC-BTP-002, SRC-BTP-003, SRC-BTP-004,
  SRC-BTP-006, SRC-BTP-007, SRC-BTP-008, SRC-ARCH-010, SRC-BTP-025.
- Not verified: exact btp CLI parameter names for directory features and labels;
  Terraform resource attributes other than `btp_subaccount_entitlement`; service
  and plan technical names (examples only); whether SAP Help will retitle the
  BTP guide under the new brand.
