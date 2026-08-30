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

## Status

Not yet implemented. This is the first test-driven deliverable of the project,
and it will be built one behaviour at a time under the protocol in
[CONTRIBUTING.md](../../CONTRIBUTING.md). Until then `melos run architecture`
fails, which is the correct signal.

The behaviours to specify, in order:

- [ ] an import directive is extracted from a source line
- [ ] a commented-out import is not extracted
- [ ] a layer is resolved from a file path
- [ ] a forbidden import in a layer is reported as a violation
- [ ] an allowed import in the same layer is not reported
- [ ] a dependency edge absent from `mayDependOn` is reported
- [ ] a restricted symbol outside its allowed paths is reported
- [ ] a restricted symbol inside its allowed paths is not reported
- [ ] excluded patterns are skipped
- [ ] the exit code is non-zero when any violation is reported

## A deliberate assumption

Import extraction is line-anchored rather than AST-based, so the guard has no
dependency on `analyzer` and its release cadence. This is sound only because
`dart format` runs as a gate *before* this one, guaranteeing one canonical
directive per line. If the format gate is ever removed or reordered, this
assumption breaks and the guard must move to a real parser.
