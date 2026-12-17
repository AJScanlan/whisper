---
name: write-docs
description: Write, edit or audit Whisper's documentation, both in code (Swift `///` doc comments, implementation comments, shell script headers, Package.swift notes) and in the repo (Docs/, READMEs, CONTRIBUTING.md, CLAUDE.md, skill files). It applies the house style, puts each fact in one home, and checks links and Swift doc comments with a script. Use it whenever you write or change prose that someone will read later, even if nobody says "docs". Signs include "document this", "add doc comments", "explain this in the README", "tidy the docs", "is this comment right", "docs pass", "audit the docs", writing a new public Swift type or a new script, and any change that makes an existing doc wrong. For a decision row or ADR, use /decision; for a slice spec, use /slice. This skill still sets their prose style.
---

# Write docs

Whisper's docs and comments are read most often by someone arriving cold: an agent starting a session, a reviewer reading one diff, or you in six months. They have no context and little time. Write so that reader can act after the first sentence, and can trust what they read. A doc that is wrong is worse than no doc, because the reader acts on it.

Three ideas run through everything below. They come from the sources in `references/sources.md`, where they all agree.

1. **Explain why. The code already shows what.** A comment that restates the code goes stale and adds nothing. Write what the code can't hold: the reason, the constraint, the rejected alternative, the requirement it satisfies.
2. **One home per fact.** Each fact lives in one place, and everything else links to it or cites its ID (D-31: `Docs/` is the source of truth). Two copies drift apart, and then one of them is wrong.
3. **Fresh beats complete.** Change the docs in the same change as the code. Delete what is wrong. A short, accurate doc beats a long one, and a gap that says it is a gap beats a guess.

**Fix what your change breaks; report what was already broken.** If your change makes another doc wrong or duplicated, fix that doc in the same change. That includes moving content so that a fact you have just written down has one home. If a doc outside the request was already wrong before you started, don't edit it. Report it in step 5, with the evidence and the fix you'd make, so the user can review it as its own change. An unrequested edit to an unrelated doc hides in the diff, and the user reviews each change as a separate PR. Gate files (`scripts/check-*.sh`, `.claude/hooks/`, `.github/workflows/`) are never edited for documentation reasons unless the user asks.

## 1. Work out what you're writing

Each kind has its own reference. Read only the one you need.

| You're writing | Read |
| --- | --- |
| A `///` doc comment, an implementation comment, a test's comment, a shell script header, a Package.swift note | `references/code.md` |
| A file in `Docs/`, a README, CONTRIBUTING.md, CLAUDE.md, a SKILL.md | `references/repo-docs.md` |
| A pass over existing docs, to find and fix problems | `references/audit.md`, then the others as needed |

A decision row or ADR goes through `/decision`, and a slice spec through `/slice`. Those skills own their structure and IDs; this one owns the prose.

## 2. Find the fact's home

Before you write a sentence that states a fact, ask where that fact already lives.

- **A design choice** lives in `Docs/DECISIONS.md` as a D-id. Cite it (D-32); don't restate its reasoning.
- **A requirement or threat** lives in REQUIREMENTS.md or THREAT-MODEL.md. Cite SP-3 or T4.
- **How a module may depend on others** lives in ARCHITECTURE.md, and is enforced by Package.swift.
- **A command or a rule that must always hold** lives in a script, a hook or CI. The doc says it exists and how to run it, and the script header says what it checks.
- **A symbol's contract** lives in its `///` comment, next to the code.

If the fact already has a home, link to it. If it has none, put it in the one place a reader would look first, and link from the others. When you write a fuller explanation of something another doc already describes, such as a new page about hooks that CONTRIBUTING.md lists, trim the other doc to what its own reader needs (for a how-to, the steps) and link to the new page. Two descriptions of the same behaviour at different lengths drift apart just as two copies do. Trimming like this is part of your change, not an unrequested edit. A one-line summary that cites its source is fine where a reader needs it in place ("Payloads are encrypted per conversation (D-26)"). A paragraph that re-argues it is not.

Never invent an ID. Get new ones from `/decision`, and check that a cited one exists with `.claude/skills/decision/scripts/ledger.sh refs <ID>`.

## 3. Write in the house style

The existing docs already follow this style; match them. The rules come from Google's, Microsoft's and GOV.UK's style guides and plain-language guidance, which agree on almost all of it.

- **Lead with the point.** The first sentence of a doc, section, paragraph or comment says what the reader most needs. Detail and caveats follow.
- **Plain words.** "Use", not "utilise". "Need", not "require". Write the verb, not its noun: "decide", not "make a decision".
- **Short sentences, one idea each.** Aim for under 25 words. Split a sentence at "and", "which" or a second "if". Paragraphs of five sentences or fewer.
- **Active voice, present tense.** "The hook blocks `--no-verify`", not "`--no-verify` will be blocked". Use the future only for things that genuinely haven't happened yet, and then say when (a milestone or a Q-id).
- **Address the reader as "you"** in instructions. Use the imperative for steps: "Run `scripts/ci.sh`."
- **British English**: behaviour, licence (noun), organise, colour. Code identifiers and established terms keep their own spelling (`Color`, model catalog).
- **No filler or condescension.** Cut "simply", "just", "easy", "obviously", "please note", "in order to". They add nothing and make a reader who is stuck feel worse.
- **Colons and full stops, not em dashes.** The docs use them almost nowhere.
- **Be exact.** Name the file, the command, the ID, the number. "Fast" means nothing until NFR-1 has a budget; "under 2 seconds on an iPhone 16" means something.
- **Say how sure you are** when the claim is about the world, not the code. Give a credence (`Credence 70%`) or an evidence tier, as `Docs/README.md` defines them, and link the source.
- **Code in code font.** File names, commands, symbols and flags go in backticks. IDs stay plain text (D-26, SP-3, T4), as in the rest of the docs, so they read as words and stay greppable.

**Privacy applies to docs too.** An example message, log line or conversation in a doc or comment is obviously synthetic ("Hello", "What's 2 + 2?"). Never paste a real conversation, a real prompt from a session, or anything a user wrote.

## 4. Check it

Run the checker on what you changed. It is mechanical, so it catches what a read-through misses.

```bash
python3 .claude/skills/write-docs/scripts/doc_check.py md Docs/ARCHITECTURE.md README.md
python3 .claude/skills/write-docs/scripts/doc_check.py swift Sources/Domain
```

- `md` reports broken relative links and anchors as **errors**, and style smells as **warnings**: filler words, US spellings, em dashes, weak link text, sentences over 30 words. Fix every error. Treat each warning as a question: some are fine as written ("just" meaning "exactly").
- `swift` runs swift-format with its documentation rules on, from a temporary config, so the repo's gate is unchanged. It reports missing doc comments on public declarations, a summary that isn't a single sentence followed by a blank `///` line, and parameter sections that don't match the signature. It skips `body` and operators such as `==`, which are usually protocol witnesses; judge any other witness it flags (`id` on an `Identifiable` type) by hand.

Then read your text once as the cold reader. Does the first sentence tell them what this is and why it matters? Could they act on it without opening another file? If not, fix that first.

If the change touches DECISIONS.md or an ADR, run `ledger.sh check` too.

## 5. Report

Tell the user what you changed, file by file, and anything you chose not to change and why. Then list the problems you found outside the request: for each one, the file and line, what's wrong, the evidence, and the fix you propose. Ask which ones to fix; don't fix them. Suggest a commit header such as `docs: explain the import check in ci.sh` or `docs(storage): document the key hierarchy`, with a `Refs:` footer for any IDs involved. Comments in code ride along with the code change they describe, so they share its header and type. Commit only if the user asks.
