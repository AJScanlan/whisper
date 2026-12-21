# ADR-016: The agent privacy scan covers Bash

- **Status**: Accepted
- **Date**: 2026-12-21
- **Decision log**: D-40
- **Credence**: 80%

## Context

`scripts/check-privacy.sh` enforces three of the product's claims: networking only in NetworkEgress (VR-5), no telemetry SDKs (D-9), and no public log interpolation (SP-3, T5). It runs in two places. The `Privacy` workflow scans every tracked Swift file on each pull request. A Claude Code PostToolUse hook scans each file an agent edits, so the agent fixes a finding straight away rather than at PR time. PROCESS.md's rule is that what must hold every time is a hook or a CI check.

The hook matched only `Edit|Write`. A 2026-12-21 retro found that every app wiring file in slice C2 had been written through Bash, with heredocs and scripts, so none was scanned until CI. Claude Code's [hooks reference](https://code.claude.com/docs/en/hooks) shapes the fix in four ways. A PostToolUse hook that exits 2 shows its stderr to Claude after the tool has run (*Exit code 2 behavior per event*). A Bash command that exits non-zero fires PostToolUseFailure instead of PostToolUse (*PostToolUseFailure*). Matchers such as `Edit|Write|Bash` are lists of exact tool names (*Matcher patterns*). The list of files a Bash command changed, `tool_response.bashEditDiff`, is described as best effort.

## Decision

The hook runs after Edit, Write and Bash (PostToolUse), and after a failed Bash call (PostToolUseFailure). After Edit or Write it scans the one file. After Bash it asks git, not the tool input, which files to scan: every Swift file that differs from the branch's merge-base with `origin/main`, plus untracked files git doesn't ignore. That is the set the pull request will carry. `scripts/test-check-privacy-hook.sh` runs in the `Privacy` workflow and proves the hook catches Swift written through Bash.

## Alternatives

- **A pre-commit git hook in `.githooks/` on staged Swift files.** It would catch every change, by a person or an agent, and `core.hooksPath` is already set for `commit-msg`. Rejected because it runs only at commit time. Here the user decides when to commit, so an agent can finish a slice without a commit. [githooks](https://git-scm.com/docs/githooks) also says the hook "takes no parameters", so scanning exactly what gets committed means checking out the index separately. The extra coverage, edits made by hand, is already covered by the `Privacy` workflow.
- **`scripts/check-privacy.sh` in `scripts/ci.sh`.** The local gate would then match CI. Rejected because `ci.sh` runs minutes later, at the end of a slice, not after the command that wrote the file. And CI already runs `ci.sh`, so CI would scan twice.
- **Scan only files that are dirty in the working tree.** Simpler, but it misses a file written and committed in the same command.
- **Scan every tracked file after each Bash call.** Complete, but it takes 0.5 s today and grows with the repo, on every command.

## Consequences

An agent gets a finding right after the Bash command that caused it, whether the command succeeded or failed. A finding anywhere on the branch repeats after each Bash call until it is fixed or marked `// privacy-check: allow`. That repetition is deliberate: CI would fail on it anyway. Swift changed by hand or by another tool still reaches only the `Privacy` workflow. A change to the hooks configuration doesn't reach a running session; it applies from the next one.

## Revisit if

Claude Code reports a Bash call's changed files reliably, not best effort. Or the scan after a Bash call becomes slow enough to notice, which would mean the branch is far larger than one slice. Or changes made outside an agent start reaching CI with findings, which would make a pre-commit hook worth having.
