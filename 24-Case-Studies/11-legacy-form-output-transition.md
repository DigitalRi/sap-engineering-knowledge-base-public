---
id: SAP-CASE-LEGACY-FORM-OUTPUT-TRANSITION-001
title: "Retiring a legacy purchase-order form without losing dispatch"
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites: ["SAP-MIG-PLAN-001","SAP-REPL-CATALOGUE-001"]
deployment_models: ["ECC","S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD","S4HANA_PUBLIC_CLOUD"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: ["case-study","output-management","forms","migration","procurement"]
sources: ["SRC-CASE-001","SRC-CASE-002"]
---

# Retiring a legacy purchase-order form without losing dispatch

## Context

> **Illustrative case, not a customer account:** A team replacing an ECC purchasing setup must preserve print for one warehouse and email to approved recipients. The source uses a legacy form and dispatch rules; the destination edition and exact purchasing app are selected before the output design.

## Invariant and alternatives

A displayed PDF is only half the result. An approved document version must generate the intended language/template and reach only its chosen destination, once per dispatch intent. A reprint is a new, auditable action, not an accidental resend.

| Route | Trade-off |
| --- | --- |
| Keep the old form on a verified compatible on-premise or Private Edition application | Buys time but preserves the support and upgrade burden; it is not a Public Edition plan. |
| Use delivered output control and a supported form extension | Clearer ownership of channel/recipient/template rules; requires application-specific payload and rendering checks. |
| Use a separate document renderer | Appropriate only for a genuinely external presentation requirement; adds data, routing and retry responsibilities. |

## Decision

> **Recommendation:** Inventory the purpose of each legacy print program, data field, form variant, language, timing rule and channel before choosing the successor. Prefer the delivered template and output determination for the target purchasing application where supported. Adapt the document only for required fields, using the target's supported template interface. Do not treat SAPscript or Smart Forms compatibility for one process as an edition-wide entitlement.

Separate the procurement owner's approval to generate a message from operations' evidence of delivery. Version rendering, determination and channel configuration together.

## Acceptance and failure drill

- Render one synthetic purchase order with an empty optional address line, two languages, a multi-page item list and a cancelled item. Compare page totals, labels and omitted data to the approved template.
- Send only to a sanctioned sink in non-production. Check exactly one delivery per intended version, one controlled reprint, and no email fallback to an unintended recipient when the test printer is offline.
- Simulate a temporary channel failure after a PDF already exists. Recover by the documented retry/reprint path and reconcile the output item against the receipt at the sink.

## When to change the decision

If the target purchasing app does not expose a legally required field or channel through supported output, change the process or choose an approved external rendering design before cutover. Do not downgrade to an unsupported legacy path.

## Evidence required before implementation

Check source and destination edition/release, supported output solution per document type, template data interface, print queue and mail transport ownership, legal content and retention, and whether duplicate protection exists or must be designed around. No form was rendered, printed or sent in SAP.

## Practise or review these modules

- [Custom Code Migration Project Plan and Estimation Model (Expert Judgment)](../17-Migration/05-migration-project-plan-and-estimation.md) (SAP-MIG-PLAN-001)
- [Legacy-to-modern replacement catalogue for ABAP on SAP S/4HANA](../26-Replacement-Catalogue/01-replacement-catalogue.md) (SAP-REPL-CATALOGUE-001)

## Sources

- [Introducing Further Functionality of SAP S/4HANA Sourcing and Procurement](https://learning.sap.com/courses/sap-s-4hana-sourcing-procurement-innovations/introducing-further-functionality-of-sap-s-4hana-sourcing-and-procurement_d0ffa421-93d7-4fa6-8479-2ce524f81a12) (SRC-CASE-001)
- [How Does Output Control Work?](https://help.sap.com/docs/SAP_S4HANA_CLOUD/cdccca8e03d74101a0135863bc522b49/05e1f995c35e4716b99ce6d8a04d1473.html?locale=en-US) (SRC-CASE-002)
