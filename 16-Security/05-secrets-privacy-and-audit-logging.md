---
id: SAP-SEC-SECRETS-001
title: Secrets handling, personal data and audit-friendly logging in ABAP and cloud extensions
domain: SEC
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-SEC-AUTH-001
related_topics:
  - SAP-SEC-AUTH-001
  - SAP-SEC-CODING-001
  - SAP-SEC-BTP-001
  - SAP-DEVOPS-GIT-001
  - SAP-DEVOPS-BTP-CAP-001
  - SAP-AI-GOVERNANCE-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
minimum_release: "Application log API CL_BALI_*: ABAP Cloud (on-premise availability per release not verified); other concepts: all releases"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 6
tags: [secrets, credentials, communication-arrangement, sm59, secure-store, credential-store, git-hygiene, gdpr, personal-data, read-access-logging, application-log, cl_bali_log, security-audit-log]
aliases: [secret management, credential handling, data protection and privacy, application logging]
sources: [SRC-SEC-018, SRC-SEC-019, SRC-SEC-011, SRC-AI-020]
---

# Secrets handling, personal data and audit-friendly logging in ABAP and cloud extensions

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours |
| Market relevance | High - leaked credentials and personal data in logs are recurring audit findings, and Git plus AI tools increase the exposure. |
| Future relevance | High - more integrations and AI agents mean more credentials and more data flowing through code. |
| Clean Core relevance | Context dependent - ABAP Cloud enforces managed communication objects; classic code needs discipline. |
| Products and releases | All ABAP products; SAP Business AI Platform (formerly SAP BTP) services |
| Deployment models | All |

## 1. Executive summary

Three habits prevent most incidents in this area:

1. **Secrets never live in code, customizing tables you control as a developer, Git or logs.** On-premise they belong in RFC/HTTP destinations (SM59) and the system's secure storage; in ABAP Cloud in **communication arrangements**; in Cloud Foundry apps in **service bindings, destinations or SAP Credential Store** (SRC-SEC-019).
2. **Personal data is minimised everywhere it is not needed:** in test systems, in logs, in AI prompts, in screenshots attached to tickets.
3. **Logs are written for auditors and support, not for debugging convenience:** structured application logs with business context, no secrets, no unnecessary personal data. In ABAP Cloud the released application log API is `CL_BALI_LOG` and related classes (SRC-SEC-018).

## 2. Learning objectives

1. List where credentials belong in each deployment model.
2. Detect and remediate secrets in code and Git history.
3. Apply data minimisation to logs, test data and AI usage.
4. Write application logs with the ABAP Cloud application log API.
5. Explain the role of security audit logging and read access logging at concept level.

## 3. Prerequisites

[SAP-SEC-AUTH-001](01-authorization-concept.md).

## 4. Conceptual explanation

### 4.1 Where secrets belong

| Context | Place for credentials | Not here |
| --- | --- | --- |
| Classic ABAP outbound RFC/HTTP | Destinations (SM59), certificates in the system's PSE management (STRUST) | Constants, text pools, Z tables, selection-screen defaults |
| ABAP Cloud outbound | Communication arrangement (administrator) - see [SAP-SEC-BTP-001](04-btp-security-for-developers.md) | URL-based destinations with embedded credentials (only for public services or tests, SRC-SEC-018) |
| CAP / Cloud Foundry app | Service bindings, destinations, SAP Credential Store; locally `cds bind` instead of copying bindings to files (SRC-SEC-019) | `default-env.json` committed to Git, `.env` files in repositories |
| CI/CD | Secret store of the orchestrator | Pipeline files |
| Git | Nowhere - repositories must not contain secrets or personal data (SRC-SEC-019) | Any commit, including history |

> **Recommended practice:** Treat a secret that reached Git as compromised. Removing it from the latest commit is not enough because history keeps it; rotate the credential first, then clean history if policy requires.

### 4.2 Hard-coded credentials and back doors

Hard-coded user names, passwords or special-case logic for specific users are both a secret leak and a back door (user-dependent program flow, SRC-SEC-011). They are review blockers.

### 4.3 Personal data

Data protection laws such as the GDPR require purpose limitation and minimisation. For developers that means:

- read only fields you need (no `SELECT *` on business partner tables for a status check),
- do not log names, addresses, bank data or free-text notes unless the log's purpose requires it and access is controlled,
- use anonymised or synthetic test data; do not copy production data into development without an approved process,
- do not paste production data into AI assistants or public tools (see [SAP-AI-GOVERNANCE-001](../18-AI-Engineering/04-ai-governance-and-security.md)).

> **Unverified:** SAP offers product features for data protection such as information lifecycle management (blocking and deletion) and read access logging. Their configuration and the APIs for custom code were not verified in this session; consult SAP's data protection documentation for your release before relying on them.

### 4.4 Logging layers

| Layer | Purpose | ABAP mechanism |
| --- | --- | --- |
| Application log | Business processing results for support and users | `CL_BALI_LOG` and setters in ABAP Cloud (SRC-SEC-018); classic `BAL_*` function modules and SLG1 display |
| Security audit log | Security-relevant system events (logons, critical transactions) | System configuration by administrators |
| Read access logging | Who read sensitive data | Configuration by administrators (verify per release) |
| Change documents | Who changed which business field | Change document objects |

Developers own the application log; they must make it useful without making it a data leak.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    CODE[ABAP code] -->|business events, no secrets| APPLOG[Application log CL_BALI_*]
    CODE -->|credentials via| CA[Communication arrangement / SM59]
    ADM[Administrator] --> CA
    APPLOG --> SUP[Support / monitoring apps]
    SAL[Security audit log] --> SEC[Security team]
```

The application log API in ABAP Cloud separates header (object, subobject, external ID), items (free text, messages, exceptions) and persistence (`CL_BALI_LOG_DB`); reading and writing require authorization object `S_APPL_LOG` (SRC-SEC-018).

## 6. Business use cases

- Supplier master replication with a traceable log per run, without bank data in log texts.
- Pricing interface errors that store order numbers, not customer names.
- Support analysis of IBP extraction failures without access to raw payloads.

## 7. Technical use cases

- Masking helper for log texts.
- Pre-commit secret scanning in Git repositories serialised with abapGit or gCTS.
- Migrating hard-coded endpoints to destinations or communication arrangements.

## 8. Step-by-step implementation

1. **Scan** custom code and repositories for literals that look like passwords, tokens, URLs with credentials and user-specific logic.
2. **Move** each credential to the right place (section 4.1) and rotate it.
3. **Add** secret scanning to the Git provider or pipeline.
4. **Define** a logging standard: application log objects per process, message classes, external ID conventions, masking rules.
5. **Review** existing logs for personal data; reduce and restrict.
6. **Provide** synthetic test data sets for development and QAS.

## 9. Code examples

### 9.1 Application log in ABAP Cloud with masking

| Attribute | Value |
| --- | --- |
| SAP product | SAP Business AI Platform ABAP environment; S/4HANA (ABAP Cloud where the API is released) |
| Target release | Current ABAP environment; on-premise availability not verified |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | ABAP environment, Public Cloud; verify for on-premise and private cloud |
| Required objects | Application log object `ZSUPPL_REPL` with subobject `RUN` (created in ADT); authorization `S_APPL_LOG` |
| Required released APIs | `CL_BALI_LOG`, `CL_BALI_HEADER_SETTER`, `CL_BALI_FREE_TEXT_SETTER`, `CL_BALI_EXCEPTION_SETTER`, `CL_BALI_LOG_DB`, `IF_BALI_CONSTANTS` |
| Clean Core | Level A |
| Known limitations | Method names follow SRC-SEC-018; masking rule is simplistic |
| Verification | Documentation-verified but unexecuted |

```abap
CLASS zcl_suppl_repl_log DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS constructor IMPORTING run_id TYPE string RAISING cx_bali_runtime.
    METHODS info  IMPORTING text TYPE string RAISING cx_bali_runtime.
    METHODS error IMPORTING exception TYPE REF TO cx_root RAISING cx_bali_runtime.
    METHODS save  RAISING cx_bali_runtime.
    CLASS-METHODS mask_iban IMPORTING value TYPE string RETURNING VALUE(result) TYPE string.
  PRIVATE SECTION.
    DATA log TYPE REF TO if_bali_log.
ENDCLASS.

CLASS zcl_suppl_repl_log IMPLEMENTATION.
  METHOD constructor.
    log = cl_bali_log=>create( ).
    log->set_header( header = cl_bali_header_setter=>create(
                                object      = 'ZSUPPL_REPL'
                                subobject   = 'RUN'
                                external_id = CONV #( run_id ) ) ).
  ENDMETHOD.

  METHOD info.
    log->add_item( item = cl_bali_free_text_setter=>create(
                            severity = if_bali_constants=>c_category_free_text
                            text     = CONV #( text ) ) ).
  ENDMETHOD.

  METHOD error.
    log->add_item( item = cl_bali_exception_setter=>create(
                            severity  = if_bali_constants=>c_category_exception
                            exception = exception ) ).
  ENDMETHOD.

  METHOD save.
    cl_bali_log_db=>get_instance( )->save_log( log = log ).
  ENDMETHOD.

  METHOD mask_iban.
    " keep the last 4 characters only
    DATA(len) = strlen( value ).
    result = COND #( WHEN len <= 4 THEN `****`
                     ELSE repeat( val = `*` occ = len - 4 ) && substring( val = value off = len - 4 ) ).
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Pre-commit check for obvious secrets (shell, illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | Any Git repository with serialised ABAP or CAP code |
| Target release | Not applicable |
| ABAP language version | Not applicable |
| Deployment model | Any |
| Required objects | Git hook or CI step |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Pattern-based; use a dedicated secret scanner in CI for real coverage |
| Verification | Illustrative or pseudocode |

```bash
#!/usr/bin/env bash
# .git/hooks/pre-commit - block obvious credentials in staged files
if git diff --cached -U0 | grep -E -i \
   "(password|passwd|client_secret|api[_-]?key|bearer )[[:space:]]*[:=]" ; then
  echo "Possible secret in staged changes - commit blocked." >&2
  exit 1
fi
```

## 10. Explanation of the code

Example 9.1 wraps the application log API behind a small class so processes log consistently: one header per run with an external ID, free-text items for progress and exception items for errors, then one save. The masking helper shows the principle of logging identifiers in reduced form. Example 9.2 is a first line of defence; real secret scanners also detect high-entropy strings and known token formats.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    S[Found a secret in code or Git] --> R[Rotate credential immediately]
    R --> M[Move to destination / arrangement / store]
    M --> H[Clean history if policy requires]
    H --> P[Add scanning to prevent recurrence]
```

## 12. Best practices

1. Credentials only in managed stores; rotate regularly (SRC-SEC-019).
2. Log business identifiers, not personal details or secrets.
3. Separate log objects per process; define retention.
4. Use synthetic test data; never real data in development.
5. Add secret scanning to every repository (abapGit, gCTS, CAP).
6. Review AI tool usage for data leakage (see [SAP-AI-GOVERNANCE-001](../18-AI-Engineering/04-ai-governance-and-security.md); MCP and agent tooling security in SRC-AI-020).

## 13. Common mistakes

- Logging the complete request payload of an interface "for debugging".
- Storing an API key in a Z customizing table readable by many users.
- Committing service keys or `default-env.json`.
- Using production client copies for development without anonymisation.

## 14. Anti-patterns

| Anti-pattern | Better |
| --- | --- |
| "Temporary" debug logging left active | Feature-toggled diagnostics with masked data and expiry |
| Credentials in selection-screen defaults or variants | Destinations / arrangements |

## 15. Performance considerations

Save application logs once per unit of work, not per item; large logs slow monitoring apps. Masking is cheap.

## 16. Security considerations

Logs are data stores: protect them with authorizations (for example `S_APPL_LOG`), define retention, and treat log exports as sensitive.

## 17. Testing strategies

Unit-test masking functions; add a test that error logs do not contain known sensitive fields; run secret scanning in CI.

## 18. Debugging and troubleshooting

If a log does not appear: check the log object definition, the save call and authorizations. If credentials fail after rotation: check every arrangement or destination that used them.

## 19. Alternatives and trade-offs

| Need | Options |
| --- | --- |
| Store a credential for a cloud app | Service binding, destination, SAP Credential Store (SRC-SEC-019) |
| Operational monitoring | Application log vs external observability tools - keep personal data out of both |

## 20. Real-world enterprise scenarios

A supplier replication interface logged full supplier records including bank details. The team replaced it with an application log per run that records supplier IDs, masked IBAN suffixes and error classes; support access to the log is limited by authorization.

## 21. Hands-on exercises

1. Search one repository's history for the word "password".
2. Implement example 9.1 in a trial and display the log.
3. Draft a logging standard for your team.

## 22. Exercises with reference solutions

**Exercise.** A token was committed to a private Git repository two months ago and removed last week. Is the issue closed?

*Solution:* No. The token is still in history and may have been cloned; rotate it now, then follow the history-cleaning policy and add scanning.

## 23. Interview questions and answers

1. **Where should an ABAP Cloud integration store credentials?** In a communication arrangement managed by administrators.
2. **Why is a secret in Git history a problem after deletion?** History and clones keep it; it must be rotated.
3. **Which API writes application logs in ABAP Cloud?** `CL_BALI_LOG` with setter classes and `CL_BALI_LOG_DB` (SRC-SEC-018).
4. **What should not be in logs?** Secrets and personal data that the log's purpose does not need.
5. **How do you handle test data?** Synthetic or anonymised; no production copies without approval.
6. **What does CAP recommend instead of copying bindings to local files?** `cds bind` (SRC-SEC-019).

## 24. Mastery checklist

- [ ] I know where secrets belong in each model.
- [ ] I can write a masked application log in ABAP Cloud.
- [ ] I can respond correctly to a leaked secret.

## 25. Related topics

- [SAP-SEC-AUTH-001](01-authorization-concept.md)
- [SAP-SEC-CODING-001](02-secure-abap-coding.md)
- [SAP-SEC-BTP-001](04-btp-security-for-developers.md)
- [SAP-DEVOPS-GIT-001](../15-DevOps/02-git-abapgit-and-gcts.md)
- [SAP-DEVOPS-BTP-CAP-001](../15-DevOps/05-devops-for-btp-and-cap.md)
- [SAP-AI-GOVERNANCE-001](../18-AI-Engineering/04-ai-governance-and-security.md)

## 26. Official documentation and references

- SRC-SEC-018 - ABAP cheat sheet: Released ABAP Classes (application log, HTTP destinations)
- SRC-SEC-019 - CAP security overview (secure defaults, SAP Credential Store)
- SRC-SEC-011 - ABAP Keyword Documentation: Further Security Risks
- SRC-AI-020 - MCP security best practices (AI tooling)

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | Medium-high for the application log API and CAP guidance; medium for classic tool names |
| Verified against | SRC-SEC-018, SRC-SEC-019, SRC-SEC-011 |
| Not verified | Availability of `CL_BALI_*` in on-premise ABAP Cloud per release; interface type `IF_BALI_LOG` used for the attribute; data protection product features (ILM, read access logging) and their configuration; security audit log configuration transactions. No code was executed. |
