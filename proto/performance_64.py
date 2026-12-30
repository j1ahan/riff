"""Refresh the cross-engine measurement macros of Section 6.4.

Run from the repository root with .venv/bin/python -B proto/performance_64.py.
The default is a dry run. Use --write to merge into the local paper's generated numbers.
Keep the original timing sessions and the artifact's old tables intact.
"""
import json
import re
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "proto"))
import main_results
import main_sessions
from paper_paths import IN_PAPER, NUMS

def capped(w, pattern):
    if pattern != "xu_{w}_lingo_u1":
        return load(w, pattern)
    session = load(w, "x8_{w}_lingo_u1")
    fb = json.loads((main_sessions.DEV / f"x8fb_{w}_lingo/fallback.json").read_text())
    assert session["fallback"] and not session["wrong"]
    meta = json.loads((main_sessions.DEV / f"x8_{w}_lingo_u1/retime_set.json").read_text())["meta"]
    assert meta["reps"] == 5 and meta["warmup"] == 1
    assert fb["accept"] == 0.97 and fb["pair_reps"] == 3
    changed = {str(r["q"]) for r in session["rows"] if r["slot"]["loop"] != r["slot"]["cap8"]}
    # Candidates already discarded in the original search keep their reference plan.
    assert changed - session["own"] == set(fb["pairs"]) == set(fb["kept"]) | set(fb["own"])
    session["own"].update(fb["own"])
    for r in session["rows"]:
        r["slot"]["loop"] = r["slot"]["cap8"]
    return session

if __name__ == "__main__":
    write = sys.argv[1:] == ["--write"]
    assert write or not sys.argv[1:]
    load = main_sessions.load
    target = NUMS
    original = target.read_text()
    with TemporaryDirectory() as out:
        macros = Path(out) / "main.tex"
        args = ["main_results.py", "--unified", "--out", out, "--macros", str(macros)]
        with patch.object(main_sessions, "load", capped), patch.object(sys, "argv", args):
            if main_results.main() != 0:
                raise RuntimeError("Unable to generate timing macros")
        fresh = macros.read_text()
    def commands(src):
        return {m[1]: m[0] for m in re.finditer(r"^\\newcommand\{\\(NMain\w+)\}.*$", src, re.M)}
    before, after = commands(original), commands(fresh)
    if not IN_PAPER and not before:      # the artifact's reproduce/numbers.tex: the macros are added, not replaced
        print("\n".join(after.values()))
        if write:
            target.write_text(original.rstrip("\n") + ("\n" if original.strip() else "") + "\n".join(after.values()) + "\n")
        sys.exit(0)
    assert before.keys() == after.keys()
    for key in before:
        if before[key] != after[key]:
            # (the means are over the queries tuned, so cells of every engine with untuned queries change)
            print(after[key])
    updated = "\n".join(after.get(m[1], line) if (m := re.match(r"\\newcommand\{\\(NMain\w+)\}", line)) else line
                        for line in original.split("\n"))
    if write and updated != original:
        assert original == target.read_text()
        target.write_text(updated)
