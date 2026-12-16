# BTP supplier collaboration across ERPs

## Context

> **Illustrative case, not a customer account:** A supplier collaboration tool must show ERP order status from two landscapes and allow suppliers to add exception notes. No coordinates, hostnames or business data represent a live project.

**Jump to:** [Decision](#decision) · [Invariant and alternatives](#invariant-and-alternatives)

## Invariant and alternatives

**Non-negotiable:** ERP is authoritative for order state. Cross-tenant data must be isolated; a note must never trigger an ERP write implicitly.

**Options:** On-stack RAP per ERP; BTP ABAP for a separate ABAP-owned extension; CAP for a separately owned app and UI spanning remote systems.

## Decision

> **Recommendation:** Choose side by side when separate users, release and data ownership are confirmed. Shortlist CAP and BTP ABAP using skills, services and lifecycle costs, then prove one published API for each ERP.

## Acceptance and failure drill

Use equal order numbers in two tenants; block cross-supplier access. Disconnect one ERP and show stale status rather than a false success. Retrying note submission must not create another note.

Define success in terms of persisted business state and audit evidence, not merely an HTTP status or green index check.

## When to change the decision

A future order invariant requires same-ERP transaction access or no supported remote API covers a mandatory field; split responsibilities or revisit fit.

## Evidence required before implementation

Region and entitlement, identity and customer scope, endpoint contracts, switching demands, API limit and tenant-specific reconciliation. Record actual edition, release/FPS/SPS, language version if relevant and who owns verification. The design judgment and acceptance fixtures are not execution claims.

> **Unverified:** No SAP target-system, real operational workload or deployed configuration was tested.

## Practise or review these modules

- [CAP vs RAP: decision matrix for ABAP developers, and when to learn JavaScript, TypeScript, Java and Python](../09-CAP-Fullstack/07-cap-vs-rap-decision.md) (SAP-CAP-RAP-DECISION-001)
- [Decision guide: on-stack vs side-by-side extensions on SAP BTP](../08-BTP/07-on-stack-vs-side-by-side-decision-guide.md) (SAP-BTP-EXTENSION-DECISION-001)
- [Consuming S/4HANA APIs and events from CAP: remote services, SAP Cloud SDK, mocking and hybrid testing](../09-CAP-Fullstack/04-cap-consuming-s4hana-apis.md) (SAP-CAP-REMOTE-S4-001)

## Sources

- [Extending Existing SAP Solutions Using SAP BTP](https://help.sap.com/docs/btp/btp-developers-guide/extending-existing-sap-solutions-using-sap-btp) (SRC-EDITION-005)
- [Principal Propagation](https://help.sap.com/docs/CP_CONNECTIVITY/cca91383641e40ffbe03bdc78f00f681/e2cbb48def4342048362039cc157b12e.html) (SRC-EDITION-006)
- [CAP documentation (capire): Getting Started and Introduction to CAP](https://cap.cloud.sap/docs/get-started/) (SRC-CAP-001)
- [Developer Extensibility in SAP S/4HANA Cloud Public Edition](https://help.sap.com/docs/SAP_S4HANA_CLOUD/6aa39f1ac05441e5a23f484f31e477e7/657285a09f7148d894c27bb8e17827cf.html) (SRC-EDITION-004)
- [CAP documentation source: Consuming Services (guides/services/consuming-services.md)](https://github.com/cap-js/docs/blob/main/guides/services/consuming-services.md) (SRC-CAP-008)

[Machine-readable metadata (YAML)](05-btp-supplier-collaboration-across-erps.meta.yaml)
