---
id: SAP-TRBL-BTP-OPERATIONS-001
title: "BTP runtime, identity and connectivity troubleshooting"
domain: TRBL
type: guide
difficulty: intermediate
priority: P1
prerequisites: ["SAP-BTP-RUNTIMES-001","SAP-BTP-CONNECTIVITY-001"]
related_topics: []
deployment_models: ["BTP_CLOUD_FOUNDRY","BTP_ABAP_ENVIRONMENT"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
estimated_hours: 1
tags: ["btp","cloud-foundry","mta","destination","cloud-connector","xsuaa"]
aliases: ["CF deployment failure","BTP destination unreachable","BTP application 403"]
sources: ["SRC-TRBL-016","SRC-TRBL-017","SRC-TRBL-018","SRC-TRBL-019","SRC-TRBL-025","SRC-TRBL-028","SRC-BTP-014","SRC-BTP-018","SRC-BTP-020","SRC-CAP-010"]
---

# BTP runtime, identity and connectivity troubleshooting

Record the BTP runtime, subaccount, org/space where applicable, and tenant context. The Cloud Foundry CLI advice here applies to Cloud Foundry, not Kyma or ABAP Environment. Use the equivalent authorized runtime monitor in those environments; do not assume their route, identity or binding models are interchangeable.

> **Unverified:** These are generic diagnosis playbooks, not incident records. Tool access, feature support, release boundaries and the proposed checks were not tested in an SAP system. Use the documentation for the target release.

## Cloud Foundry deploy fails or a deployed route does not serve requests

- **Symptom:** An MTA operation fails, an app repeatedly restarts, or its expected route is unavailable.
- **Likely causes:** Missing entitlement or service plan, resource binding failure, wrong artifact or startup command, startup dependency failure, or route mapped to the wrong application.
- **Diagnose:** Confirm org/space and the targeted artifact. If the deploy failed, look up the MTA operation in the deployment log, using `cf dmol -i <process-id>` only when the approved MultiApps plugin is installed and allowed. If it deployed but does not serve, inspect cockpit app state and route mapping, then `cf logs <app> --recent` for the first startup fault. Avoid dumping service-binding environment variables.
- **Fix:** Repair the failed dependency, entitlement, app start configuration or route in the deployment descriptor and redeploy the intended artifact. If currently serving users, prefer the approved rollback path over trial changes to shared routes.
- **Validate:** Check stable running instances, the expected route, and a synthetic app request. Perform a dependency-backed check in test so a healthy landing page does not hide a broken binding.

## Sign-in succeeds, but a protected action returns 403

- **Symptom:** A user can reach the app but cannot use one operation, or users federated from one identity provider behave differently.
- **Likely causes:** Missing scope or role collection, incorrect group/attribute mapping, role assignment in a different subaccount, or an application role with expected row-level restrictions.
- **Diagnose:** First identify whether the app router, backend app or downstream service returned the denial. For XSUAA-based applications compare the app's declared scopes and role templates with the assigned role collection and configured identity provider. Compare authorized test users using verified role information rather than storing tokens or copying claims to a ticket.
- **Fix:** Correct the smallest authorized role collection/mapping or application's policy. Obtain a fresh approved sign-in session to rule out stale authorization context. Do not grant platform-admin roles to fix an application permission.
- **Validate:** Test expected allowed and denied actions and tenant separation. Confirm the backend operation remains denied where only navigation visibility has changed.

## A destination check succeeds, but the backend call still fails

- **Symptom:** Destination exists or host availability looks green, yet the actual application request times out or is rejected.
- **Likely causes:** App resolves a different destination or tenant, wrong proxy type/location, path not allowed at Cloud Connector, certificate/trust issue, or principal propagation maps incorrectly.
- **Diagnose:** Compare the configured and resolved destination, proxy/authentication mode and exact path using sanitized diagnostics. For an on-premise HTTP route compare virtual host/port, location and resource allowlist, then check tunnel health and connector/backend logs for the same time. The connector's configured host availability check is not proof of application-path authorization or propagated user identity.
- **Fix:** Correct the specific destination, trust mapping or exact approved resource scope through the owner. For principal propagation, validate the existing trust and intended backend identity; do not substitute a broad technical identity. Do not disable TLS checks or open the whole backend path.
- **Validate:** Repeat the intended synthetic request via the application route and check its effective backend identity. Confirm an out-of-scope path or inaccessible business record remains denied.

See [connectivity and destinations](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md) and [BTP identity and security](../08-BTP/04-btp-identity-and-security.md).

## Sources

- SRC-TRBL-016: [Enable and Provide Application Logs](https://help.sap.com/docs/BTP/65de2977205c403bbc107264b8eccf4b/f22d5100b3a243af88e3edf5311754fc.html)
- SRC-TRBL-017: [MTA Deployment Troubleshooting](https://help.sap.com/docs/btp/sap-business-technology-platform/mta-troubleshooting)
- SRC-TRBL-018: [Cloud Connector Monitoring, Logging, and Troubleshooting](https://help.sap.com/docs/connectivity/sap-btp-connectivity-cf/cloud-connector-troubleshooting)
- SRC-TRBL-019: [Building Roles and Role Collections for Applications](https://help.sap.com/docs/btp/sap-business-technology-platform/building-roles-and-role-collections-for-applications)
- SRC-TRBL-025: [Configure Access Control (HTTP) for SAP Cloud Connector](https://github.com/SAP-docs/btp-connectivity/blob/main/docs/1-connectivity-documentation/configure-access-control-http-e7d4927.md)
- SRC-TRBL-028: [SAP Sample: Test, Trace, and Debug Multitenancy](https://github.com/SAP-samples/partner-reference-application/blob/main/Tutorials/26-Test-Trace-Debug-Multi-Tenancy.md)
- SRC-BTP-014: [Business Users; Roles and Role Collections (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/business-users-2e68494.md)
- SRC-BTP-018: [Principal Propagation and Cloud to On-Premise (SAP BTP Connectivity documentation)](https://github.com/SAP-docs/btp-connectivity/blob/main/docs/1-connectivity-documentation/principal-propagation-e2cbb48.md)
- SRC-BTP-020: [HTTP Destinations: proxy types and authentication types (SAP BTP Connectivity documentation)](https://github.com/SAP-docs/btp-connectivity/blob/main/docs/1-connectivity-documentation/http-destinations-42a0e6b.md)
- SRC-CAP-010: [CAP documentation (capire): Deploy to Cloud Foundry](https://cap.cloud.sap/docs/guides/deploy/to-cf)
