# architecture_guard

Enforces the layering rules declared in [`architecture.yaml`](../../architecture.yaml).
The Deptrac equivalent for this workspace.

## What it checks

1. **Declared dependency edges.** Each layer's pubspec may only depend on the
   layers listed under `mayDependOn`. A dependency pub allows but the ruleset
   does not is a violation.
2. **Forbidden imports.** Import URIs that must not appear inside a layer even
   when the package is a legitimate transitive dependency — `package:flutter/`
   inside `domain`, for instance.
3. **Symbol boundaries.** Identifiers restricted to specific files, such as
   `getIt` outside the composition root (see
   [ADR-0004](../../docs/adr/0004-dependency-injection.md)).

## Usage

From the workspace root:

```sh
dart run architecture_guard:verify   # or: melos run architecture
```

Each violation is printed as `path:line  rule`, and the exit code is non-zero
when there is at least one. `tool/verify_gates.sh` proves the gate rejects a
forbidden import and a stray `getIt`.

Files inside hidden directories (`.dart_tool/` and the like) are never scanned,
and anything matching `excludedPatterns` is skipped.

## A deliberate assumption

Import extraction is line-anchored rather than AST-based, so the guard has no
dependency on `analyzer` and its release cadence. This is sound only because
`dart format` runs as a gate *before* this one, guaranteeing one canonical
directive per line. If the format gate is ever removed or reordered, this
assumption breaks and the guard must move to a real parser.
