#!/usr/bin/env bash
# 0054: repeatability/provenance test on a NEW, disposable development database.
# Launch from Windows Cygwin at the Diaries parent repository root.
# Never run against production. No production networking is used.
(
  set -euo pipefail
  feature='change-control/in-progress/0054-FEAT - calendar-year ownership of annual fragments'
  migration="$feature/tools/0054-migrate-annual-fragments.sql"
  audit="$feature/tools/0054-audit-annual-fragments.sql"
  evidence="$feature/evidence/step-3"
  container="${DIARIES_0054_SOURCE_CONTAINER:-diaries-development-db}"
  test -f "$migration" || { echo "FAIL: Missing $migration"; exit 1; }
  test -f "$audit" || { echo "FAIL: Missing $audit"; exit 1; }
  docker inspect "$container" >/dev/null || { echo "FAIL: Development database container missing"; exit 1; }
  identity=$(docker inspect -f '{{.Config.Image}} {{.State.Running}}' "$container")
  case "$identity" in 'postgres:18-alpine true') ;; *) echo "FAIL: Unexpected container/image/state: $identity"; exit 1 ;; esac
  mkdir -p "$evidence"
  clone="diaries_0054_verify_${$}"
  log="$evidence/local-migration-repeatability-$(date -u +%Y%m%d-%H%M%SZ).txt"
  echo "Evidence: $log"
  {
    echo '=== Source checkout ==='
    git rev-parse HEAD
    git submodule status
    git status --short
    echo '=== Migration file SHA-256 ==='
    sha256sum "$migration" "$audit"
    echo "=== Source: $container; disposable clone: $clone ==="
    echo '=== Create isolated clone ==='
    docker exec "$container" sh -c 'exec createdb -U "$POSTGRES_USER" "$1"' sh "$clone"
    # Don't drop automatically: preserve failure evidence and prevent accidental removal.
    docker exec "$container" sh -c 'exec pg_dump -Fc -U "$POSTGRES_USER" -d "$POSTGRES_DB"' |
      docker exec -i "$container" sh -c 'exec pg_restore --exit-on-error --no-owner --no-acl -U "$POSTGRES_USER" -d "$1"' sh "$clone"
    echo '=== Initial clone audit ==='
    docker exec -i "$container" sh -c 'exec psql -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$1" -f -' sh "$clone" < "$audit"
    echo '=== First application of migration on isolated clone ==='
    docker exec -i "$container" sh -c 'exec psql -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$1" -f -' sh "$clone" < "$migration"
    fingerprint_sql="SELECT md5(COALESCE(string_agg(row_to_json(f)::text, '' ORDER BY id), '')) FROM fragment f;"
    fp1=$(docker exec "$container" sh -c 'exec psql -X -At -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$1" -c "$2"' sh "$clone" "$fingerprint_sql")
    echo "After first migration: $fp1"
    echo '=== Second application of migration on isolated clone ==='
    docker exec -i "$container" sh -c 'exec psql -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$1" -f -' sh "$clone" < "$migration"
    fp2=$(docker exec "$container" sh -c 'exec psql -X -At -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$1" -c "$2"' sh "$clone" "$fingerprint_sql")
    echo "After second migration: $fp2"
    if [ "$fp1" != "$fp2" ]; then echo 'FAIL: Fragment rows differ after second migration'; exit 1; fi
    echo '=== Final annual ownership and constraints ==='
    docker exec "$container" sh -c 'exec psql -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$1" -c "$2"' sh "$clone" \
      "SELECT placement,count(*) AS total,count(*) FILTER (WHERE diary_id IS NULL AND page_id IS NULL AND month IS NULL AND day IS NULL) AS null_owner FROM fragment GROUP BY placement ORDER BY placement;"
    docker exec "$container" sh -c 'exec psql -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$1" -c "$2"' sh "$clone" \
      "SELECT conname,pg_get_constraintdef(oid) FROM pg_constraint WHERE conrelid = 'fragment'::regclass AND conname IN ('fragment_owner_check','fragment_placement_check') ORDER BY conname;"
    echo 'PASS: 0054 migration repeatable and fragment rows unchanged on second application'
    echo "Disposable database preserved for inspection: $clone"
  } 2>&1 | tee "$log"
)
rc=$?
if [ "$rc" -ne 0 ]; then
  echo "FAIL: Isolated migration verification (exit $rc). Do not infer source database was changed."
  echo 'Review the evidence transcript and any disposable clone before cleanup.'
fi
exit "$rc"
