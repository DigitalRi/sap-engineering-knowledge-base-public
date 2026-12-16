---
id: SAP-PROJ-CONTINUATION-001
title: Continuation guide for future sessions and agents
domain: PROJ
type: guide
difficulty: mixed
priority: n/a
related_topics: [SAP-PROJ-RESEARCH-PLAN-001, SAP-PROJ-SPECIFICATION-001, SAP-PROJ-CONSUMPTION-001]
deployment_models: [NOT_APPLICABLE]
clean_core_status: not_applicable
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: monthly
volatility: volatile
tags: [continuation, handover, governance, agents]
aliases: [handover, resume work, how to continue]
sources: []
---

# Continuation guide

This document lets any human or AI agent resume the work **without the
original chat**. Chat history is never the source of truth; this repository
is.

## 1. Read in this order

1. [ORIGINAL-SPECIFICATION.md](ORIGINAL-SPECIFICATION.md): the full scope.
2. [PROJECT-STATUS.md](../PROJECT-STATUS.md): what is done and what is next.
3. [01-research-plan.md](01-research-plan.md): phase plan and scope changes.
4. [CONTRIBUTING.md](../CONTRIBUTING.md): authoring rules, front matter,
   verification labels.
5. [AGENTS.md](../AGENTS.md): operating rules for agents.

## 2. Pick the next task

`PROJECT-STATUS.md` has a section **Recommended next actions** with the exact
next items in priority order. Work top-down. Each item names the folder, the
documents to create or deepen, and the definition of done.

## 3. Working loop for one module

```text
1. Create branch content/<domain>-<topic>
2. Research: primary sources first (SAP Help, ABAP Keyword Documentation,
   SAP Learning, SAP-authored community posts). Record each source in
   metadata/sources/<domain>.yaml with accessed date and retrieval status.
3. Write the module from 32-Reference-Templates/00-learning-module-template.md.
4. Label every code example (CONTRIBUTING section 5).
5. Update the folder README.md reading order.
6. python3 scripts/validate_kb.py
7. python3 scripts/build_indexes.py
8. Update PROJECT-STATUS.md (module list, gaps, next actions) and CHANGELOG.md.
9. Commit with a conventional prefix; open a pull request for substantive research.
```

## Local-first validation

Run the same mandatory checks locally at each logical checkpoint, then push
a coherent, reviewed batch instead of using remote CI as a scratchpad. On an
open PR, a push can trigger another workflow. For a queued research pass,
use a separate branch without a PR until the changes are ready for review.
Do not change the workflows or skip required checks just to avoid minutes.

1. Regenerate with `python3 scripts/build_indexes.py`; regenerate agent
   configs with `python3 scripts/sync_agent_configs.py` if AGENTS.md changed.
2. Run `python3 scripts/validate_kb.py`, `python3 scripts/build_indexes.py --check`,
   `python3 scripts/sync_agent_configs.py --check` and
   `python3 scripts/freshness_report.py` in the checkout.
3. Run `git diff --check` and `git diff --cached --check`. Run approved
   Gitleaks locally against staged changes and the exact committed range
   (for example `gitleaks git --staged --redact` and
   `gitleaks git --log-opts='<base>..HEAD' --redact`).
4. If navigation/assets changed, build `python3 scripts/build_site.py build`
   with the docs requirements installed. If tracker inputs changed, run
   `python3 scripts/build_tracker.py` and reopen the workbook. For a tracker generator change, run
   `python3 scripts/test_build_tracker.py` to exercise all three hour budgets.
5. Record what passed, what could not be run, and whether a source was
   unreachable. Local checks are not GitHub CI or SAP target-system tests.

## 4. Practical tips learned during the first session

- `community.sap.com` and some `sap.com` PDFs reject simple fetchers. A
  scraping tool that renders pages (for example Firecrawl) retrieved SAP
  Community posts successfully on 2026-12-15. `d.dam.sap.com` PDFs were
  blocked by robots rules; prefer SAP Help equivalents.
- SAP Notes need an S-user. Only cite Note numbers you saw in an
  SAP-authored public source.
- Keep volatile facts (releases, prices, certification codes, salaries) in
  the volatile folders and link to them from stable modules.
- Never upgrade a code example's verification label without running it in a
  named SAP system. Free options to run examples: SAP BTP trial / free tier
  ABAP environment (check current availability in SAP Discovery Center) and
  the SAP ABAP Cloud Developer Trial (Docker image); see
  [21-Certifications](../21-Certifications/README.md) for practice
  environments.

## 5. Releases

Milestones and version tags follow [ROADMAP.md](../ROADMAP.md) (v0.1 to
v1.0). Tag a release only when its milestone's modules meet the module
definition of done in the research plan.

## 6. If you are short on time or context

Save work early and often. Before stopping: commit, push, and update
"Recommended next actions" in `PROJECT-STATUS.md` with a precise
continuation point (file, section, what is missing).
