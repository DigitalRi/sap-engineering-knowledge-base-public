---
id: SAP-TRBL-FIORI-ODATA-001
title: "Fiori launchpad, metadata and OData troubleshooting"
domain: TRBL
type: guide
difficulty: intermediate
priority: P1
prerequisites: ["SAP-RAP-ODATA-001","SAP-SEC-AUTH-001"]
related_topics: []
deployment_models: ["S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD","S4HANA_PUBLIC_CLOUD","BTP_ABAP_ENVIRONMENT","BTP_CLOUD_FOUNDRY"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
estimated_hours: 1
tags: ["fiori","launchpad","odata","ui5","target-mapping","annotations"]
aliases: ["Fiori tile missing","cannot resolve navigation target","Fiori metadata mismatch"]
sources: ["SRC-TRBL-012","SRC-TRBL-013","SRC-TRBL-014","SRC-TRBL-015","SRC-TRBL-026","SRC-TRBL-027","SRC-TRBL-029","SRC-RAP-006","SRC-ENH-001"]
---

# Fiori launchpad, metadata and OData troubleshooting

Identify which surface fails: launchpad routing, app bootstrap, service metadata or a specific business request. Capture the URL path and status without query secrets, personal data, tokens or cookies. Compare the deployed app and service in the same edition and landscape.

> **Unverified:** These are generic diagnosis playbooks, not incident records. Tool access, feature support, release boundaries and the proposed checks were not tested in an SAP system. Use the documentation for the target release.

## A tile is missing or an intent will not resolve

- **Symptom:** A user cannot find an app, or sees a tile but the launchpad cannot resolve its target.
- **Likely causes:** Missing page placement, absent business catalog/role, wrong semantic object/action, stale or missing target mapping, or incorrect system assignment in a landscape with routing.
- **Diagnose:** Check whether the eligible user can find the app outside the page. Verify assigned role/catalog separately from page placement, then compare the intent with the effective target mapping. Use Launchpad Intent Analysis (`/UI2/FLIA`) in the documented classic stacks where available; use delivered role, space and page administration in Public Edition. Work Zone has a separate content assignment path.
- **Fix:** Correct the intended mapping or catalog and least-privilege role assignment. If the service is reachable but the page omitted the tile, change presentation rather than authorization. Avoid redeploying the app to fix a role or target mapping.
- **Validate:** With a permitted test user, verify entry via tile and the intended in-app navigation link; unauthorized test users should still lack access.

## An annotation-driven field or action is absent after deployment

- **Symptom:** Live Fiori elements differs from local preview, or a field/column rendered earlier no longer appears.
- **Likely causes:** Local mock metadata diverges from the live binding, wrong entity set/qualifier or annotation source, differing UI5/OData versions, or adaptation overriding the default.
- **Diagnose:** Inspect the actual loaded service metadata and annotation resources in the browser Network panel for the failing deployment; compare their entity set, qualifier and values with the manifest and ADT service binding. Compare app version and SAPUI5 Diagnostics output. A local annotations editor finding alone does not prove a server discrepancy.
- **Fix:** Correct the deployed entity/qualifier, service projection, annotation source or adaptation indicated by the evidence. Refresh the supported cache or re-deploy only the corrected artifact after confirming that stale content is the issue.
- **Validate:** Compare a synthetic list and object page with real test service metadata after a fresh sign-in. Verify the intended field appears while prohibited or intentionally hidden fields remain unavailable.

## The app loads, but an OData operation fails

- **Symptom:** Reading works but save fails, a metadata call returns a routing error, or a batch looks successful while one operation fails.
- **Likely causes:** Wrong binding or route, application authorization, a missing or expired CSRF/session pair where Gateway validates it, or a business/ETag error in an individual operation.
- **Diagnose:** Inspect the first failing request, including inner responses of an OData batch; compare response status, service path and sanitized correlation IDs. Where delivered for the target, correlate the classic Gateway frontend error log (`/IWFND/ERROR_LOG`) with the backend log (`/IWBEP/ERROR_LOG`) according to the actual topology; otherwise use supported ADT diagnostics for RAP. Check token/session flow only in a synthetic authorized session and never export the values. An HTTP 403 alone does not identify the cause.
- **Fix:** Repair the specific boundary: route/binding, legitimate session handling through supported client tooling, authorization or backend validation. Keep CSRF protection and authorization in place. See the [RAP troubleshooting guide](03-rap-behavior-and-save.md) for save and ETag failures.
- **Validate:** Confirm metadata, read and one permitted write; verify a deliberately denied request stays denied and reconcile whether the intended record actually changed.

See [RAP service bindings and Fiori elements](../06-RAP/08-odata-v4-and-fiori-elements.md).

## Sources

- SRC-TRBL-012: [Tools for Setting Up Launchpad Content](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/91b21005dded4984bcccf4a69ae1300c/08683e5409b74ced8705b2856c96c63b.html)
- SRC-TRBL-013: [Fiori Launchpad Support Tools](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_751_IP/a7b390faab1140c087b8926571e942b7/af641fa4a8ba41379ca8c33f27ef35e9.html?version=7.51.13)
- SRC-TRBL-014: [SAPUI5 Diagnostics](https://help.sap.com/docs/SAPUI5/538009aec85e4e99b31f4d2de2443abe/6ec18e80b0ce47f290bc2645b0cc86e6.html)
- SRC-TRBL-015: [Spaces and Pages in S/4HANA Cloud Public Edition](https://help.sap.com/docs/SAP_S4HANA_CLOUD/4fc8d03390c342da8a60f8ee387bca1a/f78a65b96121447e8b276c6dec94d637.html)
- SRC-TRBL-026: [SAP Gateway Cross-Site Request Forgery Protection](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_FOR_SOH_740/68bf513362174d54b58cddec28794093/b35c22518bc72214e10000000a44176d.html?version=7.40.18)
- SRC-TRBL-027: [Analyzing Intents for SAP Fiori Launchpad](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/a7b390faab1140c087b8926571e942b7/518e6949d2f44d51ad80f80ef03bc6ce.html)
- SRC-TRBL-029: [SAP Gateway Error Log](https://help.sap.com/docs/SUPPORT_CONTENT/abapconn/3354079375.html)
- SRC-RAP-006: [Service Binding (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/service-binding)
- SRC-ENH-001: [Troubleshooting Tools for RAP-based Apps (SAP Community topic page)](https://pages.community.sap.com/topics/abap-testing-analysis/troubleshooting)
