#!/usr/bin/env bash

set -euo pipefail

repo_root=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
cd "$repo_root"

fail() {
  printf 'hygiene check failed: %s\n' "$*" >&2
  exit 1
}

[[ -z $(git status --porcelain) ]] || fail "worktree or index is not clean"
[[ -z $(git remote) ]] || fail "a Git remote is configured"

head_sha=$(git rev-parse HEAD)
main_sha=$(git rev-parse refs/heads/main)
develop_sha=$(git rev-parse refs/heads/develop)
[[ "$head_sha" == "$main_sha" && "$head_sha" == "$develop_sha" ]] ||
  fail "HEAD, main, and develop do not point to the same commit"

git diff --check
git diff --cached --check
git show --check --format=oneline HEAD -- >/dev/null
git fsck --full --strict >/dev/null

forbidden_path_pattern='(^|/)(LICENSE([^/]*)?|\.github/workflows(/|$)|\.env($|\.)|[^/]*\.env($|\.)|secret(s)?(/|$)|credentials?(/|$)|private(/|$)|\.npmrc$|\.netrc$|_netrc$|\.pypirc$|\.git-credentials$|\.docker/config\.json$|\.aws(/|$)|\.azure(/|$)|\.gnupg(/|$)|application_default_credentials\.json$|hosts\.yml$|auth\.json$|rclone\.conf$|admin\.conf$|k3s\.yaml$|kubeconfig([^/]*)?$|[^/]*\.kubeconfig$|rendered(-manifests)?(/|$)|[^/]*\.rendered\.ya?ml$)'
forbidden_tracked=$(git ls-files | grep -E "$forbidden_path_pattern" || true)
[[ -z "$forbidden_tracked" ]] ||
  fail "forbidden tracked path(s): ${forbidden_tracked//$'\n'/, }"

ignored_probes=(
  .env
  service.env.uat
  fixture.secrets.json
  fixture.credentials.json
  operator.password
  signer.keystore
  id_ecdsa
  age-identity.txt
  operator.agekey
  .npmrc
  .netrc
  _netrc
  .pypirc
  .git-credentials
  .docker/config.json
  registry.dockerconfigjson
  .aws/credentials
  .azure/accessTokens.json
  .gnupg/private-keys-v1.d/operator.key
  .config/gcloud/application_default_credentials.json
  .config/gh/hosts.yml
  .config/glab-cli/config.yml
  .config/containers/auth.json
  .config/rclone/rclone.conf
  .config/sops/age/keys.txt
  admin.conf
  k3s.yaml
  rendered-manifests/application.yaml
  artifacts/raw-output.txt
  evidence/session.json
  test-evidence/request.json
  test-results/results.xml
  capture.har
  capture.pcap
  capture.pcapng
  application.log
)

for probe in "${ignored_probes[@]}"; do
  git check-ignore -q --no-index "$probe" ||
    fail "sensitive path is not ignored: $probe"
done

private_key_pattern='-----BEGIN [A-Z ]*PRIVATE'" KEY-----"
age_secret_pattern='AGE-SECRET-KEY-[A-Z0-9]+'
aws_key_pattern='(AKIA|ASIA)[0-9A-Z]{16}'
github_token_pattern='gh[pousr]_[A-Za-z0-9_]{20,}'
github_fine_pattern='github_pat_[A-Za-z0-9_]{20,}'
npm_auth_pattern='_authToken[[:space:]]*=[[:space:]]*[^<[:space:]][^[:space:]]*'
authorization_pattern='(^|[^A-Za-z])Authorization[[:space:]]*:[[:space:]]*(Basic|Bearer)[[:space:]]+[A-Za-z0-9._~+/-]{12,}'
bearer_pattern='(^|[^A-Za-z])Bearer[[:space:]]+[A-Za-z0-9._~+/-]{12,}'
jwt_pattern='eyJ[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{5,}'
assigned_secret_pattern='(^|[^A-Za-z])(password|passwd|api[_-]?key|access[_-]?token|client[_-]?secret)[[:space:]]*[:=][[:space:]]*[^<[:space:]][^[:space:]]*'
secret_pattern="(${private_key_pattern}|${age_secret_pattern}|${aws_key_pattern}|${github_token_pattern}|${github_fine_pattern}|${npm_auth_pattern}|${authorization_pattern}|${bearer_pattern}|${jwt_pattern}|${assigned_secret_pattern})"

if git grep -n -I -E "$secret_pattern" -- .; then
  fail "tracked content matched the secret heuristic"
fi

probe_dir=$(mktemp -d "${TMPDIR:-/tmp}/affiliate-test-hygiene.XXXXXX")
cleanup() {
  if [[ -n ${probe_dir:-} && -d $probe_dir ]]; then
    rm -rf -- "$probe_dir"
  fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

assert_detected() {
  local name=$1
  shift
  local probe_file="$probe_dir/$name"
  printf '%s' "$@" >"$probe_file"
  printf '\n' >>"$probe_file"
  grep -E -q "$secret_pattern" "$probe_file" ||
    fail "adversarial secret probe was not detected: $name"
}

assert_detected private-key '-----BEGIN PRIVATE' ' KEY-----'
assert_detected age-secret-key 'AGE-SECRET-' 'KEY-1QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ'
assert_detected aws-permanent-key 'AKIA' 'ABCDEFGHIJKLMNOP'
assert_detected aws-temporary-key 'ASIA' 'ABCDEFGHIJKLMNOP'
assert_detected github-classic-token 'ghp_' 'AAAAAAAAAAAAAAAAAAAA'
assert_detected github-fine-token 'github_' 'pat_AAAAAAAAAAAAAAAAAAAAAAAA'
assert_detected npm-auth-token '//registry.npmjs.org/:_auth' 'Token=npm_NOT_A_REAL_TOKEN_123456'
assert_detected authorization-bearer 'Authorization: Bear' 'er NOT_A_REAL_BEARER_TOKEN_123456'
assert_detected bearer-value 'Bear' 'er NOT_A_REAL_BEARER_TOKEN_123456'
assert_detected jwt-value 'eyJ' 'hbGciOiJub25lIn0.eyJzdWIiOiJub25lIn0.c2lnbmF0dXJl'
assert_detected assigned-password 'pass' 'word=NOT_A_REAL_PASSWORD_123456'

cleanup
probe_dir=''

printf 'hygiene check passed for %s\n' "$head_sha"
