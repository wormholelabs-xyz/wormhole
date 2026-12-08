"""Generic traversal over lf.ast nodes, and reachability from root packages."""

from __future__ import annotations

import dataclasses
from collections.abc import Iterator

from . import ast

DEFINITION_KINDS = ("values", "data_types", "templates", "interfaces", "exceptions", "synonyms")


def child_nodes(node: object) -> Iterator[object]:
    """Direct AST children of a node: dataclass fields, flattened through tuples and pairs."""
    if not dataclasses.is_dataclass(node):
        return
    for field in dataclasses.fields(node):
        yield from flatten(getattr(node, field.name))


def flatten(value: object) -> Iterator[object]:
    if dataclasses.is_dataclass(value):
        yield value
    elif isinstance(value, tuple):
        for element in value:
            yield from flatten(element)


def walk_nodes(root: object) -> Iterator[object]:
    """Every node reachable from root, each shared node once. Iterative."""
    seen: set[int] = set()
    stack = [root]
    while stack:
        node = stack.pop()
        if id(node) in seen:
            continue
        seen.add(id(node))
        yield node
        stack.extend(child_nodes(node))


def referenced_names(root: object) -> Iterator[ast.QualifiedName]:
    for node in walk_nodes(root):
        if isinstance(node, ast.QualifiedName):
            yield node


class Program:
    """All decoded packages, indexed by qualified name."""

    def __init__(self, packages: dict[str, ast.PackageDef]):
        self.packages = packages
        self.data_types = {n: d for p in packages.values() for n, d in p.data_types.items()}
        self.templates = {n: d for p in packages.values() for n, d in p.templates.items()}
        self.interfaces = {n: d for p in packages.values() for n, d in p.interfaces.items()}
        self.exceptions = {n: d for p in packages.values() for n, d in p.exceptions.items()}
        self.values = {n: d for p in packages.values() for n, d in p.values.items()}
        self.synonyms = {n: d for p in packages.values() for n, d in p.synonyms.items()}

    def package_named(self, name: str) -> ast.PackageDef:
        matches = [p for p in self.packages.values() if p.name == name]
        if len(matches) != 1:
            raise ValueError(f"expected exactly one package named {name}, found {len(matches)}")
        return matches[0]

    def definitions_of(self, name: ast.QualifiedName) -> list[object]:
        found = []
        for table in (self.values, self.data_types, self.templates, self.interfaces, self.exceptions, self.synonyms):
            if name in table:
                found.append(table[name])
        return found

    def reachable(self, root_package_ids: list[str]) -> set[ast.QualifiedName]:
        """Names reachable from every definition of the root packages."""
        pending: list[ast.QualifiedName] = []
        for package_id in root_package_ids:
            package = self.packages[package_id]
            for kind in DEFINITION_KINDS:
                pending.extend(getattr(package, kind).keys())
        reached: set[ast.QualifiedName] = set()
        while pending:
            name = pending.pop()
            if name in reached:
                continue
            reached.add(name)
            definitions = self.definitions_of(name)
            if not definitions:
                raise ValueError(f"dangling reference {name} ({name.package_id[:12]})")
            for definition in definitions:
                pending.extend(n for n in referenced_names(definition) if n not in reached)
        return reached
