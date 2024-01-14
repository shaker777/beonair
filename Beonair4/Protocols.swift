//
//  Protocols.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 13.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

protocol Loadable {
    func showHUD(mode: HudMode, autoHide:Bool, text: String?)
    func hideHUD()
}
