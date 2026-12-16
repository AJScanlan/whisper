# ADR-008: No telemetry

- **Status**: Accepted
- **Date**: 2026-12-16
- **Decision log**: D-9
- **Credence**: 85%

## Context

Principle 1 makes the user the only principal, and SP-11 targets an App Store "Data Not Collected" label. The developer is in the threat model as a potential adversary (A9).

## Decision

No telemetry. MetricKit payloads stay on device; diagnostics leave only through a redacted, user-inspected export from Settings. No dependency may perform network I/O; every dependency earns an ADR and appears in the bill of materials.

## Alternatives

Opt-in privacy-preserving analytics: crash insight at the cost of a clean label and a trust argument.

## Consequences

Debugging relies on signposts, local MetricKit and user-sent diagnostics ([ARCHITECTURE.md](../ARCHITECTURE.md#observability-without-telemetry)). Before submission, confirm that Apple's opt-in crash sharing does not count against "Data Not Collected" (Q12).

## Revisit if

Crash data from beta testers proves impossible to get through user-initiated export.
