# Daml-LF to Lean translator: spike result

Date: 2026-12-08.
Inputs: `wormhole-core-0.15.0.dar` (core `f92ff1fff`), `ntt-0.13.0.dar` (NTT `9095d12a`), and every dependency DALF in the NTT DAR.

## Decision

Do not build the translator now.
The decision rule has two conditions: full construct coverage, and an effort of 3 days or less.
Coverage is possible.
The effort estimate is 12 to 18 days, so the rule fails.
Phase 2 keeps the hand-written models and their differential tests.

## Method

1. Build `ntt-0.13.0.dar` from a copy of `canton/ntt` (the core worktree `multi-package.yaml` blocks an in-tree build).
2. Pretty-print each DALF with `dpm damlc inspect`.
3. Run `lf_reachable_inventory.py` on the output.
   The script starts at every definition in core and NTT.
   It follows references across packages and records the reachable set.
4. Read `inventory.txt` for the counts below.

`dpm damlc inspect --json` gives the raw protobuf as one encoded string.
This machine has no Daml-LF `.proto` schema, no Haskell toolchain and no Daml-LF library.
Thus a decoder needs either a downloaded schema or a parser for the pretty-printed text.
The pretty-printed text is for humans and has no stability guarantee.

## Inventory

Reachable code (definitions and lines of pretty-printed Daml-LF):

| Package | Definitions | Lines |
|---|---|---|
| wormhole-core 0.15.0 | 2,643 | 26,220 |
| ntt 0.13.0 | 2,640 | 30,245 |
| daml-stdlib (three versions) and daml-prim | 851 | 5,417 |
| token-cip0056 and six Splice token APIs | 394 | 3,709 |
| Total | 6,528 | 65,591 |

About 5,100 lines of Daml source (core 2,282, NTT 2,856) become 56,000 lines of Daml-LF.
Most of the growth is type class desugaring: `Eq`, `Ord`, `Show`, `HasField` and template instance dictionaries.

Constructs in the reachable set:

| Group | Count | Translator work |
|---|---|---|
| Lambdas | 5,353 | Direct. |
| Type abstractions | 692 | Direct (Lean is dependently typed). |
| Struct dictionaries (`<m_...>`) | 1,512 | Generate one Lean structure for each struct shape. |
| `case` / `let` | 1,106 / 809 | Direct. Pattern match on variants, enums, lists, optionals. |
| Recursive groups | 355 (250 in core and NTT) | Hard. Most are instance dictionaries that refer to themselves. Lean needs a termination proof or `partial`, and `partial` hides the body from proofs. |
| Builtins | 46 distinct | Each needs Lean semantics. See below. |
| `ERROR` / `throw` | 1,433 / 22 | Every expression is partial. The target needs an error monad in pure code. |
| `try` / `catch` | stdlib only | Not used by core or NTT production code. |
| Update: `ubind`, `upure`, `create`, `fetch`, `exercise`, `get_time` | 146, 106, 29, 22, 94, 2 | Map to the Part B `DamlLedger` library. |
| Interfaces: `fetch_interface`, `exercise_interface`, `call_interface`, `signatory_interface`, `to_interface`, `from_interface` | 5, 4, 13, 9, 3, 2 | Map to Part B. Attacker implementations stay arbitrary programs. |
| `to_any` / `from_any` / `type_rep` | 68 / 68 / 12 | Needs a runtime type representation in Lean. |
| Templates / interfaces / exceptions | 17 / 7 / 3 | Generate from the template and interface declarations. |

Builtins with real semantic work:

- Numeric at scales 0 and 10, with rounding and overflow to `ERROR`: `ADD_NUMERIC`, `SUB_NUMERIC`, `MUL_NUMERIC`, `DIV_NUMERIC`, `CAST_NUMERIC`, `INT64_TO_NUMERIC`, `NUMERIC_TO_INT64`.
- Int64: add, subtract, multiply, divide and modulo, with overflow to `ERROR`.
- Text: `EXPLODE_TEXT`, `IMPLODE_TEXT`, `TEXT_TO_CODE_POINTS`, `CODE_POINTS_TO_TEXT`, `TEXT_TO_HEX`, `TO_TEXT`, `NUMERIC_TO_TEXT`, `TEXT_TO_PARTY`.
- Maps: `GENMAP_*` needs the Daml-LF total order on all values. `TEXTMAP_*` needs the text order.
- Time: timestamp and date conversions.
- Crypto: `KECCAK256_TEXT`, `SHA256_TEXT`, `SECP256K1_WITH_ECDSA_BOOL`. These stay axioms, as in phase 1.
- Generic: `EQUAL`, `LESS`, `GREATER` on all serializable values.

## Effort estimate

| Part | Days |
|---|---|
| Daml-LF 2.3 decoder (schema download and audit, or a text parser) | 2 to 3 |
| Core calculus to Lean: types, struct dictionaries, variants, partiality, recursion | 4 to 6 |
| Builtin semantics in Lean (46 builtins, value order) | 2 to 3 |
| Update and interface forms on the Part B library | 2 |
| Elaboration at scale (65,000 lines) and clean-up of instance noise | 1 to 2 |
| Translator validation: differential runs against Daml Script | 1 to 2 |
| Total | 12 to 18 |

The proofs then need more work, not less.
Generated code is in dictionary-passing style with an error monad everywhere.
Each phase 1 theorem would need a lemma that connects the generated code to the readable model first.

## Effect on the trust base

A translator removes one assumption: "the hand-written Lean and TLA+ models match the Daml source".
The phase 1 fidelity reviews found weak spots in this assumption, so it is a real gain.
It also removes trust in the Daml compiler's desugaring, because it reads the compiler output.

A translator adds two new assumptions:

- The translator itself is correct.
- The Lean semantics of Daml-LF (builtins, value order, authorization) match the Canton engine.

These assumptions stay the same with or without a translator: crypto, Canton authorization and the runtime, package vetting.

## Cheaper alternative (recommended, not built)

Most authority-flow risk is in the shape of each choice, not in text or arithmetic.
A small extractor (about 1 day) can read the pretty-printed Daml-LF and list these for each choice:

- the signatories;
- the controllers;
- each `create`, `fetch`, `exercise` and interface call, with its target template and choice.

A check script then compares this table with the choice tables in the TLA+ model and in the Part B Lean model.
A mismatch fails the check.
This removes most of the transliteration risk for Parts A and B at about 10% of the translator cost.

## Files

- `lf_reachable_inventory.py`: reachability and construct inventory over `dpm damlc inspect` output.
- `inventory.txt`: script output for core `f92ff1fff` and NTT `9095d12a`.
- Build outputs and DALF dumps stay in the session scratchpad. They are not part of this directory.
