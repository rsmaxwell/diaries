# 0071-FEAT — Server-side authentication token revocation

Status: TODO
Created: 2026-12-04
Origin: 0060-FEAT implementation review

## Background

0060 clears authentication credentials from the Editor
during explicit sign-out.

Previously issued JWTs are not immediately revoked on
the server and may remain usable until expiration.

## Objective

Provide server-enforced revocation of credentials belonging
to an explicitly terminated authenticated session.

## Requirements

- Review existing access and refresh token lifecycle.
- Define session-scoped revocation semantics.
- Reject revoked access and refresh credentials.
- Prevent late refresh requests restoring terminated sessions.
- Preserve independent authenticated sessions.
- Coordinate revocation with server-side lock cleanup.
- Define persistence, expiry, restart and failure behaviour.
- Avoid exposing credentials in logs or retained MQTT topics.
- Test concurrent requests, replay, revocation and refresh races.

## Dependencies

Build on 0060. Coordinate the session lifecycle architecture
with 0069.

## Scope

Diaries Responder authentication and corresponding Editor
integration.

The choice of revocation mechanism is deferred until design
review. Do not assume that signing-key rotation is an
appropriate mechanism for terminating an individual session.
