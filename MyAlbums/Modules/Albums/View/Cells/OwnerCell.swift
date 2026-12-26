//
//  OwnerCell.swift
//  MyAlbums
//

import UIKit

/// Shows who the demo albums belong to.
final class OwnerCell: UITableViewCell {
    private let nameLabel = UILabel.multiline("", style: .title3)
    private let addressLabel = UILabel.multiline("", style: .subheadline)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        addressLabel.textColor = .secondaryLabel
        [nameLabel, addressLabel].forEach { $0.textAlignment = .natural }

        let stackView = UIStackView(arrangedSubviews: [nameLabel, addressLabel])
        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        let margins = contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    func configure(with owner: UserInfo) {
        nameLabel.text = owner.name
        addressLabel.text = owner.address
    }
}
