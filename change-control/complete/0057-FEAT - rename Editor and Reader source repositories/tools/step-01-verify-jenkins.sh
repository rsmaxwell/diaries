#!/usr/bin/env bash
# Run from Windows Cygwin, Diaries parent root. Read-only Jenkins Kubernetes checks.
ROOT="change-control/in-progress/0057-FEAT - rename Editor and Reader source repositories"
EVIDENCE="$ROOT/evidence/step-01"
mkdir -p "$EVIDENCE"
STAMP="$(date -u +%Y%m%d-%H%M%S)"
LOG="$EVIDENCE/jenkins-$STAMP.log"
(
  printf '0057 Step 1 Jenkins read-only verification\n'
  printf 'UTC: %s\n' "$(date -u '+%Y-%m-%d %H:%M:%S UTC')"
  ssh pluto 'bash -s' <<'REMOTE'
set -o pipefail
if ! command -v kubectl >/dev/null 2>&1; then
  echo 'FAIL: kubectl unavailable on pluto'; exit 1
fi
ns="$(kubectl get deployments -A --no-headers 2>&1 | awk '$2=="jenkins" {print $1}')"
if [ -z "$ns" ]; then echo 'FAIL: Jenkins deployment not found'; exit 1; fi
if [ "$(printf '%s\n' "$ns" | wc -l)" -ne 1 ]; then echo 'FAIL: ambiguous Jenkins namespaces'; exit 1; fi
printf 'Jenkins namespace: %s\n' "$ns"
kubectl get deployment jenkins -n "$ns" -o jsonpath='{.status.readyReplicas} ready replicas; {.spec.replicas} desired replicas{"\n"}'
kubectl exec -i -n "$ns" deployment/jenkins -c jenkins -- sh -s <<'POD'
base="${JENKINS_HOME:-/var/jenkins_home}/jobs"
failed=0
for job in diaries-client-pipeline diaries-web-pipeline; do
  echo "--- $job ---"
  dir="$base/$job"
  if [ ! -d "$dir" ]; then echo 'FAIL: job directory missing'; failed=1; continue; fi
  echo 'PASS: job directory exists'
  if [ -f "$dir/config.xml" ]; then
    # Only display repository URL values, not the full XML or credential IDs.
    sed -n 's/.*<remote>\(https:\/\/github.com\/rsmaxwell\/[^<]*\)<\/remote>.*/SCM remote: \1/p; s/.*<url>\(https:\/\/github.com\/rsmaxwell\/[^<]*\)<\/url>.*/SCM URL: \1/p' "$dir/config.xml" | sort -u
    grep -q "rsmaxwell/${job}.git" "$dir/config.xml" && echo 'PASS: expected SCM URL referenced' || { echo 'WARN: expected SCM URL not found (inspect safely via Jenkins UI)'; failed=1; }
  else echo 'FAIL: config.xml missing'; failed=1; fi
  if [ -d "$dir/branches" ]; then
    printf 'Multibranch branch directories: '
    find "$dir/branches" -mindepth 1 -maxdepth 1 -type d | wc -l
    printf 'Build record directories: '
    find "$dir/branches" -path '*/builds/[0-9]*' -type d | wc -l
  else
    echo 'WARN: branch directories not present'; failed=1
  fi
done
if [ "$failed" -eq 0 ]; then echo "PASS: both live Jenkins jobs inspected"; else echo "FAIL: Jenkins job verification incomplete"; fi
exit "$failed"
POD
REMOTE
  exit $?
) 2>&1 | tee "$LOG"
rc=${PIPESTATUS[0]}
printf 'Evidence: %s\n' "$LOG"
if [ "$rc" -eq 0 ]; then echo 'PASS: Jenkins verification completed'; else echo "FAIL: check exited with $rc"; fi
exit "$rc"
