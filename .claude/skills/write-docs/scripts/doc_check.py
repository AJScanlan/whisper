#!/usr/bin/env python3
"""Mechanical checks for Whisper's documentation, used by the write-docs skill.

Usage, from the repo root:
  doc_check.py md [PATH ...]     Markdown: broken relative links and anchors
                                 (errors), house-style warnings. With no
                                 PATH, checks every tracked *.md file.
  doc_check.py swift [PATH ...]  Swift: runs swift-format lint with the
                                 documentation rules turned on, from a
                                 temporary copy of .swift-format, so the
                                 repo's own gate is unchanged. With no PATH,
                                 checks Sources, WhisperApp and Package.swift.
                                 Skips `body` and operators, which are
                                 usually protocol witnesses.

Exit status is 1 if any error was found, else 0. Warnings never fail: they
point at text a writer should look at, and some will be fine as written.
"""

import json
import os
import re
import subprocess
import sys
import tempfile

FENCE = re.compile(r"^\s*(```|~~~)")
HEADING = re.compile(r"^(#{1,6})\s+(.*?)\s*#*\s*$")
INLINE_LINK = re.compile(r"(?<!!)\[([^\]]*)\]\((<[^>]+>|[^)\s]+)(?:\s+\"[^\"]*\")?\)")
REF_DEF = re.compile(r"^\s*\[[^\]]+\]:\s*(\S+)")
HTML_ID = re.compile(r"<a\s+(?:id|name)=\"([^\"]+)\"", re.I)
INLINE_CODE = re.compile(r"`[^`]*`")

# Words the style sources (Google, Microsoft, GOV.UK) flag as filler,
# condescension or needless formality.
FILLER = re.compile(
    r"\b(simply|just|easy|easily|obviously|clearly|basically|please note|note that|"
    r"in order to|utili[sz]e|leverage|a number of|at this point in time|"
    r"it should be noted)\b",
    re.I,
)
# American spellings that have crept into British-English docs before.
US_SPELLING = re.compile(r"\b(behavior\w*|analyz\w+|organiz\w+|prioritiz\w+|summariz\w+|recogniz\w+)\b")
WEAK_LINK_TEXT = re.compile(r"^(here|this|link|click here|this page|this doc)$", re.I)
LONG_SENTENCE_WORDS = 30


def tracked_markdown():
    out = subprocess.run(["git", "ls-files", "*.md"], capture_output=True, text=True, check=True)
    return [p for p in out.stdout.splitlines() if p]


def slugify(text):
    """GitHub's heading anchor: lower-case, punctuation dropped, spaces to hyphens."""
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)  # keep link text only
    text = text.replace("`", "").lower().strip()
    text = re.sub(r"[^\w\- ]", "", text)
    return text.replace(" ", "-")


def anchors_of(path, cache={}):
    if path in cache:
        return cache[path]
    found, seen = set(), {}
    try:
        lines = open(path, encoding="utf-8").read().splitlines()
    except OSError:
        cache[path] = None
        return None
    in_fence = False
    for line in lines:
        if FENCE.match(line):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        m = HEADING.match(line)
        if m:
            slug = slugify(m.group(2))
            n = seen.get(slug, 0)
            found.add(slug if n == 0 else f"{slug}-{n}")
            seen[slug] = n + 1
        found.update(HTML_ID.findall(line))
    cache[path] = found
    return found


def check_link(src, target):
    """Return an error string for a broken relative link, else None."""
    target = target.strip("<>")
    if re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I):  # http:, mailto:, etc.
        return None
    path_part, _, anchor = target.partition("#")
    if path_part:
        dest = os.path.normpath(os.path.join(os.path.dirname(src), path_part))
        if not os.path.exists(dest):
            return f"broken link: {target} (no file {dest})"
    else:
        dest = src
    if anchor and dest.endswith(".md"):
        anchors = anchors_of(dest)
        if anchors is not None and anchor.lower() not in anchors:
            return f"broken anchor: {target} (no heading #{anchor} in {dest})"
    return None


def check_markdown(paths):
    errors = warnings = 0
    for path in paths:
        try:
            lines = open(path, encoding="utf-8").read().splitlines()
        except OSError as e:
            print(f"{path}: error: {e}")
            errors += 1
            continue
        in_fence = False
        for n, raw in enumerate(lines, 1):
            if FENCE.match(raw):
                in_fence = not in_fence
                continue
            if in_fence:
                continue
            line = INLINE_CODE.sub("", raw)

            def report(kind, msg):
                print(f"{path}:{n}: {kind}: {msg}")

            for text, target in INLINE_LINK.findall(line):
                err = check_link(path, target)
                if err:
                    report("error", err)
                    errors += 1
                if WEAK_LINK_TEXT.match(text.strip()):
                    report("warning", f'link text "{text}" says nothing about where it goes')
                    warnings += 1
            m = REF_DEF.match(line)
            if m:
                err = check_link(path, m.group(1))
                if err:
                    report("error", err)
                    errors += 1

            prose = INLINE_LINK.sub(r"\1", line)
            for m in FILLER.finditer(prose):
                report("warning", f'filler: "{m.group(0)}"')
                warnings += 1
            for m in US_SPELLING.finditer(prose):
                report("warning", f'US spelling: "{m.group(0)}" (the docs use British English)')
                warnings += 1
            if "—" in prose:
                report("warning", "em dash: the docs use a colon, comma or full stop instead")
                warnings += 1
            if prose.lstrip().startswith("|") or HEADING.match(prose):
                continue  # table rows and headings aren't sentences
            for sentence in re.split(r"(?<=[.!?])\s+", prose):
                words = len(sentence.split())
                if words > LONG_SENTENCE_WORDS:
                    report("warning", f"long sentence ({words} words): {sentence[:60]}...")
                    warnings += 1
    print(f"{errors} error(s), {warnings} warning(s) in {len(paths)} file(s)")
    return errors


def check_swift(paths):
    config = json.load(open(".swift-format", encoding="utf-8"))
    for rule in (
        "AllPublicDeclarationsHaveDocumentation",
        "BeginDocumentationCommentWithOneLineSummary",
        "ValidateDocumentationComments",
        "UseTripleSlashForDocumentationComments",
    ):
        config["rules"][rule] = True
    with tempfile.NamedTemporaryFile("w", suffix=".swift-format", delete=False) as f:
        json.dump(config, f)
        config_path = f.name
    try:
        cmd = ["xcrun", "swift-format", "lint", "--configuration", config_path, "--recursive", *paths]
        out = subprocess.run(cmd, capture_output=True, text=True)
    finally:
        os.unlink(config_path)
    skipped = 0
    findings = []
    for line in (out.stdout + out.stderr).splitlines():
        # swift-format can't tell a protocol witness from a new API. The skill
        # exempts witnesses, so skip the two it can recognise by name: a
        # View's `body`, and operators such as `==` and `<`.
        m = re.search(r"AllPublicDeclarationsHaveDocumentation.*for '(.+?)'", line)
        if m and (m.group(1) == "body" or not (m.group(1)[0].isalpha() or m.group(1)[0] == "_")):
            skipped += 1
            continue
        if line.strip():
            findings.append(line)
    for line in findings:
        print(line)
    print(f"{len(findings)} finding(s); skipped {skipped} protocol witness(es) (`body`, operators)")
    return 1 if findings else 0


def main(argv):
    if len(argv) < 2 or argv[1] not in ("md", "swift"):
        print(__doc__.strip())
        return 2
    paths = argv[2:]
    if argv[1] == "md":
        return 1 if check_markdown(paths or tracked_markdown()) else 0
    return check_swift(paths or ["Sources", "WhisperApp", "Package.swift"])


if __name__ == "__main__":
    sys.exit(main(sys.argv))
