#!/bin/sh
# Usage: mkcfg.sh <base.cfg> <out.cfg> [NAME=VALUE ...] [+INV=Name ...] [-INV=Name ...]
# Writes a review config: the base constants with overrides, plus the review constants (defaults reproduce the base).
set -eu
base=$1; out=$2; shift 2
python3 - "$base" "$out" "$@" <<'PY'
import sys, re
base, out, args = sys.argv[1], sys.argv[2], sys.argv[3:]
text = open(base).read()
head, inv = text.split("INVARIANTS", 1)
defaults = {"DisabledPins": "{}", "VictimEnabled": "FALSE", "SlotRuleEnabled": "TRUE",
            "AllDirectDigests": "FALSE", "MaxShadowCopies": "1", "ExtraVaaNames": "{}", "UniformDigests": "FALSE"}
consts = {}
order = []
for line in head.splitlines():
    m = re.match(r"\s+(\w+)\s*=\s*(.*)$", line)
    if m:
        consts[m.group(1)] = m.group(2); order.append(m.group(1))
for k, v in defaults.items():
    if k not in consts:
        consts[k] = v; order.append(k)
invs = [l.strip() for l in inv.splitlines() if l.strip()]
for a in args:
    if a.startswith("+INV="): invs.append(a[5:])
    elif a.startswith("-INV="): invs = [i for i in invs if i != a[5:]]
    elif a.startswith("ONLYINV="): invs = a[8:].split(",")
    else:
        k, v = a.split("=", 1); assert k in consts, k; consts[k] = v
lines = [l for l in head.splitlines() if l.startswith("\\*")]
lines += ["SPECIFICATION Spec", "CONSTRAINT ShadowCopiesAtMostOne", "CONSTANTS"]
lines += ["    %s = %s" % (k, consts[k]) for k in order]
lines += ["INVARIANTS"] + ["    " + i for i in invs]
open(out, "w").write("\n".join(lines) + "\n")
PY
