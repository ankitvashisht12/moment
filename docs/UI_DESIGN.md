# UI Design Guidelines

## Design Philosophy

- **Native macOS Feel**: Follow Apple's Human Interface Guidelines
- **Minimal & Clean**: Focus on the timer, avoid clutter
- **Glanceable**: Important info visible at a glance
- **Non-intrusive**: Lives in menu bar, doesn't demand attention

---

## Menu Bar

### Display Format

```
┌─────────────────────────────────────────────────────────┐
│  [Other apps]   🍅 18:32   [WiFi] [Battery] [Time]     │
└─────────────────────────────────────────────────────────┘
```

**Icon + Timer Format:**
- Icon: SF Symbol or custom tomato
- Space: 4px
- Timer: Monospace font for stable width

### Icon States

| State | Icon | Color |
|-------|------|-------|
| Idle | `timer` | System gray |
| Working | `timer` | Red/Orange |
| Short Break | `cup.and.saucer.fill` | Green |
| Long Break | `leaf.fill` | Blue |
| Paused | `pause.circle.fill` | Yellow |

### Right-Click Menu

```
┌─────────────────────────┐
│ ▶ Start Session         │
│ ⏸ Pause                 │ (when running)
│ ⏭ Skip                  │
│ ─────────────────────── │
│ 📁 Current: Moment App  │
│ ─────────────────────── │
│ ⚙ Settings...           │
│ ─────────────────────── │
│ ⏻ Quit Moment           │
└─────────────────────────┘
```

---

## Main Window

### Window Specifications

- **Default Size**: 400 × 500 px
- **Minimum Size**: 350 × 400 px
- **Maximum Size**: 600 × 800 px
- **Position**: Remembered between sessions

### Layout Structure

```
┌────────────────────────────────────────────────────┐
│  [Timer] [History] [Analytics] [Projects] [⚙]     │  ← Navigation
├────────────────────────────────────────────────────┤
│                                                    │
│                     Content                        │
│                                                    │
│                                                    │
└────────────────────────────────────────────────────┘
```

### Timer View (Default)

```
┌────────────────────────────────────────────────────┐
│                                                    │
│                    FOCUS TIME                      │  ← Session type
│                                                    │
│                     18:32                          │  ← Large timer (60pt+)
│                                                    │
│                   ● ● ○ ○                          │  ← Pomodoro progress
│                                                    │
│            [Project: Moment App ▼]                 │  ← Project picker
│                                                    │
│         [  ▶ Start  ]  [  ⏭ Skip  ]               │  ← Controls
│                                                    │
│   ┌──────────────────────────────────────────┐    │
│   │ Notes (optional)                          │    │  ← Notes field
│   └──────────────────────────────────────────┘    │
│                                                    │
└────────────────────────────────────────────────────┘
```

### Timer States

**Idle State:**
```
┌────────────────────────────────────────────────────┐
│                                                    │
│               READY TO FOCUS                       │
│                                                    │
│                    25:00                           │  ← Full duration
│                                                    │
│                   ○ ○ ○ ○                          │  ← All empty
│                                                    │
│            [Project: Select... ▼]                  │
│                                                    │
│                [  ▶ Start  ]                       │
│                                                    │
└────────────────────────────────────────────────────┘
```

**Working State:**
```
┌────────────────────────────────────────────────────┐
│                                                    │
│                  FOCUS TIME                        │  ← Red/warm color
│                                                    │
│                    18:32                           │  ← Counting down
│                                                    │
│                   ● ● ○ ○                          │  ← 2nd Pomodoro
│                                                    │
│            [Project: Moment App]                   │  ← Locked during session
│                                                    │
│         [  ⏸ Pause  ]  [  ⏭ Skip  ]               │
│                                                    │
└────────────────────────────────────────────────────┘
```

**Break State:**
```
┌────────────────────────────────────────────────────┐
│                                                    │
│                 SHORT BREAK                        │  ← Green color
│                                                    │
│                    03:47                           │
│                                                    │
│                   ● ● ○ ○                          │
│                                                    │
│               Take a breather!                     │  ← Encouraging message
│                                                    │
│         [  ⏭ Skip Break  ]                         │
│                                                    │
└────────────────────────────────────────────────────┘
```

---

## History View

```
┌────────────────────────────────────────────────────┐
│  Session History                     [Today ▼]    │
├────────────────────────────────────────────────────┤
│                                                    │
│  TODAY                                             │
│  ┌──────────────────────────────────────────────┐ │
│  │ 🍅 09:00 AM  │  25 min  │  Moment App  │ ✓   │ │
│  │ ☕ 09:25 AM  │   5 min  │  Break       │ ✓   │ │
│  │ 🍅 09:30 AM  │  25 min  │  Moment App  │ ✓   │ │
│  │ 🍅 10:00 AM  │  18 min  │  Moment App  │ ✗   │ │  ← Interrupted
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  YESTERDAY                                         │
│  ┌──────────────────────────────────────────────┐ │
│  │ 🍅 02:00 PM  │  25 min  │  Side Project │ ✓  │ │
│  │ ...                                          │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
└────────────────────────────────────────────────────┘
```

### Session Detail (Click to expand)

```
┌────────────────────────────────────────────────────┐
│  ← Back to History                                 │
├────────────────────────────────────────────────────┤
│                                                    │
│  Session Details                                   │
│                                                    │
│  Date:      January 19, 2025                       │
│  Time:      9:00 AM - 9:25 AM                      │
│  Duration:  25 minutes                             │
│  Type:      Work Session                           │
│  Status:    Completed ✓                            │
│  Project:   Moment App                             │
│                                                    │
│  ─────────────────────────────────────────────     │
│                                                    │
│  Apps Used:                                        │
│  ┌──────────────────────────────────────────────┐ │
│  │ VS Code                          18 min      │ │
│  │ Chrome (GitHub - moment)          5 min      │ │
│  │ Slack                             2 min      │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Notes:                                            │
│  "Worked on timer implementation"                  │
│                                                    │
└────────────────────────────────────────────────────┘
```

---

## Analytics Dashboard

### Daily View

```
┌────────────────────────────────────────────────────┐
│  Analytics                    [Daily ▼]           │
├────────────────────────────────────────────────────┤
│                                                    │
│  Today's Summary                                   │
│  ┌──────────────────────────────────────────────┐ │
│  │  2h 15m        6 sessions       🔥 3 day     │ │
│  │  Focus Time    Completed        Streak       │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Hourly Breakdown                                  │
│  ┌──────────────────────────────────────────────┐ │
│  │     ██                                       │ │
│  │     ██  ██                                   │ │
│  │     ██  ██  ██                               │ │
│  │  ___██__██__██______________________         │ │
│  │  8  9  10 11 12  1  2  3  4  5  6           │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Top Apps Today                                    │
│  ┌──────────────────────────────────────────────┐ │
│  │ VS Code        ████████████████  1h 30m     │ │
│  │ Chrome         ████████          45m        │ │
│  │ Slack          ██                10m        │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
└────────────────────────────────────────────────────┘
```

### Weekly View

```
┌────────────────────────────────────────────────────┐
│  Analytics                    [Weekly ▼]          │
├────────────────────────────────────────────────────┤
│                                                    │
│  This Week's Summary                               │
│  ┌──────────────────────────────────────────────┐ │
│  │  12h 30m       28 sessions      85%          │ │
│  │  Focus Time    Completed        Completion   │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Daily Focus Time                                  │
│  ┌──────────────────────────────────────────────┐ │
│  │         ██                                   │ │
│  │     ██  ██      ██                           │ │
│  │ ██  ██  ██  ██  ██  ██                       │ │
│  │ Mon Tue Wed Thu Fri Sat Sun                  │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Project Distribution                              │
│  ┌──────────────────────────────────────────────┐ │
│  │        ┌───────┐                             │ │
│  │       /  60%   \    Moment App               │ │
│  │      │   25%    │   Side Project             │ │
│  │       \  15%   /    Learning                 │ │
│  │        └───────┘                             │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
└────────────────────────────────────────────────────┘
```

---

## Projects View

```
┌────────────────────────────────────────────────────┐
│  Projects                        [+ New Project]  │
├────────────────────────────────────────────────────┤
│                                                    │
│  Active Projects                                   │
│  ┌──────────────────────────────────────────────┐ │
│  │ 🔴 Moment App                                │ │
│  │    24 sessions  •  10h 15m total             │ │
│  │                                      [Edit]  │ │
│  ├──────────────────────────────────────────────┤ │
│  │ 🟢 Side Project                              │ │
│  │    8 sessions  •  3h 20m total               │ │
│  │                                      [Edit]  │ │
│  ├──────────────────────────────────────────────┤ │
│  │ 🔵 Learning                                  │ │
│  │    12 sessions  •  5h total                  │ │
│  │                                      [Edit]  │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Archived (3)                           [Show ▼]  │
│                                                    │
└────────────────────────────────────────────────────┘
```

### Project Editor

```
┌────────────────────────────────────────────────────┐
│  Edit Project                                      │
├────────────────────────────────────────────────────┤
│                                                    │
│  Name                                              │
│  ┌──────────────────────────────────────────────┐ │
│  │ Moment App                                   │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Color                                             │
│  ┌──────────────────────────────────────────────┐ │
│  │ 🔴 🟠 🟡 🟢 🔵 🟣 ⚫ ⚪                       │ │
│  │                                              │ │
│  │ Custom: [#FF5733    ] [Pick...]              │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  ─────────────────────────────────────────────     │
│                                                    │
│  Statistics                                        │
│  Total Sessions: 24                                │
│  Total Time: 10h 15m                               │
│  Completion Rate: 92%                              │
│                                                    │
│  ─────────────────────────────────────────────     │
│                                                    │
│  [Archive Project]              [Delete Project]   │
│                                                    │
│              [Cancel]    [Save Changes]            │
│                                                    │
└────────────────────────────────────────────────────┘
```

---

## Settings Window

### Tab Structure

```
┌────────────────────────────────────────────────────┐
│ General │ Timer │ Notifications │ Tracking │ Data │
├─────────┴───────┴───────────────┴──────────┴──────┤
│                                                    │
│                   Tab Content                      │
│                                                    │
└────────────────────────────────────────────────────┘
```

### General Tab

```
┌────────────────────────────────────────────────────┐
│  General                                           │
├────────────────────────────────────────────────────┤
│                                                    │
│  Startup                                           │
│  ┌──────────────────────────────────────────────┐ │
│  │ [✓] Launch Moment at login                   │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Appearance                                        │
│  ┌──────────────────────────────────────────────┐ │
│  │ Theme:        [System ▼]                     │ │
│  │               System / Light / Dark          │ │
│  │                                              │ │
│  │ Menu bar:     [Icon + Timer ▼]               │ │
│  │               Icon + Timer / Icon only       │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
└────────────────────────────────────────────────────┘
```

### Timer Tab

```
┌────────────────────────────────────────────────────┐
│  Timer                                             │
├────────────────────────────────────────────────────┤
│                                                    │
│  Durations                                         │
│  ┌──────────────────────────────────────────────┐ │
│  │ Work session:        [25] minutes            │ │
│  │ Short break:         [ 5] minutes            │ │
│  │ Long break:          [15] minutes            │ │
│  │ Long break after:    [ 4] sessions           │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
│  Behavior                                          │
│  ┌──────────────────────────────────────────────┐ │
│  │ [ ] Auto-start breaks                        │ │
│  │ [ ] Auto-start work sessions after break     │ │
│  └──────────────────────────────────────────────┘ │
│                                                    │
└────────────────────────────────────────────────────┘
```

---

## Color Palette

### Semantic Colors

| Purpose | Light Mode | Dark Mode |
|---------|------------|-----------|
| Work session | `#E74C3C` (Red) | `#E74C3C` |
| Short break | `#27AE60` (Green) | `#2ECC71` |
| Long break | `#3498DB` (Blue) | `#5DADE2` |
| Paused | `#F39C12` (Yellow) | `#F1C40F` |
| Idle | System gray | System gray |

### Project Colors (Presets)

```swift
let projectColors = [
    "#E74C3C", // Red
    "#E67E22", // Orange
    "#F1C40F", // Yellow
    "#27AE60", // Green
    "#3498DB", // Blue
    "#9B59B6", // Purple
    "#34495E", // Dark gray
    "#95A5A6", // Light gray
]
```

---

## Typography

| Element | Font | Size | Weight |
|---------|------|------|--------|
| Timer display | SF Mono | 60pt | Regular |
| Section header | SF Pro | 13pt | Semibold |
| Body text | SF Pro | 13pt | Regular |
| Caption | SF Pro | 11pt | Regular |
| Menu bar timer | SF Mono | 12pt | Medium |

---

## Animations

### Timer Transitions
- State change: 0.3s ease-in-out
- Progress indicator: 0.2s linear
- Window show/hide: 0.2s ease-out

### Chart Animations
- Initial load: 0.5s staggered
- Data update: 0.3s

### Micro-interactions
- Button hover: 0.15s
- Toggle switch: 0.2s spring

---

## Accessibility

- All interactive elements keyboard accessible
- VoiceOver labels on all controls
- High contrast mode support
- Reduced motion respects system setting
- Minimum touch target: 44×44pt

---

## Dark Mode

Automatically follows system appearance using:
- `@Environment(\.colorScheme)`
- System semantic colors where possible
- Custom colors with light/dark variants
