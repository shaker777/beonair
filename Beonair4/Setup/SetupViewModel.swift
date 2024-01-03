//
//  SetupViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class SetupViewModel {
    let cellId = "SetupTableViewCell"
    var mode: Mode = .listen
    let startButtonTitle = NSLocalizedString("Start", comment: "")
    
    var items: [Any] = {
        let items: [String] = [
            NSLocalizedString("item 1", comment: ""),
            NSLocalizedString("item 2", comment: "")
        ]
        return items
    }()
}
