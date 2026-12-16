---
id: SAP-CAP-TOOLING-001
title: "SAP Fiori tools, SAP Business Application Studio, VS Code and SAP Build Code"
domain: CAP
type: reference
difficulty: foundation
priority: P1
prerequisites:
  - SAP-CAP-OVERVIEW-001
related_topics:
  - SAP-CAP-OVERVIEW-001
  - SAP-CAP-UI5-FIORI-001
  - SAP-CAP-RAP-DECISION-001
  - SAP-BTP-SERVICES-001
  - SAP-CLOUD-TOOLING-001
  - SAP-AI-MCP-001
  - SAP-AI-ASSISTANTS-001
  - SAP-AI-JOULE-001
deployment_models:
  - BTP_CLOUD_FOUNDRY
  - BTP_KYMA
minimum_release: "Tools as available on 2026-12-15 (@sap/generator-fiori 1.34.0 observed)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 3
tags: [tooling, sap-fiori-tools, business-application-studio, vs-code, sap-build-code, joule, cds-language-support, mta-tools, application-generator, page-editor, guided-development, mcp, ai-assisted-development, github-copilot, claude-code]
aliases: [Fiori tools, BAS, SAP Build Code, CAP tooling, VS Code for CAP]
sources: [SRC-BTP-024, SRC-BTP-027, SRC-BTP-028, SRC-CAP-001, SRC-CAP-011, SRC-CAP-017, SRC-AI-014, SRC-AI-015, SRC-AI-016]
---

# SAP Fiori tools, SAP Business Application Studio, VS Code and SAP Build Code

## 1. Summary

| Tool | What it is | Who uses it |
| --- | --- | --- |
| **SAP Business Application Studio (BAS)** | SAP's cloud IDE based on Code-OSS, with **dev spaces** preconfigured for scenarios such as full-stack CAP and SAP Fiori (SRC-BTP-024) | Developers without local set-up, workshop and enterprise environments |
| **VS Code (local)** | The same editor experience locally, with SAP extensions (CDS language support, SAP Fiori tools, MTA tools) | Developers who prefer local work, AI tools, faster file system |
| **SAP Fiori tools** | Extensions for generating and editing Fiori apps: Application Generator, Page Editor / Page Map, annotation language support, guided development, preview with mock data, deployment configuration | Anyone building Fiori elements apps, for CAP and RAP back ends |
| **CAP tooling** | `@sap/cds-dk` CLI (`cds init`, `cds watch`, `cds add`, `cds import`, `cds up`) plus the CDS language server extension | CAP developers (SRC-CAP-001) |
| **SAP Build Code** | SAP's pro-code offering that bundles BAS-based development for Java and JavaScript (CAP, SAPUI5, Fiori elements, mobile) with **Joule** generative AI assistance; positioned alongside SAP Build low-code tools and the ABAP environment (SRC-BTP-027, SRC-BTP-028) | Teams licensing SAP Build Code |
| **ABAP development tools (ADT) in Eclipse** | The IDE for RAP and ABAP Cloud | ABAP developers; see [ABAP Cloud tooling](../04-ABAP-Cloud/05-abap-cloud-tooling.md) |

> **Release note:** SAP Build Code features (Joule capabilities, generators,
> storyboard and similar) evolve quickly. The product page and learning journey
> were read on 2026-12-15; re-check before relying on a feature.

## 2. Typical CAP + Fiori workflow with the tools

1. Create a dev space (BAS) or install Node.js, `@sap/cds-dk` and the SAP
   extensions (VS Code).
2. `cds init` (or a template wizard in BAS / SAP Build Code).
3. Model with CDS language support (code completion, diagnostics).
4. `cds watch` for live reload; use the Fiori preview.
5. Generate a Fiori elements app with the **Application Generator** (template
   List Report, data source "local CAP project"). The generator package
   `@sap/generator-fiori` was at 1.34.0 on npm on 2026-12-15 (SRC-CAP-017).
6. Adjust the UI with the **Page Editor** and annotation language support
   rather than editing `manifest.json` by hand.
7. Use **guided development** for common extensions (custom columns, side
   effects, value helps).
8. Add deployment configuration (MTA, Work Zone) through `cds add` or the Fiori
   tools deployment wizard.
9. Build and deploy with MTA tools or `cds up`.

## 3. BAS vs local VS Code

| Criterion | BAS | Local VS Code |
| --- | --- | --- |
| Set-up | None; preconfigured dev spaces | Install Node.js, cds-dk, extensions |
| Access to BTP | Integrated (destinations, CF login) | cf CLI and destination set-up needed |
| Performance and offline | Needs network; dev space resources | Local machine |
| AI assistants | Joule in SAP Build Code; other tools depending on policy | Any approved assistant (for example GitHub Copilot, Claude Code) per company policy |
| Licensing | Part of BTP entitlements / SAP Build Code | Free tools, BTP for deployment |
| Corporate rules | Code stays in SAP cloud dev space | Code on laptops; follow endpoint policies |

> **Expert judgment:** Use BAS for workshops, quick starts and locked-down
> laptops; use local VS Code for daily work if your company allows it and you
> use AI coding assistants. Both use the same CAP CLI, so projects move freely.

## 4. AI assistance and MCP servers

- **Joule** in SAP Build Code generates CDS models, sample data, handlers, UI
  annotations and tests from prompts (SRC-BTP-027).
- **MCP servers** let general-purpose AI assistants work with SAP-specific
  context: SAP's `cap-js/mcp-server` exposes CAP model and documentation search
  to assistants (SRC-AI-015), and `@sap-ux/fiori-mcp-server` supports
  Fiori app generation and modification (SRC-AI-016); SAP has published guidance
  on using MCP servers for Fiori and UI5 development (SRC-AI-014). See
  [ABAP MCP and agentic development](../18-AI-Engineering/02-abap-mcp-and-agentic-development.md)
  (SAP-AI-MCP-001) and [AI coding assistants](../18-AI-Engineering/03-ai-coding-assistants-for-sap.md)
  (SAP-AI-ASSISTANTS-001).

> **Recommended practice:** Treat AI-generated CDS, handlers and annotations
> like code from a new colleague: review, test with `cds.test`, check
> authorisation annotations explicitly, and never paste credentials or customer
> data into prompts.

## 5. What an ABAP developer should learn, in order

1. VS Code or BAS basics (explorer, terminal, extensions, Git).
2. CAP CLI commands listed above.
3. SAP Fiori tools Application Generator and Page Editor.
4. MTA build and deploy basics.
5. One AI assistant workflow with MCP servers, within company policy.

## 6. Interview questions and answers

1. **What is a BAS dev space?** A preconfigured cloud development environment
   for a scenario such as full-stack CAP (SRC-BTP-024).
2. **What do SAP Fiori tools do?** Generate, configure, preview and deploy Fiori
   apps with wizards and editors.
3. **What is SAP Build Code?** SAP's pro-code offering with BAS-based tooling
   and Joule assistance for CAP, UI5, Fiori and mobile (SRC-BTP-027).
4. **Can you build CAP apps without BAS?** Yes, locally with Node.js, cds-dk and
   VS Code.
5. **How can a general AI assistant understand a CAP project better?** Through
   MCP servers such as the CAP MCP server (SRC-AI-015).

## 7. Related topics

- [CAP overview](01-cap-overview.md) (SAP-CAP-OVERVIEW-001)
- [SAPUI5 and Fiori elements](05-sapui5-and-fiori-elements.md) (SAP-CAP-UI5-FIORI-001)
- [CAP vs RAP decision](07-cap-vs-rap-decision.md) (SAP-CAP-RAP-DECISION-001)
- [Core developer services](../08-BTP/05-btp-core-developer-services.md) (SAP-BTP-SERVICES-001)
- [ABAP Cloud tooling](../04-ABAP-Cloud/05-abap-cloud-tooling.md) (SAP-CLOUD-TOOLING-001)
- [Joule for developers](../18-AI-Engineering/01-joule-for-developers-and-abap-ai.md) (SAP-AI-JOULE-001)

## 8. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. BAS and SAP Build Code statements from SRC-BTP-024,
  SRC-BTP-027, SRC-BTP-028; Fiori tools feature names from general knowledge
  and SAP Fiori tools documentation not re-read in this pass.
- Not verified: current names of Fiori tools editors and wizards; Joule
  capabilities in SAP Build Code on the access date in detail.
