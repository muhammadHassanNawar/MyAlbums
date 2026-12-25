//
//  AlbumCell.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

final class AlbumCell: UITableViewCell {
    @IBOutlet private weak var titleLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        accessibilityIdentifier = "AlbumCell"
    }

    func configure(title: String) {
        titleLabel.text = title
    }
}
