# Moment

A feature-rich, local-first Pomodoro timer app for macOS with app usage tracking and analytics.

## Features

- **Pomodoro Timer** - Classic 25/5/15 technique with full customization
- **Menu Bar Integration** - Lives in your menu bar with countdown display
- **App Usage Tracking** - Know which apps and browser tabs you use during focus sessions
- **Project Tagging** - Organize sessions by project with custom colors
- **Analytics Dashboard** - Daily, weekly, and monthly productivity charts
- **Smart Reminders** - Configurable notifications to keep you on track
- **Data Export** - Export your data as CSV or JSON
- **Privacy First** - All data stays on your Mac, no cloud sync

## Screenshots

```
🍅 18:32  ← Menu bar with countdown
```

![Moment App](assets/image_1.png)

## Requirements

- macOS 14.0 (Sonoma) or later
- Apple Silicon or Intel Mac

## Installation

### Option 1: Download DMG

1. Download the latest `Moment-X.X.X.dmg` from [Releases](https://github.com/yourusername/moment/releases)
2. Open the DMG and drag Moment to your Applications folder
3. Right-click Moment in Applications and select "Open" (required for first launch)
4. Grant Accessibility permission when prompted (for app tracking)

### Option 2: Homebrew (Coming Soon)

```bash
brew install --cask moment
```

## Building from Source

### Prerequisites

- Xcode 15.0 or later
- macOS 14.0 or later

### Build Steps

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/moment.git
   cd moment
   ```

2. Open in Xcode:
   ```bash
   open Moment.xcodeproj
   ```

3. Build and run (Cmd+R)

### Creating a Release

```bash
# Build the app
./scripts/build.sh

# Create DMG
./scripts/create-dmg.sh
```

## Permissions

Moment requires the following permissions:

### Accessibility (Required for App Tracking)
- Allows tracking of window titles and browser tabs
- Without this, only app names are tracked
- Grant via: System Settings → Privacy & Security → Accessibility

### Notifications (Recommended)
- Alerts you when sessions end
- Reminds you to stay focused

## Configuration

### Timer Settings
| Setting | Default | Range |
|---------|---------|-------|
| Work duration | 25 min | 1-120 min |
| Short break | 5 min | 1-30 min |
| Long break | 15 min | 5-60 min |
| Long break after | 4 sessions | 2-10 |

### Data Location
```
~/Library/Application Support/Moment/
```

## Architecture

```
Moment/
├── MomentApp.swift           # App entry point
├── AppDelegate.swift         # NSApplicationDelegate
├── Managers/                 # Business logic
│   ├── TimerManager.swift
│   ├── StatusBarManager.swift
│   └── ...
├── Models/                   # SwiftData models
│   ├── TimerSession.swift
│   ├── Project.swift
│   └── AppUsageRecord.swift
├── Views/                    # SwiftUI views
│   ├── TimerView.swift
│   ├── AnalyticsDashboard.swift
│   └── ...
└── Utilities/               # Helpers
```

## Tech Stack

- Swift 5.9+
- SwiftUI
- SwiftData
- AppKit (NSStatusItem)
- Swift Charts
- UserNotifications

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting PRs.

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

MIT License - see [LICENSE](LICENSE) for details.

## Acknowledgments

- Inspired by the Pomodoro Technique by Francesco Cirillo
- Built with SwiftUI and SwiftData

---

Made with focus by the Moment team
