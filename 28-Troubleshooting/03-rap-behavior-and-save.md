---
id: SAP-TRBL-RAP-SAVE-001
title: "RAP behavior, save and concurrency troubleshooting"
domain: TRBL
type: guide
difficulty: intermediate
priority: P1
prerequisites: ["SAP-RAP-BEHAVIOR-001","SAP-RAP-EML-001"]
related_topics: []
deployment_models: ["S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD","S4HANA_PUBLIC_CLOUD","BTP_ABAP_ENVIRONMENT"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
estimated_hours: 1
tags: ["rap","eml","draft","etag","save-sequence"]
aliases: ["RAP save failed","RAP action disabled","draft activation failed"]
sources: ["SRC-TRBL-008","SRC-TRBL-009","SRC-TRBL-010","SRC-TRBL-011","SRC-RAP-006","SRC-RAP-015","SRC-ENH-014"]
---

# RAP behavior, save and concurrency troubleshooting

Identify the BO implementation (managed or unmanaged), draft state, operation, consumer and service binding (if any). A buffered modify, a draft update and an active save are different outcomes. An EML failure and an OData failure should be correlated, not assumed identical.

> **Unverified:** These are generic diagnosis playbooks, not incident records. Tool access, feature support, release boundaries and the proposed checks were not tested in an SAP system. Use the documentation for the target release.

## Modify returns normally, but the active record is absent

- **Symptom:** An EML call returns without a runtime error, yet no active record is seen from a separate transaction.
- **Likely causes:** Interaction failure was ignored, only the transactional buffer changed, a draft was updated, or an early-save validation rejected a record.
- **Diagnose:** Inspect `FAILED`, `REPORTED`, and `MAPPED` where applicable to the operation. For an external EML caller that owns the RAP transaction, inspect the authorized save response as well as the modify response. With ADT Cross Trace or debugger on a supported release, locate the first failing handler or save phase. Identify whether the key is draft or active.
- **Fix:** Correct the validation input, mapping, or transaction owner and surface the instance-specific error. Keep commit/rollback under the appropriate owner; do not introduce an explicit commit into a RAP behavior handler. In a service flow let the framework control its save.
- **Validate:** Test a successful create and a deliberately invalid one. Re-read from a separate transaction after the successful save; confirm no active record for the failed case.

## An action is missing, greyed out or rejected

- **Symptom:** A service consumer cannot use an action that appears in a BO definition.
- **Likely causes:** Action not exposed by the behavior projection, stale service metadata, dynamic feature restrictions for the current state, or a separate authorization failure.
- **Diagnose:** Check the actual service binding and service metadata first. If exposed, compare feature results for valid and invalid instances, then check business authorization with the affected synthetic role. Check that the correct draft or active instance is targeted. If only the UI fails, compare its network response with the intended binding.
- **Fix:** Project and expose the action intentionally, adjust metadata or application behavior to reflect legitimate business states, or correct least-privilege authorization. Do not remove backend controls just to enable a button.
- **Validate:** Exercise exposed/actionable, disabled-by-state and denied-by-role cases separately. A hidden or disabled button is not proof of backend authorization.

## Draft resumes or updates fail after concurrent edits

- **Symptom:** A second session cannot edit, or a previously loaded modification fails a precondition.
- **Likely causes:** A valid exclusive draft lock, a stale entity ETag in the client, or a changed active version detected by total ETag at draft resume.
- **Diagnose:** Record the request and current draft/active context without recording tokens. Distinguish a stale client ETag from the BO's draft-to-active total ETag and locking state. Review the target's behavior and service metadata; if needed use a short authorized trace for the relevant BO operation.
- **Fix:** Refresh and reconcile user's edits against current data on a stale version. Correct modeled ETag fields or the managed/unmanaged write path if the audit evidence shows that a legitimate change fails to update them. Do not bypass preconditions or remove another user's lock as a shortcut.
- **Validate:** In two test sessions, prove that a current update succeeds, a stale update is refused, and an expected draft-resume conflict does not lose the newer active change.

See [RAP EML](../06-RAP/05-eml.md), [draft handling](../06-RAP/04-draft-handling.md) and [RAP tests](../06-RAP/10-rap-testing.md).

## Sources

- SRC-TRBL-008: [RAP Validations](https://help.sap.com/docs/abap-cloud/abap-rap/validations)
- SRC-TRBL-009: [RAP Draft Runtime](https://help.sap.com/docs/abap-cloud/abap-rap/draft-runtime)
- SRC-TRBL-010: [RAP Instance Feature Control](https://help.sap.com/docs/abap-cloud/abap-rap/instance-feature-control)
- SRC-TRBL-011: [ABAP Keyword Documentation: RAP ETag](https://help.sap.com/docs/abap-cloud/abap-keywords/rap-etag)
- SRC-RAP-006: [Service Binding (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/service-binding)
- SRC-RAP-015: [ABAP cheat sheet - ABAP for RAP: Entity Manipulation Language (ABAP EML)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/08_EML_ABAP_for_RAP.md)
- SRC-ENH-014: [ABAP Development Tools user guide: Working with ABAP Cross Trace](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/working-with-abap-cross-trace)
