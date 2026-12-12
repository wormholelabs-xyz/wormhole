"""Protobuf wire-format decoding driven by a ProtoSchema. Submessages decode on first access."""

from __future__ import annotations

from .proto_schema import FieldDescriptor, MessageDescriptor, ProtoSchema

WIRE_VARINT = 0
WIRE_FIXED64 = 1
WIRE_LENGTH_DELIMITED = 2
WIRE_FIXED32 = 5
MAX_VARINT_BYTES = 10
VARINT_SCALAR_TYPES = frozenset({"int32", "int64", "uint32", "uint64", "sint32", "sint64", "bool"})


class WireFormatError(ValueError):
    pass


def read_varint(buffer: memoryview, offset: int) -> tuple[int, int]:
    result = 0
    for byte_index in range(MAX_VARINT_BYTES):
        if offset + byte_index >= len(buffer):
            raise WireFormatError("truncated varint")
        byte = buffer[offset + byte_index]
        result |= (byte & 0x7F) << (7 * byte_index)
        if byte < 0x80:
            return result, offset + byte_index + 1
    raise WireFormatError("varint longer than 10 bytes")


def signed_from_twos_complement_64(raw_unsigned: int) -> int:
    raw_unsigned &= (1 << 64) - 1
    return raw_unsigned - (1 << 64) if raw_unsigned >= (1 << 63) else raw_unsigned


def decode_zigzag(raw_unsigned: int) -> int:
    return (raw_unsigned >> 1) ^ -(raw_unsigned & 1)


def scalar_from_varint(type_name: str, raw_unsigned: int) -> int | bool:
    if type_name in ("int32", "int64"):
        return signed_from_twos_complement_64(raw_unsigned)
    if type_name in ("sint32", "sint64"):
        return decode_zigzag(raw_unsigned)
    if type_name == "bool":
        if raw_unsigned not in (0, 1):
            raise WireFormatError(f"bool varint {raw_unsigned}")
        return raw_unsigned == 1
    return raw_unsigned


class Message:
    """A decoded protobuf message. Fields absent on the wire read as None or []."""

    __slots__ = ("schema", "descriptor", "raw_fields", "decoded_fields")

    def __init__(self, schema: ProtoSchema, descriptor: MessageDescriptor, buffer: memoryview):
        self.schema = schema
        self.descriptor = descriptor
        self.raw_fields: dict[int, list[tuple[int, object]]] = {}
        self.decoded_fields: dict[str, object] = {}
        offset = 0
        while offset < len(buffer):
            key, offset = read_varint(buffer, offset)
            field_number, wire_type = key >> 3, key & 7
            if wire_type == WIRE_VARINT:
                payload, offset = read_varint(buffer, offset)
            elif wire_type == WIRE_FIXED64:
                if offset + 8 > len(buffer):
                    raise WireFormatError("truncated fixed64")
                payload = int.from_bytes(buffer[offset : offset + 8], "little")
                offset += 8
            elif wire_type == WIRE_LENGTH_DELIMITED:
                length, offset = read_varint(buffer, offset)
                if offset + length > len(buffer):
                    raise WireFormatError("truncated length-delimited field")
                payload = buffer[offset : offset + length]
                offset += length
            elif wire_type == WIRE_FIXED32:
                if offset + 4 > len(buffer):
                    raise WireFormatError("truncated fixed32")
                payload = int.from_bytes(buffer[offset : offset + 4], "little")
                offset += 4
            else:
                raise WireFormatError(f"unsupported wire type {wire_type}")
            if field_number not in descriptor.fields_by_number:
                raise WireFormatError(f"unknown field {field_number} in {descriptor.full_name}")
            self.raw_fields.setdefault(field_number, []).append((wire_type, payload))

    @property
    def type_name(self) -> str:
        return self.descriptor.full_name

    def decode_one(self, field_descriptor: FieldDescriptor, wire_type: int, payload: object) -> list[object]:
        type_name = field_descriptor.type_name
        if type_name in self.schema.messages:
            if wire_type != WIRE_LENGTH_DELIMITED:
                raise WireFormatError(f"message field {field_descriptor.name} with wire type {wire_type}")
            return [Message(self.schema, self.schema.messages[type_name], payload)]
        if type_name in self.schema.enums or type_name in VARINT_SCALAR_TYPES:
            if wire_type == WIRE_LENGTH_DELIMITED:
                values = []
                packed, offset = payload, 0
                while offset < len(packed):
                    raw_unsigned, offset = read_varint(packed, offset)
                    values.append(self.enum_or_scalar(type_name, raw_unsigned))
                return values
            if wire_type != WIRE_VARINT:
                raise WireFormatError(f"varint field {field_descriptor.name} with wire type {wire_type}")
            return [self.enum_or_scalar(type_name, payload)]
        if type_name in ("sfixed64", "fixed64"):
            if wire_type != WIRE_FIXED64:
                raise WireFormatError(f"fixed64 field {field_descriptor.name} with wire type {wire_type}")
            return [signed_from_twos_complement_64(payload) if type_name == "sfixed64" else payload]
        if type_name == "string":
            return [bytes(payload).decode("utf-8")]
        if type_name == "bytes":
            return [bytes(payload)]
        raise WireFormatError(f"unsupported field type {type_name}")

    def enum_or_scalar(self, type_name: str, raw_unsigned: int) -> object:
        if type_name in self.schema.enums:
            enum_names = self.schema.enums[type_name].names_by_number
            enum_number = signed_from_twos_complement_64(raw_unsigned)
            if enum_number not in enum_names:
                raise WireFormatError(f"unknown {type_name} value {enum_number}")
            return enum_names[enum_number]
        return scalar_from_varint(type_name, raw_unsigned)

    def field_descriptor(self, field_name: str) -> FieldDescriptor:
        for descriptor in self.descriptor.fields_by_number.values():
            if descriptor.name == field_name:
                return descriptor
        raise KeyError(f"{self.descriptor.full_name} has no field {field_name}")

    def get(self, field_name: str) -> object:
        if field_name in self.decoded_fields:
            return self.decoded_fields[field_name]
        descriptor = self.field_descriptor(field_name)
        decoded: list[object] = []
        for wire_type, payload in self.raw_fields.get(descriptor.number, []):
            decoded.extend(self.decode_one(descriptor, wire_type, payload))
        if descriptor.repeated:
            value: object = decoded
        elif not decoded:
            value = None
        elif descriptor.type_name in self.schema.messages and len(decoded) > 1:
            raise WireFormatError(f"split singular message field {field_name} is not used by Daml-LF")
        else:
            value = decoded[-1]
        self.decoded_fields[field_name] = value
        return value

    def get_scalar(self, field_name: str) -> object:
        """A singular scalar field with its proto3 default when absent."""
        value = self.get(field_name)
        if value is not None:
            return value
        type_name = self.field_descriptor(field_name).type_name
        if type_name == "bool":
            return False
        if type_name == "string":
            return ""
        if type_name == "bytes":
            return b""
        if type_name in self.schema.enums:
            return self.schema.enums[type_name].names_by_number[0]
        return 0

    def present(self, field_name: str) -> bool:
        return self.field_descriptor(field_name).number in self.raw_fields

    def which_oneof(self, group_name: str) -> str | None:
        """The present field of a oneof group; the last one on the wire wins."""
        present_numbers = [
            number
            for number, descriptor in self.descriptor.fields_by_number.items()
            if descriptor.oneof_group == group_name and number in self.raw_fields
        ]
        if not present_numbers:
            return None
        if len(present_numbers) > 1:
            raise WireFormatError(f"oneof {group_name} of {self.type_name} has fields {present_numbers}")
        return self.descriptor.fields_by_number[present_numbers[0]].name


def decode_message(schema: ProtoSchema, message_name: str, payload: bytes) -> Message:
    return Message(schema, schema.messages[message_name], memoryview(payload))
