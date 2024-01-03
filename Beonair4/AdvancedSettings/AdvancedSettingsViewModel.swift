//
//  AdvancedSettingsViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class AdvancedSettingsViewModel {
    
    let cellId = "AdvancedSettingsTableViewCell"
    let title = NSLocalizedString("Advanced settings", comment: "")
    
    var items: [Any] = {
        let items: [String] = [
            "Item 1", "Item 2", "Item 3"
        ]
        return items
    }()
    
}
