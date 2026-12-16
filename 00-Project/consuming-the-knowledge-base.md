---
id: SAP-PROJ-CONSUMPTION-001
title: Using this knowledge base from other SAP development repositories
domain: PROJ
type: guide
difficulty: intermediate
priority: n/a
related_topics: [SAP-PROJ-CONTINUATION-001]
deployment_models: [NOT_APPLICABLE]
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
tags: [agents, submodule, mcp, rag, workspace, reuse]
aliases: [cross-project access, reuse knowledge base]
sources: [SRC-AI-001]
---

# Using this knowledge base from other SAP development repositories

The goal is that an AI agent working in *another* repository (for example an
abapGit repository with your RAP application, or a CAP project) can consult
this knowledge base and follow its rules.

## Options compared

| Option | How it works | Strengths | Weaknesses | Best for |
| --- | --- | --- | --- | --- |
| **Git submodule** | `git submodule add <this repo> .sap-kb` in the project | Pinned version, works offline, every agent can read files, no extra infrastructure | Must update the submodule; repository must be accessible to everyone who clones the project | Personal and small-team projects (recommended default) |
| Local workspace reference | Keep a local clone and point the agent at its path | Zero setup | Path differs per machine; not reproducible | Quick personal use |
| Multi-root workspace | VS Code / Cursor `.code-workspace` with two folders | Agent sees both trees | IDE-specific; CLI agents may ignore it | IDE-centric work |
| MCP server | A small MCP server exposes `search_kb`, `get_doc`, `get_release_compat` over the JSON indexes | Precise retrieval, works with any MCP client, scales to large KBs | Something to run and maintain | Teams, or when the KB grows large |
| RAG retrieval | Embed `metadata/knowledge-index.json` + document chunks into a vector store | Semantic search across thousands of chunks | Infrastructure, embedding refresh, can return stale chunks | Enterprise-scale use |
| Repository indexing | Tools such as Copilot or Cursor index the submodule automatically | No extra work once the submodule exists | Ranking is opaque | Complement to the submodule |
| Published package | Release ZIP or package from GitHub Releases | Immutable snapshot | Manual download | Sharing a frozen version |

> **Expert judgment:** For a single developer, the **Git submodule** plus a
> one-line pointer in the consuming project's agent file gives the best
> ratio of value to effort. Add the MCP server option once the knowledge base
> is large enough that agents waste context reading whole files.

## Recommended set-up (submodule)

```bash
# inside the consuming SAP project
git submodule add https://github.com/DigitalRi/sap-engineering-knowledge-base-public .sap-kb
git commit -m "chore: add SAP engineering knowledge base as submodule"
# later, to update
git submodule update --remote .sap-kb
```

Add to the consuming project's `AGENTS.md` (and `CLAUDE.md` / Copilot
instructions if used):

```markdown
## SAP knowledge base
Before any SAP development task, read `.sap-kb/AGENTS.md` and follow its
16-step workflow. Look up topics in `.sap-kb/metadata/knowledge-index.json`.
Cite knowledge base IDs in explanations. Project-specific rules in this file
override the knowledge base where they conflict.
```

The submodule is private, so collaborators need read access to it. Do not
add confidential project content to the knowledge base through the
submodule; it is a separate repository.

## MCP server sketch (future option)

A minimal read-only MCP server would expose three tools over the generated
JSON files:

| Tool | Input | Output |
| --- | --- | --- |
| `search_kb` | query, optional domain, tags | top N records from `knowledge-index.json` (id, title, path, verification) |
| `get_doc` | id | full Markdown of the document |
| `get_release_compat` | feature keyword | matching rows from `release-compatibility.json` |

This complements SAP's own ABAP MCP server (part of Joule for Developers,
ABAP AI capabilities, see SRC-AI-001), which gives agents access to the ABAP
system itself. The two are different: SAP's server talks to your system;
this one serves your curated guidance.

> **Illustrative:** the MCP server above is a design, not an implemented
> component. Implementation is tracked in `PROJECT-STATUS.md`.
