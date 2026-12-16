# ADR-004: Deletion by crypto-shredding

- **Status**: Accepted
- **Date**: 2026-12-16
- **Decision log**: D-8
- **Credence**: 75%

## Context

Append-only events must still be deletable (P3, SP-12). Deleted content recovered from free pages or an old export is threat T2.

## Decision

Each conversation has its own key. Deleting it destroys the key, deletes its derived rows (search index, title, summaries) with `secure_delete` on, then compacts.

## Alternatives

Tombstones plus compaction alone: recoverable plaintext remains until compaction runs.

## Consequences

Retention settings (FR-11) and delete-all (SP-12) become cheap. Derived data sits under the master key, so shredding the conversation key alone is not enough: the derived rows must go too. Event envelopes survive as metadata unless compaction purges them; that residual risk is stated on the privacy page.

## Revisit if

A database dump after deletion shows readable content or derived data (the M2 gate checks this).
