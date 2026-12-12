#!/usr/bin/env python3
"""Writes one mutation config per pin (Pin_<name>__<Base>.cfg) and expected.tsv.

A config that expects a violation checks TypeOK and the intended invariant only, so TLC
must report that invariant. A config that expects no error keeps the full invariant list
of its base config. Usage: ./make_pin_mutations.py (from any directory).
"""
import pathlib
import re

HERE = pathlib.Path(__file__).resolve().parent
TLA = HERE.parent
HOLDS = "holds"

# (config name, base config, disabled pins, expected result, invariants removed from a "holds" run)
MUTATIONS = [
    # gg pins
    ("govNodeGg", "GovernanceShadow", ["govNodeGg"], "GovernanceAppliedOnce", []),
    ("verifyNodeGg", "Victim", ["verifyNodeGg"], HOLDS, []),
    ("verifyNodeGg", "ReplayShadow", ["verifyNodeGg"], HOLDS, []),
    ("nttNodeGg", "ReplayShadow", ["nttNodeGg"], HOLDS, []),
    ("claimNodeGg", "ClaimsShadow", ["claimNodeGg"], "OneRootPerConsumerNamespace", []),
    ("claimCoreGgBeforeCharge", "Claims", ["claimCoreGgBeforeCharge"], HOLDS, []),
    ("claimCoreGgAfterCharge", "Claims", ["claimCoreGgAfterCharge"], HOLDS, []),
    ("claimCoreGgBothCharges", "Claims", ["claimCoreGgBeforeCharge", "claimCoreGgAfterCharge"],
     "ShadowContractsAreHarmless", []),
    ("registerCoreGgBeforeCharge", "Emitters", ["registerCoreGgBeforeCharge"], HOLDS, []),
    ("registerCoreGgAfterCharge", "Emitters", ["registerCoreGgAfterCharge"], HOLDS, []),
    ("registerCoreGgBothCharges", "Emitters", ["registerCoreGgBeforeCharge", "registerCoreGgAfterCharge"],
     "ShadowContractsAreHarmless", []),
    ("publishCoreGgBeforeCharge", "Emitters", ["publishCoreGgBeforeCharge"], HOLDS, []),
    ("publishCoreGgAfterCharge", "Emitters", ["publishCoreGgAfterCharge"], HOLDS, []),
    ("publishCoreGgBothCharges", "Emitters", ["publishCoreGgBeforeCharge", "publishCoreGgAfterCharge"],
     "ShadowContractsAreHarmless", []),
    # consumer pins
    ("verifyNodeConsumer", "Victim", ["verifyNodeConsumer"], "VictimAcceptsOnlyRealVaas", []),
    ("verifyNodeConsumer", "ReplayShadow", ["verifyNodeConsumer"], HOLDS, []),
    ("verifyConsumerIsNotGg", "Replay", ["verifyConsumerIsNotGg"], HOLDS, []),
    ("claimConsumerIsNotGg", "Claims", ["claimConsumerIsNotGg"], HOLDS, []),
    # namespace pins
    ("govNodeNs", "Governance", ["govNodeNs"], "RealTrieConsumesOnlyViaItsPath", []),
    ("claimNodeNs", "Claims", ["claimNodeNs"], "RealTrieConsumesOnlyViaItsPath", []),
    ("nttNsIsNttTrie", "Replay", ["nttNsIsNttTrie"], "RealTrieConsumesOnlyViaItsPath", []),
    ("nttNodeNs", "Replay", ["nttNodeNs"], "RealTrieConsumesOnlyViaItsPath", []),
    ("verifyNodeNs", "Victim", ["verifyNodeNs"], "VictimAcceptsOnce", []),
    ("verifyNsOutsideCore", "Replay", ["verifyNsOutsideCore"], HOLDS, []),
    ("claimNsOutsideCore", "Replay", ["claimNsOutsideCore"], "CoreNamespacesHoldOnlyCoreTries", []),
    # second layer: without the state invariant, the verify-side rejection still blocks every consume
    ("claimNsOutsideCoreOnly", "Replay", ["claimNsOutsideCore"], HOLDS, ["CoreNamespacesHoldOnlyCoreTries"]),
    ("claimAndVerifyNsOutsideCore", "Replay", ["claimNsOutsideCore", "verifyNsOutsideCore"],
     "RealTrieConsumesOnlyViaItsPath", []),
    ("ggClaimNsIsNttTrie", "Claims", ["ggClaimNsIsNttTrie"], HOLDS, []),
    # caller-side pin
    ("claimExpectedGg", "Victim", ["claimExpectedGg"], "VictimAcceptsOnlyRealVaas", []),
    # governance guard
    ("feeTimestampRises", "Governance", ["feeTimestampRises"], "FeeTimestampOnlyRises", []),
]


def main():
    rows = []
    for name, base, pins, expected, removed in MUTATIONS:
        text = (TLA / f"{base}.cfg").read_text()
        head, invariants = text.split("INVARIANTS\n", 1)
        pin_set = "{" + ", ".join(f'"{pin}"' for pin in pins) + "}"
        head, count = re.subn(r"    DisabledPins = \{\}", f"    DisabledPins = {pin_set}", head)
        assert count == 1, base
        head = re.sub(r"^\\\* .*\n", "", head, count=1)
        comment = f"\\* MUTATION of {base}.cfg: drops {', '.join(pins)}. Expected: {expected}.\n"
        if expected == HOLDS:
            kept = [line.strip() for line in invariants.splitlines()
                    if line.strip() and line.strip() not in removed]
        else:
            kept = ["TypeOK", expected]
        out = comment + head + "INVARIANTS\n" + "".join(f"    {inv}\n" for inv in kept)
        file_name = f"Pin_{name}__{base}.cfg"
        (HERE / file_name).write_text(out)
        rows.append(f"mutations/{file_name}\t{expected}\n")
    (HERE / "expected.tsv").write_text("".join(rows))


if __name__ == "__main__":
    main()
