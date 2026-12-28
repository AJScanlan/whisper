# ADR-019: CI runs on a self-hosted Mac, for trusted jobs only

- **Status**: Accepted
- **Date**: 2026-12-27
- **Decision log**: D-45
- **Credence**: 65%

> **Extended (D-46):** the Mac also runs LedgerKit's CI, through a second runner in the same account. The job check covers both repos, and admits LedgerKit's scheduled and manual jobs.

## Context

The M0 gate needs CI green on every commit, and GitHub's hosted `xcode-27` runner can't deliver that. In the 20 `CI` runs up to 25 December 2026, 11 of 26 jobs were cancelled after about 15 minutes because no hosted runner picked them up. Two more ran out of time on an image that stays overloaded once a simulator boots ([actions/runner-images#15553](https://github.com/actions/runner-images/issues/15553)).

ADR-010 rejected a self-hosted Mac because the repo would go public (D-29), and it now has. GitHub says self-hosted runners should [almost never be used for public repositories](https://docs.github.com/en/actions/reference/security/secure-use#hardening-for-self-hosted-runners): anyone can open a pull request, and a pull request runs its own copy of the workflow. So no condition in `ci.yml` can keep a fork off the Mac, because the fork can delete it.

Trusted jobs carry risk too. A build runs macro code from TCA's packages (D-38), so a compromised dependency would run on the Mac (A7).

## Decision

Both `CI` jobs run on Alexander's Mac when AJScanlan pushes to `main` or to a pull request branch in this repo. Every other job runs on the hosted runner. `ci.yml` does that routing, and three limits outside the repo's reach enforce it:

1. **GitHub's approval setting.** No outside contributor's workflow starts until Alexander approves it. The default asks only for first-time contributors.
2. **A check on the Mac.** `scripts/check-runner-job.sh`, installed as root, runs before each job's first step. It refuses any job that isn't AJScanlan's from this repo, and kills the runner's worker process. Exiting with an error isn't enough, because the runner still runs steps marked `if: always()`.
3. **A separate macOS account.** The runner's standard user has no credentials and can't read Alexander's home folder. Its simulators are its own, too.

`DEVELOPER_DIR` pins Xcode 27.3 under the name GitHub's hosted image uses, so one pin serves both runners. Tests stay on the iOS 27.0 simulator, the minimum OS (D-10).

## Alternatives

- **Stay on hosted runners and re-run.** No risk to the Mac. Rejected because half the recent jobs failed for reasons no change here can fix.
- **Run `scripts/ci.sh` by hand and post a commit status.** The safest option, since GitHub never sends code to the Mac. Rejected for now because someone has to remember to run it, and a status could then vouch for code that wasn't tested. It is the fallback if this trial goes badly.
- **A fresh macOS virtual machine per job.** The strongest isolation. Rejected because this Mac has 16 GB of memory and less than 50 GB of free disk, too little for a second macOS with Xcode.
- **One-job (ephemeral) runners.** Each needs a new registration, so an admin credential must be on hand. Without a fresh machine, files left in the account survive anyway.
- **The runner under Alexander's own account.** Less to set up. Rejected because any job could then read his files, SSH keys and GitHub login.

## Consequences

- Jobs wait for the Mac instead of failing after 15 minutes. They also wait when it is asleep, off or signed out of the runner's account, and GitHub drops them after 24 hours.
- One runner takes one job at a time, so the two halves run in turn, and builds compete with Alexander's own work.
- The runner's account keeps files between jobs. Code that gets in once can stay, read later jobs, and reach the internet, the home network and services listening on the Mac. The limits above reduce the chance; they don't contain it.
- The first two limits are set up by hand, so nothing in the repo proves they are in place. The steps and checks are in [CONTRIBUTING.md](../../CONTRIBUTING.md#set-up-the-ci-runner).
- A fork's `build-and-test` still runs on the overloaded hosted image and may time out.

## Revisit if

- actions/runner-images#15553 is fixed and hosted jobs are picked up reliably for two weeks.
- Someone else gets write access, or outside pull requests become regular.
- The check ever refuses a job that GitHub's approval setting should have held.
- A dependency or an action this repo uses is reported compromised.
