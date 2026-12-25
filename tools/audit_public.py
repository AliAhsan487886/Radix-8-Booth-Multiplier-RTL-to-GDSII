#!/usr/bin/env python3
"""Basic publication guard: inspect candidate Git files without printing secret values."""
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
BLOCKED_SUFFIXES = {
    ".lib", ".lef", ".captbl", ".tch", ".map", ".gds", ".gdsii", ".oas",
    ".spef", ".sdf", ".def", ".bin", ".enc", ".db", ".lic", ".key",
    ".pem", ".p12", ".pfx", ".env", ".pdf", ".zip", ".gz", ".vvp",
}
BLOCKED_DIRS = {"local", "private", "build", "xcelium.d", "inca_libs", "qrc_tech", "captable", "pdk", "gds"}
RULES = {
    "private machine path": r"(?i)(?:/home/|/eda/|/opt/|/mnt/|/export/|[A-Z]:\\Users\\)[A-Za-z0-9._-]",
    "machine identifier": r"(?i)\b(?:localhost(?:\.localdomain)?|Host ID|Hostname)\b",
    "registration identifier": r"(?i)\b2023[-_]EE[-_]173",
    "license configuration assignment": r"(?i)(?:CDS_LIC_FILE|LM_LICENSE_FILE|SNPSLMD_LICENSE_FILE|MGLS_LICENSE_FILE)\s*(?:=|:|\s+\S+@)",
    "license-server-like address": r"\b\d{3,5}@[A-Za-z0-9_.-]+",
    "private key": r"-----BEGIN [A-Z ]*PRIVATE KEY-----",
    "credential-like assignment": r"(?i)(?:password|passwd|api[_-]?key|access[_-]?token|client[_-]?secret)\s*[=:]\s*[^\s]{4,}",
    "GitHub token-like value": r"\b(?:gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b",
    "email address": r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b",
}


def candidates():
    # If inside Git, audit tracked files plus nonignored files pending addition.
    # Otherwise audit all files in the extracted public ZIP.
    if (ROOT / ".git").exists():
        p = subprocess.run(
            ["git", "-C", str(ROOT), "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
            check=True, stdout=subprocess.PIPE,
        )
        return sorted({ROOT / name for name in p.stdout.decode().split("\0") if name})
    return sorted(p for p in ROOT.rglob("*") if p.is_file())


def main():
    issues = []
    paths = candidates()
    for p in paths:
        rel = p.relative_to(ROOT)
        name = p.name.lower()
        if p.is_symlink():
            issues.append((rel, "symbolic link"))
            continue
        if not p.exists():  # local tracked deletion
            continue
        if any(part.lower() in BLOCKED_DIRS for part in rel.parts[:-1]):
            issues.append((rel, "private/runtime directory"))
        if (
            p.suffix.lower() in BLOCKED_SUFFIXES
            or name.startswith(".env")
            or name.endswith("_netlist.v")
            or name.endswith("_postroute.v")
            or any(s in name for s in (".log", ".history", ".lock", "qalog"))
            or name.startswith("license.dat")
        ):
            issues.append((rel, "raw or potentially restricted artifact"))
            continue
        if p.suffix.lower() == ".png":
            # Images receive separate human/OCR review. No OCR dependency here.
            continue
        if p == Path(__file__).resolve():
            continue  # patterns in this scanner are not credentials
        try:
            data = p.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            issues.append((rel, "unreviewed binary"))
            continue
        for rule, pattern in RULES.items():
            if re.search(pattern, data):
                issues.append((rel, rule))
    if issues:
        for path, rule in issues:
            print(f"REVIEW: {path} — {rule}")
        print("Audit found files requiring review; do not publish yet.")
        return 1
    print(f"PASS: {len(paths)} candidate files checked; no configured text/file red flags.")
    print("This is a heuristic check; review images, permissions and future changes separately.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
