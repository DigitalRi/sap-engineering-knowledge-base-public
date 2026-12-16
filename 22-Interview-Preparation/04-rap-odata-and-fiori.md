---
id: SAP-INTV-RAP-ODATA-AND-FIORI-001
title: RAP OData and Fiori
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-RAP-MANAGED-001
- SAP-RAP-UNMANAGED-001
- SAP-RAP-DRAFT-001
- SAP-RAP-ODATA-001
- SAP-RAP-TESTING-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- interview
- question-bank
sources:
- SRC-RAP-009
- SRC-RAP-010
- SRC-RAP-022
- SRC-RAP-023
- SRC-RAP-004
- SRC-RAP-005
- SRC-RAP-006
- SRC-RAP-007
- SRC-RAP-008
- SRC-RAP-015
---

# RAP OData and Fiori

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q04.1.1 · Business object contracts

**Question:** What does a RAP BO combine?

**Model answer:** A data model and behavior contract with exposure where needed.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q04.1.2 · Business object contracts

**Question:** What separates projection from persistence model?

**Model answer:** Projection shapes consumption/use cases; it should not be treated as the persistence or save owner.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q04.2.1 · Managed and unmanaged save

**Question:** What does managed RAP typically supply?

**Model answer:** Standard transactional handling and suitable persistence behavior where the framework supports it.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q04.2.2 · Managed and unmanaged save

**Question:** When examine unmanaged behavior?

**Model answer:** When compatible legacy rules or persistence work require explicit implementation that managed behavior cannot express.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q04.3.1 · Draft and concurrency

**Question:** Why use draft?

**Model answer:** To support interrupted editing and validation without exposing incomplete state as the active business record.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q04.3.2 · Draft and concurrency

**Question:** What should a read-only list normally represent?

**Model answer:** The intended active or explicitly marked draft state; do not mix the two accidentally.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q04.4.1 · Services and client compatibility

**Question:** What is a service binding for?

**Model answer:** To bind a service definition to a supported protocol/exposure type for the consumer.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q04.4.2 · Services and client compatibility

**Question:** Are OData V2 and V4 interchangeable?

**Model answer:** No. Verify client capability, metadata, behavior and supported features for the binding.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q04.5.1 · Fiori behavior and test layers

**Question:** When fit Fiori elements?

**Model answer:** For supported standard patterns where metadata and released extension points express the UX.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q04.5.2 · Fiori behavior and test layers

**Question:** What's wrong with UI-only authorization?

**Model answer:** Clients can call the service independently; the backend must enforce actions and data access.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q04.1.3 · Business object contracts

**Question:** How do you model request header and items?

**Model answer:** Use a root and dependent composition, explicit transactional behavior and consistent IDs and messages.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q04.2.3 · Managed and unmanaged save

**Question:** What should you prototype before bridging classic code?

**Model answer:** Transaction contract, lock owner, commit behavior, mapping and failure propagation against a mock, then target evidence.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q04.3.3 · Draft and concurrency

**Question:** How do you test two-user editing?

**Model answer:** Create two sessions, start/update/activate, simulate stale changes and assert expected conflict and persistence.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q04.4.3 · Services and client compatibility

**Question:** How do you smoke-test a list app?

**Model answer:** Read/paging, filters, details, action messages and auth with known fixtures and roles.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q04.5.3 · Fiori behavior and test layers

**Question:** How do you demonstrate a failing approval correctly?

**Model answer:** Assert service failure and unchanged status, then show meaningful UI feedback under the restricted user.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q04.1.4 · Business object contracts

**Question:** A validation fails for a child after other child modifications. What should you verify?

**Model answer:** The failed instance is reported, the transaction does not commit unintended partial writes, and messages reach the consumer.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q04.2.4 · Managed and unmanaged save

**Question:** A BAPI-style routine performs an internal commit. What do you do?

**Model answer:** Do not treat it as safe inside RAP save. Use a compatible released alternative or redesign the boundary.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q04.3.4 · Draft and concurrency

**Question:** A draft can be edited but cannot activate. What do you inspect?

**Model answer:** Validate required fields, action authorization, save rules, transaction errors and relevant binding configuration.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q04.4.4 · Services and client compatibility

**Question:** A partner fails after moving to a new service. What evidence do you inspect?

**Model answer:** Metadata, keys, data types, payload and error semantics, versioned route, query options, and auth context.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q04.5.4 · Fiori behavior and test layers

**Question:** Side effects are configured but the displayed total stays stale. What next?

**Model answer:** Inspect binding/version support, triggering operation, target metadata and service response before adding client refresh hacks.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q04.1.5 · Business object contracts

**Question:** How do you reuse a BO across two service surfaces?

**Model answer:** Define a stable interface and projections per consumer, with shared behavior rules and separate contract and authorization tests. Publish only the required operations and fields on each projection, for example draft UI interaction versus a narrower API. Keep invariants in the core behavior, not in a client. Exercise allowed and denied actions, metadata and error shape separately through each actual binding (SRC-RAP-006, SRC-RAP-009).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q04.2.5 · Managed and unmanaged save

**Question:** How would you detect inconsistent save behavior?

**Model answer:** Observe interaction/save stages under competing calls, simulate failure and check persistence, status and lock cleanup. Construct competing edits and a save failure after an otherwise valid request. Compare persisted state, returned failure/messages and what a subsequent read sees; retry only when the earlier outcome is known. Check explicitly for a wrapped API committing outside framework control (SRC-RAP-009, SRC-RAP-010).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q04.3.5 · Draft and concurrency

**Question:** How do you operate around old abandoned drafts?

**Model answer:** Confirm retention rules and cleanup behavior; test that cleanup doesn't remove active records or hide errors. Identify what counts as abandoned with the business owner and verify the supported cleanup mechanism for that target. Sample draft age and ownership before removing anything, and validate activation, resume and cleanup with synthetic drafts. Do not treat old age alone as proof that in-flight work is disposable (SRC-RAP-004).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q04.4.5 · Services and client compatibility

**Question:** How do you coordinate a versioned deprecation?

**Model answer:** Inventory consumers, agree a compatibility window and contract checks, track actual usage and stop only after a verified cutover. Publish the exact behavior changed, migration fixtures and deadline. Compare real contract usage while clients migrate, including low-frequency batches and UI variants. Define an exception path for lagging consumers and keep the old binding until the removal decision has evidence or explicit risk approval (SRC-RAP-006).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q04.5.5 · Fiori behavior and test layers

**Question:** How do you test contract and UX separately?

**Model answer:** Use service tests for auth/errors/concurrency and device tests for focus, navigation, feedback and accessibility. In service tests, assert authorization denial, validation messages and optimistic concurrency results without involving the browser. In UI tests, confirm the client exposes those outcomes, restores focus and can recover after refresh. For example, a correct save rejection still fails the UX test if the message is inaccessible (SRC-RAP-007, SRC-RAP-008).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q04.1.6 · Business object contracts

**Question:** What would you require before publishing a BO contract?

**Model answer:** Owner, supported service binding, compatibility policy, auth, error semantics, rollback behavior, runtime evidence and consumers. Require an owner and supported target binding, then publish key and field semantics, validation/action outcomes and compatible evolution rules. Exercise retries, missing permissions and concurrent changes with consumers. Defer publication if the service can acknowledge success without an agreed durable business outcome (SRC-RAP-006, SRC-RAP-009).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q04.2.6 · Managed and unmanaged save

**Question:** When choose a separate migration from a RAP facade?

**Model answer:** When no compatible transaction contract exists or maintenance complexity outweighs keeping legacy behavior, with an incremental fallback plan. Characterize the legacy transaction first: lock, update, commit and rollback. If it commits internally and cannot safely participate in the target RAP sequence, do not hide that behind a facade. Migrate the affected write slice incrementally, with reconciled sandbox comparisons and routing back to the old owner where feasible (SRC-RAP-009, SRC-RAP-023).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q04.3.6 · Draft and concurrency

**Question:** Architecture asks for collaborative editing. What do you verify?

**Model answer:** Release and binding availability, conflict model, roles, audit, business need and fallback before committing to it. Confirm collaborative draft support for the exact release and UI/binding combination. Demonstrate two authorized users and a denied third user, conflict handling, recovery after disconnect and activation semantics. If the true need is to review rather than coedit, a separate approval action is cheaper to operate (SRC-RAP-004, SRC-RAP-005).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q04.4.6 · Services and client compatibility

**Question:** How do you choose one versus multiple bindings?

**Model answer:** Score consumer capability, required semantics and support cost. A clear compatibility path can justify temporarily operating both. Prefer one binding when support, semantics and clients align. Use separate bindings if a supported UI and a partner API demonstrably need different projection or protocol contracts, and budget for duplicated compatibility tests and observability. Retire a transitional binding only after observing real consumer cutover (SRC-RAP-006).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q04.5.6 · Fiori behavior and test layers

**Question:** What justifies a freestyle extension?

**Model answer:** A user workflow that standard patterns cannot meet and measured usability benefit outweighs long-term testing/accessibility cost. Prove the blocked workflow with a task test, not a preference for custom UI. Try standard annotations and supported extension points first. Accept more custom code only if measured completion or accessibility improves enough to outweigh lifecycle cost, with keyboard, failure and upgrade tests in the release gate (SRC-RAP-007, SRC-RAP-008).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [Building a managed RAP business object end to end](../06-RAP/02-managed-business-objects.md) (SAP-RAP-MANAGED-001)
- [Unmanaged RAP, unmanaged save and wrapping legacy BAPIs](../06-RAP/06-unmanaged-and-legacy-wrapping.md) (SAP-RAP-UNMANAGED-001)
- [Draft handling in RAP](../06-RAP/04-draft-handling.md) (SAP-RAP-DRAFT-001)
- [Services, OData V4 and SAP Fiori elements for RAP](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)
- [Testing RAP business objects with ABAP Unit and test doubles](../06-RAP/10-rap-testing.md) (SAP-RAP-TESTING-001)

## Sources

- [ABAP Keyword Documentation - ABAP RAP Business Objects](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-rap-business-objects) (SRC-RAP-009)
- [ABAP Keyword Documentation - ABAP for RAP Business Objects](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-for-rap-business-objects) (SRC-RAP-010)
- [Implement a Wrapper for the Create Purchase Requisition (BAPI_PR_CREATE) function module](https://developers.sap.com/tutorials/abap-s4hanacloud-purchasereq-create-wrapper) (SRC-RAP-022)
- [Integrate the Wrapper into the Shopping Cart RAP BO](https://developers.sap.com/tutorials/abap-s4hanacloud-purchasereq-integrate-wrapper) (SRC-RAP-023)
- [Draft (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/draft) (SRC-RAP-004)
- [Collaborative Draft (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/collaborative-draft) (SRC-RAP-005)
- [Service Binding (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/service-binding) (SRC-RAP-006)
- [Side Effects (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/side-effects) (SRC-RAP-007)
- [Test (RAP development guide), including Used Frameworks and Tools and managed scenario test examples](https://help.sap.com/docs/abap-cloud/abap-rap/test) (SRC-RAP-008)
- [ABAP cheat sheet - ABAP for RAP: Entity Manipulation Language (ABAP EML)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/08_EML_ABAP_for_RAP.md) (SRC-RAP-015)
