# <Slice title, as an outcome>

- **Milestone**: M<N>, gate item it moves: "<quoted from ROADMAP.md>"
- **Status**: Draft | Ready | Done
- **Refs**: <FR, NFR, SP, VR, T and D IDs>

## Behaviour

<What is observably true when this slice is done, in two to five bullets. Describe what the user or a calling module sees, not the implementation.>

## Acceptance checks

<Each check passes or fails without judgement, and names where it runs. Code checks go first, device and eval checks last.>

- [ ] `<Module>Tests/<TestName>`: <what it asserts>
- [ ] `<command>` exits 0: <what that proves>

## Out of scope

<What a reader might expect here but is deliberately left for another slice.>

## Modules and privacy

- **Touches**: <modules>, within the ARCHITECTURE.md dependency rules
- **Privacy**: <egress, storage, logging or keys affected, or "none">. A "yes" needs a check above.

## Eval impact

<"None", or which EvalSuite task re-runs and why: an instructions, model, sampling or context-budget change.>

## Open questions

<Anything that blocks Ready. A design choice made here goes through /decision.>
