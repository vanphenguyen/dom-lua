"""Checks docs/app-store/listing.md against Apple's field limits.

    python tool/check_listing.py

App Store Connect silently refuses a field that is too long, and the counts
written in the document are easy to get wrong by hand. This reads the real
text out of the fenced blocks and measures it, so the numbers in the document
are either right or the script fails.

Also validates codemagic.yaml, because a typo there is only discovered when a
build fails several minutes in.
"""

from __future__ import annotations

import pathlib
import re
import sys

# The report names the languages, so it prints Vietnamese. A Windows console
# defaults to cp1252, which cannot encode "Tiếng Việt" and crashes the script
# on its first line of output.
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = pathlib.Path(__file__).resolve().parent.parent
LISTING = ROOT / "docs" / "app-store" / "listing.md"

# Apple's limits, from App Store Connect.
LIMITS = {
    "App Name": 30,
    "Subtitle": 30,
    "Promotional Text": 170,
    "Description": 4000,
    "Keywords": 100,
    "What's New in This Version": 4000,
}


def blocks(text: str) -> list[tuple[str, str, str]]:
    """Every "### Heading" with the first fenced block under it.

    Returns (language, field name, content).
    """
    found = []
    language = "?"
    for part in re.split(r"\n## ", "\n" + text):
        head = part.split("\n", 1)[0].strip()
        if head in {"Tiếng Việt", "English (U.S.)"}:
            language = head
        for match in re.finditer(
            r"###\s+(.+?)\n+```\n(.*?)\n```", part, flags=re.DOTALL
        ):
            name = match.group(1).strip()
            # Drop the "(30 ký tự)" part of the heading.
            name = re.sub(r"\s*\(.*\)\s*$", "", name)
            found.append((language, name, match.group(2)))
    return found


def check_listing() -> int:
    text = LISTING.read_text(encoding="utf-8")
    problems = 0
    checked = 0

    for language, name, content in blocks(text):
        limit = LIMITS.get(name)
        if limit is None:
            continue
        checked += 1
        n = len(content)
        if n > limit:
            problems += 1
            print(f"FAIL {language} / {name}: {n} characters, limit {limit}")
        else:
            print(f"ok   {language} / {name}: {n}/{limit}")

        if name == "Keywords":
            # Apple counts the commas, so a space after one is wasted room.
            if ", " in content:
                problems += 1
                print(f"FAIL {language} / Keywords has a space after a comma")
            if "\n" in content.strip():
                problems += 1
                print(f"FAIL {language} / Keywords must be one line")

    # Every count written in the document must match the real text.
    for language, name, content in blocks(text):
        if name not in LIMITS:
            continue
        # The line after the block says e.g. "(1 897 ký tự)".
        after = text.split(content, 1)[-1]
        claim = re.match(r"\n```\n+\((\d[\d\s\u00a0]*) (?:ký tự|characters)\)", after)
        if not claim:
            continue
        said = int(re.sub(r"[\s\u00a0]", "", claim.group(1)))
        if said != len(content):
            problems += 1
            print(
                f"FAIL {language} / {name}: document says {said} characters, "
                f"really {len(content)}"
            )

    if checked == 0:
        print("found no fields to check; has listing.md changed shape?")
        return 1
    return problems


def check_codemagic() -> int:
    try:
        import yaml
    except ModuleNotFoundError:
        print("skipped codemagic.yaml: pyyaml is not installed")
        return 0

    path = ROOT / "codemagic.yaml"
    if not path.is_file():
        print("FAIL codemagic.yaml is missing")
        return 1

    try:
        doc = yaml.safe_load(path.read_text(encoding="utf-8"))
    except yaml.YAMLError as exc:
        print(f"FAIL codemagic.yaml does not parse: {exc}")
        return 1

    problems = 0
    flows = doc.get("workflows") or {}
    if not flows:
        print("FAIL codemagic.yaml has no workflows")
        return 1

    for key, flow in flows.items():
        if "name" not in flow:
            problems += 1
            print(f"FAIL workflow {key} has no name")
        if not flow.get("scripts"):
            problems += 1
            print(f"FAIL workflow {key} runs no scripts")
        print(f"ok   workflow {key}: {flow.get('name', '?')}")

    # The release workflow must sign the right app.
    release = flows.get("ios-release", {})
    signing = (release.get("environment") or {}).get("ios_signing") or {}
    want = "com.phenv.emberfield"
    if signing.get("bundle_identifier") != want:
        problems += 1
        print(f"FAIL ios-release signs {signing.get('bundle_identifier')}, not {want}")

    # No Android workflow, because there is no android/ folder to build.
    if (ROOT / "android").is_dir():
        print("note android/ now exists; an android-apk workflow could be added")
    elif any("android" in k for k in flows):
        problems += 1
        print("FAIL there is an android workflow but no android/ folder")

    return problems


def main() -> int:
    print("=== docs/app-store/listing.md")
    problems = check_listing()
    print("\n=== codemagic.yaml")
    problems += check_codemagic()
    print(f"\n{'FAILED' if problems else 'passed'}: {problems} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
