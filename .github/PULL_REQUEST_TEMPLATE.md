## What changes

<!-- One or two sentences. What behaviour is different after this? -->

## Why

<!-- The problem, not the solution. Link the issue or the ADR. -->

## TDD trail

<!--
Each commit should be one red-green-refactor cycle. Point at the commits and
name the behaviour each one added.
-->

- [ ] Every behaviour was specified by a test that was observed failing first
- [ ] Each commit is one complete cycle and is green on its own
- [ ] Tests assert behaviour, not structure

## Gates

- [ ] `make verify` passes locally
- [ ] Coverage thresholds met without lowering any of them
- [ ] No new entry in `_allowedToLag`, or the entry states its reason and issue
- [ ] `architecture.yaml` unchanged, or the change is justified above

## Decisions

- [ ] Anything expensive to reverse has an ADR in `docs/adr/`
