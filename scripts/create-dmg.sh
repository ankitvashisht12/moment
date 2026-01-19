#!/bin/bash

# Moment DMG Creation Script
# This script creates a distributable DMG file

set -e

# Configuration
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${PROJECT_DIR}/build"
EXPORT_PATH="${BUILD_DIR}/export"
APP_PATH="${EXPORT_PATH}/Moment.app"
VERSION=$(grep 'MARKETING_VERSION' "${PROJECT_DIR}/Moment.xcodeproj/project.pbxproj" | head -1 | sed 's/.*= //' | sed 's/;.*//' | tr -d ' ')
DMG_NAME="Moment-${VERSION}.dmg"
DMG_PATH="${BUILD_DIR}/${DMG_NAME}"

echo "Creating DMG for Moment v${VERSION}..."

# Check if app exists
if [ ! -d "${APP_PATH}" ]; then
    echo "Error: App not found at ${APP_PATH}"
    echo "Run build.sh first to create the app."
    exit 1
fi

# Check if create-dmg is installed
if command -v create-dmg &> /dev/null; then
    echo "Using create-dmg..."
    create-dmg \
        --volname "Moment" \
        --window-pos 200 120 \
        --window-size 600 400 \
        --icon-size 100 \
        --icon "Moment.app" 150 190 \
        --hide-extension "Moment.app" \
        --app-drop-link 450 190 \
        --no-internet-enable \
        "${DMG_PATH}" \
        "${APP_PATH}"
else
    echo "Using hdiutil (basic DMG)..."

    # Create temporary directory
    DMG_TEMP="${BUILD_DIR}/dmg-temp"
    rm -rf "${DMG_TEMP}"
    mkdir -p "${DMG_TEMP}"

    # Copy app and create symlink
    cp -R "${APP_PATH}" "${DMG_TEMP}/"
    ln -s /Applications "${DMG_TEMP}/Applications"

    # Create DMG
    rm -f "${DMG_PATH}"
    hdiutil create \
        -volname "Moment" \
        -srcfolder "${DMG_TEMP}" \
        -ov \
        -format UDZO \
        "${DMG_PATH}"

    # Cleanup
    rm -rf "${DMG_TEMP}"
fi

echo ""
echo "DMG created successfully!"
echo "Location: ${DMG_PATH}"
echo ""
echo "SHA256: $(shasum -a 256 "${DMG_PATH}" | awk '{print $1}')"
