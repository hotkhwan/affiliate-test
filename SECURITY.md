# Security Policy

## Reporting a vulnerability

Report suspected vulnerabilities privately through the repository's private
security-reporting channel once it is enabled. Until then, contact the repository
owner through a previously established private channel. Do not open a public
issue or pull request containing vulnerability details.

Include only the minimum information needed to reproduce and assess the issue.
Do not send production data, access tokens, passwords, cookies, private keys,
kubeconfigs, signing material, or other secrets. Replace sensitive values with
clearly marked redacted placeholders.

If a secret may have been exposed, stop using it and notify its owner through the
approved private incident channel so it can be revoked and rotated. Do not test
against systems, tenants, accounts, or data for which you do not have explicit
authorization.

## Repository handling

This repository must contain only non-secret test definitions and redacted
documentation. Raw CI logs and test evidence remain in approved, access-controlled
CI storage under the retention policy defined by the reviewed TEST-CI contract.
