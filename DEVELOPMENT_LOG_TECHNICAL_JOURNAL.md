# NurseryConnect Keyworker App
## Development Log + Technical Journal

This document is a comprehensive record of the implementation completed so far for the NurseryConnect SwiftUI MVP (Keyworker-focused).

It summarizes:
- what has been built,
- how the project evolved in development order,
- key technical decisions and trade-offs,
- testing coverage,
- and current improvement areas.

---

## 1) Product Scope Implemented

The app currently supports the core day-to-day workflows for a nursery keyworker:

- Child management and profile-focused context
- Child daily diary tracking
- Diary entry creation using type-specific forms
- Incident reporting with a multi-step workflow
- Body map marker capture for incident injury location
- Incident draft management and submission flow
- Parent notification state tracking
- Local-first persistence using SwiftData
- Seeded demo data for fast walkthrough/testing

---

## 2) Architecture and Project Structure

### Overall architecture

The app follows an MVVM-style structure with SwiftUI + SwiftData:

- `Models/`: persistence entities and supporting enums
- `ViewModels/`: state orchestration, filtering, validation, write logic
- `Views/`: screens and reusable UI components
- `Services/`: data seeding and app bootstrap helpers
- `Utilities/`: constants, formatting, display mappings, extensions

### App composition

`NurseryConnectApp` is the root entry point and configures:

- SwiftData schema (`Child`, `DiaryEntry`, `IncidentReport`, `BodyMapMarker`)
- Persistent `ModelContainer`
- startup seeding via `SeedDataService.seedIfNeeded(...)`

`RootTabView` provides the primary shell:

- tab-based navigation between Children and Incidents
- shared `ChildListViewModel` + `IncidentViewModel` as environment objects
- lifecycle refresh on scene activation
- regulatory stale-draft warning banner and incident draft badge

---

## 3) Development Flow (Phase-by-Phase)

The implementation progressed in a realistic feature-first sequence.

### Phase A: Foundation and setup

- Initialized Xcode project and app target/test target scaffolding
- Added base asset catalogs (app icon/accent) and semantic colors
- Added utility layer:
  - layout constants
  - date/string helpers
  - color parsing/extensions
  - reusable card styling

### Phase B: Domain models and enums

- Implemented `Child`, `DiaryEntry`, `IncidentReport`, `BodyMapMarker`
- Added diary, meal, mood, nappy, EYFS, incident category/status, body side enums
- Added accessor/helper extensions to convert raw persisted values to typed values
- Added display mapping utility for UI-friendly enum titles/descriptions

### Phase C: Data bootstrap and app shell

- Added `SeedDataService` with realistic sample data for children/diary/incidents
- Added launch argument support to skip seeding during tests
- Built root tab shell and model context binding for view models

### Phase D: Children and diary feature set

- Added child list screen with avatars and empty state
- Added reusable diary presentation components (section headers, cards, icons)
- Implemented child diary timeline flow
- Implemented `DiaryViewModel`:
  - fetch by day and child
  - validation handoff
  - persistence of typed diary payloads
- Added diary draft and validation types
- Implemented diary entry modal + dynamic form by entry type

### Phase E: Incident feature set

- Added incident list with filtering + status badge UI
- Added incident detail screen with action-oriented summary display
- Added body map interaction and marker draft state
- Built 4-step incident wizard:
  - child/category/location
  - narrative + immediate action + witnesses
  - body map markers
  - review + submit/draft actions
- Implemented `IncidentViewModel` with:
  - list refresh + filters (`all`, `today`, `pendingReview`)
  - draft badge count and stale draft regulatory banner logic
  - wizard state management and edit-from-draft flow
  - save-as-draft vs submit-for-review persistence intent
  - parent notification status transition
  - plain-text incident export summary

### Phase F: Validation, quality, and polish

- Tightened diary validation and submission edge handling
- Tightened incident edit/update flow behavior
- Added UI assistance components:
  - timestamp compliance info helper
  - form step indicator
  - allergy warning banner
- Added test suites for key non-UI logic
- Added final cleanup and open-fixes tracker document

---

## 4) Key Technical Decisions and Rationale

### Decision: SwiftData for local persistence

Why:
- fits MVP/local-first requirements well
- simple model definitions with direct SwiftUI integration
- no network dependency for assignment demonstration

Outcome:
- fast local iteration
- straightforward object graph for incidents and body markers
- simple preview/testing setup with in-memory containers

### Decision: Keep child + incident as top-level tabs

Why:
- maps directly to keyworker daily tasks
- minimizes navigation depth for frequent actions

Outcome:
- fast switching between routine diary updates and incident handling
- clean mental model for user journey

### Decision: Incident flow as wizard (multi-step)

Why:
- incident capture has many fields and must preserve context
- step progression reduces cognitive load and missed fields

Outcome:
- clearer completion path
- easier validation checkpoints
- better support for draft resumption/editing

### Decision: Regulatory cues embedded in UI

Why:
- compliance requirements are central to nursery workflows
- users benefit from contextual reminders instead of hidden docs

Outcome:
- stale draft banner in tab shell
- review-step notice for same-day parent notification expectations
- timestamp compliance helper

### Decision: Seed realistic sample data on first launch

Why:
- enables immediate walkthrough without manual setup
- improves test/demo repeatability

Outcome:
- deterministic child IDs
- preloaded diary examples and a sample incident
- launch argument to skip seed in test contexts

### Decision: Encapsulate write paths in view models

Why:
- keeps persistence and business logic reusable
- simplifies SwiftUI views to focus on rendering/binding

Outcome:
- `DiaryViewModel` and `IncidentViewModel` own fetch/save/update paths
- standardized validation and save-result behavior for forms

---

## 5) Feature Inventory (Current State)

### Child management

- Child listing with profile visuals and room/allergy context
- No-photo consent data integrated in model layer
- Seeded multi-child dataset for realistic usage

### Diary management

- Child-specific daily timeline
- Entry type coverage includes:
  - activity
  - meal
  - drink
  - sleep
  - nappy
  - milestone
  - mood/wellbeing context
- Dynamic entry form adapts fields based on selected type
- Validation pipeline prevents invalid/partial saves

### Incident reporting

- Incident list and detail screens
- Pending-state filtering and list segmentation
- Draft save and manager-review submission paths
- Draft editing/resume capability
- Body map marker capture with note support
- Parent notified status transition
- Exportable text summary

### Shared UX components

- status badges
- cards/section headers
- empty states
- step indicator
- allergy warning
- timestamp guidance info

---

## 6) Quality and Testing Work Completed

### Automated test coverage added

- `DiaryViewModelTests`
- `IncidentViewModelTests`
- `SeedDataServiceTests`
- `NurseryConnectUITests` (smoke launch coverage)

### Quality improvements already applied

- strengthened diary submission/validation edge behavior
- refined incident wizard update/edit flow
- improved UI messaging for compliance-sensitive workflows

---

## 7) Known Technical Debt / Follow-up Items

Open follow-ups have been captured and tracked in `TODO_FIXES.md`. Main themes:

- increase MVVM separation in larger views
- split oversized files into smaller focused units
- remove duplicate imports / minor cleanup
- expand tests for additional behavior edges
- validate deployment and test configuration consistency

This is intentional backlog work rather than blocking defects.

---

## 8) Current System Characteristics

### Strengths

- Clear feature coverage for MVP assignment scope
- Strong domain alignment (nursery workflow + compliance cues)
- Local persistence and deterministic seed strategy
- Reusable component layer for consistent UI
- Practical view model-driven write operations

### Constraints

- Some views still carry workflow logic that should move deeper into view models
- A few files are large and should be decomposed for maintainability
- UI automation depth can be expanded beyond smoke coverage

---

## 9) What This Journal Represents

This project reflects a complete MVP progression from app setup through models, screens, persistence, workflow logic, validation, testing, and final polish passes.

It is implementation-complete for the keyworker-focused assignment scope, with a clear and trackable next-step backlog for architecture tightening and additional quality hardening.
