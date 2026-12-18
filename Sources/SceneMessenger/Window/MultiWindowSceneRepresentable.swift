/*
 MultiWindowSceneRepresentable.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/07/09.
 
*/

import SwiftUI

@MainActor final class MultiWindowSceneRepresentable: NSObject {
    var windows = [NSWindow]()
    var closeAction: () -> Void

    init(closeAction: @escaping () -> Void) {
        self.closeAction = closeAction
    }

    func open(windows makeWindows: () -> [NSWindow]) {
        guard windows.isEmpty else { return }
        windows = makeWindows()
        windows.forEach { window in
            window.isReleasedWhenClosed = false
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(windowWillClose(_:)),
                name: NSWindow.willCloseNotification,
                object: window
            )
            window.center()
            window.orderFrontRegardless()
        }
    }

    func close() {
        let presentedWindows = windows
        windows = []
        presentedWindows.forEach { $0.close() }
    }

    func reopen(windows makeWindows: () -> [NSWindow]) {
        close()
        open(windows: makeWindows)
    }

    @objc private func windowWillClose(_ notification: Notification) {
        guard let closingWindow = notification.object as? NSWindow else { return }
        NotificationCenter.default.removeObserver(self, name: NSWindow.willCloseNotification, object: closingWindow)
        if windows.contains(closingWindow) {
            windows.removeAll { $0 === closingWindow }
            closeAction()
        }
    }
}
