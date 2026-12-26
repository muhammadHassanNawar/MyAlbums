//
//  StatePresenter.swift
//  MyAlbums
//

import UIKit

/// Shows full-screen states and banners inside a screen's own view, so they are still
/// there when another screen that covers this one is dismissed.
@MainActor
final class StatePresenter {
    private weak var container: UIView?
    private var stateView: StateView?
    private var bannerView: BannerView?
    private var undoTimer: Task<Void, Never>?
    var isShowingUndo: Bool { undoTimer != nil }

    init(container: UIView) {
        self.container = container
    }

    func showState(_ content: StateView.Content) {
        hideState()
        guard let container = container else { return }
        let view = StateView(content: content)
        view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(view)
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            view.topAnchor.constraint(equalTo: container.topAnchor),
            view.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        stateView = view
        UIAccessibility.post(notification: .screenChanged, argument: view)
    }

    func hideState() {
        stateView?.removeFromSuperview()
        stateView = nil
    }

    func showBanner(_ banner: BannerView) {
        hideBanner()
        guard let container = container else { return }
        banner.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            banner.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            banner.bottomAnchor.constraint(equalTo: container.safeAreaLayoutGuide.bottomAnchor)
        ])
        bannerView = banner
        UIAccessibility.post(notification: .layoutChanged, argument: banner)
    }

    /// Offers to take a change back for a few seconds, or for as long as VoiceOver is on.
    /// - Parameter onEnd: Runs when the offer is gone, so that the screen can show its own banner again.
    func showUndo(for change: UndoableChange, onUndo: @escaping () -> Void, onEnd: @escaping () -> Void) {
        let undo = StateView.Action(title: String(localized: "Undo")) { [weak self] in
            self?.hideBanner()
            onUndo()
            onEnd()
        }
        showBanner(BannerView(symbolName: "checkmark.circle", message: change.message, action: undo))
        undoTimer = Task { [weak self] in
            repeat {
                try? await Task.sleep(nanoseconds: 8_000_000_000)
            } while !Task.isCancelled && UIAccessibility.isVoiceOverRunning
            guard !Task.isCancelled else { return }
            self?.hideBanner()
            onEnd()
        }
    }

    func hideBanner() {
        undoTimer?.cancel()
        undoTimer = nil
        bannerView?.removeFromSuperview()
        bannerView = nil
    }

    /// Keeps existing content on screen and adds a banner. Without content, the error fills the screen.
    func showError(_ message: ErrorMessage, hasContent: Bool, onRetry: @escaping () -> Void) {
        guard hasContent else {
            showState(.error(message, onRetry: onRetry))
            return
        }
        showBanner(BannerView(symbolName: "exclamationmark.triangle",
                              message: message.title + ". " + message.suggestion,
                              action: StateView.Action(title: String(localized: "Try Again"), handler: onRetry)))
    }

    func hideAll() {
        hideState()
        hideBanner()
    }
}
