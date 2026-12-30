# Hosted archive session preview

This optional compiler entry emits QBE SSA for Linux x86-64.
The ordinary scaffold executable stays disabled. The trusted host links
the C++17 checker from atto-source.llvm at build time. It accepts the
straight-line archive-session-v1 subset with one connection and one live
statement. No general source compilation or actor execution is provided.

From the repository root, use an absolute path to the LLVM checkout.

```sh
set -e
OBJ="$PWD/session.o"
c++ -std=c++17 -DATTO_SESSION_LIBRARY -I"$LLVM/src/main/cpp" \
  -c "$LLVM/native-deps/session-check.cpp" -o "$OBJ"
ocamlopt -o driver native-deps/check.c native-deps/session.ml "$OBJ" -cclib -lstdc++
./driver --native-session-v1 regular archive_store session_blocking "$DIGEST" "$SOURCE"
```

SOURCE must be an absolute .atto path and DIGEST the approved lowercase
SHA-256 of the installed image. The checker's authority ends at compilation.
The linked C launcher separately checks the grant and invokes the package
manager. Keep compiler tools, paths and permissions under host control.
Never distribute this profile to tenant VMs. Set ATTO_SESSION_OCAML
to this checkout in atto-platform-conformance/native-session-v1 to test
the generated program against the SQLite worker.
