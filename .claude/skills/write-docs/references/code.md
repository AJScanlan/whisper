# Comments and doc comments in code

Code carries two kinds of comment, for two readers.

- **Doc comments** (`///`) are the contract, for whoever calls the code. They say what a symbol is or does, what goes in and out, what can fail, and what else happens. They don't say how. Xcode shows them in Quick Help and completion, so a caller reads them without opening the file.
- **Implementation comments** (`//`) are for whoever changes the code. They say why it is written this way, when that isn't obvious.

Both follow the house style in SKILL.md.

## Which declarations get a doc comment

Every `public` and `open` declaration gets a `///` comment, and so does each of its public members (D-33). Module boundaries are where Whisper's contracts live (ARCHITECTURE.md), and a feature module sees Domain only through them.

These are exempt, because their contract is documented elsewhere or their name says everything:

- **Protocol witnesses**, such as `body` on a `View`, `reduce(into:action:)`, or `==`. Document one only if it adds behaviour the protocol doesn't promise, and then describe only that.
- **Overrides** that add no new behaviour. Never copy the parent's docs.
- **Tests.** The test's name is its doc (see "Tests" below).
- **Extensions** that add a conformance. Comment one only if its purpose isn't obvious.
- **Enum cases** whose name says it all. A case with associated values still explains what the values are.

`internal` and `private` declarations get a doc comment when a caller inside the module would otherwise misuse them: units, valid ranges, ordering, thread or actor requirements, ownership, or an invariant.

## The summary line

The first line is a single sentence fragment that ends with a full stop. If more follows, a blank `///` line comes next. Xcode shows the summary on its own in lists, and swift-format's `BeginDocumentationCommentWithOneLineSummary` rule checks the blank line.

The form depends on the declaration (Swift API Design Guidelines):

| Declaration | Summary says | Example |
| --- | --- | --- |
| Function or method | What it does, and what it returns | `/// Appends an event to the conversation's log.` |
| Function that returns a value | What it returns | `/// Returns the events since the given position.` |
| Initialiser | What it creates | `/// Creates a budgeter with the given token limit.` |
| Subscript | What it accesses | `/// Accesses the event at the given position.` |
| Type, property, case | What it is | `/// A conversation's events, decrypted and in order.` |

- Don't start with "This method" or "This property". The reader knows what they are looking at.
- Don't restate the name. `/// The name.` on `name` tells nobody anything. Say what the name can't: `/// The module's name, as Package.swift spells it.`
- If you can't write a short summary, the API may be doing too much (Swift API Design Guidelines). Say so to the user rather than writing a long one.

## The discussion

Paragraphs after the summary form the Discussion. Write only what a caller needs and the signature can't say:

- side effects, and whether the call is expensive, async or blocking
- actor isolation or `Sendable` requirements a caller must meet
- preconditions, units, valid ranges and defaults
- complexity, for a computed property that isn't O(1)
- **privacy behaviour**: what the symbol stores, encrypts, logs or sends, and which requirement it satisfies ("Satisfies SP-1.")
- the D-id behind a contract, when a caller might wonder why it is shaped this way

Leave out how it works inside. That belongs in implementation comments, or nowhere.

## Parameters, Returns and Throws

Use this markup, in this order, after the discussion:

```swift
/// Returns the events that fit in the model's context window, newest first.
///
/// Events are dropped whole, never truncated, so the model never sees half a
/// message. The result can be empty if the newest event alone is too large.
///
/// - Parameters:
///   - events: The conversation's events, oldest first.
///   - limit: The context window, in tokens. Must be greater than zero.
/// - Returns: The events to send, newest first.
/// - Throws: `BudgetError.tokenizerUnavailable` if the model's tokenizer
///   hasn't loaded.
public func fit(_ events: [Event], limit: Int) throws -> [Event]
```

(That symbol is illustrative; Whisper has no budgeter yet.)

- One parameter: `- Parameter name: Description.` Several: the `- Parameters:` list, as above. swift-format's `ValidateDocumentationComments` checks that the list matches the signature.
- Omit Returns or a parameter only when the summary already says everything about it. Never leave a section empty.
- Each description is a sentence fragment that ends with a full stop.
- Indent a continuation line two spaces past the hyphen.
- Use asides sparingly: `- Important:` for something a caller must not miss, `- Warning:` for data loss or a privacy risk, `- Note:` otherwise. Three asides on one symbol means the discussion is badly organised.

## Links and code in doc comments

- Link to another symbol with double backticks, so DocC and Xcode make it a link: ` ``Event`` `, ` ``Event/timestamp`` `, ` ``fit(_:limit:)`` `. DocC resolves the path from the current scope outwards.
- Use single backticks for parameter names, literals and anything else that isn't a symbol: `` `limit` ``, `` `nil` ``.
- A code example goes in a fenced block with `swift` after the fence. Add one when usage isn't obvious from the signature, and keep it short enough to compile in your head.
- Doc comments use `///` on every line. Block comments (`/** */`, `/* */`) fail the repo's swift-format gate.

## Implementation comments

Write a `//` comment when a competent reader would otherwise ask "why?" or get it wrong. Good reasons:

- **A choice that looks wrong but isn't.** `// A Set would lose ordering, and replay needs it.`
- **A constraint from outside the code**: an OS behaviour, a platform bug, a spec. Link the source (Apple doc, forum thread, Feedback number) and say when the workaround can go.
- **Coupling the compiler can't see.** `// Keep in step with the allowlist in scripts/ci.sh.`
- **The requirement or decision the code enforces.** `// xcodebuild compiles undeclared imports, so SwiftPM checks them (NFR-8).`
- **Units and boundaries** on a value whose name can't carry them.
- **A regex or non-obvious algorithm**, in a sentence or two.

Before you write a comment that says what the code does, try to make the code say it. Rename the variable, extract a well-named function, or give the magic number a name. Then the comment isn't needed. If you can't write a clear comment, the code is often what needs fixing.

Don't write:

- comments that restate the line below
- commented-out code (git keeps it)
- change history or author names (git blame keeps them)
- comments about the conversation that produced the code ("as requested", "fixed the bug from earlier")

When you change code, read the comments above and inside it, and fix or delete any that are now wrong. A stale comment is worse than none.

### TODOs

`// TODO: <what is missing or wrong>. <the ID or issue that tracks it>`

```swift
// TODO: Show the brand name once Q14 picks one. Q14
```

A TODO with no tracker is a wish that nobody will see again. If nothing tracks it, open a Q-id through `/decision` or an issue, or do the work now. Google's guides put a person's name in the brackets; in a one-person repo, the tracking ID is the useful part (D-33).

### Privacy exceptions

A line that has to break a privacy rule carries `// privacy-check: allow <rule> <why>` (CONTRIBUTING.md). The why is a real reason a reviewer can check, such as "NetworkEgress owns this URLSession (VR-5)", not "needed".

## Tests

A test's name says the behaviour it proves, so a failure reads as a sentence: `replayYieldsSameProjection`. If the test proves a requirement, a decision or a threat mitigation, cite the ID in a comment above it, so `rg SP-3` finds both the claim and its proof:

```swift
// Proves SP-3: conversation text never reaches the unified log.
@Test func loggerRedactsMessageText() async throws {
```

Explain a test's setup only when it isn't obvious why the setup produces the case under test.

## Shell scripts

Follow `scripts/ci.sh` and `scripts/check-privacy.sh`. After the shebang, a header comment says:

1. what the script does, in one sentence
2. what it guarantees or why it exists, citing IDs
3. how to run it: arguments, environment variables and exit status

```bash
#!/usr/bin/env bash
# The every-change gate: format lint, then build and test the whole graph.
# CI runs this file unchanged, so a green local run predicts a green CI run.
#
# Env: CI_DESTINATION overrides the simulator destination.
```

A function gets a header comment unless it is both short and obvious: what it does, its arguments, what it prints, and what it returns. Inside, the same "why, not what" rule applies. An `echo "--- step"` line is a good place to name a step; the comment under it says why the step exists.

## Package.swift and config files

A comment in Package.swift says which rule the setting encodes and cites its ID, as the existing ones do (NFR-8, D-32). JSON files such as `.swift-format` can't hold comments, so their reasoning lives in the ADR or CONTRIBUTING.md section that set them. Link there from wherever a reader meets the file.
