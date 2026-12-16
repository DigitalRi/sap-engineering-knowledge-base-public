---
id: SAP-CASE-FIORI-FEDERATION-OPERATIONS-001
title: "Diagnosing a federated Fiori app after a catalog change"
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites: ["SAP-TRBL-FIORI-ODATA-001","SAP-BTP-IDENTITY-SECURITY-001","SAP-RAP-ODATA-001"]
deployment_models: ["BTP_CLOUD_FOUNDRY","S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD","S4HANA_PUBLIC_CLOUD"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: ["case-study","fiori","work-zone","routing","operations"]
sources: ["SRC-CASE-010","SRC-CASE-011","SRC-TRBL-015","SRC-TRBL-029"]
---

# Diagnosing a federated Fiori app after a catalog change

## Context

> **Illustrative case, not a customer account:** A synthetic operations app still works in its SAP S/4HANA test launchpad. After the provider changes a catalog, one permitted user no longer sees it in SAP Build Work Zone, standard edition. A second user can launch the app but gets an error when reading a worklist.

## Invariant and alternatives

Find the first failed boundary. Visibility in the shell, resolution of an intent, loading the application and obtaining authorized backend data are independent. Fixing one must not grant the other.

- **Clear every cache and redeploy all components:** Highest blast radius; evidence is lost and independent failures may be hidden.
- **Trace the effective content and runtime separately:** Uses a known-good control identity, exact site and route, and a sanitized browser request.
- **Provide approved direct launchpad fallback:** Limits impact for entitled users but does not fix the external site.

## Decision

> **Recommendation:** Map the expected provider-exposed role and application to the consumed content and site in Work Zone. Verify whether the affected content channel was updated using the documented mechanism. Separately, start from the first failed request of the launchable app: check the intended destination, actual service version and effective backend identity. Use the release-appropriate Gateway or ADT diagnostics where available.

Classify each symptom as placement, assignment, navigation, service transport or app authorization. Record cache invalidation only when evidence points to stale content, then target the exact layer.

## Acceptance and failure drill

1. Use a fully entitled synthetic user, a user assigned to the backend but not the site role, and a user intentionally missing the underlying business authorization.
2. Verify provider exposure, then role/content consumption and site placement. Prove the first user can find the app and read only the allowed test data.
3. Inject a stale provider snapshot and a bad test destination separately. A site content refresh should solve only the first, and restoring the approved runtime route should solve only the second.
4. Preserve negative checks: the unassigned user does not see the app, and unauthorized backend data remains inaccessible even if the permitted shell loads.

## When to change the decision

If an edition cannot federate the required app content into the selected Work Zone setup, retain the entitled native launchpad or redesign the exposure rather than inventing a destination or bypassing the source role.

## Evidence required before implementation

Confirm provider release, Work Zone product and content federation prerequisites, authorized role ownership, destination and identity model, diagnostic tool availability, and target UI5/service versions. No site, Gateway request or business authorization was exercised.

## Practise or review these modules

- [Fiori launchpad, metadata and OData troubleshooting](../28-Troubleshooting/04-fiori-launchpad-and-odata.md) (SAP-TRBL-FIORI-ODATA-001)
- [BTP identity and security: Cloud Identity Services, XSUAA vs IAS, role collections](../08-BTP/04-btp-identity-and-security.md) (SAP-BTP-IDENTITY-SECURITY-001)
- [Services, OData V4 and SAP Fiori elements for RAP](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)

## Sources

- [Learn the Basics of Integrating Content](https://help.sap.com/docs/build-work-zone-standard-edition/sap-build-work-zone-standard-edition/learn-basics-of-integrating-content?q=content+provider&version=Cloud) (SRC-CASE-010)
- [Manage Content Providers (Cloud)](https://help.sap.com/docs/Launchpad_Service/8c8e1958338140699bd4811b37b82ece/3cf52387374d4f91892e48c5fc3c4a01.html) (SRC-CASE-011)
- [Spaces and Pages in S/4HANA Cloud Public Edition](https://help.sap.com/docs/SAP_S4HANA_CLOUD/4fc8d03390c342da8a60f8ee387bca1a/f78a65b96121447e8b276c6dec94d637.html) (SRC-TRBL-015)
- [SAP Gateway Error Log](https://help.sap.com/docs/SUPPORT_CONTENT/abapconn/3354079375.html) (SRC-TRBL-029)
