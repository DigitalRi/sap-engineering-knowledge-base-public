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

[Machine-readable metadata (YAML)](03-rap-behavior-definitions.meta.yaml)
