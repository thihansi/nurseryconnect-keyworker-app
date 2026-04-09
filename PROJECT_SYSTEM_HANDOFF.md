# NurseryConnect Keyworker App - Full System Handoff

Purpose: This document is a complete implementation snapshot of what has been built so far, so another assistant/model (e.g. Claude) can suggest system-wide improvements without re-discovering the codebase.

---

## 1) Project Scope and Product Intent

- **App name:** NurseryConnect - Keyworker
- **Platform:** iOS (SwiftUI + SwiftData)
- **Operating mode:** local-first MVP (no backend/networking)
- **Assumed user:** authenticated keyworker (no login screen)
- **Core modules implemented:**
  - Daily Diary and Activity Monitoring
  - Incident Reporting
  - Supporting Profile tab

The app has evolved from a standard form-based UI to a more stylized "premium glass" visual direction in key screens (especially `MyChildrenListView` and `RootTabView`), while preserving the assignment-driven business flows.

---

## 2) Architecture and Code Organization

### App entry and dependency setup

- `NurseryConnect/NurseryConnectApp.swift`
  - Builds SwiftData schema with `Child`, `DiaryEntry`, `IncidentReport`, `BodyMapMarker`
  - Injects `.modelContainer(...)` at root
  - Runs `SeedDataService.seedIfNeeded(...)` on startup

### Folder responsibilities

- `NurseryConnect/Models`: SwiftData entities + enums + raw-value accessors
- `NurseryConnect/ViewModels`: state and business logic
- `NurseryConnect/Views`:
  - `Children`: children dashboard + diary flows
  - `Incidents`: list, wizard, detail, body map
  - `Components`: shared UI components
- `NurseryConnect/Services`: seeding and service-layer operations
- `NurseryConnect/Utilities`: constants, formatting, color helpers, clipboard, style extensions
- `NurseryConnect/Assets.xcassets`: semantic colors + icon assets

### MVVM status

- Business logic was moved from view layers into view models/helpers during refactors:
  - Incident wizard navigation/validation moved into `IncidentViewModel+Wizard.swift`
  - Incident persistence moved into `IncidentViewModel+Persistence.swift`
  - Diary presentation helpers moved into `DiaryEntryDraft+Presentation.swift`

---

## 3) Navigation and App Structure

## Root shell

- `NurseryConnect/Views/RootTabView.swift`
  - Custom floating glass tab bar (`FloatingTabBar`)
  - 3 tabs:
    - `My Children`
    - `Incidents`
    - `Profile`
  - Injects shared `ChildListViewModel` and `IncidentViewModel` as environment objects
  - Refresh logic on app foreground (`scenePhase == .active`)
  - Incident draft badge count shown on incident tab icon

## Main routes

- My Children route:
  - `RootTabView` -> `MyChildrenListView` -> `ChildDiaryView`
  - Quick log sheet from `MyChildrenListView` -> `AddDiaryEntryView`
- Incident route:
  - `RootTabView` -> `IncidentListView` -> `NewIncidentReportView`
  - `IncidentListView` -> `IncidentDetailView`
  - `IncidentDetailView` (draft) -> resume `NewIncidentReportView`
- Profile route:
  - `RootTabView` -> inline `ProfileView`

---

## 4) Data Model and Persistence

## Persistent entities

- `Child` (`Models/Child.swift`)
  - id, fullName, preferredName, dateOfBirth, roomName, profileColorHex
  - allergies `[String]`, dietaryNotes, hasPhotographyConsent

- `DiaryEntry` (`Models/DiaryEntry.swift`)
  - Core: id, childId, timestamp, entryTypeRaw, details
  - Optional type payload:
    - eyfsAreaRaw, moodRatingRaw
    - mealSlotRaw, mealConsumptionRaw, fluidIntakeMl, drinkTypeRaw
    - sleepStart, sleepEnd
    - nappyTypeRaw
    - milestoneNextSteps

- `IncidentReport` (`Models/IncidentReport.swift`)
  - id, childId, childName (denormalized), keyworkerName, reportedAt
  - incidentCategoryRaw, incidentLocation, incidentDescription
  - immediateActionTaken, witnesses
  - statusRaw, parentNotifiedAt
  - relationship to `BodyMapMarker` with cascade delete

- `BodyMapMarker` (`Models/BodyMapMarker.swift`)
  - id, xPosition, yPosition, sideRaw, note, incidentReport link

## Typed accessors

- `DiaryEntry+Accessors.swift` and `IncidentReport+Accessors.swift` convert raw values to enum-backed computed properties used by UI/view models.

## Persistence behavior

- SwiftData storage, no remote sync.
- All create/update flows call `modelContext.save()` and handle failure paths gracefully.

---

## 5) Seed Data Behavior

- `Services/SeedDataService.swift`
  - Runs once unless `UserDefaultsKeys.hasSeededNurseryConnectData` is true
  - Skippable in tests using launch arg `-skipSampleSeed`
  - Seeds:
    - **20 children**
    - **2 diary entries** for one sample child (`diarySampleChildId`)
    - **1 incident report** for another sample child (`incidentSampleChildId`)
  - Seed incident starts at `submittedForReview`

Notes:
- This is now richer than the original 3-child brief and supports a denser roster UI.

---

## 6) Page-by-Page UI and Logic Details

## A) My Children Dashboard

- File: `Views/Children/MyChildrenListView.swift`
- Visual style:
  - Animated gradient/orb background
  - Glass hero card with keyworker summary
  - Premium filter chips
  - Floating gradient quick-log FAB
- Shown information:
  - Keyworker name and current date
  - Last updated status
  - Attendance ratio (`checkedInCount / assignedCount`)
  - Search field
  - Filters: all, checked-in, allergy, absent today
  - Child cards (through `ChildCardView`) sorted by attendance then name
  - Stale incident warning banner
  - GDPR minimisation footer
- Interaction logic:
  - Pull-to-refresh triggers child refresh
  - Row tap pushes diary route with segment selection
  - Swipe actions:
    - Quick Log
    - View Profile segment directly
  - Restores list scroll position after returning from diary
- Compliance signals:
  - stale incident banner routes to incidents tab
  - GDPR minimisation text in footer

## B) Child Diary Screen

- File: `Views/Children/ChildDiaryView.swift`
- Split into subviews:
  - `ChildDiaryHeaderView`
  - `ChildTodayDiarySectionView`
  - `ChildProfileSectionView`
- Shown information:
  - Child identity, room, DOB
  - allergy banner (if allergies exist)
  - no-photography-consent indicator (if false)
  - segmented switch: today diary vs profile
  - today timeline entries
  - profile info cards
- Logic:
  - binds `DiaryViewModel` to `ModelContext`
  - fetches entries for current day
  - opens `AddDiaryEntryView` sheet
  - refreshes on sheet dismissal

## C) Add Diary Entry Flow

- Files:
  - `Views/Children/AddDiaryEntryView.swift`
  - `Views/Children/AddDiaryEntryDynamicForm.swift`
  - `Views/Children/Diary*FieldsView.swift` (per entry type)
  - `ViewModels/DiaryViewModel.swift`
  - `ViewModels/DiaryEntryValidation.swift`
  - `Utilities/DiaryEntryDraft+Presentation.swift`

### Form shell behavior

- Locked "Logged at" timestamp (not editable)
- Entry type picker resets draft to type-safe defaults
- Save action:
  1. Run validation
  2. If valid, persist via view model
  3. Dismiss on success

### Type-specific rules and fields

- **Activity**
  - Fields: description + EYFS area
  - Validation: both required

- **Sleep**
  - Fields: start time, end time
  - Live derived label: `Duration: Xh Ym`
  - Validation: both times required, end > start
  - Save logic writes details as `Slept Xh Ym`

- **Meal**
  - Fields:
    - meal slot
    - consumption amount
    - fluid intake in ml (stepper, 0...1000 by 10)
    - drink type
    - meal notes/details text
  - Validation:
    - slot required
    - consumption required
    - drink type required
    - fluid cannot be negative
  - Allergy conflict heuristic:
    - compares details text against allergy keywords via `String+Extensions`
    - shows inline warning if conflict detected

- **Nappy**
  - Fields: nappy type, notes
  - Validation: nappy type required
  - Save details use nappy notes text

- **Wellbeing**
  - Fields: mood rating + observation text
  - Validation: both required

- **Milestone**
  - Fields: EYFS area + milestone description + next steps
  - Validation: all required

- **Arrival / Departure**
  - Field: handover notes
  - Validation: required

### Timestamp and compliance behavior

- Timestamp always generated at save (`Date()` in `DiaryViewModel.addEntry`)
- User cannot override diary timestamps

## D) Incident List Screen

- File: `Views/Incidents/IncidentListView.swift`
- Shown information:
  - segmented filter: all / today / pending review
  - CTA: report new incident
  - incident cards (`IncidentCard`) with category/status metadata
  - empty state when no rows
- Logic:
  - uses `IncidentViewModel.filteredIncidents()`
  - refreshes incident cache on appear

## E) Incident Wizard (New/Edit Draft)

- Files:
  - `Views/Incidents/NewIncidentReportView.swift`
  - `Views/Incidents/IncidentWizardStepOneView.swift`
  - `IncidentWizardStepTwoView.swift`
  - `IncidentWizardStepThreeView.swift`
  - `IncidentWizardStepFourView.swift`
  - `ViewModels/IncidentViewModel+Wizard.swift`
  - `ViewModels/IncidentViewModel+Persistence.swift`

### Step 1 - child/category/location/time

- Child picker from assigned children
- Category picker
- Location field
- Read-only reported-at timestamp + compliance info
- Next button enabled only when child + category + location are present

### Step 2 - details and witnesses

- Incident description text editor
- Immediate action text editor
- Dynamic witness row list (add row supported)

### Step 3 - body map

- Front/back silhouette toggle
- Tap/drag places normalized markers
- Marker notes editable
- Clear-all markers action

### Step 4 - review and submit

- Read-only summary of all entered content
- Regulatory EYFS same-day parent-notification notice
- Submit for manager review
- Save as draft

### Submission and persistence logic

- `attemptSubmit()`:
  - validates required fields (child/category/location/description/immediate action)
  - if valid -> persists as `submittedForReview`
- Save draft:
  - requires child + category
  - persists as `draft`
- Edit draft:
  - loads draft state including marker note/index hydration
  - save updates existing record and replaces markers

## F) Incident Detail Screen

- File: `Views/Incidents/IncidentDetailView.swift`
- Subviews:
  - `IncidentStatusTimelineView`
  - `IncidentBodyMapSectionView`
- Shown information:
  - all incident core fields
  - status timeline
  - body map marker visualization + notes
  - timestamp compliance info
- Actions:
  - Continue editing draft (for draft status)
  - Parent Notified (for submitted status only):
    - sets `parentNotifiedAt = Date()`
    - transitions status to `.parentNotified`
  - Export text summary:
    - generated in `IncidentViewModel+Export`
    - copied to clipboard via `ClipboardService`

## G) Profile Screen

- Inline in `RootTabView.swift` as `ProfileView`
- Shows:
  - keyworker name
  - role/assignment statements
  - glass card styling consistent with app theme

---

## 7) Reusable Components

Major reusable UI pieces:

- `ChildAvatarView`
- `AllergyWarningBanner`
- `StatusBadgeView`
- `DiaryEntryTypeIcon`
- `SectionHeaderView`
- `InfoCardView`
- `FormStepIndicator`
- `EmptyStateView`
- `LoadingStateView`
- `DiaryEntryCard`
- `IncidentCard`
- `TimestampComplianceInfoButton`
- `GlassSegmentedControl`
- `BodyMapView` + `BodySilhouetteShape`
- Card styles in `Utilities/View+CardStyle.swift`

---

## 8) Color System and Visual Tokens

The project currently uses a **hybrid color system**:

1. **Semantic asset colors** (via `Color.primaryTeal`, `Color.softBackground`, etc.)
2. **Inline hex tokens** (extensive in premium/glass screens)

### Semantic colors used directly in code

- `primaryTeal`
- `softBackground`
- `cardBackground`
- `alertRed`
- `warningAmber`
- `successGreen`
- `textPrimary`
- `textSecondary`
- `textTertiary`

### Frequent inline hex colors

- Lavender/purple family: `#A898FF`, `#C9BFFF`, `#8B6EFF`
- Pink/blossom family: `#FF8AC6`, `#FFB3DC`
- Sky/mint accents: `#6DD0FF`, `#5EFFC0`
- Warm accents: `#FFD740`, `#FF8880`, `#FFA06E`
- Neutral text tones: `#252A5A`, `#6B74A8`, `#9BA3C8`
- Canvas tones: `#EEF0FF`, `#F3F4FF`, `#EDE8F8`

### Typography pattern

- Predominantly SF/system fonts, often rounded:
  - `.system(..., design: .rounded)` for headers/chips/tab labels
  - `.headline`, `.subheadline`, `.caption` for hierarchy
  - monospaced digits for time/count displays

---

## 9) Compliance and Safety Signals Implemented

- Allergy warning banners on relevant child views/forms
- No-photography-consent indicator in child diary header
- Timestamp compliance button in diary + incident flows
- Incident regulatory notice in wizard review step
- GDPR minimisation footer in My Children dashboard
- Stale draft warning (older than 1 hour) using `LayoutConstants.draftIncidentStaleHours`

---

## 10) Testing Coverage (Current)

### Unit tests

- `ChildListViewModelTests`
  - sorting
  - today entry counts
  - checked-in derived state from latest arrival/departure
  - latest entry resolution
  - recompute after external insert

- `DiaryViewModelTests`
  - add entry + fetch
  - validation blocks invalid data

- `IncidentViewModelTests`
  - required field validation
  - submit path
  - draft path
  - stale draft detection
  - parent notified transition
  - export summary content

- `SeedDataServiceTests`
  - no duplication on second seed
  - seed contract assertions (counts + key names + statuses)

### UI tests

- Child list -> diary -> add entry -> verify entry appears
- Create incident through 4-step wizard -> verify list
- Empty state behavior when seeding skipped
- Profile tab existence

---

## 11) Important Logic Decisions and Constraints

- All data is persisted locally in SwiftData; no networking.
- Incident child name is denormalized (`childName`) to keep display stable.
- Body map points are normalized coordinates, resilient to view size changes.
- Wizard state is view-model driven, not view-owned.
- Draft incidents are explicitly tracked and surfaced by stale warning logic.
- Export is plain text for portability across clipboard/email/notes.

---

## 12) Useful "What to Improve System-Wide" Targets for Claude

If you pass this doc to Claude for improvements, likely high-value areas are:

- Consolidate color/token usage (asset semantic colors vs hardcoded hex).
- Strengthen architectural consistency where premium UI logic still lives inside large views.
- Add missing path to transition incidents to `acknowledged`.
- Expand accessibility audits (voiceover order, dynamic type stress, contrast checks).
- Add more test coverage around:
  - allergy keyword conflict edge cases
  - body map precision/order behavior
  - cross-screen consistency after editing/deleting records
- Introduce a design system layer for repeated glass-card primitives and typography scales.

---

## 13) File Index for Fast Orientation

- App shell: `NurseryConnect/NurseryConnectApp.swift`
- Root nav/tab: `NurseryConnect/Views/RootTabView.swift`
- Children dashboard: `NurseryConnect/Views/Children/MyChildrenListView.swift`
- Child diary flow: `NurseryConnect/Views/Children/ChildDiaryView.swift`, `AddDiaryEntryView.swift`
- Diary logic: `NurseryConnect/ViewModels/DiaryViewModel.swift`, `DiaryEntryValidation.swift`
- Incidents list: `NurseryConnect/Views/Incidents/IncidentListView.swift`
- Incident wizard: `NurseryConnect/Views/Incidents/NewIncidentReportView.swift`, `IncidentWizardStep*.swift`
- Incident detail: `NurseryConnect/Views/Incidents/IncidentDetailView.swift`
- Incident logic: `NurseryConnect/ViewModels/IncidentViewModel*.swift`
- Seed service: `NurseryConnect/Services/SeedDataService.swift`
- Shared constants: `NurseryConnect/Utilities/Constants.swift`
- Tests: `NurseryConnectTests/*`, `NurseryConnectUITests/NurseryConnectUITests.swift`

