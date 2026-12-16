# ADR-007: Native Markdown rendering with no remote loads

- **Status**: Proposed
- **Date**: 2026-12-16
- **Decision log**: —
- **Credence**: 85%

## Context

Rendered Markdown that fetches an attacker URL can carry data out (threat T7, [Markdown exfiltration](https://simonwillison.net/tags/exfiltration-attacks)). SP-8 requires native attributed text with no remote images and no automatic links.

## Decision

Render model output as native `AttributedString` Markdown in DesignSystem, with remote loading disabled. No web views.

## Alternatives

A web-view renderer: richer formatting, but a script and exfiltration surface.

## Consequences

Some Markdown features (tables, images) render plainly or not at all. Closes the rendering half of the lethal trifecta by construction.

## Revisit if

A Must requirement needs rendering that `AttributedString` can't do safely.
