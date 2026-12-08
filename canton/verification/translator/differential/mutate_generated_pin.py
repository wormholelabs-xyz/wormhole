"""Disable the Manager.daml:540 pin (VAA emitter is the peer transceiver) in generated NTT Lean.

Usage: python3 -I mutate_generated_pin.py <Generated/Ntt directory>
The assertion becomes a function that ignores its condition. Exactly one site must match.
"""
import pathlib
import re
import sys

PIN_MESSAGE = "ntt: VAA emitter is not the configured peer transceiver"
ASSERTION_CALL = re.compile(r"\((f'\d+) \"" + re.escape(PIN_MESSAGE) + r"\"\)")
IGNORING_ASSERTION = "(DamlLF.pureM fun (_ : Bool) => DamlLF.pureM (pure () : DamlLF.Update Unit))"


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    sites = []
    for part in sorted(pathlib.Path(sys.argv[1]).glob("Part*.lean")):
        text = part.read_text()
        matches = ASSERTION_CALL.findall(text)
        if matches:
            sites.append((part, text, len(matches)))
    if len(sites) != 1 or sites[0][2] != 1:
        print(f"expected one pin site, found {[(str(part), count) for part, _, count in sites]}", file=sys.stderr)
        return 1
    part, text, _ = sites[0]
    part.write_text(ASSERTION_CALL.sub(IGNORING_ASSERTION, text))
    print(f"disabled the Manager.daml:540 pin in {part.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
