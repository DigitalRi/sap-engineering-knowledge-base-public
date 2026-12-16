---
id: SAP-SWE-REVIEW-001
title: Code review practice and static analysis for ABAP teams
domain: SWE
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-ABAP-CLEAN-001
related_topics:
  - SAP-SWE-DESIGN-001
  - SAP-SWE-TEST-001
  - SAP-SWE-REFACTOR-001
  - SAP-SWE-DOCS-001
  - SAP-SEC-CODING-001
  - SAP-SEC-CVA-001
  - SAP-DEVOPS-CICD-001
  - SAP-DEVOPS-GIT-001
  - SAP-CC-ATC-001
  - SAP-ABAP-CLEAN-001
  - SAP-AI-ASSISTANTS-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Not release-bound; tool availability varies (ATC, code pal, ABAP Cleaner, abaplint)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 6
tags: [code-review, static-analysis, atc, code-pal, abap-cleaner, abaplint, review-checklist, pull-request, four-eyes, ai-assisted-review]
aliases: [ABAP code review, peer review, four-eyes principle, review checklist]
sources: [SRC-ABAP-006, SRC-ABAP-007, SRC-ABAP-008, SRC-SWE-003, SRC-SEC-002, SRC-SEC-011, SRC-CC-002]
---

# Code review practice and static analysis for ABAP teams

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours |
| Market relevance | High - lead developers and architects are expected to run reviews and define quality rules. |
| Future relevance | High - AI-generated code makes reviews more, not less, important. |
| Clean Core relevance | Indirect - reviews and ATC enforce Clean Core rules on every change. |
| Products and releases | ATC (all current releases), code pal for ABAP, ABAP Cleaner, abaplint |
| Deployment models | All |

## 1. Executive summary

Reviews and static analysis catch different things. **Tools** are consistent and fast at patterns: obsolete syntax, performance anti-patterns, Clean Core violations, security data flows. **Humans** are good at intent: is this the right design, is the business rule correct, is there a back door, will the next developer understand it? A good review process lets tools handle everything they can, so human attention goes to design, correctness and risk.

The ABAP Keyword Documentation explicitly recommends **two-person code inspections** to detect back doors, which tools cannot reliably find (SRC-SEC-002, SRC-SEC-011).

| Layer | Tool | Finds |
| --- | --- | --- |
| Formatting and style | ABAP Cleaner (SRC-ABAP-007) | Inconsistent formatting, many Clean ABAP style points (auto-fix) |
| Clean ABAP rules | code pal for ABAP (SRC-ABAP-008), abaplint (SRC-SWE-003) | Style and maintainability patterns |
| Platform rules | ATC with your variant (Clean Core, performance, syntax) (SRC-CC-002) | Non-released API use, performance and robustness issues |
| Security | ATC security checks / Code Vulnerability Analyzer | Injection and other data-flow issues (see [SAP-SEC-CVA-001](../16-Security/03-code-vulnerability-analyzer.md)) |
| Human review | Pull request or transport review | Design, business correctness, naming, tests, back doors |

## 2. Learning objectives

1. Define what reviews should and should not focus on.
2. Set up the tool layer so reviewers do not discuss formatting.
3. Run reviews on transports (no Git) and on pull requests (Git).
4. Use a review checklist adapted to SAP risks.
5. Review AI-generated code responsibly.
6. Give and receive review feedback constructively.

## 3. Prerequisites

[SAP-ABAP-CLEAN-001](../02-Modern-ABAP/05-clean-abap.md); helpful [SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md).

## 4. Conceptual explanation

### 4.1 Review goals

In order of importance:

1. **Correctness:** does the code do what the requirement says, including edge cases (units, currencies, empty input, mass data)?
2. **Risk:** security, authorization, data integrity, performance at production volume.
3. **Design:** right place (package, layer), right abstraction, testability.
4. **Tests:** do tests exist and do they test behaviour?
5. **Readability:** names, structure, comments where intent is not obvious.

Formatting and simple style issues should never appear in human comments - ABAP Cleaner and linters handle them.

### 4.2 Review without Git

Many on-premise teams have no pull requests. Workable options:

- review on **transport release** using ADT compare (version history) and an agreed checklist, with the reviewer recorded in the change record;
- export changed objects with abapGit into a review repository for diff views (see [SAP-DEVOPS-GIT-001](../15-DevOps/02-git-abapgit-and-gcts.md));
- use gCTS commits as review units where gCTS is in place.

### 4.3 Review with Git

Pull requests on gCTS or abapGit repositories, or software components with your own Git (BYOG), give diff views, comments and required approvals. Linting with abaplint can run automatically on each pull request (see [SAP-DEVOPS-CICD-001](../15-DevOps/04-ci-cd-for-abap.md)).

### 4.4 AI-assisted review and AI-generated code

AI assistants can summarise changes, suggest tests and flag suspicious patterns. They also produce plausible but wrong code - non-existent APIs, non-released objects, concatenated SQL. Rules:

- AI output is a contribution like any other: same ATC gate, same human review.
- Reviewers check that every SAP object used exists and is released where required.
- No production data or secrets in prompts (see [SAP-AI-ASSISTANTS-001](../18-AI-Engineering/03-ai-coding-assistants-for-sap.md)).

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    DEV[Developer change] --> CLEAN[ABAP Cleaner on save]
    CLEAN --> ATC[ATC: Clean Core, performance, security]
    ATC --> PR[Review: transport or pull request]
    PR --> CHECK[Checklist: correctness, risk, design, tests]
    CHECK --> REL[Release / merge]
```

## 6. Business use cases

- Preventing incidents from untested edge cases in pricing and allocation.
- Knowledge sharing across a distributed team.
- Audit evidence of four-eyes control for critical changes.

## 7. Technical use cases

- Blocking non-released API use in ABAP Cloud packages.
- Spotting `SELECT` in loops and missing authorization checks.
- Detecting back doors (`IF sy-uname = ...`).

## 8. Step-by-step implementation

1. Agree on the tool layer: ABAP Cleaner profile, ATC variant, optional code pal/abaplint rules.
2. Write a one-page checklist (section 9.1) and keep it short.
3. Define which changes need review (all, or risk-based: security, interfaces, mass data, core rules).
4. Define turnaround time (for example same day) so reviews do not block.
5. Record the reviewer in the change record or pull request.
6. Retrospect monthly: which defects escaped, what should the checklist add or drop?

## 9. Code examples

### 9.1 Review checklist (text)

| Attribute | Value |
| --- | --- |
| SAP product | Any |
| Target release | Not applicable |
| ABAP language version | Not applicable |
| Deployment model | Any |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Adapt to team risks |
| Verification | Illustrative or pseudocode |

```text
CORRECTNESS
[ ] Requirement and acceptance criteria understood; edge cases covered (zero, empty, units, currency, mass)
[ ] Error handling: exceptions meaningful, no silent CATCH
RISK
[ ] Authorization checks before read/change; no user/system-dependent flow
[ ] Dynamic SQL/calls/files secured (allowlists, host variables, escape)
[ ] No SELECT in loops; set-based access; limits on result size
[ ] Released APIs only in ABAP Cloud packages; wrappers for others
[ ] No secrets, no personal data in code or logs
DESIGN
[ ] Right package/layer; dependencies point inwards; no new cycles
[ ] Small methods, clear names; no duplicated logic
TESTS
[ ] Unit/component tests for new logic; characterization test for changed legacy
[ ] Tests assert behaviour and run fast and isolated
TRANSPORT
[ ] Objects complete (customizing, DDIC, texts); no unrelated objects
```

### 9.2 Typical review finding and improvement

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise |
| Target release | 7.50+ syntax |
| ABAP language version | Standard ABAP |
| Deployment model | On-premise, Private Cloud |
| Required objects | Table `ZSTORE_TARGET` |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Synthetic example |
| Verification | Illustrative or pseudocode |

```abap
" Before (review comments: SELECT in loop; no check for empty input; magic number)
LOOP AT stores INTO DATA(store).
  SELECT SINGLE quantity FROM zstore_target
    WHERE store = @store-id AND article = @article
    INTO @DATA(target).
  IF target > 100.
    APPEND store TO big_stores.
  ENDIF.
ENDLOOP.

" After
CONSTANTS big_store_threshold TYPE i VALUE 100.
IF stores IS NOT INITIAL.
  SELECT store, quantity FROM zstore_target
    FOR ALL ENTRIES IN @stores
    WHERE store = @stores-id AND article = @article
    INTO TABLE @DATA(targets).
  big_stores = VALUE #( FOR t IN targets WHERE ( quantity > big_store_threshold )
                        ( id = t-store ) ).
ENDIF.
```

## 10. Explanation of the code

Example 9.1 keeps human attention on risk and correctness; formatting is absent because tools handle it. Example 9.2 shows three classic findings: database access in a loop, missing guard for `FOR ALL ENTRIES` with an empty table (which would select everything), and an unnamed threshold. The improved version reads once, filters in memory and names the constant.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    F[Finding] --> T{Can a tool find it?}
    T -->|Yes| AUTO[Add rule to Cleaner/ATC/linter; stop discussing in reviews]
    T -->|No| H[Keep on human checklist]
```

## 12. Best practices

1. Automate everything automatable; review what remains.
2. Small changes are reviewed better; prefer one feature per transport or pull request.
3. Comment on code, not people; explain why and suggest an alternative.
4. Distinguish "must fix" from "nice to have".
5. Review tests with the same care as code.
6. Rotate reviewers to spread knowledge.

## 13. Common mistakes

- Reviews that only discuss formatting.
- Rubber-stamp approvals under time pressure.
- Reviewing after transport to production.
- Accepting AI-generated code because it "compiles".

## 14. Anti-patterns

| Anti-pattern | Better |
| --- | --- |
| One senior as permanent bottleneck reviewer | Reviewer rotation with escalation for high-risk changes |
| Huge monthly review sessions | Continuous, small reviews |
| ATC exemptions approved by the author | Independent approver |

## 15. Performance considerations

Reviewers should ask for SQL shape and volume assumptions on every new data access; see [SAP-HANA-SQL-ANALYSIS-001](../07-HANA-Performance/02-sql-performance-analysis.md) for analysis tools.

## 16. Security considerations

Use the security part of the checklist on every change; back doors and logic flaws are mainly found by humans (SRC-SEC-002). See [SAP-SEC-CODING-001](../16-Security/02-secure-abap-coding.md).

## 17. Testing strategies

Reviewers verify that tests exist, assert behaviour and fit the test strategy ([SAP-SWE-TEST-001](02-test-strategy-and-test-pyramid.md)).

## 18. Debugging and troubleshooting

When reviews keep missing a class of defects, analyse escaped defects and add a tool rule or checklist item.

## 19. Alternatives and trade-offs

| Approach | Trade-off |
| --- | --- |
| Review everything | Maximum safety, more effort |
| Risk-based review | Efficient; needs clear risk criteria |
| Pair programming | Continuous review; higher staffing cost |

## 20. Real-world enterprise scenarios

A team introduced ABAP Cleaner and an ATC variant before starting reviews; review comments on formatting dropped to zero and discussions moved to edge cases and authorization. Escaped defects in pricing changes halved within two release trains (team-internal metric).

## 21. Hands-on exercises

1. Run ABAP Cleaner on one class and compare before/after.
2. Review a colleague's last transport with the checklist.
3. Create one custom ATC or abaplint rule for a recurring finding.

## 22. Exercises with reference solutions

**Exercise.** Which issue in example 9.2's original code could cause a production incident beyond performance?

*Solution:* None directly in the loop version, but a naive rewrite to `FOR ALL ENTRIES` without the `IS NOT INITIAL` guard would select all rows for an empty input. Reviewers must check that guard.

## 23. Interview questions and answers

1. **What should a human reviewer focus on?** Correctness, risk, design and tests; not formatting.
2. **Why are two-person inspections recommended?** To detect back doors and logic flaws that tools cannot find (SRC-SEC-002).
3. **How do you review without Git?** At transport release with version compare and a checklist, or via abapGit export to a review repository.
4. **How do you handle AI-generated ABAP?** Same gates; verify object existence and release status; check security patterns.
5. **What does ABAP Cleaner do?** Automatically formats and cleans code according to configurable Clean ABAP rules (SRC-ABAP-007).
6. **What is code pal for ABAP?** ATC-based checks for Clean ABAP rules (SRC-ABAP-008).

## 24. Mastery checklist

- [ ] I have a team checklist under one page.
- [ ] Tools remove formatting from reviews.
- [ ] I can run reviews with and without Git.

## 25. Related topics

- [SAP-SWE-DESIGN-001](01-design-principles-and-modularisation.md)
- [SAP-SWE-TEST-001](02-test-strategy-and-test-pyramid.md)
- [SAP-SWE-REFACTOR-001](04-refactoring-legacy-abap.md)
- [SAP-SEC-CODING-001](../16-Security/02-secure-abap-coding.md)
- [SAP-SEC-CVA-001](../16-Security/03-code-vulnerability-analyzer.md)
- [SAP-DEVOPS-CICD-001](../15-DevOps/04-ci-cd-for-abap.md)
- [SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md)
- [SAP-AI-ASSISTANTS-001](../18-AI-Engineering/03-ai-coding-assistants-for-sap.md)

## 26. Official documentation and references

- SRC-ABAP-006 - Clean ABAP style guide
- SRC-ABAP-007 - ABAP Cleaner
- SRC-ABAP-008 - code pal for ABAP
- SRC-SWE-003 - abaplint
- SRC-SEC-002, SRC-SEC-011 - ABAP Security Notes (two-person inspections, back doors)
- SRC-CC-002 - ATC recommendations for Clean Core governance

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | Medium-high; process content is expert judgment, tool facts cited |
| Verified against | SRC-SEC-002, SRC-SEC-011, SRC-SWE-003; tool descriptions via existing sources SRC-ABAP-006/007/008 |
| Not verified | Current maintenance status of code pal for ABAP; metric in section 20 is illustrative. No code was executed. |
