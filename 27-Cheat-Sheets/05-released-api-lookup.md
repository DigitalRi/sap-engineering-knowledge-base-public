---
id: SAP-CHEAT-RELEASED-API-LOOKUP-001
title: Released API lookup quick reference
domain: CHEAT
type: reference
difficulty: intermediate
priority: P0
prerequisites: [SAP-CLOUD-RELEASED-APIS-001]
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: documentation_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
tags: [cheat-sheet, released-api, api-state, release-contract]
sources: [SRC-CLOUD-001, SRC-CLOUD-004, SRC-EDITION-001, SRC-EDITION-008, SRC-CHEAT-008]
---

# Released API lookup

**First decide:** Do you need to extend an object, call it inside ABAP or invoke an API remotely? The same business concept can have different interfaces for each.

| Contract | Purpose | Where to look |
| --- | --- | --- |
| C0 | Extend an object through its documented extension points | ADT API State and extension documentation. |
| C1 | Use within the ABAP system | ADT Released Objects / API State; check visibility **Use in Cloud Development** versus **Use in Key User Apps**. |
| C2 | Use as a remote API | Product-specific API entry and supported target service configuration. |
| C3 | Manage configuration content | Exact configuration object and documented persistence contract. |
| C4 | Reuse in AMDP | Exact AMDP API and its release contract; not an authorization or general SQL contract. |

**Lookup recipe**

1. Record product, edition, release/FPS, consumer language version and the operation you need. Read is not equivalent to write.
2. For on-stack use, search ADT using `api:USE_IN_CLOUD_DEVELOPMENT` where supported; inspect **Properties → API State**. Check the actual object, release contract, visibility, signature/fields and deprecation or successor.
3. For remote use, find the API in [SAP Business Accelerator Hub](https://api.sap.com/) (formerly SAP API Business Hub). Match edition, API version and method; check authentication, permissions and any applicable communication scenario/arrangement in the target.
4. Treat the Cloudification Repository and catalogue as discovery aids, not proof for your system. If nothing fits, document the search, assess supported alternatives or record an exception; do not treat an unreleased dependency as released because it is wrapped.

**Evidence to save:** Object and action, target release, state/contract/visibility, documentation URL, and a permitted/denied test result or an explicit unverified label.

**References:** [SAP release contracts](https://help.sap.com/docs/abap-cloud/abap-keywords/release-contract?locale=en-US&state=PRODUCTION&version=latest) · [SAP ADT search](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/finding-released-apis-and-deprecated-objects) · [API discovery module](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)
