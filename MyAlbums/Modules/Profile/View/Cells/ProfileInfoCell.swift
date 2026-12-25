//
//  ProfileInfoCell.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

final class ProfileInfoCell: UITableViewCell {
    @IBOutlet private weak var userNameLabel: UILabel!
    @IBOutlet private weak var userAddressLabel: UILabel!

    func configure(with userInfo: UserInfo) {
        userNameLabel.text = userInfo.name
        userAddressLabel.text = userInfo.address
    }
}
