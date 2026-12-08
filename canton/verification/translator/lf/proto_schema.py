"""Parser for the proto3 subset used by the Daml-LF schema files."""

from __future__ import annotations

import re
from dataclasses import dataclass, field

SCALAR_TYPES = frozenset(
    {"int32", "int64", "uint32", "uint64", "sint32", "sint64", "bool", "string", "bytes", "sfixed64", "fixed64"}
)
MAX_NESTING_DEPTH = 16


@dataclass(frozen=True)
class FieldDescriptor:
    name: str
    number: int
    type_name: str
    repeated: bool
    oneof_group: str | None


@dataclass
class MessageDescriptor:
    full_name: str
    fields_by_number: dict[int, FieldDescriptor] = field(default_factory=dict)


@dataclass
class EnumDescriptor:
    full_name: str
    names_by_number: dict[int, str] = field(default_factory=dict)


@dataclass
class ProtoSchema:
    messages: dict[str, MessageDescriptor]
    enums: dict[str, EnumDescriptor]

    def resolve_type_name(self, scope: str, type_name: str) -> str:
        """Resolve a type reference with protobuf scoping rules, innermost scope first."""
        if type_name in SCALAR_TYPES:
            return type_name
        scope_parts = scope.split(".")
        for prefix_length in range(len(scope_parts), -1, -1):
            candidate = ".".join(scope_parts[:prefix_length] + [type_name])
            if candidate in self.messages or candidate in self.enums:
                return candidate
        raise KeyError(f"unresolved proto type {type_name!r} in scope {scope!r}")


def strip_proto_comments(source: str) -> str:
    source = re.sub(r"/\*.*?\*/", " ", source, flags=re.DOTALL)
    return re.sub(r"//[^\n]*", " ", source)


TOKEN_PATTERN = re.compile(r'"[^"]*"|[A-Za-z_][A-Za-z0-9_.]*|-?\d+|[{}=;\[\](),<>]')


def parse_proto_schema(source: str, package: str) -> ProtoSchema:
    tokens = TOKEN_PATTERN.findall(strip_proto_comments(source))
    schema = ProtoSchema(messages={}, enums={})
    unresolved_fields: list[tuple[str, str, FieldDescriptor]] = []
    position = 0

    def expect(token: str) -> None:
        nonlocal position
        if tokens[position] != token:
            raise ValueError(f"expected {token!r} at token {position}, found {tokens[position]!r}")
        position += 1

    def skip_statement() -> None:
        nonlocal position
        while tokens[position] != ";":
            position += 1
        position += 1

    def parse_enum(scope: str) -> None:
        nonlocal position
        enum_name = tokens[position + 1]
        position += 2
        expect("{")
        descriptor = EnumDescriptor(full_name=f"{scope}.{enum_name}")
        while tokens[position] != "}":
            if tokens[position] in ("reserved", "option"):
                skip_statement()
                continue
            constant_name = tokens[position]
            expect_index = position + 1
            if tokens[expect_index] != "=":
                raise ValueError(f"bad enum constant at token {position}")
            descriptor.names_by_number[int(tokens[position + 2])] = constant_name
            position += 3
            skip_statement()
        expect("}")
        schema.enums[descriptor.full_name] = descriptor

    def parse_field(message: MessageDescriptor, oneof_group: str | None) -> None:
        nonlocal position
        repeated = tokens[position] == "repeated"
        if repeated:
            position += 1
        type_name, field_name = tokens[position], tokens[position + 1]
        if tokens[position + 2] != "=":
            raise ValueError(f"bad field at token {position}: {tokens[position:position + 4]}")
        descriptor = FieldDescriptor(
            name=field_name,
            number=int(tokens[position + 3]),
            type_name=type_name,
            repeated=repeated,
            oneof_group=oneof_group,
        )
        if descriptor.number in message.fields_by_number:
            raise ValueError(f"duplicate field number {descriptor.number} in {message.full_name}")
        message.fields_by_number[descriptor.number] = descriptor
        unresolved_fields.append((message.full_name, message.full_name, descriptor))
        position += 4
        skip_statement()

    def parse_message(scope: str, depth: int) -> None:
        nonlocal position
        if depth > MAX_NESTING_DEPTH:
            raise ValueError("message nesting too deep")
        message_name = tokens[position + 1]
        position += 2
        expect("{")
        message = MessageDescriptor(full_name=f"{scope}.{message_name}")
        schema.messages[message.full_name] = message
        pending_messages: list[int] = []
        while tokens[position] != "}":
            keyword = tokens[position]
            if keyword == "message":
                pending_messages.append(position)
                skip_block()
            elif keyword == "enum":
                parse_enum(message.full_name)
            elif keyword in ("reserved", "option"):
                skip_statement()
            elif keyword == "oneof":
                group_name = tokens[position + 1]
                position += 2
                expect("{")
                while tokens[position] != "}":
                    if tokens[position] == "option":
                        skip_statement()
                        continue
                    parse_field(message, group_name)
                expect("}")
            else:
                parse_field(message, None)
        end_position = position
        for nested_position in pending_messages:
            position = nested_position
            parse_message(message.full_name, depth + 1)
        position = end_position
        expect("}")

    def skip_block() -> None:
        nonlocal position
        while tokens[position] != "{":
            position += 1
        open_braces = 0
        while True:
            if tokens[position] == "{":
                open_braces += 1
            elif tokens[position] == "}":
                open_braces -= 1
                if open_braces == 0:
                    position += 1
                    return
            position += 1

    while position < len(tokens):
        keyword = tokens[position]
        if keyword == "message":
            parse_message(package, 1)
        elif keyword == "enum":
            parse_enum(package)
        elif keyword in ("syntax", "package", "option", "import"):
            skip_statement()
        else:
            raise ValueError(f"unexpected top-level token {keyword!r}")

    for message_name, scope, descriptor in unresolved_fields:
        resolved = schema.resolve_type_name(scope, descriptor.type_name)
        schema.messages[message_name].fields_by_number[descriptor.number] = FieldDescriptor(
            name=descriptor.name,
            number=descriptor.number,
            type_name=resolved,
            repeated=descriptor.repeated,
            oneof_group=descriptor.oneof_group,
        )
    return schema
