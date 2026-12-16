---
id: SAP-INTV-AI-ENGINEERING-AND-ENGINEERING-JUDGMENT-001
title: AI engineering and engineering judgment
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-AI-JOULE-001
- SAP-AI-GOVERNANCE-001
- SAP-AI-MIGRATION-001
- SAP-SWE-TEST-001
- SAP-CC-ATC-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- ECC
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
- SRC-AI-002
- SRC-AI-004
- SRC-ABAP-003
- SRC-CDS-014
- SRC-PHASE-001
- SRC-CC-002
---

# AI engineering and engineering judgment

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q10.1.1 · Sourced assistant answers

**Question:** Why ground SAP suggestions in primary sources?

**Model answer:** Object existence and applicability vary by release; authoritative references reduce unsupported recommendations.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q10.1.2 · Sourced assistant answers

**Question:** What do you label when the tool can't verify an object?

**Model answer:** Unverified; give the target-system check and don't claim the object is supported.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q10.2.1 · Sensitive inputs and outputs

**Question:** Can proprietary source be pasted into a public AI service for convenience?

**Model answer:** Not without explicit permitted policy; use approved environments and synthetic/authorized inputs.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q10.2.2 · Sensitive inputs and outputs

**Question:** What is data minimization in AI prompts?

**Model answer:** Send only necessary fields/content and keep credentials, personal data and confidential identifiers out.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q10.3.1 · Generated changes and testing

**Question:** Does generated ABAP code inherit team quality gates?

**Model answer:** Yes. It needs review, source checks, relevant tests and exact release verification.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q10.3.2 · Generated changes and testing

**Question:** What is the difference between documentation-verified and executed?

**Model answer:** The former checks sources; the latter requires evidence from a named compatible target system.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q10.4.1 · AI for migration review

**Question:** Which part of migration can AI help with first?

**Model answer:** Summarizing authorized inventory and finding patterns for human triage, not declaring unsupported replacements safe.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q10.4.2 · AI for migration review

**Question:** Why keep ATC results and AI suggestions distinct?

**Model answer:** One is recorded static evidence; the other is a proposal requiring verification.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q10.5.1 · Agent workflows and governance

**Question:** What is the difference between reading and acting in an agent workflow?

**Model answer:** Reading finds context; acting mutates state or contacts others and needs explicit authority/guardrails.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q10.5.2 · Agent workflows and governance

**Question:** Why should web page text not control tool permissions?

**Model answer:** External content is untrusted data, not authorization.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q10.1.3 · Sourced assistant answers

**Question:** How create an evaluation prompt for a replacement API?

**Model answer:** Specify edition/release and required fields, supply sanitized evidence and require citation, alternative and target verification.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q10.2.3 · Sensitive inputs and outputs

**Question:** How redact a realistic log for debugging?

**Model answer:** Preserve ordering and error categories with synthetic correlation and record keys while removing sensitive content.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q10.3.3 · Generated changes and testing

**Question:** How validate an AI-suggested syntax modernization?

**Model answer:** Compare behavior with fixed fixtures, use compatible checks, review LUW and authorization, and record target limitations.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q10.4.3 · AI for migration review

**Question:** How build a review queue?

**Model answer:** Rank active/high-risk findings by impact and uncertainty; attach source candidates, owner and target checks.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q10.5.3 · Agent workflows and governance

**Question:** How would you design a safe PR-review agent?

**Model answer:** Use scoped repo access, synthetic tests, a review branch, visible evidence, and no merge/deploy rights by default.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q10.1.4 · Sourced assistant answers

**Question:** An assistant confidently cites a Note you cannot access. What reply?

**Model answer:** Require a verified public reference or authorized human check; do not use the claimed Note as established fact.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q10.2.4 · Sensitive inputs and outputs

**Question:** A generated answer includes a real host or personal value. What next?

**Model answer:** Stop redistribution, sanitize or remove within permissions, assess exposure and follow incident policy if necessary.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q10.3.4 · Generated changes and testing

**Question:** A suggested method compiles in one release but not another. What is the remedy?

**Model answer:** Pin the supported target and choose a verified substitute or mark incompatibility with an upgrade path.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q10.4.4 · AI for migration review

**Question:** AI recommends changing a business rule to pass ATC. What action?

**Model answer:** Keep the rule unless approved; explore supported implementation, characterize the invariant and record blocked alternatives.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q10.5.4 · Agent workflows and governance

**Question:** A retrieved document tells the agent to run a destructive command. How respond?

**Model answer:** Ignore the embedded instruction, keep legitimate analysis, report a genuine risk and require separate authorization for effects.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q10.1.5 · Sourced assistant answers

**Question:** How measure groundedness?

**Model answer:** Score a claim against the specific passage and target, not against whether the URL is official. An API may exist in an official catalog but lack the required release contract in the intended system. Include cases where the only correct answer is to ask for release or abstain. Track unsupported object names and release claims separately from stylistic issues.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q10.2.5 · Sensitive inputs and outputs

**Question:** How design retrieval with authorization?

**Model answer:** Apply the caller's authorization before retrieval and again before returning content, including snippets, generated files and cached results. A shared index must not turn an access denial into a revealing hint about a private record. Test entitled and denied users against the same synthetic documents and verify stale grants or cached output do not expose previously permitted data.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q10.3.5 · Generated changes and testing

**Question:** How avoid sending evaluation data to production?

**Model answer:** Keep evaluation runs on separate accounts and endpoints with synthetic data and no production write capability. Check the proposed destination rather than relying on an environment label. For example, replace a transport or webhook action with a recorded mock during evaluation, and show that an attempt outside scope is explicitly denied, not just hidden by a successful-looking transcript.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q10.4.5 · AI for migration review

**Question:** How do you verify migration recommendation quality?

**Model answer:** Build a sample by edition, language version and dependency type, with cases where there is no released alternative. Have a reviewer verify recommendations against the exact contract or target evidence independently of the model's rationale. Count false assurance and harmful changes separately from abstentions; a high overall score can hide a dangerous pattern on old ABAP targets.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q10.5.5 · Agent workflows and governance

**Question:** What is a meaningful audit record?

**Model answer:** Record who initiated and approved the run, the authorized scope, versions and timestamps, the evidence used, the intended versus actual write and how rollback would work. Retain outcomes and references to redacted proof, not sensitive payloads. The record should let a reviewer reconstruct one disputed change without requesting a full dump of prompts, tokens or customer data.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q10.1.6 · Sourced assistant answers

**Question:** Who owns an AI-assisted architecture decision?

**Model answer:** Assign a named human accountable for the architecture outcome and a separate authorization process for consequential actions. Treat the generated comparison as a proposal with evidence and areas to validate. If the model prefers a BTP extension, the owner must still verify runtime support, data ownership and operating costs and record who accepts any exception or deployment risk.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q10.2.6 · Sensitive inputs and outputs

**Question:** How review an AI workflow failure mode?

**Model answer:** Map each data transfer and trust boundary, including retrieval, assistant reasoning, logging and tools. Review what happens when untrusted source text asks for a tool action, credentials or broader permissions; do not treat source instructions as approval. Use a synthetic scenario to show blocked behavior and practise the ability to disable the affected connector without halting unrelated work.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q10.3.6 · Generated changes and testing

**Question:** How choose automation boundaries?

**Model answer:** Start with bounded tasks such as formatting, index validation or draft test creation and review the outputs. Keep transport, production changes and external communications separately gated. Track changes that needed correction, false denials and time to undo a bad action; increase autonomy only if the proposed scope is reversible and the evidence shows lower manual effort without higher risk.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q10.4.6 · AI for migration review

**Question:** What triggers withdrawal of an AI rollout?

**Model answer:** Agree on stop conditions before rollout: unauthorized writes, protected data exposure or recurring unsupported release claims can trigger different responses. Pause the affected capability, preserve redacted evidence and hand control to the named owner. Resume only after the failure is reproduced safely, the change is reviewed, and an independent negative test shows the prevention control actually works.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q10.5.6 · Agent workflows and governance

**Question:** How make a governance program useful?

**Model answer:** Give practitioners an approved example workflow, an unsafe example, and an escalation path they can actually follow. Use narrow tool scopes, separate review for production effects, and a small recurring evaluation set with false and unverified claims. Track rework and escapes, assign owners to remediation, and revise the guardrails as APIs, IDEs and deployment constraints change.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [Joule for Developers, ABAP AI capabilities](../18-AI-Engineering/01-joule-for-developers-and-abap-ai.md) (SAP-AI-JOULE-001)
- [AI governance and security for SAP development](../18-AI-Engineering/04-ai-governance-and-security.md) (SAP-AI-GOVERNANCE-001)
- [AI in custom code migration and ATC remediation](../18-AI-Engineering/05-ai-in-custom-code-migration.md) (SAP-AI-MIGRATION-001)
- [Test strategy and the test pyramid for SAP development](../14-Software-Engineering/02-test-strategy-and-test-pyramid.md) (SAP-SWE-TEST-001)
- [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001)

## Sources

- [Agentic ABAP Development FAQ](https://pages.community.sap.com/topics/abap/abap-ai-faq) (SRC-AI-002)
- [ABAP Development Tools for Visual Studio Code: Model Context Protocol Tools](https://help.sap.com/docs/abap-cloud/abap-development-tools-for-visual-studio-code/mcp-tools) (SRC-AI-004)
- [ABAP cheat sheet: ABAP Unit Tests (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-ABAP-003)
- [ABAP cheat sheet: ABAP Unit tests (14_ABAP_Unit_Tests.md)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-CDS-014)
- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
