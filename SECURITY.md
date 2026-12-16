# Security and Confidentiality Policy

## What must never be committed

- Credentials of any kind: passwords, API keys, OAuth client secrets,
  certificates, private keys, service keys, BTP destination secrets, S-user
  IDs with passwords, tokens.
- Proprietary source code from an employer or customer, including "slightly
  changed" copies.
- Employer- or customer-specific names, system IDs (SIDs), hostnames, client
  numbers, organisational structures, transport numbers, incident numbers.
- Production or test data from any real system, including screenshots.
- Personal data of colleagues, customers or candidates.
- SAP Notes or SAP Learning content copied verbatim (link and summarise
  instead; many are licensed to S-user holders only).

## Controls in this repository

| Control | Where |
| --- | --- |
| `.gitignore` for secrets and personal progress files | [.gitignore](https://github.com/DigitalRi/sap-engineering-knowledge-base/blob/main/.gitignore) |
| Secret scanning in CI (gitleaks) | [.github/workflows/quality.yml](https://github.com/DigitalRi/sap-engineering-knowledge-base/blob/main/.github/workflows/quality.yml) |
| GitHub secret scanning and push protection | Enable in repository settings (owner action) |
| Pull-request template asks for a confidentiality check | [.github/pull_request_template.md](https://github.com/DigitalRi/sap-engineering-knowledge-base/blob/main/.github/pull_request_template.md) |
| AI agents instructed not to paste confidential material into prompts | [AGENTS.md](AGENTS.md) Part A rule 4 |

## Using AI tools with SAP code

Before pasting anything into an AI tool, check
[18-AI-Engineering](18-AI-Engineering/README.md): which tool, which data
processing terms, whether your employer allows it, and whether the code or
data can be replaced with a synthetic example.

## Reporting a problem

To report a problem, open an issue that describes it without repeating any
secret or confidential detail. If a secret or confidential item is committed
by mistake: rotate the secret first, then remove it from history
(for example with `git filter-repo`), force-push, and record the incident in
[37-Updates](37-Updates/README.md) without repeating the secret.
