# Landscape

As of Dec 16, 2026

## What it means for Whisper

On Apple platforms, inference plumbing is now a commodity: since WWDC26 one Swift API drives Apple's on-device model, Private Cloud Compute, Core AI models and MLX models. On-device chat apps are a crowded category. The open gaps are durable conversation state on 4K–8K contexts, privacy claims users can verify, and quality tracking across OS updates that silently change the system model.

## Apple platform after WWDC26

The `LanguageModel` protocol is the headline: one session API over every model. The catches are a small on-device context, no model pinning, and a per-app memory ceiling.

| Capability | What it gives Whisper | Limit or catch | Tier |
| --- | --- | --- | --- |
| [`LanguageModel` protocol](https://developer.apple.com/videos/play/wwdc2026/339/) (iOS 27) | One `LanguageModelSession` API for the system model, PCC, Core AI, MLX and partner models | The framework is going open source; expect API movement | A primary |
| [System model](https://developer.apple.com/videos/play/wwdc2026/241/) | Rebuilt for iOS 27: better instruction following and tool calling, image input | [Apple engineers](https://developer.apple.com/forums/thread/833642) say 4,096 tokens shared by input and output; a WWDC26 sample prints 8,192. Read `contextSize` at runtime | Conflicting |
| [No model pinning](https://developer.apple.com/documentation/updates/foundationmodels) | Nothing; this is a risk | The model changes with OS updates; Apple recommends evaluations to catch regressions | A primary |
| [Private Cloud Compute model](https://developer.apple.com/videos/play/wwdc2026/241/) | Much bigger model, 32K context, reasoning levels | Off device; needs an entitlement; free under 2 million first-time downloads (one Apple page adds Small Business Program enrolment); daily per-user limits | A primary |
| [Dynamic Profiles](https://developer.apple.com/videos/play/wwdc2026/241/) | Swap model, tools and instructions inside one continuous session | A profile switch can move history to another model; the app must police that boundary | A primary |
| [Evaluations framework](https://developer.apple.com/videos/play/wwdc2026/298/) | Metrics, graders and aggregate statistics for probabilistic features | New in 2026; maturity unknown | A primary |
| [Core AI](https://developer.apple.com/videos/play/wwdc2026/324/) | Successor to Core ML for generative models; ahead-of-time compilation; shared model cache | iOS 27+; [first load is slow](https://infoq.com/news/2026/06/apple-core-ai-wwdc) until cached; [coreai-models](https://github.com/apple/coreai-models) ships `.aimodel` exports | A primary |
| [MLX Swift LM](https://github.com/ml-explore/mlx-swift-lm) | `MLXLanguageModel` runs Hugging Face MLX models through the same session API | You own licences and integrity of third-party weights | A primary |
| [Custom adapters](https://developer.apple.com/forums/thread/831314) | Nothing | Discontinued as of OS 27 | A primary |
| [Apple-hosted Background Assets](https://developer.apple.com/help/app-store-connect/manage-asset-packs/overview-of-apple-hosted-asset-packs) | System-managed model downloads and updates, [up to 200 GB per app](https://developer.apple.com/forums/thread/855058), shipped without an app build | iOS 26+; [forum reports](https://developer.apple.com/forums/thread/845723) of managed downloads failing in production | C anecdote |
| [Increased memory limit](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.kernel.increased-memory-limit) | Higher per-app memory ceiling on some devices | [Measured](https://developer.apple.com/forums/thread/834805) at about 6 GB per app even on 12 GB iPhones | C anecdote |
| [Wi-Fi Aware](https://developer.apple.com/documentation/wifiaware) (iOS 26) | Paired, encrypted peer-to-peer links with no network | v2 only | A primary |
| [CloudKit encrypted fields](https://developer.apple.com/documentation/cloudkit/encrypting-user-data) | Field values encrypted with keys held in iCloud Keychain | v2 only; assets and records without encrypted fields follow the account's protection level | A primary |
| [App Privacy Report](https://developer.apple.com/documentation/network/inspecting-app-activity-data) | Users see every domain an app contacted in the last 7 days | Strong, user-visible evidence for a "no network" claim | A primary |

## Small open models that fit an iPhone

At 4-bit, open models up to about 9B now fit an iPhone, but rankings flip with the time budget. In [Artificial Analysis's August 2026 benchmark](https://artificialanalysis.ai/articles/mobile-phone-intelligence-inference) on an iPhone 17 Pro, the smartest models were not the most useful within 60 seconds. Pick by usable output per second on your devices, not by leaderboard rank.

| Model | Released | Licence | Why it is on the list | Tier |
| --- | --- | --- | --- | --- |
| Apple system model (\~3B) | Ships with the OS | Apple terms | Zero download and zero storage; changes with each OS release | A primary |
| LFM2.5 family (Liquid AI) | 2026 | Verify before shipping | LFM2.5-8B-A1B led the 60-second usable-output ranking (47); LFM2.5-2.6B answered a 1,024-token prompt with 256 tokens in 8.0 s using 2.3 GB | B secondary |
| [Gemma 4 E2B / E4B](https://tech-insider.org/gemma-4-vs-phi-4-mini-vs-qwen3-5-2026/) (Google) | April 2026 | Reported as Apache 2.0; verify | Multimodal edge models; E4B scored 44 in the 60-second ranking | C anecdote |
| Qwen3.5 0.8B–9B (Alibaba) | Feb–Mar 2026 | Apache 2.0 | Most complete small lineup; 9B reasoning scored 61 on intelligence but used 6.9 GB and managed only 14 in 60 seconds | B secondary |
| Nanbeige4.2-3B | 2026 | Verify before shipping | Tied top intelligence (63) but ran at about 14 tokens/s, scoring 18 in 60 seconds | B secondary |
| [MiniCPM5-2B](https://tech-insider.org/ca/?p=1864) (OpenBMB) | September 2026 | Apache 2.0 | Vendor claims the best open model under 4B on the Artificial Analysis index | C anecdote |

The benchmark ran llama.cpp builds at 4-bit or below; MLX and Core AI numbers will differ. Milestone M1 measures the shortlist on your own devices.

## Prior-art iOS apps

Running open models locally is table stakes: the App Store already has at least ten apps doing it. Most listings assert privacy rather than prove it, and treat a conversation as a flat list of messages.

| App | Runtime | Open source | What to learn |
| --- | --- | --- | --- |
| [Aside Chat](https://apps.apple.com/app/id6771574702) | Apple's system model, iOS 26+ | No; $9.99 | The closest concept to Whisper: no account, no telemetry, "zero outbound network requests", and an invitation to verify with a packet sniffer |
| [Locally AI](https://apps.apple.com/app/id6741426692) | MLX plus Apple's system model | No | Polished model picker; no login and no data collection; adds new model families fast |
| [Private LLM](https://apps.apple.com/app/id6448106860) | Native C++ and Metal, OmniQuant quantisation | No; paid | Custom quantisation as the differentiator; reviewers report Shortcuts glitches |
| [fullmoon](https://apps.apple.com/app/fullmoon-local-intelligence/id6727014156) | MLX Swift | Yes (MIT) | Minimal SwiftUI reference for MLX chat |
| [LLM Farm](https://github.com/guinmoon/LLMFarm) | llama.cpp | Yes | Exposes sampling parameters and prompt templates for many model families |
| [Off Grid](https://dev.to/alichherawalla/how-to-run-gemma-4-on-your-iphone-in-2026-completely-offline-no-subscription-i98) | llama.cpp (GGUF) on Metal | Yes | Cross-platform; a KV-cache quantisation setting trades quality for speed |
| [MyLLM](https://apps.apple.com/app/id6760704297) | llama.cpp on Metal | Companion app and pairing protocol (Apache-2.0) | Pairs with your own Mac or PC by QR code: direct prior art for v2 |
| [AI Chat: Local LLM](https://apps.apple.com/app/id6756705802) | llama.cpp and MLX | No | Shows what would be sent, and where, before any connection, then asks: a consent pattern to copy |
| [MLX Studio](https://apps.apple.com/app/id6757399038) | MLX plus Apple Intelligence | No | Switches between the system model and MLX models in one app |
| [Chapper](https://apps.apple.com/app/chapper/id6760984679), [Enchanted](https://apps.apple.com/app/enchanted-llm/id6474268307) | Clients for LM Studio, Ollama and similar servers | Not checked | The "server you own" pattern, with no on-device inference |

## Privacy-first cloud AI and confidential compute

Cloud privacy has converged on one recipe: open-source server code, reproducible builds, hardware attestation and keys that never leave the client. That recipe is the template for any v2 remote compute, and the bar for v1's own claims.

| Service | Approach | Trust you still extend | Lesson for Whisper |
| --- | --- | --- | --- |
| [Confer](https://techcrunch.com/2026/01/18/moxie-marlinspike-has-a-privacy-conscious-alternative-to-chatgpt) (Moxie Marlinspike, Dec 2025) | Client-side encryption, passkey-held keys, inference inside trusted execution environments | The TEE hardware vendor and its attestation chain | Signal-grade UX can carry end-to-end encryption into AI chat |
| [Maple Research](https://apps.apple.com/app/id6743764835) (OpenSecret) | Enclaves, open-source server code, [reproducible builds and attestation](https://www.tftc.io/maple-ai-private-encrypted-ai-secure-enclaves-bitcoin); [raised $5.3M](https://techcrunch.com/2026/11/24/maple-raises-5.3m-to-build-ai-products-that-protect-your-data-even-from-itself/) in Nov 2026 | Enclave vendor; that the published code is what runs | Encrypted multi-device sync is a headline feature, not an extra |
| [Tinfoil](https://apps.apple.com/app/id6745201750) | Open-source inference inside NVIDIA confidential-computing enclaves; the app verifies the enclave | NVIDIA's confidential computing and attestation | Put the verification result in the UI where users see it |
| [Apple Private Cloud Compute](https://security.apple.com/blog/private-cloud-compute/) | Stateless compute, enforceable guarantees, no privileged runtime access, non-targetability, verifiable transparency | Apple; since June 2026 also [Google Cloud, NVIDIA and Intel hardware](https://security.apple.com/blog/expanding-pcc) for some workloads, with full protections phased in over the 2026 preview | The five requirements make a ready-made rubric for judging any remote option |

## Distributed inference and local-first sync

Running bigger models on hardware you own is solved on the Mac side. Syncing private state between devices without trusting a server is still close to research.

| Project | What it does | Maturity | Relevance to Whisper |
| --- | --- | --- | --- |
| [MLX distributed](https://developer.apple.com/videos/play/wwdc2026/233/) with JACCL | Tensor and pipeline parallelism across Macs over [RDMA on Thunderbolt 5](https://machinelearning.apple.com/research/mlx-distributed-inference) (macOS 26.2+) | Shipping, Apple-supported | A Mac or Mac cluster as the "big model" node in v2 |
| [exo](https://github.com/exo-explore/exo) | Peer-to-peer cluster of your own devices on MLX, with an OpenAI-compatible API | Active, experimental | Off-the-shelf node software for experiment E1 |
| [Local-first software](https://www.inkandswitch.com/local-first-software/) and [Keyhive](https://www.inkandswitch.com/project/keyhive/) (Ink & Switch) | Local-first ideals; capability-based access control and end-to-end encrypted sync for local-first data | Keyhive and Beelay are pre-alpha, open source | Design reference for experiment E2; too early to depend on |
| [Wi-Fi Aware](https://developer.apple.com/documentation/wifiaware) with the Network framework | Paired, encrypted peer-to-peer links on iOS 26+ | Shipping | Transport for E1 and E2 with no server at all |
| [CloudKit encrypted fields](https://developer.apple.com/documentation/cloudkit/encrypting-user-data) | Apple stores ciphertext; keys live in iCloud Keychain | Shipping | The pragmatic transport for E2 |

## Learnings and opportunities

The prior art says where not to compete and where the gaps are.

1. **Don't compete on "runs locally".** It is table stakes. Compete on durable state, verifiability and honesty about quality.
2. **Make privacy machine-checkable.** Publish an egress test, a dependency bill of materials and App Privacy Report evidence. Local apps mostly assert privacy; confidential-compute services already attest it. Credence 70% that this is Whisper's most defensible difference.
3. **Treat context as the core engineering problem.** With 4K–8K tokens on the system model, summarisation, windowing and retrieval are the product. Durable state outside the session is exactly LedgerKit's niche.
4. **Ship evaluations as a public artifact.** Apple changes the system model with OS updates and offers no pinning. A rerunnable public eval suite is both a safety net and a reputation asset in verification.
5. **Choose models by usable output within a time budget.** A 60-second budget reorders the leaderboard; measure your shortlist on your own devices in M1.
6. **Copy the consent pattern from AI Chat: Local LLM.** Before any connection, show what would leave the device, where it goes and why. It becomes the pattern for v2 experiments E1 and E3.
7. **Pairing with your own Mac already exists** (MyLLM, Chapper). In v2, differentiate on the security of pairing and on sync, not on the feature existing.

## Sources

Apple primary sources:

- [What's new in the Foundation Models framework (WWDC26)](https://developer.apple.com/videos/play/wwdc2026/241/)
- [Bring an LLM provider to the Foundation Models framework (WWDC26)](https://developer.apple.com/videos/play/wwdc2026/339/)
- [Meet the Evaluations framework (WWDC26)](https://developer.apple.com/videos/play/wwdc2026/298/)
- [Meet Core AI (WWDC26)](https://developer.apple.com/videos/play/wwdc2026/324/)
- [Explore distributed inference and training with MLX (WWDC26)](https://developer.apple.com/videos/play/wwdc2026/233/)
- [Foundation Models updates](https://developer.apple.com/documentation/updates/foundationmodels)
- [Forum: on-device model capabilities, limits and versioning](https://developer.apple.com/forums/thread/833642)
- [Forum: adapters not supported as of OS 27](https://developer.apple.com/forums/thread/831314)
- [Private Cloud Compute](https://security.apple.com/blog/private-cloud-compute/) and [Expanding Private Cloud Compute](https://security.apple.com/blog/expanding-pcc)
- [Apple Platform Security: Advanced Data Protection](https://support.apple.com/guide/security/sec973254c5f)

Third-party:

- [Artificial Analysis: mobile phone intelligence and inference](https://artificialanalysis.ai/articles/mobile-phone-intelligence-inference)
- [InfoQ: Apple launches Core AI](https://infoq.com/news/2026/06/apple-core-ai-wwdc)
- [Simon Willison: the lethal trifecta](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/)
- [Ink & Switch: Keyhive](https://www.inkandswitch.com/project/keyhive/)
- App Store listings and repositories are linked in the tables above.
