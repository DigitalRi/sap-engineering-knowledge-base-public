# SAP engineering transactions and tools

Pick the tool by the question. The classic column assumes the relevant component, transaction and role are available. Public cloud and BTP do not imply classic GUI access; cloud tools below are starting points, not one-for-one replacements.

| Question | Classic ABAP / Gateway where available | ADT, browser or cloud starting point |
| --- | --- | --- |
| What terminated? | `ST22` short dump, `SM21` system events | ADT runtime errors/short dumps where available. |
| What took time? | `SAT` ABAP runtime; `ST05` SQL trace | ADT profiler or SQL trace if supported and authorized. |
| What did the job/application report? | `SM37` job log; `SLG1` application log | Application Jobs / Application Logs if delivered for the product, app and role. |
| Why did access fail? | `SU53` shortly after a failed check; authorized `STAUTHTRACE` for scoped evidence | Trace the failing operation and identity with your tenant's authorized tools; compare the assigned roles and business restrictions. |
| Did the Fiori HTTP call reach its service? | `/IWFND/ERROR_LOG` frontend and `/IWBEP/ERROR_LOG` backend where applicable | Browser Network plus SAP service diagnostics; ADT ABAP Cross Trace for supported backend operations. |
| Where did an integration message fail? | Start at the monitor for the adapter/technology involved | SAP Integration Suite Monitor Message Processing; correlate by timestamp and message ID. |

**Trace discipline:** Record exact edition/release, UTC time, sanitized correlation ID and failing boundary. Scope traces to a short authorized reproduction; stop them afterward. Do not share payloads, cookies, credentials or unrestricted trace exports.

**References:** [SAP ABAP test and analysis tools](https://help.sap.com/saphelp_em900/helpdata/en/49/1aa66f87041903e10000000a42189c/content.htm?no_cache=true) · [SAP Gateway logs](https://help.sap.com/docs/SUPPORT_CONTENT/abapconn/3354079375.html) · [SAP Integration Suite monitor](https://help.sap.com/docs/cloud-integration/sap-cloud-integration/monitor-message-processing) · [Trace module](../13-Enhancements-Debugging/04-runtime-analysis-and-traces.md)

[Machine-readable metadata (YAML)](06-transactions-and-tools.meta.yaml)
