# 0068-FEAT — Allow Reader MQTT credentials in external configuration files

## Type
Feature

## Status
Closure approved 2026-12-04; local acceptance passed, remaining verification waived by owner. Reader commit f2ce706 pushed. Formal parent closure completed by moving and committing this directory.

## Priority
Immediate; temporarily interrupt 0059 at Step 3. Preserve its uncommitted Editor and change-control changes.

## Opened
2026-12-04

## Summary
Allow the Reader to obtain MQTT username and password from its external developer-owned JSON configuration, while preserving environment-based credentials for Docker and production.

## Background
The renamed personal configuration at `%USERPROFILE%\.diaries\diaries-reader.json` is now found by `run-reader.bat`, but the launcher requires both MQTT environment variables. The source bundle of 2026-12-03 confirms that ConfigLoader currently reads credentials exclusively from the environment and uses strict JSON decoding. The historical 2026-08-31 change proposal requires credentials to remain outside Git and logs; preserve that requirement.

## Credential contract
- Optional `mqtt.username` and `mqtt.password` in external JSON; both must be nonblank strings when selected. Preserve exact password characters.
- A complete nonblank environment pair (`DIARIES_READER_MQTT_USERNAME`, `DIARIES_READER_MQTT_PASSWORD`) takes precedence over the file pair.
- If neither environment variable is present, use a complete file pair. If either environment variable is present but the pair is incomplete or blank, fail clearly rather than mix sources or silently fall back. This conservative edge-case rule was approved in Step 1.
- Missing or invalid selected credentials cause a nonzero startup failure, with no secret values in errors, logs or diagnostic representations.
- Keep strict unknown-property validation and existing configuration defaults. Prefer extracting the two credential fields before mapping AppConfig so secrets remain confined to MqttCredentials rather than general application configuration.
- Keep tracked templates and Docker configuration free of real credentials; document optional fields with placeholders only. Restrict permissions on personal configuration; never upload or commit it.

## Scope
Reader ConfigLoader, MqttCredentials as needed, Windows run-reader.bat, focused tests, README and any verified equivalent launcher checks. Preserve production environment injection, MQTT ACLs and account names. No Editor, Responder, database or infrastructure changes planned.

## Acceptance results
- Baseline and precedence agreed; 0059 changes preserved.
- JSON-only startup, MQTT authentication, projection readiness and all four browser checks passed.
- Environment precedence and incomplete environment rejection demonstrated at runtime; environment-only covered by automated tests, deployment verification waived.
- Targeted configuration tests passed after the Jackson API correction and again after diagnostic refinement. Full regression and distribution build passed before diagnostic refinement.
- Runtime diagnostic retest, final full regression rerun, Docker and production verification waived for closure. No production deployment is claimed.
- Owner approved closure on 2026-12-04. Reader revision f2ce706 (previous 42c865b); parent baseline 88cf3eb. See closure report for details. Resume 0059 Step 3.
