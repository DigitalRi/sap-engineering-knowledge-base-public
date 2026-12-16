# Start here

Pick the row that matches the job you need to do. You don't have to read
the repository in order.

| I'm here to… | Start here | Do this next |
| --- | --- | --- |
| Maintain an old R/3 or ECC system | [Legacy ABAP and transition guide](17-Migration/06-sap-r-3-and-ecc-maintenance-and-transition.md) | Confirm the installed release; use the [warehouse migration case](24-Case-Studies/01-r-3-warehouse-close-to-s-4hana.md) to practise gathering evidence. |
| Choose an approach for S/4HANA on-premise or Private Edition | [Cross-edition evidence playbook](36-Release-Compatibility/02-cross-edition-evidence-playbook.md) | Compare the [decision matrices](25-Decision-Matrices/README.md) and look up the exact release. |
| Extend S/4HANA Cloud Public Edition | [Clean Core](03-Clean-Core/README.md) and [released APIs and contracts](04-ABAP-Cloud/02-released-apis-and-release-contracts.md) | Work through the [purchase-data extension case](24-Case-Studies/03-public-edition-extra-purchase-data.md) before selecting an extension. |
| Build with BTP, RAP or CAP | [BTP runtimes](08-BTP/02-btp-runtimes-compared.md) and [RAP vs CAP](25-Decision-Matrices/04-rap-vs-cap.md) | Try the [supplier collaboration case](24-Case-Studies/05-btp-supplier-collaboration-across-erps.md) and a relevant [lab](23-Hands-On-Projects/README.md). |
| Work in IBP, Retail or Fashion | [Domain map](12-IBP-Retail-Fashion/README.md) | Try the [seasons and planning feed case](24-Case-Studies/07-retail-seasons-and-ibp-feed.md); identify planning grain and deletion semantics first. |
| Learn systematically or prepare for interviews | [12-week learning plan](33-Learning-Plans/01-twelve-week-learning-and-evidence-plan.md) | Choose 5, 10 or 15 hours/week; build a lab and use the [interview bank](22-Interview-Preparation/README.md) to explain your decisions. |
| Diagnose a failure | [Troubleshooting handbook](28-Troubleshooting/README.md) | Start with the symptom; do not assume dev tools are available in every edition. |
| Build a longer learning path | [Skill assessment](00-Assessment/01-skill-rubric-and-gap-assessment.md) and [roadmaps](33-Learning-Plans/README.md) | Score what you can demonstrate, then pick a 3-, 6- or 12-month path. |
| Verify syntax or try a small example | [Cheat sheets](27-Cheat-Sheets/README.md) and [sandbox ABAP exercises](30-Code-Examples/02-self-contained-abap-examples.md) | Check dependencies and the exact target before copying an unverified example. |
| Look up a term, object, or pattern quickly | [Index](INDEX.md), [glossary](GLOSSARY.md), [replacement catalogue](26-Replacement-Catalogue/README.md) | Check the [release matrix](36-Release-Compatibility/README.md) and verify the target system before acting. |

> **Copying code?** [Check the target and dependencies first](30-Code-Examples/01-target-verification.md). A green repo check does not compile SAP code.

Before choosing a feature, consult the [release and API evidence review](36-Release-Compatibility/03-release-and-api-evidence-review.md). For design and review work, start from the [reference templates](32-Reference-Templates/README.md).

## Your first hour

1. **Identify your target.** Write down product, edition, release and language
   version. If someone says “R/3” or “cloud,” don't assume which system.
2. **Try one decision.** Pick a matrix and eliminate options that fail a
   supported-release, security or transaction gate before scoring the rest.
3. **Collect one piece of evidence.** Use a synthetic case and record a
   feasible target-system check, failure case, or short ADR. If you don't
   have a sandbox, be explicit that the result is design-only.

## How to read the evidence

- **Documented** describes what the cited product source supports in its
  scope; it is not evidence that your tenant enables it.
- **Recommendation** is a design choice to test against your constraints.
- **Unverified** means collect target-system evidence before acting. Nothing
  in the lessons or labs should be assumed executed unless the exact target
  and evidence are supplied.

## Using or maintaining this from another repo

AI agents should read [AGENTS.md](AGENTS.md) before using the
[machine-readable index](metadata/knowledge-index.json). Contributors should
start with [CONTRIBUTING.md](CONTRIBUTING.md), use the
[local validation routine](00-Project/CONTINUATION.md#local-first-validation),
and check [project status](PROJECT-STATUS.md) for open gaps.
