---
name: retro
description: End-of-session retrospective for Whisper. It reads this one session's transcript for what worked and what didn't, challenges the process where the evidence points at it, logs each finding locally, proposes a repo change (hook, CI check, skill, doc) only for findings that recur or were costly, and rewrites the next-slice handoff note in auto memory. Run it at the end of a nontrivial session, typically once a slice's PR is up or merged.
disable-model-invocation: true
argument-hint: "[anything the retro should look at]"
---

# Session retro

The goal is a next session that starts faster and a setup that fails less often. A retro does two different jobs, and each result goes somewhere different:

- **Findings** (what worked, what didn't) go to a local log first. One session is one sample, so it can't tell a pattern from a one-off. A finding becomes a repo change only when it recurs, or when it was costly and the fix is cheap. This matches PROCESS.md step 8: "a repeated mistake becomes a skill or a hook, not another CLAUDE.md line". The milestone retro reviews the log.
- **Handoff** for the next slice goes to one short note in auto memory, rewritten each time rather than appended to.

Zero findings is a normal result. Don't invent lessons to fill the format: a padded log hides the real ones.

Extra focus from the user: $ARGUMENTS

## 1. Gather evidence

Run `python3 -I ${CLAUDE_SKILL_DIR}/scripts/evidence.py ${CLAUDE_SESSION_ID}`. It prints what the user typed, interruptions, compactions, failed tool calls and permission denials. Your memory of the session is biased toward the end and, after a compaction, is only a summary. Where the two disagree, trust the transcript.

Stay within this session. Don't read other sessions' transcripts: recurrence comes from the log in step 4, and patterns across sessions are for the milestone retro. Reading more history makes the retro slower without making it sharper.

Then ask the user one question and wait for the answer: **"Before I write anything: what slowed you down or bothered you this session, if anything?"** The transcript shows corrections, not friction nobody put into words.

## 2. Find what's worth keeping

High signal, roughly in order:

- The user corrected or redirected you, or rejected a proposal.
- The same failure happened twice, such as a lint rule or a wrong command.
- A permission denial or hook block that you then worked around, or that cost a round trip.
- A long stretch on one problem: compare the timestamps.
- The user repeated a near-identical instruction several times. That ceremony may be automatable.
- A manual step whose omission would fail silently, such as a test target added to a scheme by hand.
- Something non-obvious worked and the user accepted it without pushback. Record it: confirmations get lost, and they keep you from drifting off a good approach.

For each finding, ask whether it is the cause or a symptom, since the XY problem applies to retros too. "The lint failed" is a symptom; "nothing formats Swift before lint runs" is a cause. State the cause in one line. Then check whether a skill, doc or memory note should already have prevented it. Stale or unread guidance is more common than missing guidance, and fixing it beats adding a rule next to it.

## 3. Challenge the process

The user values this step most: they would rather be shown wrong than have an assumption go unchallenged. Name the one practice, rule or assumption of theirs that this session's evidence most calls into question. Look in PROCESS.md, CLAUDE.md, a skill, or a feedback note in memory. For example, an approval that came 1–6 minutes after a draft PR of tests suggests that PROCESS.md step 3's test review isn't really happening.

Give the evidence from the transcript, what the practice is meant to achieve, and a cheaper or stronger way to achieve it, with a source if there is one. Say "None this session" when nothing supports a challenge. A manufactured one costs the user's trust in the real ones.

## 4. Log, then promote

The log is `retro-findings.md` in your auto-memory directory. If it's missing, create it with memory frontmatter (type `project`) and a one-line pointer in `MEMORY.md`. Each entry is one line:

```
- <cause> · seen <n>: <dates> · <evidence, short> · fix: <candidate> (<control level>) · <status>
```

Status is one of: `open` (logged, not proposed), `proposed` (waiting for the user), `promoted: <PR or issue link>`, or `declined: <reason>`. Keep declined entries, so a later retro doesn't propose the same fix again.

If a finding matches an existing entry's cause, bump the count instead of adding a line. Delete entries that are still open, were seen once, and are more than 60 days old.

**Promote** an entry when it has been seen twice, or once if it cost real time or needed the user to step in and the fix is small and deterministic. Choose the strongest control that fits. The order follows the NIOSH hierarchy of controls: changes that work without anyone remembering beat changes that rely on it.

1. **Eliminate:** change code or tooling so the mistake can't happen, such as a script that does the step.
2. **Check automatically:** add a step to `scripts/ci.sh`, or a hook in `.claude/hooks/`.
3. **Skill or subagent:** for a workflow that needs judgement.
4. **Doc:** `Docs/` for why and what, CLAUDE.md only for guidance that can't be checked.
5. **Memory:** for facts about the user or this machine, not the repo.

Propose promotions; don't apply them. For each, show the finding, the evidence, the change as a file and a sketch of the diff, and the control level. When you suggest an outside practice (a CI check, a pattern, a tool), find an authoritative source. Cite it with a link and its tier, as in PROCESS.md's Evidence table: 1 measured, 2 primary vendor docs, 3 field-tested practitioner. Give your credence when you are unsure. The user reasons with these sources, so a good one is worth more than a confident sentence.

Then ask the user, for each proposal, whether to **apply it now** or **leave it for later review**, and set its status to match. Leaving proposals for later is fine: the log is the review queue.

An approved change goes on **its own branch from `origin/main`**, never the slice branch, because PRs squash-merge and a tooling change would vanish into a `feat` commit. A change that settles a design choice goes through `/decision`. Anything longer than a few minutes becomes a GitHub issue instead. Record the PR or issue link in the entry.

## 5. Rewrite the handoff

Find the progress note for the current work in auto memory, such as `whisper-m0-progress.md`. Before you overwrite it, move anything durable to where it belongs: a trap to the matching reference note, a decision to `/decision`. Then replace its body with:

```
Next: <one concrete step, with branch and PR>
State: <spec path, branch, draft PR; links, not copies>
Watch out: <at most three traps for the next step>
Waiting on the user: <decisions or reviews, if any>
```

Keep it under about 15 lines. Leave out what `git log` and `gh` can tell the next session, such as commit SHAs, merged PRs and test counts: copies go stale, and the source doesn't. Update the note's `description` and its `MEMORY.md` line. If the session proved another memory note wrong, fix or delete that note too.

## 6. Report

Lead with the challenge from step 3, then in a few lines: findings logged (new and repeats), proposals and their status, and the handoff's `Next:` line.
