//
//  ViewSearch.swift
//  MyAlbumsTests
//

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
}
