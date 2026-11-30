#!/usr/bin/env python3
"""Write the operator table (proto/optable.py) as a C++ include for the second implementation of the verifier
(dbq/lib/Transforms/VerifyEdit.cpp), so that both implementations and the schedule layer read one table.

    python proto/gen_optable.py            # writes dbq/include/dbq/Transforms/OpTable.inc
    python proto/gen_optable.py --check    # exit 1 when the include is not what the table gives
"""
from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import optable  # noqa: E402

OUT = Path(__file__).resolve().parent.parent / "dbq" / "include" / "dbq" / "Transforms" / "OpTable.inc"


def text() -> str:
    rows = [f'DBQ_OP("{k}", "{r["cls"]}", "{r["hands"]}")' for k, r in optable.OPS.items()]
    return ("// The operator table of the dbq decision IR, generated from proto/optable.py by proto/gen_optable.py.\n"
            "// Do not edit: change proto/optable.py and generate again. Per operator kind (`join/<kind>` for joins):\n"
            "// its class (leaf, unary, join, pjoin, fence) and the columns it hands up; DBQ_OP_UNKNOWN is the row of a\n"
            "// kind that is not in the table.\n"
            + "\n".join(rows) + "\n"
            + f'DBQ_OP_UNKNOWN("{optable.UNKNOWN["cls"]}", "{optable.UNKNOWN["hands"]}")\n')


def main(argv: list[str]) -> int:
    if "--check" in argv:
        ok = OUT.exists() and OUT.read_text() == text()
        print("up to date" if ok else f"{OUT} differs from proto/optable.py")
        return 0 if ok else 1
    OUT.write_text(text())
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
