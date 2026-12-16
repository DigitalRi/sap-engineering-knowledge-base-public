---
id: SAP-TRBL-ABAP-RUNTIME-001
title: "ABAP runtime, authorization and job troubleshooting"
domain: TRBL
type: guide
difficulty: intermediate
priority: P1
prerequisites: ["SAP-ENH-DUMPS-LOGS-001","SAP-ENH-TRACES-001"]
related_topics: []
deployment_models: ["ECC","S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD","S4HANA_PUBLIC_CLOUD","BTP_ABAP_ENVIRONMENT"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
estimated_hours: 1
tags: ["abap","st22","sat","st05","sm37","sm13","authorization-trace"]
aliases: ["ABAP short dump","background job canceled","slow ABAP report"]
sources: ["SRC-TRBL-001","SRC-TRBL-002","SRC-TRBL-003","SRC-TRBL-004","SRC-ENH-015","SRC-HANA-002","SRC-ENH-012"]
---

# ABAP runtime, authorization and job troubleshooting

Start with the failing execution context: dialog, HTTP, background or update task. Write down the exact first error and time before comparing paths. Classic transactions below apply only where the relevant tools and permissions exist. In ABAP Cloud, use the supported ADT/runtime and app equivalents rather than assuming SAP GUI access.

> **Unverified:** These are generic diagnosis playbooks, not incident records. Tool access, feature support, release boundaries and the proposed checks were not tested in an SAP system. Use the documentation for the target release.

## Request ends in a short dump

- **Symptom:** A dialog operation terminates, an HTTP call returns a server error, or a job step aborts abruptly.
- **Likely causes:** Unexpected initial reference, invalid conversion, uncaught exception, or resource exhaustion after a larger-than-usual selection.
- **Diagnose:** Match time, execution identity and context to `ST22` on classic systems or the ADT runtime error feed where supported. Read termination information and the application call stack. Capture the smallest synthetic input triggering the first application-owned failing frame. A dump can reveal payload data, so retain only a scrubbed summary.
- **Fix:** Correct the input contract or the failing method; handle expected business failures at the boundary without catching every exception. For a volume issue, measure data and memory growth before batching or reducing the selected set.
- **Validate:** Repeat with the failing shape, a valid positive case and an upper-volume fixture. Confirm the expected business result and no equivalent dump during the test window.

## A report becomes slow

- **Symptom:** A larger selection increases elapsed time sharply or timeouts occur.
- **Likely causes:** SQL inside a loop, missing selective predicates, excessive result materialization, or CPU-intensive work in ABAP rather than the database.
- **Diagnose:** Reproduce using controlled volume and the same filters. Use `SAT` or the supported ADT profiler for call time, then `ST05` or supported ADT SQL analysis if database time dominates. Compare repeated statements, rows returned and cumulative time. Trace one permitted execution, not unrelated users.
- **Fix:** Move repeated access to a set-based read when the semantics match, select only required columns and enforce meaningful filters. If ABAP dominates, isolate the expensive loop or conversion. Avoid adding indexes or changing buffering without a measured hypothesis and review.
- **Validate:** Compare before-and-after time and query counts at identical volumes. Assert the same output, including duplicates, missing values and ordering where it is part of the contract.

## One user can run the operation, another cannot

- **Symptom:** Only the affected business user sees an authorization error.
- **Likely causes:** Role or restriction mismatch, different execution user, or an application check correctly rejecting the request.
- **Diagnose:** Identify the actual backend identity. On a classic stack use an approved, short `STAUTHTRACE` scoped to that identity and action; on BTP ABAP environment use Display Authorization Trace where delivered and assigned. Compare the failed check and requested field values with the intended role, not with a broadly privileged user.
- **Fix:** Have the authorization owner correct the minimum business-role restriction or correct the application's inconsistent check. Do not bypass the check, impersonate users, or grant a broad role as a workaround.
- **Validate:** Test one permitted and one deliberately denied user with synthetic records. Record only the diagnostic fields needed by the security owner.

## Background processing stops or leaves an object unposted

- **Symptom:** A job cancels, seems complete while records are missing, or the interactive equivalent works.
- **Likely causes:** Different job variant or user, expected business exclusions, a failing update task, or a backend exception.
- **Diagnose:** In `SM37`, inspect the classic job's steps, variant, execution user and job log; if an update failure is reported, have authorized operations correlate it in `SM13`. For application jobs, inspect the job and connected application log where the apps are supported. Link any dump to the same time and context; neither a green job status nor an empty spool proves posting.
- **Fix:** Correct the variant, role, application logic or prerequisite indicated by the first failure. Reconcile already committed records before an approved restart. Do not blindly repeat update requests or delete locks.
- **Validate:** Run a limited synthetic batch, reconcile expected and posted counts by key, then verify a repeated submission cannot post the same work twice.

For context, see [runtime tools](../13-Enhancements-Debugging/04-runtime-analysis-and-traces.md), [short dumps and application logs](../13-Enhancements-Debugging/05-short-dumps-and-application-logs.md), and [authorization](../16-Security/01-authorization-concept.md).

## Sources

- SRC-TRBL-001: [ABAP log and trace transactions](https://help.sap.com/docs/SUPPORT_CONTENT/basis/3354611259.html)
- SRC-TRBL-002: [Using the System Trace to Record Authorization Checks (STAUTHTRACE)](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/c6e6d078ab99452db94ed7b3b7bbcccf/927ac87d293a47d8a17368c9f45661f4.html?version=7.31.25)
- SRC-TRBL-003: [Troubleshooting ABAP Environment IAM](https://help.sap.com/docs/btp/sap-business-technology-platform/abap-iam-troubleshooting)
- SRC-TRBL-004: [Monitoring ABAP Error Messages](https://help.sap.com/docs/ABAP_PLATFORM_NEW/3364beced9d145a5ad185c89a1e04658/48bb9ef6ea730783e10000000a42189d.html)
- SRC-ENH-015: [ABAP Development Tools user guide: ABAP Runtime Errors and Short Dumps](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/abap-runtime-errors-and-short-dumps)
- SRC-HANA-002: [Analyzing SQL statements (ABAP Development Tools user guide)](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/analyzing-sql-statements)
- SRC-ENH-012: [Create application logs and attach them to an application job in ABAP Cloud](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/create-application-logs-and-attach-it-to-application-job-in-abap-cloud/ba-p/13574237)
