# Contributing

## Commits

Every commit header and every PR title follows [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/):

```
<type>[(scope)][!]: <description>

[body]

[footers]
```

**Types**

| Type | Use for |
| --- | --- |
| `feat` | A capability the user or a module's API gains |
| `fix` | A bug fix |
| `perf` | Faster, smaller or less memory with no behaviour change |
| `refactor` | Restructuring with no behaviour change |
| `test` | Tests or eval cases only |
| `docs` | Docs, ADRs, CLAUDE.md, comments |
| `build` | Package.swift, Xcode project, dependencies, scripts |
| `ci` | Workflows and CI config |
| `chore` | Anything else that ships no code, such as .gitignore or tooling config |
| `revert` | Reverting an earlier commit; the body names its hash |
| `style` | Formatting only |

**Scope** is optional and names one module in lower-case kebab case: `domain`, `inference`, `storage`, `model-delivery`, `network-egress`, `design-system`, `eval-suite`, `labs`, `chat`, `library`, `models`, `settings`, `app`. Use `adr` for decision records and `deps` for dependency bumps. If a change spans several modules, leave the scope out rather than list them.

**Description:** imperative mood ("add", not "added"), lower-case first word unless it is a name such as LedgerKit, no full stop. The whole header stays within 72 characters.

**Body:** explain why the change was made, and what it was before if that isn't obvious. Wrap at 72 characters.

**Breaking changes:** put `!` before the colon and add a `BREAKING CHANGE:` footer saying what breaks and how to migrate. In this app that covers changes to the on-disk event format, the key hierarchy, the export format and a module's public API.

**Footers** use git trailer format: `Refs: D-26`, `Closes: #12`, `Co-Authored-By: Name <email>`.

```
feat(storage)!: encrypt event payloads per conversation

Payloads were plaintext under file protection only. Each conversation
now has its own CryptoKit key, so deleting the key shreds its events.

BREAKING CHANGE: stores from before this change can't be opened. Delete
the app's development store; there is no conversion.
Refs: D-43, ADR-018
```

**Enforcement:** `scripts/check-commit-msg.sh` is the only definition of these rules.

- Locally: run `git config core.hooksPath .githooks` once per clone to turn on the `commit-msg` hook.
- On GitHub: the `PR title` workflow checks every PR title.

## Issues

- File work with [the Task template](.github/ISSUE_TEMPLATE/task.md), on the web or with `gh issue create --template Task`. Its "Done when" items must pass or fail without judgement.
- Set the milestone (M0 to M5) whose gate the work moves, as in [the roadmap](Docs/ROADMAP.md).
- The PR that finishes an issue closes it with a `Closes: #12` footer.

## Pull requests

- One purpose per PR. A refactor needed for a feature goes in its own PR, first.
- `main` refuses a merge until `fast-checks`, `check-privacy` and `conventional-title` pass (D-44). It does not yet require `build-and-test`, so check that one yourself: if it is red, read the log before you merge.
- Merge by **squash** only. The PR title becomes the commit header on `main`, so it is held to the commit rules. Commits on the branch can be messy.
- Fill in [the template](.github/pull_request_template.md). The Privacy section is never deleted.
- Review your own diff before asking for review.

## Build and test

You need Xcode 27.0, the version CI pins (D-32), and its iOS 27.0 simulator runtime. A different Xcode can report different warnings, and warnings fail the build. If you have several, select 27.0 with `xcode-select` or `DEVELOPER_DIR`. The tests run on an iPhone 18 Pro simulator unless you set `CI_DESTINATION`, which the header of `scripts/ci.sh` describes.

Run `scripts/ci.sh` before you push. The `CI` workflow runs the same script as two jobs, `scripts/ci.sh fast` and `scripts/ci.sh simulator`, and its comments say what each step checks; [PROCESS.md's Gates](Docs/PROCESS.md#gates) says why. Fix formatting with `xcrun swift-format format -i --recursive Sources Tests WhisperApp Package.swift`.

## Agent hooks

`.claude/settings.json` turns rules that must hold every time into Claude Code hooks (PROCESS.md, Gates). The scripts live in `.claude/hooks/`:

- `guard-bash.sh` blocks `--no-verify`, `git commit -n` and any change to `core.hooksPath` other than `.githooks`.
- `guard-files.sh` asks before an edit adds a package to `Package.swift`, or touches `Package.resolved`, `scripts/dependency-allowlist.txt`, entitlements, `PrivacyInfo.xcprivacy`, `Info.plist`, or the gates themselves (`.githooks/`, `scripts/check-*.sh`, `scripts/test-check-*.sh`, `.claude/hooks/`, `.claude/settings.json`, `.claude/settings.local.json`, `.github/workflows/`). Skills in `.claude/skills/` are not gates, so edits to them pass without a prompt.
- `privacy-scan.sh` runs `scripts/check-privacy.sh`, which checks for networking outside NetworkEgress (VR-5), telemetry SDKs (D-9), and unredacted logging (SP-3). After an Edit or Write it scans that file. After a Bash command, whether it succeeds or fails, it scans every Swift file the branch changes, because a heredoc, `sed -i` or script can write any file and the tool call doesn't say which: commits since `origin/main`, staged and unstaged edits, and untracked files. A finding goes back to Claude to fix straight away. Run `scripts/check-privacy.sh` yourself with no arguments to scan every tracked Swift file.

A line that must break a privacy rule carries `// privacy-check: allow <rule> <why>`, so a reviewer can grep for every exception.

Hooks see only Claude's own tool calls, so a file changed by hand or by another tool escapes them. The `Privacy` workflow closes that gap. On every pull request and push to `main` it runs two self-tests: `scripts/test-check-privacy.sh` proves the checker still catches known violations, and `scripts/test-check-privacy-hook.sh` proves the hook catches Swift written through Bash, Edit and Write. Then it scans every tracked Swift file.
