# Auditing the docs

A documentation pass finds what is wrong, missing, duplicated or hard to read, then fixes it in small reviewable changes. **Find first, then fix.** Fixing as you go mixes a hundred unrelated edits into one diff that nobody can review, and hides the few findings that matter among the many that don't.

## 1. Agree the scope

Ask the user which files are in scope unless they said. The default order puts the docs read most often first:

1. README.md, CLAUDE.md, CONTRIBUTING.md
2. `Docs/README.md`, then the rest of `Docs/`
3. `.claude/skills/` and script headers
4. Swift sources, module by module

## 2. Run the mechanical checks

```bash
python3 .claude/skills/write-docs/scripts/doc_check.py md
python3 .claude/skills/write-docs/scripts/doc_check.py swift
.claude/skills/decision/scripts/ledger.sh check
```

Keep the output. Each error becomes a finding. Warnings are leads to judge during the read.

## 3. Read each file against this list

In order of severity:

1. **Wrong.** It contradicts the code, a script, CI or DECISIONS.md. A command that doesn't run, a path that doesn't exist, a cited ID that doesn't support the claim, a superseded position, a status line that is out of date. Check each claim against its source; don't assume.
2. **Missing.** A public symbol with no contract, a script with no header, a decision with no D-id, or a question the reader will certainly have that no doc answers.
3. **Duplicated.** A fact stated in two places. Name the canonical home (SKILL.md, step 2) and the copy to replace with a link.
4. **Misplaced.** Content in the wrong doc, or doing the wrong job: argument in a reference table, history in a how-to (`references/repo-docs.md`).
5. **Unclear.** The opening doesn't say what the doc holds; the point is buried; the style rules in SKILL.md are broken.

## 4. Report the findings before fixing anything

Show the user a table, grouped by severity:

| # | Severity | Where | Problem | Proposed fix | Evidence |
| --- | --- | --- | --- | --- | --- |
| 1 | Wrong | `README.md:8` | Says "no app code yet"; `Sources/` has the M0 skeleton | Update the status line | `c06d8f5`, `Sources/` |

- Every finding cites its evidence: the file and line, the commit, the command output. A finding without evidence is an opinion; label it so.
- Above about 30 findings, write the full table to a file outside the repo (the session's scratchpad) and show the user the summary counts and the Wrong and Missing rows.
- A finding that needs a design choice to resolve (two docs disagree and the ledger doesn't settle it) is not a docs fix. Propose a Q-id or a D-id through `/decision`.

Then ask which findings to fix.

## 5. Fix in small PRs, one purpose each

CONTRIBUTING.md asks for one purpose per PR. A pass usually splits like this:

1. **Wrong content**, first and on its own, because it matters most and needs the closest review.
2. **Missing contracts and headers**, per module or script. If the code is changing anyway, the comments ride with that code change instead.
3. **Moves and deduplication**, where content changes place but not meaning.
4. **Style**, last. Keep it mechanical so review is quick, and never change what a sentence means while fixing how it reads.

Each PR is a `docs:` change with `Refs:` for the IDs it touches. Re-run the checks from step 2 before handing each one over.
