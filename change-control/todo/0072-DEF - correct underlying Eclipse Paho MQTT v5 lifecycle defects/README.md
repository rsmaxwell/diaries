# 0072-DEF — Correct underlying Eclipse Paho MQTT v5 lifecycle defects

Status: TODO
Created: 2026-12-05
Priority: Medium
Origin: 0067-DEF, approved decision D09

## Background

0067 independently reproduced the MQTT v5 Paho 1.2.5 sender
shutdown NullPointerException (`ClientState.get:844`,
`CommsSender.run:130`) in R01 and a non-terminating connection
worker in `CommsReceiver.start:86` in R04 and R09. The latter
remained active after executor cancellation. The precise
internal interleavings remain inferred.

The 0067 source comparison found identical versions of
CommsSender, CommsReceiver, CommsCallback, ClientState and
ClientComms across v1.2.5, master and develop at the time
of investigation. MQTT v3 contains related lifecycle changes,
but these are not automatically safe or applicable to v5.

## Additional finding from 0067 implementation

The MQTT v5 1.2.5 `MqttAsyncClient.subscribe(MqttSubscription[], Object, MqttActionListener, IMqttMessageListener, MqttProperties)` overload threw `IndexOutOfBoundsException` during Reader manifest probing (lines 1276/1205). Bytecode inspection found an unconditional `getSubscriptionIdentifiers().get(0)` before the subsequent conditional; the supplied properties had an empty identifier list. The probe switched to a client-wide callback and plain subscription. Investigate this separately within 0072, including absent/empty/valid subscription identifiers and callback delivery. No Paho dependency or ACL change is implied. See 0067 evidence index and projection run 20261205-132311-799.

## Objective

Investigate and correct the underlying MQTT v5 worker lifecycle
defects, preferably through an official upstream correction.

## Requirements

- Review the 0067 investigation report and diagnostic evidence.
- Revalidate current upstream releases, branches, issues and
  pull requests; identify relevant v3 changes by commit.
- Design deterministic regression tests for premature disposal
  and early connection failure, including startup cancellation,
  reconnect, shutdown, interruption and worker ownership.
- Ensure no self-join, lock-order deadlock, unbounded wait or
  premature disposal is introduced.
- Test both executor-backed and independently created workers.
- Evaluate an upstream contribution before adopting a maintained
  fork; obtain explicit approval for any dependency change.
- Review compatibility with Diaries Responder, MQTT RPC and
  other identified consumers of the affected library.
- Preserve upstream licensing, provenance and reproducible
  dependency builds if a patched artifact is proposed.

## Dependencies

Coordinate with 0067 and its approved application-level containment.
This item is not a prerequisite for 0067 closure. Do not remove
the containment without separate evidence and review.

## Scope

Upstream repository: https://github.com/eclipse-paho/paho.mqtt.java

Investigation, library regression tests and candidate corrections.
Any upstream submission, fork maintenance, dependency adoption
or deployment requires separate review. No such action is
authorised by creating this record.
