# Contributing

## The TDD protocol

This is not advisory. A pull request whose history does not show this rhythm
will be sent back regardless of whether the final state passes CI.

**One behaviour at a time.** Not one class, not one file, not one "feature" —
one observable behaviour, the smallest one you can name in a sentence.

### The cycle

1. **Red.** Write the test for that single behaviour. Nothing else.
2. **Prove it is red.** Run it. Read the failure message. If it fails for the
   wrong reason — a compile error you did not intend, a typo, a missing import —
   that is not a red test, that is a broken test. Fix it until the test fails
   *because the behaviour is absent*, and for no other reason.
3. **Green.** Write the least code that makes it pass. Not the code you know you
   will need next. The least code that makes *this* test pass.
4. **Refactor.** Now, while the test is green, make it right. Both sides —
   production code and test code. This step is not optional and not "later".
5. **Commit.** One cycle, one commit. Then start the next behaviour.

### Why "prove it is red" is a separate step

A test that has never failed has never been tested. Until you have watched it
fail for the intended reason, you do not know it is connected to the behaviour
it claims to describe — you only know it is currently passing, which a test
asserting `true == true` also manages.

### Committing the cycle

Each commit is one complete cycle: the test and the code that satisfies it,
refactored. The commit message describes the *behaviour*, not the mechanics:

```
feat(domain): reject a shopping item with a blank label
```

not `add validation` and not `wip`.

Do not commit a red test on its own. The history should be green at every
commit, so that `git bisect` means something and every commit is a safe
rollback point.

## Tests that do not rot

A test is a specification, and a specification that has to change every time an
implementation detail moves is not specifying anything useful.

- **Assert on behaviour, never on structure.** Test what a use case *decides*,
  not which collaborators it happened to call. A mock verifying that a private
  method ran is a test of today's implementation.
- **Prefer real collaborators to mocks.** Repository tests run against a real
  in-memory database. A mock that returns what you told it to return proves
  your test harness works, not your code.
- **Mock only what you own and cannot run** — the clock, the device microphone,
  the network. Never mock a value object.
- **One reason to fail.** If a test can fail for two different reasons, it is
  two tests wearing a trenchcoat.
- **The test name is the specification.** `throws when the label is blank`, not
  `test label validation 2`.

## Quality gates

Every gate below blocks a merge. None of them is advisory, and none has a
`continue-on-error`. Run the whole set locally before pushing:

```sh
make verify
```

| Gate | Command | Threshold |
| --- | --- | --- |
| Formatting | `melos run format:check` | Zero deviation |
| Static analysis | `melos run analyze` | Zero infos, warnings or errors |
| Architecture | `melos run architecture` | Zero violations of `architecture.yaml` |
| Tests + coverage | `melos run test:coverage` | See `tool/check_coverage.dart` |
| Mutation | `melos run mutation` | 100% MSI on `packages/domain`, `packages/application` and `packages/infrastructure` |
| Dependency freshness | `melos run deps:check` | No direct dependency behind latest |

### On the mutation gate

Coverage tells you a line was executed. It does not tell you that anything
would have noticed if that line were wrong. Mutation testing changes the code
underneath your tests and asks whether they complain; a surviving mutant is a
line your suite covers but does not actually verify.

The gate covers `packages/domain`, `packages/application` and
`packages/infrastructure` at 100% MSI: below the UI, every surviving mutant is a
genuine gap in the tests rather than an artefact of an untestable boundary.
Infrastructure runs its suite with `flutter test` (the `command` of its entry in
`quality_gates.yaml`), against an in-memory database, and generated code
(`*.g.dart`) is never mutated.

A pull request mutates only the `lib/` files it changes
(`dart run tool/run_mutation.dart --since origin/main` does the same locally;
add `--list` to see which files). A file is still mutated whole, so its every
line must stay verified. Each push to `main` mutates everything, which also
catches a test removed without touching the code it verified.

## Commits

[Conventional Commits](https://www.conventionalcommits.org/). Enforced on every
commit and on the pull request title by CI.

```
<type>(<scope>): <description>
```

Types: `feat`, `fix`, `refactor`, `test`, `docs`, `build`, `ci`, `chore`,
`perf`, `style`, `revert`.

Scopes: `domain`, `application`, `infrastructure`, `mobile`, `arch`, `deps`,
`l10n`, `repo`. A `ci` commit names the area its pipeline change serves:
`ci(mobile)` for the app builds, `ci(deps)` for dependency tooling,
`ci(repo)` for repository-wide checks.

The description is lower case, imperative, and has no trailing period.

Commits must be **signed and verified**. Configure signing once:

```sh
git config --global commit.gpgsign true
git config --global user.signingkey <your-key>
```

## Architecture decisions

Anything that would be expensive to reverse gets an ADR in `docs/adr/`. Write it
*before* the code, and link it from the pull request. If you cannot articulate
the alternatives you rejected, the decision is not ready to be made.
