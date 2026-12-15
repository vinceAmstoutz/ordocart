# 3. Bloc for state management

- **Status:** accepted
- **Date:** 2026-08-30

## Context

The application layer needs to expose state to the UI in a way that is testable
without a widget tree, and that produces tests readable as specifications rather
than as a record of which methods happened to be called.

## Decision

`bloc` in the application layer, `flutter_bloc` in the presentation layer only.

The `bloc` runtime is framework-free, so state machines live in the pure-Dart
`application` package and are tested with `dart test`. Only the widget bindings
need Flutter, and they stay in `apps/mobile`.

Tests use `bloc_test`, which asserts the exact sequence of emitted states for a
given event. That sequence is the specification.

## Alternatives rejected

- **Riverpod.** Meaningfully less boilerplate, compile-safe providers, and it
  would collapse state and DI into one mechanism. Rejected because its tests
  naturally assert final state rather than transitions, which specifies less;
  and because merging state with DI works against ADR-0004's separation. A
  reasonable project could choose differently.
- **setState / InheritedWidget.** Untestable without a widget tree.

## Consequences

- An event class and a state class per interaction. Accepted as the price of
  the transitions being assertable.
- State classes need value equality, or `bloc_test` compares identities and
  every assertion fails for the wrong reason.
- Asserting *every* intermediate state makes tests brittle. Assert the states
  that carry meaning; a loading flag flickering is not a specification.
