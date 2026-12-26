//
//  UITableView+Extensions.swift
//  MyAlbums
//

import UIKit

extension UITableView {
    /// Registers a cell whose reuse identifier matches its class name.
    func register<Cell: UITableViewCell>(_ cellType: Cell.Type) {
        register(cellType, forCellReuseIdentifier: String(describing: cellType))
    }

    func dequeueReusableCell<Cell: UITableViewCell>(for indexPath: IndexPath) -> Cell {
        let name = String(describing: Cell.self)
        guard let cell = dequeueReusableCell(withIdentifier: name, for: indexPath) as? Cell else {
            fatalError("\(name) is not registered in the table view")
        }
        return cell
    }
}
