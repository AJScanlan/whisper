# ADR-009: Minimum OS iOS 27

- **Status**: Accepted
- **Date**: 2026-12-16
- **Decision log**: D-10, D-16
- **Credence**: 85%

## Context

The `LanguageModel` protocol and Core AI need iOS 27 (ADR-001).

## Decision

Deploy to iOS 27 and later, iPhone first and iPad compatible. Mac only as a v2 inference node.

## Alternatives

iOS 26 with a custom abstraction for open models: wider reach, but it rebuilds what ADR-001 avoids.

## Consequences

Excludes iPhones that can't run iOS 27. On iOS 27 iPhones without Apple Intelligence, the open model is the only path (D-20).

## Revisit if

Adoption data at the M5 beta shows the iOS 27 floor excludes most of the intended users.
