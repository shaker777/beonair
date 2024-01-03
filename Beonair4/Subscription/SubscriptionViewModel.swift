//
//  SubscriptionViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class SubscriptionViewModel {
    let cellId = "SubscriptionTableViewCell"
    let title = NSLocalizedString("Subscription", comment: "")
    
    var items: [Any] = {
        let items: [String] = [
            "Item 1", "Item 2"
        ]
        return items
    }()
}
