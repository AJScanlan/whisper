# ADR-001: Inference through Foundation Models `LanguageModel`

- **Status**: Accepted
- **Date**: 2026-12-16
- **Decision log**: D-11
- **Credence**: 90%

## Context

Since WWDC26, one `LanguageModelSession` API drives Apple's system model, Private Cloud Compute, Core AI models and MLX models through the `LanguageModel` protocol ([LANDSCAPE.md](../LANDSCAPE.md#apple-platform-after-wwdc26)). Whisper needs the system model plus one curated open model (D-20), and v2 wants the user's own Mac as another backend (E1).

## Decision

All inference goes through the Foundation Models `LanguageModel` protocol and `LanguageModelSession`. There is no custom inference abstraction. The Domain–Inference witness is a test seam, not a backend abstraction.

## Alternatives

A custom protocol over llama.cpp or MLX: redundant since WWDC26, and a second API to maintain.

## Consequences

Every backend, including a future remote node on the user's Mac, is just another conformer. Tests use LedgerKit's `ScriptedLanguageModel`. The framework is going open source, so expect API movement; keeping the witness narrow limits churn.

## Revisit if

Apple's protocol cannot express something a shipped backend needs, or the open-source framework diverges from the SDK.
