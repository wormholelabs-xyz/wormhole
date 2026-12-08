"""List the direct ledger actions that each choice body of a package can perform.

A direct action is a create, exercise, interface exercise or fetch that the body runs itself,
through any chain of helper values, but not inside the body of a nested exercise.
Class dictionaries are followed field by field: a projection of field f from a dictionary
value follows only the expression of f.

Usage: python3 -I choice_children.py <dar> <package name> [--json <out>] [--check <emits_kinds.json>]
With --check, each choice must be in the table, and each create and exercise must match an entry.
Each entry names the `Emits` constructor (lean/DamlLedger Conformance.lean) that admits it.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from lf import ast  # noqa: E402
from lf.decode import decode_dar  # noqa: E402
from lf.walk import Program, child_nodes  # noqa: E402

MAX_VISITED_NODES = 5_000_000


def strip_abstractions(expr: object) -> object:
    while isinstance(expr, (ast.ExprTyAbs, ast.ExprAbs)):
        expr = expr.body
    return expr


def dictionary_fields(program: Program, name: ast.QualifiedName) -> dict[str, object] | None:
    """The fields of a value that is a dictionary record or struct, under abstractions and lets."""
    definition = program.values.get(name)
    if definition is None:
        return None
    expr = strip_abstractions(definition.expr)
    while isinstance(expr, ast.ExprLet):
        expr = strip_abstractions(expr.body)
    if isinstance(expr, ast.ExprStructCon):
        return dict(expr.fields)
    if isinstance(expr, ast.ExprRecCon):
        return dict(expr.fields)
    return None


def projected_dictionary(node: object) -> tuple[ast.QualifiedName, str, list[object]] | None:
    """`field f (dictionary value v args)`: the value, the field and the term arguments."""
    if isinstance(node, ast.ExprStructProj):
        field_name, target = node.field, node.struct
    elif isinstance(node, ast.ExprRecProj):
        field_name, target = node.field, node.record
    else:
        return None
    arguments: list[object] = []
    while isinstance(target, (ast.ExprTyApp, ast.ExprApp)):
        if isinstance(target, ast.ExprApp):
            arguments.extend(target.args)
            target = target.fun
        else:
            target = target.expr
    if isinstance(target, ast.ExprVal):
        return target.value, field_name, arguments
    return None


def direct_actions(program: Program, root: object) -> set[tuple[str, ...]]:
    actions: set[tuple[str, ...]] = set()
    seen_nodes: set[int] = set()
    seen_values: set[tuple[ast.QualifiedName, str | None]] = set()
    stack: list[object] = [root]
    visited = 0
    while stack:
        node = stack.pop()
        if id(node) in seen_nodes:
            continue
        seen_nodes.add(id(node))
        visited += 1
        if visited > MAX_VISITED_NODES:
            raise RuntimeError("node budget exceeded")
        if isinstance(node, ast.UpdateCreate):
            actions.add(("create", str(node.template)))
        elif isinstance(node, ast.UpdateCreateInterface):
            actions.add(("create_interface", str(node.interface)))
        elif isinstance(node, ast.UpdateExercise):
            actions.add(("exercise", str(node.template), node.choice))
        elif isinstance(node, ast.UpdateExerciseInterface):
            actions.add(("exercise_interface", str(node.interface), node.choice))
        elif isinstance(node, ast.UpdateFetch):
            actions.add(("fetch", str(node.template)))
        elif isinstance(node, ast.UpdateFetchInterface):
            actions.add(("fetch_interface", str(node.interface)))
        elif isinstance(node, ast.ExprCallInterface):
            actions.add(("call_interface", str(node.interface), node.method))
        projection = projected_dictionary(node)
        if projection is not None:
            value_name, field_name, arguments = projection
            fields = dictionary_fields(program, value_name)
            if fields is not None and field_name in fields:
                if (value_name, field_name) not in seen_values:
                    seen_values.add((value_name, field_name))
                    stack.append(fields[field_name])
                stack.extend(arguments)
                continue
        if isinstance(node, ast.ExprVal):
            if (node.value, None) not in seen_values and node.value in program.values:
                seen_values.add((node.value, None))
                stack.append(program.values[node.value].expr)
            continue
        stack.extend(child_nodes(node))
    return actions


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("dar", type=Path)
    parser.add_argument("package")
    parser.add_argument("--json", type=Path)
    parser.add_argument("--check", type=Path)
    arguments = parser.parse_args()
    program = Program(decode_dar(arguments.dar))
    package = program.package_named(arguments.package)
    report: dict[str, list[list[str]]] = {}
    for template_name, template in sorted(package.templates.items(), key=lambda item: str(item[0])):
        for choice in template.choices:
            if choice.name == "Archive":
                continue
            key = f"{template_name}.{choice.name}"
            report[key] = sorted(list(action) for action in direct_actions(program, choice.update))
    if arguments.json:
        arguments.json.write_text(json.dumps(report, indent=1) + "\n")
    if arguments.check:
        return check_against_table(report, json.loads(arguments.check.read_text())[arguments.package])
    for key, actions in report.items():
        print(key)
        for action in actions:
            print("   ", " ".join(action))
    return 0


def check_against_table(report: dict[str, list[list[str]]], table: dict[str, list[list[str]]]) -> int:
    failures = []
    for choice_key, actions in report.items():
        if choice_key not in table:
            failures.append(f"{choice_key}: not in the table")
            continue
        allowed = {tuple(entry[:-1]) for entry in table[choice_key]}
        for action in actions:
            if action[0].startswith("fetch"):
                continue
            if tuple(action) not in allowed:
                failures.append(f"{choice_key}: {' '.join(action)} has no Emits constructor")
    for choice_key in table:
        if choice_key not in report:
            failures.append(f"{choice_key}: in the table, not in the package")
    for failure in failures:
        print("FAIL", failure)
    checked = sum(1 for actions in report.values() for action in actions if not action[0].startswith("fetch"))
    print(f"{len(report)} choices, {checked} child actions, {len(failures)} failures")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
