# ADR-015: A retro after each session, promoting findings on repeat

- **Status**: Accepted
- **Date**: 2026-12-21
- **Decision log**: D-39
- **Credence**: 70%

## Context

PROCESS.md runs a 15-minute retro per milestone, and turns a repeated agent mistake into a skill or a hook. Between milestones nothing captured what went wrong in a session, so the milestone retro had to work from memory. The agent's handoff between sessions lived in an auto-memory note that grew by appending. By 2026-12-21 it was a run-on paragraph of commit SHAs and test counts that `git log` and `gh` already record.

One session is one sample. It can't tell a pattern from a one-off, and the Claude Code docs warn that a long CLAUDE.md gets ignored. A retro that edited the repo after every session would fill CLAUDE.md with one-off lessons. An agent judging its own session from memory is also biased. After a compaction it holds only a summary, while the transcript on disk holds every message and failed tool call.

## Decision

The user ends a nontrivial session with `/retro`. It reads that session's transcript through a script and asks the user one question. It names the one practice of the user's that the evidence most calls into question. It logs each finding as one line in a local log (`retro-findings.md` in auto memory), and rewrites a short handoff note instead of appending to it. A finding becomes a proposed repo change only on its second sighting, or once if it was costly and the fix is cheap and deterministic. Each proposal takes the strongest control that fits: eliminate, then check automatically, then skill, then doc, then memory. The user applies it now or leaves it in the log for later review.

## Alternatives

- **Propose a repo change for every finding, every session.** Rejected: it turns one-off lessons into permanent rules, against PROCESS.md's own retro rule.
- **A GitHub issue per finding.** Visible and tracked, but most findings are seen once and never again, and each issue costs triage. Issues stay for promoted work that takes more than a few minutes.
- **An appended progress log**, like the `claude-progress.txt` in Anthropic's long-running agent harness. It keeps history, but it grows, and history is already in git.
- **No skill: ask for a retro in plain words.** A dry run on two past sessions found a plain request almost as good. The skill passed 15 of 15 checks and the plain request 14 of 15, and the skill costs about 14% more time and tokens. It was kept for the process challenge, which only the skill produced, and for a fixed log that makes a "seen twice" count possible.

## Consequences

Findings collect where the milestone retro can read them, and fixes go to hooks and CI before prose. The log and the handoff are local, so they're on this Mac only and not in git. The skill runs only when the user remembers to type it. A hook can't do it for them: `SessionEnd` gets no model turn, and `Stop` fires after every response.

## Revisit if

Three milestone retros pass without promoting a finding from the log, or the user stops running `/retro`. Either would mean it costs more than it returns. Also revisit if Claude Code adds a supported way to run something at session end with a model turn.

Sources:
- [Claude Code memory docs](https://code.claude.com/docs/en/memory) (tier 2)
- [Claude Code hooks docs](https://code.claude.com/docs/en/hooks) (tier 2)
- [Anthropic, Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents) (tier 2)
- [Google SRE Workbook, Postmortem culture](https://sre.google/workbook/postmortem-culture/) (tier 3)
- [NIOSH hierarchy of controls](https://www.cdc.gov/niosh/hierarchy-of-controls/about)
