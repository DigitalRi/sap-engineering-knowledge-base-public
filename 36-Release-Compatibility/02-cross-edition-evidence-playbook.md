---
id: SAP-REL-CROSS-EDITION-EVIDENCE-PLAYBOOK-001
title: Cross-edition evidence playbook
domain: REL
type: guide
difficulty: mixed
priority: P1
prerequisites:
- SAP-ARCH-DEPLOYMENT-001
- SAP-CLOUD-RELEASED-APIS-001
- SAP-BTP-RUNTIMES-001
- SAP-REL-MATRIX-001
deployment_models:
- ECC
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- BTP_KYMA
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- release-evidence
- deployment
- verification
sources:
- SRC-EDITION-001
- SRC-EDITION-002
- SRC-EDITION-003
- SRC-EDITION-004
- SRC-EDITION-005
- SRC-EDITION-006
- SRC-EDITION-008
---

# Cross-edition evidence playbook

## Start with the system, not the product label

Use this as a pre-design worksheet. An ERP edition, an ABAP language version,
a deployment model and an enabled capability are separate dimensions. The
[release matrix](01-release-compatibility-matrix.md) is a discovery aid, not
the final authority for the target combination.

| Where you are | Where to begin | What not to assume |
| --- | --- | --- |
| SAP R/3 or an old system people call R/3 | Read the [legacy path](../17-Migration/06-sap-r-3-and-ecc-maintenance-and-transition.md). Identify product, installed components, database, Unicode and maintenance separately. | R/3 and ERP 6.0 are not synonyms. A supported upgrade path for one source does not prove another. |
| SAP ERP 6.0/ECC | Use the installed enhancement package and SAP_BASIS level to scope classic ABAP, interface and conversion procedures. Inventory productive usage before removal. | Don't assume ABAP Cloud, RAP, CDS syntax or newer tests work on your exact stack. |
| S/4HANA on-premise | Check actual release/FPS/SPS and language version. Start at standard configuration, then released on-stack options; govern legacy exceptions separately. | A matching application name or lower-level object existing in the system does not prove release, permitted use or access. |
| S/4HANA Cloud Private Edition | Record stack **and** provider/customer operating responsibilities, supported add-ons and transport window. Compare ABAP Cloud and approved classic options. | Don't equate a similar software line with identical operations, permissions or supported extensions. |
| S/4HANA Cloud Public Edition | Identify business scope, key-user/developer options, supported in-stack extension point, communication scenario and tenant/landscape. | No assumption that a classic app, exit, direct table access or legacy transport procedure carries over. |
| BTP ABAP environment | Choose for a separate ABAP Cloud/RAP workload if entitlement, region, published connectivity, auth and lifecycle fit. | Its database/transaction are separate from ERP; an ERP source object's C1 release is not a remote BTP API. |
| BTP Cloud Foundry or Kyma | Choose a separately deployed service based on supported workload, region, identity, services and operating ownership. | Neither runtime provides a local SAP ERP transaction. Kyma is not a free substitute for a supported application runtime. |

## Evidence card to attach to an ADR

| Field | Evidence to capture |
| --- | --- |
| System identity | SAP product, deployment edition, exact installed component/release/FPS/SPS or tenant release, language version, date, approved sandbox. Use a synthetic system label. |
| API or framework | Public source and applicability/version, precise object/endpoint and intended operation, release state and contract/visibility, authentication/scenario and role. |
| Business semantics | Source of truth, keys, currency/units, transaction boundary, error states, load and latency/freshness budget, record-level authorization and retention. |
| Operations | Named owners for deployment, incident recovery, data reconciliation, upgrades and cost; enabled services and entitlements. |
| Proof and open gaps | Documentation seen, target inspection completed, activation/execution (if actually run), negative-role test and evidence date. Label unresolved claims. |

**Recommendation:** Require two independent gates before implementation:
the technique is shown for the product/edition and the object/operation works
in the target. A green documentation check cannot replace the second gate.

## Walkthrough: one order rule, two business requirements

The requirement has two parts: reject an invalid order **before save**; notify
buyers and aggregate exception statistics **after commit**. First demonstrate
whether standard configuration meets the first part. On on-premise or
Private Edition assess a released local extension at the relevant save point;
on Public Edition ask whether the specific app exposes a suitable supported
extension. If none exists, change or escalate the business design rather than
moving the invariant into an async subscriber. BTP is a candidate for the
post-commit notification and cross-system view, not a remote extension of the
ERP LUW. On an older ERP, evaluate and document the supported classic seam,
then validate the future target independently.

**Proof before rollout:** show one authorized valid order, one rejected
order with no persistent side effects, one unauthorized request, one replayed
notification, and a reconciliation of counts after a downstream outage. Do
not claim success from an API response alone.

## Common evidence traps

- An API Hub entry is discovery evidence, not proof of entitlement, activation,
  business field support or exact contract state on a customer's system.
- CDS view entity support alone does not establish CDC compatibility for a given
  source/association layout and subscriber. Prove inserts, changes and deletions.
- A destination/Cloud Connector tunnel is network configuration, not proof that
  the correct principal arrived or was authorized at the backend.
- A documented release family is not proof of a feature in a particular FPS,
  tenant, service plan or region.

> **Unverified:** This playbook includes no target-system execution, region
> availability, specific customer entitlements or individual API approvals.

## Practise or review these modules

- [SAP deployment models: S/4HANA on-premise, Private Edition (RISE), Public Edition (GROW), SAP Business AI Platform (formerly BTP) and ECC end of maintenance](../01-SAP-Architecture/01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001)
- [Released APIs, release contracts and API discovery](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) (SAP-CLOUD-RELEASED-APIS-001)
- [BTP runtimes compared: ABAP environment, Cloud Foundry and Kyma](../08-BTP/02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [Release compatibility matrix: ABAP Cloud, RAP, CDS, clean core governance, tools and AI features across S/4HANA 2023, 2025, Public Edition, ABAP environment and ECC](../36-Release-Compatibility/01-release-compatibility-matrix.md) (SAP-REL-MATRIX-001)

## Sources

- [Finding Released APIs and Deprecated Objects](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/finding-released-apis-and-deprecated-objects) (SRC-EDITION-001)
- [Released APIs in SAP S/4HANA Cloud Public Edition](https://help.sap.com/docs/ABAP_Cloud/bbcee501b99848bdadecd4e290db3ae4/c479660d07374c15a1a5fe83fdbb1337.html?version=s4hana_cloud) (SRC-EDITION-002)
- [ABAP Platform 2022: Developer Extensibility](https://help.sap.com/docs/ABAP_PLATFORM/738e09d24ccb4fc59a4243a83572426c/301c2885d7eb4a18ae2015604601ac82.html) (SRC-EDITION-003)
- [Developer Extensibility in SAP S/4HANA Cloud Public Edition](https://help.sap.com/docs/SAP_S4HANA_CLOUD/6aa39f1ac05441e5a23f484f31e477e7/657285a09f7148d894c27bb8e17827cf.html) (SRC-EDITION-004)
- [Extending Existing SAP Solutions Using SAP BTP](https://help.sap.com/docs/btp/btp-developers-guide/extending-existing-sap-solutions-using-sap-btp) (SRC-EDITION-005)
- [Principal Propagation](https://help.sap.com/docs/CP_CONNECTIVITY/cca91383641e40ffbe03bdc78f00f681/e2cbb48def4342048362039cc157b12e.html) (SRC-EDITION-006)
- [ABAP Keyword Documentation: Release Contract](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/release-contract?locale=en-US&state=PRODUCTION&version=latest) (SRC-EDITION-008)
