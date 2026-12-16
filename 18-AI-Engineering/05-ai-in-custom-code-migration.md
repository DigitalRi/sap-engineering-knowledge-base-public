---
id: SAP-AI-MIGRATION-001
title: AI in custom code migration and ATC remediation
domain: AI
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-AI-JOULE-001
related_topics:
  - SAP-AI-JOULE-001
  - SAP-AI-MCP-001
  - SAP-AI-ASSISTANTS-001
  - SAP-AI-GOVERNANCE-001
  - SAP-AI-BUSINESS-AI-001
  - SAP-PROMPT-LIBRARY-001
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-MIG-REMEDIATION-001
  - SAP-MIG-ABAP-CLOUD-PATH-001
  - SAP-MIG-PLAN-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Target SAP S/4HANA 2023 or higher for the S/4HANA custom code migration agent (SRC-AI-010); other capabilities per roadmap"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 6
tags: [custom-code-migration, atc, remediation, s4hana-conversion, agentic, quick-fix, clean-core, joule-for-developers]
aliases: [Custom Code Migration Agent, AI-assisted ATC remediation, agentic custom code migration]
sources: [SRC-AI-001, SRC-AI-002, SRC-AI-004, SRC-AI-006, SRC-AI-008, SRC-AI-009, SRC-AI-010, SRC-CC-002, SRC-CC-003]
---

# AI in custom code migration and ATC remediation

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 6 hours |
| Market relevance | High - custom code adaptation is a major cost item in ECC-to-S/4HANA programmes. |
| Future relevance | High - SAP's roadmap adds Clean Core adaptation and application modernization agents (SRC-AI-008). |
| Clean Core relevance | High - migration is the moment to reduce custom code and move towards released APIs. |
| Products and releases | S/4HANA 2023+ targets for the S/4 agent; BTP ABAP environment per roadmap |
| Deployment models | Source ECC; targets on-premise or private cloud |

Each capability below carries a status label:

| Label | Meaning |
| --- | --- |
| **Available (SAP-documented)** | Described as available in SAP Help or an SAP-authored product post |
| **Announced** | Described by SAP as coming, with or without a date |
| **Roadmap** | Listed in SAP's roadmap, subject to change |
| **Expert judgment** | Author's assessment |

## 1. Executive summary

AI helps custom code migration in three layers:

1. **Understanding** legacy code (Explain, documentation generation):
   *Available (SAP-documented)* in Joule for Developers (SRC-AI-006).
2. **Assisted remediation** of ATC findings with AI-proposed fixes that a
   developer reviews: *Available (SAP-documented)* as the Custom Code
   Migration AI assistant and ATC AI fix tools (SRC-AI-004, SRC-AI-006).
3. **Agentic remediation at scale**: an agent that runs deterministic quick
   fixes first, then AI fixes with confidence scores, collecting changes in
   one transport for developer review. *Available (SAP-documented)* for
   S/4HANA 2023+ targets according to an SAP product post (SRC-AI-010);
   further agents are *Roadmap* (SRC-AI-008).

Deterministic tooling (ATC, quick fixes, the Simplification Database and
Cloudification Repository) remains the foundation. AI covers the long tail
of findings that rules cannot fix mechanically.

## 2. Learning objectives

- Explain the classic custom code migration process and where AI fits.
- Describe SAP's agentic migration loop and its prerequisites.
- Plan a review process for AI fixes based on confidence scores.
- Use general-purpose assistants for remediation safely.

## 3. Prerequisites

[SAP-AI-JOULE-001](01-joule-for-developers-and-abap-ai.md); basic knowledge
of the ATC S/4HANA readiness checks and the custom code migration process.

## 4. Conceptual explanation

### 4.1 Classic process

1. **Scope**: usage data (for example SCMON or UPL) to find unused code;
   decommission it.
2. **Analyse**: remote ATC with S/4HANA readiness checks against the
   Simplification Database.
3. **Adapt**: quick fixes where available, manual fixes otherwise.
4. **Test and stabilise**.

> **Expert judgment:** Decommissioning unused code remains the largest
> single saving. AI does not change that; do not let an agent fix code
> nobody runs.

### 4.2 SAP's agentic custom code migration (S/4HANA)

According to the SAP product post (SRC-AI-010), paraphrased:

| Aspect | Description | Status |
| --- | --- | --- |
| Target | SAP S/4HANA 2023 or higher, on-premise or private cloud | Available (SAP-documented) |
| Entry | ATC findings from S/4HANA readiness checks | Available (SAP-documented) |
| Order of fixes | Deterministic quick fixes first, AI fixes for the rest | Available (SAP-documented) |
| Confidence | Each AI fix carries a confidence score; low-confidence proposals are inserted as comments rather than code | Available (SAP-documented) |
| Transport | Changes collected in a single transport | Available (SAP-documented) |
| Results | Exportable list (CSV) of what was changed | Available (SAP-documented) |
| Human role | Developer reviews, adjusts and activates | Available (SAP-documented) |
| Run mode | Can run unattended (for example overnight) | Available (SAP-documented) |
| SAP Notes | The post names prerequisite and limitation notes (3743859, 3721223, 3757335; limitations 3759994) | Note numbers taken from the SAP post; content not read here |
| Field length extension | The post describes a check variant without field length extension checks (pattern `S4HANA_READINESS_<year>_NO_FLE`) | Requires target-system verification |
| AI Units | Agentic tools consume AI Units (SRC-AI-002) | Available (SAP-documented) |

```mermaid
sequenceDiagram
  participant Dev as Developer
  participant Agent as Migration agent
  participant ATC as ATC readiness checks
  participant QF as Quick fixes
  participant AI as AI fix proposals
  participant TR as Transport
  Dev->>Agent: Start for scope (package or object list)
  Agent->>ATC: Read findings
  Agent->>QF: Apply deterministic fixes
  Agent->>AI: Propose fixes for remaining findings
  AI-->>Agent: Fix plus confidence score
  Agent->>TR: Record high-confidence code changes
  Agent->>TR: Record low-confidence proposals as comments
  Agent-->>Dev: Result list (CSV)
  Dev->>Dev: Review, adjust, activate, test
```

### 4.3 Roadmap items

From SAP's roadmap for ABAP AI (SRC-AI-008), all *Roadmap*:

| Item | Indicated timing | Note |
| --- | --- | --- |
| Custom Code Migration Agent for BTP ABAP environment | Q4/2026 | Overlaps in name with the S/4 agent above; scope differs |
| Clean Core Adaptation Agent | Q4/2026 | For moving code towards released APIs |
| Application Modernization Agent | Q1/2027 and Private Edition 2027 | Broader modernization |
| Explain for further object types and CVA findings | Indicated on roadmap | |

> **Unverified:** The roadmap lists a Custom Code Migration Agent for Q4/2026
> in the BTP ABAP environment context, while the S/4 agent post describes
> availability for S/4HANA 2023+ targets. They appear to be different
> deliveries; confirm the scope for your landscape.

### 4.4 Using general-purpose assistants for remediation

Where J4D is not available, Claude Code or Copilot can help with:

- Explaining a finding and the related simplification item.
- Drafting a fix for review in an abapGit repository.
- Batch-reviewing similar findings for a common pattern.
- Drafting test cases for adapted code.

Limits: they do not know the Simplification Database or your release, and
they hallucinate successor objects. Ground them with the finding text, the
relevant simplification item, and released-object data from the
Cloudification Repository (SRC-CC-003). Use prompts from the prompt library
(SAP-PROMPT-LIBRARY-001), for example the released-successor prompt.

### 4.5 Typical finding categories and AI suitability

| Finding type | Deterministic fix? | AI suitability (expert judgment) |
| --- | --- | --- |
| `SELECT` without `ORDER BY` relying on implicit sort | Often quick fix | Low need |
| Material number length (MATNR extension) | Partial | Medium; review type flows |
| Data model change (e.g. tables replaced by new data model) | Rarely | Medium to high; risky - verify semantics |
| Removed transactions or functions | No | High value for explanation; fix needs design |
| Native SQL / database-specific code | No | Medium; needs performance review |
| Customer exits replaced by new extension points | No | Low; needs design decisions |

## 5. Internal working and architecture

The S/4 agent combines ATC as the rule engine, ABAP quick fixes as the
deterministic layer and an LLM-based proposal layer via SAP's AI services.
The developer remains the activation gate.

## 6. Business use cases

- Reduce effort and calendar time for adaptation in conversions.
- Free experienced developers for design-heavy findings.
- Produce consistent documentation of changes for audit.

## 7. Technical use cases

- Overnight remediation runs over a package, reviewed next day.
- AI explanations attached to complex findings for functional teams.
- Pattern detection across thousands of similar findings.

## 8. Step-by-step implementation (S/4 agent, at a high level)

1. Confirm entitlement (J4D, AI Units) and target release (S/4HANA 2023+).
2. Implement the SAP Notes named in the SAP post and read the limitations
   note.
3. Run ATC readiness checks with the appropriate variant.
4. Start the agent for a small pilot scope; review all fixes.
5. Define a review rule by confidence band (example below).
6. Scale to larger scopes; keep sampling high-confidence fixes.

> **Unverified:** Exact transaction or ADT entry points for starting the
> agent were not confirmed in this research. Follow SAP Help for your
> release.

## 9. Code examples

### Example 1: Review policy by confidence band (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (agent output review) |
| Target release | S/4HANA 2023+ |
| ABAP language version | Not applicable |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Confidence scale and thresholds are team choices; SAP's scale not verified |
| Verification | Illustrative or pseudocode |

```yaml
review_policy:
  deterministic_quick_fix:
    review: sample 10 percent per package
  ai_fix_high_confidence:
    review: every fix read by a developer before activation
    tests: run ABAP Unit of affected objects
  ai_fix_low_confidence_as_comment:
    review: treat as hint; developer implements fix manually
  all:
    gates: [syntax_check, atc_readiness_recheck, abap_unit, functional_test]
    evidence: export result list and attach to change record
```

### Example 2: Typical adaptation pattern (illustrative)

A common readiness finding is reliance on implicit sort order. The fix is
explicit ordering.

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | Any S/4HANA release |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom table `ZPUR_APPROVAL` with key fields `PURCHASE_ORDER` and `APPROVAL_STEP` (example custom object) |
| Required released APIs | None |
| Clean Core | Level C or better depending on context; custom table access only |
| Known limitations | Sorting must match the business requirement, not just the key |
| Verification | Illustrative or pseudocode |

```abap
" Before: relies on implicit order, later used with READ ... BINARY SEARCH
SELECT purchase_order, approval_step, status
  FROM zpur_approval
  WHERE purchase_order IN @po_range
  INTO TABLE @DATA(approvals).

" After: order is explicit and matches the binary search key
SELECT purchase_order, approval_step, status
  FROM zpur_approval
  WHERE purchase_order IN @po_range
  ORDER BY purchase_order, approval_step
  INTO TABLE @DATA(approvals_sorted).
```

## 10. Explanation of the code

The review policy makes explicit that "high confidence" does not mean "no
review". The ABAP example shows the kind of fix that deterministic tooling
often handles; AI value is higher for findings that need understanding of
the replaced data model.

## 11. Diagrams

See section 4.2.

## 12. Best practices

1. Decommission before you remediate.
2. Run deterministic fixes first (SAP's agent already does this).
3. Pilot on a small scope and measure review effort and defect rate.
4. Keep AI fixes in separate, reviewable transports.
5. Re-run ATC after fixes; run tests; involve functional testers.
6. Use migration as a Clean Core opportunity: ask whether the code should
   become a released-API extension instead of being adapted.

## 13. Common mistakes

- Activating agent output without reading it.
- Measuring success by finding count instead of correct behaviour.
- Ignoring the limitations note.
- Treating comments with low-confidence proposals as resolved findings.

## 14. Anti-patterns

- "Lift and shift with AI": adapting every object mechanically, including
  dead and duplicate code.
- Using an AI to argue for ATC exemptions in bulk.

## 15. Performance considerations

AI fixes for data model changes can produce correct but slow code (for
example replacing a single read with several joins). Review performance
for high-volume programs and use the SQL Monitor or runtime analysis on
representative data.

## 16. Security considerations

- Migration scope often includes sensitive financial and HR code; apply
  the data classification from SAP-AI-GOVERNANCE-001.
- AI must not remove authorisation checks when "simplifying".

## 17. Testing strategies

- Regression tests before and after (ABAP Unit where available; otherwise
  test scripts or automated UI tests).
- Compare outputs on copies of representative data in a test system.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Agent produces only comments | Confidence low; findings need design work |
| Many fixes fail activation | Release mismatch, missing notes, dependencies |
| Unexpected AI Unit consumption | Scope size; agentic tools consume units (SRC-AI-002) |

## 19. Alternatives and trade-offs

| Option | Trade-off |
| --- | --- |
| SAP agent | Integrated with ATC and quick fixes; requires entitlement and S/4 2023+ |
| Partner tools (for example automated conversion services) | Commercial and scope differences; not evaluated here |
| General-purpose assistant on abapGit repository | Flexible; no Simplification Database knowledge; more review |
| Manual | Highest control; slowest |

## 20. Real-world enterprise scenarios

1. A conversion project runs the agent overnight per package and uses a
   daily review rota with a confidence-band policy.
2. A smaller project without J4D uses Copilot on abapGit repositories with
   a prompt template that includes finding text and the simplification
   item, and reviews every change.

## 21. Hands-on exercises

1. Map ten readiness findings from a sample report to the table in 4.5.
2. Write a review policy for your team using Example 1 as a start.
3. Use the prompt library's "explain an ATC finding" prompt on a finding
   and verify the answer against the simplification item.

## 22. Exercises with reference solutions

**Exercise A.** Why does the SAP agent insert low-confidence fixes as
comments?

*Solution.* To keep uncertain changes out of executable code while still
giving the developer a starting point; the developer decides.

**Exercise B.** What is the first step before using AI on a conversion's
custom code?

*Solution.* Scope reduction with usage data: decommission unused code so no
effort is spent on it.

## 23. Interview questions and answers

1. **How does SAP's custom code migration agent work?** It processes ATC
   readiness findings, applies quick fixes first, proposes AI fixes with
   confidence scores, records changes in one transport and leaves review
   and activation to developers (SRC-AI-010).
2. **What is the target release requirement?** S/4HANA 2023 or higher
   per the SAP post (SRC-AI-010).
3. **Does AI replace ATC in migration?** No. ATC provides the findings and
   verifies fixes; AI proposes changes.
4. **What is on SAP's roadmap next?** Clean Core Adaptation Agent and
   Application Modernization Agent (SRC-AI-008), subject to change.
5. **How do you control quality?** Pilot scope, review by confidence band,
   re-run ATC, tests, sampling.
6. **Where does AI add most value?** Explaining complex findings and
   proposing fixes for non-mechanical changes.
7. **What is the biggest saving in custom code migration?**
   Decommissioning unused code.

## 24. Mastery checklist

- [ ] I can explain the classic process and the AI layers.
- [ ] I can describe the agent's loop and its prerequisites.
- [ ] I can write a confidence-based review policy.
- [ ] I can distinguish available, announced and roadmap capabilities.

## 25. Related topics

- [SAP-AI-JOULE-001](01-joule-for-developers-and-abap-ai.md)
- [SAP-AI-MCP-001](02-abap-mcp-and-agentic-development.md)
- [SAP-AI-ASSISTANTS-001](03-ai-coding-assistants-for-sap.md)
- [SAP-AI-GOVERNANCE-001](04-ai-governance-and-security.md)
- [SAP-AI-BUSINESS-AI-001](06-sap-business-ai-overview.md)
- [SAP-PROMPT-LIBRARY-001](../29-Prompt-Library/01-prompt-library.md)

## 26. Official documentation and references

- SAP-authored post on the custom code migration agent (SRC-AI-010)
- SAP Help: ABAP AI capabilities in ADT (SRC-AI-006), MCP tools (SRC-AI-004), FAQ (SRC-AI-002)
- SAP roadmap for ABAP AI (SRC-AI-008)
- ATC governance for Clean Core (SRC-CC-002); Cloudification Repository (SRC-CC-003)

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium
- Verified against: SRC-AI-010 (SAP-authored post), SRC-AI-008, SRC-AI-002, SRC-AI-004
- Not verified: content of the named SAP Notes; the exact check variant name; the agent's start transaction or UI; the confidence scale; relationship between the S/4 agent and the roadmap item for the BTP ABAP environment.
