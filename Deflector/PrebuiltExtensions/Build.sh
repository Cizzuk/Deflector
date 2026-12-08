#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DERIVED_DIR="$SCRIPT_DIR/DerivedData"

rm -rf "$DERIVED_DIR"
mkdir -p "$DERIVED_DIR"

# Device
xcodebuild \
  -project "$PROJECT_ROOT/Deflector.xcodeproj" \
  -scheme "Deflector Widget Extension" \
  -sdk iphoneos \
  -arch arm64 \
  -configuration "Release" \
  -derivedDataPath "$DERIVED_DIR/iphoneos" \
  CODE_SIGNING_ALLOWED=NO \
  DEBUG_INFORMATION_FORMAT=dwarf-with-dsym

# Simulator
xcodebuild \
  -project "$PROJECT_ROOT/Deflector.xcodeproj" \
  -scheme "Deflector Widget Extension" \
  -sdk iphonesimulator \
  -arch arm64 \
  -configuration "Debug" \
  -derivedDataPath "$DERIVED_DIR/iphonesimulator" \
  CODE_SIGNING_ALLOWED=NO \
  DEBUG_INFORMATION_FORMAT=dwarf-with-dsym
