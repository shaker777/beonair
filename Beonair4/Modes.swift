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
            return String(localized: "Listen")
        case .speak:
            return String(localized: "Speak")
        case .translate:
            return String(localized: "Translate")
        }
    }
}
