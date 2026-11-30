# scry

**Offline-First Adaptive Learning Platform, Prerequisite Knowledge Graph & Misconception Engine**

*Diagnose root gaps. Quantify Knowledge Debt. Adapt every intervention.*

`scry` is a cross-platform learning application built with **Flutter** and **Dart** that shifts studying from passive flashcard repetition to **evidence-driven conceptual diagnosis**. Instead of treating missed questions as isolated failures, `scry` maps imported study materials into a **Prerequisite Directed Acyclic Graph (DAG)**, tracks unresolved foundational weaknesses as **Knowledge Debt**, and renders targeted, source-grounded interventions using Flutter's **Generative UI (`genui` / A2UI)** architecture.

---

## Core Architecture & Differentiators

1. **Prerequisite Concept DAG & Knowledge Debt Model:**
   Extracts core concepts and dependency edges (`prerequisite -> dependent`) from source documents. When assessment evidence shows repeated struggle on a downstream topic (e.g., *recursive backtracking*), `scry` traverses upstream dependencies to isolate foundational **Knowledge Debt** (e.g., *stack frames* or *base-case termination*) and prioritizes prerequisite remediation first.
2. **Evidence-Backed Misconception Hypotheses:**
   Captures structured error patterns, student reasoning traces, and confidence calibration alongside binary correctness—treating suspected misconceptions as weighted hypotheses updated as new assessment evidence arrives.
3. **Bounded Generative UI Interventions (`genui` / A2UI):**
   Rather than dumping walls of chat text, the AI tutor streams declarative UI payloads bound to a tightly scoped catalog of custom Flutter diagnostic widgets (interactive concept-gap drills, trace steppers, and source-comparison cards).
4. **Source-Grounded Citation Provenance:**
   Every generated prompt, diagnostic probe, and remediation card retains exact document and passage span references so learners can verify explanations directly against their original notes or textbooks.
5. **Local-First Reactive SQLite Engine:**
   Built on local SQLite persistence (`drift`) with reactive streams and an offline operation queue—delivering instant reads, full offline study sessions, and conflict-safe background sync when connectivity returns.

---

## System Pipeline

```text
  [ Imported Notes / PDFs / Markdown ]
                   │
                   ▼
  ┌─────────────────────────────────────────────────────┐
  │        Document Parser & Concept Extractor          │
  │  - Passage Chunking + Exact Source Span Indexing    │
  │  - Prerequisite DAG Construction (Nodes & Edges)    │
  └────────────────────────┬────────────────────────────┘
                           │
                           ▼
  ┌─────────────────────────────────────────────────────┐
  │       Local SQLite Store (Offline-First Drift)      │
  │  - Concept Mastery States & Knowledge Debt Scores   │
  │  - Misconception Hypotheses & Assessment Evidence   │
  └────────────────────────┬────────────────────────────┘
                           │
                           ▼
  ┌─────────────────────────────────────────────────────┐
  │     Adaptive Intervention & GenUI Surface Layer     │
  │  - Prerequisite Priority Scheduler                  │
  │  - Catalog-Constrained A2UI Diagnostic Widgets      │
  └─────────────────────────────────────────────────────┘
```

---

## Repository Structure

```text
scry/
├── lib/
│   ├── core/               # Domain models, error types, and deterministic DAG algorithms
│   ├── data/               # Drift SQLite schema, migrations, repositories, and sync queue
│   ├── ai/                 # Concept extraction, misconception analyzer, and A2UI adapter
│   ├── features/
│   │   ├── library/        # Document ingestion and source-passage reader
│   │   ├── graph/          # Interactive prerequisite DAG and Knowledge Debt visualizer
│   │   ├── assessment/     # Diagnostic quizzes, reasoning capture, and GenUI surfaces
│   │   └── analytics/      # Calibration, retention, and mastery progression views
│   └── main.dart
├── test/
│   ├── core/               # Unit tests for DAG cycle checks and Knowledge Debt propagation
│   ├── data/               # In-memory SQLite migration and offline queue tests
│   └── widget/             # Widget and GenUI catalog schema validation tests
└── pubspec.yaml
```

---

## Local Development Setup

### Prerequisites
* **Flutter SDK 3.24+** & **Dart 3.5+**
* **SQLite3** (bundled via `sqlite3_flutter_libs` for mobile/desktop targets)

### 1. Clone & Install Dependencies
```bash
git clone [https://github.com/yourusername/scry.git](https://github.com/yourusername/scry.git)
cd scry
flutter pub get
```

### 2. Generate Database & Serialization Code
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Run Tests & Launch App
```bash
# Run unit, database, and widget test suites
flutter test

# Launch on connected device or desktop target
flutter run
```

---

## Author & License

* **Frendzo Charles Pelagio** — Architecture & Implementation
* **License** — Refer to the repository's `LICENSE` file for terms and conditions.
