#!/usr/bin/env bash
# Static privacy checks on Swift sources. The Claude Code PostToolUse hook
# (.claude/hooks/privacy-scan.sh) runs it on each Swift file an agent edits,
# and on the branch's changed Swift files after every agent Bash command.
# The Privacy workflow (.github/workflows/privacy.yml) runs it on every pull
# request and push to main, so both enforce one definition.
#
#   scripts/check-privacy.sh                   # every tracked .swift file
#   scripts/check-privacy.sh path/to/File.swift ...
#
# Rules, each tied to a requirement or decision:
#   egress     Networking imports or APIs outside Sources/NetworkEgress/
#              (VR-5, NFR-8)
#   telemetry  Analytics or crash-reporting SDK imports, anywhere (D-9)
#   log        privacy: .public, %{public}, NSLog, print or debugPrint in
#              shipping code (SP-3; CLAUDE.md: Logger with private
#              interpolation)
#
# A line that must break a rule carries a marker that a reviewer can grep:
#   // privacy-check: allow <rule> <why>
# for example
#   logger.debug("\(count, privacy: .public) events") // privacy-check: allow log count only, no content
#
# Exit 0 when clean, 1 with one "path:line: rule: text" per finding.
set -euo pipefail

root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"

if (( $# > 0 )); then
  files=("$@")
else
  files=()
  while IFS= read -r f; do files+=("$f"); done < <(git -C "$root" ls-files --full-name '*.swift' | sed "s|^|$root/|")
fi

egress_imports='^[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*import[[:space:]]+(class[[:space:]]+|struct[[:space:]]+|enum[[:space:]]+|func[[:space:]]+)?(Network|CFNetwork|WebKit|SafariServices|MultipeerConnectivity|AuthenticationServices)([.[:space:]]|$)'
egress_apis='(^|[^A-Za-z0-9_])(URLSession|NWConnection|NWListener|NWBrowser|NWPathMonitor|WKWebView|SFSafariViewController|ASWebAuthenticationSession|CFStreamCreatePairWithSocket|CFSocketCreate)([^A-Za-z0-9_]|$)'
telemetry='^[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*import[[:space:]]+(Firebase[A-Za-z]*|Crashlytics|Sentry[A-Za-z]*|Mixpanel|Amplitude[A-Za-z]*|Segment|Datadog[A-Za-z]*|Bugsnag|AppCenter[A-Za-z]*|TelemetryDeck|TelemetryClient|PostHog|Instabug|Countly|NewRelic|Embrace[A-Za-z]*)([.[:space:]]|$)'
log_public='privacy:[[:space:]]*\.public|%\{public\}'
log_calls='(^|[^A-Za-z0-9_.])(NSLog|print|debugPrint)[[:space:]]*\('

status=0
report() { printf '%s:%s: %s: %s\n' "$1" "$2" "$3" "$4" >&2; status=1; }
allowed() { [[ "$line" =~ privacy-check:[[:space:]]*allow[[:space:]]+$1([[:space:]]|$) ]]; }

for file in ${files[@]+"${files[@]}"}; do
  [[ "$file" == *.swift && -f "$file" ]] || continue
  [[ "$file" == /* ]] || file="$PWD/$file"
  rel="${file#"$root"/}"

  in_egress=false
  [[ "$rel" == Sources/NetworkEgress/* || "$rel" == Tests/NetworkEgressTests/* ]] && in_egress=true
  shipping=true
  [[ "$rel" == Tests/* || "$rel" == */Tests/* || "$rel" == EvalSuite/* ]] && shipping=false

  n=0
  while IFS= read -r line || [[ -n "$line" ]]; do
    n=$((n + 1))
    trimmed="${line#"${line%%[![:space:]]*}"}"
    [[ "$trimmed" == //* ]] && continue

    if ! $in_egress && ! allowed egress; then
      if [[ "$line" =~ $egress_imports ]] || [[ "$line" =~ $egress_apis ]]; then
        report "$rel" "$n" egress "networking outside Sources/NetworkEgress (VR-5): $trimmed"
      fi
    fi

    if [[ "$line" =~ $telemetry ]] && ! allowed telemetry; then
      report "$rel" "$n" telemetry "analytics or crash-reporting SDK (D-9): $trimmed"
    fi

    if $shipping && ! allowed log; then
      if [[ "$line" =~ $log_public ]]; then
        report "$rel" "$n" log "public log interpolation (SP-3); use the default private, or mark the line: $trimmed"
      elif [[ "$line" =~ $log_calls ]]; then
        report "$rel" "$n" log "NSLog/print logs without redaction (SP-3); use Logger: $trimmed"
      fi
    fi
  done <"$file"
done

if (( status != 0 )); then
  printf 'Privacy check failed. Rules and the allow marker: scripts/check-privacy.sh\n' >&2
fi
exit "$status"
