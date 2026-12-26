//
//  ViewSearch.swift
//  MyAlbumsTests
//

import Testing
import UIKit

extension UIView {
    func find<View: UIView>(_ type: View.Type) -> View? {
        findAll(type).first
    }

    /// All visible subviews of a type, at any depth.
    func findAll<View: UIView>(_ type: View.Type) -> [View] {
        guard !isHidden else { return [] }
        let match = (self as? View).map { [$0] } ?? []
        return match + subviews.flatMap { $0.findAll(type) }
    }

    /// Presses the visible button with this title, as a tap would.
    func tapButton(titled title: String, sourceLocation: SourceLocation = #_sourceLocation) throws {
        let button = findAll(UIButton.self).first { $0.configuration?.title == title }
        try #require(button, sourceLocation: sourceLocation).sendActions(for: .primaryActionTriggered)
    }
}
