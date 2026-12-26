//
//  UINavigationItem+Extensions.swift
//  MyAlbums
//

import UIKit

extension UINavigationItem {
    /// Shows the search bar below the title on every device.
    func keepSearchBarStacked() {
        if #available(iOS 16.0, *) {
            preferredSearchBarPlacement = .stacked
        }
    }
}
