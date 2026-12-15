# 8. A hand-written composition root

- **Status:** accepted, supersedes [ADR-0004](0004-dependency-injection.md)
- **Date:** 2026-12-14

## Context

ADR-0004 chose `injectable` to generate a `get_it` container. When the
presentation layer was built, the newest `injectable_generator` (3.1.4)
required `build ^4`, while the newest `build_runner` (2.17.1), which Drift's
generator also runs on, requires `build 5`. The workspace resolves one lockfile,
so keeping `injectable` meant holding `build_runner` and `drift_dev` back, which
the dependency freshness gate exists to prevent.

## Decision

No container. `apps/mobile/lib/bootstrap/composition_root.dart` builds the
adapters and the cubits by hand and hands them to the widget tree. Every class
still receives its collaborators through its constructor.

`getIt` stays in `architecture.yaml` with no allowed path: a service locator
anywhere is now a build failure.

## Consequences

- No code generation for wiring, and nothing to keep in step with the
  generator's release cadence.
- The composition root grows with the app. At this size it is a few dozen lines;
  if it stops being readable, revisit this decision rather than adding a locator.
