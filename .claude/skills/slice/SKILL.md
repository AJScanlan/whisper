---
name: slice
description: Write the half-page spec for one vertical slice of Whisper, the first step of the workflow in Docs/PROCESS.md, at Docs/specs/<milestone>/<slice>.md. It covers behaviour, executable acceptance checks, privacy and eval impact. Use it when starting a new piece of work, when asked to plan, spec or scope a slice, or when deciding whether a slice is ready to build.
disable-model-invocation: true
argument-hint: <what the slice should achieve>
---

# Spec a slice

A slice is one session of work: 2–3 hours at Whisper's 6–8 hours a week. Its spec is the agent's contract. Tests are written from its acceptance checks (PROCESS.md step 3), the agent implements against it (step 4), and the reviewer checks the diff against it (step 5). That's why the spec is short, and why every check must be executable. **If you can't write the check, the slice isn't ready.** The spec's job is to find that out before any code exists.

The request: $ARGUMENTS

## 1. Ground it in the docs

Read only what this slice needs, and cite IDs instead of restating them:

- **ROADMAP.md:** which milestone, and which item of its *gate* this moves. A slice that moves no gate item is either out of order or belongs on the cut list, so ask the user.
- **REQUIREMENTS.md:** the FR, NFR, SP and VR rows it satisfies.
- **ARCHITECTURE.md:** which modules it touches, and the "must not depend on" column for each.
- **THREAT-MODEL.md:** the T rows for any asset it handles.
- **DECISIONS.md:** decided D-ids it must respect, and open Q-ids it depends on. Run `.claude/skills/decision/scripts/ledger.sh refs <ID>` to see where an ID applies.

The current milestone is the first one in ROADMAP.md whose gate hasn't passed.

## 2. Size it

The slice fits one session and leaves `main` green. If the request is bigger, don't write one long spec. Propose a split into slices that each move something observable, in build order, and ask which to spec first. A slice that leaves a module half-built is an acceptable size only if its checks still pass.

## 3. Write the spec

Copy `template.md` (next to this file) to `Docs/specs/m<N>/<kebab-slug>.md`. The slug names the outcome, such as `replay-scripted-message`, not the activity. Keep the whole spec under half a page. If a section has nothing to say, write "None" rather than padding it.

**Behaviour** describes what an observer sees: the user, a calling module, or the event log. Use the domain's own names (`UserMessageAppended`, `GenerationChunkCommitted`), not class names that don't exist yet.

**Acceptance checks** are the core. Each one must:
- pass or fail with no judgement call
- name where it runs: a test target and test name, a script, a CI job, or a device step with its pass condition
- prefer the cheapest layer that proves the behaviour, following the testing table in ARCHITECTURE.md: unit, then property, then privacy, then device, then eval

Good: `DomainTests/replayYieldsSameProjection`: replaying the recorded events produces a projection equal to the live one.
Not a check: "replay works correctly". "Feels fast" isn't one either, until NFR-1 has a budget from M1.

**Modules and privacy:** if the slice touches storage, logging, keys, the network or entitlements, add a check that proves the privacy claim. The PR template will ask about all of these anyway.

**Eval impact:** "None" unless the slice changes instructions, the model, sampling or context budgeting. If it does, name the EvalSuite task to re-run, as PROCESS.md step 7 requires.

## 4. Decide Ready or Draft

The spec is **Ready** only if every acceptance check is executable as written and no open question blocks it. Otherwise it's **Draft**, and tell the user exactly what's missing: the budget that doesn't exist yet, the open Q-id, the module whose API isn't decided. A slice that would settle a design choice needs a D-id first. Note it under Open questions and suggest `/decision`; don't make the choice inside the spec.

## 5. Keep the index

On first use, create `Docs/specs/README.md` with a one-line purpose and a table: Milestone | Slice | Status. Add a `specs/` row to the file table in `Docs/README.md`. After that, add a row to the specs index for each new spec, and keep its Status in step with the spec.

## 6. Hand off

Show the user the spec, then say what comes next. For a Ready spec, that's writing the failing tests from the acceptance checks; the user writes or reviews them, per PROCESS.md step 3. For a Draft, it's the list of what blocks Ready. Suggest a commit header like `docs: spec the replay-scripted-message slice`, with `Refs:` listing the spec's IDs. Commit only if the user asks.
