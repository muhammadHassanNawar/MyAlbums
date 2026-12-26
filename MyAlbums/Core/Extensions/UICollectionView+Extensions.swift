//
//  UICollectionView+Extensions.swift
//  MyAlbums
//

import UIKit

extension UICollectionView {
    /// Registers a cell whose reuse identifier matches its class name.
    func register<Cell: UICollectionViewCell>(_ cellType: Cell.Type) {
        register(cellType, forCellWithReuseIdentifier: String(describing: cellType))
    }

    func dequeueReusableCell<Cell: UICollectionViewCell>(for indexPath: IndexPath) -> Cell {
        let name = String(describing: Cell.self)
        guard let cell = dequeueReusableCell(withReuseIdentifier: name, for: indexPath) as? Cell else {
            fatalError("\(name) is not registered in the collection view")
        }
        return cell
    }
}
