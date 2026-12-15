# 1. Record architecture decisions

- **Status:** accepted
- **Date:** 2026-08-30

## Context

Decisions that are expensive to reverse — a persistence engine, a layering
scheme, the identity of the application in a store — get made once, quickly, and
then defended for years by people who were not there. Without a record, the
reasoning is lost and the decision gets relitigated every time someone new
disagrees with it, or worse, silently eroded because nobody knows it was a
decision at all.

## Decision

Every decision that would be expensive to reverse is recorded here as a short
document, numbered sequentially, written *before* the code that depends on it.

Each records what forced the decision, what was chosen, what was rejected and
why, and what the choice costs. An ADR that lists no rejected alternative is not
a decision; it is a preference, and it does not need a document.

Superseded ADRs are marked superseded and left in place. The history of what was
believed is part of the record.

## Consequences

- Pull requests making structural changes link the ADR that authorises them.
- Reversing a decision means writing the ADR that supersedes it, which forces
  the reversal to be argued rather than merely committed.
- Some overhead on decisions that turn out not to matter. Accepted: the cost of
  a document nobody rereads is far below the cost of an undocumented constraint.
