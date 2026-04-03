# NurseryConnect - To-Do Fixes

Purpose: Small action list to close assignment compliance gaps found in the project audit.

## High Priority (Do First)

- [x] **Set iOS deployment target to 17.0**
  - Update `NurseryConnect.xcodeproj/project.pbxproj` target settings.
  - Done when app and test targets both build for iOS 17 simulator/device.

- [x] **Fix UI test launch argument usage**
  - Replace `LaunchArguments.skipSampleSeed` in UI tests with a local string constant (`"-skipSampleSeed"`) or expose a shared test-safe constant.
  - Done when `NurseryConnectUITests` compiles and all tests run.

- [x] **Enforce stricter MVVM separation**
  - Move business/workflow logic out of:
    - `Views/Incidents/NewIncidentReportView.swift`
    - `Views/Children/AddDiaryEntryDynamicForm.swift`
  - Keep Views focused on rendering + bindings only.
  - Done when validation/step-gating/rule logic lives in ViewModels or helpers.

## Medium Priority

- [x] **Reduce oversized files (~200 line rule)**
  - Split:
    - `ViewModels/IncidentViewModel.swift`
    - `Views/Incidents/NewIncidentReportView.swift`
    - `Views/Children/AddDiaryEntryDynamicForm.swift`
    - `Views/Incidents/IncidentDetailView.swift`
    - `Views/Children/ChildDiaryView.swift`
  - Done when each file is close to assignment size guideline.

- [x] **Complete doc-comment requirement**
  - Add missing `///` comments for private methods/functions where absent.
  - Done when all types + methods meet assignment comment standard.

## Low Priority (Cleanup)

- [x] **Remove duplicate imports**
  - Clean repeated `import SwiftData` occurrences in several view files.
  - Done when files have unique, minimal imports.

## Testing Follow-Ups

- [x] **Strengthen seed data assertions**
  - Verify exact seeded child names and expected diary/incident counts.

- [x] **Add coverage for missing areas**
  - `ChildListViewModel` behavior.
  - Incident detail actions (`Parent Notified`, export summary).
  - Regulatory UI signals (no-photo badge, GDPR note, stale draft banner).

## Definition of Done

- [ ] Project builds cleanly on Xcode 16+ with iOS 17 target.
- [ ] Unit tests and UI tests pass.
- [ ] Assignment checklist has no remaining "partial/missing" items.
