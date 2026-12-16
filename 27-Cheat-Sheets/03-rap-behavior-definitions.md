---
id: SAP-CHEAT-RAP-BDEF-001
title: RAP behavior definitions quick reference
domain: CHEAT
type: reference
difficulty: intermediate
priority: P0
prerequisites: [SAP-RAP-MANAGED-001, SAP-RAP-BEHAVIOR-001]
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: documentation_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
tags: [cheat-sheet, rap, bdef, bdl]
sources: [SRC-RAP-004, SRC-RAP-006, SRC-RAP-011, SRC-RAP-016, SRC-CHEAT-005]
---

# RAP behavior definitions

A behavior definition (BDEF) declares how a business object behaves. The behavior pool implements custom logic. The projection BDEF selects behavior to expose; service definition and binding expose entities and set up the protocol. This is a keyword map, not runnable BDL.

| Decide | Look for in BDL | Prove in the sandbox |
| --- | --- | --- |
| Who owns persistence? | `managed` vs. `unmanaged`; persistence and mapping where applicable | Confirm framework vs. provider responsibilities and the save boundary. |
| What can callers do? | Standard operations, `action`, create-by-association, projection `use` declarations | Test advertised actions/operations through the actual service. |
| When is logic run? | Determinations can run on modify or save; validations run on save where supported | Prove defaulting, invalid-save rejection and useful messages. |
| Who may do it? | Global/instance authorization, and feature control for operation availability | Prove denied-user behavior independently of disabled buttons. |
| How do concurrent changes behave? | `lock master` / `lock dependent by`; ETag for optimistic concurrency | Test overlapping edits and stale client updates. |
| Do we need draft? | `with draft`, draft persistence and draft actions as applicable | Test create/edit, activate and discard; confirm target draft support. |

**Build order:** CDS model and composition → interface BDEF → behavior pool → projection BDEF → service definition/binding → EML and service-level tests. Verify the exact target supports your strict mode, draft style and binding type.

**References:** [SAP BDL reference](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/36_RAP_Behavior_Definition_Language.md) · [SAP draft guide](https://help.sap.com/docs/abap-cloud/abap-rap/draft) · [SAP lock definition](https://help.sap.com/docs/abap-cloud/abap-rap/lock-definition) · [Behavior implementation](../06-RAP/03-behavior-implementation.md)
