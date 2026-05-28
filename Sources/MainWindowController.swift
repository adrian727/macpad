import Cocoa

class DropZoneView: NSView {
    var onURLsDropped: (([URL]) -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        registerForDraggedTypes([.fileURL])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        return .copy
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        return .copy
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let pboard = sender.draggingPasteboard
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL] {
            // Use async to let the dragging IPC complete before we start opening files
            DispatchQueue.main.async {
                self.onURLsDropped?(urls)
            }
            return true
        }
        return false
    }
    
    // Transparently pass through mouse events
    override func hitTest(_ point: NSPoint) -> NSView? {
        let hitView = super.hitTest(point)
        if hitView == self { return nil } // Pass through to views below
        return hitView
    }
}

class MainWindowController: NSWindowController, NSWindowDelegate {

    let tabViewController = NSTabViewController()
    var dropZoneView: DropZoneView!

    init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        super.init(window: window)
        
        window.center()
        window.title = "MacPad"
        window.delegate = self
        
        tabViewController.tabStyle = .toolbar
        window.contentViewController = tabViewController
        
        // Add drop zone on top of everything
        dropZoneView = DropZoneView(frame: window.contentView?.bounds ?? .zero)
        dropZoneView.autoresizingMask = [.width, .height]
        window.contentView?.addSubview(dropZoneView, positioned: .above, relativeTo: nil)
        
        dropZoneView.onURLsDropped = { [weak self] urls in
            for url in urls {
                self?.openFile(at: url)
            }
        }
        
        window.makeKeyAndOrderFront(nil)
        addNewTab()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func addNewTab(withContent content: String? = nil, title: String = "Untitled", url: URL? = nil) {
        let editorVC = EditorViewController()
        let tabItem = NSTabViewItem(viewController: editorVC)
        tabItem.label = title
        
        if let content = content {
            editorVC.setText(content)
        }
        
        editorVC.representedObject = url
        
        tabViewController.addTabViewItem(tabItem)
        tabViewController.selectedTabViewItemIndex = tabViewController.tabViewItems.count - 1
    }

    @objc func openDocument(_ sender: Any?) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        
        panel.begin { response in
            if response == .OK {
                for url in panel.urls {
                    self.openFile(at: url)
                }
            }
        }
    }

    func openFile(at url: URL) {
        let fileURL = url.isFileURL ? url : URL(fileURLWithPath: url.path)
        do {
            let data = try Data(contentsOf: fileURL)
            if let content = String(data: data, encoding: .utf8) {
                addNewTab(withContent: content, title: fileURL.lastPathComponent, url: fileURL)
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = "Error opening file"
            alert.informativeText = error.localizedDescription
            alert.runModal()
        }
    }

    @objc func saveDocument(_ sender: Any?) {
        let index = tabViewController.selectedTabViewItemIndex
        guard index >= 0 && index < tabViewController.tabViewItems.count,
              let currentVC = tabViewController.tabViewItems[index].viewController as? EditorViewController else { return }
        
        if let url = currentVC.representedObject as? URL {
            save(content: currentVC.getText(), to: url)
        } else {
            let panel = NSSavePanel()
            panel.begin { response in
                if response == .OK, let url = panel.url {
                    self.save(content: currentVC.getText(), to: url)
                    currentVC.representedObject = url
                    self.tabViewController.tabViewItems[self.tabViewController.selectedTabViewItemIndex].label = url.lastPathComponent
                }
            }
        }
    }

    func save(content: String, to url: URL) {
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            let alert = NSAlert()
            alert.messageText = "Error saving file"
            alert.informativeText = error.localizedDescription
            alert.runModal()
        }
    }

    @objc func closeCurrentTab() {
        let index = tabViewController.selectedTabViewItemIndex
        if index >= 0 && index < tabViewController.tabViewItems.count {
            if tabViewController.tabViewItems.count > 1 {
                tabViewController.removeTabViewItem(tabViewController.tabViewItems[index])
            } else {
                tabViewController.removeTabViewItem(tabViewController.tabViewItems[0])
                addNewTab()
            }
        }
    }
}
