//
//  UICollectionView+Extensions.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

extension UICollectionView {
    /// Registers a cell whose nib and reuse identifier both match its class name.
    func register<Cell: UICollectionViewCell>(_ cellType: Cell.Type) {
        let name = String(describing: cellType)
        register(UINib(nibName: name, bundle: nil), forCellWithReuseIdentifier: name)
    }

    func dequeueReusableCell<Cell: UICollectionViewCell>(for indexPath: IndexPath) -> Cell {
        let name = String(describing: Cell.self)
        guard let cell = dequeueReusableCell(withReuseIdentifier: name, for: indexPath) as? Cell else {
            fatalError("\(name) is not registered in the collection view")
        }
        return cell
    }
}
