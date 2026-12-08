import AppKit
import SwiftUI
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var notchWindowController: NotchWindowController?
    private var statusItem: NSStatusItem?
    private let petStore = PetStore()
    private var displaySubmenu: NSMenu?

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
        menu.delegate = self

        menu.addItem(NSMenuItem(title: "Show/Hide Pet", action: #selector(togglePetVisibility), keyEquivalent: "p"))
        menu.addItem(NSMenuItem.separator())

        let displayItem = NSMenuItem(title: "Display", action: nil, keyEquivalent: "")
        let sub = NSMenu()
        displayItem.submenu = sub
        displaySubmenu = sub
        menu.addItem(displayItem)

        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Reset Pet", action: #selector(resetPet), keyEquivalent: "r"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit Nikkogotchi", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem?.menu = menu
    }

    /// Rebuild the Display submenu with the currently connected screens.
    private func rebuildDisplaySubmenu() {
        guard let sub = displaySubmenu else { return }
        sub.removeAllItems()

        let currentID = ScreenPreference.savedDisplayID
            ?? ScreenPreference.displayID(of: ScreenPreference.targetScreen)

        for screen in NSScreen.screens {
            guard let id = ScreenPreference.displayID(of: screen) else { continue }
            let name = screen.localizedName
            let item = NSMenuItem(title: name, action: #selector(selectDisplay(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = id
            item.state = (id == currentID) ? .on : .off
            sub.addItem(item)
        }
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

    @objc private func selectDisplay(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? CGDirectDisplayID else { return }
        ScreenPreference.save(displayID: id)
        notchWindowController?.moveToPreferredScreen()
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

// MARK: - NSMenuDelegate

extension AppDelegate: NSMenuDelegate {
    func menuNeedsUpdate(_ menu: NSMenu) {
        rebuildDisplaySubmenu()
    }
}
