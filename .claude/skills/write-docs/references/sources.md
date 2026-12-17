# Sources

The skill's rules come from these sources, read on 16 December 2026. Tiers follow `Docs/README.md`: A is primary (the maker of the tool or language), B is reputable secondary. Read this file when a rule is challenged or two rules seem to conflict.

## In-code documentation

| Source | Tier | What the skill takes |
| --- | --- | --- |
| [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/), Fundamentals | A | Summary forms (does, returns, creates, accesses, is). A summary that is hard to write signals a bad API. Complexity notes for computed properties that aren't O(1). |
| [Swift-DocC: writing symbol documentation](https://github.com/swiftlang/swift-docc/blob/main/Sources/docc/DocCDocumentation.docc/writing-symbol-documentation-in-your-source-files.md) and [linking to symbols](https://github.com/swiftlang/swift-docc/blob/main/Sources/docc/DocCDocumentation.docc/linking-to-symbols-and-other-content.md) | A | Discussion content per symbol kind, the Parameters, Returns and Throws markup, double-backtick symbol links and how they resolve |
| [Google Swift Style Guide](https://google.github.io/swift/#documentation-comments), Documentation comments | B | `///` only. Parameters, Returns, Throws order. Singular `Parameter` for one argument. Every public declaration documented, with exemptions for overrides, witnesses, tests, extensions and obvious enum cases. |
| [swift-format rules](https://github.com/swiftlang/swift-format/blob/main/Documentation/RuleDocumentation.md) | A | The four documentation rules `doc_check.py swift` turns on |
| [Google eng-practices: what to look for in a review](https://google.github.io/eng-practices/review/reviewer/looking-for.html) | B | Comments explain why. Code that needs a "what" comment should be simplified first. Update docs in the same change. |
| [John Ousterhout, CS190 notes on comments](https://web.stanford.edu/~ouster/cgi-bin/cs190-winter18/lecture.php?topic=comments) (from *A Philosophy of Software Design*) | B | Interface versus implementation comments. Comments add precision (units, boundaries, invariants) or intuition (design rationale). Document coupling. |
| [Ellen Spertus, Best practices for writing code comments](https://stackoverflow.blog/2021/12/23/best-practices-for-writing-code-comments/) | B | Don't duplicate code. An unclear comment points at unclear code. Link sources and specs. TODOs point at a tracker. |
| [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html), Comments | B | File headers and function headers for shell scripts |

## Docs in the repo

| Source | Tier | What the skill takes |
| --- | --- | --- |
| [Diátaxis](https://diataxis.fr/) | B | Four doc types by reader need, and keeping them apart. Don't create empty structure. |
| [Google documentation guide: philosophy](https://google.github.io/styleguide/docguide/philosophy.html) and [best practices](https://google.github.io/styleguide/docguide/best_practices.html) | B | Minimum viable docs, same-change updates, delete dead docs, better is better than best, duplication is evil, the layers from names to design docs |
| [Google documentation guide: READMEs](https://google.github.io/styleguide/docguide/READMEs.html) and [Markdown style](https://google.github.io/styleguide/docguide/style.html) | B | README contents. One H1, a short opening, unique headings, descriptive link text, fenced code with a language, tables only for multi-dimensional data. |
| [Write the Docs: documentation principles](https://www.writethedocs.org/guide/writing/docs-principles/) | B | Current, nearby, unique, discoverable, addressable, skimmable. Incorrect docs are worse than missing ones. Partial docs say so. |

## Style

| Source | Tier | What the skill takes |
| --- | --- | --- |
| [Google developer documentation style guide](https://developers.google.com/style/highlights), with [tone](https://developers.google.com/style/tone) and [link text](https://developers.google.com/style/link-text) | B | Second person, active voice, conditions first, no "simply" or "easy", sentence-case headings, code font, descriptive link text, no pre-announcing |
| [Microsoft Writing Style Guide: top 10 tips](https://learn.microsoft.com/en-us/style-guide/top-10-tips-style-voice) | B | Fewer words, lead with the point, start with a verb |
| [Digital.gov plain language guide](https://digital.gov/guides/plain-language/) | A (for plain language) | Present tense, active voice, no hidden verbs, one idea per sentence, short paragraphs |
| [GOV.UK writing guidelines](https://guidance.publishing.service.gov.uk/writing-to-gov-uk-standards/writing-guidelines/clear-language/) | A (for plain language) | Plain English, sentences under 25 words, paragraphs of five sentences or fewer, front-loading, descriptive headings that aren't questions |
| [Google Technical Writing One](https://developers.google.com/tech-writing/one/documents) | B | State scope, non-scope and audience at the top. Summarise first. |

## Where the sources disagree, and what the skill chose

- **Which declarations need docs.** The Swift API Design Guidelines say every declaration; Google's Swift guide says every public one, with exemptions; Spertus warns that comments cost maintenance. The skill documents every public and open declaration with Google's exemptions, plus non-obvious internal ones (D-33).
- **Contractions.** Microsoft encourages them; GOV.UK bans negative ones. The existing docs use both ("doesn't", "can't"), so the skill doesn't rule on them.
- **Repetition.** Google calls duplication evil; Write the Docs accepts some repetition (ARID). The skill allows a one-line summary that cites its source, and nothing longer.
- **TODO owners.** Google's guides put a person's name in a TODO. In a one-person repo, a tracking ID is more useful, so the skill asks for that.
- **Sentence length.** GOV.UK says 25 words, digital.gov gives no number. The skill aims for 25 and the checker warns at 30, to keep warnings rare enough to read.
