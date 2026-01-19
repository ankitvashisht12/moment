#!/bin/bash

# Moment Build Script
# This script builds the Moment app for distribution

set -e

# Configuration
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${PROJECT_DIR}/build"
ARCHIVE_PATH="${BUILD_DIR}/Moment.xcarchive"
EXPORT_PATH="${BUILD_DIR}/export"
VERSION=$(grep 'MARKETING_VERSION' "${PROJECT_DIR}/Moment.xcodeproj/project.pbxproj" | head -1 | sed 's/.*= //' | sed 's/;.*//' | tr -d ' ')

echo "Building Moment v${VERSION}..."
echo "Project directory: ${PROJECT_DIR}"

# Clean previous build
rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"

# Build archive
echo "Creating archive..."
xcodebuild \
    -project "${PROJECT_DIR}/Moment.xcodeproj" \
    -scheme Moment \
    -configuration Release \
    -archivePath "${ARCHIVE_PATH}" \
    archive \
    DEVELOPMENT_TEAM="" \
    CODE_SIGN_IDENTITY="-"

# Export app
echo "Exporting app..."
xcodebuild \
    -exportArchive \
    -archivePath "${ARCHIVE_PATH}" \
    -exportPath "${EXPORT_PATH}" \
    -exportOptionsPlist "${PROJECT_DIR}/scripts/ExportOptions.plist"

echo "Build complete!"
echo "App location: ${EXPORT_PATH}/Moment.app"
