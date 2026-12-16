#!/usr/bin/env bash
# Reads Docs/DECISIONS.md and Docs/ADR/ and answers the questions the
# /decision skill must never guess at.
#
#   ledger.sh next          next free D-id, Q-id and ADR number
#   ledger.sh check         ledger consistency; exit 1 on any problem
#   ledger.sh refs <ID>...  every line in the repo's docs that cites an ID,
#                           e.g. refs D-21 Q8 ADR-006
#
# IDs are never reused or renumbered (Docs/README.md, Conventions), so
# "next" is always the highest ID ever written plus one, never a gap.
set -euo pipefail

root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
ledger="$root/Docs/DECISIONS.md"
adr_dir="$root/Docs/ADR"

# IDs defined as rows of the decision log and the open-questions table.
d_ids() { sed -nE 's/^\| D-([0-9]+) \|.*/\1/p' "$ledger"; }
q_ids() { sed -nE 's/^\| Q([0-9]+) \|.*/\1/p' "$ledger"; }
adr_nums() {
  for f in "$adr_dir"/[0-9][0-9][0-9]-*.md; do
    [[ -e "$f" ]] || continue
    n="$(basename "$f")"; echo "$((10#${n%%-*}))"
  done
}
max_of() { sort -n | tail -1; }

# The sentence in DECISIONS.md that states the next IDs.
stated_next() {
  sed -nE 's/.*The next ID is D-([0-9]+); the next question is Q([0-9]+)\..*/\1 \2/p' "$ledger"
}

cmd_next() {
  local d q a
  d=$(( $(d_ids | max_of) + 1 ))
  q=$(( $(q_ids | max_of) + 1 ))
  a=$(( $(adr_nums | max_of) + 1 ))
  printf 'D-%d\nQ%d\nADR-%03d\n' "$d" "$q" "$a"
  read -r sd sq <<<"$(stated_next)"
  if [[ "$sd" != "$d" || "$sq" != "$q" ]]; then
    printf 'warning: DECISIONS.md states D-%s and Q%s; run "ledger.sh check"\n' "$sd" "$sq" >&2
  fi
}

problems=0
problem() { printf 'problem: %s\n' "$1" >&2; problems=$((problems + 1)); }

cmd_check() {
  local dups ids n prev sd sq want_d want_q

  # 1. No ID appears twice.
  dups="$(d_ids | sort -n | uniq -d)"
  [[ -z "$dups" ]] || problem "duplicate D-ids: $(printf 'D-%s ' $dups)"
  dups="$(q_ids | sort -n | uniq -d)"
  [[ -z "$dups" ]] || problem "duplicate Q-ids: $(printf 'Q%s ' $dups)"

  # 2. The decision log is newest first.
  prev=""
  for n in $(d_ids); do
    if [[ -n "$prev" ]] && (( n >= prev )); then
      problem "decision log not newest first: D-$n comes after D-$prev"
    fi
    prev="$n"
  done

  # 3. The stated next IDs match the table.
  want_d=$(( $(d_ids | max_of) + 1 ))
  want_q=$(( $(q_ids | max_of) + 1 ))
  read -r sd sq <<<"$(stated_next)"
  if [[ -z "${sd:-}" ]]; then
    problem 'DECISIONS.md lost the sentence "The next ID is D-N; the next question is QN."'
  else
    [[ "$sd" == "$want_d" ]] || problem "DECISIONS.md says the next ID is D-$sd, but the log reaches D-$((want_d - 1)): it should say D-$want_d"
    [[ "$sq" == "$want_q" ]] || problem "DECISIONS.md says the next question is Q$sq, but the table reaches Q$((want_q - 1)): it should say Q$want_q"
  fi

  # 4. Every "superseded by D-n" names a later decision that exists.
  ids=" $(d_ids | tr '\n' ' ') "
  while IFS='|' read -r row target; do
    [[ "$ids" == *" $target "* ]] || problem "D-$row says it is superseded by D-$target, which is not in the log"
    (( target > row )) || problem "D-$row is superseded by D-$target, an earlier decision"
  done < <(sed -nE 's/^\| D-([0-9]+) \|.*[Ss]uperseded by D-([0-9]+).*/\1|\2/p' "$ledger")

  # 5. Every D-id cited anywhere in the docs exists in the log.
  while IFS=: read -r file line id; do
    [[ "$ids" == *" ${id#D-} "* ]] || problem "$file:$line cites $id, which is not in the decision log"
  done < <(cd "$root" && grep -rnoE 'D-[0-9]+' Docs CLAUDE.md CONTRIBUTING.md README.md 2>/dev/null |
             grep -v '^Docs/DECISIONS.md:' | sort -u)

  # 6. ADRs: the index lists every file, and every ADR-NNN cited exists.
  for n in $(adr_nums); do
    grep -qE "^\| \[$(printf '%03d' "$n")\]\($(printf '%03d' "$n")-" "$adr_dir/README.md" ||
      problem "Docs/ADR/README.md does not list ADR-$(printf '%03d' "$n")"
  done
  local adrs=" $(adr_nums | tr '\n' ' ') "
  while IFS=: read -r file line id; do
    n=$((10#${id#ADR-}))
    [[ "$adrs" == *" $n "* ]] || problem "$file:$line cites $id, which has no file in Docs/ADR"
  done < <(cd "$root" && grep -rnoE 'ADR-[0-9]{3}' Docs CLAUDE.md CONTRIBUTING.md README.md 2>/dev/null |
             grep -v 'TEMPLATE.md' | sort -u)

  # 7. An ADR's decision-log line names D-ids that exist.
  for f in "$adr_dir"/[0-9][0-9][0-9]-*.md; do
    [[ -e "$f" ]] || continue
    for id in $(sed -nE 's/^- \*\*Decision log\*\*: (.*)/\1/p' "$f" | grep -oE 'D-[0-9]+' || true); do
      [[ "$ids" == *" ${id#D-} "* ]] || problem "$(basename "$f") names $id in its decision log, which does not exist"
    done
  done

  if (( problems > 0 )); then
    printf '%d problem(s) in the decision ledger.\n' "$problems" >&2
    exit 1
  fi
  printf 'Ledger consistent: D-1..D-%d, Q1..Q%d, ADR-001..ADR-%03d. Next: D-%d, Q%d, ADR-%03d.\n' \
    $((want_d - 1)) $((want_q - 1)) "$(adr_nums | max_of)" "$want_d" "$want_q" $(( $(adr_nums | max_of) + 1 ))
}

cmd_refs() {
  (( $# > 0 )) || { echo 'usage: ledger.sh refs <ID>...' >&2; exit 2; }
  local id pattern
  for id in "$@"; do
    # Match the ID as a whole word, so D-2 does not match D-26.
    pattern="(^|[^A-Za-z0-9-])${id}([^0-9]|$)"
    # ADRs are also cited by link, as [006](006-...) or ADR/006-....
    if [[ "$id" =~ ^ADR-([0-9]{3})$ ]]; then
      pattern="$pattern|\[${BASH_REMATCH[1]}\]\(|(^|/)${BASH_REMATCH[1]}-[a-z]"
    fi
    printf '== %s\n' "$id"
    (cd "$root" && grep -rnE "$pattern" Docs CLAUDE.md CONTRIBUTING.md README.md 2>/dev/null) || echo '(no citations)'
  done
}

case "${1:-}" in
  next) cmd_next ;;
  check) cmd_check ;;
  refs) shift; cmd_refs "$@" ;;
  *) echo 'usage: ledger.sh next | check | refs <ID>...' >&2; exit 2 ;;
esac
