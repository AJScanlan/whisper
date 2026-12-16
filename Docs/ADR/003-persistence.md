# ADR-003: CryptoKit payload encryption in LedgerKit's store

- **Status**: Accepted
- **Date**: 2026-12-16
- **Decision log**: D-26 (replaces SQLCipher)
- **Credence**: 60% (D-26 records 70% for the encryption choice)

## Context

Conversation payloads are the highest-sensitivity asset ([THREAT-MODEL.md](../THREAT-MODEL.md#assets)). SP-1 and SP-2 require per-conversation encryption, complete file protection and backup exclusion. LedgerKit 0.1.0 stored payloads as plaintext with no encryption seam (D-27).

## Decision

Use LedgerKit's SQLite store (GRDB) with CryptoKit AES-GCM payload encryption under per-conversation keys, through an encryption hook added in LedgerKit 0.2 during M0. Use complete file protection and secure delete. No SQLCipher.

## Alternatives

SQLCipher whole-database encryption: it hides envelope metadata too, but needs a forked GRDB manifest and does not shred per conversation. [GRDB 7.10 added SQLCipher through SPM](https://forums.swift.org/t/grdb-v7-10-0-android-linux-windows-and-sqlcipher-swiftpm/84754), still with a forked manifest.

## Consequences

Crypto-shredding falls out directly (ADR-004), and export compliance is likely easier. Envelope metadata (sequence numbers, timestamps) stays readable under file protection: a residual risk in the threat model. The search index must hold ciphertext or live under the same keys.

## Revisit if

The encryption hook cannot land in LedgerKit 0.2 within M0, or envelope metadata proves more revealing than the threat model assumes.
