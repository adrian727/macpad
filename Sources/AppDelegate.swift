import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    var mainWindowController: MainWindowController?

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        setupMenu()
        
        NSApp.setActivationPolicy(.regular)
        
        let controller = MainWindowController()
        self.mainWindowController = controller
        controller.showWindow(self)
        
        NSApp.activate(ignoringOtherApps: true)
    }

    func setupMenu() {
        let mainMenu = NSMenu()
        
        // App Menu
        let appMenu = NSMenu()
        let appMenuItem = NSMenuItem()
        appMenuItem.submenu = appMenu
        appMenu.addItem(NSMenuItem(title: "Quit MacPad", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        mainMenu.addItem(appMenuItem)
        
        // File Menu
        let fileMenu = NSMenu(title: "File")
        let fileMenuItem = NSMenuItem()
        fileMenuItem.submenu = fileMenu
        
        fileMenu.addItem(NSMenuItem(title: "New", action: #selector(newDocument(_:)), keyEquivalent: "n"))
        fileMenu.addItem(NSMenuItem(title: "Open...", action: #selector(openDocument(_:)), keyEquivalent: "o"))
        fileMenu.addItem(NSMenuItem(title: "Save", action: #selector(saveDocument(_:)), keyEquivalent: "s"))
        fileMenu.addItem(NSMenuItem.separator())
        fileMenu.addItem(NSMenuItem(title: "Close Tab", action: #selector(closeTab(_:)), keyEquivalent: "w"))
        
        mainMenu.addItem(fileMenuItem)
        NSApp.mainMenu = mainMenu
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
    
    @objc func newDocument(_ sender: Any?) {
        mainWindowController?.addNewTab()
    }
    
    @objc func openDocument(_ sender: Any?) {
        mainWindowController?.openDocument(sender)
    }
    
    @objc func saveDocument(_ sender: Any?) {
        mainWindowController?.saveDocument(sender)
    }
    
    @objc func closeTab(_ sender: Any?) {
        mainWindowController?.closeCurrentTab()
    }
}
