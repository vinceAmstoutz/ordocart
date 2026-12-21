# OrdoCart

[![Coverage](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2FvinceAmstoutz%2Fordocart%2Fbadges%2Fcoverage.json)](https://github.com/vinceAmstoutz/ordocart/actions/workflows/ci.yaml?query=branch%3Amain)
[![Mutation score](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2FvinceAmstoutz%2Fordocart%2Fbadges%2Fmutation.json)](https://github.com/vinceAmstoutz/ordocart/actions/workflows/ci.yaml?query=branch%3Amain)
[![Version](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2FvinceAmstoutz%2Fordocart%2Fmain%2Fapps%2Fmobile%2Fpubspec.yaml&query=%24.version&label=version)](apps/mobile/pubspec.yaml)

A shopping list you fill by talking to it, and walk in the order the shop is
actually laid out. Android, built with Flutter.

> **Status: first release candidate.** Every feature below works end to end
> on the device's own storage and the phone's speech recognition service. The
> app asks for the microphone and nothing else, not even internet access. It
> prefers recognition on the device; where the phone doesn't offer it, the
> system recogniser may use its provider's servers (see the
> [privacy policy](docs/privacy/en.md)).

## What it does

**Fill the list**

- **Speak items onto the list.** Tap the microphone and say "two kilos of
  potatoes and milk": each item lands on the open list, with its quantity. When
  no list is open, one is created and named after the month, in the app's
  language and kept short for the title bar, e.g. "Dec 2026" or "déc. 2026".
  A brand said after its product stays on its line,
  and a product typed with a letter missing is still recognised.
- **Say what to cross off.** "Remove milk" deletes it, "got the milk" ticks it
  into the basket and "untick the milk" puts it back, in each of the four
  languages.
- **Start from anywhere.** A launcher shortcut and a quick settings tile start
  dictation without opening the app first; text shared from another app, or
  selected and sent to OrdoCart, is put on the list.
- **Suggestions.** What past trips held is offered again, most bought first, so
  a weekly shop is a few taps.
- **Notes.** Jot a note on an item ("the organic one").

**In the aisle**

- **Three things to do with an item.** Tick it into the basket, delete it (it
  was a mistake), or flag it as not in the shop today. Finishing the trip
  carries the flagged items to a fresh list. Deleting an item and finishing a
  trip can both be undone.
- **Walk the shop in order.** Map each of your shops: it starts with the usual
  aisles (frozen, dairy, bakery...). Remove the ones it lacks, add aisles of
  its own, drag them into the order you walk them; every shop keeps its own
  setup, and can be renamed, duplicated or deleted. Common products, and
  well-known brands such as Nutella or Ariel, go straight to their usual aisle,
  so a new list is already in walking order; drag an item onto another aisle
  once and the shop remembers where it lives next time.
- **Easy to use while walking.** The screen stays on while you shop, item
  lines are dense enough to fit more of the list, and the layout holds at the
  largest font size.
- **Home screen widget.** The open list on the home screen, where each item can
  be ticked off without opening the app.
- **Read out what is left.** Ask "what is left?" and the phone reads the
  remaining items aloud; share them as text if someone else is shopping.
- **Accessible.** A screen reader can tick, delete and carry over items.

**Between trips**

- **Past lists.** Browse finished trips and shop one again.
- **Four languages, five voices.** French, English, Spanish and German, from
  static translation files (`apps/mobile/lib/l10n`). The microphone listens in
  fr_FR, en_GB, en_US, es_ES or de_DE. The device locale is preselected at
  first launch (another English region falls back to en_US); Settings changes
  it, for the screens and for what the microphone understands.
- **Yours to move.** Export lists and shops to a file and import them on another
  phone. Android's own backup to your Google account covers them if you turn it
  on. Nothing else leaves the device: see the privacy policy in
  [English](docs/privacy/en.md), [French](docs/privacy/fr.md),
  [Spanish](docs/privacy/es.md) or [German](docs/privacy/de.md).

## Architecture

Four layers, each a separate package. The dependency direction is enforced by
the workspace itself: `domain` does not declare Flutter as a dependency, so a
widget import inside it is a compile error, not a review comment.

```
apps/mobile          presentation + composition root
   ├──────────────►  packages/infrastructure   adapters: storage, speech, platform
   ├──────────────►  packages/application      use cases, state, ports
   └──────────────►  packages/domain           entities, value objects, parsing
                          ▲
   packages/infrastructure ┘   (implements the ports, depends on nothing above)
```

What pub cannot catch — a forbidden third-party import inside an allowed
package, or service-locator access outside the composition root — is caught by
[`architecture.yaml`](architecture.yaml), enforced on every build by
`packages/architecture_guard`. It is the Deptrac equivalent for this workspace.

| Decision | ADR |
| --- | --- |
| Package-per-layer boundaries | [0002](docs/adr/0002-layer-boundaries.md) |
| Bloc for state | [0003](docs/adr/0003-state-management.md) |
| Hand-written composition root, no locator | [0008](docs/adr/0008-manual-composition-root.md) |
| Drift for persistence | [0005](docs/adr/0005-persistence.md) |
| The gates and their thresholds | [0006](docs/adr/0006-quality-gates.md) |
| Test-first protocol | [0007](docs/adr/0007-tdd-protocol.md) |

## Getting started

Everything runs in a pinned container, so no local Flutter install is needed and
a green run here means the same as a green run in CI.

```sh
make build        # build the toolchain image
make verify       # every gate, in CI order
make test         # the inner loop
make gates        # prove each gate rejects a deliberate violation
make help         # everything else
```

Working without Docker requires Flutter 3.50.3 and Melos 8.11.0 on the host,
then `melos bootstrap && melos run verify`.

## Quality gates

Every one of these blocks a merge. None is advisory.

| Gate | Threshold |
| --- | --- |
| Formatting | zero deviation from `dart format` |
| Static analysis | zero infos, warnings or errors, with strict casts, inference and raw types |
| Architecture | zero violations of `architecture.yaml` |
| Coverage | 100% in every package |
| Mutation | 100% MSI on the domain, application and infrastructure |
| Dependency freshness | no direct dependency behind its latest release |
| Gate self-check | each gate is proven to reject a deliberate violation |

That last one is the unusual one. A gate nobody has watched fail is a gate
nobody knows works — a mis-scoped exclusion glob or a threshold read from a
missing key produces a green build and a false sense of safety.
[`tool/verify_gates.sh`](tool/verify_gates.sh) injects a real violation of each
rule and asserts the gate rejects it.

The release build is held to promises too, checked on the bundle that ships
rather than on the source: no internet permission, Drift database included in
Android's backup, a signed release, an app under its size budget, and no
placeholder application identifier.

## How work happens here

Test first, one behaviour at a time, and the red is observed before the code is
written. The protocol, and the reasoning behind it, is in
[CONTRIBUTING.md](CONTRIBUTING.md). It is enforced by review, not by CI, because
no tool can tell whether you watched your test fail.

## Data credits

The product catalogue that files products under their usual aisle is
generated from the [Open Food Facts](https://world.openfoodfacts.org)
taxonomies, © Open Food Facts contributors, available under the
[Open Database License](https://opendatacommons.org/licenses/odbl/1-0/).
Regenerate it with `dart run tool/generate_product_catalogue.dart` after moving
the commit pinned in `tool/product_aisles.yaml`. The brands listed there are
our own curated list, added on top of the taxonomies.
