//
//  MainWireFrame.swift
//  myAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

protocol MainWireFrameProtocol {
    var parentNavigationController: UINavigationController? { get }
}

class MainWireFrame: MainWireFrameProtocol {
    var parentNavigationController: UINavigationController?
}
