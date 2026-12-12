"""Daml-LF expressions and updates as Lean terms.

A compiled expression is either a value (`Compiled.is_value`, Lean type `⟦τ⟧`) or a computation (Lean type
`DamlLF.M ⟦τ⟧`). Sub-computations are sequenced left to right with `DamlLF.bindM`, which fixes the Daml-LF
evaluation order in the generated text. Every expression's Daml-LF type is synthesised alongside, and each
bound variable and `match` carries its Lean type.
"""

from __future__ import annotations

import itertools
from dataclasses import dataclass

from . import ast
from .lean_names import lean_atom, term_atom
from .lean_types import instance_family_argument
from .types import BUILTIN_SIGNATURES, arrow, builtin, split_forall, substitute, type_head_and_args

UNIT_TYPE = ast.TypeBuiltin("UNIT")
BOOL_TYPE = ast.TypeBuiltin("BOOL")
INT64_TYPE = ast.TypeBuiltin("INT64")
TEXT_TYPE = ast.TypeBuiltin("TEXT")
PARTY_TYPE = ast.TypeBuiltin("PARTY")
TIMESTAMP_TYPE = ast.TypeBuiltin("TIMESTAMP")
DATE_TYPE = ast.TypeBuiltin("DATE")
ANY_TYPE = ast.TypeBuiltin("ANY")
ANY_EXCEPTION_TYPE = ast.TypeBuiltin("ANY_EXCEPTION")
TYPE_REP_TYPE = ast.TypeBuiltin("TYPE_REP")
NUMERIC_MAX_DIGITS = 38


class UnsupportedExpression(ValueError):
    pass


@dataclass(frozen=True)
class LeanTypeText:
    """A Lean type given as text, for generated nodes without a Daml-LF type."""

    text: str


@dataclass(frozen=True)
class Compiled:
    text: str
    is_value: bool
    lf_type: object


@dataclass(frozen=True)
class BuiltinSpec:
    lean_name: str
    type_param_names: tuple[str, ...]
    value_arity: int


BUILTINS: dict[str, BuiltinSpec] = {
    "ERROR": BuiltinSpec("DamlLF.Builtin.error", ("α",), 1),
    "EQUAL": BuiltinSpec("DamlLF.Builtin.equal", ("α",), 2),
    "LESS": BuiltinSpec("DamlLF.Builtin.less", ("α",), 2),
    "LESS_EQ": BuiltinSpec("DamlLF.Builtin.lessEq", ("α",), 2),
    "GREATER": BuiltinSpec("DamlLF.Builtin.greater", ("α",), 2),
    "GREATER_EQ": BuiltinSpec("DamlLF.Builtin.greaterEq", ("α",), 2),
    "EQUAL_LIST": BuiltinSpec("DamlLF.Builtin.equalList", ("α",), 3),
    "ADD_INT64": BuiltinSpec("DamlLF.Builtin.addInt64", (), 2),
    "SUB_INT64": BuiltinSpec("DamlLF.Builtin.subInt64", (), 2),
    "MUL_INT64": BuiltinSpec("DamlLF.Builtin.mulInt64", (), 2),
    "DIV_INT64": BuiltinSpec("DamlLF.Builtin.divInt64", (), 2),
    "MOD_INT64": BuiltinSpec("DamlLF.Builtin.modInt64", (), 2),
    "INT64_TO_TEXT": BuiltinSpec("DamlLF.Builtin.int64ToText", (), 1),
    "ADD_NUMERIC": BuiltinSpec("DamlLF.Builtin.addNumeric", ("scale",), 2),
    "SUB_NUMERIC": BuiltinSpec("DamlLF.Builtin.subNumeric", ("scale",), 2),
    "MUL_NUMERIC": BuiltinSpec("DamlLF.Builtin.mulNumeric", ("leftScale", "rightScale", "resultScale"), 3),
    "DIV_NUMERIC": BuiltinSpec("DamlLF.Builtin.divNumeric", ("leftScale", "rightScale", "resultScale"), 3),
    "CAST_NUMERIC": BuiltinSpec("DamlLF.Builtin.castNumeric", ("sourceScale", "targetScale"), 2),
    "INT64_TO_NUMERIC": BuiltinSpec("DamlLF.Builtin.int64ToNumeric", ("scale",), 2),
    "NUMERIC_TO_INT64": BuiltinSpec("DamlLF.Builtin.numericToInt64", ("scale",), 1),
    "NUMERIC_TO_TEXT": BuiltinSpec("DamlLF.Builtin.numericToText", ("scale",), 1),
    "APPEND_TEXT": BuiltinSpec("DamlLF.Builtin.appendText", (), 2),
    "EXPLODE_TEXT": BuiltinSpec("DamlLF.Builtin.explodeText", (), 1),
    "IMPLODE_TEXT": BuiltinSpec("DamlLF.Builtin.implodeText", (), 1),
    "TEXT_TO_CODE_POINTS": BuiltinSpec("DamlLF.Builtin.textToCodePoints", (), 1),
    "CODE_POINTS_TO_TEXT": BuiltinSpec("DamlLF.Builtin.codePointsToText", (), 1),
    "TEXT_TO_HEX": BuiltinSpec("DamlLF.Builtin.textToHex", (), 1),
    "KECCAK256_TEXT": BuiltinSpec("DamlLF.Builtin.keccak256Text", (), 1),
    "SECP256K1_WITH_ECDSA_BOOL": BuiltinSpec("DamlLF.Builtin.secp256k1WithEcdsaBool", (), 3),
    "PARTY_TO_TEXT": BuiltinSpec("DamlLF.Builtin.partyToText", (), 1),
    "TEXT_TO_PARTY": BuiltinSpec("DamlLF.Builtin.textToParty", (), 1),
    "CONTRACT_ID_TO_TEXT": BuiltinSpec("DamlLF.Builtin.contractIdToText", ("α",), 1),
    "COERCE_CONTRACT_ID": BuiltinSpec("DamlLF.Builtin.coerceContractId", ("α", "β"), 1),
    "TIMESTAMP_TO_TEXT": BuiltinSpec("DamlLF.Builtin.timestampToText", (), 1),
    "DATE_TO_TEXT": BuiltinSpec("DamlLF.Builtin.dateToText", (), 1),
    "DATE_TO_UNIX_DAYS": BuiltinSpec("DamlLF.Builtin.dateToUnixDays", (), 1),
    "UNIX_DAYS_TO_DATE": BuiltinSpec("DamlLF.Builtin.unixDaysToDate", (), 1),
    "TIMESTAMP_TO_UNIX_MICROSECONDS": BuiltinSpec("DamlLF.Builtin.timestampToUnixMicroseconds", (), 1),
    "UNIX_MICROSECONDS_TO_TIMESTAMP": BuiltinSpec("DamlLF.Builtin.unixMicrosecondsToTimestamp", (), 1),
    "FOLDL": BuiltinSpec("DamlLF.Builtin.foldl", ("α", "β"), 3),
    "FOLDR": BuiltinSpec("DamlLF.Builtin.foldr", ("α", "β"), 3),
    "TEXTMAP_EMPTY": BuiltinSpec("DamlLF.Builtin.textMapEmpty", ("α",), 0),
    "TEXTMAP_LOOKUP": BuiltinSpec("DamlLF.Builtin.textMapLookup", ("α",), 2),
    "TEXTMAP_TO_LIST": BuiltinSpec("DamlLF.Builtin.textMapToList", ("α",), 1),
    "GENMAP_EMPTY": BuiltinSpec("DamlLF.Builtin.genMapEmpty", ("κ", "α"), 0),
    "GENMAP_INSERT": BuiltinSpec("DamlLF.Builtin.genMapInsert", ("κ", "α"), 3),
    "GENMAP_LOOKUP": BuiltinSpec("DamlLF.Builtin.genMapLookup", ("κ", "α"), 2),
    "GENMAP_DELETE": BuiltinSpec("DamlLF.Builtin.genMapDelete", ("κ", "α"), 2),
    "GENMAP_KEYS": BuiltinSpec("DamlLF.Builtin.genMapKeys", ("κ", "α"), 1),
    "GENMAP_VALUES": BuiltinSpec("DamlLF.Builtin.genMapValues", ("κ", "α"), 1),
    "GENMAP_SIZE": BuiltinSpec("DamlLF.Builtin.genMapSize", ("κ", "α"), 1),
}


def indent(text: str, prefix: str = "  ") -> str:
    return "\n".join(prefix + line if line else line for line in text.split("\n"))


def lean_string_literal_escaped(text: str) -> str:
    parts = []
    for character in text:
        if character == '"':
            parts.append('\\"')
        elif character == "\\":
            parts.append("\\\\")
        elif character == "\n":
            parts.append("\\n")
        elif character == "\t":
            parts.append("\\t")
        elif character == "\r":
            parts.append("\\r")
        elif ord(character) < 0x20 or ord(character) == 0x7F:
            parts.append(f"\\x{ord(character):02x}")
        else:
            parts.append(character)
    return '"' + "".join(parts) + '"'


def numeric_literal(literal: str) -> tuple[int, int]:
    """Scale and mantissa of a Daml-LF numeric literal."""
    negative = literal.startswith("-")
    unsigned = literal[1:] if negative else literal
    if unsigned.count(".") != 1:
        raise UnsupportedExpression(f"numeric literal {literal}")
    integer_digits, fraction_digits = unsigned.split(".")
    digits = integer_digits + fraction_digits
    if not digits or not digits.isdigit() or len(fraction_digits) > 37:
        raise UnsupportedExpression(f"numeric literal {literal}")
    mantissa = int(digits) * (-1 if negative else 1)
    if abs(mantissa) >= 10**NUMERIC_MAX_DIGITS:
        raise UnsupportedExpression(f"numeric literal {literal} out of range")
    return len(fraction_digits), mantissa


class Scope:
    """Expression variables with their Daml-LF types."""

    def __init__(self, variables: dict[str, object] | None = None):
        self.variables = variables or {}

    def bind(self, name: str, lf_type: object) -> "Scope":
        updated = dict(self.variables)
        updated[name] = lf_type
        return Scope(updated)

    def bind_many(self, bindings: list[tuple[str, object]]) -> "Scope":
        updated = dict(self.variables)
        updated.update(bindings)
        return Scope(updated)

    def lookup(self, name: str) -> object:
        if name not in self.variables:
            raise UnsupportedExpression(f"unbound variable {name}")
        return self.variables[name]


class ExprCompiler:
    """Compiles expressions. `context` is the LeanProgram that owns names, types and node references."""

    def __init__(self, context):
        self.context = context
        self.environment = context.environment
        self.fresh_counter = itertools.count()

    # Helpers

    def fresh(self, hint: str) -> str:
        return f"{hint}'{next(self.fresh_counter)}"

    def type_text(self, lf_type: object) -> str:
        if isinstance(lf_type, LeanTypeText):
            return lf_type.text
        return self.context.lean_types.type_text(lf_type)

    def computation(self, compiled: Compiled) -> str:
        return compiled.text if not compiled.is_value else f"(DamlLF.pureM {compiled.text})"

    def bind(self, compiled: Compiled, continuation, hint: str = "v") -> Compiled:
        """Sequence `compiled`, then `continuation(value_text)`."""
        if compiled.is_value:
            return continuation(compiled.text)
        name = self.fresh(hint)
        inner = continuation(name)
        text = (
            f"(DamlLF.bindM\n{indent(compiled.text)}\n"
            f"  fun ({name} : {self.type_text(compiled.lf_type)}) =>\n{indent(self.computation(inner))})"
        )
        return Compiled(text, False, inner.lf_type)

    def bind_all(self, compiled_list: list[Compiled], continuation, hint: str = "v") -> Compiled:
        """Sequence a list left to right; `continuation` gets the value texts."""
        values: list[str] = []

        def step(index: int) -> Compiled:
            if index == len(compiled_list):
                return continuation(values)

            def after(value_text: str) -> Compiled:
                values.append(value_text)
                return step(index + 1)

            return self.bind(compiled_list[index], after, hint)

        return step(0)

    def value(self, text: str, lf_type: object) -> Compiled:
        return Compiled(text, True, lf_type)

    def comp(self, text: str, lf_type: object) -> Compiled:
        return Compiled(text, False, lf_type)

    def apply_value(self, function_text: str, function_type: object, argument_text: str) -> Compiled:
        argument_type, result_type = self.environment.as_arrow(function_type)
        return self.comp(f"({function_text} {argument_text})", result_type)

    def instantiate_value(self, function_text: str, function_type: object, type_argument: object) -> Compiled:
        forall_type = self.environment.as_forall(function_type)
        (name, kind), rest = split_forall(forall_type)
        family = instance_family_argument(kind)
        application = f"({function_text} {self.type_text(type_argument)} {family})".replace(" )", ")")
        return self.comp(application, substitute(rest, {name: type_argument}))

    # Dispatch

    def compile(self, expr: object, scope: Scope) -> Compiled:
        handler = getattr(self, f"compile_{type(expr).__name__}", None)
        if handler is None:
            raise UnsupportedExpression(f"expression {type(expr).__name__}")
        return handler(expr, scope)

    def compile_ExprVar(self, expr: ast.ExprVar, scope: Scope) -> Compiled:
        return self.value(term_atom(expr.name), scope.lookup(expr.name))

    def compile_ExprVal(self, expr: ast.ExprVal, scope: Scope) -> Compiled:
        return self.context.reference(("value", expr.value), self.context.value_type(expr.value))

    def compile_ExprBuiltinCon(self, expr: ast.ExprBuiltinCon, scope: Scope) -> Compiled:
        return {
            "CON_UNIT": self.value("()", UNIT_TYPE),
            "CON_TRUE": self.value("true", BOOL_TYPE),
            "CON_FALSE": self.value("false", BOOL_TYPE),
        }[expr.con]

    def compile_ExprLiteral(self, expr: ast.ExprLiteral, scope: Scope) -> Compiled:
        if expr.kind == "int64":
            return self.value(f"({expr.value} : Int)", INT64_TYPE)
        if expr.kind == "text":
            return self.value(lean_string_literal_escaped(expr.value), TEXT_TYPE)
        if expr.kind == "numeric":
            scale, mantissa = numeric_literal(expr.value)
            return self.value(f"(⟨{mantissa}⟩ : DamlLF.Numeric {scale})", builtin("NUMERIC", ast.TypeNat(scale)))
        if expr.kind == "timestamp":
            return self.value(f"(⟨{expr.value}⟩ : DamlLF.Timestamp)", TIMESTAMP_TYPE)
        if expr.kind == "date":
            return self.value(f"(⟨{expr.value}⟩ : DamlLF.Date)", DATE_TYPE)
        raise UnsupportedExpression(f"literal kind {expr.kind}")

    # Builtins

    def builtin_call_text(self, name: str, type_args: list[object], value_args: list[str]) -> str:
        spec = BUILTINS[name]
        named = " ".join(f"({param} := {self.type_text(t)})" for param, t in zip(spec.type_param_names, type_args))
        return "(" + " ".join(part for part in [spec.lean_name, named, *value_args] if part) + ")"

    def builtin_value(self, name: str, type_args: list[object]) -> Compiled:
        """A builtin as a curried Daml-LF value after its first `len(type_args)` type arguments."""
        if name not in BUILTINS:
            raise UnsupportedExpression(f"builtin {name}")
        spec = BUILTINS[name]
        signature = BUILTIN_SIGNATURES[name]
        remaining_type = signature
        applied: list[object] = []
        for type_argument in type_args:
            forall_type = self.environment.as_forall(remaining_type)
            (param_name, _), rest = split_forall(forall_type)
            remaining_type = substitute(rest, {param_name: type_argument})
            applied.append(type_argument)
        return self.builtin_lambda(name, spec, applied, remaining_type, [])

    def builtin_lambda(self, name: str, spec: BuiltinSpec, type_args: list[object], remaining_type: object,
                       value_args: list[str]) -> Compiled:
        if len(type_args) < len(spec.type_param_names):
            forall_type = self.environment.as_forall(remaining_type)
            (param_name, kind), rest = split_forall(forall_type)
            fresh_name = self.fresh("τ")
            inner = self.builtin_lambda(
                name, spec, type_args + [ast.TypeVar(fresh_name)], substitute(rest, {param_name: ast.TypeVar(fresh_name)}), value_args
            )
            from .lean_types import type_var_binder
            return self.value(f"(fun {type_var_binder(fresh_name, kind)} =>\n{indent(self.computation(inner))})", remaining_type)
        if len(value_args) < spec.value_arity:
            argument_type, result_type = self.environment.as_arrow(remaining_type)
            argument_name = self.fresh("x")
            inner = self.builtin_lambda(name, spec, type_args, result_type, value_args + [argument_name])
            return self.value(
                f"(fun ({argument_name} : {self.type_text(argument_type)}) =>\n{indent(self.computation(inner))})", remaining_type
            )
        return self.comp(self.builtin_call_text(name, type_args, value_args), remaining_type)

    # Application

    def compile_ExprApp(self, expr: ast.ExprApp, scope: Scope) -> Compiled:
        function, arguments = expr.fun, list(expr.args)
        while isinstance(function, ast.ExprApp):
            arguments = list(function.args) + arguments
            function = function.fun
        head, type_arguments = function, []
        if isinstance(function, ast.ExprTyApp):
            head, type_arguments = function.expr, list(function.types)
            while isinstance(head, ast.ExprTyApp):
                type_arguments = list(head.types) + type_arguments
                head = head.expr
        if isinstance(head, ast.ExprBuiltinFunction) and head.builtin in BUILTINS:
            spec = BUILTINS[head.builtin]
            if len(type_arguments) == len(spec.type_param_names) and len(arguments) >= spec.value_arity:
                return self.saturated_builtin(head.builtin, type_arguments, arguments, scope)
        compiled_function = self.compile(function, scope)
        compiled_arguments = [self.compile(argument, scope) for argument in arguments]

        def apply_all(values: list[str]) -> Compiled:
            function_text, argument_texts = values[0], values[1:]
            return self.apply_chain(function_text, compiled_function.lf_type, argument_texts)

        return self.bind_all([compiled_function] + compiled_arguments, apply_all, "a")

    def apply_chain(self, function_text: str, function_type: object, argument_texts: list[str]) -> Compiled:
        result = self.apply_value(function_text, function_type, argument_texts[0])
        for argument_text in argument_texts[1:]:
            current = result
            result = self.bind(current, lambda function_value, argument_text=argument_text, current=current: self.apply_value(
                function_value, current.lf_type, argument_text), "f")
        return result

    def saturated_builtin(self, name: str, type_arguments: list[object], arguments: list[object], scope: Scope) -> Compiled:
        spec = BUILTINS[name]
        signature = BUILTIN_SIGNATURES[name]
        remaining_type = signature
        for type_argument in type_arguments:
            forall_type = self.environment.as_forall(remaining_type)
            (param_name, _), rest = split_forall(forall_type)
            remaining_type = substitute(rest, {param_name: type_argument})
        result_type = remaining_type
        for _ in range(spec.value_arity):
            _, result_type = self.environment.as_arrow(result_type)
        compiled_arguments = [self.compile(argument, scope) for argument in arguments]

        def call(values: list[str]) -> Compiled:
            direct, extra = values[: spec.value_arity], values[spec.value_arity :]
            result = self.comp(self.builtin_call_text(name, type_arguments, direct), result_type)
            if not extra:
                return result
            return self.bind(result, lambda function_value: self.apply_chain(function_value, result_type, extra), "f")

        return self.bind_all(compiled_arguments, call, "a")

    def compile_ExprBuiltinFunction(self, expr: ast.ExprBuiltinFunction, scope: Scope) -> Compiled:
        return self.builtin_value(expr.builtin, [])

    def compile_ExprTyApp(self, expr: ast.ExprTyApp, scope: Scope) -> Compiled:
        head, type_arguments = expr.expr, list(expr.types)
        while isinstance(head, ast.ExprTyApp):
            type_arguments = list(head.types) + type_arguments
            head = head.expr
        if isinstance(head, ast.ExprBuiltinFunction):
            spec = BUILTINS.get(head.builtin)
            if spec is not None and len(type_arguments) == len(spec.type_param_names) and spec.value_arity == 0:
                return self.saturated_builtin(head.builtin, type_arguments, [], scope)
            if spec is not None and len(type_arguments) <= len(spec.type_param_names):
                return self.builtin_value(head.builtin, type_arguments)
        compiled = self.compile(head, scope)

        def instantiate_all(function_text: str) -> Compiled:
            result = self.instantiate_value(function_text, compiled.lf_type, type_arguments[0])
            for type_argument in type_arguments[1:]:
                current = result
                result = self.bind(current, lambda value_text, current=current, type_argument=type_argument: self.instantiate_value(
                    value_text, current.lf_type, type_argument), "g")
            return result

        return self.bind(compiled, instantiate_all, "p")

    # Abstractions and binding forms

    def compile_ExprAbs(self, expr: ast.ExprAbs, scope: Scope) -> Compiled:
        def build(params: list[tuple[str, object]], inner_scope: Scope) -> Compiled:
            (name, param_type), rest = params[0], params[1:]
            body_scope = inner_scope.bind(name, param_type)
            body = build(rest, body_scope) if rest else self.compile(expr.body, body_scope)
            return self.value(
                f"(fun ({term_atom(name)} : {self.type_text(param_type)}) =>\n{indent(self.computation(body))})",
                arrow(param_type, body.lf_type),
            )

        return build(list(expr.params), scope)

    def compile_ExprTyAbs(self, expr: ast.ExprTyAbs, scope: Scope) -> Compiled:
        from .lean_types import type_var_binder

        def build(params: list[tuple[str, object]]) -> Compiled:
            (name, kind), rest = params[0], params[1:]
            body = build(rest) if rest else self.compile(expr.body, scope)
            return self.value(
                f"(fun {type_var_binder(name, kind)} =>\n{indent(self.computation(body))})",
                ast.TypeForall(((name, kind),), body.lf_type),
            )

        return build(list(expr.params))

    def compile_ExprLet(self, expr: ast.ExprLet, scope: Scope) -> Compiled:
        def step(index: int, inner_scope: Scope) -> Compiled:
            if index == len(expr.bindings):
                return self.compile(expr.body, inner_scope)
            binding = expr.bindings[index]
            bound = self.compile(binding.bound, inner_scope)
            next_scope = inner_scope.bind(binding.name, binding.type)
            rest = step(index + 1, next_scope)
            name = term_atom(binding.name)
            binder_type = self.type_text(binding.type)
            if bound.is_value:
                return self.comp(
                    f"(let {name} : {binder_type} :=\n{indent(bound.text)};\n{indent(self.computation(rest))})", rest.lf_type
                )
            return self.comp(
                f"(DamlLF.bindM\n{indent(bound.text)}\n  fun ({name} : {binder_type}) =>\n{indent(self.computation(rest))})",
                rest.lf_type,
            )

        return step(0, scope)

    # Records, variants, enums, structs

    def record_fields(self, tycon: ast.QualifiedName) -> list[str]:
        data_type = self.context.program.data_types[tycon]
        if data_type.shape != "record":
            raise UnsupportedExpression(f"{tycon} is not a record")
        return [name for name, _ in data_type.fields]

    def type_args_text(self, type_args: tuple[object, ...]) -> str:
        return " ".join(self.type_text(t) for t in type_args)

    def constructor_text(self, tycon: ast.QualifiedName, type_args: tuple[object, ...], constructor: str) -> str:
        head = "@" + (self.context.names.global_name(tycon, ("mk",)) if constructor == "mk"
                      else self.context.names.constructor_name(tycon, constructor))
        return f"{head} {self.type_args_text(type_args)}".rstrip()

    def compile_ExprRecCon(self, expr: ast.ExprRecCon, scope: Scope) -> Compiled:
        declared = self.record_fields(expr.tycon)
        given_names = [name for name, _ in expr.fields]
        if sorted(given_names) != sorted(declared):
            raise UnsupportedExpression(f"record construction of {expr.tycon} with fields {given_names}")
        compiled_fields = [self.compile(field_expr, scope) for _, field_expr in expr.fields]
        record_type = self.con_type(expr.tycon, expr.type_args)

        def build(values: list[str]) -> Compiled:
            by_name = dict(zip(given_names, values))
            arguments = " ".join(by_name[name] for name in declared)
            return self.value(f"({self.constructor_text(expr.tycon, expr.type_args, 'mk')} {arguments})", record_type)

        return self.bind_all(compiled_fields, build, "r")

    def con_type(self, tycon: ast.QualifiedName, type_args: tuple[object, ...]) -> object:
        result: object = ast.TypeCon(tycon)
        for type_argument in type_args:
            result = ast.TypeApp(result, type_argument)
        return result

    def projection_text(self, tycon: ast.QualifiedName, type_args: tuple[object, ...], field: str, record_text: str) -> str:
        head = "@" + self.context.names.global_name(tycon, (field,))
        return f"({head} {self.type_args_text(type_args)} {record_text})".replace("  ", " ")

    def compile_ExprRecProj(self, expr: ast.ExprRecProj, scope: Scope) -> Compiled:
        field_type = self.environment.data_type_field(expr.tycon, expr.type_args, expr.field)
        record = self.compile(expr.record, scope)
        return self.bind(record, lambda record_text: self.value(
            self.projection_text(expr.tycon, expr.type_args, expr.field, record_text), field_type), "r")

    def compile_ExprRecUpd(self, expr: ast.ExprRecUpd, scope: Scope) -> Compiled:
        declared = self.record_fields(expr.tycon)
        if expr.field not in declared:
            raise UnsupportedExpression(f"{expr.tycon} has no field {expr.field}")
        record = self.compile(expr.record, scope)
        update = self.compile(expr.update, scope)
        record_type = self.con_type(expr.tycon, expr.type_args)

        def build(values: list[str]) -> Compiled:
            record_text, update_text = values
            arguments = " ".join(
                update_text if name == expr.field else self.projection_text(expr.tycon, expr.type_args, name, record_text)
                for name in declared
            )
            return self.value(f"({self.constructor_text(expr.tycon, expr.type_args, 'mk')} {arguments})", record_type)

        return self.bind_all([record, update], build, "r")

    def compile_ExprVariantCon(self, expr: ast.ExprVariantCon, scope: Scope) -> Compiled:
        self.environment.data_type_field(expr.tycon, expr.type_args, expr.constructor)
        argument = self.compile(expr.argument, scope)
        variant_type = self.con_type(expr.tycon, expr.type_args)
        return self.bind(argument, lambda argument_text: self.value(
            f"({self.constructor_text(expr.tycon, expr.type_args, expr.constructor)} {argument_text})", variant_type), "c")

    def compile_ExprEnumCon(self, expr: ast.ExprEnumCon, scope: Scope) -> Compiled:
        data_type = self.context.program.data_types[expr.tycon]
        if expr.constructor not in data_type.enum_constructors:
            raise UnsupportedExpression(f"{expr.tycon} has no enum constructor {expr.constructor}")
        return self.value(self.context.names.constructor_name(expr.tycon, expr.constructor), ast.TypeCon(expr.tycon))

    def struct_constructor(self, field_names: list[str], field_types: dict[str, object], values: dict[str, str]) -> Compiled:
        struct_type = ast.TypeStruct(tuple((name, field_types[name]) for name in field_names))
        shape = self.context.lean_types.shapes.shape_name(tuple(field_names))
        ordered = sorted(field_names)
        arguments = " ".join(values[name] for name in ordered)
        constructor = f"{shape}.mk {arguments}".rstrip()
        return self.value(f"({constructor} : {self.type_text(struct_type)})", struct_type)

    def compile_ExprStructCon(self, expr: ast.ExprStructCon, scope: Scope) -> Compiled:
        names = [name for name, _ in expr.fields]
        compiled_fields = [self.compile(field_expr, scope) for _, field_expr in expr.fields]
        field_types = {name: compiled.lf_type for name, compiled in zip(names, compiled_fields)}
        return self.bind_all(compiled_fields, lambda values: self.struct_constructor(names, field_types, dict(zip(names, values))), "s")

    def struct_projection_text(self, struct_type: ast.TypeStruct, field: str, struct_text: str) -> str:
        shape = self.context.lean_types.shapes.shape_name(tuple(name for name, _ in struct_type.fields))
        return f"({shape}.{lean_atom(field)} {struct_text})"

    def compile_ExprStructProj(self, expr: ast.ExprStructProj, scope: Scope) -> Compiled:
        struct = self.compile(expr.struct, scope)
        struct_type = self.environment.as_struct(struct.lf_type)
        field_types = dict(struct_type.fields)
        if expr.field not in field_types:
            raise UnsupportedExpression(f"struct has no field {expr.field}")
        return self.bind(struct, lambda struct_text: self.value(
            self.struct_projection_text(struct_type, expr.field, struct_text), field_types[expr.field]), "s")

    def compile_ExprStructUpd(self, expr: ast.ExprStructUpd, scope: Scope) -> Compiled:
        struct = self.compile(expr.struct, scope)
        update = self.compile(expr.update, scope)
        struct_type = self.environment.as_struct(struct.lf_type)
        names = [name for name, _ in struct_type.fields]
        field_types = dict(struct_type.fields)

        def build(values: list[str]) -> Compiled:
            struct_text, update_text = values
            by_name = {
                name: update_text if name == expr.field else self.struct_projection_text(struct_type, name, struct_text)
                for name in names
            }
            return self.struct_constructor(names, field_types, by_name)

        return self.bind_all([struct, update], build, "s")

    # Lists and optionals

    def compile_ExprNil(self, expr: ast.ExprNil, scope: Scope) -> Compiled:
        return self.value(f"([] : List {self.type_text(expr.element_type)})", builtin("LIST", expr.element_type))

    def compile_ExprCons(self, expr: ast.ExprCons, scope: Scope) -> Compiled:
        compiled = [self.compile(element, scope) for element in expr.front] + [self.compile(expr.tail, scope)]
        list_type = builtin("LIST", expr.element_type)

        def build(values: list[str]) -> Compiled:
            return self.value("(" + " :: ".join(values) + ")", list_type)

        return self.bind_all(compiled, build, "l")

    def compile_ExprOptionalNone(self, expr: ast.ExprOptionalNone, scope: Scope) -> Compiled:
        return self.value(f"(none : Option {self.type_text(expr.element_type)})", builtin("OPTIONAL", expr.element_type))

    def compile_ExprOptionalSome(self, expr: ast.ExprOptionalSome, scope: Scope) -> Compiled:
        element = self.compile(expr.value, scope)
        return self.bind(element, lambda text: self.value(f"(some {text})", builtin("OPTIONAL", expr.element_type)), "o")

    # Case

    def compile_ExprCase(self, expr: ast.ExprCase, scope: Scope) -> Compiled:
        scrutinee = self.compile(expr.scrutinee, scope)
        return self.bind(scrutinee, lambda scrutinee_text: self.case_on(scrutinee_text, scrutinee.lf_type, expr, scope), "m")

    def case_on(self, scrutinee_text: str, scrutinee_type: object, expr: ast.ExprCase, scope: Scope) -> Compiled:
        expanded = self.environment.expand(scrutinee_type)
        head, type_args = type_head_and_args(expanded)
        universe = self.case_universe(head)
        arms: list[tuple[str, Compiled]] = []
        covered: set[str] = set()
        for alternative in expr.alternatives:
            pattern = alternative.pattern
            if isinstance(pattern, ast.PatternDefault):
                if universe is not None and covered >= universe:
                    break
                arms.append(("_", self.compile(alternative.body, scope)))
                covered = set(universe or ()) | {"_"}
                break
            key, pattern_text, arm_scope = self.pattern_text(pattern, head, type_args, scope)
            if key in covered:
                continue
            covered.add(key)
            arms.append((pattern_text, self.compile(alternative.body, arm_scope)))
            if universe is not None and covered >= universe:
                break
        exhaustive = "_" in covered or (universe is not None and covered >= universe)
        result_type = arms[0][1].lf_type
        lines = [f"(match {scrutinee_text} with"]
        for pattern_text, body in arms:
            lines.append(f"  | {pattern_text} =>\n{indent(self.computation(body), '    ')}")
        if not exhaustive:
            lines.append("  | _ => DamlLF.failM DamlLF.DamlError.matchFailure")
        lines[-1] += f" : DamlLF.M {self.type_text(result_type)})"
        return self.comp("\n".join(lines), result_type)

    def case_universe(self, head: object) -> set[str] | None:
        if isinstance(head, ast.TypeBuiltin):
            return {"BOOL": {"CON_TRUE", "CON_FALSE"}, "UNIT": {"CON_UNIT"}, "LIST": {"nil", "cons"},
                    "OPTIONAL": {"none", "some"}}.get(head.builtin)
        if isinstance(head, ast.TypeCon):
            data_type = self.context.program.data_types[head.tycon]
            if data_type.shape == "variant":
                return {name for name, _ in data_type.fields}
            if data_type.shape == "enum":
                return set(data_type.enum_constructors)
        return None

    def pattern_text(self, pattern: object, head: object, type_args: list[object], scope: Scope) -> tuple[str, str, Scope]:
        if isinstance(pattern, ast.PatternVariant):
            argument_type = self.environment.data_type_field(pattern.tycon, type_args, pattern.constructor)
            constructor = self.context.names.constructor_name(pattern.tycon, pattern.constructor)
            return pattern.constructor, f"{constructor} {term_atom(pattern.binder)}", scope.bind(pattern.binder, argument_type)
        if isinstance(pattern, ast.PatternEnum):
            return pattern.constructor, self.context.names.constructor_name(pattern.tycon, pattern.constructor), scope
        if isinstance(pattern, ast.PatternBuiltinCon):
            return pattern.con, {"CON_TRUE": "true", "CON_FALSE": "false", "CON_UNIT": "()"}[pattern.con], scope
        if isinstance(pattern, ast.PatternNil):
            return "nil", "[]", scope
        if isinstance(pattern, ast.PatternCons):
            element_type = type_args[0]
            return "cons", f"{term_atom(pattern.head)} :: {term_atom(pattern.tail)}", scope.bind_many(
                [(pattern.head, element_type), (pattern.tail, builtin("LIST", element_type))]
            )
        if isinstance(pattern, ast.PatternNone):
            return "none", "none", scope
        if isinstance(pattern, ast.PatternSome):
            return "some", f"some {term_atom(pattern.binder)}", scope.bind(pattern.binder, type_args[0])
        raise UnsupportedExpression(f"pattern {pattern}")

    # Any, exceptions, type representations

    def compile_ExprToAny(self, expr: ast.ExprToAny, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        type_text = self.type_text(expr.type)
        return self.bind(inner, lambda text: self.comp(
            f"(DamlLF.bindM (DamlLF.DamlType.toValue {text}) fun encoded => DamlLF.pureM "
            f"({{ typeRep := DamlLF.typeRepOf {type_text}, value := encoded }} : DamlLF.AnyValue))", ANY_TYPE), "y")

    def compile_ExprFromAny(self, expr: ast.ExprFromAny, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        type_text = self.type_text(expr.type)
        return self.bind(inner, lambda text: self.value(
            f"(if {text}.typeRep == DamlLF.typeRepOf {type_text} then (DamlLF.DamlType.fromValue {text}.value : Option {type_text}) else none)",
            builtin("OPTIONAL", expr.type)), "y")

    def compile_ExprTypeRep(self, expr: ast.ExprTypeRep, scope: Scope) -> Compiled:
        return self.value(f"(DamlLF.typeRepOf {self.type_text(expr.type)})", TYPE_REP_TYPE)

    def exception_type_id(self, exception_type: object) -> tuple[ast.QualifiedName, str]:
        tycon, _ = self.environment.con_args(exception_type)
        if tycon not in self.context.program.exceptions:
            raise UnsupportedExpression(f"{tycon} is not an exception")
        fields = self.context.program.data_types[tycon].fields
        if [name for name, _ in fields] != ["message"] or self.environment.expand(fields[0][1]) != TEXT_TYPE:
            raise UnsupportedExpression(f"exception {tycon} is not a record with one Text field `message`")
        return tycon, self.context.names.template_id(tycon)

    def compile_ExprThrow(self, expr: ast.ExprThrow, scope: Scope) -> Compiled:
        tycon, exception_id = self.exception_type_id(expr.exception_type)
        inner = self.compile(expr.exception, scope)
        return self.bind(inner, lambda text: self.comp(
            f"(DamlLF.failM (DamlLF.DamlError.thrown {lean_string_literal_escaped(exception_id)} "
            f"{self.projection_text(tycon, (), 'message', text)}) : DamlLF.M {self.type_text(expr.return_type)})",
            expr.return_type), "e")

    def compile_ExprToAnyException(self, expr: ast.ExprToAnyException, scope: Scope) -> Compiled:
        tycon, exception_id = self.exception_type_id(expr.type)
        inner = self.compile(expr.expr, scope)
        return self.bind(inner, lambda text: self.value(
            f"({{ exceptionType := {lean_string_literal_escaped(exception_id)}, message := "
            f"{self.projection_text(tycon, (), 'message', text)} }} : DamlLF.AnyException)", ANY_EXCEPTION_TYPE), "e")

    def compile_ExprFromAnyException(self, expr: ast.ExprFromAnyException, scope: Scope) -> Compiled:
        tycon, exception_id = self.exception_type_id(expr.type)
        inner = self.compile(expr.expr, scope)
        constructor = self.constructor_text(tycon, (), "mk")
        return self.bind(inner, lambda text: self.value(
            f"(if {text}.exceptionType == {lean_string_literal_escaped(exception_id)} then some ({constructor} {text}.message) else none)",
            builtin("OPTIONAL", expr.type)), "e")

    # Interfaces

    def compile_ExprToInterface(self, expr: ast.ExprToInterface, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        conversion = self.context.reference(("tpl.toInterface", expr.template, expr.interface), None)
        return self.bind_all([conversion, inner], lambda values: self.comp(f"({values[0]} {values[1]})", ast.TypeCon(expr.interface)), "i")

    def compile_ExprFromInterface(self, expr: ast.ExprFromInterface, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        template_id = lean_string_literal_escaped(self.context.names.template_id(expr.template))
        template_type = self.type_text(ast.TypeCon(expr.template))
        return self.bind(inner, lambda text: self.value(
            f"(if {text}.templateId == {template_id} then (DamlLF.DamlType.fromValue {text}.payload : Option {template_type}) else none)",
            builtin("OPTIONAL", ast.TypeCon(expr.template))), "i")

    def compile_ExprUnsafeFromInterface(self, expr: ast.ExprUnsafeFromInterface, scope: Scope) -> Compiled:
        contract_id = self.compile(expr.contract_id, scope)
        inner = self.compile(expr.expr, scope)
        template_id = lean_string_literal_escaped(self.context.names.template_id(expr.template))
        template_type = self.type_text(ast.TypeCon(expr.template))
        return self.bind_all([contract_id, inner], lambda values: self.comp(
            f"(if {values[1]}.templateId == {template_id} then (match (DamlLF.DamlType.fromValue {values[1]}.payload : Option {template_type}) with "
            f"| some payload => DamlLF.pureM payload | none => DamlLF.failM (DamlLF.DamlError.wronglyTypedContract {template_id} {values[1]}.templateId)) "
            f"else DamlLF.failM (DamlLF.DamlError.wronglyTypedContract {template_id} {values[1]}.templateId))",
            ast.TypeCon(expr.template)), "i")

    def method_type(self, interface: ast.QualifiedName, method: str) -> object:
        for method_def in self.context.program.interfaces[interface].methods:
            if method_def.name == method:
                return method_def.type
        raise UnsupportedExpression(f"{interface} has no method {method}")

    def compile_ExprCallInterface(self, expr: ast.ExprCallInterface, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        dispatch = self.context.reference(("if.method", expr.interface, expr.method), None)
        return self.bind_all([dispatch, inner], lambda values: self.comp(
            f"({values[0]} {values[1]})", self.method_type(expr.interface, expr.method)), "i")

    def compile_ExprViewInterface(self, expr: ast.ExprViewInterface, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        dispatch = self.context.reference(("if.view", expr.interface), None)
        return self.bind_all([dispatch, inner], lambda values: self.comp(
            f"({values[0]} {values[1]})", self.context.program.interfaces[expr.interface].view), "i")

    def compile_ExprSignatoryInterface(self, expr: ast.ExprSignatoryInterface, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        return self.bind(inner, lambda text: self.value(f"{text}.signatories", builtin("LIST", PARTY_TYPE)), "i")

    def compile_ExprObserverInterface(self, expr: ast.ExprObserverInterface, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        return self.bind(inner, lambda text: self.value(f"{text}.observers", builtin("LIST", PARTY_TYPE)), "i")

    def compile_ExprInterfaceTemplateTypeRep(self, expr: ast.ExprInterfaceTemplateTypeRep, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        return self.bind(inner, lambda text: self.value(f"(DamlLF.TypeRep.con {text}.templateId [])", TYPE_REP_TYPE), "i")

    def compile_ExprToRequiredInterface(self, expr: ast.ExprToRequiredInterface, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        return self.bind(inner, lambda text: self.value(text, ast.TypeCon(expr.required)), "i")

    def compile_ExprFromRequiredInterface(self, expr: ast.ExprFromRequiredInterface, scope: Scope) -> Compiled:
        inner = self.compile(expr.expr, scope)
        known = self.context.reference(("if.known", expr.requiring), None)
        return self.bind_all([known, inner], lambda values: self.value(
            f"(DamlLF.Ledger.requiringInterfaceValue {lean_string_literal_escaped(self.context.names.template_id(expr.requiring))} {values[0]} {values[1]})",
            builtin("OPTIONAL", ast.TypeCon(expr.requiring))), "i")

    def compile_ExprUnsafeFromRequiredInterface(self, expr, scope: Scope) -> Compiled:
        raise UnsupportedExpression("unsafe_from_required_interface")

    def compile_ExprExperimental(self, expr, scope: Scope) -> Compiled:
        raise UnsupportedExpression(f"experimental builtin {expr.name}")

    # Updates

    def compile_ExprUpdate(self, expr: ast.ExprUpdate, scope: Scope) -> Compiled:
        text, result_type = self.update(expr.update, scope)
        return self.value(text, builtin("UPDATE", result_type))

    def run_update_expr(self, expr: object, scope: Scope) -> tuple[str, object]:
        """An expression of type `Update τ`, run inside the Update monad."""
        if isinstance(expr, ast.ExprUpdate):
            return self.update(expr.update, scope)
        compiled = self.compile(expr, scope)
        (result_type,) = self.environment.builtin_args(compiled.lf_type, "UPDATE")
        if compiled.is_value:
            return compiled.text, result_type
        return f"(DamlLF.Ledger.ofM\n{indent(compiled.text)} >>= fun update => update)", result_type

    def in_update(self, compiled: Compiled, continuation) -> tuple[str, object]:
        """Evaluate an expression inside an update, then continue with its value."""
        if compiled.is_value:
            return continuation(compiled.text)
        name = self.fresh("u")
        inner_text, inner_type = continuation(name)
        return (
            f"(DamlLF.Ledger.ofM\n{indent(compiled.text)} >>= fun ({name} : {self.type_text(compiled.lf_type)}) =>\n{indent(inner_text)})",
            inner_type,
        )

    def in_update_all(self, compiled_list: list[Compiled], continuation) -> tuple[str, object]:
        values: list[str] = []

        def step(index: int) -> tuple[str, object]:
            if index == len(compiled_list):
                return continuation(values)

            def after(text: str) -> tuple[str, object]:
                values.append(text)
                return step(index + 1)

            return self.in_update(compiled_list[index], after)

        return step(0)

    def update(self, update: object, scope: Scope) -> tuple[str, object]:
        if isinstance(update, ast.UpdatePure):
            compiled = self.compile(update.expr, scope)
            if compiled.is_value:
                return f"(pure {compiled.text} : DamlLF.Update {self.type_text(update.type)})", update.type
            return f"(DamlLF.Ledger.ofM\n{indent(compiled.text)})", update.type
        if isinstance(update, ast.UpdateBlock):
            return self.update_block(update, 0, scope)
        if isinstance(update, ast.UpdateEmbedExpr):
            return self.run_update_expr(update.body, scope)
        if isinstance(update, ast.UpdateCreate):
            payload = self.compile(update.expr, scope)
            create = self.context.reference(("tpl.create", update.template), None)
            return self.in_update_all([create, payload], lambda values: (
                f"({values[0]} {values[1]})", builtin("CONTRACT_ID", ast.TypeCon(update.template))))
        if isinstance(update, ast.UpdateExercise):
            exercise = self.context.reference(("tpl.exercise", update.template, update.choice), None)
            contract_id = self.compile(update.contract_id, scope)
            argument = self.compile(update.argument, scope)
            return_type = self.context.choice(update.template, update.choice).return_type
            return self.in_update_all([exercise, contract_id, argument], lambda values: (
                f"({values[0]} {values[1]} {values[2]})", return_type))
        if isinstance(update, ast.UpdateExerciseInterface):
            if update.guard is not None:
                raise UnsupportedExpression("exercise_interface with a guard")
            exercise = self.context.reference(("if.exercise", update.interface, update.choice), None)
            contract_id = self.compile(update.contract_id, scope)
            argument = self.compile(update.argument, scope)
            return_type = self.context.choice(update.interface, update.choice).return_type
            return self.in_update_all([exercise, contract_id, argument], lambda values: (
                f"({values[0]} {values[1]} {values[2]})", return_type))
        if isinstance(update, ast.UpdateFetch):
            contract_id = self.compile(update.contract_id, scope)
            template_id = lean_string_literal_escaped(self.context.names.template_id(update.template))
            return self.in_update(contract_id, lambda text: (
                f"(DamlLF.Ledger.fetchTemplate {template_id} {text})", ast.TypeCon(update.template)))
        if isinstance(update, ast.UpdateFetchInterface):
            contract_id = self.compile(update.contract_id, scope)
            known = self.context.reference(("if.known", update.interface), None)
            interface_id = lean_string_literal_escaped(self.context.names.template_id(update.interface))
            return self.in_update_all([known, contract_id], lambda values: (
                f"(DamlLF.Ledger.fetchInterface {interface_id} {values[0]} {values[1]}.raw)", ast.TypeCon(update.interface)))
        if isinstance(update, ast.UpdateGetTime):
            return "DamlLF.Ledger.getTime", TIMESTAMP_TYPE
        if isinstance(update, ast.UpdateTryCatch):
            body_text, body_type = self.run_update_expr(update.try_expr, scope)
            handler = self.compile(update.catch_expr, scope.bind(update.binder, ANY_EXCEPTION_TYPE))
            return (
                f"(DamlLF.Ledger.tryCatch {body_text}\n  (fun ({term_atom(update.binder)} : DamlLF.AnyException) =>\n{indent(self.computation(handler), '    ')}))",
                body_type,
            )
        if isinstance(update, ast.UpdateLedgerTimeLt):
            bound = self.compile(update.expr, scope)
            return self.in_update(bound, lambda text: (f"(DamlLF.Ledger.ledgerTimeLt {text})", BOOL_TYPE))
        raise UnsupportedExpression(f"update {type(update).__name__} {getattr(update, 'form', '')}")

    def update_block(self, block: ast.UpdateBlock, index: int, scope: Scope) -> tuple[str, object]:
        if index == len(block.bindings):
            return self.run_update_expr(block.body, scope)
        binding = block.bindings[index]
        bound_text, _ = self.run_update_expr(binding.bound, scope)
        rest_text, rest_type = self.update_block(block, index + 1, scope.bind(binding.name, binding.type))
        return (
            f"({bound_text} >>= fun ({term_atom(binding.name)} : {self.type_text(binding.type)}) =>\n{indent(rest_text)})",
            rest_type,
        )
