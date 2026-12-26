//
//  UILabel+Extensions.swift
//  MyAlbums
//

import UIKit

extension UILabel {
    /// A centred label that grows with the user's text size and never cuts its text.
    static func multiline(_ text: String, style: UIFont.TextStyle) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }
}
