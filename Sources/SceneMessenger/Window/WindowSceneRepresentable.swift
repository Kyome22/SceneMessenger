/*
 WindowSceneRepresentable.swift
 SceneMessenger

 Created by Takuto Nakamura on 2024/12/10.
 
*/

import SwiftUI

@MainActor final class WindowSceneRepresentable: NSObject {
    var window: NSWindow?
    var closeAction: () -> Void

    init(closeAction: @escaping () -> Void) {
        self.closeAction = closeAction
    }

    func open(window makeWindow: () -> NSWindow?) {
        guard window == nil, let newWindow = makeWindow() else { return }
        window = newWindow
        newWindow.isReleasedWhenClosed = false
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(windowWillClose(_:)),
            name: NSWindow.willCloseNotification,
            object: newWindow
        )
        newWindow.center()
        newWindow.orderFrontRegardless()
    }

    func close() {
        let presentedWindow = window
        window = nil
        presentedWindow?.close()
    }

    func reopen(window makeWindow: () -> NSWindow?) {
        close()
        open(window: makeWindow)
    }

    @objc private func windowWillClose(_ notification: Notification) {
        guard let closingWindow = notification.object as? NSWindow else { return }
        NotificationCenter.default.removeObserver(self, name: NSWindow.willCloseNotification, object: closingWindow)
        if closingWindow === window {
            window = nil
            closeAction()
        }
    }
}
