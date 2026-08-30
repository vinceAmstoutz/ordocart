# 2. Enforce layer boundaries with workspace packages

- **Status:** accepted
- **Date:** 2026-08-30

## Context

Clean architecture is a claim about which direction dependencies point. In a
single-package Flutter project the claim is unenforceable: every file can import
every other file, and the only thing keeping `domain/` free of widget code is
that nobody has been in a hurry yet. Folder names are documentation, and
documentation does not fail a build.

A rule that is not mechanically enforced is a rule that will be broken under
deadline pressure, by a well-meaning person, in a way nobody notices for months.

## Decision

Each layer is a separate package in a native Dart pub workspace:

| Package | May depend on |
| --- | --- |
| `domain` | nothing |
| `application` | `domain` |
| `infrastructure` | `domain`, `application` |
| `mobile` | all of the above |

`domain` and `application` do not declare Flutter as a dependency. A widget
import there does not fail a review — it fails to compile.

A second, overlapping mechanism catches what pub cannot: `architecture.yaml`
declares forbidden imports per layer and symbol-level boundaries, and
`architecture_guard` enforces it on every build. The overlap is intentional;
the compile error is stronger but narrower, the ruleset is weaker but broader.

## Alternatives rejected

- **Single package with folder conventions.** Zero enforcement. Rejected as
  equivalent to no boundary at all.
- **Single package with an import lint.** Real enforcement, but it depends on a
  third-party lint package staying compatible with each analyzer release, and a
  lint can be suppressed inline. A missing pubspec dependency cannot.
- **Classic Melos bootstrapping without pub workspaces.** Superseded: Dart 3.6+
  resolves workspaces natively into one lockfile, which removes an entire class
  of "works on my machine" version skew. Melos is kept purely as a script
  runner.

## Consequences

- More pubspec files, and a new layer means a new package.
- One shared `pubspec.lock`, so two packages cannot silently disagree on a
  version.
- Domain tests run under `dart test` with no Flutter harness, which is what
  makes the mutation gate in ADR-0006 affordable.
