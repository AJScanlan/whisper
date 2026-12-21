# Docs

The why and what of Whisper. Code, scripts, hooks and [CLAUDE.md](../CLAUDE.md) hold the how. This folder is the single source of truth (D-31). Version 0.19, migrated from the original project doc on 16 December 2026.

| File | What it holds |
| --- | --- |
| [CHARTER.md](CHARTER.md) | Vision, goals, non-goals, principles, success criteria |
| [ROADMAP.md](ROADMAP.md) | Milestones M0–M5, gates, cut list, post-beta spikes |
| [DECISIONS.md](DECISIONS.md) | Open questions (Q-ids) and the decision log (D-ids) |
| [REQUIREMENTS.md](REQUIREMENTS.md) | Functional (FR), non-functional (NFR), security and privacy (SP), verification (VR) |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Modules and dependency rules, event model, context strategy, testing, observability |
| [THREAT-MODEL.md](THREAT-MODEL.md) | Assets, adversaries (A), threats and mitigations (T), residual risks |
| [PROCESS.md](PROCESS.md) | How work moves: slices, gates, repo layout, tooling (proposed) |
| [specs/](specs/README.md) | Half-page slice specs, one per piece of work, by milestone |
| [ADR/](ADR/README.md) | Architecture decision records 001–016 |
| [LANDSCAPE.md](LANDSCAPE.md) | Apple's on-device stack, small models, prior art, sources |
| [V2-EXPLORATION.md](V2-EXPLORATION.md) | What decentralisation means here; experiments E1–E3 |

## Conventions

- **IDs are stable.** Q, D, FR, NFR, SP, VR, A, T, E and ADR numbers are never reused, so commits, tests and PRs can cite them (`Refs: D-26, SP-1`).
- **Decisions change through [DECISIONS.md](DECISIONS.md).** A new row supersedes the old one, and the old row says so. When another doc disagrees with DECISIONS.md, the other doc is stale: fix it in the same PR.
- **Credence**: a percentage is the probability that a claim or recommendation survives contact with reality.
- **Evidence tier**: A = primary source (Apple docs, specs, code); B = reputable secondary (benchmarks, talks, maintainer posts); C = anecdote or inference.
- **Sources**: claims about the outside world link to a source, either where they appear or in [LANDSCAPE.md](LANDSCAPE.md#sources).
- **Diagrams are Mermaid**, so they diff and render on GitHub.

## Changelog

| Date | Version | Change |
| --- | --- | --- |
| 2026-12-21 | 0.19 | Decided D-40 and accepted ADR-016: the agent privacy hook also runs after Bash calls, including failed ones, and scans every Swift file the branch changes. A hook self-test runs in the `Privacy` workflow. There is no pre-commit hook, and `scripts/ci.sh` is unchanged. PROCESS.md's Gates and CONTRIBUTING.md's Agent hooks describe it, and ARCHITECTURE.md's Key decisions lists it. |
| 2026-12-21 | 0.18 | Pre-public docs pass: deleted NAMING.md, whose shortlist won't be used (Q14 stays open with no candidate); corrected the M0 status in README.md, CLAUDE.md and CHARTER.md; replaced PROCESS.md's stale repo tree with a pointer to `Package.swift`; one answer for where evals run (Q16) in PROCESS.md and ARCHITECTURE.md. |
| 2026-12-21 | 0.17 | Decided D-39 and accepted ADR-015: a nontrivial session ends with the `/retro` skill, which logs findings locally and promotes them to a repo change only on repeat or high cost, and rewrites the next session's handoff note. PROCESS.md step 8 now covers session and milestone retros. |
| 2026-12-20 | 0.16 | Decided D-38 and accepted ADR-014: `scripts/ci.sh` runs package macros with `xcodebuild -skipMacroValidation`, relying on the dependency allowlist and pinned revisions instead of Xcode's per-macro trust prompt. ARCHITECTURE.md's Key decisions lists it. Added the `m0/chat-reducer-mirrors-snapshots` slice spec. |
| 2026-12-20 | 0.15 | Decided D-37 and accepted ADR-013: the app builds Domain's `Conversations` from a Domain-owned configuration (store location, `any LanguageModel`, model identity), with Storage supplying the store's URL and Inference the model. Updated ARCHITECTURE.md's WhisperApp and Storage rows, its diagram and Key decisions, and the part 1 spec's open question. |
| 2026-12-18 | 0.14 | Decided D-35 and D-36 and accepted ADR-012: each feature declares its own TCA client over a plain async Domain API, and Domain yields its own `Sendable` snapshots instead of LedgerKit types. ARCHITECTURE.md's TCA and LedgerKit boundary names both. |
| 2026-12-18 | 0.13 | Decided D-34 and accepted ADR-011. Corrected D-34's mechanism in DECISIONS.md, ADR-011, ARCHITECTURE.md and V2-EXPLORATION.md: the sync fields are backfilled by a store migration that adds envelope columns, not a payload upcaster. The decision is unchanged. |
| 2026-12-17 | 0.12 | Proposed D-34 and ADR-011: device IDs, per-device sequence numbers and HLC timestamps wait for LedgerKit's v0.3 sync design, and logs keep one writer until then. ARCHITECTURE.md, V2-EXPLORATION.md and ADR-002 updated to match; ARCHITECTURE.md no longer says LedgerKit lacks a schema version. |
| 2026-12-17 | 0.11 | ARCHITECTURE.md's event model now describes the log LedgerKit 0.1.0 writes, with its ten event kinds, and lists what is still planned: compaction, payload encryption, fuller provenance and v2 sync fields. |
| 2026-12-17 | 0.10 | Docs pass: corrected claims that had gone stale since M0 began. PROCESS.md's Gates table now says what enforces each gate today and marks the rest planned, its repo layout matches the repo, and its status names D-31 and D-32. Also fixed: CONTRIBUTING.md's list of guarded paths, the `m0/ci-green-skeleton` slice marked Done, CHARTER.md's M0 line, and ARCHITECTURE.md's witness sentence and missing ADR-010 row. |
| 2026-12-17 | 0.9 | Logged D-33: doc comments on every public Swift declaration, TODOs that cite a tracking ID, and the `write-docs` skill for documentation style. |
| 2026-12-16 | 0.8 | First code: the Swift 6 skeleton and hosted CI. Logged D-32 and ADR-010 (CI runner, Xcode pin, isolation defaults). Added the first slice spec, `m0/ci-green-skeleton`. |
| 2026-12-16 | 0.7 | Migrated from the Claude Doc into `Docs/`: one file per tab, the Charter split into CHARTER, ROADMAP and DECISIONS, ADRs 001–009 drafted from the Architecture table, diagrams redrawn in Mermaid. Logged D-29 (repo private first), D-30 (codename Whisper) and D-31 (repo is the source of truth). |
| 2026-12-16 | 0.6 | Roadmap drafted: M0–M5 with gates, cut list and post-beta spikes. LedgerKit 0.1.0 reviewed; M0 absorbs LedgerKit 0.2 and the beta moves to 13 June 2027 (D-27). Proposed D-26, CryptoKit payload encryption instead of SQLCipher. |
| 2026-12-16 | 0.5 | Closed Q7–Q13 and the timing half of Q14; decided D-7, D-8, D-9 and D-11; logged D-20 to D-25. Changed answers: one shipped open model (Q7), text-only commitment (Q9), D-9 reworded to allow vetted dependencies, D-8 deletion now covers derived data. Architecture, Requirements and Threat model updated to match. |
| 2026-12-16 | 0.4 | Naming round 2: brief narrowed to one word for private conversation with a trusted confidant. About 20 more names collision-checked; Undersong leads, Rúnwita is the wildcard. Added the confidant-framing note (SB 243) and the name-neutral identifier rule. |
| 2026-12-16 | 0.3 | Naming research: Naming tab added with a shortlist (Quiet Word, Cogar, Whisht) and the ruled-out names. Aside Chat added to the Landscape prior-art table. |
| 2026-12-16 | 0.2 | Answered Q1–Q6 and Q10: 6–8 h/week; public Apache-2.0 repo; Whisper as LedgerKit's reference app; backups excluded; iOS 27+, iPhone first; PCC out of v1; The Composable Architecture. Decision log and Architecture updated. |
| 2026-12-16 | 0.1 | Doc created. Research pass 1: Apple platform, prior art, v2 options, security baselines. Charter plus Landscape, Requirements, Architecture, Threat model and V2 tabs drafted. |
