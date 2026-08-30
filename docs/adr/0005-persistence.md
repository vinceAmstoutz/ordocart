# 5. Drift for local persistence

- **Status:** accepted
- **Date:** 2026-08-30

## Context

The data is relational: lists own items, items belong to shop sections, sections
are ordered per shop, and a remembered product-to-section mapping accumulates
across trips. It is queried by relationships and sorted by a user-defined order.

It also has to migrate. A shopping list is data a person accumulates; losing it
to a schema change is a bug they will not forgive, and there is no server-side
copy to restore from.

## Decision

Drift, with the repository interfaces declared in `domain` and implemented in
`infrastructure`. The domain never sees a Drift type.

Repository tests run against `NativeDatabase.memory()` — a real SQLite engine,
not a mock. A mocked repository returning what the test told it to return
verifies the mock; only a real engine verifies the query.

Migrations are versioned, and Drift's generated schema fixtures let each
migration be asserted in a test rather than discovered in production.

## Alternatives rejected

- **Isar.** Faster to model and no SQL. Rejected on maintenance risk: its
  release cadence has been unreliable, which is disqualifying for a project that
  gates on dependency freshness. Migration guarantees are also weaker.
- **Hive.** Key-value. The ordering and relational queries here would be
  hand-rolled on top of it.
- **sqflite with hand-written mappers.** No codegen and total control, at the
  cost of raw SQL strings with no compile-time checking and hand-rolled
  migrations. More surface to test for control this project does not need.

## Consequences

- A `build_runner` step.
- Every schema change needs a migration and a migration test. This is the point.
- Swapping engine later means rewriting one package, because the domain depends
  on the interface. ADR-0002 makes that a compile-checked claim.
