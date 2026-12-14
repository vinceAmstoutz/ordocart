# 4. Compiled container, locator confined to the composition root

- **Status:** superseded by [ADR-0008](0008-manual-composition-root.md)
- **Date:** 2026-08-30

## Context

Wiring has to be explicit enough to test and centralised enough not to be
retyped in every widget. Symfony solves this with a container compiled at build
time and autowired by type — services declare collaborators in their
constructors and never touch the container themselves; only the kernel does.

The Dart equivalent, `get_it`, is a service locator. Used naively it is the
opposite of the above: dependencies are pulled from a global registry, so a
class's real requirements are invisible in its signature, tests must populate a
global registry before constructing anything, and the D in SOLID is gone.

## Decision

`injectable` generates the container at build time, autowiring by constructor
type — the same model as Symfony's compiled container, with a build failure when
something cannot be wired. `get_it` is its runtime.

Referencing `getIt` anywhere outside the composition root is a build failure,
enforced by the `symbolBoundaries` rule in `architecture.yaml`. Everything else
receives its collaborators through its constructor and can be instantiated in a
test with no container at all.

## Alternatives rejected

- **Manual constructor injection, no library.** Genuinely simpler and the
  strictest option: no codegen, no locator, nothing to enforce. Rejected because
  the composition root becomes a large hand-maintained file, and the annotation
  model was the explicit preference. Still the right answer for a smaller app.
- **`get_it` without the guardrail.** Same wiring, but the boundary would be a
  convention. Conventions are broken quietly.
- **Riverpod as DI.** See ADR-0003.

## Consequences

- A `build_runner` step, and generated output excluded from analysis, coverage
  and mutation.
- Registering a fake in a test means overriding at the composition root or —
  preferably — not using the container at all and passing the fake to the
  constructor.
