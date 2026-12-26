# atto-source.ocaml

> **AI agent instructions (organization-wide):** Before working on code, issues, or pull requests, read and follow the [organization `AGENTS.md`](https://github.com/atto-lang/.github/blob/main/AGENTS.md) and this repository's [`AGENTS.md`](AGENTS.md).

AttoLang OCaml semantic reference compiler.

## Design role

**Rigorous semantic analysis.** An independently written frontend (parser, name resolution, types, ownership, effects, typestate, invocation contracts) whose diagnostics and Atto MIR are compared against the Rust and Java frontends. Disagreement is a spec bug or a compiler bug, and either way it is found before users find it.

- **Implementation language:** OCaml 5
- **Toolkit:** **dune**, **Menhir** (LR grammar with explained conflicts), **sedlex** (Unicode lexing), algebraic data types/GADTs for typed HIR and MIR, **Why3** and **Z3** for proof obligations, LLVM bindings or textual QBE/LLVM emission for native code. Reconcile with the existing OCaml-inspired spec proposals (`proposals/ocaml-*`).
- **Driver binary:** `attoc-ocaml`

```text
Atto source -> sedlex/Menhir CST -> typed HIR (ADTs) -> ownership/effect/typestate checks -> Atto MIR -> (Why3/Z3 obligations) -> LLVM or QBE text -> native
```

This compiler is one of several independent `atto-source.*` implementations. Its value is that it is built on a **different toolkit** from the existing Java, Rust, LLVM, .NET, Cranelift, WASM and Forge compilers, so disagreements between implementations expose specification gaps and compiler bugs. See [`docs/architecture.md`](docs/architecture.md).

## Shared contracts (non-negotiable)

- **One language.** [atto-spec](https://github.com/atto-lang/atto-spec) defines observable semantics. Selecting this compiler must not change ownership, actor isolation, effects, suspension, failure or numeric behaviour. Unsupported constructs are **rejected with a diagnostic** (`ATTO-E-CAPABILITY-UNSUPPORTED` / `ATTO-E-BACKEND-*`), never emulated with weaker semantics.
- **Full AOT, zero guest GC.** The implementation language of this compiler may have its own runtime or GC; that runs only at compile time. Compiled guests link no tracing GC, interpreter or JIT in sealed AOT profiles.
- **Actors and continuations.** Actor-native execution, isolated actor heaps, stackless continuations, single-threaded and multithreaded parity, and the common native C ABI with the OresVM runtime root are required before any guest-execution claim.
- **Portable sources.** Core, alloc and std APIs come from [atto-common-source](https://github.com/atto-lang/atto-common-source); target constraints from [atto-target-profiles](https://github.com/atto-lang/atto-target-profiles). Do not fork them here.
- **Evidence.** Positive and negative guest results go to [atto-platform-conformance](https://github.com/atto-lang/atto-platform-conformance) and [atto-compilers-parity-testing](https://github.com/atto-lang/atto-compilers-parity-testing) as `passed`, `failed`, `unsupported` or `not executed`, with exact head, toolchain, target and nonzero executed steps. Host-only, parser-only and zero-step CI are NOT_EXECUTED.
- **Tooling.** Diagnostics follow [portable compiler diagnostics](https://github.com/atto-lang/atto-spec/blob/main/language/compiler-diagnostics-v1.md) and the structured `--diagnostics-v1/v2` transport. Editor support goes through the semantic provider interface proposed in [atto-spec#1062](https://github.com/atto-lang/atto-spec/pull/1062), not a second parser.
- **Naming.** Callables are `snake_case`, types `UpperCamelCase`. Source files use `.atto`.

## Current status

**Scaffold only.** The `attoc-ocaml` stub prints its version and **refuses every compilation request** with exit code 2 and an `ATTO-E-CAPABILITY-UNSUPPORTED` message on stderr, so nothing can mistake it for a working compiler. Built and smoke-tested locally on macOS on 2026-12-25 with OCaml 5.5.2 + dune 3.25.0; CI runs the same build and smoke test on Ubuntu (`.github/workflows/ci.yml`).

Capability state lives in [`atto-capabilities.json`](atto-capabilities.json): every feature is `not_executed`, certification `NOT_CERTIFIED`.

## Build and smoke test

```sh
dune build && ./tests/smoke.sh _build/default/bin/main.exe
```

## Roadmap (intent, not feature support)

- M0 scaffold and fail-closed stub (this PR).
- M1 Menhir grammar for the chapter 01/16 declaration and expression subset; emit `atto-compiler-diagnostics-v1` for syntax errors; fixture parity with atto-source.rs.
- M2 name resolution and types for scalar subset; `ATTO-E-TYPE-MISMATCH`, `ATTO-E-NAME-UNRESOLVED` parity.
- M3 ownership and borrow checking (`take!`, `copy!`, `copy!!`, `share!`, `borrow!`) with `ATTO-E-OWNERSHIP-MOVED` parity; export Atto MIR.
- M4 Why3/Z3 discharge of `requires`/`ensures` obligations; native emission.
