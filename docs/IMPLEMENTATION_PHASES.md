# Implementation Phases

## Overview

The implementation is divided into 10 phases, each building on the previous. Each phase produces a working (if incomplete) app that can be tested.

---

## Phase 1: Foundation (Core App Shell)

**Goal:** Create a macOS app that lives in the menu bar with a separate window.

### Tasks

1. **Create Xcode Project**
   - New macOS App project
   - SwiftUI lifecycle
   - Bundle identifier: `com.yourusername.moment`

2. **Configure Info.plist**
   - Set `LSUIElement = true` (hide from dock)
   - Set minimum macOS version to 14.0
   - Add Accessibility usage description

3. **Implement AppDelegate**
   - Set `NSApp.setActivationPolicy(.accessory)`
   - Override `applicationShouldTerminateWhenLastWindowClosed` → return `false`

4. **Create StatusBarManager**
   - Initialize `NSStatusItem` with variable length
   - Set button icon (use SF Symbol: `timer`)
   - Handle click to toggle window

5. **Create WindowManager**
   - Create `NSWindow` with `NSHostingController`
   - Configure window style (titled, closable, resizable)
   - Implement show/hide methods

6. **Basic ContentView**
   - Simple placeholder UI
   - "Moment" title and version

### Files to Create
```
Moment/
├── MomentApp.swift
├── AppDelegate.swift
├── Managers/
│   ├── StatusBarManager.swift
│   └── WindowManager.swift
└── Views/
    └── ContentView.swift
```

### Verification
- [ ] App launches with menu bar icon
- [ ] No dock icon visible
- [ ] Click menu bar icon opens window
- [ ] Close window, app keeps running
- [ ] Right-click menu bar shows Quit option

---

## Phase 2: Timer Core

**Goal:** Implement Pomodoro timer logic with UI.

### Tasks

1. **Create TimerManager**
   - Timer states: idle, working, shortBreak, longBreak, paused
   - Work/break duration from settings
   - Session counter (1-4)
   - Timer tick logic (1 second interval)
   - State machine for transitions

2. **Create SettingsManager**
   - UserDefaults wrapper
   - Work duration (default: 25 min)
   - Short break (default: 5 min)
   - Long break (default: 15 min)
   - Long break interval (default: 4)

3. **Create TimerView**
   - Large timer display (MM:SS)
   - Session type indicator (Work/Break)
   - Pomodoro counter (● ● ○ ○)
   - Start/Pause/Skip buttons

4. **Update StatusBarManager**
   - Display timer in menu bar
   - Update icon based on state
   - Format: "🍅 18:32"

5. **State Persistence**
   - Save timer state on app quit
   - Restore timer state on launch
   - Handle interrupted sessions

### Files to Create/Modify
```
Managers/
├── TimerManager.swift (new)
└── SettingsManager.swift (new)
Views/
└── MainWindow/
    ├── TimerView.swift (new)
    └── TimerControls.swift (new)
```

### Verification
- [ ] Start timer begins 25-minute countdown
- [ ] Menu bar shows countdown updating
- [ ] Pause stops timer, resume continues
- [ ] Skip moves to next session (work → break)
- [ ] After 4 work sessions, long break
- [ ] Quit and relaunch preserves timer state

---

## Phase 3: Data Layer

**Goal:** Set up SwiftData for persistent storage.

### Tasks

1. **Configure SwiftData**
   - Create ModelContainer in app
   - Set storage location
   - Configure schema

2. **Create Data Models**
   - TimerSession model
   - Project model
   - AppUsageRecord model
   - SessionAnalytics model

3. **Implement DataManager**
   - CRUD operations for sessions
   - CRUD operations for projects
   - Query helpers

4. **Save Sessions**
   - Save session when completed
   - Save session when interrupted
   - Link to current project

5. **Session History View**
   - List of past sessions
   - Filter by date
   - Basic session details

### Files to Create
```
Models/
├── TimerSession.swift
├── Project.swift
├── AppUsageRecord.swift
└── SessionAnalytics.swift
Managers/
└── DataManager.swift
Views/
└── History/
    ├── SessionHistoryView.swift
    └── SessionRow.swift
```

### Verification
- [ ] Complete a session, verify it appears in history
- [ ] Quit and relaunch, history persists
- [ ] Filter history by today/week/month
- [ ] Session details show duration, type, status

---

## Phase 4: Notifications

**Goal:** Add local notifications for session changes.

### Tasks

1. **Create NotificationManager**
   - Request notification permission
   - Check permission status
   - Send local notifications

2. **Session Notifications**
   - Notify when work session ends
   - Notify when break ends
   - Custom notification sounds

3. **Reminder Notifications**
   - Track time since last session
   - Send reminder after inactivity
   - Respect quiet hours

4. **Notification Settings**
   - Toggle session notifications
   - Toggle reminder notifications
   - Set reminder interval
   - Set quiet hours

### Files to Create
```
Managers/
└── NotificationManager.swift
Views/
└── Settings/
    └── NotificationsTab.swift
```

### Verification
- [ ] Permission prompt on first launch
- [ ] Notification appears when session ends
- [ ] Reminder appears after 1 hour idle
- [ ] Notifications respect quiet hours
- [ ] Can disable notifications in settings

---

## Phase 5: App Tracking

**Goal:** Monitor which apps are used during sessions.

### Tasks

1. **Create AccessibilityHelper**
   - Check Accessibility permission
   - Show permission request UI
   - Open System Settings if needed

2. **Create AppTrackingManager**
   - Observe `NSWorkspace.didActivateApplicationNotification`
   - Track app switches with timestamps
   - Calculate time spent per app

3. **Window Title Tracking**
   - Use `CGWindowListCopyWindowInfo` for basic titles
   - Use `AXUIElement` for browser tabs
   - Handle permission denied gracefully

4. **Link to Sessions**
   - Start tracking when session starts
   - Stop tracking when session ends
   - Save AppUsageRecords to database

5. **Tracking Settings**
   - Toggle tracking mode (session only / always)
   - Show Accessibility permission status
   - Button to grant permission

### Files to Create
```
Managers/
└── AppTrackingManager.swift
Utilities/
└── AccessibilityHelper.swift
Views/
└── Settings/
    └── TrackingTab.swift
```

### Verification
- [ ] Permission request shown on first use
- [ ] App switches tracked during session
- [ ] Window titles captured (with permission)
- [ ] Browser tab titles captured (Chrome, Safari)
- [ ] App usage saved with session
- [ ] Tracking respects session-only mode

---

## Phase 6: Projects & Tagging

**Goal:** Add project management and session tagging.

### Tasks

1. **Project List View**
   - Display all projects
   - Color indicators
   - Session count per project
   - Archive/delete options

2. **Project Editor**
   - Create new project
   - Edit name/color
   - Color picker UI
   - Delete confirmation

3. **Project Picker**
   - Dropdown in timer view
   - Recent projects first
   - "No Project" option
   - Quick create new project

4. **Session Notes**
   - Text field in timer view
   - Optional notes per session
   - Display in history

### Files to Create
```
Views/
├── Projects/
│   ├── ProjectListView.swift
│   ├── ProjectEditorView.swift
│   └── ProjectRow.swift
└── MainWindow/
    ├── ProjectPicker.swift
    └── SessionNotes.swift
```

### Verification
- [ ] Create project with name and color
- [ ] Select project before starting session
- [ ] Session saved with correct project
- [ ] Change project mid-session
- [ ] Archive project hides from picker
- [ ] Add notes to session

---

## Phase 7: Analytics & Charts

**Goal:** Build analytics dashboard with charts.

### Tasks

1. **Pre-compute Analytics**
   - Daily aggregation function
   - Run on session completion
   - Background refresh

2. **Analytics Dashboard**
   - Tab navigation (Daily/Weekly/Monthly)
   - Summary statistics
   - Chart container

3. **Focus Time Chart**
   - Bar chart for daily view
   - Line chart for weekly/monthly
   - Use Swift Charts framework

4. **Project Distribution**
   - Pie/donut chart
   - Color-coded by project
   - Percentage labels

5. **App Usage Chart**
   - Horizontal bar chart
   - Top 10 apps
   - Time spent labels

6. **Streak Calculation**
   - Calculate current streak
   - Calculate longest streak
   - Display in dashboard

### Files to Create
```
Views/
└── Analytics/
    ├── AnalyticsDashboard.swift
    ├── DailyView.swift
    ├── WeeklyView.swift
    ├── MonthlyView.swift
    └── Charts/
        ├── FocusTimeChart.swift
        ├── ProjectDistributionChart.swift
        ├── AppUsageChart.swift
        └── StreakDisplay.swift
```

### Verification
- [ ] Dashboard shows today's stats
- [ ] Focus time chart renders correctly
- [ ] Project distribution shows colors
- [ ] App usage shows top apps
- [ ] Streak updates daily
- [ ] Week/month views aggregate correctly

---

## Phase 8: Settings & Preferences

**Goal:** Complete settings UI with all options.

### Tasks

1. **Settings Window**
   - TabView with all setting categories
   - Native macOS settings styling

2. **General Tab**
   - Launch at login toggle
   - Menu bar display options
   - Theme selection

3. **Timer Tab**
   - Duration pickers
   - Auto-start toggles
   - Long break interval

4. **Shortcuts Tab**
   - Global hotkey configuration
   - Start/pause shortcut
   - Show window shortcut

5. **Data Tab**
   - Storage location info
   - Database size
   - Export button
   - Clear data button

6. **Implement Launch at Login**
   - Use SMAppService or LoginItem
   - Save preference

7. **Implement Keyboard Shortcuts**
   - Register global hotkeys
   - Handle shortcut events

### Files to Create
```
Views/
└── Settings/
    ├── SettingsView.swift
    ├── GeneralTab.swift
    ├── TimerTab.swift
    ├── ShortcutsTab.swift
    └── DataTab.swift
Utilities/
├── LaunchAtLogin.swift
└── KeyboardShortcuts.swift
```

### Verification
- [ ] All settings persist across launches
- [ ] Launch at login works
- [ ] Keyboard shortcuts trigger actions
- [ ] Timer durations apply to new sessions
- [ ] Menu bar display updates

---

## Phase 9: Polish & Export

**Goal:** Add finishing touches and export functionality.

### Tasks

1. **Export Manager**
   - Export to CSV format
   - Export to JSON format
   - Date range selection
   - File save dialog

2. **Onboarding Flow**
   - Welcome screen
   - Feature overview
   - Permission requests
   - Initial setup

3. **Error Handling**
   - Graceful error messages
   - Recovery options
   - Logging for debugging

4. **Performance Optimization**
   - Profile with Instruments
   - Optimize chart rendering
   - Lazy loading where needed

5. **App Icon & Branding**
   - Design app icon
   - Menu bar icon variants
   - About window

### Files to Create
```
Utilities/
└── ExportManager.swift
Views/
├── Onboarding/
│   ├── OnboardingView.swift
│   ├── WelcomeStep.swift
│   └── PermissionStep.swift
└── AboutView.swift
Resources/
└── Assets.xcassets/
    ├── AppIcon.appiconset/
    └── MenuBarIcons/
```

### Verification
- [ ] CSV export contains all session data
- [ ] JSON export is valid and complete
- [ ] Onboarding shows on first launch
- [ ] App icon displays correctly
- [ ] No performance issues with large datasets

---

## Phase 10: Distribution

**Goal:** Prepare app for public release.

### Tasks

1. **Build Configuration**
   - Set version number (1.0.0)
   - Configure build settings
   - Enable optimizations for release

2. **Code Signing**
   - Sign with Developer ID (if available)
   - Or use ad-hoc signing for testing

3. **Create DMG**
   - Use `create-dmg` or `hdiutil`
   - Design DMG background
   - Add Applications shortcut

4. **GitHub Repository**
   - Create public repository
   - Add README with screenshots
   - Add LICENSE file
   - Create initial release

5. **Homebrew Cask**
   - Write Cask formula
   - Submit PR to homebrew-cask
   - Test installation

6. **Documentation**
   - Installation guide
   - Usage guide
   - FAQ
   - Contributing guidelines

### Files to Create
```
(root)/
├── README.md
├── LICENSE
├── CONTRIBUTING.md
├── Caskfile
└── scripts/
    └── create-dmg.sh
```

### Verification
- [ ] DMG installs correctly
- [ ] App runs after installation
- [ ] Homebrew Cask installs correctly
- [ ] README has clear instructions
- [ ] GitHub release has DMG attached

---

## Timeline Summary

| Phase | Focus | Dependencies |
|-------|-------|--------------|
| 1 | Foundation | None |
| 2 | Timer Core | Phase 1 |
| 3 | Data Layer | Phase 2 |
| 4 | Notifications | Phase 2 |
| 5 | App Tracking | Phase 3 |
| 6 | Projects | Phase 3 |
| 7 | Analytics | Phases 5, 6 |
| 8 | Settings | Phases 4, 5 |
| 9 | Polish | Phases 7, 8 |
| 10 | Distribution | Phase 9 |

## Dependency Graph

```
Phase 1 (Foundation)
    │
    ▼
Phase 2 (Timer)
    │
    ├──────────┬──────────┐
    ▼          ▼          ▼
Phase 3    Phase 4    (parallel)
(Data)     (Notifs)
    │
    ├──────────┐
    ▼          ▼
Phase 5    Phase 6
(Tracking) (Projects)
    │          │
    └────┬─────┘
         ▼
    Phase 7 (Analytics)
         │
         ▼
    Phase 8 (Settings)
         │
         ▼
    Phase 9 (Polish)
         │
         ▼
    Phase 10 (Distribution)
```
