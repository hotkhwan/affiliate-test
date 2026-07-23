# affiliate-test

`affiliate-test` is the future cross-repository acceptance-test authority for the
Affiliate Mission Zero platform. It will own security, scenario, resilience,
backup/restore, and end-to-end tests that cross the boundaries of
`affiliate-api`, `affiliate-portal`, and `affiliate-env`.

Unit and component tests remain in the repository that owns the implementation.
This repository must not duplicate those tests or become a source of truth for
application, API, deployment, or infrastructure schemas.

## Current state

This repository is a governance-only bootstrap. It intentionally contains no
executable tests, endpoints, credentials, fixtures, manifests, or C1 schemas.
Test implementation must not begin until all of the following gates are met:

1. the replacement C1 Affiliate contracts are approved and stable;
2. TEST-CI definitions and their isolation/credential-denial probes are reviewed;
3. the reviewed D4 exact commit and signed release-manifest handoff are ready.

See [docs/test-authority.md](docs/test-authority.md) for the future execution and
trust boundaries.

## Branch and release flow

Changes follow `feat/* -> develop -> main` through reviewed pull requests. Every
merge requires the repository REVIEW gate, explicit approval, and exact-SHA CI
evidence when CI exists. A code or test change must also use the repository's
versioning policy once that policy is defined; this bootstrap adds no version or
release artifact.

`develop` is the UAT/integration branch. `main` is the protected release branch.
No merge or promotion is implied by this local bootstrap.

## Repository visibility and rights

The intended GitHub repository is public so approved CI can clone an exact commit
anonymously. Public visibility does not make the contents open source. See
[NOTICE](NOTICE) for the applicable rights statement.

## Security

Never commit secrets, tokens, private keys, kubeconfigs, raw CI logs, or unredacted
test evidence. Follow [SECURITY.md](SECURITY.md) for private disclosure guidance.

## Local hygiene check

The repository includes one read-only bootstrap checker. Run both its syntax
check and the checker itself from any working directory:

```sh
bash -n scripts/check-hygiene.sh
bash scripts/check-hygiene.sh
```

The checker verifies a clean index/worktree, no configured Git remote, equality
of `HEAD`, `main`, and `develop`, commit whitespace, strict Git object integrity,
absence of forbidden tracked environment/credential/Kubernetes/workflow/license
paths, defensive ignore behavior, and a heuristic scan for private-key blocks,
age secret keys, permanent/temporary AWS keys, classic/fine-grained GitHub tokens,
npm `_authToken` assignments, authorization/Bearer values, JWTs, and assigned
password/API-key/access-token/client-secret values. Temporary adversarial samples
exercise every detector family and are removed automatically without entering the
repository.

Ignore probes cover `.env` and `service.env.uat`; secret, credential, password,
keystore, SSH-key, age-identity, `.npmrc`, `.netrc`, Docker, cloud CLI, Git-hosting
CLI, registry, and SOPS credential stores; kubeconfigs including `admin.conf` and
`k3s.yaml`; rendered manifests; raw evidence/artifacts; HAR/PCAP captures; and logs.
This heuristic is a bootstrap guardrail, not a replacement for reviewed secret
scanning in future TEST-CI.
