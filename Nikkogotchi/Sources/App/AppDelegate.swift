import AppKit
import SwiftUI
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var notchWindowController: NotchWindowController?
    private var statusItem: NSStatusItem?
    private let petStore = PetStore()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
        setupNotchWindow()
    }

    func applicationWillTerminate(_ notification: Notification) {
        petStore.save()
    }

    // MARK: - Menu Bar

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "hare.fill", accessibilityDescription: "Nikkogotchi")
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Show/Hide Pet", action: #selector(togglePetVisibility), keyEquivalent: "p"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Reset Pet", action: #selector(resetPet), keyEquivalent: "r"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit Nikkogotchi", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem?.menu = menu
    }

    // MARK: - Notch Window

    private func setupNotchWindow() {
        notchWindowController = NotchWindowController(petStore: petStore)
        notchWindowController?.showWindow(nil)
    }

    // MARK: - Actions

    @objc private func togglePetVisibility() {
        if let window = notchWindowController?.window {
            if window.isVisible {
                window.orderOut(nil)
            } else {
                window.orderFront(nil)
            }
        }
    }

    @objc private func resetPet() {
        let alert = NSAlert()
        alert.messageText = "Reset Pet?"
        alert.informativeText = "This will start a new pet from an egg. Your current pet will be lost."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Reset")
        alert.addButton(withTitle: "Cancel")

        if alert.runModal() == .alertFirstButtonReturn {
            petStore.reset()
        }
    }

    @objc private func quitApp() {
        petStore.save()
        NSApplication.shared.terminate(nil)
    }
}
