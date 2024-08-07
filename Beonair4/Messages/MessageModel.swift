//
//  MessageModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 19.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

struct MessageModel:DictionaryConvertor {
    let id = "message"
    let uid:String = UUID().uuidString
    let timestamp:Double = Date().timeIntervalSince1970
    var isFavorite:Bool = false
    
    var name:String?
    var message:String?
}
