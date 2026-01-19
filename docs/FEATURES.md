# Feature Specifications

## 1. Pomodoro Timer

### Core Functionality
- **Work Session**: Default 25 minutes (customizable 1-120 min)
- **Short Break**: Default 5 minutes (customizable 1-30 min)
- **Long Break**: Default 15 minutes (customizable 5-60 min)
- **Long Break Interval**: After every 4 work sessions (customizable 2-10)

### Timer States
| State | Description |
|-------|-------------|
| `idle` | No session active, waiting to start |
| `working` | Work session in progress |
| `shortBreak` | Short break in progress |
| `longBreak` | Long break in progress |
| `paused` | Session paused by user |

### Timer Controls
- **Start**: Begin a new work session
- **Pause/Resume**: Temporarily halt and continue
- **Skip**: End current session early, move to next
- **Reset**: Cancel current session, return to idle

### Session Tracking
- Track which Pomodoro number (1st, 2nd, 3rd, 4th...)
- Auto-advance: Work → Short Break → Work → ... → Long Break
- Optional: Auto-start next session after break ends

### State Persistence
- Timer state survives app restart
- If app is force-quit during session, resume on relaunch
- Store: current state, remaining time, session count, start timestamp

---

## 2. Menu Bar Integration

### Display Modes
**Icon + Timer (Default)**
```
🍅 18:32
```
- Shows tomato icon + remaining time (MM:SS)
- Updates every second during active session

**Icon Only (Optional)**
```
🍅
```
- Just the icon, click to see timer in window

### Icon States
| State | Icon | Color |
|-------|------|-------|
| Idle | 🍅 | Gray |
| Working | 🍅 | Red |
| Short Break | ☕ | Green |
| Long Break | 🌴 | Blue |
| Paused | ⏸️ | Yellow |

### Click Behavior
- **Left Click**: Toggle main window visibility
- **Right Click**: Show quick menu
  - Start/Pause
  - Skip
  - Current project
  - Quit

### Background Behavior
- App continues running when window closed
- No dock icon when running in background (`LSUIElement = true`)
- Timer keeps running in background

---

## 3. App Usage Tracking

### What Gets Tracked
During active Pomodoro sessions:

| Data Point | Example | API Used |
|------------|---------|----------|
| App Name | "Visual Studio Code" | NSWorkspace |
| Bundle ID | "com.microsoft.VSCode" | NSWorkspace |
| Window Title | "main.swift - Moment" | CGWindowList / AXUIElement |
| Time Spent | 342 seconds | Calculated |

### Browser Tab Tracking
For browsers (Chrome, Safari, Firefox, Arc, Edge):
- Capture current tab title via Accessibility API
- Example: "YouTube - Building SwiftUI Apps - Google Chrome"
- Requires Accessibility permission

### Tracking Modes

**Session Only (Default)**
- Track only during active work sessions
- No tracking during breaks or idle
- Most privacy-conscious option

**Always On (Optional)**
- Track all day, not just during sessions
- Provides complete daily productivity picture
- User explicitly enables in settings

### Permission Flow
1. On first launch, explain why Accessibility is needed
2. Show button to open System Settings → Privacy → Accessibility
3. Check permission status periodically
4. Graceful degradation if denied (track app names only, not window titles)

---

## 4. Projects & Tagging

### Project Attributes
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| Name | String | Yes | Project name (e.g., "Moment App") |
| Color | Hex | Yes | Display color (e.g., "#FF5733") |
| Created | Date | Auto | Creation timestamp |
| Archived | Bool | No | Hide from active list |

### Project Management
- **Create**: Add new project with name and color
- **Edit**: Modify name/color of existing project
- **Archive**: Hide without deleting (preserve history)
- **Delete**: Remove project (sessions become untagged)

### Session Tagging
- Select project before or during session
- Quick-switch project mid-session
- "Untagged" for sessions without project
- Session notes: Optional free-text field

### Project Picker UI
- Dropdown/popover in timer view
- Color dot + name for each project
- Recently used projects at top
- "Manage Projects" link to full list

---

## 5. Notifications & Reminders

### Session Notifications

| Event | Notification |
|-------|--------------|
| Work session ends | "Time for a break! You completed a 25-minute focus session." |
| Short break ends | "Break's over! Ready for another focus session?" |
| Long break ends | "Long break complete. Start a new Pomodoro cycle?" |
| 4th Pomodoro complete | "Amazing! You completed 4 Pomodoros. Time for a long break!" |

### Notification Types
- **Banner**: macOS notification banner
- **Sound**: Optional audio alert
- **Badge**: Update menu bar icon

### Reminder Notifications

When no session is running:
- "Haven't started a focus session in a while. Ready to focus?"
- Configurable interval: 30 min, 1 hour, 2 hours, etc.
- Quiet hours: Don't remind during specified times
- Can be disabled entirely

### Settings
| Setting | Options | Default |
|---------|---------|---------|
| Session notifications | On/Off | On |
| Notification sound | None/Default/Custom | Default |
| Reminder notifications | On/Off | On |
| Reminder interval | 30m/1h/2h/4h | 1h |
| Quiet hours start | Time picker | 10:00 PM |
| Quiet hours end | Time picker | 8:00 AM |

---

## 6. Analytics & Charts

### Dashboard Views

**Daily View**
- Hours focused today
- Sessions completed
- Hourly breakdown chart (bar chart)
- Top apps used
- Top projects

**Weekly View**
- Total focus time this week
- Sessions per day (bar chart)
- Day-over-day comparison
- Most productive day
- Project distribution (pie chart)

**Monthly View**
- Total focus time this month
- Daily trend line
- Week-over-week comparison
- Streak information
- App usage summary

### Charts

**Focus Time Chart**
- X-axis: Time period (hours/days/weeks)
- Y-axis: Minutes/hours focused
- Type: Bar chart or line chart

**Project Distribution**
- Type: Pie/donut chart
- Shows percentage of time per project
- Color-coded by project color

**App Usage**
- Type: Horizontal bar chart
- Top 10 apps by time spent
- Shows percentage and absolute time

### Metrics Tracked

| Metric | Description |
|--------|-------------|
| Total Focus Time | Sum of all completed work sessions |
| Sessions Completed | Count of work sessions finished |
| Sessions Interrupted | Count of sessions stopped early |
| Average Session Length | Mean duration of work sessions |
| Completion Rate | Completed / (Completed + Interrupted) |
| Current Streak | Consecutive days with at least 1 session |
| Longest Streak | All-time longest streak |
| Most Productive Hour | Hour of day with most focus time |
| Most Productive Day | Day of week with most focus time |

---

## 7. Data Export

### Export Formats

**CSV Export**
```csv
Date,Start Time,End Time,Duration (min),Type,Project,Status,Apps Used
2025-01-19,09:00:00,09:25:00,25,work,Moment App,completed,"VS Code; Chrome"
2025-01-19,09:25:00,09:30:00,5,shortBreak,Moment App,completed,"Slack"
```

**JSON Export**
```json
{
  "exportDate": "2025-01-19T15:30:00Z",
  "sessions": [
    {
      "id": "uuid",
      "startTime": "2025-01-19T09:00:00Z",
      "endTime": "2025-01-19T09:25:00Z",
      "duration": 25,
      "type": "work",
      "project": "Moment App",
      "status": "completed",
      "apps": [
        {"name": "VS Code", "duration": 1200},
        {"name": "Chrome", "duration": 300}
      ]
    }
  ],
  "projects": [...],
  "analytics": {...}
}
```

### Export Options
- Date range: Today / This week / This month / All time / Custom
- Include: Sessions / Projects / Analytics
- Format: CSV / JSON
- Destination: File picker (default: Downloads)

---

## 8. System Integration

### Launch at Login
- Toggle in settings
- Uses SMAppService (macOS 13+) or ServiceManagement
- Launch hidden (no window, just menu bar)

### Global Keyboard Shortcuts
| Shortcut | Action |
|----------|--------|
| Cmd+Shift+P | Start/Pause timer |
| Cmd+Shift+S | Skip current session |
| Cmd+Shift+M | Show/hide Moment window |

- Customizable in settings
- Uses MASShortcut or similar library

### Focus Mode Integration
- Optional: Enable macOS Focus when timer starts
- Disable Focus when break starts
- Requires Focus permission

### Idle Detection
- Detect when user is away (no input for X minutes)
- Options:
  - Pause timer automatically
  - Continue (ignore idle)
  - Ask what to do
- Configurable threshold: 2/5/10/15 minutes

---

## 9. Settings

### General
- [ ] Launch at login
- [ ] Show in dock (when window open)
- Theme: System / Light / Dark
- Menu bar display: Icon + Timer / Icon only

### Timer
- Work duration: [25] minutes
- Short break duration: [5] minutes
- Long break duration: [15] minutes
- Long break after: [4] sessions
- [ ] Auto-start breaks
- [ ] Auto-start work sessions

### Notifications
- [ ] Enable session notifications
- Notification sound: [Default ▼]
- [ ] Enable reminder notifications
- Remind after: [1 hour ▼] of inactivity
- Quiet hours: [10:00 PM] to [8:00 AM]

### Tracking
- Tracking mode: Session only / Always on
- [ ] Track window titles (requires Accessibility)
- Accessibility status: [Granted ✓] / [Not granted - Enable]

### Shortcuts
- Start/Pause: [Cmd+Shift+P]
- Skip: [Cmd+Shift+S]
- Show window: [Cmd+Shift+M]

### Data
- Storage location: ~/Library/Application Support/Moment
- Database size: 2.4 MB
- [Export Data] [Clear All Data]
