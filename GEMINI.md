# MacPad Project Instructions

## Overview
MacPad is a native macOS text editor using the Cocoa ScintillaFramework. It follows a code-only (non-Storyboard) AppKit architecture.

## Architectural Mandates

### 1. Build Process
- **Tooling**: Use `xcodegen` and the provided `setup.sh`.
- **Scintilla**: The framework must be compiled from source using `xcodebuild` (refer to `setup.sh`) and linked from the `Frameworks/` directory.

### 2. Editor Component
- **Subclassing**: Always use `MacPadScintillaView` (subclass of `ScintillaView`).
- **Event Handling**: `MacPadScintillaView` must explicitly `unregisterDraggedTypes()` and return empty drag operations to prevent IPC conflicts with the main window.

### 3. Drag-and-Drop
- **Implementation**: Managed by `DropZoneView` (an overlay in `MainWindowController`).
- **Asynchronicity**: All file opening from drag-and-drop MUST be dispatched to the main thread asynchronously (`DispatchQueue.main.async`) to resolve IPC reentrancy issues.

### 4. Code Style
- **Pure Swift**: Prefer programmatic UI over Storyboards or XIBs.
- **Explicit Types**: When calling Scintilla's `message` API, use explicit type casting (e.g., `UInt32`, `UInt`, `Int`) to avoid compiler ambiguity.

## Key Files
- `setup.sh`: Automated build and project generation.
- `project.yml`: XcodeGen target definitions.
- `Sources/EditorViewController.swift`: Scintilla integration and subclassing logic.
- `Sources/MainWindowController.swift`: Window management and asynchronous drop zone.
