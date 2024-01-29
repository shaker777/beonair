//
//  MenuViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import BeonairCore

class MenuViewModel {
    func appName() -> String {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as! String
    }
    
    var items: [BeonairCoreMode] = {
        return [.listen, .speak, .translate]
    }()
}
