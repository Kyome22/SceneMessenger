import SwiftUI

final class CustomWindow: NSWindow, NSWindowDelegate {
    private let keyState = WindowKeyState()

    init<Content: View>(@ViewBuilder content: () -> Content) {
        super.init(
            contentRect: .zero,
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        level = .floating
        collectionBehavior = [.canJoinAllSpaces]
        alphaValue = .zero
        contentView = NSHostingView(rootView: content().environment(keyState))
        delegate = self
    }

    func windowDidBecomeKey(_ notification: Notification) {
        keyState.isKey = true
    }

    func windowDidResignKey(_ notification: Notification) {
        keyState.isKey = false
    }

    override func orderFrontRegardless() {
        super.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
            context.allowsImplicitAnimation = true
            animator().alphaValue = 1.0
        } completionHandler: {
            MainActor.assumeIsolated {
                self.makeKey()
            }
        }
    }

    override func close() {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
            context.allowsImplicitAnimation = true
            animator().alphaValue = .zero
        } completionHandler: {
            MainActor.assumeIsolated {
                super.close()
            }
        }
    }
}
