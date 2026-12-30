"""Check staged documentation locally, or compare HEAD to the CI base."""
import os
import re
import subprocess
import sys
from pathlib import Path

os.chdir(Path(__file__).resolve().parents[1])


def git(*args):
    return subprocess.check_output(["git", *args]).decode("utf-8")


def required(changes):
    files = {"README.md", "docs/HANDOFF.md"} if changes else set()
    if any(p.startswith(("game/", "tools/")) for p in changes):
        files.add("docs/STATUS.md")
    return files


def main():
    base = sys.argv[1] if len(sys.argv) > 1 else None
    if base and not re.fullmatch("[0-9a-f]{40}", base):
        sys.exit("Invalid base commit")
    ref = "HEAD" if base else ""
    tracked = set(git("ls-tree", "-r", "--name-only", "HEAD").splitlines() if base
                  else git("ls-files").splitlines())
    if base == "0" * 40:
        changed = tracked
    else:
        args = [base, "HEAD"] if base else ["--cached"]
        changed = set(git("diff", "--no-renames", "--name-only", *args).splitlines())
    docs = {"README.md", "AGENTS.md"}
    docs.update("docs/" + name + ".md" for name in
                ("PROJECT", "STATUS", "ROADMAP", "ARCHITECTURE", "HANDOFF", "DECISIONS"))
    errors = ["Missing file: " + f for f in sorted((docs | {"tools/VERSION"}) - tracked)]
    errors += ["Update required: " + f for f in sorted(required(changed) - changed)]
    if errors:
        sys.exit("\n".join(errors))
    version = git("show", ref + ":tools/VERSION").strip()
    for name in sorted(docs):
        body = git("show", ref + ":" + name)
        if not body.strip():
            errors.append("Empty file: " + name)
        if name in {"README.md", "docs/HANDOFF.md", "docs/STATUS.md"}:
            if version not in body[:200]:
                errors.append(f"{name}: expected {version} near the top")
        for link in re.findall(r"\]\(([^)]+)\)", body):
            if link.startswith(("https://", "http://", "#")):
                continue
            path = os.path.normpath(os.path.join(os.path.dirname(name), link.split("#")[0]))
            target = Path(path).as_posix()
            if target not in tracked and not any(p.startswith(target + "/") for p in tracked):
                errors.append(f"{name}: missing link target {link}")
    if errors:
        sys.exit("\n".join(errors))
    print(f"Handoff OK: {version}, {len(docs)} documents, {len(changed)} changed paths")


if __name__ == "__main__":
    main()
