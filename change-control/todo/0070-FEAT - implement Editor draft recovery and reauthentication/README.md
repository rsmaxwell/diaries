# 0070-FEAT — Editor draft recovery and reauthentication

Status: TODO
Created: 2026-12-04
Origin: 0060-FEAT implementation review

## Background

0060 preserves editing buffers during recoverable sign-out
failures and protects against selected retained MQTT conflicts.

Unexpected component destruction, involuntary authentication
loss and externally initiated context changes can still
result in loss of unsaved content.

## Objective

Provide controlled recovery of unsaved Editor drafts and
allow reauthentication without unnecessary loss of edits.

## Requirements

- Preserve unsaved transcription, date and annual fragment edits.
- Associate drafts with their correct fragment or calendar year.
- Retain original version information for conflict detection.
- Support recovery following involuntary authentication loss.
- Prevent drafts being exposed to another authenticated user.
- Define secure draft storage, lifetime and deletion policy.
- Never automatically overwrite conflicting server content.
- Respect explicit Discard and successful sign-out decisions.
- Provide accessible recovery and conflict-resolution controls.
- Test navigation, component destruction and authentication
  recovery scenarios.

## Dependencies

Build on 0060. Coordinate with 0069 and 0071 where session
termination or authentication behaviour is relevant.

## Scope

Primarily Diaries Editor. Storage and recovery architecture
must be agreed before implementation.
