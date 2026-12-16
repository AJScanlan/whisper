<!--
Title: a Conventional Commits header, because it becomes the squash commit on main.
  feat(chat): stream tokens into the transcript
Delete any section that doesn't apply, but never "Privacy". Comments like this one don't render.
-->

## Why

<!-- The problem or goal in a sentence or two. Link the requirement, decision or issue: FR-3, D-26, ADR-004, #12. -->

## What changed

<!-- How it works, the tradeoffs you chose, and anything you rejected. Bullets are fine. -->

## Review guide

<!-- Where to start, what needs a close look, and what you'd like feedback on. Say if any part is generated or mechanical. -->

## Privacy

<!-- Answer every line. Explain any "yes" in a sentence. -->

- Network egress outside `NetworkEgress`: no
- New or upgraded dependency (needs an ADR and a bill of materials entry): no
- Change to what is stored, logged, exported or excluded from backups: no
- Change to keys, encryption or deletion: no

## Testing

<!-- What you ran and on what: unit tests, EvalSuite (with before and after scores), device and OS. Steps a reviewer can repeat. -->

## Screenshots

<!-- UI changes only. Before and after, light and dark, at the largest Dynamic Type size if layout changed. -->

## Checklist

- [ ] Title is a Conventional Commits header; breaking changes use `!` and explain the break in "What changed"
- [ ] Builds with zero warnings and tests pass locally
- [ ] Docs, ADRs and CLAUDE.md are updated where this changes them
