#!/bin/bash
set -e

PROJECT_ROOT=$(pwd)

echo "--- Checking Dependencies ---"
if ! command -v xcodegen &> /dev/null; then
    echo "xcodegen not found. Installing via Homebrew..."
    brew install xcodegen
fi

echo "--- Fetching Scintilla ---"
if [ ! -d "vendor/scintilla" ]; then
    git clone https://github.com/mirror/scintilla vendor/scintilla
else
    echo "Scintilla already exists in vendor/"
fi

echo "--- Building Scintilla Framework ---"
cd vendor/scintilla/cocoa/Scintilla
xcodebuild -project Scintilla.xcodeproj -scheme Scintilla -configuration Release -derivedDataPath "$PROJECT_ROOT/build" build

echo "--- Copying Framework ---"
mkdir -p "$PROJECT_ROOT/Frameworks"
cp -R "$PROJECT_ROOT/build/Build/Products/Release/Scintilla.framework" "$PROJECT_ROOT/Frameworks/"

echo "--- Generating Xcode Project ---"
cd "$PROJECT_ROOT"
xcodegen generate

echo "--- Done! Open MacPad.xcodeproj to begin ---"
