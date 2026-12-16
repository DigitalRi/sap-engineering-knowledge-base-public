---
id: SAP-CHEAT-EML-001
title: RAP EML quick reference
domain: CHEAT
type: reference
difficulty: intermediate
priority: P0
prerequisites: [SAP-RAP-EML-001]
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: documentation_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
tags: [cheat-sheet, rap, eml, transaction]
sources: [SRC-RAP-010, SRC-RAP-015, SRC-CHEAT-006, SRC-CHEAT-007]
---

# RAP Entity Manipulation Language (EML)

Use EML for RAP business object operations; ABAP SQL does not execute RAP actions, checks or save logic. This is a keyword map, not runnable ABAP.

| Need | EML | What to capture |
| --- | --- | --- |
| Read instances or associations | `READ ENTITIES`, `BY` for read-by-association | Result, failures and messages; association links when needed. |
| Create or update | `MODIFY ENTITIES` with `CREATE`, `UPDATE` or create-by-association | Requested fields, identifiers and `MAPPED`, `FAILED`, `REPORTED`. |
| Request a transition | `MODIFY ENTITIES` with `EXECUTE` for an action | Action input/result where declared; failure reason and reported messages. |
| Save at the owning non-RAP consumer boundary | `COMMIT ENTITIES` | Check `sy-subrc` immediately; request save-phase failures/messages in a supported response form. |
| Discard changes | `ROLLBACK ENTITIES` from the appropriate consumer boundary | Confirm the intended unit of work was abandoned; re-read as needed. |

- `%cid` correlates input to created instances; `%cid_ref` links to a create in the same request where supported. `%tky` is the technical transaction key. Check generated types, especially with draft and late numbering.
- `MAPPED` is not a committed result; `FAILED` identifies unsuccessful instances and `REPORTED` carries messages. State messages can appear on a subsequent read. A successful modify does not prove save succeeded.
- A behavior handler must not issue its own commit. `IN LOCAL MODE` is for internal own-BO logic where allowed, not an external consumer or an authorization test. Exercise denied operations through the ordinary consumer path.

**References:** [SAP EML guide](https://help.sap.com/docs/abap-cloud/abap-rap/entity-manipulation-language-eml) · [SAP message behavior](https://help.sap.com/docs/abap-cloud/abap-rap/message-behavior-in-eml-entity-manipulation-language?locale=en-US) · [EML module](../06-RAP/05-eml.md)
