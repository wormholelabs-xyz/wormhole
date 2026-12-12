"""Lean identifiers for Daml-LF names."""

from __future__ import annotations

import re

from . import ast

LEAN_KEYWORDS = frozenset(
    """
    abbrev at attribute by calc class def deriving do else end example extends fun have if import in inductive
    infix infixl infixr instance let local macro match mutual namespace noncomputable notation opaque open
    partial prefix private protected section show structure syntax then theorem universe variable where with
    from return for unless try catch finally break continue mut Type Prop Sort axiom set_option termination_by
    decreasing_by nomatch nofun at this meta public omit include export prelude unsafe scoped initialize
    builtin_initialize extern implemented_by nonrec coinductive suffices obtain show λ Σ Π
    """.split()
)
PLAIN_IDENTIFIER = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


def lean_atom(name: str) -> str:
    """One Lean name component; guillemets when the name is not a plain identifier."""
    if "«" in name or "»" in name:
        raise ValueError(f"name {name!r} contains guillemets")
    if PLAIN_IDENTIFIER.match(name) and name not in LEAN_KEYWORDS:
        return name
    return f"«{name}»"


def package_namespace(package: ast.PackageDef) -> str:
    base = re.sub(r"[^A-Za-z0-9]+", "_", f"{package.name}_{package.version}").strip("_")
    return f"LF_{base}_{package.package_id[:8]}"


class LeanNames:
    def __init__(self, packages: dict[str, ast.PackageDef]):
        self.namespaces = {package_id: package_namespace(package) for package_id, package in packages.items()}
        self.packages = packages
        self.data_type_names = {name for package in packages.values() for name in package.data_types}

    def global_name(self, name: ast.QualifiedName, suffix: tuple[str, ...] = ()) -> str:
        components = [self.namespaces[name.package_id], *name.module, *name.name, *suffix]
        return ".".join(lean_atom(component) for component in components)

    def constructor_component(self, tycon: ast.QualifiedName, constructor: str) -> str:
        """A variant or enum constructor name. Gets a trailing `'` when a data type has the same Lean name."""
        clash = ast.QualifiedName(tycon.package_id, tycon.module, tycon.name + (constructor,))
        return lean_atom(constructor + "'" if clash in self.data_type_names else constructor)

    def constructor_name(self, tycon: ast.QualifiedName, constructor: str) -> str:
        return f"{self.global_name(tycon)}.{self.constructor_component(tycon, constructor)}"

    def template_id(self, name: ast.QualifiedName) -> str:
        return f"{self.packages[name.package_id].name}:{'.'.join(name.module)}:{'.'.join(name.name)}"


def term_atom(name: str) -> str:
    """A Lean identifier for a Daml-LF term variable, disjoint from every type variable identifier."""
    return lean_atom(name + "ᵥ")
