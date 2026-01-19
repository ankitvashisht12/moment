# Distribution Guide

## Overview

Moment is distributed outside the Mac App Store as a standalone application. This allows full Accessibility API access for app tracking features.

**Distribution Channels:**
1. GitHub Releases (primary)
2. Homebrew Cask

---

## Build Configuration

### Xcode Settings

**Project Settings:**
- Deployment Target: macOS 14.0
- Build Configuration: Release
- Architectures: arm64, x86_64 (Universal)

**Signing:**
- Without Developer ID: Ad-hoc signing
- With Developer ID: Developer ID Application certificate

### Build Settings

```
PRODUCT_BUNDLE_IDENTIFIER = com.yourusername.moment
PRODUCT_NAME = Moment
MARKETING_VERSION = 1.0.0
CURRENT_PROJECT_VERSION = 1
MACOSX_DEPLOYMENT_TARGET = 14.0
ARCHS = arm64 x86_64
ONLY_ACTIVE_ARCH = NO (for Release)
```

---

## Building the App

### Using Xcode

1. Open `Moment.xcodeproj`
2. Select Product → Archive
3. Wait for archive to complete
4. In Organizer, click "Distribute App"
5. Select "Copy App" (for unsigned) or "Developer ID" (if signed)
6. Export to folder

### Using Command Line

```bash
# Build release version
xcodebuild -project Moment.xcodeproj \
  -scheme Moment \
  -configuration Release \
  -archivePath build/Moment.xcarchive \
  archive

# Export the app
xcodebuild -exportArchive \
  -archivePath build/Moment.xcarchive \
  -exportPath build/export \
  -exportOptionsPlist ExportOptions.plist
```

**ExportOptions.plist (for unsigned):**
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
    "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>mac-application</string>
    <key>signingStyle</key>
    <string>manual</string>
</dict>
</plist>
```

---

## Creating DMG

### Using create-dmg (Recommended)

```bash
# Install create-dmg
brew install create-dmg

# Create DMG
create-dmg \
  --volname "Moment" \
  --volicon "Moment/Resources/AppIcon.icns" \
  --window-pos 200 120 \
  --window-size 600 400 \
  --icon-size 100 \
  --icon "Moment.app" 150 190 \
  --hide-extension "Moment.app" \
  --app-drop-link 450 190 \
  --no-internet-enable \
  "Moment-1.0.0.dmg" \
  "build/export/Moment.app"
```

### Using hdiutil (Basic)

```bash
# Create temporary folder
mkdir -p dmg-contents
cp -R "build/export/Moment.app" dmg-contents/
ln -s /Applications dmg-contents/Applications

# Create DMG
hdiutil create -volname "Moment" \
  -srcfolder dmg-contents \
  -ov -format UDZO \
  "Moment-1.0.0.dmg"

# Cleanup
rm -rf dmg-contents
```

---

## GitHub Releases

### Repository Setup

1. Create repository: `github.com/yourusername/moment`
2. Add files:
   - Source code
   - README.md with screenshots
   - LICENSE (MIT recommended)
   - CONTRIBUTING.md

### Creating a Release

1. Tag the commit:
   ```bash
   git tag -a v1.0.0 -m "Version 1.0.0"
   git push origin v1.0.0
   ```

2. Go to GitHub → Releases → "Draft a new release"

3. Fill in details:
   - Tag: v1.0.0
   - Title: Moment v1.0.0
   - Description: Changelog

4. Attach DMG file

5. Publish release

### Release Notes Template

```markdown
## Moment v1.0.0

### Features
- Pomodoro timer with customizable durations
- Menu bar integration with countdown display
- App usage tracking during sessions
- Project tagging and organization
- Analytics dashboard with charts
- Local data storage (privacy-focused)

### Installation

**Option 1: Direct Download**
1. Download `Moment-1.0.0.dmg`
2. Open the DMG and drag Moment to Applications
3. Right-click Moment → Open (first time only)
4. Grant Accessibility permission when prompted

**Option 2: Homebrew**
```
brew install --cask moment
```

### System Requirements
- macOS 14.0 (Sonoma) or later
- Apple Silicon or Intel Mac

### Known Issues
- First launch shows "unidentified developer" warning (expected, right-click → Open to bypass)
```

---

## Homebrew Cask

### Creating the Cask

Create file: `moment.rb`

```ruby
cask "moment" do
  version "1.0.0"
  sha256 "REPLACE_WITH_ACTUAL_SHA256"

  url "https://github.com/yourusername/moment/releases/download/v#{version}/Moment-#{version}.dmg"
  name "Moment"
  desc "Pomodoro timer with app tracking"
  homepage "https://github.com/yourusername/moment"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sonoma"

  app "Moment.app"

  zap trash: [
    "~/Library/Application Support/Moment",
    "~/Library/Preferences/com.yourusername.moment.plist",
    "~/Library/Caches/com.yourusername.moment",
  ]
end
```

### Calculating SHA256

```bash
shasum -a 256 Moment-1.0.0.dmg
# Output: abc123... Moment-1.0.0.dmg
```

### Testing the Cask

```bash
# Test locally
brew install --cask ./moment.rb

# Verify installation
ls /Applications/Moment.app

# Test uninstall
brew uninstall --cask moment
```

### Submitting to Homebrew

1. Fork `homebrew/homebrew-cask` repository
2. Add cask to `Casks/m/moment.rb`
3. Run `brew audit --cask moment`
4. Run `brew style --fix moment`
5. Submit pull request

**PR Title:** `Add moment 1.0.0`

**PR Body:**
```markdown
- [x] `brew audit --cask moment` passes
- [x] `brew style --fix moment` passes
- [x] Binary is hosted on GitHub Releases
- [x] SHA256 verified

### Description
Moment is a Pomodoro timer app for macOS with app usage tracking and analytics.
```

---

## Installation Instructions

### Direct Download

1. **Download**
   - Go to [Releases](https://github.com/yourusername/moment/releases)
   - Download `Moment-X.X.X.dmg`

2. **Install**
   - Open the DMG file
   - Drag Moment to Applications folder
   - Eject the DMG

3. **First Launch**
   - Right-click Moment in Applications
   - Select "Open" from the context menu
   - Click "Open" in the dialog (bypasses Gatekeeper)

4. **Grant Permissions**
   - Notification permission: Click "Allow" when prompted
   - Accessibility permission:
     - Open System Settings → Privacy & Security → Accessibility
     - Click the lock to make changes
     - Toggle Moment ON

### Homebrew

```bash
# Install
brew install --cask moment

# First launch still requires Gatekeeper bypass:
# Right-click Moment in Applications → Open

# Update
brew upgrade --cask moment

# Uninstall
brew uninstall --cask moment
```

---

## Gatekeeper Warnings

Since Moment is not notarized (no $99 Apple Developer subscription), users will see a warning:

**Warning Dialog:**
> "Moment" cannot be opened because the developer cannot be verified.

**Solution:**
1. Right-click (or Control-click) the app
2. Select "Open" from the context menu
3. Click "Open" in the dialog

This only needs to be done once. macOS remembers the choice.

### Alternative: Command Line

```bash
# Remove quarantine attribute
xattr -d com.apple.quarantine /Applications/Moment.app

# Then open normally
open /Applications/Moment.app
```

---

## Auto-Update (Future)

For future versions, consider implementing:

### Sparkle Framework

Popular macOS update framework:

```swift
// In AppDelegate
import Sparkle

let updaterController = SPUStandardUpdaterController(
    startingUpdater: true,
    updaterDelegate: nil,
    userDriverDelegate: nil
)
```

**appcast.xml:**
```xml
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Moment Updates</title>
    <item>
      <title>Version 1.1.0</title>
      <sparkle:version>1.1.0</sparkle:version>
      <sparkle:shortVersionString>1.1.0</sparkle:shortVersionString>
      <pubDate>Mon, 20 Jan 2025 00:00:00 +0000</pubDate>
      <enclosure
        url="https://github.com/yourusername/moment/releases/download/v1.1.0/Moment-1.1.0.dmg"
        sparkle:edSignature="..."
        length="12345678"
        type="application/octet-stream"/>
    </item>
  </channel>
</rss>
```

---

## Versioning

Follow Semantic Versioning (SemVer):

- **MAJOR** (1.x.x): Breaking changes
- **MINOR** (x.1.x): New features, backward compatible
- **PATCH** (x.x.1): Bug fixes

### Version Checklist

Before each release:

- [ ] Update `MARKETING_VERSION` in Xcode
- [ ] Update `CURRENT_PROJECT_VERSION`
- [ ] Update version in README
- [ ] Write changelog
- [ ] Test on macOS 14 and latest
- [ ] Build universal binary
- [ ] Create DMG
- [ ] Calculate SHA256
- [ ] Create GitHub release
- [ ] Update Homebrew cask

---

## Troubleshooting

### "App is damaged" Error

```bash
xattr -cr /Applications/Moment.app
```

### App Doesn't Appear in Menu Bar

1. Check if app is running: `ps aux | grep Moment`
2. Check Console.app for errors
3. Try removing preferences: `rm ~/Library/Preferences/com.yourusername.moment.plist`

### Accessibility Permission Not Working

1. Remove from Accessibility list
2. Quit Moment completely
3. Delete `/Library/Application Support/com.apple.TCC/TCC.db` (requires SIP disable, not recommended)
4. Or: Reset all Accessibility permissions: `tccutil reset Accessibility`

### Data Location

```
~/Library/Application Support/Moment/
├── default.store
├── default.store-shm
└── default.store-wal
```

To reset all data:
```bash
rm -rf ~/Library/Application\ Support/Moment
rm ~/Library/Preferences/com.yourusername.moment.plist
```
