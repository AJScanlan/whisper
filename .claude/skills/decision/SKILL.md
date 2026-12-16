---
name: decision
description: Record a design decision in Whisper's ledger, Docs/DECISIONS.md. It assigns the next D-id, marks the rows it supersedes, answers or opens Q-ids, writes an ADR from Docs/ADR/TEMPLATE.md when there were real alternatives, and fixes every other doc the decision makes stale, all checked by a script. Use it whenever a design choice gets settled in this repo, even if nobody says "decision". Signs include "let's go with X", "log this", "that's decided", "we're dropping Y", "answer Q14", "supersede D-21", "write an ADR", and a change whose PR would need a new D-id under CLAUDE.md. Also use it to check the ledger's consistency, or to see which docs cite an ID.
---

# Record a decision

`Docs/DECISIONS.md` wins any conflict with another doc, and its IDs are cited from commits, tests and PRs (`Refs: D-26`). A wrong or reused ID breaks those citations for good. So this skill's job is to make a decision land **complete and consistent in one change**: the ledger row, everything it supersedes or answers, the ADR if one is needed, and every doc that would otherwise contradict it.

The script `scripts/ledger.sh` (next to this file) does the parts you must never guess:

| Command | Use |
| --- | --- |
| `ledger.sh check` | Ledger consistency: duplicate IDs, order, the "next ID" sentence, supersede targets, dangling D-id and ADR citations, the ADR index. Exit 1 on a problem. |
| `ledger.sh next` | The next free D-id, Q-id and ADR number |
| `ledger.sh refs <ID>...` | Every line in the docs that cites those IDs, ADR links included |

Run it as `.claude/skills/decision/scripts/ledger.sh` from the repo root.

## 1. Start from a consistent ledger

Run `ledger.sh check`. If it reports problems, stop and show them to the user before adding anything. A new row built on a broken ledger hides the original mistake. Fixing the problems is a separate change, unless the user says to fold it in.

## 2. Pin down the decision

Collect these from the conversation, and ask the user only for what is missing:

- **The decision**, in one or two sentences, stated as what Whisper will do.
- **Status.** **Decided** only if the user made the call. If you are recommending it, it is **Proposed**. The user owns every decision here; a Proposed row is how you put one in front of them.
- **Rationale**: why, and the cost accepted. Add a credence (`Credence 70%`) when the outcome is uncertain. Docs/README.md defines it as the probability that the decision survives contact with reality.
- **What it touches:** a Q-id it answers, D-ids it supersedes in whole or in part, and the requirement, threat or ADR IDs involved.
- **Alternatives.** Were there real ones, with lasting consequences? If so, it needs an ADR (step 5). Docs/ADR/README.md: "One file per decision that has real alternatives and lasting consequences."

## 3. Write the row

Get the IDs from `ledger.sh next`, never by reading the table. Insert the row **at the top** of the decision log, right under the header separator, because the log is newest first. Use today's date as `YYYY-MM-DD`. Keep the house style: short, plain, decision first.

```
| D-32 | 2027-01-06 | <decision> | Decided | <Q-id; ADR-id.> <why, and the cost accepted>. Credence NN% |
```

Start the Rationale with the Q-id it answers and the ADR that explains it, as D-21 does (`Q8; ADR-006. ...`). For a decision that replaces an earlier one, write `Supersedes D-NN.` there too.

Then update the sentence above the table: `The next ID is D-33; the next question is Q17.`

## 4. Update what the decision touches

**Superseded rows.** Never delete or reword an old row's substance; history stays readable. Prefix its Decision cell:
- whole: `Superseded by D-32. <original text>` (see D-28)
- partial: `<Part> part superseded by D-32. <original text>` (see D-25)

Leave its Status as it was.

**An answered question.** Put the answer in its "Working assumption or answer" cell, ending with `(D-32)`, and set Status to `Answered`. Answered questions stay listed.

**A new open question.** Add a row at the end of the Q table with the next Q-id from `ledger.sh next`. Give it a working assumption so nothing blocks on it, and set Status to `Open`. Update the "next question" part of the sentence.

## 5. Write the ADR, if there were real alternatives

1. Copy `Docs/ADR/TEMPLATE.md` to `Docs/ADR/NNN-short-title.md`, using the ADR number from `ledger.sh next`.
2. Fill in its header:
   - **Status:** `Accepted` if the D-id is Decided, `Proposed` if not.
   - **Decision log:** the D-id.
   - **Credence**, and today's date.
3. Fill in the sections and keep it to a page:
   - **Context:** cite FR, NFR, SP, VR, A and T IDs.
   - **Alternatives:** what was rejected, and why.
   - **Revisit if:** concrete evidence, not "if things change".
4. Add a row to the index table in `Docs/ADR/README.md`. Update the "records 001–NNN" range in `Docs/README.md`.
5. If it is an architecture decision, add a row to the "Key decisions" table in `Docs/ARCHITECTURE.md`, which links each ADR with its credence and main alternative.
6. If it supersedes an older ADR, don't edit the old one's decision. Set the old header to `Superseded by ADR-NNN`, and set its status in the index to match.

## 6. Sweep for stale docs

Any doc that now disagrees with the ledger is stale, and CLAUDE.md requires fixing it in the same change. Run `ledger.sh refs` on every superseded D-id, the answered Q-id and any replaced ADR. Then search for the substance too (`rg -n "Hugging Face" Docs CLAUDE.md`), because many docs state a position without citing its ID. In a test run, superseding D-21's fallback found its restatements in CHARTER, LANDSCAPE and Q8's answer cell only that way. Other rows of DECISIONS.md count: an answered question can restate the old position.

Usual places:
- ARCHITECTURE (modules, Key decisions)
- ROADMAP (milestones, cut list)
- REQUIREMENTS
- THREAT-MODEL (mitigations, residual risks)
- the ADRs
- CLAUDE.md, and CONTRIBUTING.md for process decisions

For each hit, rewrite the text to match the new decision and cite the D-id. When a whole passage is now history but still useful, keep it and add a note, as NAMING.md does: `> **Superseded in part (D-30):** ...`. Don't edit a doc that already agrees just to add a citation.

## 7. Log it and verify

- Add a row to the changelog in `Docs/README.md`. Use the next minor version, and name the IDs it logged, as the existing rows do. If this branch already added a row, extend that row instead.
- Update the version in that file's opening paragraph.
- Run `ledger.sh check` again. It must pass before you report the work as done.

## 8. Report

Tell the user:
- the new IDs
- each file you changed, and what about it
- anything you chose not to change and why
- a commit header, such as `docs: log D-32, keep TCA 1.x until 2.0 ships` or, with an ADR, `docs(adr): add ADR-010 for model hash pinning`

The footer cites the IDs: `Refs: D-32, ADR-010, Q17`. Commit only if the user asks.
