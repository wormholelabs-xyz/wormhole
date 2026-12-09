"""Daml-LF type operations: substitution, synonym expansion, builtin signatures."""

from __future__ import annotations

import itertools
import re

from . import ast

STAR = ast.KindStar()
NAT = ast.KindNat()


class TypeError_(ValueError):
    pass


def builtin(name: str, *args: object) -> object:
    result: object = ast.TypeBuiltin(name)
    for argument in args:
        result = ast.TypeApp(result, argument)
    return result


def arrow(argument: object, result: object) -> object:
    return builtin("ARROW", argument, result)


def type_head_and_args(lf_type: object) -> tuple[object, list[object]]:
    arguments: list[object] = []
    while isinstance(lf_type, ast.TypeApp):
        arguments.append(lf_type.arg)
        lf_type = lf_type.fun
    arguments.reverse()
    return lf_type, arguments


def free_type_vars(lf_type: object) -> set[str]:
    if isinstance(lf_type, ast.TypeVar):
        return {lf_type.name}
    if isinstance(lf_type, ast.TypeApp):
        return free_type_vars(lf_type.fun) | free_type_vars(lf_type.arg)
    if isinstance(lf_type, ast.TypeForall):
        return free_type_vars(lf_type.body) - {name for name, _ in lf_type.vars}
    if isinstance(lf_type, ast.TypeStruct):
        return set().union(*(free_type_vars(t) for _, t in lf_type.fields)) if lf_type.fields else set()
    if isinstance(lf_type, ast.TypeSyn):
        return set().union(*(free_type_vars(t) for t in lf_type.args)) if lf_type.args else set()
    return set()


fresh_counter = itertools.count()


def substitute(lf_type: object, mapping: dict[str, object]) -> object:
    """Capture-avoiding substitution of type variables."""
    if not mapping:
        return lf_type
    if isinstance(lf_type, ast.TypeVar):
        return mapping.get(lf_type.name, lf_type)
    if isinstance(lf_type, ast.TypeApp):
        return ast.TypeApp(substitute(lf_type.fun, mapping), substitute(lf_type.arg, mapping))
    if isinstance(lf_type, ast.TypeStruct):
        return ast.TypeStruct(tuple((name, substitute(t, mapping)) for name, t in lf_type.fields))
    if isinstance(lf_type, ast.TypeSyn):
        return ast.TypeSyn(lf_type.tysyn, tuple(substitute(t, mapping) for t in lf_type.args))
    if isinstance(lf_type, ast.TypeForall):
        inner = {k: v for k, v in mapping.items() if k not in {name for name, _ in lf_type.vars}}
        range_free = set().union(*(free_type_vars(v) for v in inner.values())) if inner else set()
        new_vars = []
        renaming: dict[str, object] = {}
        for name, kind in lf_type.vars:
            if name in range_free:
                fresh = f"{name}_r{next(fresh_counter)}"
                renaming[name] = ast.TypeVar(fresh)
                new_vars.append((fresh, kind))
            else:
                new_vars.append((name, kind))
        body = substitute(lf_type.body, renaming) if renaming else lf_type.body
        return ast.TypeForall(tuple(new_vars), substitute(body, inner))
    return lf_type


def split_forall(lf_type: ast.TypeForall) -> tuple[tuple[str, object], object]:
    """First binder and the remaining type (curried view of a multi-binder forall)."""
    first, rest = lf_type.vars[0], lf_type.vars[1:]
    return first, (ast.TypeForall(rest, lf_type.body) if rest else lf_type.body)


class TypeEnvironment:
    """Global type information: data types, synonyms, values, templates, interfaces."""

    def __init__(self, program):
        self.program = program

    def expand(self, lf_type: object) -> object:
        """Expand synonyms at the head until the head is not a synonym."""
        for _ in range(64):
            if not isinstance(lf_type, ast.TypeSyn):
                return lf_type
            synonym = self.program.synonyms[lf_type.tysyn]
            if len(synonym.params) != len(lf_type.args):
                raise TypeError_(f"synonym {lf_type.tysyn} arity")
            lf_type = substitute(synonym.type, {name: arg for (name, _), arg in zip(synonym.params, lf_type.args)})
        raise TypeError_("synonym expansion too deep")

    def expand_deep(self, lf_type: object) -> object:
        lf_type = self.expand(lf_type)
        if isinstance(lf_type, ast.TypeApp):
            return ast.TypeApp(self.expand_deep(lf_type.fun), self.expand_deep(lf_type.arg))
        if isinstance(lf_type, ast.TypeStruct):
            return ast.TypeStruct(tuple((n, self.expand_deep(t)) for n, t in lf_type.fields))
        if isinstance(lf_type, ast.TypeForall):
            return ast.TypeForall(lf_type.vars, self.expand_deep(lf_type.body))
        return lf_type

    def as_arrow(self, lf_type: object) -> tuple[object, object]:
        lf_type = self.expand(lf_type)
        head, arguments = type_head_and_args(lf_type)
        if isinstance(head, ast.TypeBuiltin) and head.builtin == "ARROW" and len(arguments) == 2:
            return arguments[0], arguments[1]
        raise TypeError_(f"expected a function type, got {lf_type}")

    def as_forall(self, lf_type: object) -> ast.TypeForall:
        lf_type = self.expand(lf_type)
        if isinstance(lf_type, ast.TypeForall):
            return lf_type
        raise TypeError_(f"expected a forall type, got {lf_type}")

    def as_struct(self, lf_type: object) -> ast.TypeStruct:
        lf_type = self.expand(lf_type)
        if isinstance(lf_type, ast.TypeStruct):
            return lf_type
        raise TypeError_(f"expected a struct type, got {lf_type}")

    def builtin_args(self, lf_type: object, builtin_name: str) -> list[object]:
        lf_type = self.expand(lf_type)
        head, arguments = type_head_and_args(lf_type)
        if isinstance(head, ast.TypeBuiltin) and head.builtin == builtin_name:
            return arguments
        raise TypeError_(f"expected {builtin_name}, got {lf_type}")

    def con_args(self, lf_type: object) -> tuple[ast.QualifiedName, list[object]]:
        lf_type = self.expand(lf_type)
        head, arguments = type_head_and_args(lf_type)
        if isinstance(head, ast.TypeCon):
            return head.tycon, arguments
        raise TypeError_(f"expected a type constructor application, got {lf_type}")

    def data_type_field(self, tycon: ast.QualifiedName, type_args: tuple[object, ...] | list[object], field: str) -> object:
        data_type = self.program.data_types[tycon]
        mapping = {name: arg for (name, _), arg in zip(data_type.params, type_args)}
        for field_name, field_type in data_type.fields:
            if field_name == field:
                return substitute(field_type, mapping)
        raise TypeError_(f"{tycon} has no field or constructor {field}")


# Builtin function signatures (Daml-LF 2)

TYPE_TOKEN = re.compile(r"\s*(forall|->|\(|\)|\.|:|<|>|,|[A-Za-z_][A-Za-z0-9_]*)")
BUILTIN_TYPE_NAMES = {
    "Unit": "UNIT", "Bool": "BOOL", "Int64": "INT64", "Text": "TEXT", "Party": "PARTY", "Numeric": "NUMERIC",
    "List": "LIST", "Optional": "OPTIONAL", "ContractId": "CONTRACT_ID", "Timestamp": "TIMESTAMP", "Date": "DATE",
    "TextMap": "TEXTMAP", "GenMap": "GENMAP", "Update": "UPDATE", "Any": "ANY", "AnyException": "ANY_EXCEPTION",
    "TypeRep": "TYPE_REP",
}


def parse_signature(text: str) -> object:
    tokens = [match for match in TYPE_TOKEN.findall(text)]
    position = 0

    def peek() -> str | None:
        return tokens[position] if position < len(tokens) else None

    def take(expected: str | None = None) -> str:
        nonlocal position
        token = tokens[position]
        if expected is not None and token != expected:
            raise ValueError(f"signature {text!r}: expected {expected}, got {token}")
        position += 1
        return token

    def parse_type() -> object:
        if peek() == "forall":
            take()
            binders = []
            while peek() != ".":
                if peek() == "(":
                    take("(")
                    name = take()
                    take(":")
                    kind = NAT if take() == "nat" else STAR
                    take(")")
                    binders.append((name, kind))
                else:
                    binders.append((take(), STAR))
            take(".")
            return ast.TypeForall(tuple(binders), parse_type())
        left = parse_application()
        if peek() == "->":
            take()
            return arrow(left, parse_type())
        return left

    def parse_application() -> object:
        result = parse_atom()
        while peek() not in (None, "->", ")", ".", ",", ">"):
            result = ast.TypeApp(result, parse_atom())
        return result

    def parse_atom() -> object:
        token = take()
        if token == "(":
            inner = parse_type()
            take(")")
            return inner
        if token == "<":
            fields = []
            while peek() != ">":
                name = take()
                take(":")
                fields.append((name, parse_type()))
                if peek() == ",":
                    take(",")
            take(">")
            return ast.TypeStruct(tuple(fields))
        if token in BUILTIN_TYPE_NAMES:
            return ast.TypeBuiltin(BUILTIN_TYPE_NAMES[token])
        return ast.TypeVar(token)

    result = parse_type()
    if position != len(tokens):
        raise ValueError(f"signature {text!r}: trailing tokens")
    return result


BUILTIN_SIGNATURES = {
    name: parse_signature(signature)
    for name, signature in {
        "ERROR": "forall a. Text -> a",
        "EQUAL": "forall a. a -> a -> Bool",
        "LESS": "forall a. a -> a -> Bool",
        "LESS_EQ": "forall a. a -> a -> Bool",
        "GREATER": "forall a. a -> a -> Bool",
        "GREATER_EQ": "forall a. a -> a -> Bool",
        "EQUAL_LIST": "forall a. (a -> a -> Bool) -> List a -> List a -> Bool",
        "ADD_INT64": "Int64 -> Int64 -> Int64",
        "SUB_INT64": "Int64 -> Int64 -> Int64",
        "MUL_INT64": "Int64 -> Int64 -> Int64",
        "DIV_INT64": "Int64 -> Int64 -> Int64",
        "MOD_INT64": "Int64 -> Int64 -> Int64",
        "INT64_TO_TEXT": "Int64 -> Text",
        "ADD_NUMERIC": "forall (n:nat). Numeric n -> Numeric n -> Numeric n",
        "SUB_NUMERIC": "forall (n:nat). Numeric n -> Numeric n -> Numeric n",
        "MUL_NUMERIC": "forall (n1:nat) (n2:nat) (n3:nat). Numeric n3 -> Numeric n1 -> Numeric n2 -> Numeric n3",
        "DIV_NUMERIC": "forall (n1:nat) (n2:nat) (n3:nat). Numeric n3 -> Numeric n1 -> Numeric n2 -> Numeric n3",
        "CAST_NUMERIC": "forall (n1:nat) (n2:nat). Numeric n2 -> Numeric n1 -> Numeric n2",
        "INT64_TO_NUMERIC": "forall (n:nat). Numeric n -> Int64 -> Numeric n",
        "NUMERIC_TO_INT64": "forall (n:nat). Numeric n -> Int64",
        "NUMERIC_TO_TEXT": "forall (n:nat). Numeric n -> Text",
        "APPEND_TEXT": "Text -> Text -> Text",
        "EXPLODE_TEXT": "Text -> List Text",
        "IMPLODE_TEXT": "List Text -> Text",
        "TEXT_TO_CODE_POINTS": "Text -> List Int64",
        "CODE_POINTS_TO_TEXT": "List Int64 -> Text",
        "TEXT_TO_HEX": "Text -> Text",
        "KECCAK256_TEXT": "Text -> Text",
        "SECP256K1_WITH_ECDSA_BOOL": "Text -> Text -> Text -> Bool",
        "PARTY_TO_TEXT": "Party -> Text",
        "TEXT_TO_PARTY": "Text -> Optional Party",
        "CONTRACT_ID_TO_TEXT": "forall a. ContractId a -> Optional Text",
        "COERCE_CONTRACT_ID": "forall a b. ContractId a -> ContractId b",
        "TIMESTAMP_TO_TEXT": "Timestamp -> Text",
        "DATE_TO_TEXT": "Date -> Text",
        "DATE_TO_UNIX_DAYS": "Date -> Int64",
        "UNIX_DAYS_TO_DATE": "Int64 -> Date",
        "TIMESTAMP_TO_UNIX_MICROSECONDS": "Timestamp -> Int64",
        "UNIX_MICROSECONDS_TO_TIMESTAMP": "Int64 -> Timestamp",
        "FOLDL": "forall a b. (b -> a -> b) -> b -> List a -> b",
        "FOLDR": "forall a b. (a -> b -> b) -> b -> List a -> b",
        "TEXTMAP_EMPTY": "forall a. TextMap a",
        "TEXTMAP_LOOKUP": "forall a. Text -> TextMap a -> Optional a",
        "TEXTMAP_TO_LIST": "forall a. TextMap a -> List <key: Text, value: a>",
        "GENMAP_EMPTY": "forall k v. GenMap k v",
        "GENMAP_INSERT": "forall k v. k -> v -> GenMap k v -> GenMap k v",
        "GENMAP_LOOKUP": "forall k v. k -> GenMap k v -> Optional v",
        "GENMAP_DELETE": "forall k v. k -> GenMap k v -> GenMap k v",
        "GENMAP_KEYS": "forall k v. GenMap k v -> List k",
        "GENMAP_VALUES": "forall k v. GenMap k v -> List v",
        "GENMAP_SIZE": "forall k v. GenMap k v -> Int64",
    }.items()
}
