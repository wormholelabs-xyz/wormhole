"""Writes ntt-cases.json: the input of the Daml and the Lean NTT payload differential runs."""
import json
import pathlib

NTT_PREFIX = "994e5454"
TRANSCEIVER_PREFIX = "9945ff10"
REGISTRATION_PREFIX = "18fc67c2"
INIT_PREFIX = "9c23bd3b"
NTT_GOVERNANCE_MODULE = "00" * 29 + "4e7474"


def repeated_byte(byte_hex: str, byte_count: int = 32) -> str:
    return byte_hex * byte_count


def uint_hex(value: int, byte_count: int) -> str:
    return value.to_bytes(byte_count, "big").hex()


def length_prefixed(hex_text: str) -> str:
    return uint_hex(len(hex_text) // 2, 2) + hex_text


def native_token_transfer(decimals: int, amount: int, chain: int = 2, additional_payload: str | None = None) -> str:
    encoded = (NTT_PREFIX + uint_hex(decimals, 1) + uint_hex(amount, 8)
               + repeated_byte("11") + repeated_byte("22") + uint_hex(chain, 2))
    if additional_payload is not None:
        encoded += length_prefixed(additional_payload)
    return encoded


VALID_TRANSFER = native_token_transfer(8, 1234567890)
VALID_MANAGER_MESSAGE = repeated_byte("33") + repeated_byte("44") + length_prefixed(VALID_TRANSFER)


def governance(action: int, chain: int, body: str) -> str:
    return NTT_GOVERNANCE_MODULE + uint_hex(action, 1) + uint_hex(chain, 2) + body


def manager_and_epoch(epoch: int = 7) -> str:
    return repeated_byte("55") + uint_hex(epoch, 8)


def party_packet(party_hex: str) -> str:
    return governance(6, 2, manager_and_epoch() + length_prefixed(party_hex))


def ascii_hex(text: str) -> str:
    return text.encode("ascii").hex()


CODEC_CASES = {
    "NativeTokenTransferCase": {
        "valid": VALID_TRANSFER,
        "max uint64 amount": native_token_transfer(8, 2**64 - 1),
        "zero amount, zero decimals": native_token_transfer(0, 0),
        "decimals 9": native_token_transfer(9, 1),
        "additional payload": native_token_transfer(6, 42, 4, "deadbeef"),
        "explicit empty additional payload": native_token_transfer(6, 42, 4, ""),
        "trailing byte": VALID_TRANSFER + "00",
        "truncated": VALID_TRANSFER[:-2],
        "wrong prefix": "00" + VALID_TRANSFER[2:],
        "uppercase": VALID_TRANSFER.upper(),
        "odd length": VALID_TRANSFER + "0",
        "empty": "",
    },
    "NttManagerMessageCase": {
        "valid": VALID_MANAGER_MESSAGE,
        "payload length past end": repeated_byte("33") + repeated_byte("44") + uint_hex(200, 2) + VALID_TRANSFER,
        "trailing bytes": VALID_MANAGER_MESSAGE + "abcd",
    },
    "WormholeTransceiverMessageCase": {
        "valid": TRANSCEIVER_PREFIX + repeated_byte("66") + repeated_byte("77")
                 + length_prefixed(VALID_MANAGER_MESSAGE) + length_prefixed(""),
        "transceiver payload": TRANSCEIVER_PREFIX + repeated_byte("66") + repeated_byte("77")
                               + length_prefixed(VALID_MANAGER_MESSAGE) + length_prefixed("0102"),
        "missing transceiver payload length": TRANSCEIVER_PREFIX + repeated_byte("66") + repeated_byte("77")
                                              + length_prefixed(VALID_MANAGER_MESSAGE),
    },
    "NttGovernanceCase": {
        "accept admin": governance(1, 2, manager_and_epoch()),
        "register burn/mint, registering admin": governance(2, 2, repeated_byte("88") + uint_hex(6, 1) + uint_hex(0, 1)),
        "register burn/mint, guardian governance": governance(2, 0, repeated_byte("88") + uint_hex(10, 1) + uint_hex(1, 1)),
        "register burn/mint, unknown admin": governance(2, 2, repeated_byte("88") + uint_hex(6, 1) + uint_hex(2, 1)),
        "rotate factory": governance(3, 2, manager_and_epoch(2**63 - 1)),
        "set peer": governance(4, 2, manager_and_epoch() + uint_hex(5, 2) + repeated_byte("99") + repeated_byte("aa")
                               + uint_hex(8, 1)),
        "pause": governance(5, 2, manager_and_epoch() + uint_hex(1, 1)),
        "unpause": governance(5, 2, manager_and_epoch() + uint_hex(0, 1)),
        "paused flag 2": governance(5, 2, manager_and_epoch() + uint_hex(2, 1)),
        "propose admin": party_packet(ascii_hex("alice::1220aabbccdd")),
        "propose admin, simple party": party_packet(ascii_hex("Alice")),
        "propose admin, non-ASCII byte": party_packet("c3a9"),
        "propose admin, not a party id": party_packet(ascii_hex("a#b")),
        "propose admin, empty party id": party_packet(""),
        "unknown action": governance(7, 2, manager_and_epoch()),
        "core module": "00" * 28 + "436f7265" + "01" + uint_hex(2, 2) + manager_and_epoch(),
        "trailing byte": governance(1, 2, manager_and_epoch()) + "00",
    },
    "TransceiverRegistrationCase": {
        "valid": REGISTRATION_PREFIX + uint_hex(10002, 2) + repeated_byte("bb"),
        "short": REGISTRATION_PREFIX + uint_hex(10002, 2) + repeated_byte("bb", 31),
    },
    "TransceiverInitCase": {
        "valid": INIT_PREFIX + repeated_byte("cc") + uint_hex(1, 1) + repeated_byte("dd") + uint_hex(18, 1),
        "wrong prefix": "9c23bd3c" + repeated_byte("cc") + uint_hex(1, 1) + repeated_byte("dd") + uint_hex(18, 1),
    },
}

# Every case stays clear of Daml `error`, which aborts the whole script.
# (raw amount, from decimals, wire decimals) for TrimAmountCase.
TRIM_CASES = [
    (1000000000, 9, 8),
    (123456789, 6, 6),
    (987654321987654321, 10, 8),
    (5, 0, 0),
    (0, 8, 8),
    (999999999999, 10, 2),
    (9223372036854775807, 10, 8),
    (1999, 3, 0),
]


def ntt_case(kind: str, hex_text: str = "", raw_amount: int = 0, from_decimals: int = 0, wire_decimals: int = 0) -> dict:
    return {"kind": kind, "hexText": hex_text, "rawAmount": str(raw_amount),
            "fromDecimals": str(from_decimals), "wireDecimals": str(wire_decimals)}


def main() -> None:
    entries = []
    for kind, cases in CODEC_CASES.items():
        for name, hex_text in cases.items():
            entries.append({"name": f"{kind} {name}", "case": ntt_case(kind, hex_text)})
    for raw_amount, from_decimals, wire_decimals in TRIM_CASES:
        entries.append({"name": f"TrimAmountCase {raw_amount} {from_decimals}->{wire_decimals}",
                        "case": ntt_case("TrimAmountCase", raw_amount=raw_amount, from_decimals=from_decimals,
                                         wire_decimals=wire_decimals)})
    output_path = pathlib.Path(__file__).resolve().parent / "ntt-cases.json"
    output_path.write_text(json.dumps(entries, indent=1) + "\n")
    print(f"{len(entries)} cases written to {output_path}")


if __name__ == "__main__":
    main()
