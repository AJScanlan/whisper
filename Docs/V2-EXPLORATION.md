# V2 exploration

## What v2 should mean

Read "decentralisation combined with edge AI" as a **user-owned edge**: the devices you own cooperate to run bigger models and share history, and nobody else can read either. That keeps v1's privacy promise while adding what an on-device v1 lacks: capability and continuity. Credence 80% that this framing survives the experiments below.

## Meanings of decentralisation

"Decentralised" hides five different projects. Only the first two keep the privacy goal without trusting a hardware vendor.

| Meaning | Problem it solves | Fits the privacy goal? | Maturity | Worth pursuing (credence) |
| --- | --- | --- | --- | --- |
| Personal inference mesh: the iPhone uses your Mac, or a Mac cluster, as a model node | Small context, small models | Yes: all the hardware is yours | High: [MLX distributed](https://developer.apple.com/videos/play/wwdc2026/233/), [exo](https://github.com/exo-explore/exo) and own-Mac apps exist | 80% |
| End-to-end encrypted sync of the event log across your devices | History on iPhone, iPad and Mac | Yes, if keys never leave your devices | Medium: [CloudKit encrypted fields](https://developer.apple.com/documentation/cloudkit/encrypting-user-data) ship; [local-first access control](https://www.inkandswitch.com/project/keyhive/) is pre-alpha | 75% |
| Verifiable remote compute: Apple PCC or a TEE service | Frontier-class capability on demand | Conditional: you trust hardware vendors and attestation | Medium-high and rising | 50% |
| Inference spread across strangers' devices | Pooled compute | No: peers see prompts unless TEEs or homomorphic encryption protect them, and neither is practical here | Low for private use | 5% |
| Federated learning or on-device personalisation | Better models from usage | Possible with differential privacy, but a large detour | Low for a solo developer | 10% |

Verifiable remote compute is not decentralisation, but it is the alternative people usually mean when they want more capability without giving up privacy, so it gets a study (E3).

## Experiments

Each spike states its hypothesis and the result that kills it before any code is written.

| ID | Hypothesis | Build | Measure | Kill if |
| --- | --- | --- | --- | --- |
| E1 Mac as model node | A paired Mac running a much larger MLX model gives clearly better answers at acceptable latency over local Wi-Fi | A `LanguageModel` conformance on the iPhone that forwards to your Mac, following [Apple's provider guide](https://developer.apple.com/videos/play/wwdc2026/339/); pairing through [Wi-Fi Aware](https://developer.apple.com/documentation/wifiaware) or the local network with mutually pinned keys; MLX or exo on the Mac | Time to first token and tokens/s over the LAN; quality delta on the eval suite; time to pair | No meaningful eval gain, or pairing takes more than a minute |
| E2 Event-log sync | Append-only per-device logs replicate without CRDT machinery, because conflicts arise only in projections | Replicate envelopes and ciphertext between two devices through CloudKit encrypted fields, then over a direct peer link; a TLA+ spec of convergence | Convergence under partitions in the model checker; bytes moved; recovery after key rotation | The spec finds unavoidable divergence, or sharing keys across devices needs a server |
| E3 Remote-trust study | PCC or a TEE service meets the [five PCC requirements](https://security.apple.com/blog/expanding-pcc) well enough to offer as an opt-in boost | A scored write-up of PCC, Tinfoil, Confer and Maple; a prototype behind per-request consent | Attestation you can verify, cost, latency, and what the provider still learns (IP address, timing) | Any option fails non-targetability or verifiable transparency |

E1 doubles as hands-on learning of `LanguageModelExecutor`; E2 is the natural home for LedgerKit's planned offline sync and a second TLA+ spec.

## What v1 must do now to keep v2 cheap

Each item costs little in v1 and a migration later.

1. Globally unique event IDs (UUIDv7) on every event, and a schema version on every row. LedgerKit 0.1.0 has both.
2. One writer per log until LedgerKit's v0.3 sync design adds device IDs, per-device sequence numbers and hybrid logical clock timestamps. Then a store migration can backfill them exactly, though it needs the conversation keys to read each timestamp (D-43), and ordering never depends on the wall clock (D-34, ADR-011).
3. A key ID on every payload, and a key hierarchy that can re-wrap the master key for another device. v1 keeps keys this-device-only; v2 must decide between iCloud Keychain sync and explicit device-to-device key exchange.
4. Conversation ID, sequence number and key ID readable without decryption, so a sync layer can route events without keys. Event IDs and timestamps are encrypted (D-43).
5. Inference only through `LanguageModel`, so a remote node is just another conformer.
6. Idempotent projections: applying the same event twice changes nothing.
7. No singletons holding conversation state; everything replays from the log.
8. The consent screen and privacy ledger built in v1, ready for v2's first outbound flow.
