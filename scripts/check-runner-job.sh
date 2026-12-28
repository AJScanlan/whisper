#!/bin/bash
# Decides whether the self-hosted CI Mac may run a job, and kills the job if
# not (D-45, ADR-019). The Mac has one runner for Whisper and one for
# LedgerKit, and both use this check (D-46).
#
# Both repos are public, so a fork's pull request can carry its own ci.yml that
# asks for this Mac. Nothing in the repo can stop that, so the check runs on
# the Mac: each runner calls an installed, root-owned copy of this file before
# a job's first step, through ACTIONS_RUNNER_HOOK_JOB_STARTED. After editing
# this file, install it again (CONTRIBUTING.md, Set up the CI runner).
#
# It allows a job only if AJScanlan triggered it, by a push to one of the two
# repos or by a pull request whose branch is in the same repo. LedgerKit may
# also run scheduled and manual jobs, which only ever run code from its own
# branches. Anything else, including an event it can't read, is refused.
#
# Exiting 1 is not enough to refuse. The runner marks the job failed, but
# still runs every step that says `if: always()`. So a refusal kills the
# parent process, Runner.Worker, which runs the steps.
#
# Usage: called by the runner, with no arguments. Reads GITHUB_REPOSITORY,
# GITHUB_ACTOR, GITHUB_EVENT_NAME and GITHUB_EVENT_PATH.
# Exit status: 0 if the job may run.
set -uo pipefail
PATH=/usr/bin:/bin

repository=${GITHUB_REPOSITORY:-}
owner=AJScanlan

# Kills the job, giving the reason in $1. The pause lets the runner send the
# message to GitHub first; no step can start while this script is running.
refuse() {
    echo "::error::This Mac refused the job: $1 (D-45)"
    sleep 2
    kill -KILL "$PPID"
    exit 1
}

case "$repository" in
    AJScanlan/whisper | AJScanlan/LedgerKit) ;;
    *) refuse "it is not from a repo this Mac serves" ;;
esac
[ "${GITHUB_ACTOR:-}" = "$owner" ] || refuse "$owner did not trigger it"

case "$repository:${GITHUB_EVENT_NAME:-}" in
    *:push) ;;
    *:pull_request)
        # Empty if the fork was deleted or the payload can't be read.
        head=$(jq -r '.pull_request.head.repo.full_name // ""' "${GITHUB_EVENT_PATH:-}") || head=
        [ "$head" = "$repository" ] || refuse "its branch is not in $repository"
        ;;
    AJScanlan/LedgerKit:schedule | AJScanlan/LedgerKit:workflow_dispatch) ;;
    *) refuse "this event may not run here" ;;
esac

echo "This Mac accepted the job."
