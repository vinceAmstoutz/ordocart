# 7. Test-driven development, one behaviour per cycle

- **Status:** accepted
- **Date:** 2026-08-30

## Context

"We do TDD" usually describes writing tests in the same pull request as the
code. That produces tests shaped by the implementation that already exists:
they cover what the code does rather than specify what it should do, and they
break whenever an internal detail moves, because that is what they were written
against.

## Decision

The cycle in CONTRIBUTING.md is binding: red, *observed* red, green, refactor,
commit — one behaviour at a time.

The step that matters most is observing the failure. A test that has never
failed has never been tested; until it has failed for the intended reason, it is
not known to be connected to the behaviour it claims to describe. A test
asserting `true == true` also passes.

One cycle, one commit. History stays green at every commit, so `git bisect`
means something and every commit is a safe rollback point.

## Alternatives rejected

- **Tests written after the implementation.** Produces structure-shaped tests
  and provides no design pressure at the moment design decisions are made.
- **Test-after with a coverage gate.** Coverage is satisfiable without
  assertions. See ADR-0006.

## Consequences

- Slower per feature, and visibly so. The compensation is a suite that can be
  trusted enough to refactor behind.
- Not machine-checkable. No CI job can tell whether the failure was observed;
  this one is enforced by review of the commit history, which is why the history
  must show one cycle per commit.
