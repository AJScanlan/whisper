# Process and structure

As of Dec 17, 2026

Whisper runs two loops with separate gates. **Building with AI** (agents write the code) is controlled by deterministic checks that pass or fail on every change. **Building an AI product** (the feature is stochastic) is controlled by evals, run on a Mac with Apple Intelligence on their own cadence. Work moves in one vertical slice per session, each with a definition of done an agent can execute, and the privacy rules are enforced as checks, not prose. Four parts of this document are decided: `Docs/` as the source of truth (D-31), the CI runner and compiler settings (D-32), the session retro (D-39), and when the agent privacy hook runs (D-40). The rest is proposed and has no D-id yet.

## Evidence

Tier 1 is measured, tier 2 is primary vendor documentation (authoritative on how, biased on whether), and tier 3 is field-tested practitioner opinion. Blog and social restatements are left out.

| Source | Tier | What it says | What Whisper takes |
| --- | --- | --- | --- |
| [METR RCT, Jul 2025](https://metr.org/blog/2025-07-10-early-2025-ai-experienced-os-dev-study/) | 1 | Experienced devs on their own repos were 19% slower with AI (95% CI +2% to +39%) while believing they were about 20% faster. | Felt speed is not evidence. Log estimate against actual per milestone. |
| [METR update, Feb 2026](https://metr.org/blog/2026-02-24-uplift-update/) | 1 | Late-2025 rerun: −18% time for returning devs (CI −38% to +9%), −4% for new devs. METR calls it very weak evidence, because of selection bias. | Credence about 70% of a real net speedup here, mostly on greenfield TCA code. |
| [DORA 2025](https://dora.dev/dora-report-2025/) | 1 (survey) | AI amplifies: throughput and instability both rise. Modular architecture, strong platforms and small batches predict benefit. | Small slices, modular targets, hard gates. |
| [Apple Evaluations](https://developer.apple.com/documentation/evaluations) and [WWDC26 session 298](https://developer.apple.com/videos/play/wwdc2026/298/) | 2 | First-party datasets, evaluators, model judges and tool-call checks, run through Swift Testing’s `.evaluates` trait, with an Xcode report that compares runs. | EvalSuite is built on it. No custom runner. |
| [Evaluating a Core AI model](https://developer.apple.com/documentation/evaluations/evaluating-a-core-ai-model) | 2 | A bundled model can run through the same `LanguageModelSession` as the system model, and the two can be compared in one report. | Inference can compare backends with one eval suite. |
| [Claude Code best practices](https://code.claude.com/docs/en/best-practices) | 2 | Give the agent a pass/fail check. Keep CLAUDE.md short. Rules with no exceptions go in hooks or deny rules. Tell reviewers to skip style. | The gates and the agent setup below. |
| [TCA 2.0 beta preview](https://www.pointfree.co/blog/posts/206-beta-preview-composablearchitecture-2-0) and [The Point-Free Way](https://www.pointfree.co/blog/posts/202-introducing-the-point-free-way) | 2 | TCA 2.0 is a paid beta with no release date. The `ComposableArchitecture2Deprecations` trait stages the migration. Point-Free ships agent skills for its libraries. | Stay on 1.x with the trait on, and install the skills. |
| [Hamel Husain and Shreya Shankar, AI Evals FAQ](https://hamel.dev/blog/posts/evals-faq/) | 3 | Error analysis before infrastructure. Binary pass/fail. One judge per failure mode, validated against human labels. Read at least 100 traces. | The eval method, adjusted for having no user traces. |
| [Kent Beck, Augmented Coding](https://kentbeck.com/summaries/augmented-coding-beyond-the-vibes/) | 3 | Tests are the agent’s leash. Watch for agents weakening or deleting tests. | You write or review the tests, and the agent implements. |
| [Simon Willison, Vibe engineering](https://simonwillison.net/2025/Oct/7/vibe-engineering/) | 3 | Agents amplify existing discipline: tests, CI, version control, review. | Discipline first, agents second. |
| [Thoughtworks Radar, Spec Kit](https://www.thoughtworks.com/en-au/radar/languages-and-frameworks/github-spec-kit) | 3 | Spec-driven tooling caused instruction bloat and verbose output. | Short specs and ADRs, no spec-driven development toolchain. |

**Where the sources conflict.** Trace-driven error analysis assumes access to real user conversations, which Whisper’s charter rules out. The eval corpus therefore comes from dogfooding, `SampleGenerator` expansion of hand-written seeds, and an opt-in conversation export for beta testers (see Open questions). “Evals in CI” also assumes hardware that hosted macOS runners probably lack: credence about 85% that they can’t run the on-device model, not yet verified.

## Workflow

At 6–8 hours a week there are 2–3 focused sessions, so the unit of work is one vertical slice per session. `Docs/` holds why and what; code, scripts, hooks and CLAUDE.md hold how. Both live in the repo because agents read the repo (D-31).

1. **Spec the slice.** Half a page in `Docs/specs/<milestone>/<slice>.md`: behaviour, acceptance checks and eval impact. If you can’t write the check, the slice isn’t ready.
2. **Record decisions.** Any slice that settles a design choice adds a short ADR in [`Docs/ADR/`](ADR/README.md), cross-referenced to its D-id in [DECISIONS.md](DECISIONS.md).
3. **Write the tests first.** Exhaustive `TestStore` tests for reducers, with dependencies stubbed through `swift-dependencies` and `ScriptedLanguageModel`. You write or review them.
4. **The agent implements** on a short-lived branch, against the slice spec, until the local gates pass.
5. **Review.** You review every diff that touches Storage, LedgerKit, key handling, ModelDelivery, NetworkEgress or entitlements. An agent reviewer checks everything else against the spec, told to skip style. Any change that weakens a test gets a human look.
6. **Merge to trunk** through a self-PR, so CI and review run every time.
7. **Run evals** when instructions, model, sampling or context-budget logic change, and before every milestone gate. Commit the summary so trends live in git.
8. **Retros.** A nontrivial session ends with `/retro` (D-39, ADR-015). It reviews that session from its transcript and challenges one practice where the evidence points at it. It logs findings to `retro-findings.md` in the agent's local memory, and rewrites the handoff note for the next session. A finding becomes a proposed change only when it repeats, or when it was costly and the fix is cheap. **Milestone retro, 15 minutes:** estimate against actual, the eval trend, and the findings log. A repeated mistake becomes a skill or a hook, not another CLAUDE.md line.

Eval method, adapted from the FAQ above: run error analysis on about 100 of your own transcripts first, then define one binary metric per failure mode. Use a model judge only where code can’t check, and validate it against about 30 of your own labels. Thresholds get tolerance bands, not exact values.

## Gates

Anything that must happen every time is a hook, a deny rule or a CI check. CLAUDE.md holds guidance only. The test layers themselves are in the [testing table in ARCHITECTURE.md](ARCHITECTURE.md#testing-and-verification-strategy); this table says how each gate is enforced today, and marks what is still planned. The agent hooks are listed in [CONTRIBUTING.md](../CONTRIBUTING.md#agent-hooks).

| Gate | Enforced by | Runs |
| --- | --- | --- |
| Build, swift-format, unit and property tests, zero warnings | `scripts/ci.sh`, run by the `CI` workflow and locally before a push. Planned: an agent stop hook that runs it before a session ends | Every change |
| Commit headers and PR titles follow Conventional Commits | `scripts/check-commit-msg.sh`, run by the `commit-msg` git hook and the `PR title` workflow | Every change |
| Networking only in NetworkEgress, no telemetry SDKs, no public log interpolation (VR-5, D-9, SP-3) | `scripts/check-privacy.sh`: an agent hook after every Edit, Write and Bash call, which scans the edited file or every Swift file the branch changes, and the `Privacy` workflow on every PR, which also self-tests the checker and the hook (D-40) | Every change |
| Module dependency rules from the Architecture table (NFR-8) | The SwiftPM target graph, SwiftPM's import check on package targets, and an import allowlist for WhisperApp, all in `scripts/ci.sh` (ADR-010) | Every change |
| Dependency allowlist: fail if `Package.resolved` gains an unapproved package (D-9) | `scripts/check-dependencies.sh` in `scripts/ci.sh`: every committed `Package.resolved` must equal `scripts/dependency-allowlist.txt`, the Xcode project may not add remote packages, and `swift build` resolves only from the committed file. `guard-files.sh` also asks before an agent edits either file | Every change |
| `PrivacyInfo.xcprivacy` and entitlements unchanged unless the PR says so | Planned CI diff check. Today `guard-files.sh` asks before an agent edits either file; neither file exists yet | Every change |
| Evaluations against stored baselines | EvalSuite test plan, run locally on the Mac | Per model or instruction change, per OS beta, per milestone gate |
| Device integration: memory, thermals, time to first token | XCTest metrics and Instruments on device | Per milestone |

The privacy checks are the highest-leverage gates. In a privacy-first app, the failure that matters is an agent quietly adding an analytics SDK or a network call, and prose rules don’t stop that.

## Repository layout

Whisper is a thin Xcode app plus one local Swift package with a target per module from the [Architecture table](ARCHITECTURE.md#modules-and-dependency-rules). This follows Point-Free’s [isowords](https://pointfree.co/blog/posts/57-a-tour-of-isowords) layout and Apple’s [local packages guidance](https://developer.apple.com/documentation/xcode/organizing-your-code-with-local-packages). The module graph is the dependency rule, so the build enforces it. The tree shows the repo as of M0; comments mark what is planned and when. Every module under `Sources/` is an empty placeholder until its first slice lands.

```
whisper/
├─ Whisper.xcworkspace        # the package folder plus the project, so the app scheme can run package tests (D-32)
├─ Whisper.xcodeproj          # WhisperApp target only, with a generated Info.plist; entitlements and PrivacyInfo join when needed
├─ WhisperApp/                # @main, scenes, composition root
├─ Package.swift              # every module below is a target here
├─ Sources/
│  ├─ ChatFeature/  LibraryFeature/  ModelsFeature/  SettingsFeature/
│  ├─ Domain/                 # commands, projections, context budgeter; witnesses for Inference and ModelDelivery
│  ├─ Inference/              # LanguageModelSession over FoundationModels, Core AI, MLX Swift LM
│  ├─ Storage/                # encrypted store and key hierarchy on LedgerKit
│  ├─ ModelDelivery/          # catalog, licences, Background Assets, hash checks
│  ├─ NetworkEgress/          # the only networking code
│  ├─ DesignSystem/
│  └─ Labs/                   # spikes behind flags; nothing in production imports it
├─ Tests/                     # DomainTests today; a test target per module as each gains code
├─ EvalSuite/                 # planned for M1: Evaluations + Swift Testing; datasets as JSON; own test plan, not in CI
├─ Docs/                      # charter, requirements, architecture, decisions; ADR/ and specs/ inside
├─ scripts/                   # ci.sh, check-commit-msg.sh, check-privacy.sh, and self-tests for it and its agent hook
├─ .githooks/                 # commit-msg, turned on per clone (CONTRIBUTING.md)
├─ .github/                   # CI, PR title and Privacy workflows; the PR template
├─ CLAUDE.md                  # about 40 lines: where things are, build and test, the non-negotiable rules
└─ .claude/                   # settings.json with hooks; the decision, slice, write-docs and retro skills. Point-Free's skills join with TCA
```

- **Heavy dependencies stay out of features.** Features see Inference and ModelDelivery only through Domain’s witnesses, so they never compile MLX, Core AI or GRDB. That keeps builds and previews fast, and fast narrow builds are what make agent loops cheap.
- **EvalSuite is separate** because it is slow, stochastic and needs the on-device model. It never blocks the every-change gates.
- **LedgerKit stays in its own repo**, pinned by version. While M0 absorbs LedgerKit 0.2 (D-27), use a local path dependency, then pin the tag at the M0 gate.

## Tooling choices

| Choice | Recommendation | Credence | Why |
| --- | --- | --- | --- |
| CI runner | GitHub-hosted `xcode-27`, pinned to the local Xcode; evals stay on a self-hosted Mac from M1 (D-32) | 75% | No machine to secure before the repo goes public. Hosted runners can't run the on-device model, so they get only the every-change gates. |
| Project generation | Plain SPM and Xcode, no Tuist | 75% | Tuist pays off at team scale and high module counts. Here it is one more tool for agents to get wrong. |
| TCA version | Latest 1.x with `ComposableArchitecture2Deprecations` on | 80% | 2.0 is a paid beta with no release date. The trait keeps the eventual migration mechanical. |
| Specs | Half-page slice specs and ADRs, no spec-driven tooling | 70% | Spec Kit-style ceremony is built for hand-offs between people, and it bloats agent instructions. |
| Eval harness | Apple Evaluations, run locally | 90% | It is first-party, integrated with Swift Testing and Xcode reports, and can compare backends. |
| Agent setup | Short CLAUDE.md, hooks for gates, Point-Free skills | 80% | Guidance lives in CLAUDE.md, rules live in hooks. |

## Open questions

- Should Whisper ship an opt-in “share this conversation” export for beta testers? Without it, the eval corpus is only your own usage and drifts toward it. Credence 80% that this ends up as the binding constraint on eval quality.
- Can hosted macOS CI runners run the on-device model? Assumed no, so verify it in M0.

## Sources

The sources are linked in the Evidence table above.
