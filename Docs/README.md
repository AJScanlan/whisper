# Docs

The why and what of Whisper. Code, scripts, hooks and [CLAUDE.md](../CLAUDE.md) hold the how. This folder is the single source of truth (D-31). It was migrated from the original project doc on 16 December 2026; `git log -- Docs` holds its history (D-40).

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
| [ADR/](ADR/README.md) | Architecture decision records, with their index |
| [LANDSCAPE.md](LANDSCAPE.md) | Apple's on-device stack, small models, prior art, sources |
| [V2-EXPLORATION.md](V2-EXPLORATION.md) | What decentralisation means here; experiments E1–E3 |

## Conventions

- **IDs are stable.** Q, D, FR, NFR, SP, VR, A, T, E and ADR numbers are never reused, so commits, tests and PRs can cite them (`Refs: D-26, SP-1`).
- **Decisions change through [DECISIONS.md](DECISIONS.md).** A new row supersedes the old one, and the old row says so. When another doc disagrees with DECISIONS.md, the other doc is stale: fix it in the same PR.
- **Credence**: a percentage is the probability that a claim or recommendation survives contact with reality.
- **Evidence tier**: A = primary source (Apple docs, specs, code); B = reputable secondary (benchmarks, talks, maintainer posts); C = anecdote or inference.
- **Sources**: claims about the outside world link to a source, either where they appear or in [LANDSCAPE.md](LANDSCAPE.md#sources).
- **Diagrams are Mermaid**, so they diff and render on GitHub.

