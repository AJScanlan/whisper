# Decisions

The ledger of every open question and every decision. Other docs cite these IDs; where they disagree with this file, this file wins and the other doc is stale. Decisions with real alternatives and consequences also get an ADR in [`ADR/`](ADR/README.md).

## Open questions

Ranked by how much the answer changes the plan. Each carries a working assumption, so nothing blocks while it is open. Answered questions stay listed, marked Answered, and are logged in the decision log.

| # | Question | Why it matters | Working assumption or answer | Status |
| --- | --- | --- | --- | --- |
| Q1 | Hours per week, and is there a target date? | Sets roadmap length and the spike-to-build ratio | 6–8 h/week. Working target: TestFlight beta before WWDC27 (June 2027) | Answered |
| Q2 | Open source, and which licence? | Verifiable privacy and reputation both need public code | Public, Apache-2.0. Created private; made public by the M0 gate after a docs review (D-29) | Answered |
| Q3 | Is LedgerKit the state layer, in its own repo? | Couples two roadmaps; decides where storage and sync live | Yes: Whisper is LedgerKit's reference app; separate repos | Answered |
| Q4 | Platforms and minimum OS? | iOS 27 is needed for `LanguageModel` and Core AI | iOS 27+, iPhone first, iPad compatible; Mac only as a v2 inference node | Answered |
| Q5 | Does "entirely on device" exclude iCloud Backup? | Without Advanced Data Protection, iCloud Backup is [not end-to-end encrypted](https://support.apple.com/guide/security/sec973254c5f) | Excluded from backups; encrypted export instead | Answered |
| Q6 | Does Private Cloud Compute count as on device? | PCC is attested but off-device, and since June 2026 also [runs on Google Cloud hardware](https://security.apple.com/blog/expanding-pcc) | No: excluded from v1, studied in v2 (E3) | Answered |
| Q7 | System model only, or bring-your-own models? | Drives model management, storage, licences and memory work | System model plus one curated open model ships in v1; 3+ open models benchmarked in M1 inside Labs only (D-20) | Answered |
| Q8 | Where do model files download from? | Every host learns who downloads which model | Apple-hosted Background Assets, gated by an M1 spike on a real device. Fallback: Hugging Face, disclosed before download and shown in the privacy ledger; never an own CDN (D-21) | Answered |
| Q9 | What ships in v1 beyond text chat? | Documents bring untrusted content and prompt injection | Text only is committed. Image input is a stretch goal, cut first; voice in v1.x; documents Won’t (D-22) | Answered |
| Q10 | The Composable Architecture, or plain SwiftUI with Observation? | The largest structural code decision | The Composable Architecture | Answered |
| Q11 | Block third-party keyboards? | Full-access keyboards can log text; blocking hurts some accessibility keyboards | Block by default. The opt-out lives in Settings, explains the risk and is recorded in the privacy ledger (D-23) | Answered |
| Q12 | Any telemetry, even opt-in? | Crash insight versus a clean "Data Not Collected" label | None; on-device MetricKit plus user-initiated diagnostic export (D-9). Before submission, confirm that Apple’s opt-in crash sharing does not count against “Data Not Collected” | Answered |
| Q13 | If it becomes viable, how would it earn money? | A revenue model that needs a server changes the architecture now | No revenue in v1. If ever: a one-time purchase verified on device with StoreKit; never data, ads or server-bound subscriptions (D-24) | Answered |
| Q14 | Rename now or later? | Collision risk grows with every public artifact, and the repo goes public by the M0 gate (D-29) | Codename is Whisper (D-30), so the repo carries the name; the brand is a display name chosen before the first external TestFlight build. Working brand: Whisper, until Alexander decides otherwise (2026-12-16). The final name is open: Undersong leads at 45%, pending trademark, App Store Connect and spoken-name checks ([NAMING.md](NAMING.md)) | Open |
| Q15 | Which codename do the repo and identifiers use? | The repo becomes the first public artifact once it goes public (D-25, D-29) | Whisper: repo AJScanlan/whisper; bundle ID, app group, keychain group and Swift packages use it. Supersedes Flytower (D-28) (D-30) | Answered |
| Q16 | Which devices are available for M1 and CI? | Sets NFR budgets and where evals run | One Apple Intelligence iPhone and one Apple Intelligence Mac (self-hosted eval runner). No iPhone without Apple Intelligence yet, so the open-model-only path is tested on the AI iPhone until one is added | Answered |

## Decision log

Newest first. Status is Proposed or Decided. IDs are never reused: a decision changes only through a new row that supersedes it, and the old row says so. The next ID is D-34; the next question is Q17.

| ID | Date | Decision | Status | Rationale |
| --- | --- | --- | --- | --- |
| D-33 | 2026-12-17 | Every `public` and `open` Swift declaration has a `///` doc comment. Protocol witnesses, overrides that add no behaviour, tests, conformance extensions and self-explanatory enum cases are exempt. A TODO cites the Q-id, D-id or issue that tracks it. The `write-docs` skill carries these conventions and the house style for all docs | Decided | Alexander's call. Module boundaries are where the contracts live (ARCHITECTURE.md), and Google's Swift style guide sets the same rule. Not a CI gate yet: swift-format's `AllPublicDeclarationsHaveDocumentation` can't exempt witnesses, so `doc_check.py swift` checks it on demand. Cost: a comment to keep current on every public API. Credence 80% |
| D-32 | 2026-12-16 | CI runs `scripts/ci.sh` on GitHub's hosted `xcode-27` runner, pinned to Xcode 27.0, on every PR and push to `main`. Every target compiles in Swift 6 mode with warnings as errors and `NonisolatedNonsendingByDefault` and `InferIsolatedConformances` on; Features, DesignSystem and the app default to `MainActor` isolation, every other module stays nonisolated | Decided | ADR-010. Alexander chose hosted over a self-hosted Mac. The pin keeps local and CI compilers identical; the isolation split keeps engine work off the main actor by default. Cost: macOS minutes count 10x while the repo is private. Credence 75% |
| D-31 | 2026-12-16 | `Docs/` in this repo is the single source of truth for the charter, requirements, architecture, threat model, process, roadmap and decisions. The Claude Doc is frozen at v0.6 with a pointer here | Decided | Supersedes D-6. Agents and CI read the repo, so a decision and the code that implements it can land in one PR. Two live copies would drift |
| D-30 | 2026-12-16 | Codename Whisper for the repo (AJScanlan/whisper), bundle ID, app group, keychain group and Swift packages | Decided | Alexander’s call. Supersedes D-28 and the neutral-codename part of D-25. Accepts the name collision on the repo once public; the brand (Q14) stays open. The bundle ID locks at the first App Store Connect upload but users never see it |
| D-29 | 2026-12-16 | AJScanlan/whisper is created private. It goes public, still Apache-2.0, after a review of the migrated docs, targeted by the M0 gate | Decided | Amends D-13. The first commits hold the threat model and open questions; making a repo public can’t be undone, but going public later is one switch. Alexander created it 2026-12-16 |
| D-28 | 2026-12-16 | Superseded by D-30. Codename Flytower for the repo, bundle ID, app group, keychain group and Swift packages | Decided | Q15; applies D-25. Continues LedgerKit’s theatre vocabulary (Understudy, Script, Cue); no AI, voice or privacy meaning |
| D-27 | 2026-12-16 | M0 grows to 5 weeks to ship LedgerKit 0.2 (SDK check, payload encryption hook with crypto-shredding, compaction event); M2 shrinks to 4 weeks; beta moves to 13 June 2027 | Decided | LedgerKit 0.1.0 stores payloads as plaintext with no encryption seam and has no compaction event. It already provides crash recovery and branching, which refunds M2 time. The work is learning goal L4 |
| D-26 | 2026-12-16 | Replace SQLCipher (ADR-003) with CryptoKit payload encryption inside LedgerKit, keyed per conversation; envelope metadata stays readable under complete file protection | Decided | Gives crypto-shredding directly, removes the forked GRDB manifest and likely eases export compliance. Cost: sequence numbers and timestamps stay readable. Credence 70% |
| D-25 | 2026-12-16 | Codename part superseded by D-30. Repo, bundle ID, app group, keychain group and Swift packages use a neutral codename from M0. The brand is a display name only, chosen before the first external TestFlight build | Decided | Q14 (timing only; the name stays open). The public repo is the first public artifact, so naming it Whisper puts the collision on record |
| D-24 | 2026-12-16 | No revenue in v1. If ever: a one-time purchase verified on device with StoreKit; never data, ads or server-bound subscriptions | Decided | Q13. Only the no-server constraint affects the architecture now |
| D-23 | 2026-12-16 | Block third-party keyboards by default; the opt-out lives in Settings, explains the risk and is recorded in the privacy ledger | Decided | Q11. The accessibility cost is real but narrow; Apple’s keyboard and dictation still work |
| D-22 | 2026-12-16 | v1 commits to text only. Image input is a stretch goal, cut first; voice in v1.x; documents Won’t | Decided | Q9; matches FR-10 (Could). Images split capability by backend and add an injection surface that needs evals |
| D-21 | 2026-12-16 | Models download from Apple-hosted Background Assets, gated by an M1 spike on a real device. Fallback: Hugging Face, disclosed before download and shown in the privacy ledger | Decided | Q8; ADR-006. Evidence of failed downloads is tier C; an own CDN means running a server. The spike also checks how App Privacy Report attributes system downloads. Credence 65% |
| D-20 | 2026-12-16 | v1 ships the system model plus one curated open model; 3+ open models are benchmarked in M1 inside Labs only | Decided | Q7. Each shipped model adds a licence review, hash pin, memory profile, eval baseline and download path. The open model is the only path on iOS 27 iPhones without Apple Intelligence. Credence 75% |
| D-19 | 2026-12-16 | Private Cloud Compute does not count as on device: excluded from v1, studied in v2 (E3) | Decided | Q6 |
| D-18 | 2026-12-16 | Licence: Apache-2.0 | Decided | Explicit patent grant; no App Store conflict for contributors |
| D-17 | 2026-12-16 | UI architecture: The Composable Architecture | Decided | Q10. Your call over my weak plain-SwiftUI lean. LedgerKit owns durable state; reducers own UI state only |
| D-16 | 2026-12-16 | iOS 27+, iPhone first, iPad compatible; Mac only as a v2 inference node | Decided | Q4; settles D-10 |
| D-15 | 2026-12-16 | Conversation store excluded from backups; encrypted export offered instead | Decided | Q5 |
| D-14 | 2026-12-16 | Whisper is LedgerKit's reference app, in a separate repo | Decided | Q3 |
| D-13 | 2026-12-16 | Repo is public, from the M0 gate (D-29) | Decided | Q2 |
| D-12 | 2026-12-16 | Time budget: 6–8 hours a week | Decided | Q1; confirms the roadmap assumption |
| D-11 | 2026-12-16 | Inference goes through the Foundation Models `LanguageModel` protocol; no custom inference abstraction | Decided | Apple ships conformers for the system model, PCC, Core AI and MLX. The Domain–Inference witness is a test seam, not a backend abstraction; it also limits churn as the framework goes open source. Credence 90% |
| D-10 | 2026-12-16 | Minimum OS is iOS 27 | Decided | Required for `LanguageModel` and Core AI; confirmed by D-16 |
| D-9 | 2026-12-16 | No telemetry. No dependency may perform network I/O; every dependency earns an ADR and appears in the bill of materials | Decided | Q12; principles 1 and 7. Reworded from “no third-party SDKs”, which TCA, GRDB/SQLCipher and MLX Swift LM already break. Credence 85% |
| D-8 | 2026-12-16 | Each conversation has its own key. Deletion shreds the key, deletes its derived rows (search index, title, summaries) with secure\_delete on, then compacts | Decided | Reconciles append-only events with deletion. Derived data sits under the master key, so shredding alone leaves it readable. Event envelopes survive as metadata: a residual risk unless compaction purges them. Credence 75%, matching ADR-004 |
| D-7 | 2026-12-16 | v2 "decentralisation" means a user-owned edge | Decided | Untrusted peers break the privacy goal. Its only v1 effect is the event envelope, already designed. Credence 80% |
| D-6 | 2026-12-16 | Superseded by D-31. Keep living docs: the project doc, plus ADRs in the repo | Decided | Your brief |
| D-5 | 2026-12-16 | v2 explores decentralisation combined with edge AI | Decided | Your brief |
| D-4 | 2026-12-16 | v1 keeps all data on device | Decided | Your brief |
| D-3 | 2026-12-16 | Treat Whisper as a production app from day one | Decided | Your brief |
| D-2 | 2026-12-16 | Learning is the primary goal; viability is secondary | Decided | Your brief |
| D-1 | 2026-12-16 | Working title "Whisper" | Decided | Your brief |
