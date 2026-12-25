//
//  UITableView+Extensions.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

extension UITableView {
    /// Registers a cell whose nib and reuse identifier both match its class name.
    func register<Cell: UITableViewCell>(_ cellType: Cell.Type) {
        let name = String(describing: cellType)
        register(UINib(nibName: name, bundle: nil), forCellReuseIdentifier: name)
    }

    func dequeueReusableCell<Cell: UITableViewCell>(for indexPath: IndexPath) -> Cell {
        let name = String(describing: Cell.self)
        guard let cell = dequeueReusableCell(withIdentifier: name, for: indexPath) as? Cell else {
            fatalError("\(name) is not registered in the table view")
        }
        return cell
    }
}
