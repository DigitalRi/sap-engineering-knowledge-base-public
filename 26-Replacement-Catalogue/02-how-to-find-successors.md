---
id: SAP-REPL-SUCCESSORS-001
title: "How to find the released successor of a legacy SAP object"
domain: REPL
type: guide
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-REPL-CATALOGUE-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-ATC-001
  - SAP-CC-WRAPPER-001
  - SAP-CLOUD-RELEASED-APIS-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Any SAP S/4HANA release for the repository lookup; in-system views need a release where they are delivered"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 4
tags: [cloudification-repository, successor, released-api, classic-api, atc, clean-core, method]
aliases: [find successor API, Cloudification Repository lookup, successor lookup method]
sources: [SRC-REPL-001, SRC-CLOUD-004, SRC-CC-003, SRC-CC-001, SRC-CC-002, SRC-CC-006, SRC-CLOUD-003, SRC-CLOUD-017]
---

# How to find the released successor of a legacy SAP object

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 4 hours including exercises |
| Market relevance | High - every clean core assessment and ABAP Cloud migration needs successor lookups |
| Future relevance | High - SAP adds successors with each release; the method stays the same |
| Clean Core relevance | The successor decides whether an extension can reach Level A |
| Products and releases | SAP S/4HANA Cloud Public Edition, SAP S/4HANA Cloud Private Edition, SAP S/4HANA on-premise, SAP BTP ABAP environment |

## 1. Executive summary

Every row of the [replacement catalogue](01-replacement-catalogue.md) that names a successor object was checked with the method in this guide. The method has five steps:

1. Let ATC tell you which SAP objects your code uses.
2. Pick the Cloudification Repository file that matches your product and release.
3. Look up each object: state, successor classification, successors.
4. Follow successor chains and compare files.
5. Check functional coverage, then decide: switch, wrap, or keep.

> **SAP official:** SAP publishes the release state and successor information of SAP objects as JSON files in the public GitHub repository SAP/abap-atc-cr-cv-s4hc, which ATC checks also use (SRC-CC-003, SRC-CLOUD-004).

## 2. Learning objectives

- Choose the correct repository file for a given product.
- Read the JSON fields that describe state and successors.
- Recognise the three successor classifications and what each means for your work.
- Spot successor chains and differences between files.
- Decide what to do when no successor exists.

## 3. Prerequisites

Clean core levels ([SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md)) and the idea of release contracts ([SAP-CLOUD-RELEASED-APIS-001](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)).

## 4. Step 1: Let ATC list what you use

Run ATC on the custom code with a cloud readiness or clean core check variant. SAP's ABAP for Cloud Development cheat sheet names the variant ABAP_CLOUD_READINESS (SRC-CLOUD-003). ATC findings name the SAP object, and for many objects the successor too. The [ATC governance module](../03-Clean-Core/02-atc-clean-core-governance.md) explains the check variants.

> **Recommended practice:** Use the ATC result list as your work list. A list of objects remembered from old projects misses dynamic calls and includes objects your code no longer uses.

## 5. Step 2: Pick the right file

The repository holds several files. Use the one that matches the system where the code will run.

| File | Use it for | State values seen on 2026-12-15 |
| --- | --- | --- |
| `objectReleaseInfoLatest.json` | SAP S/4HANA Cloud Public Edition (newest release) | released 35,841; deprecated 526; notToBeReleased 663 (37,030 entries) |
| `objectReleaseInfo_PCELatest.json` | SAP S/4HANA Cloud Private Edition and on-premise (newest release) | released, deprecated, notToBeReleased, notToBeReleasedStable (45,148 entries) |
| `objectReleaseInfo_PCE<release>.json` | A specific Private Edition or on-premise release | as above |
| `objectClassifications_SAP.json` | Classic APIs for classic ABAP (Level B) | classicAPI 8,505; noAPI 473 (8,978 entries) |

Sources: SRC-REPL-001, SRC-CLOUD-004. The counts were produced by parsing the downloaded files and will change with the next release.

> **Release note:** Use the release-specific PCE file for a system that is not on the latest release. An object released only in a newer release is not available to you yet.

## 6. Step 3: Read the entry

Each entry of a release info file has these fields (observed in the files):

| Field | Meaning |
| --- | --- |
| `tadirObject`, `tadirObjName` | Repository object (for example FUGR and the function group name) |
| `objectType`, `objectKey` | The object itself (for example FUNC and the function module name) |
| `softwareComponent`, `applicationComponent` | Where the object belongs |
| `state` | released, deprecated, notToBeReleased, notToBeReleasedStable |
| `successorClassification` | oneObject, multipleObjects or concept (empty when there is no successor) |
| `successors` | List of successor objects |
| `successorConceptName` | Name of a concept when the successor is not an object |

The classification file uses `state` values classicAPI and noAPI, optional `successors`, and `labels` such as remote-enabled and transactional-consistent.

The three successor classifications mean different work:

| Classification | Example from the files | What to do |
| --- | --- | --- |
| oneObject | EKPO -> I_PurchaseOrderItemAPI01 | Map fields and switch |
| multipleObjects | MARA -> I_Product, I_ProductProcurement, I_ProductQM and more | Pick the views that hold the fields you use |
| concept | CL_HTTP_CLIENT -> concept "Communication Targets" | Redesign with the concept (here: communication arrangements and CL_WEB_HTTP_CLIENT_MANAGER) |

Two real entries, shortened, show the format:

```json
{"objectType": "FUNC", "objectKey": "BAPI_PO_CREATE", "state": "noAPI",
 "successors": [{"objectType": "FUNC", "objectKey": "BAPI_PO_CREATE1"}],
 "labels": ["remote-enabled"]}

{"objectType": "CLAS", "objectKey": "CL_HTTP_CLIENT", "state": "notToBeReleased",
 "successorClassification": "concept", "successorConceptName": "Communication Targets"}
```

How the state maps to clean core levels is set out in [SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md): released is Level A, classicAPI Level B, objects in no file Level C, noAPI Level D (SRC-CC-001, SRC-CC-002).

## 7. Step 4: Follow chains and compare files

A successor can itself have a successor, and the public and private files can disagree. Examples found on 2026-12-15:

| Object | Public cloud file | Private cloud file | Classification file | Lesson |
| --- | --- | --- | --- | --- |
| DATE_CONVERT_TO_FACTORYDATE | successor CL_SCAL_API, which is itself deprecated (successors include CL_FHC_CALENDAR_RUNTIME) | same as public | classicAPI, successor CL_FHC_CALENDAR_RUNTIME | Follow the chain to the end |
| CHANGEDOCUMENT_READ_HEADERS | not listed | not listed | classicAPI, successor CHANGEDOCUMENT_READ_ALL; the release files list CHANGEDOCUMENT_READ_ALL with successor CL_CHDO_READ_TOOLS | A chain can cross files |
| BAPI_ACC_DOCUMENT_POST | successor I_JournalEntryTP | notToBeReleased, no successor | classicAPI | The answer depends on the product |
| I_MaterialStock | deprecated, successor I_MaterialStock_2 | released | - | A released view can be deprecated later |
| CL_HTTP_DESTINATION_PROVIDER | released | not listed | - | Check availability before you plan on-premise |

> **Expert judgment:** Always record which file and which date you used. A successor table without that context cannot be re-checked.

## 8. Step 5: Check coverage and decide

A named successor is a starting point, not a guarantee.

- **Fields:** compare the fields you read or write with the elements of the successor view or BO. Released views often rename fields and may not expose every legacy field.
- **Operations:** a RAP BO interface may support create but not every change scenario that a BAPI supports.
- **Semantics:** a view can filter (for example only one document category) or aggregate.
- **Authorizations:** released views may carry access controls that the table read did not have.

Then decide:

| Situation | Decision |
| --- | --- |
| Released successor covers the need | Switch; Level A |
| Released successor exists but misses something | Use it for what it covers, wrap a classic API for the rest, record the gap ([SAP-CC-DECISIONS-001](../03-Clean-Core/03-clean-core-decision-trees.md), scenario 6.2) |
| Only a classic API exists | Use it in classic ABAP or behind a wrapper (Level B) ([SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)) |
| Object is in no file | Level C; search released views by name and purpose; isolate the access; request an API from SAP |
| Object is noAPI | Level D; move to the named successor first |

## 9. In-system and tool options

- **Released views in the system.** SAP's released-classes cheat sheet names I_APIsWithCloudDevSuccessor and I_APIsForCloudDevelopment (both released) for looking up successors and released objects from ABAP code (SRC-CLOUD-017).
- **ADT.** The API state of an object is shown in ADT; the Released Objects tree lists released objects by type.
- **Viewer.** The repository README links a web viewer (sap.github.io/abap-atc-cr-cv-s4hc) for browsing the same data (SRC-CLOUD-004).
- **Changelog.** SAP documents changes to Level C classifications in a changelog; check it for objects you read directly (SRC-CC-006).

## 10. Example: scripted lookup outside the SAP system

| Attribute | Value |
| --- | --- |
| SAP product | Not applicable (runs on a workstation against downloaded JSON files) |
| Target release | Any repository file with formatVersion 1 (release info) or 2 (classifications) |
| ABAP language version | Not applicable (Python 3) |
| Deployment model | NOT_APPLICABLE |
| Required objects | Downloaded files objectReleaseInfoLatest.json, objectReleaseInfo_PCELatest.json, objectClassifications_SAP.json |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Prints one level of successors; call it again for each successor to follow a chain |
| Verification | Illustrative or pseudocode (a similar script was used for this research; this listing was not run as shown) |

```python
import json, sys

FILES = {"public": "objectReleaseInfoLatest.json",
         "private": "objectReleaseInfo_PCELatest.json",
         "classic": "objectClassifications_SAP.json"}

def load(path):
    data = json.load(open(path, encoding="utf-8"))
    entries = data.get("objectReleaseInfo") or data.get("objectClassifications")
    return {e["objectKey"].upper(): e for e in entries}

tables = {name: load(path) for name, path in FILES.items()}
for key in (k.upper() for k in sys.argv[1:]):
    for name, table in tables.items():
        e = table.get(key)
        if not e:
            print(f"{key:30} {name:8} not listed")
            continue
        succ = ", ".join(s["objectKey"] for s in e.get("successors", []))
        concept = e.get("successorConceptName", "")
        print(f"{key:30} {name:8} {e['state']:22} {succ or concept}")
```

Run the script with Python's isolated mode (`python3 -I`), because the JSON files are downloaded data.

## 11. Best practices

- Store the file names and download date with every assessment.
- Re-run lookups at each SAP release and after each Feature Pack Stack.
- Look up both the object and the result of the lookup; chains are common.
- Use the classification file for classic ABAP decisions and the release info files for ABAP Cloud decisions.

## 12. Common mistakes

- Using the public cloud file for an on-premise system, or the other way round.
- Reading "notToBeReleased" as "forbidden in classic ABAP". It says the object will not be released for ABAP Cloud; for classic ABAP the classification file and the level rules apply.
- Assuming a successor covers all fields.
- Forgetting objects that ATC reports as dynamic or indirect usage.

## 13. Exercises with reference solutions

1. **Which file?** You plan an ABAP Cloud extension in SAP S/4HANA Cloud Private Edition 2023. *Solution:* The PCE file for release 2023 (objectReleaseInfo_PCE2023.json if present), not the "Latest" file.
2. **Interpret an entry.** BAPI_PO_CREATE shows state noAPI with successor BAPI_PO_CREATE1. What level and action? *Solution:* Level D; switch to BAPI_PO_CREATE1 (classic API, Level B), and plan I_PurchaseOrderTP_2 for ABAP Cloud.
3. **Concept successor.** What does successorConceptName "Communication Targets" for CL_HTTP_CLIENT ask you to do? *Solution:* Replace hard-coded HTTP client creation with communication arrangements and destinations, then use CL_WEB_HTTP_CLIENT_MANAGER.
4. **Chain.** You find CL_SCAL_API as the successor of a factory calendar FM. Are you done? *Solution:* No. Look up CL_SCAL_API; in both release info files it is deprecated, with CL_FHC_CALENDAR_RUNTIME among its successors.

## 14. Interview questions and answers

1. **Q:** Where does ATC get release and successor information for SAP objects? **A:** From the Cloudification Repository data that SAP publishes on GitHub (SRC-CC-003).
2. **Q:** What is the difference between objectReleaseInfo and objectClassifications? **A:** Release info files hold the ABAP Cloud release state per product; the classification file nominates classic APIs (classicAPI) and objects not to use (noAPI) for classic ABAP.
3. **Q:** What does "multipleObjects" tell you? **A:** No single replacement exists; the legacy object's content is spread over several released objects, so you choose by the fields or operations you use.
4. **Q:** An object is in no file. What now? **A:** Treat it as internal (Level C) in classic ABAP; it cannot be used in ABAP Cloud. Search for released alternatives, isolate the access, and request an API from SAP if it matters.

## 15. Mastery checklist

- [ ] I can name the four kinds of repository files and when to use each.
- [ ] I can read state, successorClassification, successors and labels.
- [ ] I can follow a successor chain and compare the public and private files.
- [ ] I can check functional coverage before switching.
- [ ] I can decide between switch, wrap and keep.

## 16. Related topics

- [SAP-REPL-CATALOGUE-001: Replacement catalogue](01-replacement-catalogue.md)
- [SAP-CC-DECISIONS-001: Clean core decision trees](../03-Clean-Core/03-clean-core-decision-trees.md)
- [SAP-CC-ATC-001: ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md)
- [SAP-CC-WRAPPER-001: Wrapper pattern](../03-Clean-Core/04-wrapper-pattern.md)

## 17. Official documentation and references

- SAP/abap-atc-cr-cv-s4hc repository and README (SRC-CC-003, SRC-CLOUD-004); file objectReleaseInfoLatest.json (SRC-REPL-001).
- SAP extensibility guide and ATC recommendations for clean core levels (SRC-CC-001, SRC-CC-002); changelog for Level C (SRC-CC-006).
- ABAP cheat sheets 19 and 22 (SRC-CLOUD-003, SRC-CLOUD-017).

## 18. Verification

- File structure, counts and example entries: read from the downloaded files on 2026-12-15.
- Commit dates of the files could not be retrieved (GitHub API access was not available in this research environment).
- The in-system views and the web viewer are named from SAP sources; they were not opened in a system.
