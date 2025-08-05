//
//  monitoreSleepApp.swift
//  monitoreSleep
//
//  Created by emami-24 on 06.03.25.
//

import SwiftUI

@main
struct monitoreSleepApp: App {
#if os(macOS)
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegateÏ
#endif
    var body: some Scene {
           // Keine WindowGroup, damit sich kein Fenster öffnet
           Settings { EmptyView() }
       }
}

#if os(macOS)
class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    private var statusItem: NSStatusItem!
    private var popOver: NSPopover!
    private var viewModel: WebSocketManager!
    
    @MainActor
    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        self.viewModel = WebSocketManager()
        if let statusButton = statusItem.button {
            statusButton.image = NSImage(systemSymbolName: "lasso.badge.sparkles",accessibilityDescription: "xmark")
            statusButton.action = #selector(togglePopover)
        }
        self.popOver = NSPopover()
        self.popOver.contentSize = NSSize(width: 250, height: 250)
        self.popOver.behavior = .transient
        self.popOver.contentViewController = NSHostingController(rootView: ContentView().environmentObject(viewModel))
    }
    @objc func togglePopover() {
        if let button = statusItem.button {
            if popOver.isShown {
                self.popOver.performClose(nil)
            } else {
                popOver.show(relativeTo: button.bounds, of: button, preferredEdge: NSRectEdge.minY)
            }
        }
    }
}
#endif
