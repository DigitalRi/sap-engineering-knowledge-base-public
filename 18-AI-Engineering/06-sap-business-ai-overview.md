---
id: SAP-AI-BUSINESS-AI-001
title: SAP Business AI overview for developers
domain: AI
type: reference
difficulty: foundation
priority: P2
prerequisites: []
related_topics:
  - SAP-AI-JOULE-001
  - SAP-AI-MCP-001
  - SAP-AI-GOVERNANCE-001
  - SAP-AI-MIGRATION-001
  - SAP-BTP-SERVICES-001
  - SAP-DATA-BDC-001
deployment_models:
  - S4HANA_PUBLIC_CLOUD
  - S4HANA_PRIVATE_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
minimum_release: not applicable (cloud services; see each product)
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 3
tags: [sap-business-ai, joule, joule-agents, joule-studio, sap-ai-core, generative-ai-hub, embedded-ai, rpt-1, abap-ai-sdk]
aliases: [SAP AI landscape, SAP Business AI portfolio, Joule agents overview]
sources: [SRC-AI-001, SRC-AI-002, SRC-AI-007, SRC-AI-008, SRC-AI-017, SRC-AI-018]
---

# SAP Business AI overview for developers

A map of SAP's AI portfolio from a developer's point of view: what each
part is, who builds with it, and where ABAP and Fiori developers meet it.
Product names and packaging change often; every item below is dated
2026-12-15 and should be checked against SAP's developer AI page
(SRC-AI-017) before reuse.

## 1. The three ways SAP delivers AI

| Layer | What it is | Who builds | Developer touchpoint |
| --- | --- | --- | --- |
| **Embedded AI** | AI features inside SAP applications (for example predictions, recommendations, generated texts in business apps) | SAP | Configure and extend; consume via released APIs where offered |
| **Joule** | SAP's AI copilot across SAP applications, increasingly with **Joule agents** that carry out multi-step tasks | SAP, partners and customers (via Joule Studio) | Build skills and agents; expose business logic as APIs that agents can call |
| **AI platform services on BTP** | SAP AI Core, SAP AI Launchpad, the generative AI hub, vector capabilities in SAP HANA Cloud | Customers and partners | Build custom AI apps and RAG solutions; call models from ABAP or CAP |

## 2. Components developers should know

| Component | Purpose | Notes for developers | Source |
| --- | --- | --- | --- |
| **Joule for Developers, ABAP AI capabilities** | AI in ADT for ABAP (chat, explain, generators, unit tests, agentic tools, ABAP MCP server) | See SAP-AI-JOULE-001 | SRC-AI-001, SRC-AI-002 |
| **Joule Studio** | Tooling to build Joule skills and agents | SAP's developer page describes intent-based development, code-based agents (Python), an A2A server and a CLI that can initialise projects for coding assistants such as Claude Code | SRC-AI-017 |
| **SAP AI Core** | Runtime for AI workloads and model access on BTP | Service instance, resource groups, deployments | SRC-AI-017 |
| **SAP AI Launchpad** | Management UI for AI Core and the generative AI hub | Model access, prompt management | SRC-AI-017 |
| **Generative AI hub** | Unified access to foundation models from several vendors with orchestration (templating, grounding, filtering, masking) | SAP-ABAP-1 is accessible through the orchestration service (SRC-AI-007) | SRC-AI-007, SRC-AI-017 |
| **SAP-ABAP-1** | SAP's ABAP-specialised model | Optimised for explanation; SAP describes code generation as experimental | SRC-AI-007 |
| **SAP HANA Cloud vector engine** | Store and search embeddings for RAG | SAP provides RAG guidance on its developer page | SRC-AI-017 |
| **SAP RPT-1** | SAP's model for predictions on tabular business data | Named on the developer page and the ABAP roadmap (ABAP AI SDK integration) | SRC-AI-008, SRC-AI-017 |
| **SAP AI Agent Hub** | Governance and inventory of AI agents | Named on the developer page; details not researched | SRC-AI-017 |
| **ABAP AI SDK** | ABAP APIs to call AI services from ABAP | Roadmap lists further features (for example data extraction, RPT-1); check released classes in your release | SRC-AI-008 |

> **Unverified:** SAP Knowledge Graph and SAP LeanIX grounding are mentioned
> on the developer page but were not researched in detail. Packaging names
> such as "SAP Business AI Platform" also appear in newer SAP material and
> could not be reconciled with older names.

## 3. Commercial model in one paragraph

SAP sells AI consumption through **AI Units**. For ABAP AI, SAP's FAQ
states that only agentic tools consume units and that units are purchased
and activated through SAP for Me (SRC-AI-002). Other SAP AI services have
their own metrics. No prices are given here; use SAP's estimator and your
contract.

## 4. Data and trust

- SAP documents data handling for Joule, including that interaction data
  of customers who opt in may be stored and used in anonymised form for
  improvement, with a stated default retention period (SRC-AI-018). Check
  the current terms for each AI service you use.
- The generative AI hub orchestration offers data masking and content
  filtering steps (SRC-AI-017; check current module list).
- Governance for agents (who may build, deploy and run them) is a growing
  topic; see SAP-AI-GOVERNANCE-001.

## 5. What an ABAP or Fiori developer should do with this

1. **Master J4D first** if your organisation has it: it is the AI closest
   to your daily work.
2. **Design APIs agents can use:** clean, released, well-documented RAP
   business objects and OData services are what Joule agents and external
   agents call. Good Clean Core design is good agent design.
3. **Know the generative AI hub** well enough to call it from CAP or ABAP
   for business features (summaries, classification) with grounding and
   masking.
4. **Follow the ABAP roadmap** (SRC-AI-008) quarterly; agentic features
   move quickly from roadmap to availability.
5. **Treat embedded AI as configuration plus extension**, not custom ML.

## 6. Decision guide

| Need | Start with |
| --- | --- |
| Help writing and understanding ABAP | Joule for Developers |
| AI feature in a custom business app (CAP or RAP) | Generative AI hub via SAP AI Core |
| Agent that acts across SAP applications | Joule Studio (agents) |
| Prediction on tabular SAP data | Embedded AI scenarios or RPT-1 (verify availability) |
| Semantic search over documents | HANA Cloud vector engine with RAG |

## 7. Interview questions and answers

1. **Name the three ways SAP delivers AI.** Embedded AI in applications,
   Joule (copilot and agents), and AI platform services on BTP (AI Core,
   generative AI hub, vector engine).
2. **What is the generative AI hub?** A BTP capability giving governed
   access to multiple foundation models with orchestration features such as
   templating, grounding and masking.
3. **Where does SAP-ABAP-1 fit?** It is SAP's ABAP-specialised model,
   accessible via the generative AI hub orchestration service and used by
   ABAP AI capabilities; SAP positions it mainly for explanation.
4. **How do RAP developers contribute to agent readiness?** By exposing
   clean, released, well-described business objects and services that
   agents can call safely.
5. **How is ABAP AI charged?** Through AI Units for agentic tools, per
   SAP's FAQ.

## 8. Related topics

- [SAP-AI-JOULE-001](01-joule-for-developers-and-abap-ai.md)
- [SAP-AI-MCP-001](02-abap-mcp-and-agentic-development.md)
- [SAP-AI-GOVERNANCE-001](04-ai-governance-and-security.md)
- [SAP-AI-MIGRATION-001](05-ai-in-custom-code-migration.md)

## 9. Verification

- Last verification date: 2026-12-15
- Confidence: Medium for named components, Low for packaging and naming
- Verified against: SRC-AI-017 (SAP developer AI page), SRC-AI-007, SRC-AI-008, SRC-AI-002, SRC-AI-018
- Not verified: SAP AI Agent Hub capabilities, SAP Knowledge Graph, availability of RPT-1 per region and product, ABAP AI SDK class names.
