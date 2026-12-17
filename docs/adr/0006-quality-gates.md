# 6. Quality gates before features

- **Status:** accepted
- **Date:** 2026-08-30
- **Amended:** 2026-12-17, presentation coverage raised to 100% once the
  golden suite covered every screen

## Context

Quality gates introduced into an existing codebase arrive with a backlog of
violations. The response is always the same: a baseline file, a list of
exclusions, a threshold set to whatever today's number happens to be. The gate
then encodes the current state rather than the intended one, and it never
recovers, because raising it is somebody's whole afternoon.

A gate added on day zero has nothing to grandfather.

## Decision

The harness lands before the first feature, at its intended strictness, with no
baseline file and no grandfathered exclusions. Thresholds live in
`quality_gates.yaml` and `architecture.yaml` as reviewable data, never as flags
buried in a workflow file.

Lowering a threshold is a diff a reviewer can object to.

### The gates

| Gate | Threshold | Why this number |
| --- | --- | --- |
| Format | zero deviation | Not a matter of opinion; also what keeps the import scanner honest. |
| Analysis | zero infos, strict casts/inference/raw types | An analyzer that cannot prove a type should refuse it. |
| Architecture | zero violations | See ADR-0002. |
| Coverage | 100% domain and application | Pure logic with no I/O has no excuse. |
| Coverage | 100% infrastructure | Every adapter line is reached through real behaviour: the store is opened on an in-memory or temporary database, and platform lookups are pointed at a temporary folder. |
| Coverage | 100% presentation | The widget and screenshot suites reach every screen from a fresh start, so an untested line is a missing scenario. |
| Mutation | 100% MSI on domain | See below. |
| Dependency freshness | no direct dependency behind latest | "Use latest versions" decays the day it is written; as a gate it does not. |

### On mutation testing

Coverage says a line ran. It does not say anything would have noticed if the
line were wrong — a suite that executes every line and asserts nothing scores
100%. Mutation testing changes the code underneath the tests and asks whether
they complain. A surviving mutant is a line the suite covers but does not
verify.

Scoped to `domain` because it is pure Dart with no I/O, so every surviving
mutant there is a real gap in the specification rather than an artefact of an
untestable boundary. Running it over adapters produces noise, and noise is how
a gate becomes something people skip.

### On the gate self-check

`tool/verify_gates.sh` injects a deliberate violation of each rule and asserts
the gate rejects it. An exclusion glob that accidentally matches the whole tree,
a threshold read from a key that does not exist, an analyzer option that never
took effect — each produces a green build and a false sense of safety. A gate
nobody has watched fail is a gate nobody knows works.

## Consequences

- The first pull request is entirely infrastructure and delivers no user value.
- The mutation gate is declared but not yet implemented, and fails on purpose
  until it is. A red check is honest; a green no-op is not.
- Some gates will prove annoying. The response is to argue the threshold in a
  diff, never to add a silent exclusion.
