# brierly

**An offline study app that finds the prerequisite behind a mistake.**

brierly turns your own Markdown notes into a map of concepts and their prerequisites. Every answer you give updates
how likely you are to know each concept (Bayesian Knowledge Tracing). When you miss a question, brierly traces the gap
back through the map: "this miss is 60% recursion itself and 24% stack frames underneath it". It then sends you to
the weakest prerequisite you are ready for, with the passage from your notes that explains it. It also tracks
whether your confidence means what it says.

Built with Flutter and Dart, for macOS, iOS, Android and the web.

```
your Markdown notes ─▶ passages by heading (exact character offsets) ─▶ concepts you link into a map
                                                                            │  prerequisite → dependent
answer + "how sure?" ─▶ Bayesian Knowledge Tracing ─▶ P(known) per concept ─┤
                                                                            ▼
                    knowledge debt: own gap + prerequisites' debt, weighted and discounted
                         │                                   │
                         ▼                                   ▼
          "why did I miss this?" (attribution)     what to practise next (ready prerequisites first)
                                                                            │
                         practice cards from a closed catalog, each citing a passage of your notes
```

**Status.** The app shell, the four screens, the data model, the sample material and the tests are complete. The
study logic is being written by hand as a learning project: the prerequisite map, knowledge tracing, knowledge debt,
calibration, the passage splitter, the card parser, the scheduler, and persistence with the Drift ORM (the `drift`
Dart package). Until each exists, the app shows bundled sample values, labelled "Sample", and names the missing piece.
Calibration shows only your own numbers, never a sample.

| Part | State |
|---|---|
| Screens, navigation, sample material, data model, tests, CI | complete |
| Prerequisite map: cycle check, order, depths (`lib/core/concept_dag.dart`) | in progress |
| Bayesian Knowledge Tracing (`lib/core/bkt.dart`) | in progress |
| Knowledge debt and attribution (`lib/core/debt.dart`) | in progress |
| Calibration: Brier score, reliability (`lib/core/calibration.dart`) | in progress |
| Passages by heading (`lib/core/passages.dart`) | in progress |
| Practice-card catalog parser (`lib/core/intervention.dart`) | in progress |
| Scheduler (`lib/core/scheduler.dart`) | in progress |
| Suggested prerequisites from note order (`lib/core/suggest.dart`) | in progress |
| Persistence with the Drift ORM (`lib/data/persistence.dart`) | planned |

## The rules

| Rule | What it means |
|---|---|
| Your map | You draw the prerequisite edges. brierly suggests some from the order of your notes (a section usually builds on the one before it), and a model may propose more; every suggestion waits for you to accept or dismiss it. A loop is refused and named. |
| Your material | Every practice card cites a passage of a document you imported, by exact character offsets. A card that does not is refused. |
| Ready first | The next concept is the one with the most debt among those whose prerequisites you already mostly know. |
| Honest numbers | Sample values are labelled; calibration is yours or empty. |
| A closed catalog | A model may only ask for one of four cards (prerequisite comparison, worked-trace stepper, confidence probe, citation check), as validated JSON. Anything else is refused, and brierly falls back to a card it builds itself, so it works with no network and no model. |

## Quick start

```bash
flutter pub get
flutter test             # core tests skip themselves until their piece exists, and say which
flutter analyze
flutter run -d chrome    # in the browser, no Xcode needed
flutter run -d macos     # needs full Xcode; or -d ios / -d android
```

## Screens

| Screen | Shows |
|---|---|
| Notes | Your documents, cut into passages by heading, with their character offsets; import Markdown. |
| Map | Concepts top to bottom by prerequisite depth, foundations first, filled by how well you know them, with an amber bar for the debt beneath them. The concept to practise next is named and ringed, with a button to practise it. Tap any one to see where its weakness comes from, practise it straight away, or add prerequisites; accept or dismiss edges suggested by the order of your notes. |
| Practice | The next question, chosen where the debt is; how sure you are; after answering, the right answer marked with a check and a wrong pick with a cross, what to repair first and the passage from your notes. Keys 1 to 4 choose and Enter answers. |
| Calibration | Your Brier score and how often you were right at each level of confidence; until that is computed, a labelled example of the chart. |

On a phone the screens are tabs along the bottom; from 720 points wide they become divider tabs down the side of a ruled page.

## Layout

| Path | Holds |
|---|---|
| `lib/core/` | pure Dart, no Flutter: `model.dart`, `concept_dag.dart`, `bkt.dart`, `debt.dart`, `calibration.dart`, `passages.dart`, `intervention.dart`, `scheduler.dart`, `stub.dart` |
| `lib/data/` | `study_store.dart` (state, derived values), `persistence.dart` (the Drift ORM layer to come) |
| `lib/features/` | the four screens, theme, shell |
| `lib/sample/sample.dart` | bundled material: two notes on recursion, six concepts, practice items, 40 attempts |
| `test/core/`, `test/widget/` | core contract tests (skipped until built) and widget tests |

## Author & License

* **Frendzo Charles Pelagio** — Architecture & Implementation
* **License** — Refer to the repository's `LICENSE` file for terms and conditions.
