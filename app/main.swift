import AppKit
import Carbon.HIToolbox
import ServiceManagement
import WebKit

final class Panel: NSPanel {
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { orderOut(nil) }
}

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate, WKNavigationDelegate, WKScriptMessageHandler {
    var panel: Panel!
    var web: WKWebView!
    var item: NSStatusItem!
    var hotKey: EventHotKeyRef?
    let login = NSMenuItem(title: "登录时自动启动", action: #selector(toggleLogin), keyEquivalent: "")

    func applicationDidFinishLaunching(_ n: Notification) {
        buildMainMenu()
        buildPanel()
        buildStatusItem()
        registerHotKey()
        show()
    }

    func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows: Bool) -> Bool { show(); return false }

    // 没有主菜单时，输入框里的复制、粘贴、全选快捷键不会生效。
    func buildMainMenu() {
        let main = NSMenu(), edit = NSMenu(title: "编辑"), holder = NSMenuItem()
        edit.addItem(withTitle: "撤销", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "剪切", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "复制", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "粘贴", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "全选", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        edit.addItem(withTitle: "关闭窗口", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        holder.submenu = edit
        main.addItem(NSMenuItem())
        main.addItem(holder)
        NSApp.mainMenu = main
    }

    func buildPanel() {
        panel = Panel(contentRect: NSRect(x: 0, y: 0, width: 620, height: 760),
                      styleMask: [.titled, .closable, .resizable, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.title = "小鹤辅码字典"
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        panel.minSize = NSSize(width: 420, height: 420)
        panel.center()
        panel.setFrameAutosaveName("main")
        // 搜索框会自行处理 Esc，窗口收不到，所以由页面通知关闭；输入法组字时 Esc 留给输入法。
        let conf = WKWebViewConfiguration()
        conf.userContentController.add(self, name: "esc")
        conf.userContentController.addUserScript(WKUserScript(source: "addEventListener('keydown',e=>{if(e.key==='Escape'&&!e.isComposing&&e.keyCode!==229){e.preventDefault();webkit.messageHandlers.esc.postMessage(0)}},true)", injectionTime: .atDocumentStart, forMainFrameOnly: true))
        web = WKWebView(frame: panel.contentLayoutRect, configuration: conf)
        web.navigationDelegate = self
        web.autoresizingMask = [.width, .height]
        panel.contentView = web
        let dir = Bundle.main.resourceURL!.appendingPathComponent("web")
        web.loadFileURL(dir.appendingPathComponent("index.html"), allowingReadAccessTo: dir)
    }

    func buildStatusItem() {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.title = "辅"
        item.button?.toolTip = "小鹤辅码字典（⌃⌥F）"
        let menu = NSMenu()
        menu.delegate = self
        let open = NSMenuItem(title: "打开字典", action: #selector(show), keyEquivalent: "f")
        open.keyEquivalentModifierMask = [.control, .option]
        menu.addItem(open)
        menu.addItem(login)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "退出", action: #selector(NSApplication.terminate(_:)), keyEquivalent: ""))
        open.target = self
        login.target = self
        item.menu = menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) { login.state = SMAppService.mainApp.status == .enabled ? .on : .off }

    @objc func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() } else { try SMAppService.mainApp.register() }
        } catch { alert("设置失败", error.localizedDescription) }
    }

    func registerHotKey() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, ctx in
            Unmanaged<App>.fromOpaque(ctx!).takeUnretainedValue().toggle()
            return noErr
        }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), nil)
        let status = RegisterEventHotKey(UInt32(kVK_ANSI_F), UInt32(controlKey | optionKey),
                                         EventHotKeyID(signature: 0x46555A44, id: 1), GetApplicationEventTarget(), 0, &hotKey)
        if status != noErr { alert("快捷键 ⌃⌥F 注册失败", "它可能已被其他应用占用。仍可从菜单栏的“辅”打开字典。") }
    }

    func alert(_ title: String, _ text: String) {
        let a = NSAlert()
        a.messageText = title
        a.informativeText = text
        a.runModal()
    }

    // 窗口在前台时再按一次隐藏；窗口可见但焦点在别处时，先把焦点移回搜索框。
    func toggle() {
        if panel.isVisible && panel.isKeyWindow { panel.orderOut(nil) } else { show() }
    }

    @objc func show() {
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(web)
        focusSearch()
    }

    func focusSearch() {
        web.evaluateJavaScript("scrollTo(0,0);document.getElementById('q')?.focus();document.getElementById('q')?.select()")
    }

    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) { panel.orderOut(nil) }

    func webView(_ w: WKWebView, didFinish n: WKNavigation!) { focusSearch() }
}

// 命令行开启登录时自动启动：FuzhuDict --enable-login
if CommandLine.arguments.contains("--enable-login") {
    do { try SMAppService.mainApp.register() } catch { print("失败：\(error)") }
    print("status \(SMAppService.mainApp.status.rawValue)（1 为已启用，2 为待系统设置批准）")
    exit(SMAppService.mainApp.status == .enabled ? 0 : 1)
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
