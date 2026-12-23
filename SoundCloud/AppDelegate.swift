//
//  AppDelegate.swift
//  SoundCloud
//

import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let player = PlayerController()
    private var windowController: MainWindowController!
    private var isLeaving = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        windowController = MainWindowController(player: player)
        windowController.showWindow(nil)
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard !isLeaving else { return .terminateLater }
        isLeaving = true
        windowController?.window?.orderOut(nil)
        Task { @MainActor in
            await player.fadeOut()
            sender.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            windowController.showWindow(nil)
        }
        return true
    }
}
