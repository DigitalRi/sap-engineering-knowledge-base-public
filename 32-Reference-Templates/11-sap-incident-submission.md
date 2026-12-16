---
id: SAP-TMPL-SAP-INCIDENT-001
title: SAP incident submission template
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
tags: [template, sap-support, incident-submission, reproduction]
sources: [SRC-ENH-006, SRC-P4-TMPL-001]
---

# SAP incident submission template

Prepare an evidence-backed draft for the authorized support owner. Share
only sanitized artifacts via approved channels; keep credentials and access
material out of the draft, repo and attachments.

## Copy and fill in

| Case field | Fill in |
| --- | --- |
| Subject and routing | [Short symptom, SAP product/function, component confirmed from evidence or unresolved] |
| Environment | [Affected edition, release/FPS/SPS and component levels, environment role, first occurrence and UTC window] |
| Impact | [Process blocked, affected scope, frequency, deadline, workarounds and limits; priority rationale] |
| Reproduction | [Authorized test setup, numbered minimal steps, expected vs actual, message/correlation IDs and repeatability] |
| Isolation | [Last working baseline, configuration and enhancement-path checks, alternatives ruled out, searched docs/KBA keywords] |
| Evidence and request | [Redacted logs/traces/screens, attachment approval, precise ask, technical contact role, approved access status] |

## Worked example: standard delivery display fails for one fixture shape

> **Illustrative:** Fictional draft only, not sent. No defect or real system
> evidence is asserted.

| Case field | Example entry |
| --- | --- |
| Subject and routing | “Standard delivery display fails for an empty optional reference.” S/4HANA Cloud Private Edition; authorized owner confirms product function and component before submission. |
| Environment | Non-production exercise; exact release/FPS and component levels not collected. Example window 09:00–09:12 UTC, after a simulated maintenance event. |
| Impact | Three affected synthetic deliveries, display only; other fixtures open. No production outage. Alternate read-only display works for the exercise. |
| Reproduction | 1. Sign in as a permitted test viewer. 2. Open synthetic delivery D-001 with no optional reference. 3. Compare D-002 with a reference. Expected both display; example actual D-001 produces a technical error, three of three attempts. |
| Isolation | Compare identical role and configuration. Prove the call path with and without applicable custom extensions in a disposable sandbox before claiming standard behavior. Search using exact message and release once captured. |
| Evidence and request | Intended attachments: redacted error and minimal trace with UTC. Request confirmation of supported behavior and applicable correction after version and component are known. Access not requested or granted. |

See [SAP Get Support](https://support.sap.com/content/s4m/help/support/cases/create.html)
and [RCA and incident preparation](../13-Enhancements-Debugging/06-root-cause-analysis-and-incident-preparation.md).
