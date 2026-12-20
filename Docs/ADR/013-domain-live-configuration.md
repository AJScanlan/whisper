# ADR-013: The app configures Domain with a store location and a model

- **Status**: Accepted
- **Date**: 2026-12-20
- **Decision log**: D-37
- **Credence**: 75%

## Context

Issue #13's live `ChatClient` needs a live `Conversations`, and the app can't build one yet. Its only initializer is internal and takes LedgerKit's `ConversationStore` and `GenerationDriving`. Domain imports LedgerKit with `internal import`, and CI enforces that, so no public signature can name either type. That wall is what keeps LedgerKit out of Feature modules (D-36, NFR-8).

Two things have to cross the boundary. The first is where the store lives: LedgerKit opens a store from its own `PersistenceConfiguration`, either a SQLite file or in memory. The second is which model answers: `GenerationDriver` takes `any LanguageModel` and a LedgerKit `ModelDescriptor` recording which model produced each reply. `LanguageModel` belongs to Foundation Models, not LedgerKit, and D-11 makes it the Domain–Inference witness.

The store's file also carries privacy claims. SP-2 requires complete file protection and exclusion from backups (T1), and ARCHITECTURE.md gives both to Storage. D-20's curated open model means the model can't stay fixed to the system model.

## Decision

Domain adds a public configuration that it owns. The configuration holds:

- a store location, either a file URL or in memory
- the model, as `any LanguageModel`
- a model identity (provider, model and an optional version), which Domain maps to `ModelDescriptor`

`Conversations` gets a public initializer that takes this configuration and builds the store and driver internally. Storage supplies the store's file URL, having created its directory under complete file protection and excluded it from backups. Inference supplies the model. WhisperApp wires the three at the composition root, which widens its import allowlist to Domain, Storage and Inference.

## Alternatives

- **Make Domain's LedgerKit import public and the existing initializer public.** It's the least code: the app builds the store and driver itself. Rejected because every module that imports Domain would see LedgerKit transitively. That undoes D-36, and the import check would need an exception.
- **A system-model-only factory, such as `Conversations.live(at:)`.** It's the smallest API, with no model witness in public. Rejected because D-20's open model would force a breaking change, and the D-11 test seam would exist only behind the internal initializer.
- **The app target or Domain picks the store path.** Either is simpler for M0. Rejected because SP-2's file protection and backup exclusion would live outside Storage and later move. And Domain would gain file-system policy.

## Consequences

The LedgerKit wall holds. Previews and app-level tests get an in-memory store without new API, and swapping in the open model is a different `LanguageModel` value, not a Domain change. Storage gets its first real code, and the place where LedgerKit 0.2's encryption hook and the conversation keys will plug in (ADR-003). The costs:

- Domain mirrors two small LedgerKit types, its persistence choice and its model descriptor. A field LedgerKit adds to either needs a matching change in Domain.
- WhisperApp now imports three non-feature modules. `ci.sh`'s allowlist widens to match, so only the composition root may import them.

## Revisit if

LedgerKit's encryption hook needs Storage to hand over more than a URL, such as a key provider that Domain would have to pass through. Or a second store per app appears, as in a per-profile split. Either changes what the configuration holds.
