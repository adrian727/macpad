import Cocoa

class MacPadScintillaView: ScintillaView {
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        self.unregisterDraggedTypes()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.unregisterDraggedTypes()
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        return []
    }
    
    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        return []
    }
    
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        return false
    }
}

class EditorViewController: NSViewController {

    var scintillaView: MacPadScintillaView!
    private var pendingText: String?

    override func loadView() {
        self.view = NSView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        scintillaView = MacPadScintillaView(frame: self.view.bounds)
        scintillaView.autoresizingMask = [.width, .height]
        self.view.addSubview(scintillaView)
        
        setupScintilla()
        
        // Apply pending text if it was set before the view was loaded
        if let text = pendingText {
            scintillaView.setString(text)
            pendingText = nil
        } else {
            // Set default sample text if nothing is pending
            scintillaView.setString("// Welcome to MacPad\nfunc hello() {\n    print(\"Hello Scintilla!\")\n}\n")
        }
    }

    private func setupScintilla() {
        // Line numbers margin
        scintillaView.message(UInt32(SCI_SETMARGINTYPEN), wParam: UInt(0), lParam: Int(SC_MARGIN_NUMBER))
        scintillaView.message(UInt32(SCI_SETMARGINWIDTHN), wParam: UInt(0), lParam: Int(40))
        
        // Use a nice monospaced font
        let fontName = "Menlo"
        let fontSize = 14
        if let fontNamePtr = (fontName as NSString).utf8String {
            scintillaView.message(UInt32(SCI_STYLESETFONT), wParam: UInt(STYLE_DEFAULT), lParam: Int(bitPattern: fontNamePtr))
        }
        scintillaView.message(UInt32(SCI_STYLESETSIZE), wParam: UInt(STYLE_DEFAULT), lParam: Int(fontSize))
        
        // Clear styles and apply default
        scintillaView.message(UInt32(SCI_STYLECLEARALL), wParam: UInt(0), lParam: Int(0))
    }
    
    func getText() -> String {
        return scintillaView?.string() ?? pendingText ?? ""
    }
    
    func setText(_ text: String) {
        if isViewLoaded {
            scintillaView.setString(text)
        } else {
            pendingText = text
        }
    }
}
