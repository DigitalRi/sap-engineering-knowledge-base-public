---
id: SAP-EA-STAKEHOLDERS-001
title: "Presenting architecture to stakeholders: stakeholder maps, views per audience, communicating technical risk, build vs buy and leading technical teams"
domain: EA
type: guide
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-EA-ROLE-001
related_topics:
  - SAP-EA-ROLE-001
  - SAP-EA-ADR-001
  - SAP-EA-NFR-001
  - SAP-EA-FRAMEWORKS-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-CAREER-PATHS-001
deployment_models: [NOT_APPLICABLE]
minimum_release: not applicable
clean_core_status: not_applicable
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 4
tags: [stakeholder-management, presentation, communication, technical-risk, build-vs-buy, requirements-gathering, technical-leadership, mentoring]
aliases: [architecture presentation, communicating risk, stakeholder map, build versus buy]
sources: [SRC-EA-001, SRC-EA-012, SRC-CC-007, SRC-EA-008]
---

# Presenting architecture to stakeholders

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 4 hours reading; practice in every steering or design meeting |
| Market relevance | High - "communicating with business stakeholders" separates lead and architect candidates from senior developers (judgment) |
| Future relevance | High - communication and judgment are hard to automate |
| Clean Core relevance | Indirect - funding for clean core work depends on explaining it in business terms |
| Products and releases | Not applicable |
| Deployment models | Not applicable |

> **Expert judgment:** Most of this guide is practice-based judgment. Where SAP material
> supports a point (stakeholder map as an SAP EA artifact, fit-to-standard in SAP Activate,
> Clean Core KPIs), the source is cited.

## 1. Executive summary

Architecture is only as good as the decisions people make with it. Stakeholders decide on
money, risk and scope; they cannot decide on technical detail. The architect's job in a
meeting is to **turn technical facts into decisions the audience can make**, with the options,
consequences and a recommendation.

Four tools carry most of the weight:

1. A **stakeholder map** (an artifact in SAP's EA Methodology, SRC-EA-001): who decides, who
   is affected, what each cares about.
2. **Views per audience**: context for executives, components for the design authority,
   sequences and data models for developers.
3. A **risk statement format**: business impact, likelihood, mitigation, decision needed, date.
4. A **one-page decision paper** (an ADR in business language, [SAP-EA-ADR-001](03-architecture-decision-records.md)).

## 2. Learning objectives

1. Build a stakeholder map for an SAP programme and plan communication per stakeholder.
2. Choose the right architecture view and level of detail for an audience.
3. Communicate a technical risk so that a business owner can decide.
4. Run a build-vs-buy comparison that survives challenge.
5. Gather requirements so hidden NFRs and decisions surface early.
6. Lead and mentor a technical team through reviews and delegation.

## 3. Prerequisites

[SAP-EA-ROLE-001](01-architect-roles-and-growth-path.md).

## 4. Conceptual explanation

### 4.1 Stakeholders in a typical S/4HANA programme

| Stakeholder | Cares about | Wants from the architect | Typical format |
| --- | --- | --- | --- |
| Business owner (for example head of merchandising) | Process outcome, cost, risk to operations | Options and a recommendation in business terms | 15-minute decision slot, one page |
| Programme / project manager | Scope, time, budget, dependencies | Estimates with assumptions, risks with dates | Weekly risk log, estimates |
| Key users and process owners | Usability, effort, fit to their process | Demos, clear explanation of standard vs custom | Workshops, demos |
| Functional consultants | Process design, configuration | Feasibility, constraints, early feedback | Spec reviews, design sessions |
| Development team | Clear design, standards, time to do it right | Decisions, patterns, reviews | ADRs, tech specs, pairing |
| Basis / operations | Stability, monitoring, transports, sizing | Operations concept, runbooks | Operations review |
| Security and compliance | Access, data protection, audit | Security architecture, authorization concept | Security review |
| Enterprise architecture / design authority | Principles, reuse, roadmap fit | Decision papers, deviations | Board slot, ADRs |
| Vendors and partners | Scope, interfaces, responsibilities | Clear contracts and interface specs | Interface agreements |

Prioritise stakeholders by **influence** and **impact** and plan communication accordingly:
manage closely (high, high), keep satisfied (high influence), keep informed (high impact),
monitor (low, low). This influence-impact grid is a common stakeholder management technique,
and stakeholder management is one of the techniques named in SAP's EA Methodology (SRC-EA-001).

### 4.2 Views per audience

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  C[Context view<br/>systems and actors<br/>executives, business owners] --> K[Component view<br/>building blocks, Clean Core level<br/>design authority, architects]
  K --> S[Sequence and data views<br/>calls, events, tables<br/>developers, integration team]
  K --> O[Operations view<br/>jobs, monitors, runbooks<br/>Basis, support]
```

Rules (judgment):

- **One message per slide or page.** The title states the conclusion ("Option B meets the
  05:30 deadline at half the run cost"), not the topic ("Options").
- **Executives get the context view and a decision**, never a component diagram with 30 boxes.
- **Colour or label Clean Core levels** in component views; it makes technical debt visible.
- **Same names everywhere**: if the diagram says "PIM", the slide says "PIM".

### 4.3 Communicating technical risk

Business stakeholders decide on risk all the time; they need it in their terms.

| Element | Content | Example |
| --- | --- | --- |
| Risk | What can happen | IBP data arrives after planners start in peak season |
| Impact | Business effect, quantified where possible | Up to 2 hours of planning on old stock for about 5 % of articles |
| Likelihood | With evidence | Medium: load test at 2x volume took 4h10m in a 5h window |
| Mitigation | What we do, by when, cost | Delta load, 15 days, live by 15 March |
| Decision needed | What you need from them | Accept risk until 15 March, or fund weekend overtime for earlier delivery |

Avoid: technical jargon ("bgRFC queue contention"), false precision, and risk lists without a
requested decision.

### 4.4 Explaining Clean Core to the business

Translate: Clean Core level is "how likely this extension breaks or needs rework in an SAP
upgrade". Show the **Clean Core Share** and **technical debt** trend that SAP Cloud ALM can
display from ATC results (SRC-CC-007), grouped by business capability, with the cost of the
top five remediation items. Ask for a funding decision per capability, not per object.

### 4.5 Build vs buy

A defensible comparison uses explicit, weighted criteria agreed **before** scoring:

| Criterion | Questions |
| --- | --- |
| Functional fit | What share of requirements is met out of the box? Which gaps are critical? |
| Total cost of ownership (5 years) | Licence or subscription, implementation, operations, upgrades, exit |
| Upgrade and Clean Core impact | Does the product use released APIs? How does it behave in S/4HANA upgrades? |
| Integration effort | Standard integration content available? Events and APIs? |
| Vendor viability and roadmap | Company health, roadmap alignment with SAP |
| Skills and operations | Who runs it? Which skills are needed? |
| Time to value | When does the business benefit? |
| Exit and lock-in | Cost and effort to leave |

Present the result as a table with the recommendation and the **sensitivity**: "If the
licence quote rises by 20 %, the build option wins."

### 4.6 Requirements gathering that surfaces architecture early

In fit-to-standard workshops (SAP Activate Explore, SRC-EA-012), the architect listens for
architecture triggers and asks:

- "How many per day, at peak, in five years?"
- "What happens if this is late by an hour? By a day?"
- "Which system is the master for this field?"
- "Who fixes it when it fails?"
- "Who must not see this?"
- "Is this needed for all countries, all brands, all sites?"
- "When will this no longer be needed?"

Each answer becomes an NFR ([SAP-EA-NFR-001](04-non-functional-requirements.md)) or an ADR
candidate.

### 4.7 Technical leadership and mentoring

| Practice | How |
| --- | --- |
| Delegate design | Junior drafts the tech spec or ADR; lead reviews reasoning |
| Review with questions | "What happens if the target is down?" teaches more than "add retry" |
| Make standards executable | ATC variants, templates, generators, code review checklists |
| Protect the team | Push back on estimates with data, not emotion |
| Share decisions | Public decision log, short weekly architecture notes |
| Grow successors | Each lead should be able to name who could replace them |

## 5. Internal working: a decision meeting that works

```mermaid
sequenceDiagram
  participant A as Architect
  participant O as Business owner
  participant PM as Project manager
  A->>O: Pre-read: one-page decision paper (2 days before)
  O->>A: Questions by message
  A->>O: Meeting: context (2 min), options (5 min), recommendation (3 min)
  O->>A: Decision or request for more facts
  A->>PM: Record decision, owners, dates
  A->>A: Update ADR status
```

## 6. Templates

**One-page decision paper**

| Attribute | Value |
| --- | --- |
| SAP product | Not applicable |
| Target release | Not applicable |
| ABAP language version | Not applicable |
| Deployment model | Not applicable |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Template |
| Verification | Illustrative or pseudocode |

```text
DECISION NEEDED: <one sentence, a question with options>
BY: <date>          FROM: <role>

Background (3 lines):
Options:
  A <name>: cost <range>, time <range>, risk <one line>, Clean Core <level>
  B <name>: ...
  C Do nothing / standard: ...
Recommendation: <option> because <reason>
What changes my recommendation: <condition>
Consequences if we decide nothing by <date>: <...>
Details: ADR-NNNN
```

## 7. Best practices

1. Send a pre-read; use the meeting for the decision.
2. Lead with the recommendation; support with evidence.
3. Always show "do nothing" and its cost.
4. Quantify impact; give ranges, not false precision.
5. Name assumptions and how you will verify them.
6. Record decisions the same day.
7. Say "I don't know yet; I will find out by Thursday" when true.

## 8. Common mistakes

| Mistake | Better |
| --- | --- |
| Showing the full component diagram to executives | Context view plus decision |
| Explaining how instead of why | Business outcome first |
| Hiding bad news until it is certain | Early risk with likelihood and mitigation |
| Arguing with a stakeholder in the meeting | Acknowledge, take offline, return with facts |
| Presenting the favourite option only | Options with honest trade-offs |

## 9. Anti-patterns

- **Death by architecture slide:** 40 slides, no decision.
- **Jargon shield:** technical language used to avoid scrutiny.
- **Yes-architect:** agreeing to every request to avoid conflict; the cost appears later.

## 10. Interview questions and answers

1. **Q: How do you explain a technical risk to a non-technical executive?** A: Impact,
   likelihood with evidence, mitigation with cost and date, and the decision I need from them.
2. **Q: How do you handle a stakeholder who insists on a custom solution?** A: Understand the
   outcome they need, show standard in a demo, compare total cost and upgrade impact, and
   escalate as a documented decision if we still disagree.
3. **Q: How do you prepare an architecture presentation?** A: Identify the decision and the
   audience, choose the view, write the conclusion first, send a pre-read, prepare for the
   three hardest questions.
4. **Q: How do you run a build-vs-buy decision?** A: Agree weighted criteria first, score
   options with evidence, compute 5-year TCO, show sensitivity, recommend.
5. **Q: How do you get funding for clean core remediation?** A: Show Clean Core Share and
   debt per business capability (SRC-CC-007), link to upgrade cost and incidents, and ask for
   a decision per capability with a phased plan.
6. **Q: What do you do when an estimate is challenged?** A: Show the breakdown and
   assumptions, offer scope or risk trade-offs, never cut the number without changing the
   scope.
7. **Q: How do you mentor developers towards lead roles?** A: Delegate drafts of designs and
   ADRs, review reasoning, let them present, give specific feedback.
8. **Q: How do you gather requirements so architecture issues appear early?** A: Ask about
   volumes, timing, data ownership, failure handling, access, scope and end of life in
   fit-to-standard workshops.

## 11. Exercises with reference solutions

**Exercise.** Rewrite for a business owner: "The current design uses synchronous OData calls
from the CAP app to S/4HANA; with Cloud Connector latency and no circuit breaker, outages
cascade."

*Reference solution:* "When S/4HANA or the connection to it is slow or down, the new pricing
app stops working too (about 4 hours a year based on last year's maintenance windows, example
figure). We can decouple it for 8 extra days of work so users can keep preparing prices
offline and the app catches up afterwards. Decision needed: accept the dependency, or fund
the 8 days."

**Exercise.** Build a stakeholder map for an IBP integration redesign.

*Reference solution:* Manage closely: head of planning (business owner), programme manager.
Keep satisfied: CIO, enterprise architect. Keep informed: planners, Basis, integration support.
Monitor: finance controlling (consumes planning results). Plan a pre-read and decision slot
with the head of planning, weekly status with the programme manager, a demo for planners.

## 12. Mastery checklist

- [ ] I have built a stakeholder map for my current programme.
- [ ] I can present the same design as a context view and as a component view.
- [ ] I write risks with impact, likelihood, mitigation and decision needed.
- [ ] I have run a build-vs-buy comparison with weighted criteria.
- [ ] I send pre-reads and record decisions the same day.
- [ ] I mentor at least one developer through a design and a presentation.

## 13. Related topics

[SAP-EA-ROLE-001](01-architect-roles-and-growth-path.md),
[SAP-EA-ADR-001](03-architecture-decision-records.md),
[SAP-EA-NFR-001](04-non-functional-requirements.md),
[SAP-EA-FRAMEWORKS-001](02-sap-architecture-frameworks-and-tools.md),
[SAP-CAREER-PATHS-001](../20-Career-Market-Research/05-career-paths.md).

## 14. References

| Source ID | Supports |
| --- | --- |
| SRC-EA-001 | Stakeholder map artifact and stakeholder management technique in SAP's EA Methodology |
| SRC-EA-012 | Fit-to-standard workshops in SAP Activate Explore |
| SRC-CC-007 | Clean Core KPIs for management reporting |
| SRC-EA-008 | Decision records |

## 15. Verification

- Last verification date: 2026-12-15
- Confidence: Medium (practice-based guidance; SAP references checked).
- Not verified: no external study supports the specific time splits suggested for decision
  meetings; they are judgment.
