# Docs in the repo

This covers Markdown in the repo: `Docs/`, the root README.md, CONTRIBUTING.md, CLAUDE.md and the skill files in `.claude/skills/`. Decision rows and ADRs go through `/decision`, and slice specs through `/slice`. The prose rules here still apply to them.

## Where things go

`Docs/README.md` lists every file in `Docs/` and what it holds. Read it before adding anything. Outside `Docs/`:

| File | Job | Reader |
| --- | --- | --- |
| README.md | The front door: what Whisper is, its status, where to start, licence | Anyone landing on the repo |
| CONTRIBUTING.md | How to make a change: commits, PRs, hooks, how to build and test | Anyone about to change something |
| CLAUDE.md | What an agent must know before it starts, and the rules it must not break | Every agent session |
| `.claude/skills/*/SKILL.md` | How an agent does one recurring task, and why | An agent the skill triggers for |
| Script headers | What a script checks or does, and how to run it | Whoever runs or changes it |

A new fact goes in the file whose job it matches. If no file's job fits, ask the user before creating one. A new file in `Docs/` gets a row in the `Docs/README.md` table.

## One job per doc

Diátaxis sorts docs by what the reader needs at that moment. Each doc, and ideally each section, does one of these jobs:

| Job | The reader wants to | Whisper's docs | Write it like this |
| --- | --- | --- | --- |
| **Reference** | look something up | REQUIREMENTS, DECISIONS, THREAT-MODEL, the tables in ARCHITECTURE, `///` comments | Austere and consistent. Structure mirrors the thing described: one row per ID, one entry per module. No argument, no instructions. |
| **Explanation** | understand why | CHARTER, ARCHITECTURE's prose, ADRs, LANDSCAPE, V2-EXPLORATION | Context, reasons, alternatives and trade-offs. Make connections. Link to the reference instead of reproducing it. |
| **How-to** | get a task done | CONTRIBUTING, build and test steps, skills | A goal for a title ("Run the privacy check"), numbered steps, conditions first ("If the hook blocks a commit, ..."). No teaching or history. |
| **Tutorial** | learn by doing | None yet | Don't write one until a newcomer needs it. Diátaxis warns against building empty structure. |

The common failure is mixing jobs. Argument in a reference table makes it hard to scan. A history lesson in the middle of a how-to loses the reader halfway through a task. When you find one, move it to the doc whose job it is, and leave a link.

## Shape of a page

- **One H1**, naming what the page holds.
- **An opening of one to three sentences** that says what the page covers, for whom, and anything it deliberately leaves out. A reader who stops there should know whether to keep reading. `Docs/README.md` opens this way.
- **"As of" or a status line** for a doc that describes something still moving, such as PROCESS.md's "As of Dec 16, 2026" or README.md's status line. Keep it true.
- **H2 sections, then H3**, in sentence case. A heading names its content and front-loads the key word ("Run the tests", not "Testing" or "How do I run the tests?"). Headings are unique within a file, because each one is a link anchor that other docs cite.
- **No hard line wrapping.** One paragraph is one line, as in every existing doc.
- **Numbered lists** for steps in order, **bullets** for everything else, and **tables** only for data with at least two dimensions (an ID and its attributes, a file and its job). A two-column table of single words is a list.
- **Fenced code blocks** name their language (`bash`, `swift`, `yaml`). A command is copyable as written, with no `$` prompt.
- **Mermaid** for diagrams, so they diff and render on GitHub.

## Links and citations

- Link with a **relative path** to a file in the repo, and add an anchor for a section: `[testing table](ARCHITECTURE.md#testing-and-verification-strategy)`.
- **Link text names the target.** Never "here", "this" or "link". A reader skimming the links alone should know where each one goes.
- **Cite IDs** for decisions, requirements and threats (D-26, SP-1, T4) instead of restating them.
- **External claims link to their source**, with an evidence tier or credence when the claim is uncertain (`Docs/README.md` defines both). Prefer primary sources: Apple's docs, a spec, the code.
- **A link is a promise.** When you rename a heading or move a file, search for links to it (`rg -n 'ARCHITECTURE.md#old-anchor'`) and fix them. The checker in SKILL.md finds broken ones.

## Specific files

**README.md** stays short: what, status, where to start, how to build and test, licence. It links rather than explains. Its status line is the first thing a visitor trusts, so update it when a milestone lands.

**CLAUDE.md** is read at the start of every agent session, so every line costs attention. Keep a line only if an agent would get something wrong without it. A rule that must hold every time belongs in a hook or CI check, with CLAUDE.md naming it in a line (PROCESS.md, Gates). Link to the docs; don't copy them.

**SKILL.md** files are instructions for an agent. The `description` in the frontmatter decides when the skill triggers, so it says what the skill does and lists the situations and phrases that call for it. The body explains why each step matters, because an agent that understands the reason handles the case the instructions didn't foresee. Put long detail in `references/` files that the body tells the agent when to read, and anything deterministic in `scripts/`.

**Docs/README.md's changelog** records changes to what the docs say. A change of substance (a section added, a position changed, a doc removed) gets a row; a typo or link fix doesn't. If the branch already added a row, extend it. Otherwise add one and bump the minor version, as `/decision` does.

## Keeping docs fresh

- **Change docs in the same change as the code.** Before you finish a code change, search `Docs/`, README.md, CONTRIBUTING.md and CLAUDE.md for the names, commands and paths you changed.
- **A doc that disagrees with DECISIONS.md is stale.** If your change caused the disagreement, fix it in the same PR (CLAUDE.md). If it was already stale, report it to the user instead (SKILL.md, "Fix what your change breaks").
- **Delete what is wrong** rather than marking it obsolete. Git keeps the history. The exception is reasoning worth keeping, which gets a superseded note, as NAMING.md does: `> **Superseded in part (D-30):** ...`
- **Describe what exists.** Planned work is labelled as planned and names its milestone or Q-id. Don't describe a design as built.
- **Say when a doc is partial.** "This covers the M0 modules only" is better than silence, because the reader then knows to look elsewhere.
