---
id: SAP-CASE-FINANCE-AUTHORIZATION-BOUNDARY-001
title: "Finance authorization across company codes and approval steps"
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites: ["SAP-SEC-AUTH-001","SAP-CDS-DCL-001","SAP-INT-SECURITY-001"]
deployment_models: ["S4HANA_PUBLIC_CLOUD"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: ["case-study","finance","authorization","company-code","segregation-of-duties"]
sources: ["SRC-CASE-003","SRC-CASE-004","SRC-TRBL-005"]
---

# Finance authorization across company codes and approval steps

## Context

> **Illustrative case, not a customer account:** A synthetic finance operation has company codes F100 and F200. A requester must draft an entry for F100, a separate approver may approve it, and an auditor may view but not post. After a pilot role change, an auditor sees F200 rows in an analytical view that was assumed to inherit the application's restriction.

## Invariant and alternatives

A user may only read, change or approve the company-code scope intended for that action. A hidden button and a filtered default view do not satisfy this control.

- **Expand a role to unblock the pilot:** Fast but widens access and may break separation of duties.
- **Correct scope and test each supported access path:** Requires a matrix of action and data restrictions, plus a repeatable negative test.
- **Create a custom approval facade:** Consider only if the delivered process cannot express the genuine requirement; it does not remove the backend control obligation.

## Decision

> **Recommendation:** Use the delivered verification workflow and business-role restrictions where the edition and process support them. Compare the effective grants from all assigned roles, application-specific restriction types, and workflow responsibilities. For a custom analytical entity, verify that the consumed entity has its own appropriate access control; do not assume lower-layer controls are inherited automatically.

Document who can draft, approve, display, export and post each scope. If an allowed service identity accesses the process, evaluate its communication authorization separately from the interactive user's roles.

## Acceptance and failure drill

| Actor / action | Synthetic expected result |
| --- | --- |
| F100 requester creates a balanced F100 draft | Allowed; no approval or posting by requester. |
| F100 approver processes another user's eligible F100 draft | Allowed only via the approved process; F200 approval denied. |
| F100 auditor opens analytical list or approved export | Only F100 results, no approved posting action. |
| Actor acquires an additional unintended role in a disposable test tenant | Negative controls detect excess visibility; remove that role and validate again. |

Check both read list and object detail, and any applicable approved report or integration path. Record audit evidence through the established access review channel rather than embedding user or document identifiers in shared notes.

## When to change the decision

If standard restrictions do not scope a required field/channel as needed, limit exposure before rollout and seek an approved design. Do not replace action/data controls with presentation filters.

## Evidence required before implementation

Check enabled scope item, role and restriction definitions, workflow rules, report entity, applicable communication arrangements, stakeholders' separation-of-duties policy and the named synthetic test roles. No finance tenant or workflow was exercised.

## Practise or review these modules

- [ABAP authorization concept - authorization objects, roles, AUTHORITY-CHECK, and the ABAP Cloud IAM model](../16-Security/01-authorization-concept.md) (SAP-SEC-AUTH-001)
- [CDS access control (DCL roles and PFCG aspects)](../05-CDS/04-access-control.md) (SAP-CDS-DCL-001)
- [Integration security and identity: OAuth 2.0, OpenID Connect, JWT, mutual TLS, principal propagation, technical vs business users](../10-Integration/06-integration-security-and-identity.md) (SAP-INT-SECURITY-001)

## Sources

- [Authorization Model for SAP S/4HANA Cloud Public Edition](https://help.sap.com/docs/SAP_S4HANA_CLOUD/53e36b5493804bcdb3f6f14de8b487dd/b9fd81647cdf45f5ad462a50222c2caa.html) (SRC-CASE-003)
- [Verifying General Journal Entries for Intercompany Postings](https://help.sap.com/docs/SAP_S4HANA_CLOUD/0fa84c9d9c634132b7c4abb9ffdd8f06/ad1c12bf25a643a5837771d6f0d61440.html) (SRC-CASE-004)
- [Access Control for ABAP Data Models](https://help.sap.com/docs/abap-cloud/abap-data-models/cds-authorization-concept) (SRC-TRBL-005)
