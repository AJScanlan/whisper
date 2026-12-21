#!/usr/bin/env python3
"""Print the facts of one Claude Code session, for the retro skill.

Usage: evidence.py <session-id | path/to/session.jsonl>

Reads the session's transcript and prints what the user typed, interruptions,
compactions, failed tool calls and permission denials. Subagent records are
skipped. The transcript format is undocumented, so unknown records are ignored
rather than treated as errors.
"""

import json
import re
import sys
from collections import Counter
from datetime import datetime
from pathlib import Path

CONTINUED = "This session is being continued"
INTERRUPTED = "[Request interrupted by user"
DENIED = ("permission for this action was denied", "doesn't want to proceed", "user rejected")


def find_transcript(arg: str) -> Path:
    path = Path(arg).expanduser()
    if path.suffix == ".jsonl" and path.is_file():
        return path
    matches = list((Path.home() / ".claude" / "projects").glob(f"*/{arg}.jsonl"))
    if not matches:
        sys.exit(f"No transcript found for session {arg}")
    return matches[0]


def text_of(content) -> str:
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        return " ".join(b.get("text", "") for b in content if isinstance(b, dict))
    return ""


def one_line(text: str, limit: int) -> str:
    text = " ".join(text.split())
    return text if len(text) <= limit else text[: limit - 1] + "…"


def command(text: str) -> str | None:
    name = re.search(r"<command-name>(.*?)</command-name>", text, re.S)
    if not name:
        return None
    args = re.search(r"<command-args>(.*?)</command-args>", text, re.S)
    return f"{name.group(1).strip()} {args.group(1).strip() if args else ''}".strip()


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    path = find_transcript(sys.argv[1])

    tool_names: dict[str, str] = {}
    typed: list[str] = []
    interruptions = compactions = 0
    errors: Counter[str] = Counter()
    denials: list[str] = []
    tools_used: Counter[str] = Counter()
    first = last = None

    for line in path.open():
        try:
            record = json.loads(line)
        except json.JSONDecodeError:
            continue
        if record.get("isSidechain") or record.get("type") not in ("user", "assistant"):
            continue
        stamp = record.get("timestamp")
        if stamp:
            first = first or stamp
            last = stamp
        content = record.get("message", {}).get("content")
        blocks = [{"type": "text", "text": content}] if isinstance(content, str) else content or []

        if record["type"] == "assistant":
            for block in blocks:
                if block.get("type") == "tool_use":
                    tool_names[block["id"]] = block["name"]
                    tools_used[block["name"]] += 1
            continue

        for block in blocks:
            kind = block.get("type")
            if kind == "tool_result" and block.get("is_error"):
                name = tool_names.get(block.get("tool_use_id"), "?")
                message = one_line(text_of(block.get("content")), 160)
                if any(d in message.lower() for d in DENIED):
                    denials.append(f"{name}: {message}")
                else:
                    errors[f"{name}: {message}"] += 1
            elif kind == "text" and not record.get("isMeta"):
                text = block.get("text", "")
                stripped = text.lstrip()
                if stripped.startswith(INTERRUPTED):
                    interruptions += 1
                elif stripped.startswith(CONTINUED):
                    compactions += 1
                elif cmd := command(text):
                    typed.append(f"{when(stamp)} {cmd}")
                elif stripped.startswith("<") or stripped.startswith("Base directory for this skill"):
                    continue  # injected: notifications, reminders, skill bodies
                elif stripped:
                    typed.append(f"{when(stamp)} {one_line(text, 300)}")

    print(f"Transcript: {path}")
    if first and last:
        span = datetime.fromisoformat(last.replace("Z", "+00:00")) - datetime.fromisoformat(
            first.replace("Z", "+00:00")
        )
        print(f"Span: {when(first)} to {when(last)} ({span})")
    print(f"Compactions: {compactions}   Interruptions: {interruptions}")
    print(f"Tool calls: {sum(tools_used.values())} ({', '.join(f'{n} {c}' for n, c in tools_used.most_common(8))})")

    print(f"\n## Typed by the user ({len(typed)})")
    for entry in typed:
        print(f"- {entry}")
    print(f"\n## Failed tool calls ({sum(errors.values())})")
    for entry, count in errors.most_common():
        print(f"- {'%d× ' % count if count > 1 else ''}{entry}")
    print(f"\n## Permission denials ({len(denials)})")
    for entry in denials:
        print(f"- {entry}")


def when(stamp: str | None) -> str:
    return stamp[5:16].replace("T", " ") if stamp else "?"


if __name__ == "__main__":
    main()
