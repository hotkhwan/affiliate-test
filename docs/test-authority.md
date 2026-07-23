# Affiliate test authority

## Ownership boundary

`affiliate-test` is the source of truth only for tests that validate behavior
across more than one Affiliate repository or runtime boundary:

- Mission Zero end-to-end scenarios across portal, API, identity, and desired state;
- tenant isolation, cross-environment token denial, and role-escalation resistance;
- application backup/restore acceptance and cleanup-boundary assertions;
- resilience and security scenarios that cannot be owned by one component.

Application and API contracts remain in the orchestration hub. Runtime desired
state remains in `affiliate-env`; infrastructure, Jenkins job definitions,
namespaces, RBAC, and credential references remain in the reviewed deployment
repository. Unit and component tests remain with their implementation owners.
This repository must cite approved contract sections and must not invent schemas.

## Activation gates

No executable scenario is authorized until the replacement C1 contracts are
approved and stable. TEST-CI must then be reviewed and installed in a disabled
state, with positive and negative isolation probes complete. Execution is allowed
only after the reviewed D4 exact commit and signed release-manifest handoff are
available. Inputs must be exact 40-character application/environment SHAs and
reviewed signed release-manifest hashes; branches, tags, and mutable references
are rejected.

## Future TEST-CI authority

The deployment repository will own exactly two jobs under the Jenkins `test/`
folder:

- `test/affiliate-mission-zero-e2e` validates tenant isolation and the complete
  Mission Zero workflow through public/private application APIs only;
- `test/affiliate-backup-restore` consumes reviewed application-backup evidence
  and restores only into the precreated `affiliate-restore-test` namespace.

The jobs run as resource-limited, non-GPU workloads. Their definitions, enablement,
RBAC, credential references, retention, and cleanup policy are outside this
repository's write authority.

## Namespace boundary

The E2E job receives no Kubernetes credential. It may interact only through the
reviewed application interfaces for the matching environment.

The restore job uses a dedicated ServiceAccount and namespaced Role limited to
`affiliate-restore-test`. It must not list, read, or mutate DEV/UAT Secrets, PVCs,
workloads, namespaces, or any cluster-scoped resource. It creates and deletes
only objects bearing its own reviewed job-ownership label. TTL cleanup and a
post-job residue assertion are mandatory.

## Credential boundary

The future test folder may resolve only these reviewed references:

- `test-affiliate-dev-user` for the DEV workflow identity;
- `test-affiliate-uat-user` for the UAT workflow identity;
- time-boxed `test-affiliate-restore-reader` for one reviewed backup version.

DEV and UAT identities belong to distinct realms and workspaces and receive only
workflow permissions. The restore reader is read-only for the reviewed version
and cannot write or delete objects.

The test folder must not resolve registry publisher credentials, application or
infrastructure signing keys, mirror publisher credentials, infrastructure-update
signers, cluster-admin credentials, or production credentials. Tests must prove
these denials, cross-environment token denial, live-PVC mutation denial, and
cleanup boundaries before either job is enabled.

## Evidence handling

CI archives only redacted evidence. Tokens, cookies, authorization headers,
private URLs with sensitive query values, secrets, and personal data must be
removed before archival. Raw evidence stays in approved access-controlled CI
storage and is never committed to Git.
