---
id: SAP-TMPL-API-DISCOVERY-001
title: API discovery report template
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
deployment_models: [NOT_APPLICABLE]
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, released-api, api-discovery, interface-contract]
sources: [SRC-EDITION-001, SRC-EDITION-008, SRC-CHEAT-008]
---

# API discovery report template

Search for a supported business operation, not just a name. Preserve rejected
candidates so the next engineer does not repeat the search.

## Copy and fill in

| Field | Fill in |
| --- | --- |
| Required semantics | [Business object and exact operation, fields, key/grain, filters, read/write, transaction and error semantics] |
| Target | [Product/edition/release, ABAP language/runtime, local/remote/extension consumer, authorizations and throughput] |
| Search record | [Date, exact terms/filters, ADT or catalogue, source/version, candidate IDs or none] |
| Candidate evaluation | [Object/method, API state, release contract and visibility, access and functional fit, deprecation/successor, evidence and gaps] |
| Recommendation | [Candidate or bounded no-fit result, alternatives, owner, next target checks and approval] |

## Worked example: retrieve accepted delivery quantities

> **Illustrative:** Fictional API search record with no confirmed SAP object.

| Field | Example entry |
| --- | --- |
| Required semantics | Read accepted quantities by delivery item with original unit and changed-since filter. No writes; partial delivery must not collapse into header totals. |
| Target | S/4HANA Cloud Private Edition assumed; installed FPS pending. On-stack ABAP Cloud consumer read first; limited warehouse role. |
| Search record | Search target ADT Released Objects for “delivery item” and “accepted quantity”; look in Business Accelerator Hub for equivalent remote read. Searches planned, not performed in SAP. |
| Candidate evaluation | Header summary would fail item grain even if released. Item projection is a search hypothesis only: verify C1 cloud visibility, quantity/unit fields, business restrictions and filter support. Remote API version and arrangement are unverified. |
| Recommendation | Pending, no identifier proposed. Reject direct table read for this ABAP Cloud design; prove fixture totals and allow/deny access before choosing an interface. Compare remote setup only if local search fails. |

See [release contracts](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)
and [released API lookup](../27-Cheat-Sheets/05-released-api-lookup.md).
