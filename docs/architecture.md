# atto-source.ocaml architecture

Status: **scaffold** (2026-12-25). Nothing here is implemented beyond the fail-closed stub.

## Pipeline

```text
Atto source -> sedlex/Menhir CST -> typed HIR (ADTs) -> ownership/effect/typestate checks -> Atto MIR -> (Why3/Z3 obligations) -> LLVM or QBE text -> native
```

## What is shared, what is unique

| Layer | Source |
|---|---|
| Grammar and semantics | atto-spec (normative) |
| Portable core/alloc/std `.atto` | atto-common-source |
| Target profiles and capability limits | atto-target-profiles |
| Runtime root, scheduler, actor heaps (C ABI) | OresVM / ores-scheduler, consumed through the common native C ABI |
| Intermediate representation | A versioned Atto MIR interchange; until one is ratified, consume the typed linked IR contract (`atto-spec/language/typed-linked-ir-v1.md`) and record the exact schema version |
| **Unique to this repository** | **dune**, **Menhir** (LR grammar with explained conflicts), **sedlex** (Unicode lexing), algebraic data types/GADTs for typed HIR and MIR, **Why3** and **Z3** for proof obligations, LLVM bindings or textual QBE/LLVM emission for native code. Reconcile with the existing OCaml-inspired spec proposals (`proposals/ocaml-*`). |

The long-term goal is that frontends and backends combine through the MIR interchange (for example an OCaml frontend with a GCC backend), so this repository should keep its frontend and backend halves separable.

## Milestones

0. M0 scaffold and fail-closed stub (this PR).
1. M1 Menhir grammar for the chapter 01/16 declaration and expression subset; emit `atto-compiler-diagnostics-v1` for syntax errors; fixture parity with atto-source.rs.
2. M2 name resolution and types for scalar subset; `ATTO-E-TYPE-MISMATCH`, `ATTO-E-NAME-UNRESOLVED` parity.
3. M3 ownership and borrow checking (`take!`, `copy!`, `copy!!`, `share!`, `borrow!`) with `ATTO-E-OWNERSHIP-MOVED` parity; export Atto MIR.
4. M4 Why3/Z3 discharge of `requires`/`ensures` obligations; native emission.

## Risks and constraints

- The OCaml GC runs inside the compiler only; generated guests remain zero-GC.
- Menhir conflict resolution must match the normative grammar, not paper over ambiguities (S-42, S-45).

## Evidence rules

Each milestone is complete only with executed positive and negative fixtures recorded in atto-platform-conformance (exact head, toolchain, target, executed steps). Golden-file or host-only tests are useful but are not guest-execution evidence.
