# ADR-005: The Composable Architecture

- **Status**: Accepted
- **Date**: 2026-12-16
- **Decision log**: D-17
- **Credence**: Decided

## Context

The UI layer needs exhaustive, deterministic tests (principle 3) and a clear boundary with LedgerKit, which owns durable state.

## Decision

Use The Composable Architecture, latest 1.x with the `ComposableArchitecture2Deprecations` trait on ([PROCESS.md](../PROCESS.md#tooling-choices)). Reducers hold UI state only. Features read LedgerKit projections and send commands through one TCA dependency client.

## Alternatives

Plain SwiftUI with Observation: less ceremony, but no exhaustive `TestStore`. This was a weak lean; Alexander decided for TCA.

## Consequences

Exhaustive `TestStore` tests pin down the deterministic UI core. TCA 2.0 is a paid beta with no release date, so a migration is coming; the deprecations trait keeps it mechanical.

## Revisit if

TCA 2.0 ships with a migration that the trait doesn't make mechanical.
