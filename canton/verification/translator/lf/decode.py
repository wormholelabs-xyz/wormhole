"""Decode .dalf and .dar files into the typed AST of lf.ast."""

from __future__ import annotations

import hashlib
import sys
import zipfile
from pathlib import Path

from . import ast
from .proto_schema import ProtoSchema, parse_proto_schema
from .protobuf_wire import Message, decode_message

SCHEMA_DIR = Path(__file__).resolve().parent.parent / "schema"
SUPPORTED_LF_MINOR_VERSIONS = frozenset({"1", "2", "3"})
MAX_DAR_MEMBER_BYTES = 64 * 1024 * 1024
RESOLVER_RECURSION_LIMIT = 200_000


class UnsupportedConstruct(ValueError):
    pass


def load_schemas() -> tuple[ProtoSchema, ProtoSchema]:
    archive_schema = parse_proto_schema((SCHEMA_DIR / "daml_lf.proto").read_text(), "daml_lf")
    package_schema = parse_proto_schema((SCHEMA_DIR / "daml_lf2.proto").read_text(), "daml_lf_2")
    return archive_schema, package_schema


class PackageResolver:
    """Expands interned tables of one package and builds AST nodes."""

    def __init__(self, package_id: str, package: Message):
        self.package_id = package_id
        self.package = package
        self.interned_strings: list[str] = package.get("interned_strings")
        self.interned_dotted_names: list[tuple[str, ...]] = [
            tuple(self.interned_strings[index] for index in dotted.get("segments_interned_str"))
            for dotted in package.get("interned_dotted_names")
        ]
        self.raw_interned_types: list[Message] = package.get("interned_types")
        self.raw_interned_kinds: list[Message] = package.get("interned_kinds")
        self.raw_interned_exprs: list[Message] = package.get("interned_exprs")
        self.interned_type_cache: dict[int, object] = {}
        self.interned_kind_cache: dict[int, object] = {}
        self.interned_expr_cache: dict[int, object] = {}
        imports_kind = package.which_oneof("ImportsSum")
        self.package_imports: list[str] = (
            package.get("package_imports").get("imported_packages") if imports_kind == "package_imports" else []
        )

    # Names

    def string(self, index: int) -> str:
        if not 0 <= index < len(self.interned_strings):
            raise UnsupportedConstruct(f"interned string index {index} out of range")
        return self.interned_strings[index]

    def dotted(self, index: int) -> tuple[str, ...]:
        if not 0 <= index < len(self.interned_dotted_names):
            raise UnsupportedConstruct(f"interned dotted name index {index} out of range")
        return self.interned_dotted_names[index]

    def package_ref(self, message: Message) -> str:
        kind = message.which_oneof("Sum")
        if kind == "self_package_id":
            return self.package_id
        if kind == "imported_package_id_interned_str":
            return self.string(message.get("imported_package_id_interned_str"))
        if kind == "package_import_id":
            import_index = message.get_scalar("package_import_id")
            if not 0 <= import_index < len(self.package_imports):
                raise UnsupportedConstruct(f"package import index {import_index} out of range")
            return self.package_imports[import_index]
        raise UnsupportedConstruct(f"package reference {kind}")

    def module_ref(self, message: Message) -> tuple[str, tuple[str, ...]]:
        return self.package_ref(message.get("package_id")), self.dotted(message.get_scalar("module_name_interned_dname"))

    def qualified(self, message: Message) -> ast.QualifiedName:
        package_id, module = self.module_ref(message.get("module"))
        return ast.QualifiedName(package_id, module, self.dotted(message.get_scalar("name_interned_dname")))

    def local_name(self, module: tuple[str, ...], dname_index: int) -> ast.QualifiedName:
        return ast.QualifiedName(self.package_id, module, self.dotted(dname_index))

    # Kinds and types

    def kind(self, message: Message) -> object:
        kind = message.which_oneof("Sum")
        if kind == "star":
            return ast.KindStar()
        if kind == "nat":
            return ast.KindNat()
        if kind == "arrow":
            arrow = message.get("arrow")
            return ast.KindArrow(tuple(self.kind(param) for param in arrow.get("params")), self.kind(arrow.get("result")))
        if kind == "interned_kind":
            index = message.get_scalar("interned_kind")
            if index not in self.interned_kind_cache:
                self.interned_kind_cache[index] = self.kind(self.raw_interned_kinds[index])
            return self.interned_kind_cache[index]
        raise UnsupportedConstruct(f"kind {kind}")

    def type_var_with_kind(self, message: Message) -> tuple[str, object]:
        return self.string(message.get_scalar("var_interned_str")), self.kind(message.get("kind"))

    def apply_type(self, head: object, args: list[Message]) -> object:
        result = head
        for argument in args:
            result = ast.TypeApp(result, self.type(argument))
        return result

    def type(self, message: Message) -> object:
        kind = message.which_oneof("Sum")
        if kind == "interned_type":
            index = message.get_scalar("interned_type")
            if index not in self.interned_type_cache:
                if not 0 <= index < len(self.raw_interned_types):
                    raise UnsupportedConstruct(f"interned type index {index} out of range")
                self.interned_type_cache[index] = self.type(self.raw_interned_types[index])
            return self.interned_type_cache[index]
        if kind == "var":
            node = message.get("var")
            return self.apply_type(ast.TypeVar(self.string(node.get_scalar("var_interned_str"))), node.get("args"))
        if kind == "con":
            node = message.get("con")
            return self.apply_type(ast.TypeCon(self.qualified(node.get("tycon"))), node.get("args"))
        if kind == "builtin":
            node = message.get("builtin")
            return self.apply_type(ast.TypeBuiltin(node.get_scalar("builtin")), node.get("args"))
        if kind == "syn":
            node = message.get("syn")
            return ast.TypeSyn(self.qualified(node.get("tysyn")), tuple(self.type(arg) for arg in node.get("args")))
        if kind == "forall":
            node = message.get("forall")
            return ast.TypeForall(tuple(self.type_var_with_kind(var) for var in node.get("vars")), self.type(node.get("body")))
        if kind == "struct":
            node = message.get("struct")
            return ast.TypeStruct(
                tuple((self.string(f.get_scalar("field_interned_str")), self.type(f.get("type"))) for f in node.get("fields"))
            )
        if kind == "nat":
            value = message.get_scalar("nat")
            if not 0 <= value <= 37:
                raise UnsupportedConstruct(f"TNat {value} outside 0..37")
            return ast.TypeNat(value)
        if kind == "tapp":
            node = message.get("tapp")
            return ast.TypeApp(self.type(node.get("lhs")), self.type(node.get("rhs")))
        raise UnsupportedConstruct(f"type {kind}")

    def type_con_message(self, message: Message) -> tuple[ast.QualifiedName, tuple[object, ...]]:
        return self.qualified(message.get("tycon")), tuple(self.type(arg) for arg in message.get("args"))

    # Expressions

    def binders(self, messages: list[Message]) -> tuple[tuple[str, object], ...]:
        return tuple((self.string(m.get_scalar("var_interned_str")), self.type(m.get("type"))) for m in messages)

    def field_exprs(self, messages: list[Message]) -> tuple[tuple[str, object], ...]:
        return tuple((self.string(m.get_scalar("field_interned_str")), self.expr(m.get("expr"))) for m in messages)

    def bindings(self, messages: list[Message]) -> tuple[ast.Binding, ...]:
        result = []
        for message in messages:
            binder = message.get("binder")
            result.append(
                ast.Binding(
                    self.string(binder.get_scalar("var_interned_str")), self.type(binder.get("type")), self.expr(message.get("bound"))
                )
            )
        return tuple(result)

    def expr(self, message: Message) -> object:
        kind = message.which_oneof("Sum")
        if kind == "interned_expr":
            index = message.get_scalar("interned_expr")
            if index not in self.interned_expr_cache:
                if not 0 <= index < len(self.raw_interned_exprs):
                    raise UnsupportedConstruct(f"interned expr index {index} out of range")
                self.interned_expr_cache[index] = self.expr(self.raw_interned_exprs[index])
            return self.interned_expr_cache[index]
        handler = getattr(self, f"expr_{kind}", None)
        if handler is None:
            raise UnsupportedConstruct(f"expression form {kind}")
        return handler(message.get(kind))

    def expr_var_interned_str(self, index: int) -> object:
        return ast.ExprVar(self.string(index))

    def expr_val(self, node: Message) -> object:
        return ast.ExprVal(self.qualified(node))

    def expr_builtin(self, name: str) -> object:
        return ast.ExprBuiltinFunction(name)

    def expr_builtin_con(self, name: str) -> object:
        return ast.ExprBuiltinCon(name)

    def expr_builtin_lit(self, node: Message) -> object:
        kind = node.which_oneof("Sum")
        if kind in ("text_interned_str", "numeric_interned_str"):
            return ast.ExprLiteral(kind.split("_")[0], self.string(node.get_scalar(kind)))
        if kind in ("int64", "timestamp", "date", "failure_category", "rounding_mode"):
            return ast.ExprLiteral(kind, node.get_scalar(kind))
        raise UnsupportedConstruct(f"literal {kind}")

    def expr_rec_con(self, node: Message) -> object:
        tycon, type_args = self.type_con_message(node.get("tycon"))
        return ast.ExprRecCon(tycon, type_args, self.field_exprs(node.get("fields")))

    def expr_rec_proj(self, node: Message) -> object:
        tycon, type_args = self.type_con_message(node.get("tycon"))
        return ast.ExprRecProj(tycon, type_args, self.string(node.get_scalar("field_interned_str")), self.expr(node.get("record")))

    def expr_rec_upd(self, node: Message) -> object:
        tycon, type_args = self.type_con_message(node.get("tycon"))
        return ast.ExprRecUpd(
            tycon,
            type_args,
            self.string(node.get_scalar("field_interned_str")),
            self.expr(node.get("record")),
            self.expr(node.get("update")),
        )

    def expr_variant_con(self, node: Message) -> object:
        tycon, type_args = self.type_con_message(node.get("tycon"))
        return ast.ExprVariantCon(
            tycon, type_args, self.string(node.get_scalar("variant_con_interned_str")), self.expr(node.get("variant_arg"))
        )

    def expr_enum_con(self, node: Message) -> object:
        return ast.ExprEnumCon(self.qualified(node.get("tycon")), self.string(node.get_scalar("enum_con_interned_str")))

    def expr_struct_con(self, node: Message) -> object:
        return ast.ExprStructCon(self.field_exprs(node.get("fields")))

    def expr_struct_proj(self, node: Message) -> object:
        return ast.ExprStructProj(self.string(node.get_scalar("field_interned_str")), self.expr(node.get("struct")))

    def expr_struct_upd(self, node: Message) -> object:
        return ast.ExprStructUpd(
            self.string(node.get_scalar("field_interned_str")), self.expr(node.get("struct")), self.expr(node.get("update"))
        )

    def expr_app(self, node: Message) -> object:
        arguments = tuple(self.expr(arg) for arg in node.get("args"))
        if not arguments:
            raise UnsupportedConstruct("application without arguments")
        return ast.ExprApp(self.expr(node.get("fun")), arguments)

    def expr_ty_app(self, node: Message) -> object:
        types = tuple(self.type(t) for t in node.get("types"))
        if not types:
            raise UnsupportedConstruct("type application without types")
        return ast.ExprTyApp(self.expr(node.get("expr")), types)

    def expr_abs(self, node: Message) -> object:
        params = self.binders(node.get("param"))
        if not params:
            raise UnsupportedConstruct("abstraction without parameters")
        return ast.ExprAbs(params, self.expr(node.get("body")))

    def expr_ty_abs(self, node: Message) -> object:
        params = tuple(self.type_var_with_kind(p) for p in node.get("param"))
        if not params:
            raise UnsupportedConstruct("type abstraction without parameters")
        return ast.ExprTyAbs(params, self.expr(node.get("body")))

    def pattern(self, alternative: Message) -> object:
        kind = alternative.which_oneof("Sum")
        if kind == "default":
            return ast.PatternDefault()
        if kind == "variant":
            node = alternative.get("variant")
            return ast.PatternVariant(
                self.qualified(node.get("con")),
                self.string(node.get_scalar("variant_interned_str")),
                self.string(node.get_scalar("binder_interned_str")),
            )
        if kind == "enum":
            node = alternative.get("enum")
            return ast.PatternEnum(self.qualified(node.get("con")), self.string(node.get_scalar("constructor_interned_str")))
        if kind == "builtin_con":
            return ast.PatternBuiltinCon(alternative.get_scalar("builtin_con"))
        if kind == "nil":
            return ast.PatternNil()
        if kind == "cons":
            node = alternative.get("cons")
            return ast.PatternCons(
                self.string(node.get_scalar("var_head_interned_str")), self.string(node.get_scalar("var_tail_interned_str"))
            )
        if kind == "optional_none":
            return ast.PatternNone()
        if kind == "optional_some":
            return ast.PatternSome(self.string(alternative.get("optional_some").get_scalar("var_body_interned_str")))
        raise UnsupportedConstruct(f"case pattern {kind}")

    def expr_case(self, node: Message) -> object:
        alternatives = tuple(ast.CaseAlternative(self.pattern(alt), self.expr(alt.get("body"))) for alt in node.get("alts"))
        if not alternatives:
            raise UnsupportedConstruct("case without alternatives")
        return ast.ExprCase(self.expr(node.get("scrut")), alternatives)

    def expr_let(self, node: Message) -> object:
        bindings = self.bindings(node.get("bindings"))
        if not bindings:
            raise UnsupportedConstruct("let without bindings")
        return ast.ExprLet(bindings, self.expr(node.get("body")))

    def expr_nil(self, node: Message) -> object:
        return ast.ExprNil(self.type(node.get("type")))

    def expr_cons(self, node: Message) -> object:
        front = tuple(self.expr(e) for e in node.get("front"))
        if not front:
            raise UnsupportedConstruct("cons without front elements")
        return ast.ExprCons(self.type(node.get("type")), front, self.expr(node.get("tail")))

    def expr_optional_none(self, node: Message) -> object:
        return ast.ExprOptionalNone(self.type(node.get("type")))

    def expr_optional_some(self, node: Message) -> object:
        return ast.ExprOptionalSome(self.type(node.get("type")), self.expr(node.get("value")))

    def expr_to_any(self, node: Message) -> object:
        return ast.ExprToAny(self.type(node.get("type")), self.expr(node.get("expr")))

    def expr_from_any(self, node: Message) -> object:
        return ast.ExprFromAny(self.type(node.get("type")), self.expr(node.get("expr")))

    def expr_type_rep(self, node: Message) -> object:
        return ast.ExprTypeRep(self.type(node))

    def expr_to_any_exception(self, node: Message) -> object:
        return ast.ExprToAnyException(self.type(node.get("type")), self.expr(node.get("expr")))

    def expr_from_any_exception(self, node: Message) -> object:
        return ast.ExprFromAnyException(self.type(node.get("type")), self.expr(node.get("expr")))

    def expr_throw(self, node: Message) -> object:
        return ast.ExprThrow(self.type(node.get("return_type")), self.type(node.get("exception_type")), self.expr(node.get("exception_expr")))

    def expr_to_interface(self, node: Message) -> object:
        return ast.ExprToInterface(
            self.qualified(node.get("interface_type")), self.qualified(node.get("template_type")), self.expr(node.get("template_expr"))
        )

    def expr_from_interface(self, node: Message) -> object:
        return ast.ExprFromInterface(
            self.qualified(node.get("interface_type")), self.qualified(node.get("template_type")), self.expr(node.get("interface_expr"))
        )

    def expr_unsafe_from_interface(self, node: Message) -> object:
        return ast.ExprUnsafeFromInterface(
            self.qualified(node.get("interface_type")),
            self.qualified(node.get("template_type")),
            self.expr(node.get("contract_id_expr")),
            self.expr(node.get("interface_expr")),
        )

    def expr_call_interface(self, node: Message) -> object:
        return ast.ExprCallInterface(
            self.qualified(node.get("interface_type")), self.string(node.get_scalar("method_interned_name")), self.expr(node.get("interface_expr"))
        )

    def expr_view_interface(self, node: Message) -> object:
        return ast.ExprViewInterface(self.qualified(node.get("interface")), self.expr(node.get("expr")))

    def expr_signatory_interface(self, node: Message) -> object:
        return ast.ExprSignatoryInterface(self.qualified(node.get("interface")), self.expr(node.get("expr")))

    def expr_observer_interface(self, node: Message) -> object:
        return ast.ExprObserverInterface(self.qualified(node.get("interface")), self.expr(node.get("expr")))

    def expr_interface_template_type_rep(self, node: Message) -> object:
        return ast.ExprInterfaceTemplateTypeRep(self.qualified(node.get("interface")), self.expr(node.get("expr")))

    def expr_to_required_interface(self, node: Message) -> object:
        return ast.ExprToRequiredInterface(
            self.qualified(node.get("required_interface")), self.qualified(node.get("requiring_interface")), self.expr(node.get("expr"))
        )

    def expr_from_required_interface(self, node: Message) -> object:
        return ast.ExprFromRequiredInterface(
            self.qualified(node.get("required_interface")), self.qualified(node.get("requiring_interface")), self.expr(node.get("expr"))
        )

    def expr_unsafe_from_required_interface(self, node: Message) -> object:
        return ast.ExprUnsafeFromRequiredInterface(
            self.qualified(node.get("required_interface")),
            self.qualified(node.get("requiring_interface")),
            self.expr(node.get("contract_id_expr")),
            self.expr(node.get("interface_expr")),
        )

    def expr_update(self, node: Message) -> object:
        return ast.ExprUpdate(self.update(node))

    def expr_experimental(self, node: Message) -> object:
        return ast.ExprExperimental(node.get_scalar("name"), self.type(node.get("type")))

    # Updates

    def update(self, message: Message) -> object:
        kind = message.which_oneof("Sum")
        node = message.get(kind) if kind else None
        if kind == "pure":
            return ast.UpdatePure(self.type(node.get("type")), self.expr(node.get("expr")))
        if kind == "block":
            bindings = self.bindings(node.get("bindings"))
            if not bindings:
                raise UnsupportedConstruct("update block without bindings")
            return ast.UpdateBlock(bindings, self.expr(node.get("body")))
        if kind == "create":
            return ast.UpdateCreate(self.qualified(node.get("template")), self.expr(node.get("expr")))
        if kind == "create_interface":
            return ast.UpdateCreateInterface(self.qualified(node.get("interface")), self.expr(node.get("expr")))
        if kind == "exercise":
            return ast.UpdateExercise(
                self.qualified(node.get("template")),
                self.string(node.get_scalar("choice_interned_str")),
                self.expr(node.get("cid")),
                self.expr(node.get("arg")),
            )
        if kind == "exercise_interface":
            guard = self.expr(node.get("guard")) if node.present("guard") else None
            return ast.UpdateExerciseInterface(
                self.qualified(node.get("interface")),
                self.string(node.get_scalar("choice_interned_str")),
                self.expr(node.get("cid")),
                self.expr(node.get("arg")),
                guard,
            )
        if kind == "fetch":
            return ast.UpdateFetch(self.qualified(node.get("template")), self.expr(node.get("cid")))
        if kind == "fetch_interface":
            return ast.UpdateFetchInterface(self.qualified(node.get("interface")), self.expr(node.get("cid")))
        if kind == "get_time":
            return ast.UpdateGetTime()
        if kind == "embed_expr":
            return ast.UpdateEmbedExpr(self.type(node.get("type")), self.expr(node.get("body")))
        if kind == "try_catch":
            return ast.UpdateTryCatch(
                self.type(node.get("return_type")),
                self.expr(node.get("try_expr")),
                self.string(node.get_scalar("var_interned_str")),
                self.expr(node.get("catch_expr")),
            )
        if kind == "ledger_time_lt":
            return ast.UpdateLedgerTimeLt(self.expr(node))
        if kind in ("exercise_by_key", "query_n_by_key", "fetch_by_key", "unpack_template", "unpack_interface"):
            return ast.UpdateUnsupported(kind)
        raise UnsupportedConstruct(f"update form {kind}")

    # Definitions

    def choice(self, message: Message) -> ast.ChoiceDef:
        arg_binder = message.get("arg_binder")
        return ast.ChoiceDef(
            name=self.string(message.get_scalar("name_interned_str")),
            consuming=message.get_scalar("consuming"),
            controllers=self.expr(message.get("controllers")),
            observers=self.expr(message.get("observers")) if message.present("observers") else None,
            authorizers=self.expr(message.get("authorizers")) if message.present("authorizers") else None,
            self_binder=self.string(message.get_scalar("self_binder_interned_str")),
            arg_binder=self.string(arg_binder.get_scalar("var_interned_str")),
            arg_type=self.type(arg_binder.get("type")),
            return_type=self.type(message.get("ret_type")),
            update=self.expr(message.get("update")),
        )

    def module(self, message: Message, package: ast.PackageDef) -> None:
        module_name = self.dotted(message.get_scalar("name_interned_dname"))
        for synonym in message.get("synonyms"):
            name = self.local_name(module_name, synonym.get_scalar("name_interned_dname"))
            package.synonyms[name] = ast.TypeSynDef(
                name, tuple(self.type_var_with_kind(p) for p in synonym.get("params")), self.type(synonym.get("type"))
            )
        for data_type in message.get("data_types"):
            name = self.local_name(module_name, data_type.get_scalar("name_interned_dname"))
            shape = data_type.which_oneof("DataCons")
            fields: tuple[tuple[str, object], ...] = ()
            enum_constructors: tuple[str, ...] = ()
            if shape in ("record", "variant"):
                fields = tuple(
                    (self.string(f.get_scalar("field_interned_str")), self.type(f.get("type")))
                    for f in data_type.get(shape).get("fields")
                )
            elif shape == "enum":
                enum_constructors = tuple(self.string(i) for i in data_type.get("enum").get("constructors_interned_str"))
            elif shape != "interface":
                raise UnsupportedConstruct(f"data type shape {shape}")
            package.data_types[name] = ast.DataTypeDef(
                name,
                tuple(self.type_var_with_kind(p) for p in data_type.get("params")),
                data_type.get_scalar("serializable"),
                shape,
                fields,
                enum_constructors,
            )
        for value in message.get("values"):
            name_with_type = value.get("name_with_type")
            name = self.local_name(module_name, name_with_type.get_scalar("name_interned_dname"))
            package.values[name] = ast.ValueDef(name, self.type(name_with_type.get("type")), self.expr(value.get("expr")))
        for template in message.get("templates"):
            name = self.local_name(module_name, template.get_scalar("tycon_interned_dname"))
            implements = []
            for implementation in template.get("implements"):
                body = implementation.get("body")
                implements.append(
                    ast.InterfaceInstanceDef(
                        self.qualified(implementation.get("interface")),
                        tuple((self.string(m.get_scalar("method_interned_name")), self.expr(m.get("value"))) for m in body.get("methods")),
                        self.expr(body.get("view")),
                    )
                )
            package.templates[name] = ast.TemplateDef(
                name=name,
                param=self.string(template.get_scalar("param_interned_str")),
                precondition=self.expr(template.get("precond")) if template.present("precond") else None,
                signatories=self.expr(template.get("signatories")),
                observers=self.expr(template.get("observers")),
                choices=tuple(self.choice(c) for c in template.get("choices")),
                key=template.get("key") if template.present("key") else None,
                implements=tuple(implements),
            )
        for exception in message.get("exceptions"):
            name = self.local_name(module_name, exception.get_scalar("name_interned_dname"))
            package.exceptions[name] = ast.ExceptionDef(name, self.expr(exception.get("message")))
        for interface in message.get("interfaces"):
            name = self.local_name(module_name, interface.get_scalar("tycon_interned_dname"))
            package.interfaces[name] = ast.InterfaceDef(
                name=name,
                param=self.string(interface.get_scalar("param_interned_str")),
                methods=tuple(
                    ast.InterfaceMethodDef(self.string(m.get_scalar("method_interned_name")), self.type(m.get("type")))
                    for m in interface.get("methods")
                ),
                choices=tuple(self.choice(c) for c in interface.get("choices")),
                view=self.type(interface.get("view")),
                requires=tuple(self.qualified(r) for r in interface.get("requires")),
            )


def decode_dalf(dalf_bytes: bytes) -> ast.PackageDef:
    """Decode one .dalf (an Archive message). Checks the archive hash against the payload."""
    sys.setrecursionlimit(max(sys.getrecursionlimit(), RESOLVER_RECURSION_LIMIT))
    archive_schema, package_schema = load_schemas()
    archive = decode_message(archive_schema, "daml_lf.Archive", dalf_bytes)
    if archive.get_scalar("hash_function") != "SHA256":
        raise UnsupportedConstruct(f"hash function {archive.get_scalar('hash_function')}")
    payload = archive.get_scalar("payload")
    package_id = archive.get_scalar("hash")
    if hashlib.sha256(payload).hexdigest() != package_id:
        raise UnsupportedConstruct(f"archive hash mismatch for {package_id}")
    archive_payload = decode_message(archive_schema, "daml_lf.ArchivePayload", payload)
    if archive_payload.which_oneof("Sum") != "daml_lf_2":
        raise UnsupportedConstruct(f"archive major version {archive_payload.which_oneof('Sum')}")
    lf_minor = archive_payload.get_scalar("minor")
    if lf_minor not in SUPPORTED_LF_MINOR_VERSIONS:
        raise UnsupportedConstruct(f"Daml-LF minor version 2.{lf_minor}")
    package_message = decode_message(package_schema, "daml_lf_2.Package", archive_payload.get_scalar("daml_lf_2"))
    resolver = PackageResolver(package_id, package_message)
    metadata = package_message.get("metadata")
    package = ast.PackageDef(
        package_id=package_id,
        name=resolver.string(metadata.get_scalar("name_interned_str")) if metadata else "",
        version=resolver.string(metadata.get_scalar("version_interned_str")) if metadata else "",
        lf_minor=lf_minor,
    )
    for module in package_message.get("modules"):
        resolver.module(module, package)
    return package


def decode_dar(dar_path: Path) -> dict[str, ast.PackageDef]:
    """Decode every .dalf in a DAR. Keys are package ids."""
    packages: dict[str, ast.PackageDef] = {}
    with zipfile.ZipFile(dar_path) as dar:
        for member in dar.infolist():
            if not member.filename.endswith(".dalf"):
                continue
            if member.file_size > MAX_DAR_MEMBER_BYTES:
                raise UnsupportedConstruct(f"{member.filename} exceeds {MAX_DAR_MEMBER_BYTES} bytes")
            package = decode_dalf(dar.read(member))
            packages[package.package_id] = package
    return packages


