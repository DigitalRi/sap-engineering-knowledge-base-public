# SAP Engineering Knowledge Base

A version-controlled **SAP Engineering Academy**: a learning
curriculum, technical handbook, career roadmap and AI-agent knowledge base
for an experienced ABAP developer growing toward Clean Core, ABAP Cloud and
SAP architecture roles.

**New here?** [Pick your learning path](START-HERE.md), from R/3 and ECC maintenance to S/4HANA or BTP.

> **Status:** v1.0 review candidate (untagged). See
> [PROJECT-STATUS.md](PROJECT-STATUS.md) for what is done, what is in
> progress and what is still unverified. Nothing here has been executed in an
> SAP system unless a document says so explicitly.

> **Disclaimer:** This is an independent learning project. It is not
> affiliated with, endorsed by or sponsored by SAP SE or any of its
> affiliates. SAP, ABAP, S/4HANA, SAP BTP, SAP Fiori and other SAP product
> and service names are trademarks or registered trademarks of SAP SE in
> Germany and other countries. The content is for learning only: always
> verify it against the official SAP documentation for your exact release
> before you rely on it in a real system.

## What this repository is for

| Purpose | Where to start |
| --- | --- |
| Learn modern SAP development in a structured order | [START-HERE.md](START-HERE.md), [33-Learning-Plans](33-Learning-Plans/README.md) |
| Look up a technical topic during project work | [INDEX.md](INDEX.md), [27-Cheat-Sheets](27-Cheat-Sheets/README.md) |
| Decide between architecture options | [25-Decision-Matrices](25-Decision-Matrices/README.md) |
| Replace a legacy technique | [26-Replacement-Catalogue](26-Replacement-Catalogue/README.md) |
| Assess Clean Core impact | [03-Clean-Core](03-Clean-Core/README.md) |
| Plan a career move | [20-Career-Market-Research](20-Career-Market-Research/README.md), [21-Certifications](21-Certifications/README.md) |
| Prepare for interviews | [22-Interview-Preparation](22-Interview-Preparation/README.md) |
| Guide an AI coding agent | [AGENTS.md](AGENTS.md), [29-Prompt-Library](29-Prompt-Library/README.md) |
| Build a portfolio | [23-Hands-On-Projects](23-Hands-On-Projects/README.md) |

## Repository map

| Folder | Content |
| --- | --- |
| [00-Assessment](00-Assessment/README.md) | Competency self-assessment and gap analysis |
| [00-Project](00-Project/README.md) | Specification, research plan, continuation guide, governance |
| [01-SAP-Architecture](01-SAP-Architecture/README.md) | Application server, LUWs, locks, buffers, landscapes, deployment models |
| [02-Modern-ABAP](02-Modern-ABAP/README.md) | Modern syntax, OO, ABAP SQL, parallelism, JSON/XML, Clean ABAP |
| [03-Clean-Core](03-Clean-Core/README.md) | Clean Core levels A to D, governance, ATC, decision trees |
| [04-ABAP-Cloud](04-ABAP-Cloud/README.md) | ABAP Cloud model, release contracts, XCO, application jobs |
| [05-CDS](05-CDS/README.md) | CDS view entities, VDM, DCL, extraction, CDC |
| [06-RAP](06-RAP/README.md) | RESTful Application Programming Model |
| [07-HANA-Performance](07-HANA-Performance/README.md) | Code pushdown, AMDP, SQL analysis tools |
| [08-BTP](08-BTP/README.md) | SAP BTP account model, services, connectivity, security |
| [09-CAP-Fullstack](09-CAP-Fullstack/README.md) | CAP, Fiori Elements, UI5, RAP vs CAP |
| [10-Integration](10-Integration/README.md) | RFC, IDoc, OData, Integration Suite, events, OAuth |
| [11-Data-Analytics](11-Data-Analytics/README.md) | ODP, Datasphere, Business Data Cloud, SLT |
| [12-IBP-Retail-Fashion](12-IBP-Retail-Fashion/README.md) | IBP integration, retail articles, fashion, purchasing |
| [13-Enhancements-Debugging](13-Enhancements-Debugging/README.md) | Exits, BAdIs, enhancement framework, debugging workflows |
| [14-Software-Engineering](14-Software-Engineering/README.md) | ABAP Unit, test doubles, design, ADRs |
| [15-DevOps](15-DevOps/README.md) | abapGit, gCTS, CTS, Cloud ALM, CI/CD |
| [16-Security](16-Security/README.md) | Authorizations, secure coding, data privacy |
| [17-Migration](17-Migration/README.md) | ECC to S/4HANA, custom code migration |
| [18-AI-Engineering](18-AI-Engineering/README.md) | Joule for Developers, ABAP AI, MCP, agents, governance |
| [19-Enterprise-Architecture](19-Enterprise-Architecture/README.md) | Architecture methods, NFRs, leadership |
| [20-Career-Market-Research](20-Career-Market-Research/README.md) | Job market and salary research |
| [21-Certifications](21-Certifications/README.md) | Certification roadmap and resources |
| [22-Interview-Preparation](22-Interview-Preparation/README.md) | Question bank and competency matrix |
| [23-Hands-On-Projects](23-Hands-On-Projects/README.md) | Portfolio projects |
| [24-Case-Studies](24-Case-Studies/README.md) | Real-world scenarios |
| [25-Decision-Matrices](25-Decision-Matrices/README.md) | Architecture decision guides |
| [26-Replacement-Catalogue](26-Replacement-Catalogue/README.md) | Legacy to modern catalogue |
| [27-Cheat-Sheets](27-Cheat-Sheets/README.md) | Quick references |
| [28-Troubleshooting](28-Troubleshooting/README.md) | Troubleshooting handbook |
| [29-Prompt-Library](29-Prompt-Library/README.md) | Reusable AI prompts |
| [30-Code-Examples](30-Code-Examples/README.md) | Source files for examples |
| [31-Architecture-Patterns](31-Architecture-Patterns/README.md) | Reusable patterns |
| [32-Reference-Templates](32-Reference-Templates/README.md) | Engineering templates |
| [33-Learning-Plans](33-Learning-Plans/README.md) | 30-day to 5-year plans |
| [34-Research-Sources](34-Research-Sources/README.md) | Source registry and research method |
| [35-Technology-Radar](35-Technology-Radar/README.md) | Technology radar and outlook |
| [36-Release-Compatibility](36-Release-Compatibility/README.md) | Release compatibility matrix |
| [37-Updates](37-Updates/README.md) | Maintenance process and update log |
| [metadata](metadata/README.md) | Machine-readable indexes, schemas and source fragments |

## Working with the repository

```bash
python3 -m pip install -r scripts/requirements.txt
python3 scripts/validate_kb.py        # front matter, IDs, links, schemas
python3 scripts/build_indexes.py      # regenerate INDEX.md and metadata indexes
python3 scripts/sync_agent_configs.py # regenerate CLAUDE.md, GEMINI.md, Copilot, Cursor files
python3 scripts/build_tracker.py      # regenerate the Excel learning tracker
```

The v1.0 review ZIP contains the source snapshot, three tracker variants
and a locally built docs site. For build and verification details, see the
[quality report](QUALITY-REPORT.md).

Documentation site (local build):

```bash
python3 -m pip install -r requirements-docs.txt
python3 scripts/build_site.py serve   # http://127.0.0.1:8000
```

## Principles

1. Accuracy over the appearance of completeness.
2. Every significant claim has a source or is marked as judgment.
3. Code examples carry an honest verification label.
4. Volatile facts are dated and reviewed on a schedule.
5. No confidential or employer-specific content.

## Licence

- **Documentation and other content** (the Markdown documents, data files,
  trackers and everything else not listed below) is licensed under the
  [Creative Commons Attribution 4.0 International licence](LICENSE)
  (CC BY 4.0).
- **Code** is licensed under the [MIT licence](LICENSE-CODE). This covers the
  example code in [30-Code-Examples](30-Code-Examples/README.md), code blocks
  inside documents, the tooling in `scripts/` and the workflows in `.github/`.

The content summarises public SAP documentation in its own words, with short
quotes and links to the originals. It does not grant any rights in SAP
software or SAP documentation, which remain subject to SAP's own terms.
SAP, ABAP, S/4HANA, SAP BTP, SAP Fiori and related names are trademarks of
SAP SE; see the disclaimer at the top of this file. For security and
confidentiality rules, see [SECURITY.md](SECURITY.md).
