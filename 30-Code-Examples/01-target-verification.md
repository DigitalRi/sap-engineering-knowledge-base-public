---
id: SAP-CODE-TARGET-VERIFICATION-001
title: 'Before copying SAP code: target verification'
domain: CODE
type: guide
difficulty: mixed
priority: P0
prerequisites:
- SAP-CLOUD-RELEASED-APIS-001
deployment_models:
- ECC
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- BTP_KYMA
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- activation
- syntax
- evidence
- agent-review
- copy-paste
sources:
- SRC-PROOF-001
---

# Before copying SAP code: target verification

## Before copying code

> **Not ready to deploy:** Repository checks validate documentation, links
> and indexes. They do not compile ABAP, activate CDS/RAP objects or test an
> SAP tenant. The SAP examples in this repository are unactivated unless
> evidence on that exact example says otherwise. Use only a non-production
> sandbox and synthetic data for the first attempt.

## Compatibility gate

| Check | Acceptable evidence | If missing or incompatible |
| --- | --- | --- |
| Target | Product, edition, component, exact release/FPS/SPS or tenant release, ABAP language version, and local versus remote execution. | State what is unknown; do not provide drop-in syntax for an unknown target. |
| Syntax and artifact type | Version-matched documentation for the exact language and artifact: ABAP SQL, CDS DDL, CDS DCL, RAP BDL, native SQLScript or CAP CDS. | Do not transfer keywords, functions or annotations between dialects. Give a labeled design or pseudocode until the exact form is verified. |
| Standard dependencies | Exact API/object kind, identifier, fields and signatures, business semantics, audience, release state, contract, and intended visibility in the selected target. For remote use, verify the actual published operation and communication scenario. | Do not guess a name or mark an unavailable field as valid. Identify a supported alternative or say what the user must verify. |
| Custom dependencies | Each `Z*` or `Y*` reference is identified as an example custom object and supplied in a bundle, or listed as a dependency to create. Record dependency and activation order. | Do not present a single file as a working app if definitions, behavior, authorizations or bindings are missing. |
| Actual target verification | Relevant ADT syntax checks, activation of all dependent artifacts, applicable ATC, runtime assertions and a negative-role/failure check on a named compatible sandbox. | Keep the weaker label. A syntax check alone is not activation or functional verification. |

**Example: a CDS filter with an unsupported keyword.** First identify the
artifact and exact syntax location. An operator accepted in ABAP SQL is not
evidence that it can be used in a CDS DDL clause. Pull the keyword reference
for the relevant target and run ADT syntax checking on the affected artifact.
If the parser rejects it, preserve the exact diagnostic and rewrite using a
verified construct with equivalent filter semantics. Do not replace it by
guessing. Re-test empty input, boundary values and authorization behavior.

**Example: an identifier copied from a different edition.** If a standard
view is missing or lacks the required field, check the intended release
state and visibility on the correct object in the target. A different API
must preserve business keys, units, authorization, and any extraction
semantics. Similar names, a successful web search or multiple agents agreeing
are not target evidence.

## What each verification level means

1. **Illustrative or requires target-system verification:** design discussion
   or deliberately incomplete code. Do not present as runnable.
2. **Documentation-verified but unexecuted:** exact statements and
   dependencies checked against official references for a stated target.
   This is not activation, authorization or runtime evidence.
3. **Syntax-checked in a compatible SAP system:** record exact sandbox release,
   language version, revision, syntax/activation outcome and any untested
   behavior. Do not generalize to another edition or stack.
4. **Executed and tested:** attach reproducible synthetic fixture, outcome,
   relevant positive and negative tests, exact target and revision. A CAP mock
   or local unit test establishes only the layers it actually ran.

## Evidence to include with a reviewed example

Keeping the exact example revision, record target, verification category,
source/version links, dependency inventory, commands or ADT steps used,
redacted output, expected and actual business results, and known unsupported
cases. If a check couldn't be run, say why and name who or what can close it.
For a multi-agent comparison, pin the same target, fixture and rubric for
every agent; a verifier must independently inspect evidence rather than
accept the builder's verdict.

## Sources

- [Checking Syntax of DDL Source Code](https://help.sap.com/docs/ABAP_PLATFORM_NEW/f2e545608079437ab165c105649b89db/4ed273866e391014adc9fffe4e204223.html) (SRC-PROOF-001).
- [Released APIs and release contracts](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md).
- [Release compatibility evidence playbook](../36-Release-Compatibility/02-cross-edition-evidence-playbook.md).
