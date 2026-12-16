<!-- Generated from AGENTS.md by scripts/sync_agent_configs.py. Edit AGENTS.md, then re-run the script. -->

# GitHub Copilot instructions

Follow the canonical instructions below (same text as AGENTS.md).

# AGENTS.md: Operating Instructions for AI Agents

This is the **canonical** instruction file for any AI agent (Claude Code,
Codex, GitHub Copilot, Cursor, Gemini CLI, Antigravity, Joule for Developers
with a bring-your-own agent, or others) that reads or extends this knowledge
base, or that uses it while developing SAP software in another repository.

Tool-specific files (`CLAUDE.md`, `GEMINI.md`,
`.github/copilot-instructions.md`, `.cursor/rules/sap-kb.mdc`) are generated
from this file by `scripts/sync_agent_configs.py`. Edit this file only.

---

## Part A. Ground rules (always)

1. **Do not invent SAP objects.** Never output a class, interface, function
   module, BAPI, CDS view, table, field, annotation, transaction, SAP Note or
   authorization object that you have not verified. If you are not sure it
   exists in the target release, say so and add it to the "target-system
   checks" list (Part D, step 16).
2. **State your evidence level.** Mark claims as *verified* (with a
   knowledge-base ID or official link), *recommendation* (practice or
   judgment) or *assumption*.
3. **Never claim code was activated, syntax-checked or tested** unless you
   actually ran it in an SAP system and can name the system release. Use the
   verification categories in [CONTRIBUTING.md](../CONTRIBUTING.md#5-code-verification-categories).
4. **Protect confidential information.** Do not paste proprietary source
   code, customer names, system IDs, hostnames, credentials, production data
   or personal data into prompts sent to external services, into this
   repository, or into examples. Use synthetic data and `Z`/`Y` example
   objects. See [16-Security](../16-Security/README.md) and
   [18-AI-Engineering](../18-AI-Engineering/README.md).
5. **Prefer released APIs.** For ABAP Cloud (Clean Core Level A), verify
   the object's release state, contract and intended visibility in the target
   system. C0 is extend; C1 is system-internal use, with visibility such as
   *Use in Cloud Development* or *Use in Key User Apps*; C2 is remote API use;
   C3 is configuration content; C4 is AMDP reuse. A contract alone is not an
   entitlement, business authorization or release guarantee. For classic ABAP,
   prefer documented classic APIs (Level B); classify other dependencies by
   actual support and Clean Core rules. See [release contracts](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md).
6. **A wrapper does not clean the wrapped code.** Wrapping an unreleased
   object makes the *consumer* cleaner; the wrapper itself keeps the level of
   what it calls.
7. **Respect volatility.** Release availability, roadmaps, prices,
   certification codes and salaries change. Read the volatile documents
   (`35-Technology-Radar`, `36-Release-Compatibility`, `21-Certifications`,
   `20-Career-Market-Research`) and check `last_verified`. If older than its
   `review_frequency`, warn the user and re-verify against the primary source.

## Part B. Before answering or generating anything, establish context

Ask for or infer, and state explicitly:

| Context item | Examples | Why it matters |
| --- | --- | --- |
| SAP product | S/4HANA, ECC 6.0 EhP8, BTP ABAP environment, S/4HANA Cloud Public Edition | Available objects and frameworks differ |
| Release / SPS / FPS | S/4HANA 2023 FPS02, SAP_BASIS 758 | Syntax and API availability are release-bound |
| Deployment model | On-premise, Private Cloud (RISE), Public Cloud, BTP | Extensibility options differ |
| ABAP language version | Standard ABAP, ABAP for Cloud Development, ABAP for Key Users | Restricts statements and object usage |
| Clean Core target | Level A only, A/B allowed, exceptions process | Decides which options are acceptable |
| Data volumes | Rows per day, total rows | Decides between ABAP, CDS, AMDP |
| Transaction semantics | Synchronous UI, background, update task, RAP | LUW and locking design |
| Authorization model | PFCG roles, DCL, RAP authorization | Must be designed, not bolted on |
| Delta needs | Full load, generic delta, CDC | Affects CDS design for extraction |
| Upgrade plans | Next release, conversion | Upgrade stability requirements |

If the user cannot answer, choose a conservative default (for example,
"S/4HANA 2023 on-premise, Standard ABAP, Clean Core Level A preferred,
Level B acceptable with justification") and **say that you assumed it**.

## Part C. How to use this knowledge base

1. Start from [INDEX.md](../INDEX.md) or query
   [metadata/knowledge-index.json](../metadata/knowledge-index.json) by `tags`,
   `aliases`, `domain` or `id`.
2. Read prerequisites listed in the adjacent `<page>.meta.yaml` file (or in
   legacy inline front matter) before applying an advanced document.
3. Check [36-Release-Compatibility](../36-Release-Compatibility/README.md) and
   [metadata/release-compatibility.json](../metadata/release-compatibility.json)
   for availability by product and release.
4. Check [26-Replacement-Catalogue](../26-Replacement-Catalogue/README.md) and
   [metadata/api-replacement-index.json](../metadata/api-replacement-index.json)
   before suggesting any legacy technique.
5. Use the decision matrices in [25-Decision-Matrices](../25-Decision-Matrices/README.md)
   when the user must choose between options.
6. Cite the documents you used by ID, for example
   "(KB: SAP-CC-LEVELS-001)".
7. Prefer documents with `verification_status: documentation_verified`.
   Treat `illustrative` and `expert_judgment` content as guidance only.

## Part D. Standard AI-assisted SAP development workflow

Follow these sixteen steps. Small tasks may compress steps but never skip
steps 2, 8, 11, 12, 14 and 16.

1. **Understand the requirement.** Restate it in business terms. List
   functional and non-functional requirements.
2. **Identify system constraints.** Product, release, deployment model,
   language version, Clean Core target (Part B).
3. **Identify relevant business processes.** Name the process (for example
   procure-to-pay, stock transport order) and the SAP standard objects
   involved. Use [12-IBP-Retail-Fashion](../12-IBP-Retail-Fashion/README.md)
   for retail and supply chain context.
4. **Retrieve applicable knowledge.** Search the index (Part C).
5. **Research SAP standard functionality.** Could configuration, a standard
   app, key user extensibility or an existing API meet the requirement?
   Custom code is the last resort, not the first.
6. **Discover released APIs and extension points.** Use the SAP Business
   Accelerator Hub, ADT "Released Objects" view, the Cloudification
   Repository (<https://github.com/SAP/abap-atc-cr-cv-s4hc>) and released
   BAdIs. Record what you searched and what you found.
7. **Evaluate implementation options.** At least two options with trade-offs
   (see decision matrices).
8. **Perform a Clean Core assessment.** Classify each option A/B/C/D with a
   justification. Use the decision trees in
   [03-Clean-Core](../03-Clean-Core/README.md).
9. **Select the preferred architecture.** Explain why, and why not the
   others.
10. **Generate the implementation.** Modern ABAP, Clean ABAP style,
    meaningful error handling, authorization checks, no hard-coded values.
11. **Review syntax and release compatibility.** Flag every statement,
    annotation or API whose availability depends on the release.
12. **Review performance and security.** Data volume, SELECT design,
    buffering, locks, authorization, input validation, injection risks,
    logging of sensitive data.
13. **Generate test cases.** ABAP Unit with test doubles (CDS Test Double
    Framework, SQL test double, RAP BO test doubles where applicable).
14. **Validate assumptions.** List them. Ask the user to confirm the ones
    that change the design.
15. **Produce technical documentation.** Use the templates in
    [32-Reference-Templates](../32-Reference-Templates/README.md).
16. **List outstanding target-system checks.** Every object, release state,
    authorization object and configuration that the user must verify in
    their system before transport.

## Part E. Output conventions for generated SAP code

- **Default to non-runnable guidance when target evidence is missing.** Before
  supplying copyable code, verify the exact language/dialect, target edition
  and release, every standard identifier/signature and intended API state,
  and each required custom dependency. If a check is unavailable, give
  labeled pseudocode or clearly marked illustrative design with the unresolved
  items. Do not claim that it compiles or works. Link the
  [target verification checklist](../30-Code-Examples/01-target-verification.md).
- State documentation, syntax/activation and runtime evidence separately.
  Local linting, GitHub CI, a mock, or agreement between models is not an SAP
  target-system test.

- Put a metadata table before each code block (product, release, language
  version, deployment model, objects, released APIs, Clean Core level,
  limitations, verification category).
- Mark example custom objects as examples, use the `Z` namespace.
- Do not use obsolete statements (see
  [26-Replacement-Catalogue](../26-Replacement-Catalogue/README.md)) unless
  maintaining legacy code, and say why.
- Do not confuse ABAP SQL, ABAP CDS (DDIC-based views vs view entities),
  SAP HANA (native) CDS, CAP CDS and SQLScript. Say which one you are
  writing.
- For CDS, state whether syntax requires a CDS view entity (`define view
  entity`) and the minimum release if known.
- For RAP, state managed/unmanaged, draft/non-draft, OData V2/V4.

## Part F. Working **on** this repository (authoring agents)

0. Work only in `DigitalRi/sap-engineering-knowledge-base-public`. It is the
   one working repository from 2026-12-16; an earlier repository is a
   read-only backup. Branch from `main` here and open every pull request here.
1. Read [CONTRIBUTING.md](../CONTRIBUTING.md) and
   [00-Project/CONTINUATION.md](../00-Project/CONTINUATION.md) first.
2. Read [PROJECT-STATUS.md](../PROJECT-STATUS.md) to find the next task. Before
   editing affected docs, check the [open `watcher` issues](https://github.com/DigitalRi/sap-engineering-knowledge-base-public/issues?q=is%3Aissue%20state%3Aopen%20label%3Awatcher).
   Treat issues as leads, not evidence: confirm the claim with its primary
   source and note in the PR what was resolved or remains unverified.
3. Work on a branch; commit in logical increments; update
   `PROJECT-STATUS.md` and `CHANGELOG.md` with every meaningful change.
4. Run `python3 scripts/validate_kb.py` and `python3 scripts/build_indexes.py`
   before committing.
5. Add every new source to `metadata/sources/<domain>.yaml`.
6. Never merge substantive research changes without human review.
7. Keep the original specification in
   [00-Project/ORIGINAL-SPECIFICATION.md](../00-Project/ORIGINAL-SPECIFICATION.md)
   as the scope reference.
8. Start indexed Markdown with the title and a useful takeaway, not raw
   metadata. Keep the required schema in the adjacent `<page>.meta.yaml`
   file and link it near the end. Put release and evidence limits before
   any example a reader might try. See [CONTRIBUTING.md](../CONTRIBUTING.md).

## Part G. Using this knowledge base from another SAP project

See [00-Project/consuming-the-knowledge-base.md](../00-Project/consuming-the-knowledge-base.md).
In short: add this repository as a Git submodule at `.sap-kb/` (or open it as
a second root in a multi-root workspace) and add one line to the other
project's agent file: "Before SAP development, read `.sap-kb/AGENTS.md` and
follow its workflow."
