"""Assemble a Lean program from decoded Daml-LF packages."""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path

from . import ast
from .lean_exprs import Compiled, ExprCompiler, LeanTypeText, Scope, UnsupportedExpression, indent, lean_string_literal_escaped
from .lean_names import LeanNames, lean_atom
from .lean_types import LeanTypes, StructShapes, kind_text, type_var_binder, type_var_instance
from .types import TypeEnvironment, builtin, type_head_and_args
from .walk import Program, referenced_names, walk_nodes

MAX_LINES_PER_FILE = 6000


@dataclass
class Node:
    node_id: tuple
    lean_name: str
    value_type_text: str
    build: object  # callable(ExprCompiler) -> Compiled
    source: str
    dependencies: set = field(default_factory=set)
    is_pure: bool = False
    recursive: bool = False


def sorted_by_qualified_name(names) -> list:
    """By `module:name`; same-named definitions of different packages by descending package id."""
    return sorted(sorted(names, key=lambda name: name.package_id, reverse=True), key=str)


def tarjan_strongly_connected(node_ids: list, edges: dict) -> list[list]:
    """Strongly connected components, dependencies first. Iterative."""
    index_of: dict = {}
    low_link: dict = {}
    on_stack: set = set()
    stack: list = []
    components: list[list] = []
    counter = 0
    for root in node_ids:
        if root in index_of:
            continue
        work = [(root, iter(sorted(edges.get(root, ()), key=repr)))]
        index_of[root] = low_link[root] = counter
        counter += 1
        stack.append(root)
        on_stack.add(root)
        while work:
            node, successors = work[-1]
            advanced = False
            for successor in successors:
                if successor not in index_of:
                    index_of[successor] = low_link[successor] = counter
                    counter += 1
                    stack.append(successor)
                    on_stack.add(successor)
                    work.append((successor, iter(sorted(edges.get(successor, ()), key=repr))))
                    advanced = True
                    break
                if successor in on_stack:
                    low_link[node] = min(low_link[node], index_of[successor])
            if advanced:
                continue
            work.pop()
            if work:
                parent = work[-1][0]
                low_link[parent] = min(low_link[parent], low_link[node])
            if low_link[node] == index_of[node]:
                component = []
                while True:
                    member = stack.pop()
                    on_stack.discard(member)
                    component.append(member)
                    if member == node:
                        break
                components.append(component)
    return components


class LeanProgram:
    def __init__(self, program: Program, root_package_ids: list[str]):
        self.program = program
        self.names = LeanNames(program.packages)
        self.environment = TypeEnvironment(program)
        self.shapes = StructShapes()
        self.lean_types = LeanTypes(self.names, self.environment, self.shapes)
        self.reachable = program.reachable(root_package_ids)
        self.nodes: dict[tuple, Node] = {}
        self.current_node: Node | None = None
        self.current_component: set = set()
        self.dry_run = True
        self.implementers: dict[ast.QualifiedName, list[ast.QualifiedName]] = {}

    # Context API used by ExprCompiler

    def value_type(self, name: ast.QualifiedName) -> object:
        return self.program.values[name].type

    def choice(self, owner: ast.QualifiedName, choice_name: str) -> ast.ChoiceDef:
        definition = self.program.templates.get(owner) or self.program.interfaces.get(owner)
        for choice in definition.choices:
            if choice.name == choice_name:
                return choice
        raise UnsupportedExpression(f"{owner} has no choice {choice_name}")

    def reference(self, node_id: tuple, lf_type: object | None) -> Compiled:
        if node_id not in self.nodes:
            raise UnsupportedExpression(f"reference to unknown node {node_id}")
        node = self.nodes[node_id]
        if self.current_node is not None:
            self.current_node.dependencies.add(node_id)
        reference_type = lf_type if lf_type is not None else LeanTypeText(node.value_type_text)
        if self.dry_run:
            return Compiled(node.lean_name, False, reference_type)
        if node_id in self.current_component and node.recursive:
            return Compiled(f"({node.lean_name} fuel)", False, reference_type)
        if node.recursive:
            return Compiled(f"({node.lean_name} DamlLF.defaultFuel)", False, reference_type)
        return Compiled(node.lean_name, node.is_pure, reference_type)

    # Nodes

    def add_node(self, node_id: tuple, lean_name: str, value_type_text: str, build, source: str) -> None:
        if node_id in self.nodes:
            raise ValueError(f"duplicate node {node_id}")
        self.nodes[node_id] = Node(node_id, lean_name, value_type_text, build, source)

    def type_text(self, lf_type: object) -> str:
        return self.lean_types.type_text(lf_type)

    def template_type(self, name: ast.QualifiedName) -> object:
        return ast.TypeCon(name)

    def abstraction(self, params: list[tuple[str, object]], body: object) -> ast.ExprAbs:
        return ast.ExprAbs(tuple(params), body)

    def build_nodes(self) -> None:
        for name in sorted_by_qualified_name(self.reachable):
            if name in self.program.values:
                value = self.program.values[name]
                self.add_node(
                    ("value", name),
                    self.names.global_name(name),
                    self.type_text(value.type),
                    lambda compiler, value=value: compiler.compile(value.expr, Scope()),
                    f"value {name}",
                )
        for name in sorted_by_qualified_name(self.reachable):
            if name in self.program.templates:
                self.build_template_nodes(self.program.templates[name])
        for name in sorted_by_qualified_name(self.reachable):
            if name in self.program.interfaces:
                self.build_interface_nodes(self.program.interfaces[name])

    def build_template_nodes(self, template: ast.TemplateDef) -> None:
        name = template.name
        template_type = self.template_type(name)
        type_text = self.type_text(template_type)
        template_id = lean_string_literal_escaped(self.names.template_id(name))
        party_list = builtin("LIST", ast.TypeBuiltin("PARTY"))

        def party_function(expr: object):
            return lambda compiler: compiler.compile(self.abstraction([(template.param, template_type)], expr), Scope())

        self.add_node(("tpl.signatories", name), self.names.global_name(name, ("$signatories",)),
                      f"({type_text} → DamlLF.M (List DamlLF.Party))", party_function(template.signatories),
                      f"signatories of {name}")
        self.add_node(("tpl.observers", name), self.names.global_name(name, ("$observers",)),
                      f"({type_text} → DamlLF.M (List DamlLF.Party))", party_function(template.observers),
                      f"observers of {name}")
        precondition = template.precondition if template.precondition is not None else ast.ExprBuiltinCon("CON_TRUE")
        self.add_node(("tpl.precondition", name), self.names.global_name(name, ("$precondition",)),
                      f"({type_text} → DamlLF.M Bool)", party_function(precondition), f"precondition of {name}")
        if template.key is not None:
            raise UnsupportedExpression(f"template {name} has a key")

        def create(compiler: ExprCompiler) -> Compiled:
            parts = [self.reference(("tpl.precondition", name), None), self.reference(("tpl.signatories", name), None),
                     self.reference(("tpl.observers", name), None)]
            return compiler.bind_all(parts, lambda values: compiler.value(
                f"(DamlLF.Ledger.createTemplate {template_id} {values[0]} {values[1]} {values[2]})", None), "t")

        self.add_node(("tpl.create", name), self.names.global_name(name, ("$create",)),
                      f"({type_text} → DamlLF.Update (DamlLF.ContractId {type_text}))", create, f"create of {name}")
        for choice in template.choices:
            self.build_choice_nodes("tpl", name, template.param, template_type, choice, template_id)
        for implementation in template.implements:
            self.implementers.setdefault(implementation.interface, []).append(name)
            self.build_implementation_nodes(template, implementation)

    def build_choice_nodes(self, kind: str, owner: ast.QualifiedName, param: str, owner_type: object,
                           choice: ast.ChoiceDef, owner_id: str) -> None:
        owner_text = self.type_text(owner_type)
        argument_text = self.type_text(choice.arg_type)
        return_text = self.type_text(choice.return_type)
        contract_id_type = builtin("CONTRACT_ID", owner_type)
        suffix = (f"$choice_{choice.name}",)
        controllers = self.abstraction([(param, owner_type), (choice.arg_binder, choice.arg_type)], choice.controllers)
        body = self.abstraction(
            [(choice.self_binder, contract_id_type), (param, owner_type), (choice.arg_binder, choice.arg_type)], choice.update
        )
        self.add_node((f"{kind}.controllers", owner, choice.name), self.names.global_name(owner, suffix + ("controllers",)),
                      f"({owner_text} → DamlLF.M ({argument_text} → DamlLF.M (List DamlLF.Party)))",
                      lambda compiler: compiler.compile(controllers, Scope()), f"controllers of {owner}.{choice.name}")
        self.add_node((f"{kind}.body", owner, choice.name), self.names.global_name(owner, suffix + ("body",)),
                      f"(DamlLF.ContractId {owner_text} → DamlLF.M ({owner_text} → DamlLF.M ({argument_text} → DamlLF.M (DamlLF.Update {return_text}))))",
                      lambda compiler: compiler.compile(body, Scope()), f"body of {owner}.{choice.name}")
        consuming = "true" if choice.consuming else "false"
        choice_name = lean_string_literal_escaped(choice.name)

        def exercise(compiler: ExprCompiler) -> Compiled:
            parts = [self.reference((f"{kind}.controllers", owner, choice.name), None),
                     self.reference((f"{kind}.body", owner, choice.name), None)]
            if kind == "tpl":
                parts.insert(0, self.reference(("tpl.signatories", owner), None))
                return compiler.bind_all(parts, lambda values: compiler.value(
                    f"(DamlLF.Ledger.exerciseTemplate {owner_id} {choice_name} {consuming} {values[0]} {values[1]} {values[2]})", None), "t")
            parts.insert(0, self.reference(("if.known", owner), None))
            return compiler.bind_all(parts, lambda values: compiler.value(
                f"(DamlLF.Ledger.exerciseInterfaceChoice {owner_id} {choice_name} {consuming} {values[0]} {values[1]} {values[2]})", None), "t")

        self.add_node((f"{kind}.exercise", owner, choice.name), self.names.global_name(owner, suffix + ("exercise",)),
                      f"(DamlLF.ContractId {owner_text} → {argument_text} → DamlLF.Update {return_text})", exercise,
                      f"exercise of {owner}.{choice.name}")

    def build_implementation_nodes(self, template: ast.TemplateDef, implementation: ast.InterfaceInstanceDef) -> None:
        name, interface_name = template.name, implementation.interface
        interface = self.program.interfaces[interface_name]
        template_type = self.template_type(name)
        type_text = self.type_text(template_type)
        method_types = {method.name: method.type for method in interface.methods}
        interface_suffix = "$" + ".".join(interface_name.module + interface_name.name)
        for method_name, method_expr in implementation.methods:
            method_lambda = self.abstraction([(template.param, template_type)], method_expr)
            self.add_node(("tpl.method", name, interface_name, method_name),
                          self.names.global_name(name, (interface_suffix, method_name)),
                          f"({type_text} → DamlLF.M {self.type_text(method_types[method_name])})",
                          lambda compiler, method_lambda=method_lambda: compiler.compile(method_lambda, Scope()),
                          f"method {method_name} of {name} as {interface_name}")
        view_lambda = self.abstraction([(template.param, template_type)], implementation.view)
        self.add_node(("tpl.view", name, interface_name), self.names.global_name(name, (interface_suffix, "$view")),
                      f"({type_text} → DamlLF.M {self.type_text(interface.view)})",
                      lambda compiler: compiler.compile(view_lambda, Scope()), f"view of {name} as {interface_name}")
        template_id = lean_string_literal_escaped(self.names.template_id(name))

        def to_interface(compiler: ExprCompiler) -> Compiled:
            parts = [self.reference(("tpl.signatories", name), None), self.reference(("tpl.observers", name), None)]
            return compiler.bind_all(parts, lambda values: compiler.value(
                f"(DamlLF.Ledger.templateInterfaceValue {template_id} {values[0]} {values[1]})", None), "t")

        self.add_node(("tpl.toInterface", name, interface_name), self.names.global_name(name, (interface_suffix, "$toInterface")),
                      f"({type_text} → DamlLF.M DamlLF.InterfaceValue)", to_interface,
                      f"to_interface {name} as {interface_name}")

    def build_interface_nodes(self, interface: ast.InterfaceDef) -> None:
        name = interface.name
        interface_id = lean_string_literal_escaped(self.names.template_id(name))
        interface_type = ast.TypeCon(name)

        def known(compiler: ExprCompiler) -> Compiled:
            implementers = sorted_by_qualified_name(self.implementers.get(name, []))
            parts = [self.reference(("tpl.toInterface", template, name), None) for template in implementers]

            def build(values: list[str]) -> Compiled:
                text = "none"
                for template, conversion in reversed(list(zip(implementers, values))):
                    template_id = lean_string_literal_escaped(self.names.template_id(template))
                    template_text = self.type_text(ast.TypeCon(template))
                    text = (f"(if stored.templateId == {template_id} then some (DamlLF.Ledger.decodeStored (α := {template_text}) "
                            f"stored {conversion}) else {text})")
                return compiler.value(f"(fun (stored : DamlLF.StoredContract) => {text})", None)

            return compiler.bind_all(parts, build, "t")

        self.add_node(("if.known", name), self.names.global_name(name, ("$known",)),
                      "(DamlLF.StoredContract → Option (DamlLF.M DamlLF.InterfaceValue))", known,
                      f"known instances of {name}")
        for method in interface.methods:
            self.add_node(("if.method", name, method.name), self.names.global_name(name, ("$method", method.name)),
                          f"(DamlLF.InterfaceValue → DamlLF.M {self.type_text(method.type)})",
                          lambda compiler, method=method: self.dispatch(compiler, name, ("tpl.method", method.name), method.type,
                                                                        self.foreign_method_text(name, method)),
                          f"method {method.name} of {name}")
        self.add_node(("if.view", name), self.names.global_name(name, ("$view",)),
                      f"(DamlLF.InterfaceValue → DamlLF.M {self.type_text(interface.view)})",
                      lambda compiler: self.dispatch(compiler, name, ("tpl.view",), interface.view,
                                                     f"(DamlLF.Ledger.foreignView (ρ := {self.type_text(interface.view)}) foreignInstance interfaceValue)"),
                      f"view of {name}")
        for choice in interface.choices:
            self.build_choice_nodes("if", name, interface.param, interface_type, choice, interface_id)

    def dispatch(self, compiler: ExprCompiler, interface_name: ast.QualifiedName, node_kind: tuple, result_type: object,
                 foreign_text: str) -> Compiled:
        implementers = sorted_by_qualified_name(self.implementers.get(interface_name, []))
        if node_kind[0] == "tpl.method":
            parts = [self.reference(("tpl.method", template, interface_name, node_kind[1]), None) for template in implementers]
        else:
            parts = [self.reference(("tpl.view", template, interface_name), None) for template in implementers]
        interface_id = lean_string_literal_escaped(self.names.template_id(interface_name))
        result_text = self.type_text(result_type)

        def build(values: list[str]) -> Compiled:
            text = (f"(match interfaceValue.foreignInstance with\n"
                    f"  | some foreignInstance => {foreign_text}\n"
                    f"  | none => DamlLF.failM (DamlLF.DamlError.missingInterfaceInstance interfaceValue.templateId {interface_id}))")
            for template, implementation in reversed(list(zip(implementers, values))):
                template_id = lean_string_literal_escaped(self.names.template_id(template))
                template_text = self.type_text(ast.TypeCon(template))
                text = (f"(if interfaceValue.templateId == {template_id} then DamlLF.Ledger.decodeInterfacePayload "
                        f"(α := {template_text}) interfaceValue {implementation}\nelse {text})")
            return compiler.value(
                f"(fun (interfaceValue : DamlLF.InterfaceValue) =>\n{indent('(' + text + f' : DamlLF.M {result_text})')})", None)

        return compiler.bind_all(parts, build, "t")

    def foreign_method_text(self, interface_name: ast.QualifiedName, method: ast.InterfaceMethodDef) -> str:
        argument_types = []
        current = method.type
        while True:
            expanded = self.environment.expand(current)
            head, args = type_head_and_args(expanded)
            if isinstance(head, ast.TypeBuiltin) and head.builtin == "ARROW" and len(args) == 2:
                argument_types.append(args[0])
                current = args[1]
            else:
                break
        method_name = lean_string_literal_escaped(method.name)
        argument_names = [f"argument{index}" for index in range(len(argument_types))]
        values_text = "[" + ", ".join(f"DamlLF.DamlType.toValue {name}" for name in argument_names) + "]"
        expanded_result = self.environment.expand(current)
        head, args = type_head_and_args(expanded_result)
        if isinstance(head, ast.TypeBuiltin) and head.builtin == "UPDATE":
            call = (f"(DamlLF.pureM (DamlLF.Ledger.foreignUpdateMethod (ρ := {self.type_text(args[0])}) foreignInstance "
                    f"{method_name} interfaceValue {values_text}))")
        else:
            call = (f"(DamlLF.Ledger.foreignPureMethod (ρ := {self.type_text(current)}) foreignInstance {method_name} "
                    f"interfaceValue {values_text})")
        for name, argument_type in reversed(list(zip(argument_names, argument_types))):
            call = f"(DamlLF.pureM (fun ({name} : {self.type_text(argument_type)}) => {call}))"
        return call

    # Compilation

    def compile_all(self) -> list[list[tuple]]:
        compiler = ExprCompiler(self)
        self.dry_run = True
        for node in self.nodes.values():
            self.current_node = node
            node.build(compiler)
        self.current_node = None
        edges = {node_id: node.dependencies for node_id, node in self.nodes.items()}
        components = tarjan_strongly_connected(sorted(self.nodes, key=repr), edges)
        for component in components:
            recursive = len(component) > 1 or component[0] in edges[component[0]]
            for node_id in component:
                self.nodes[node_id].recursive = recursive
        self.dry_run = False
        self.compiled: dict[tuple, Compiled] = {}
        for component in components:
            self.current_component = set(component)
            for node_id in component:
                node = self.nodes[node_id]
                self.current_node = node
                node.dependencies = set()
                compiled = node.build(compiler)
                self.compiled[node_id] = compiled
                node.is_pure = compiled.is_value and not node.recursive
        self.current_node = None
        self.current_component = set()
        return components

    # Data types

    def type_level_references(self, name: ast.QualifiedName) -> set:
        if name in self.program.data_types:
            roots = [field_type for _, field_type in self.program.data_types[name].fields]
        else:
            roots = [self.program.synonyms[name].type]
        found = set()
        for root in roots:
            for referenced in referenced_names(root):
                if referenced in self.program.data_types or referenced in self.program.synonyms:
                    found.add(referenced)
        return found

    def type_declaration_order(self) -> list[list[ast.QualifiedName]]:
        declared = [n for n in self.reachable if n in self.program.data_types or n in self.program.synonyms]
        edges = {name: self.type_level_references(name) for name in declared}
        self.type_edges = edges
        return tarjan_strongly_connected(sorted_by_qualified_name(declared), edges)

    def data_type_binders(self, data_type: ast.DataTypeDef) -> str:
        return " ".join(f"({lean_atom(name)} : {kind_text(kind)})" for name, kind in data_type.params)

    def applied_type_text(self, data_type: ast.DataTypeDef) -> str:
        head = self.names.global_name(data_type.name)
        if not data_type.params:
            return head
        return "(" + " ".join([head] + [lean_atom(name) for name, _ in data_type.params]) + ")"

    def data_type_declarations(self) -> list[str]:
        lines: list[str] = []
        self.recursive_data_types: set = set()
        for component in self.type_declaration_order():
            synonyms = [n for n in component if n in self.program.synonyms and n not in self.program.data_types]
            if synonyms:
                if len(component) > 1:
                    raise UnsupportedExpression(f"recursive type synonyms {component}")
                synonym = self.program.synonyms[synonyms[0]]
                binders = " ".join(f"({lean_atom(n)} : {kind_text(k)})" for n, k in synonym.params)
                lines += [f"/-- Daml-LF synonym {synonym.name} -/",
                          f"abbrev {self.names.global_name(synonym.name)} {binders} :=".replace("  ", " "),
                          f"  {self.type_text(synonym.type)}", ""]
                continue
            data_types = [self.program.data_types[n] for n in component]
            recursive = len(component) > 1 or component[0] in self.type_edges[component[0]]
            if recursive:
                self.recursive_data_types.update(component)
                lines.append("mutual")
            for data_type in data_types:
                lines += self.data_type_declaration(data_type, recursive)
            if recursive:
                lines.append("end")
                for data_type in data_types:
                    if data_type.shape == "record":
                        lines += self.record_projections(data_type)
            lines.append("")
        return lines

    def data_type_declaration(self, data_type: ast.DataTypeDef, recursive: bool) -> list[str]:
        name = self.names.global_name(data_type.name)
        binders = self.data_type_binders(data_type)
        header_binders = f" {binders}" if binders else ""
        doc = f"/-- Daml-LF {data_type.shape} {data_type.name} -/"
        if data_type.shape == "interface":
            return [doc, f"abbrev {name} := DamlLF.InterfaceValue", ""]
        if data_type.shape == "record" and not recursive:
            lines = [doc, f"structure {name}{header_binders} where", "  mk ::"]
            lines += [f"  {lean_atom(field_name)} : {self.type_text(field_type)}" for field_name, field_type in data_type.fields]
            return lines + [""]
        lines = [doc, f"inductive {name}{header_binders} : Type where"]
        if data_type.shape == "record":
            fields = " ".join(f"({lean_atom(n)} : {self.type_text(t)})" for n, t in data_type.fields)
            lines.append(f"  | mk {fields}".rstrip())
        elif data_type.shape == "variant":
            lines += [f"  | {self.constructor_atom(data_type, n)} (argument : {self.type_text(t)})" for n, t in data_type.fields]
        elif data_type.shape == "enum":
            lines += [f"  | {self.constructor_atom(data_type, n)}" for n in data_type.enum_constructors]
        return lines + [""]

    def constructor_atom(self, data_type: ast.DataTypeDef, constructor: str) -> str:
        return self.names.constructor_component(data_type.name, constructor)

    def record_projections(self, data_type: ast.DataTypeDef) -> list[str]:
        name = self.names.global_name(data_type.name)
        implicit = " ".join(f"{{{lean_atom(n)} : {kind_text(k)}}}" for n, k in data_type.params)
        lines = []
        field_names = [lean_atom(n) for n, _ in data_type.fields]
        for index, (field_name, field_type) in enumerate(data_type.fields):
            pattern = " ".join(f if i == index else "_" for i, f in enumerate(field_names))
            lines.append(f"def {name}.{lean_atom(field_name)} {implicit} : {self.applied_type_text(data_type)} → "
                         f"{self.type_text(field_type)}\n  | .mk {pattern} => {lean_atom(field_name)}".replace("  :", " :"))
        return lines + [""]

    def instance_declarations(self) -> list[str]:
        lines: list[str] = []
        for component in self.type_declaration_order():
            for name in component:
                if name not in self.program.data_types:
                    continue
                data_type = self.program.data_types[name]
                if data_type.shape == "interface":
                    continue
                if name in self.recursive_data_types or self.applies_higher_kinded_parameter(data_type):
                    lines += self.opaque_instance(data_type)
                    continue
                lines += self.derived_instance(data_type)
        return lines

    def instance_binders(self, data_type: ast.DataTypeDef) -> str:
        """Implicit type parameters; kind `*` parameters carry an instance. Higher kinds have none here."""
        parts = []
        for param_name, kind in data_type.params:
            instance = f" [DamlLF.DamlType {lean_atom(param_name)}]" if isinstance(kind, ast.KindStar) else ""
            parts.append(f"{{{lean_atom(param_name)} : {kind_text(kind)}}}{instance}")
        return " ".join(parts)

    def applies_higher_kinded_parameter(self, data_type: ast.DataTypeDef) -> bool:
        higher = {name for name, kind in data_type.params if not isinstance(kind, (ast.KindStar, ast.KindNat))}
        for _, field_type in data_type.fields:
            for node in walk_nodes(field_type):
                if isinstance(node, ast.TypeApp):
                    head, _ = type_head_and_args(node)
                    if isinstance(head, ast.TypeVar) and head.name in higher:
                        return True
        return False

    def type_rep_text(self, data_type: ast.DataTypeDef) -> str:
        arguments = []
        for param_name, kind in data_type.params:
            if isinstance(kind, ast.KindStar):
                arguments.append(f"DamlLF.typeRepOf {lean_atom(param_name)}")
            elif isinstance(kind, ast.KindNat):
                arguments.append(f"DamlLF.TypeRep.nat {lean_atom(param_name)}")
        return f"DamlLF.TypeRep.con {lean_string_literal_escaped(self.names.template_id(data_type.name))} [{', '.join(arguments)}]"

    def opaque_instance(self, data_type: ast.DataTypeDef) -> list[str]:
        type_name = lean_string_literal_escaped(self.names.template_id(data_type.name))
        return [
            f"instance {self.instance_binders(data_type)} : DamlLF.DamlType {self.applied_type_text(data_type)} where",
            f"  typeRep := {self.type_rep_text(data_type)}",
            f"  compareValues _ _ := DamlLF.notComparable {type_name}",
            f"  toValue _ := DamlLF.notSerializable {type_name}",
            "  fromValue _ := none",
            "",
        ]

    def derived_instance(self, data_type: ast.DataTypeDef) -> list[str]:
        name = self.names.global_name(data_type.name)
        type_name = lean_string_literal_escaped(self.names.template_id(data_type.name))
        applied = self.applied_type_text(data_type)
        lines = [f"instance {self.instance_binders(data_type)} : DamlLF.DamlType {applied} where".replace("instance  :", "instance :"),
                 f"  typeRep := {self.type_rep_text(data_type)}"]
        if data_type.shape == "record":
            fields = [lean_atom(n) for n, _ in data_type.fields]
            compare = "DamlLF.pureM Ordering.eq"
            for field_name in reversed(fields):
                compare = (f"DamlLF.thenCompare (DamlLF.DamlType.compareValues ({name}.{field_name} left) "
                           f"({name}.{field_name} right)) (fun _ => {compare})")
            to_value = f"DamlLF.pureM (DamlLF.Value.record {type_name} [{', '.join(f'encoded{i}' for i in range(len(fields)))}])"
            for index, field_name in reversed(list(enumerate(fields))):
                to_value = f"DamlLF.bindM (DamlLF.DamlType.toValue ({name}.{field_name} value)) fun encoded{index} => {to_value}"
            field_types = [self.type_text(t) for _, t in data_type.fields]
            decoded = f"some ({name}.mk {' '.join(f'decoded{i}' for i in range(len(fields)))})".replace(" )", ")")
            for index in reversed(range(len(fields))):
                decoded = f"(DamlLF.DamlType.fromValue encoded{index} : Option {field_types[index]}).bind fun decoded{index} => {decoded}"
            pattern = f"[{', '.join(f'encoded{i}' for i in range(len(fields)))}]"
            lines += [
                f"  compareValues left right := {compare}",
                f"  toValue value := {to_value}",
                "  fromValue encoded := match encoded with",
                f"    | DamlLF.Value.record {type_name} {pattern} => {decoded}",
                "    | _ => none",
            ]
        elif data_type.shape == "variant":
            constructors = [self.constructor_atom(data_type, n) for n, _ in data_type.fields]
            if not constructors:
                lines += ["  compareValues left _ := nomatch left", "  toValue value := nomatch value", "  fromValue _ := none", ""]
                return lines
            rank = "(fun (value : " + applied + ") => match value with " + " ".join(
                f"| {name}.{c} _ => ({i} : Nat)" for i, c in enumerate(constructors)) + ")"
            compare_arms = [f"    | {name}.{c} leftArgument, {name}.{c} rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument"
                            for c in constructors]
            if len(constructors) > 1:
                compare_arms.append(f"    | _, _ => DamlLF.pureM (compare ({rank} left) ({rank} right))")
            from_arms = [f"    | DamlLF.Value.variant {type_name} {i} argument => (DamlLF.DamlType.fromValue argument : Option "
                         f"{self.type_text(t)}).map {name}.{c}" for i, (c, (_, t)) in enumerate(zip(constructors, data_type.fields))]
            lines += ["  compareValues left right := match left, right with", *compare_arms,
                      "  toValue value := match value with",
                      *[f"    | {name}.{c} argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => "
                        f"DamlLF.pureM (DamlLF.Value.variant {type_name} {i} encoded)" for i, c in enumerate(constructors)],
                      "  fromValue encoded := match encoded with", *from_arms, "    | _ => none"]
        elif data_type.shape == "enum":
            constructors = [self.constructor_atom(data_type, n) for n in data_type.enum_constructors]
            rank = "(fun (value : " + applied + ") => match value with " + " ".join(
                f"| {name}.{c} => ({i} : Nat)" for i, c in enumerate(constructors)) + ")"
            lines += [f"  compareValues left right := DamlLF.pureM (compare ({rank} left) ({rank} right))",
                      f"  toValue value := DamlLF.pureM (DamlLF.Value.enum {type_name} ({rank} value))",
                      "  fromValue encoded := match encoded with",
                      *[f"    | DamlLF.Value.enum {type_name} {i} => some {name}.{c}" for i, c in enumerate(constructors)],
                      "    | _ => none"]
        return lines + [""]

    # Emission

    def node_declarations(self, components: list[list[tuple]]) -> list[list[str]]:
        """One block of lines per component; a block is never split across files."""
        blocks: list[list[str]] = []
        for component in components:
            nodes = [self.nodes[node_id] for node_id in component]
            if nodes[0].recursive:
                block = ["mutual"]
                for node in nodes:
                    compiled = self.compiled[node.node_id]
                    body = compiled.text if not compiled.is_value else f"(DamlLF.pureM {compiled.text})"
                    block += [f"/-- Daml-LF {node.source} -/",
                              f"def {node.lean_name} (fuel : Nat) : DamlLF.M {node.value_type_text} :=",
                              "  match fuel with",
                              "  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel",
                              "  | fuel + 1 =>",
                              indent(body, "    "),
                              "termination_by structural fuel"]
                block += ["end", ""]
            else:
                node = nodes[0]
                compiled = self.compiled[node.node_id]
                result_type = node.value_type_text if compiled.is_value else f"DamlLF.M {node.value_type_text}"
                block = [f"/-- Daml-LF {node.source} -/", f"def {node.lean_name} : {result_type} :=", indent(compiled.text), ""]
            blocks.append(block)
        return blocks

    def write(self, output_dir: Path, module_prefix: str) -> list[str]:
        self.build_nodes()
        components = self.compile_all()
        type_lines = self.data_type_declarations()
        instance_lines = self.instance_declarations()
        node_blocks = self.node_declarations(components)
        shape_lines = self.shapes.declarations()
        header_blocks = [["namespace DamlLF.LFStruct", "end DamlLF.LFStruct", ""] + shape_lines + type_lines + instance_lines]
        blocks = header_blocks + node_blocks
        files: list[list[str]] = [[]]
        for block in blocks:
            if files[-1] and len(files[-1]) + len(block) > MAX_LINES_PER_FILE:
                files.append([])
            files[-1].extend(block)
        output_dir.mkdir(parents=True, exist_ok=True)
        module_names = []
        for index, lines in enumerate(files):
            module_name = f"{module_prefix}.Part{index:03d}"
            previous = f"import {module_prefix}.Part{index - 1:03d}" if index else "import DamlLF"
            header = [previous, "", "set_option autoImplicit false", "set_option linter.unusedVariables false", "set_option maxHeartbeats 4000000",
                      "set_option maxRecDepth 100000", "", "section", ""]
            (output_dir / f"Part{index:03d}.lean").write_text("\n".join(header + lines + ["end", ""]))
            module_names.append(module_name)
        return module_names


