# 0069-FEAT — Server-side session termination and fragment-lock cleanup

Status: TODO
Created: 2026-12-04
Origin: 0060-FEAT implementation review

## Background

0060 implements coordinated client-side sign-out and
session-wide fragment-lock cleanup.

An exceptionally delayed server-side lock acquisition
could nevertheless complete after client-side cleanup.
Abandoned browser sessions may also leave fragment locks.

## Objective

Provide a reliable server-side session termination mechanism
that prevents terminated sessions acquiring further locks
and safely releases their existing locks.

## Requirements

- Identify authenticated sessions independently.
- Coordinate session termination with lock acquisition.
- Prevent delayed requests recreating terminated-session locks.
- Release only locks belonging to the terminated session.
- Keep independent sessions, including those belonging to
  the same user, unaffected.
- Reconcile PostgreSQL and retained MQTT lock state.
- Define abandoned-session recovery and expiration behaviour.
- Make termination and cleanup idempotent.
- Provide concurrency and transaction integration tests.

## Dependencies

Build on 0060. Coordinate session identity and lifecycle
design with 0071.

## Scope

Primarily Diaries Responder, with corresponding Editor
integration where required.

Do not assume that the existing client-side lock registry
provides a complete inventory of server-side locks.
