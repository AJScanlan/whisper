# Charter

What Whisper is for, what it refuses to do, and how conflicts between goals are settled. Changes go through [DECISIONS.md](DECISIONS.md).

## TL;DR

Whisper is a learning project built like a production app: an iPhone chat app for on-device models, where the user is the only party that can read a conversation.

- **Bet**: Apple's WWDC26 stack (the `LanguageModel` protocol, Core AI and MLX conformers) has commoditised on-device inference plumbing. The under-served problems are durable conversation state, verifiable privacy and honest quality measurement, so Whisper competes there (credence 75%).
- **Strategy**: Whisper is LedgerKit's reference app. Inference goes through the Foundation Models `LanguageModel` protocol, not a custom abstraction.
- **v1**: on device only. No accounts, no telemetry, no tools that talk to the network. Every privacy claim ships with a check anyone can run.
- **v2**: read "decentralisation" as a **user-owned edge**: your own Mac as an inference node, plus end-to-end encrypted sync of the event log between your devices. Inference on strangers' hardware is out because it breaks the privacy goal.
- **Top risks**: scope creep, Apple's system model changing with every OS release with no version pinning, and 4K–8K context windows.
- **Now**: milestone M0 ([ROADMAP.md](ROADMAP.md)). The repo (private until the M0 gate), CI and ADRs 001–009 are in place. Still to come: the TCA and LedgerKit skeleton, LedgerKit 0.2 and a threat model review.

## Vision and framing

**Vision**: a private thinking space on your phone. Nobody but the user can read the conversation, its metadata or the model's output.

Who it is for, in priority order:

1. **You, as the learner.** The primary customer. Whisper exists to build depth in edge AI, verification and privacy engineering.
2. **Privacy-conscious iPhone users** who want an assistant for sensitive topics (health, legal, money, relationships) and accept small-model quality in exchange.
3. **iOS engineers** reading the code as a reference for on-device AI, event sourcing and verifiable privacy, if the repo is public.

Pushback on the framing:

- **"On device" is a means, not the goal.** Local data still leaks through iCloud Backup, third-party keyboards, app-switcher snapshots, logs, Spotlight, notifications and model downloads. The goal is "no party but the user can read it"; on-device is v1's strategy for it.
- **Privacy, security and on-device AI are three different properties.** They sometimes conflict. Blocking third-party keyboards helps privacy but hurts people who rely on accessibility keyboards. The principles below rank them.
- **"Decentralisation" is underspecified.** It can mean more compute, multi-device sync, verifiable remote trust or peer networks. Only the first two fit the privacy goal without trusting hardware vendors. [V2-EXPLORATION.md](V2-EXPLORATION.md) splits them.
- **A generic local chat app has close to zero commercial viability.** The App Store already has more than ten (see [LANDSCAPE.md](LANDSCAPE.md#prior-art-ios-apps)). Any viability comes from verifiable privacy and auditable state, or as a reputation asset. Credence 85% that the reputational return beats any commercial return.
- **"Whisper" is a weak name.** It collides with OpenAI's Whisper speech model, ubiquitous in iOS work through [WhisperKit](https://github.com/argmaxinc/WhisperKit). It also matches the secret-sharing app Whisper, which [exposed about 900 million records in 2020](https://www.theregister.com/2020/03/11/secret_sharing_app_whisper_shared_secrets_in_exposed_database/). Fine as a working title; rename before any public build.

## Goals

Learning comes first; the product goals keep the learning honest. Each learning goal names the artifact that proves it happened.

**Learning goals, ranked**

| # | Goal | Why it matters | Proof artifact |
| --- | --- | --- | --- |
| L1 | Edge AI on Apple silicon: Foundation Models (`LanguageModel`, Dynamic Profiles, tools, guided generation), Core AI, MLX Swift | Inference cost and quality on a phone is the core edge-AI skill | Measured comparison of 3+ on-device models on your devices: latency, memory, thermals, quality |
| L2 | Verifying probabilistic output: evaluations, deterministic test doubles, formal specs | Applies "deterministic verification over probabilistic judgement" to a real app | Public eval suite rerun on every iOS release; TLA+ spec of the conversation state machine |
| L3 | Privacy and security engineering: STRIDE and LINDDUN threat modelling, OWASP MASVS, CryptoKit | "Production from day one" needs a real threat model | [THREAT-MODEL.md](THREAT-MODEL.md); MASVS self-assessment with evidence |
| L4 | Event-sourced, local-first architecture | Puts LedgerKit under real UI and lifecycle pressure | LedgerKit issues and fixes that came from Whisper |
| L5 | Production iOS craft: The Composable Architecture, Swift 6 strict concurrency, modular packages, CI, release engineering, accessibility | Keeps the app shippable | TestFlight builds from CI; accessibility audit |
| L6 | (v2) Distributed systems: peer-to-peer transport, pairing, end-to-end encrypted sync | The v2 track | Spike reports, each ending in a go or no-go |

**Product goals for v1**

- **P1**: hold a useful multi-turn conversation with an on-device model, fully offline after model install.
- **P2**: every privacy claim is checkable by a user or reviewer: a test, a build gate or visible evidence.
- **P3**: history is durable, exportable and deletable, and every message records which model and settings produced it.
- **P4**: honest capability: the UI never implies cloud-level quality from a small model.

## Non-goals

Non-goals bind as hard as goals: each removes a class of work or risk. Change one only through the decision log.

**v1**

- No accounts, servers, analytics, ads or third-party SDKs that phone home.
- No cloud inference of any kind, Apple's Private Cloud Compute included ([Q6](DECISIONS.md#open-questions)).
- No tools that communicate externally: no web fetch, email or URL opening. This breaks the [lethal trifecta](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/) of private data, untrusted content and an exfiltration channel by design.
- No multi-device sync; that is v2.
- No arbitrary model browsing from Hugging Face. A curated shortlist only, for supply-chain and licence reasons.
- No fine-tuning or adapters. Apple [no longer supports custom adapters](https://developer.apple.com/forums/thread/831314) for the system model as of OS 27.
- No Android, web or Windows builds.
- No jailbreak detection or anti-tamper. The user owns the device and is not the adversary.
- No companion or persona features.
- No monetisation.

**v2**

- No inference on hardware the user neither owns nor can attest.
- No blockchain or token-incentivised networks.
- No sharing conversations with other people unless it falls out of sync for free.

## Principles

When two goals conflict, the higher principle wins.

1. **The user is the only principal.** No conversation content or metadata leaves the device without an explicit, per-flow user action.
2. **Verifiable beats trustworthy.** A privacy or security claim without an automated check, a build gate or user-visible evidence does not ship.
3. **Deterministic core, probabilistic edge.** The model is an untrusted, nondeterministic dependency behind a protocol. Everything else is deterministic and unit-tested; evaluations measure the edge.
4. **Events are the source of truth.** History is append-only through LedgerKit; screens are projections. Deleting a conversation destroys its key (crypto-shredding), then compaction removes the ciphertext.
5. **Make illegal states unrepresentable.** Enums for state, typed errors, protocol witnesses over ceremonial dependency injection.
6. **Honest about capability.** Show which model answered and what it cannot do.
7. **Apple frameworks first; every dependency earns an ADR.** Fewer dependencies mean a smaller supply-chain surface.
8. **Production on the main path, spikes in quarantine.** Experiments live in a Labs module behind flags, then get deleted or promoted through review.
9. **Degrade visibly.** Apple Intelligence off, low memory, thermal pressure and a missing model each get a designed state, never a silent failure.

## Success criteria

v1 is done when every row below has evidence attached. Numeric budgets are placeholders until milestone M1 measures real devices.

| Area | Criterion | Evidence |
| --- | --- | --- |
| Function | Chat works with the system model and at least one Core AI or MLX model through the same session code | UI tests with a scripted model; device test log |
| Privacy | The app opens zero network connections after model install | CI egress test; App Privacy Report on a clean device |
| Privacy | Conversation store is encrypted at rest and excluded from backups | Automated tests on file attributes and key accessibility |
| Security | MASVS STORAGE, CRYPTO, PLATFORM, CODE and PRIVACY controls self-assessed | Checklist with a test link per control |
| Quality | 100+ eval cases per core task, with baselines per model and OS version | Evaluations framework reports from CI |
| Performance | First token within budget on the oldest supported iPhone; no memory kills in a 30-minute soak | Instruments traces; MetricKit reports |
| Accessibility | VoiceOver, the largest Dynamic Type sizes and Reduce Motion all work | Audit checklist |
| Learning | 6+ ADRs, 3+ published write-ups, LedgerKit issues filed from real use | Links |
