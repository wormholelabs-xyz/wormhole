"""Translate the Daml-LF packages of a DAR to Lean.

Usage: python3 -I translate.py <dar> <root package name>... --out <dir> --module <Lean module prefix>
"""

from __future__ import annotations

import argparse
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from lf.decode import decode_dar  # noqa: E402
from lf.lean_program import LeanProgram  # noqa: E402
from lf.walk import Program  # noqa: E402


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("dar", type=Path)
    parser.add_argument("roots", nargs="+", help="names of the root packages")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--module", required=True)
    arguments = parser.parse_args()
    started = time.time()
    program = Program(decode_dar(arguments.dar))
    root_ids = [program.package_named(name).package_id for name in arguments.roots]
    lean_program = LeanProgram(program, root_ids)
    for stale in arguments.out.glob("Part*.lean"):
        stale.unlink()
    modules = lean_program.write(arguments.out, arguments.module)
    recursive = sum(1 for node in lean_program.nodes.values() if node.recursive)
    print(f"{len(lean_program.reachable)} reachable definitions, {len(lean_program.nodes)} nodes "
          f"({recursive} in recursive groups), {len(modules)} files, {time.time() - started:.1f} s")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
