"""Daml-LF types and data type declarations as Lean."""

from __future__ import annotations

from . import ast
from .lean_names import LeanNames, lean_atom
from .types import TypeEnvironment, type_head_and_args

KEY_VALUE_FIELDS = ("key", "value")


class UnsupportedType(ValueError):
    pass


def kind_text(kind: object) -> str:
    if isinstance(kind, ast.KindStar):
        return "Type"
    if isinstance(kind, ast.KindNat):
        return "Nat"
    if isinstance(kind, ast.KindArrow):
        return "(" + " → ".join([kind_text(k) for k in kind.params] + [kind_text(kind.result)]) + ")"
    raise UnsupportedType(f"kind {kind}")


def higher_kind_arity(kind: object) -> int | None:
    """Parameter count of a kind `* -> ... -> *`; None for other kinds."""
    if isinstance(kind, ast.KindArrow) and isinstance(kind.result, ast.KindStar) and all(
        isinstance(param, ast.KindStar) for param in kind.params
    ):
        return len(kind.params)
    return None


def type_var_instance(name: str, kind: object) -> str:
    """The `DamlType` instance binder of a type variable, or "" when its kind has none.

    Kind `*`: an instance-implicit binder. Kind `* -> ... -> *`: an explicit instance family, because Lean's
    instance search does not synthesise goals of function type; `instance_family_argument` supplies it.
    """
    atom = lean_atom(name)
    if isinstance(kind, ast.KindStar):
        return f"[DamlLF.DamlType {atom}]"
    arity = higher_kind_arity(kind)
    if arity is None:
        return ""
    arguments = [f"x{index}" for index in range(arity)]
    binders = " ".join(f"({argument} : Type) [DamlLF.DamlType {argument}]" for argument in arguments)
    return f"({lean_atom(name + '$instance')} : ∀ {binders}, DamlLF.DamlType ({atom} {' '.join(arguments)}))"


def instance_family_argument(kind: object) -> str:
    """The argument that instantiates the instance family of a higher-kinded type variable, or ""."""
    arity = higher_kind_arity(kind)
    if arity is None or isinstance(kind, ast.KindStar):
        return ""
    return "(fun " + " ".join(["_"] * (2 * arity)) + " => inferInstance)"


def type_var_binder(name: str, kind: object) -> str:
    """A Lean binder for a Daml-LF type variable, with its `DamlType` instance where the kind has one."""
    instance = type_var_instance(name, kind)
    return f"({lean_atom(name)} : {kind_text(kind)}) {instance}".rstrip()


class StructShapes:
    """One Lean structure for each set of struct field names, parameterised by the field types."""

    def __init__(self) -> None:
        self.shapes: dict[tuple[str, ...], str] = {KEY_VALUE_FIELDS: "DamlLF.KeyValue"}

    def shape_name(self, field_names: tuple[str, ...]) -> str:
        key = tuple(sorted(field_names))
        if len(set(key)) != len(key):
            raise UnsupportedType(f"duplicate struct field in {field_names}")
        if key not in self.shapes:
            self.shapes[key] = f"DamlLF.LFStruct.S{len(self.shapes)}"
        return self.shapes[key]

    def declarations(self) -> list[str]:
        lines = []
        for field_names, shape_name in self.shapes.items():
            if field_names == KEY_VALUE_FIELDS:
                continue
            short_name = shape_name
            lines.append(f"/-- Daml-LF struct <{', '.join(field_names)}> -/")
            if not field_names:
                lines += [f"structure {short_name} where", "  mk ::", ""]
                continue
            universes = ", ".join(f"u{index}" for index in range(len(field_names)))
            params = " ".join(f"(α{index} : Type u{index})" for index in range(len(field_names)))
            lines.append(f"structure {short_name}.{{{universes}}} {params} where")
            for index, field_name in enumerate(field_names):
                lines.append(f"  {lean_atom(field_name)} : α{index}")
            lines.append("")
        return lines


class LeanTypes:
    def __init__(self, names: LeanNames, environment: TypeEnvironment, shapes: StructShapes):
        self.names = names
        self.environment = environment
        self.shapes = shapes
        self.program = environment.program

    def type_text(self, lf_type: object) -> str:
        if isinstance(lf_type, ast.TypeSyn):
            if lf_type.tysyn in self.program.synonyms:
                head = self.names.global_name(lf_type.tysyn)
                if not lf_type.args:
                    return head
                return "(" + " ".join([head] + [self.type_text(arg) for arg in lf_type.args]) + ")"
            raise UnsupportedType(f"unknown synonym {lf_type.tysyn}")
        if isinstance(lf_type, ast.TypeForall):
            (name, kind), rest = lf_type.vars[0], lf_type.vars[1:]
            body = ast.TypeForall(rest, lf_type.body) if rest else lf_type.body
            return f"(∀ {type_var_binder(name, kind)}, DamlLF.M {self.type_text(body)})"
        if isinstance(lf_type, ast.TypeStruct):
            field_names = tuple(name for name, _ in lf_type.fields)
            shape = self.shapes.shape_name(field_names)
            field_types = dict(lf_type.fields)
            args = [self.type_text(field_types[name]) for name in sorted(field_names)]
            return "(" + " ".join([shape] + args) + ")" if args else shape
        if isinstance(lf_type, ast.TypeNat):
            return str(lf_type.value)
        head, args = type_head_and_args(lf_type)
        if isinstance(head, ast.TypeVar):
            return self.apply(lean_atom(head.name), args)
        if isinstance(head, ast.TypeCon):
            return self.apply(self.data_type_name(head.tycon), args)
        if isinstance(head, ast.TypeBuiltin):
            return self.builtin_type_text(head.builtin, args)
        raise UnsupportedType(f"type {lf_type}")

    def apply(self, head: str, args: list[object]) -> str:
        if not args:
            return head
        return "(" + " ".join([head] + [self.type_text(arg) for arg in args]) + ")"

    def data_type_name(self, tycon: ast.QualifiedName) -> str:
        return self.names.global_name(tycon)

    def builtin_type_text(self, builtin: str, args: list[object]) -> str:
        nullary = {
            "UNIT": "Unit", "BOOL": "Bool", "INT64": "Int", "TEXT": "String", "PARTY": "DamlLF.Party",
            "TIMESTAMP": "DamlLF.Timestamp", "DATE": "DamlLF.Date", "ANY": "DamlLF.AnyValue",
            "ANY_EXCEPTION": "DamlLF.AnyException", "TYPE_REP": "DamlLF.TypeRep",
        }
        constructors = {
            "LIST": "List", "OPTIONAL": "Option", "TEXTMAP": "DamlLF.TextMap", "GENMAP": "DamlLF.GenMap",
            "CONTRACT_ID": "DamlLF.ContractId", "UPDATE": "DamlLF.Update", "NUMERIC": "DamlLF.Numeric",
        }
        if builtin in nullary:
            if args:
                raise UnsupportedType(f"{builtin} applied to arguments")
            return nullary[builtin]
        if builtin in constructors:
            return self.apply(constructors[builtin], args)
        if builtin == "ARROW":
            if len(args) == 2:
                return f"({self.type_text(args[0])} → DamlLF.M {self.type_text(args[1])})"
            if len(args) == 1:
                return f"(fun (result : Type) => {self.type_text(args[0])} → DamlLF.M result)"
            return "(fun (argument result : Type) => argument → DamlLF.M result)"
        raise UnsupportedType(f"builtin type {builtin}")
