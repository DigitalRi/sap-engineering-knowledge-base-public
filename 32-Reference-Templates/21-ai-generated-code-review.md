---
id: SAP-TMPL-AI-GENERATED-CODE-REVIEW-001
title: "AI-generated code review template"
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
prerequisites: [SAP-AI-GOVERNANCE-001]
deployment_models: [NOT_APPLICABLE]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, ai-review]
sources: [SRC-AI-005, SRC-EDITION-001, SRC-CC-002]
---

# AI-generated code review template

Review AI output as an untrusted proposal. A second model's agreement
does not prove an API exists or that the code runs. A human reviewer owns
acceptance and can approve design exploration separately from transport.

## Blank form

| Field | Entry |
| --- | --- |
| Traceability | Change revision, author, reviewer, tool/model if known, approved prompt summary without private data |
| Scope and provenance | Generated vs manually changed areas, original sources, originality/license checks and human-only decisions |
| Target | Edition, release/FPS, language/dialect and approved test environment |
| Identifier/API inventory | Each generated object, signature, API state/contract/visibility and source or target evidence |
| Safety and behavior | Authorization, side effects, error paths, data exposure, dependency/config review |
| Evidence ledger | Syntax/activation, ATC variant, unit/integration/runtime with actual status; note mocks and skipped runs separately |
| Decision | Accept / request changes / hold; blockers, reviewer and re-review criteria |

## Filled example: Generated stock summary

Illustrative synthetic review; no generated executable code was submitted,
activated or tested. The design proposes a read-only stock summary for a
compatible cloud target. The model describes a standard API generically
but supplies no proof of a usable signature or release contract.

| Check | Evidence (example) | Decision |
| --- | --- | --- |
| Provenance | Redacted brief uses fictional item identifiers; no workplace data | Proceed with design review only |
| Dependency and contract | No target evidence for the alleged standard API | Request verified identifier/signature or a documented alternative |
| Authorization | No fixture demonstrates denied inventory access | Require positive and denied role checks |
| Activation/runtime | No sandbox run, no ATC evidence | Not verified; no transport approval |

Human reviewer records their own API evidence and tests the candidate at
the stated release before approving. Use the [target verification checklist](../30-Code-Examples/01-target-verification.md);
do not paste private prompts or production traces into public records.

See [AI governance](../18-AI-Engineering/04-ai-governance-and-security.md),
[SAP ABAP agent configuration](https://help.sap.com/docs/abap-ai/generative-ai-in-abap-cloud/agent-configuration) (SRC-AI-005),
[SAP Help: finding released APIs](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/finding-released-apis-and-deprecated-objects) (SRC-EDITION-001),
and [SAP ATC governance recommendations](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002).
