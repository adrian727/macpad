# MacPad

MacPad is a "Notepad++" style text editor prototype for macOS, built using the native **ScintillaFramework** (Cocoa port). It features a modern, tabbed interface and leverages the powerful Scintilla editing component for performance and flexibility.

## Features

- **Native Scintilla Integration**: Uses the official Cocoa port of the Scintilla editing component.
- **Tabbed Interface**: Manage multiple documents easily with a native `NSTabViewController` implementation.
- **Drag-and-Drop Support**: Drag any text file from Finder onto the window to open it in a new tab.
- **Automated Build System**: Includes a `setup.sh` script that automates the downloading and compilation of the C++ Scintilla source.
- **Standard Menu Actions**: Full support for New, Open, Save, and Close Tab actions via the main menu and standard macOS shortcuts.
- **Line Numbers & Custom Fonts**: Native support for margins and monospaced font configuration.

## Getting Started

### Prerequisites

- **Xcode 13+**
- **Homebrew** (to install `xcodegen`)

### Installation & Setup

1. **Clone the repository**:
   ```bash
   git clone git@github.com:adrian727/macpad.git
   cd macpad
   ```

2. **Run the setup script**:
   This script will install dependencies, fetch the Scintilla source, compile the framework, and generate the Xcode project.
   ```bash
   chmod +x setup.sh
   ./setup.sh
   ```

3. **Open the project**:
   ```bash
   open MacPad.xcodeproj
   ```

4. **Build and Run**:
   Press `Cmd + R` in Xcode to launch MacPad.

## Architecture

- **AppDelegate.swift**: Manages the application lifecycle and programmatically constructs the main menu.
- **MainWindowController.swift**: Handles the main window, tab management, and high-level drag-and-drop orchestration.
- **EditorViewController.swift**: Wraps the `ScintillaView` and provides a Swift-friendly API for text manipulation and styling.
- **ScintillaFramework**: Linked as a local dependency in the `Frameworks/` directory.

## License

This project is open-source. Scintilla is licensed under the Scintilla License.
