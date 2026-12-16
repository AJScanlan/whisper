# ADR-006: Model delivery through Background Assets

- **Status**: Accepted
- **Date**: 2026-12-16
- **Decision log**: D-21
- **Credence**: 65%

## Context

Every download host learns who downloads which model (threat A6). App Review 4.2.3 requires disclosure before first-launch downloads (FR-3). Weights are treated as code and verified by hash (SP-7).

## Decision

Download the one curated open model through Apple-hosted Background Assets, gated by an M1 spike on a real device. Fallback: Hugging Face, disclosed before download and shown in the privacy ledger. Never an own CDN.

## Alternatives

Hugging Face as the primary host: it leaks IP address and model choice to a third party. An own CDN means running a server, which the charter rules out.

## Consequences

If Background Assets prove reliable, NetworkEgress ships empty and the app links no networking code (credence 60%). Apple learns which asset packs a device downloads: accepted for v1. The spike also checks how App Privacy Report attributes system downloads.

## Revisit if

The M1 spike fails; then the fallback is logged here and in DECISIONS.md. Evidence of failed downloads is tier C so far.
