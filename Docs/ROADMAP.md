# Roadmap

Six gated milestones take v1 to an external TestFlight beta by 13 June 2027: 23 working weeks from 4 January at 6–8 hours a week, about 160 hours. M0 includes the LedgerKit 0.2 work Whisper needs (D-27), so the beta lands in or just after WWDC27 week (expected early June, not yet announced); credence 45% that it holds. The cut list protects the date; scope goes before the date moves. Each gate is checked, not felt.

```mermaid
gantt
    title Whisper v1: six gates to an external beta
    dateFormat YYYY-MM-DD
    axisFormat %d %b
    section Build
    M0 Foundations and LedgerKit 0.2 :m0, 2027-01-04, 2027-02-07
    M1 Measure                      :m1, after m0, 2027-02-28
    M2 Core chat                    :m2, after m1, 2027-03-28
    M3 Models and privacy           :m3, after m2, 2027-04-25
    M4 Quality                      :m4, after m3, 2027-05-23
    M5 Beta                         :m5, after m4, 2027-06-13
    section Gates
    M0 gate :milestone, 2027-02-07, 0d
    M1 gate :milestone, 2027-02-28, 0d
    M2 gate :milestone, 2027-03-28, 0d
    M3 gate :milestone, 2027-04-25, 0d
    M4 gate :milestone, 2027-05-23, 0d
    External TestFlight :milestone, 2027-06-13, 0d
```

The re-plan waits for WWDC27, so its start date and everything after it (see [After the beta](#after-the-beta)) move with Apple’s announcement.

## Milestones and gates

A gate passes only when every item in its cell has evidence linked. A missed gate triggers the cut list, not a quiet extension.

| Milestone | Weeks | Delivers | Gate (checked) | Gate date |
| --- | --- | --- | --- | --- |
| M0 Foundations and LedgerKit 0.2 | 1–5 | Repo AJScanlan/whisper (D-30), Apache-2.0, created private and public by the gate after a docs review (D-29); CI with Swift 6 strict concurrency and zero warnings; module dependency rule and networking-import check (NFR-8, VR-5); TCA + LedgerKit skeleton with Understudy’s `ScriptedLanguageModel`; ADRs 001–009 merged; threat model reviewed. LedgerKit 0.2: verified against the current SDK; payload encryption hook with per-conversation keys and crypto-shredding; compaction event; a file-protection option so the store opens under complete protection (D-42) | CI green on every commit; a test sends a message through the scripted model and replays it from the event log; a forbidden import fails the build; LedgerKit 0.2 tagged with encrypted payloads and a compaction event, with its own tests green | Feb 7, 2027 |
| M1 Measure | 6–8 | Benchmark of the system model and 3+ open models on your devices, in Labs (L1); Background Assets spike (D-21); self-hosted Mac running evals in CI; NFR-1 and NFR-5 budgets set from data | Benchmark report published; the one shipped open model picked with its licence verified (D-20); spike passes or the fallback is logged; budgets written into Requirements | Feb 28, 2027 |
| M2 Core chat | 9–12 | Streaming chat with stop and regenerate (FR-1) on LedgerKit’s lifecycle and crash recovery; encrypted store and key hierarchy wired in (SP-1, SP-2, D-8); context budgeter and compaction (FR-6); provenance (FR-7); VoiceOver streaming prototype (NFR-6) | One week as your daily chat app; property tests for replay (VR-7) and the budgeter green; a force-quit mid-stream loses nothing; a deleted conversation is unreadable in a database dump | Mar 28, 2027 |
| M3 Models and privacy | 13–16 | Model picker and install flow (FR-2, FR-3) for the system model and the one open model; hash verification (SP-7); keyboard block (D-23); privacy cover, log redaction, pasteboard rules (SP-3, SP-4); privacy ledger; privacy manifest | Egress test green in CI (VR-4); App Privacy Report on a clean device shows only model downloads; MASVS self-assessment with a test link per control | Apr 25, 2027 |
| M4 Quality | 17–20 | Eval suites with 100+ cases per core task and stored baselines (VR-2); search, export and delete-all (FR-4, FR-5, SP-12); edit-and-branch UI (FR-8) on LedgerKit’s branches; thermal and memory states (NFR-2, NFR-3); accessibility pass | Eval report generated from CI; 30-minute soak on the oldest supported iPhone with no memory kills; accessibility audit passes VoiceOver, largest Dynamic Type and Reduce Motion | May 23, 2027 |
| M5 Beta | 21–23 | Name decided and display name set; public privacy page with residual risks; App Review submission for external TestFlight; first write-up published | External TestFlight build live; every row in Success criteria has evidence attached | Jun 13, 2027 |

## Cut list

The plan has no slack: 23 weeks of work fit between 4 January and mid-June only if nothing else gives. When a gate slips, cut from the top until the next gate date holds.

1. Image input (FR-10, D-22).
2. TLA+ spec of the generation lifecycle (VR-3); LedgerKit’s store spec covers part of it, and the rest becomes a post-beta write-up.
3. App lock (FR-9, SP-13); the privacy cover stays.
4. Edit-and-branch UI (FR-8); LedgerKit records branches regardless, so only the switcher waits.
5. Eval suites shrink to two core tasks, summarisation fidelity and refusal behaviour, at 100+ cases each.
6. Only after all of the above: move the beta date, and log it as a D-id.

Never cut: encryption at rest, backup exclusion, the egress test, hash verification, log redaction or the privacy ledger. These are the product’s claims; without them it is one more local chat app.

## After the beta

WWDC27 ships a new system model and iOS 28 APIs, so the first two weeks after it re-run the eval baselines and re-plan. v2 spikes follow, one at a time, each ending in a go or no-go in [V2-EXPLORATION.md](V2-EXPLORATION.md#experiments).

| Step | Length | Starts after | Ends with |
| --- | --- | --- | --- |
| WWDC27 re-plan | 2 weeks | WWDC27 | Baselines re-run on the iOS 28 beta; roadmap v2 drafted |
| E1 Mac as model node | 4 weeks | Re-plan | Go or no-go on eval gain and time to pair |
| E2 Event-log sync | 6 weeks | E1 | TLA+ convergence result and a two-device demo, or a kill |
| E3 Remote-trust study | 3 weeks | E2, or between them as low-energy weeks | Scored write-up of PCC, Tinfoil, Confer and Maple |
