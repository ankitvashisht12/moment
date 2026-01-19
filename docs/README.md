# Moment - macOS Pomodoro Timer App

## Overview

**Moment** is a feature-rich, local-first Pomodoro timer app for macOS. It helps you stay focused by tracking your work sessions, monitoring which apps you use, and providing detailed analytics - all while keeping your data private and local.

## Key Features

- **Pomodoro Timer** - Classic 25/5/15 technique with full customization
- **Menu Bar Integration** - Lives in your menu bar with countdown display
- **App Usage Tracking** - Know which apps and browser tabs you used during focus sessions
- **Project Tagging** - Organize sessions by project with custom colors
- **Analytics Dashboard** - Daily, weekly, and monthly productivity charts
- **Smart Reminders** - Configurable notifications to keep you on track
- **Data Export** - Export your data as CSV or JSON
- **Privacy First** - All data stays on your Mac, no cloud sync

## Target Platform

- **macOS 14.0+** (Sonoma and later)
- **Apple Silicon & Intel** supported

## Technology Stack

| Component | Technology |
|-----------|------------|
| Language | Swift 5.9+ |
| UI Framework | SwiftUI |
| Data Storage | SwiftData (SQLite) |
| Menu Bar | AppKit (NSStatusItem) |
| Charts | Swift Charts |
| Notifications | UserNotifications |

## Distribution

Moment is distributed as a standalone app (not on the App Store) via:

1. **GitHub Releases** - Download DMG directly
2. **Homebrew Cask** - `brew install --cask moment`

This approach allows full Accessibility API access for app tracking features.

## Documentation Index

| Document | Description |
|----------|-------------|
| [Features](./FEATURES.md) | Detailed feature specifications |
| [Architecture](./ARCHITECTURE.md) | Technical architecture and code structure |
| [Data Models](./DATA_MODELS.md) | Database schema and relationships |
| [Implementation Phases](./IMPLEMENTATION_PHASES.md) | Step-by-step build plan |
| [UI Design](./UI_DESIGN.md) | Design guidelines and mockups |
| [Distribution](./DISTRIBUTION.md) | Build, release, and installation guide |

## Quick Start (Development)

```bash
# Clone the repository
git clone https://github.com/yourusername/moment.git
cd moment

# Open in Xcode
open Moment.xcodeproj

# Build and run
# Press Cmd+R in Xcode
```

## Requirements

- macOS 14.0 or later
- Xcode 15.0 or later (for development)
- Accessibility permission (for app tracking)

## License

[To be determined - MIT/GPL/etc.]

## Contributing

Contributions are welcome! Please read the contributing guidelines before submitting PRs.
