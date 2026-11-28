#!/usr/bin/env bash
# 0054-FEAT: read-only local published-smoke database and container contract audit.
# Run from the Diaries parent repository in Windows Cygwin.
# The script creates one evidence transcript. It never changes PostgreSQL or MQTT.
(
  set -euo pipefail
  feature='change-control/in-progress/0054-FEAT - calendar-year ownership of annual fragments'
  test -f "$feature/IMPLEMENTATION-STEPS.md" || { echo 'FAIL: Run from Diaries parent repo'; exit 1; }
  evidence="$feature/evidence/step-3"
  mkdir -p "$evidence"
  stamp=$(date -u +%Y%m%d-%H%M%SZ)
  log="$evidence/local-annual-contract-${stamp}.txt"
  echo "Evidence: $log"
  {
    echo '=== Date and source checkout ==='
    date -u +'%Y-%m-%dT%H:%M:%SZ'
    git rev-parse HEAD
    git submodule status
    echo '=== Local published-smoke containers ==='
    docker ps --format '{{.Names}} | {{.Image}} | {{.Status}}' | grep 'diaries-published-smoke-'
    for entry in 'diaries-published-smoke-db' 'diaries-published-smoke-mqtt' 'diaries-published-smoke-responder' 'diaries-published-smoke-client' 'diaries-published-smoke-web'; do
      test "$(docker inspect -f '{{.State.Health.Status}}' "$entry")" = healthy || { echo "FAIL: unhealthy $entry"; exit 1; }
      echo "PASS: healthy $entry"
    done
    echo '=== Read-only SQL ownership and annual inventory ==='
    docker exec -i diaries-published-smoke-db sh -c 'psql -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f -' <<'SQL'
BEGIN READ ONLY;
SELECT placement, type, count(*) AS fragments
  FROM fragment GROUP BY placement, type ORDER BY placement, type;
SELECT id, year, placement, type, sequence, diary_id, page_id, month, day
  FROM fragment WHERE placement <> 'DATED'
  ORDER BY year, placement, sequence, id;
SELECT conname, pg_get_constraintdef(oid) AS definition
  FROM pg_constraint
  WHERE conrelid = 'fragment'::regclass
    AND conname IN ('fragment_owner_check', 'fragment_placement_check')
  ORDER BY conname;
DO $verify$
BEGIN
  IF (SELECT count(*) FROM fragment WHERE id IN (1,2,3,387,806,1177,1563,1564,1926)
      AND placement = 'PREAMBLE' AND year BETWEEN 1828 AND 1834
      AND diary_id IS NULL AND page_id IS NULL AND month IS NULL AND day IS NULL) <> 9 THEN
    RAISE EXCEPTION '0054: one or more original production annual IDs have invalid ownership';
  END IF;
  IF EXISTS (SELECT 1 FROM fragment
      WHERE placement IN ('PREAMBLE','EPILOGUE')
        AND (year NOT BETWEEN 1 AND 9999 OR diary_id IS NOT NULL OR page_id IS NOT NULL OR month IS NOT NULL OR day IS NOT NULL)) THEN
    RAISE EXCEPTION '0054: invalid annual ownership';
  END IF;
  IF EXISTS (SELECT 1 FROM fragment
      WHERE placement = 'DATED' AND (diary_id IS NULL OR page_id IS NULL OR year IS NULL OR month IS NULL OR day IS NULL)) THEN
    RAISE EXCEPTION '0054: invalid DATED ownership';
  END IF;
  IF EXISTS (SELECT 1 FROM fragment WHERE placement NOT IN ('DATED','PREAMBLE','EPILOGUE')) THEN
    RAISE EXCEPTION '0054: invalid placement';
  END IF;
  RAISE NOTICE 'PASS: 0054 SQL ownership invariants';
END $verify$;
COMMIT;
SQL
    echo '=== Responder recent ERROR/FATAL lines (informational; no log mutation) ==='
    docker logs --since 20m diaries-published-smoke-responder 2>&1 | grep -E ' (ERROR|FATAL) ' | tail -n 25 || true
    echo 'PASS: Local annual contract audit completed'
  } 2>&1 | tee "$log"
)
rc=$?
if [ "$rc" -ne 0 ]; then echo "FAIL: Local annual contract audit (exit $rc)"; fi
exit "$rc"
