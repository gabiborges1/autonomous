# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Building and running

Open the project in Xcode and run on an iOS simulator (iOS 17+ required):

```bash
cd Autonomous
open Autonomous.xcodeproj
# Then ⌘R in Xcode to build and run
```

Build from the command line (after `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`):

```bash
xcodebuild -project Autonomous/Autonomous.xcodeproj \
           -scheme Autonomous \
           -destination 'platform=iOS Simulator,name=iPhone 15' \
           build
```

There are no automated tests yet. There is no linter configured.

## Git workflow

**Always branch before making changes** — never commit directly to `main`.

```bash
git checkout -b feature/<name>   # new feature
git checkout -b fix/<name>       # bug fix
git checkout -b docs/<name>      # documentation
```

Commit with semantic prefixes: `feat:`, `fix:`, `chore:`, `docs:`. Open a PR and merge via GitHub — do not push directly to main.

When Xcode is open, `UserInterfaceState.xcuserstate` is always modified. Stash it before switching branches:

```bash
git stash && git checkout <branch> && git stash pop
```

## Architecture

**SwiftUI + SwiftData, no external dependencies.**

Entry point: `AutonomousApp.swift` sets up the `ModelContainer` for all four models and presents `SplashView`, which transitions to `MainTabView` after the opening animation.

### Data layer — SwiftData `@Model` classes

All models live in `Autonomous/Autonomous/Models/`.

| Model | Key fields | Notes |
|---|---|---|
| `Car` | `brand`, `model`, `year`, `currentMileage`, `dailyKmAverage`, `imageData` | Owns the three other models via `@Relationship(deleteRule: .cascade)` |
| `MaintenanceItem` | `intervalKm`, `intervalDays`, `lastDoneKm?`, `lastDoneDate?`, `isActive` | `wearPercent(currentMileage:)` returns 0–100; wear = max of km-based and day-based progress |
| `MaintenanceRecord` | `itemName`, `date`, `mileage`, `isSystemEvent` | Append-only log; system events (registration, welcome) have `isSystemEvent = true` |
| `Appointment` | `itemName`, `scheduledDate`, `status` | Status values: `"pendente"`, `"concluido"`, `"cancelado"` |

`Car.overallHealthPercent` averages the wear of all active `MaintenanceItem`s and returns `100 - avgWear`. `Car.defaultMaintenanceItems()` returns the six standard items inserted when a car is registered.

When a `MaintenanceItem` has `nil` for both `lastDoneKm` and `lastDoneDate`, its wear is 0% — this is the initial state before the user logs a past service.

### UI layer — SwiftUI views

Navigation root is `MainTabView` (5 tabs, car tab selected by default at index 2):

| Tab index | View | Role |
|---|---|---|
| 0 | `PreventiveControlView` | Toggle maintenance items on/off; toggling ON opens `LogPastServiceView` to capture last service date + km |
| 1 | `AppointmentsView` | Appointment list (empty state + FAB) |
| 2 | `HomeView` | Dashboard — car photo, health card, mileage card |
| 3 | `MarketplaceView` | Stub |
| 4 | `HistoryView` | Date-grouped timeline of all `MaintenanceRecord`s |

`HomeView` hosts two navigation destinations: `VehicleHealthView` (tapping the health card) and sheets for `AddVehicleView`, `UpdateMileageView`, and `AddSymptomView`.

### Design system — `DesignSystem.swift`

All colors (`Color.appBackground`, `Color.healthGreen`, etc.), font tokens (`Font.appTitle`, `Font.appNumber`, etc.), button styles (`OutlinedButtonStyle`, `PrimaryButtonStyle`), and shared components (`ProgressBarView`, `AutonomousLogoMark`, `LogoView`) are defined here. **Always use these tokens** — never hardcode colors or font sizes in views.

`AutonomousLogoMark` renders the brand Λ symbol using Georgia-Bold with a dark `Rectangle` overlay that recreates the horizontal cut in the logo. The `size` parameter scales everything proportionally.

iOS-only modifiers (`toolbarBackground`, `navigationBarTitleDisplayMode`, `toolbarColorScheme`) must be wrapped in `#if os(iOS)` because the project compiles for macOS as well.

### Adding new files to Xcode

Swift files created outside Xcode must be manually added to the project target:
1. Right-click the target folder in the Project Navigator → **Add Files to "Autonomous"**
2. Confirm **Add to targets: Autonomous** is checked
3. If a file appears twice in **Build Phases → Compile Sources**, remove the duplicate with the `–` button

## Language

All UI strings are in **Portuguese (Brazilian)**. Code, comments, and commit messages are in English.
