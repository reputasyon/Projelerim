import Cocoa
import SwiftUI
import ServiceManagement
import ApplicationServices

// MARK: - Model

struct Project: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var path: String
    var panes: Int
}

final class Store: ObservableObject {
    @Published var projects: [Project] = [] { didSet { save() } }
    private let key = "projects_v1"

    init() { load() }

    func load() {
        if let d = UserDefaults.standard.data(forKey: key),
           let a = try? JSONDecoder().decode([Project].self, from: d) {
            projects = a
        }
    }
    func save() {
        if let d = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(d, forKey: key)
        }
    }
    func add(_ url: URL) {
        guard !projects.contains(where: { $0.path == url.path }) else { return }
        projects.append(Project(name: url.lastPathComponent, path: url.path, panes: 4))
    }
    func remove(_ p: Project) { projects.removeAll { $0.id == p.id } }
    func setPanes(_ p: Project, _ n: Int) {
        if let i = projects.firstIndex(where: { $0.id == p.id }) {
            projects[i].panes = max(1, min(6, n))
        }
    }
    func move(_ from: IndexSet, _ to: Int) { projects.move(fromOffsets: from, toOffset: to) }
}

// MARK: - Ghostty launcher

enum Launcher {
    static let bundleID = "com.mitchellh.ghostty"

    static func ensureAccessibility() -> Bool {
        if AXIsProcessTrusted() { return true }
        let opt = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(opt)
        return false
    }

    static func reveal(_ p: Project) {
        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: p.path)])
    }

    static func open(_ p: Project) {
        guard ensureAccessibility() else {
            let a = NSAlert()
            a.messageText = "Erişilebilirlik izni gerekiyor"
            a.informativeText = "Ghostty'de pane açabilmem için Sistem Ayarları → Gizlilik ve Güvenlik → Erişilebilirlik bölümünden “ProjectDock” uygulamasına izin ver. Açılan pencereden izni verdikten sonra tekrar dene."
            a.addButton(withTitle: "Ayarları Aç")
            a.addButton(withTitle: "Vazgeç")
            NSApp.activate(ignoringOtherApps: true)
            if a.runModal() == .alertFirstButtonReturn,
               let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
            return
        }

        let running = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
        let wasRunning = !running.isEmpty
        if let app = running.first {
            app.activate(options: [.activateAllWindows])
        } else if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
            let cfg = NSWorkspace.OpenConfiguration()
            cfg.activates = true
            NSWorkspace.shared.openApplication(at: url, configuration: cfg, completionHandler: nil)
        }

        let script = appleScript(path: p.path, panes: p.panes, fresh: !wasRunning)
        DispatchQueue.global(qos: .userInitiated).async {
            var err: NSDictionary?
            NSAppleScript(source: script)?.executeAndReturnError(&err)
            if let err = err { NSLog("AppleScript error: \(err)") }
        }
    }

    static func appleScript(path: String, panes: Int, fresh: Bool) -> String {
        let esc = path
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        let R  = "keystroke \"d\" using {command down}"               // split right
        let D  = "keystroke \"d\" using {command down, shift down}"   // split down
        let FL = "key code 123 using {command down, option down}"     // focus left
        let FR = "key code 124 using {command down, option down}"     // focus right

        var seq: [String]
        switch max(1, min(6, panes)) {
        case 1:  seq = []
        case 2:  seq = [R]
        case 3:  seq = [R, R]
        case 4:  seq = [R, FL, D, FR, D]                 // 2x2
        case 5:  seq = [R, FL, D, FR, D, D]              // sol 2 / sağ 3
        default: seq = [R, R, FL, FL, D, FR, D, FR, D]   // 2x3
        }

        var l: [String] = ["tell application \"System Events\""]
        if fresh {
            l.append("delay 1.6")
        } else {
            l.append("delay 0.35")
            l.append("keystroke \"n\" using {command down}")   // new window
            l.append("delay 0.7")
        }
        l.append("keystroke \"cd \\\"\(esc)\\\" && clear\"")
        l.append("key code 36")                                // return
        l.append("delay 0.4")
        for cmd in seq { l.append(cmd); l.append("delay 0.18") }
        l.append("end tell")
        return l.joined(separator: "\n")
    }
}

// MARK: - SwiftUI panel content

struct ProjectCell: View {
    let project: Project
    @ObservedObject var store: Store
    var onOpen: (Project) -> Void
    @State private var hover = false

    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(hover ? Color.accentColor.opacity(0.22) : Color.primary.opacity(0.06))
                Image(systemName: "folder.fill")
                    .font(.system(size: 23))
                    .foregroundColor(.accentColor)
            }
            .frame(height: 50)
            Text(project.name)
                .font(.system(size: 10.5))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity)
                .foregroundColor(.primary)
        }
        .contentShape(Rectangle())
        .onHover { hover = $0 }
        .onTapGesture { onOpen(project) }
        .onDrag {
            // Pane'e bırakınca hazır komut düşsün. Tırnak sadece boşluklu yolda.
            let p = project.path
            let text = p.contains(" ") ? "cd \"\(p)\"" : "cd \(p)"
            return NSItemProvider(object: text as NSString)
        }
        .help("\(project.path) · \(project.panes) pane")
        .contextMenu {
            Button("Ghostty'de Aç (\(project.panes) pane)") { onOpen(project) }
            Button("Finder'da Aç") { Launcher.reveal(project) }
            Divider()
            Menu("Pane sayısı") {
                ForEach(1...6, id: \.self) { n in
                    Button { store.setPanes(project, n) } label: {
                        if project.panes == n { Label("\(n) pane", systemImage: "checkmark") }
                        else { Text("\(n) pane") }
                    }
                }
            }
            Divider()
            Button("Kaldır", role: .destructive) { store.remove(project) }
        }
    }
}

struct ContentView: View {
    @ObservedObject var store: Store
    var onOpen: (Project) -> Void
    var onAdd: () -> Void
    var onQuit: () -> Void
    var onHoverChange: (Bool) -> Void
    @State private var loginEnabled = (SMAppService.mainApp.status == .enabled)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 7) {
                Image(systemName: "square.grid.2x2.fill").font(.system(size: 12)).foregroundColor(.accentColor)
                Text("ProjectDock").font(.system(size: 13, weight: .semibold))
                Spacer()
            }
            .padding(.horizontal, 12).padding(.top, 11).padding(.bottom, 7)

            Divider()

            if store.projects.isEmpty {
                Text("Henüz proje yok.\nAşağıdan “Proje Ekle” ile başla.")
                    .font(.system(size: 12)).foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 12).padding(.vertical, 14)
            } else {
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4),
                              alignment: .leading, spacing: 12) {
                        ForEach(store.projects) { p in
                            ProjectCell(project: p, store: store, onOpen: onOpen)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 12)
                }
                .frame(maxHeight: 340)
            }

            Divider()

            HStack(spacing: 12) {
                Button(action: onAdd) { Label("Proje Ekle", systemImage: "plus.circle") }
                    .buttonStyle(.plain)
                Spacer()
                Toggle("Girişte aç", isOn: $loginEnabled)
                    .toggleStyle(.checkbox)
                    .onChange(of: loginEnabled) { _, v in setLogin(v) }
            }
            .font(.system(size: 12))
            .padding(.horizontal, 12).padding(.vertical, 8)

            Divider()

            HStack {
                Text("İpucu: bir projeyi tutup pane'e sürükleyebilirsin")
                    .font(.system(size: 10)).foregroundColor(.secondary).lineLimit(1)
                Spacer()
                Button(action: onQuit) { Image(systemName: "power") }
                    .buttonStyle(.plain).foregroundColor(.secondary)
            }
            .padding(.horizontal, 12).padding(.vertical, 7)
        }
        .frame(width: 300)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.primary.opacity(0.08)))
        .onHover { onHoverChange($0) }
    }

    func setLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
        } catch { NSLog("login item error: \(error)") }
    }
}

// MARK: - Status bar hover view

final class HoverView: NSView {
    var onEnter: (() -> Void)?
    var onExit: (() -> Void)?
    var onClick: (() -> Void)?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach { removeTrackingArea($0) }
        addTrackingArea(NSTrackingArea(rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self, userInfo: nil))
    }
    override func mouseEntered(with e: NSEvent) { onEnter?() }
    override func mouseExited(with e: NSEvent)  { onExit?() }
    override func mouseDown(with e: NSEvent)    { onClick?() }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    let store = Store()
    var statusItem: NSStatusItem!
    var panel: NSPanel!
    var hosting: NSHostingView<ContentView>!
    var overStatus = false
    var overPanel = false
    var clickMonitor: Any?

    func applicationDidFinishLaunching(_ note: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let b = statusItem.button {
            if let glass = NSImage(named: "menubar") {
                glass.size = NSSize(width: 18, height: 18)
                glass.isTemplate = false   // cam logo renkli kalsın
                b.image = glass
            } else {
                b.image = NSImage(systemSymbolName: "square.grid.2x2.fill", accessibilityDescription: "ProjectDock")
                b.image?.isTemplate = true
            }
            let hv = HoverView(frame: b.bounds)
            hv.autoresizingMask = [.width, .height]
            hv.onEnter = { [weak self] in self?.enterStatus() }
            hv.onExit  = { [weak self] in self?.exitStatus() }
            hv.onClick = { [weak self] in self?.togglePanel() }
            b.addSubview(hv)
        }
        buildPanel()
    }

    func buildPanel() {
        let content = ContentView(
            store: store,
            onOpen:  { [weak self] p in self?.openProject(p) },
            onAdd:   { [weak self] in self?.addProject() },
            onQuit:  { NSApp.terminate(nil) },
            onHoverChange: { [weak self] inside in
                self?.overPanel = inside
                if !inside { self?.scheduleClose() }
            })
        hosting = NSHostingView(rootView: content)
        hosting.frame = NSRect(origin: .zero, size: hosting.fittingSize)

        let p = NSPanel(contentRect: hosting.frame,
                        styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        p.isFloatingPanel = true
        p.level = .popUpMenu
        p.hasShadow = true
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hidesOnDeactivate = false
        p.contentView = hosting
        panel = p
    }

    // MARK: hover/panel

    func enterStatus() { overStatus = true; showPanel() }
    func exitStatus()  { overStatus = false; scheduleClose() }
    func togglePanel() { panel.isVisible ? hidePanel() : showPanel() }

    func showPanel() {
        guard let b = statusItem.button, let win = b.window else { return }
        let size = hosting.fittingSize
        panel.setContentSize(size)
        let btn = win.convertToScreen(b.convert(b.bounds, to: nil))
        var origin = NSPoint(x: btn.midX - size.width / 2, y: btn.minY - size.height - 6)
        if let vf = win.screen?.visibleFrame {
            origin.x = max(vf.minX + 8, min(origin.x, vf.maxX - size.width - 8))
        }
        panel.setFrameOrigin(origin)
        panel.orderFrontRegardless()
        startMonitor()
    }

    func hidePanel() {
        panel.orderOut(nil)
        stopMonitor()
    }

    func scheduleClose() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            guard let self = self else { return }
            if !self.overStatus && !self.overPanel { self.hidePanel() }
        }
    }

    func startMonitor() {
        stopMonitor()
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.hidePanel()
        }
    }
    func stopMonitor() {
        if let m = clickMonitor { NSEvent.removeMonitor(m); clickMonitor = nil }
    }

    // MARK: actions

    func openProject(_ p: Project) {
        hidePanel()
        Launcher.open(p)
    }

    func addProject() {
        hidePanel()
        let op = NSOpenPanel()
        op.canChooseDirectories = true
        op.canChooseFiles = false
        op.allowsMultipleSelection = true
        op.prompt = "Ekle"
        op.message = "Favorilere eklenecek proje klasör(ler)ini seç"
        let gh = "\(NSHomeDirectory())/Documents/GitHub"
        if FileManager.default.fileExists(atPath: gh) {
            op.directoryURL = URL(fileURLWithPath: gh)
        }
        NSApp.activate(ignoringOtherApps: true)
        if op.runModal() == .OK {
            for u in op.urls { store.add(u) }
        }
    }
}

// MARK: - Entry point

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
