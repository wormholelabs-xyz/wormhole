"""Writes choice-scenarios.json: the input of the Daml and the Lean choice differential runs."""
import json
import pathlib

SET_FEE_SIGNED_BY_SET_0 = "01000000000100797d5065f8fef799fdfb8e1042eccc143a77b35a4d9d2689474cdbf8500bffe46678c27b114d015c45f175fb5bd687cff92c4238d31035bacb65ddf8ae99b6f8006553f100000000000001000000000000000000000000000000000000000000000000000000000000000400000000000000010000000000000000000000000000000000000000000000000000000000436f726503004b00000000000000000000000000000000000000000000000000000000000003e8"
SET_FEE_SIGNED_BY_SET_7 = "01000000070100fcfbdd0be9ec7bad17f0ef77ae18584f1d72c9e17d15e2d783bcd14ae11bc44b4df2126cbf6176a9046a096b5b2947550434d56f832f97b1e43d9a80f82f8bea006553f100000000000001000000000000000000000000000000000000000000000000000000000000000400000000000000070000000000000000000000000000000000000000000000000000000000436f726503004b00000000000000000000000000000000000000000000000000000000000003e8"
GUARDIAN_SET_UPGRADE_7_TO_8 = "0100000007010073e0fabada5de87d335f6efa820ed0c279391cf2702b3a0438cdfe101f06a50134d3ac0ede472a33a8da90a3e5b784b2dbbd2eafb7016b0c3cd3c6fcf676712e016553f100000000000001000000000000000000000000000000000000000000000000000000000000000400000000000000080000000000000000000000000000000000000000000000000000000000436f7265020000000000080188d7d8b32a9105d228100e72dffe2fae0705d31c"
MESSAGE_SIGNED_BY_SET_1 = "01000000010100028039f50bcbdd7377e9cbe2ddab4dbdf0dad8114375bd776b95cb9a9f731acb77ef7ec829261ee28212c766708b9473ad3f27b51bf3b764608c1c7180fae0c7006afbbcfe000000000002000000000000000000000000000000000000000000000000000000000000002a00000000000000070063616e746f6e206c6f63616c6e65742072656865617273616c206d657373616765"
SET_FEE_ZERO_SIGNED_BY_SET_0 = "010000000001007af2138f9e169fcf986330367909cdc8c69dae3160122374d6423ee3d9d170664075a545c671e7e1a8715b98cfa2d58254305805affd16128ac7422cc987c26f006afbbd52000000000001000000000000000000000000000000000000000000000000000000000000000400000000000000030000000000000000000000000000000000000000000000000000000000436f726503004b0000000000000000000000000000000000000000000000000000000000000000"


def flip_hex_digit(hex_text: str, position: int) -> str:
    flipped = "0" if hex_text[position] != "0" else "1"
    return hex_text[:position] + flipped + hex_text[position + 1:]


# Signature r starts at hex offset 14 (version, set index, count, guardian index).
TAMPERED_SIGNATURE = flip_hex_digit(SET_FEE_SIGNED_BY_SET_0, 20)
TAMPERED_BODY = flip_hex_digit(SET_FEE_SIGNED_BY_SET_0, len(SET_FEE_SIGNED_BY_SET_0) - 1)

ENCODED_VAAS = {
    "canonical": SET_FEE_SIGNED_BY_SET_0,
    "uppercase": SET_FEE_SIGNED_BY_SET_0.upper(),
    "odd length (trailing 0)": SET_FEE_SIGNED_BY_SET_0 + "0",
    "0x prefix": "0x" + SET_FEE_SIGNED_BY_SET_0,
    "trailing space": SET_FEE_SIGNED_BY_SET_0 + " ",
    "trailing Z": SET_FEE_SIGNED_BY_SET_0 + "Z",
    "trailing junk 0g": SET_FEE_SIGNED_BY_SET_0 + "0g",
    "non-hex last character": SET_FEE_SIGNED_BY_SET_0[:-1] + "g",
    "empty": "",
    "signed by set 7": SET_FEE_SIGNED_BY_SET_7,
    "guardian set upgrade 7 to 8": GUARDIAN_SET_UPGRADE_7_TO_8,
    "message signed by set 1": MESSAGE_SIGNED_BY_SET_1,
    "set fee zero": SET_FEE_ZERO_SIGNED_BY_SET_0,
    "tampered signature": TAMPERED_SIGNATURE,
    "tampered body": TAMPERED_BODY,
}


def scenario(name: str, kind: str, encoded_vaa: str, namespace: str = "forged",
             consumer_is_guardian_governance: bool = False, repeat_choice: bool = False) -> dict:
    return {
        "name": name,
        "scenario": {
            "kind": kind,
            "encodedVAA": {"tag": "EncodedVaa", "value": encoded_vaa},
            "namespace": namespace,
            "consumerIsGuardianGovernance": consumer_is_guardian_governance,
            "repeatChoice": repeat_choice,
        },
    }


def all_scenarios() -> list[dict]:
    scenarios = []
    for vaa_name, encoded_vaa in ENCODED_VAAS.items():
        for kind in ("ParseAndVerify", "SubmitGovernance", "VerifyAndConsume"):
            scenarios.append(scenario(f"{kind} {vaa_name}", kind, encoded_vaa))
    canonical = ENCODED_VAAS["canonical"]
    scenarios += [
        scenario("SubmitGovernance replay", "SubmitGovernance", canonical, repeat_choice=True),
        scenario("VerifyAndConsume replay", "VerifyAndConsume", canonical, repeat_choice=True),
        scenario("VerifyAndConsume namespace mismatch", "VerifyAndConsume", canonical, namespace="other"),
        scenario("VerifyAndConsume consumer is guardianGovernance", "VerifyAndConsume", canonical,
                 consumer_is_guardian_governance=True),
        scenario("VerifyAndConsume fee zero replay", "VerifyAndConsume", ENCODED_VAAS["set fee zero"], repeat_choice=True),
        scenario("SubmitGovernance fee zero replay", "SubmitGovernance", ENCODED_VAAS["set fee zero"], repeat_choice=True),
    ]
    return scenarios


if __name__ == "__main__":
    output_path = pathlib.Path(__file__).with_name("choice-scenarios.json")
    output_path.write_text(json.dumps(all_scenarios(), indent=1) + "\n")
    print(f"{len(all_scenarios())} scenarios -> {output_path}")
