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
- `main` refuses a merge until `fast-checks`, `check-privacy` and `conventional-title` pass (D-44). It does not yet require `build-and-test` (D-45), so check that one yourself: if it is red, read the log before you merge.
- If a `CI` job stays queued, the self-hosted Mac is asleep, off or signed out. The job starts when the runner is back, and GitHub drops it after 24 hours.
- Merge by **squash** only. The PR title becomes the commit header on `main`, so it is held to the commit rules. Commits on the branch can be messy.
- Fill in [the template](.github/pull_request_template.md). The Privacy section is never deleted.
- Review your own diff before asking for review.

## Build and test

You need Xcode 27.3, the version CI pins (D-45), and the iOS 27.0 simulator runtime, the oldest iOS the app supports (D-10). Xcode 27.3 doesn't include that runtime: add it in Xcode's Settings, under Components. A different Xcode can report different warnings, and warnings fail the build. If you have several, select 27.3 with `xcode-select` or `DEVELOPER_DIR`. The tests run on an iPhone 18 Pro simulator unless you set `CI_DESTINATION`, which the header of `scripts/ci.sh` describes.

Run `scripts/ci.sh` before you push. The `CI` workflow runs the same script as two jobs, `scripts/ci.sh fast` and `scripts/ci.sh simulator`, and its comments say what each step checks; [PROCESS.md's Gates](Docs/PROCESS.md#gates) says why. Fix formatting with `xcrun swift-format format -i --recursive Sources Tests WhisperApp Package.swift`.

## Set up the CI runner

These steps make a Mac the self-hosted runner for the `CI` workflow. [ADR-019](Docs/ADR/019-self-hosted-ci-runner.md) says why each limit exists. Do them in order: the limits come before the runner is registered. You need an admin account on the Mac and on the repo.

1. In the repo's settings, under Actions, General, set "Approval for running fork pull request workflows from contributors" to **Require approval for all external contributors**.
2. Install Xcode 27.3 and the iOS 27.0 simulator runtime. Then finish Xcode's setup for every account, and give it the path that `ci.yml` pins, which is also its path on GitHub's hosted image. If your copy of Xcode has another name, change the first path of the last command.

   ```bash
   sudo xcode-select -s /Applications/Xcode-27.3.0.app
   ```

   ```bash
   sudo xcodebuild -license accept
   ```

   ```bash
   sudo xcodebuild -runFirstLaunch
   ```

   ```bash
   sudo ln -s /Applications/Xcode-27.3.0.app /Applications/Xcode_27.3.app
   ```

3. In System Settings, under Users & Groups, add a **Standard** user named `whisper-ci`. Don't sign it in to an Apple Account, GitHub or anything else.
4. Close your home folder to other accounts. macOS lets every local user in the `staff` group read it by default.

   ```bash
   chmod 700 ~
   ```

5. From the root of an up-to-date `main` checkout, install the job check where the runner's account can't change it.

   ```bash
   sudo install -d -o root -g wheel -m 755 /usr/local/libexec/whisper
   ```

   ```bash
   sudo install -o root -g wheel -m 755 scripts/check-runner-job.sh /usr/local/libexec/whisper/
   ```

6. Switch to the `whisper-ci` account with fast user switching. In the repo's settings, under Actions, Runners, choose New self-hosted runner, macOS, ARM64. In a terminal in the `whisper-ci` account, run the download, checksum and extract commands it shows.
7. Before you configure the runner, point it at the job check. Run this in the runner's folder.

   ```bash
   echo 'ACTIONS_RUNNER_HOOK_JOB_STARTED=/usr/local/libexec/whisper/check-runner-job.sh' >> .env
   ```

   Check that the line is there. If this prints nothing, the Mac refuses no jobs, so don't start the runner.

   ```bash
   grep ACTIONS_RUNNER_HOOK_JOB_STARTED .env
   ```

8. Run the `./config.sh` command from the same page, adding `--name whisper-mac --labels whisper-mac`. The page's token expires after an hour. Skip the page's last command, `./run.sh`: it runs only until its terminal closes, and the service in the next step replaces it.
9. Install and start the runner's service, which also starts each time `whisper-ci` signs in.

   ```bash
   ./svc.sh install && ./svc.sh start
   ```

   Then run `./svc.sh status`. Under "Started:", the first item must be a number, the service's process ID. A `-` there means the service is loaded but not running. In that case, or after any change to `.env`, restart it. `start` alone does nothing to a loaded service.

   ```bash
   ./svc.sh stop && ./svc.sh start
   ```

10. Switch back to your own account and leave `whisper-ci` signed in. After a restart, sign in to it once.

Check the runner before you rely on it:

- Re-run a `CI` job. Its "Set up runner" step says `This Mac accepted the job.` If that step is missing, stop the runner: the job check isn't connected, and nothing on the Mac refuses a job.
- Prove a refusal. Install a copy of the check with `owner` set to another name, then re-run a pull request's `build-and-test` job. It must fail in seconds, with every step after "Set up runner" still pending, including "Keep the test results", which is marked `if: failure()`. GitHub shows no log or reason for a refused job, because the check kills the process that sends them. Install the real check again afterwards: until then the Mac refuses every job.

Keep it safe:

- **Never approve a fork's workflow run without reading its diff**, above all `.github/workflows/`, `scripts/` and `Package.swift`.
- After `scripts/check-runner-job.sh` changes on `main`, repeat step 5. Both runners use that one copy.
- For an Xcode upgrade, install it and add its symlink as in step 2, then change `DEVELOPER_DIR` in `ci.yml` and the version in this file in the same PR.
- Job logs and test results are public, and they show the Mac's name.

### Add LedgerKit's runner

LedgerKit's CI uses the same Mac (D-46). GitHub registers a runner to one repo, so LedgerKit needs its own, in its own folder. Finish the steps above first.

1. Repeat step 1 in LedgerKit's settings, and step 5 so that the installed check knows LedgerKit.
2. In the `whisper-ci` account, make the folder. Run the download, checksum and extract commands from LedgerKit's New self-hosted runner page inside it, leaving out the page's own `mkdir`.

   ```bash
   mkdir ~/actions-runner-ledgerkit && cd ~/actions-runner-ledgerkit
   ```

3. Repeat steps 7 to 9 in that folder, with `--name ledgerkit-mac --labels ledgerkit-mac`.
4. Check that this account has an iPhone simulator on iOS 27.0 and one on iOS 27.2 or later. LedgerKit's simulator job fails without both.

   ```bash
   xcrun simctl list devices available
   ```

5. Once LedgerKit's `ci.yml` limits `CI_RUNNER` to trusted jobs on its `main`, send those jobs to the Mac. Run this from your own account.

   ```bash
   gh variable set CI_RUNNER -R AJScanlan/LedgerKit --body ledgerkit-mac
   ```

6. Re-run a LedgerKit `CI` job and look for `This Mac accepted the job.` in its "Set up runner" step.

To send LedgerKit back to hosted runners, set `CI_RUNNER` to `xcode-27`.

### Remove a runner

To stop using Whisper's runner, run `./svc.sh stop && ./svc.sh uninstall` in its folder, remove it in the repo's Runners settings, and set `runs-on` in `ci.yml` back to `xcode-27`.

## Agent hooks

`.claude/settings.json` turns rules that must hold every time into Claude Code hooks (PROCESS.md, Gates). The scripts live in `.claude/hooks/`:

- `guard-bash.sh` blocks `--no-verify`, `git commit -n` and any change to `core.hooksPath` other than `.githooks`.
- `guard-files.sh` asks before an edit adds a package to `Package.swift`, or touches `Package.resolved`, `scripts/dependency-allowlist.txt`, entitlements, `PrivacyInfo.xcprivacy`, `Info.plist`, or the gates themselves (`.githooks/`, `scripts/check-*.sh`, `scripts/test-check-*.sh`, `.claude/hooks/`, `.claude/settings.json`, `.claude/settings.local.json`, `.github/workflows/`). Skills in `.claude/skills/` are not gates, so edits to them pass without a prompt.
- `privacy-scan.sh` runs `scripts/check-privacy.sh`, which checks for networking outside NetworkEgress (VR-5), telemetry SDKs (D-9), and unredacted logging (SP-3). After an Edit or Write it scans that file. After a Bash command, whether it succeeds or fails, it scans every Swift file the branch changes, because a heredoc, `sed -i` or script can write any file and the tool call doesn't say which: commits since `origin/main`, staged and unstaged edits, and untracked files. A finding goes back to Claude to fix straight away. Run `scripts/check-privacy.sh` yourself with no arguments to scan every tracked Swift file.

A line that must break a privacy rule carries `// privacy-check: allow <rule> <why>`, so a reviewer can grep for every exception.

Hooks see only Claude's own tool calls, so a file changed by hand or by another tool escapes them. The `Privacy` workflow closes that gap. On every pull request and push to `main` it runs two self-tests for this: `scripts/test-check-privacy.sh` proves the checker still catches known violations, and `scripts/test-check-privacy-hook.sh` proves the hook catches Swift written through Bash, Edit and Write. Then it scans every tracked Swift file.
