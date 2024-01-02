//
//  Modes.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

enum Mode:String, CaseIterable,Codable  {
    case listen,speak,translate
    
    
    var displayName:String {
        switch self {
        case .listen:
            return NSLocalizedString("Listen", comment: "")
        case .speak:
            return NSLocalizedString("Speak", comment: "")
        case .translate:
            return NSLocalizedString("Translate", comment: "")
        }
    }
    
}
