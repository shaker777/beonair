//
//  MenuViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class MenuViewModel {
    func appName() -> String {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as! String
    }
    
    var items: [Any] = {
        let items: [String] = [
            NSLocalizedString("Listen", comment: ""),
            NSLocalizedString("Speak", comment: ""),
            NSLocalizedString("Translate", comment: "")
        ]
        return items
    }()
}
