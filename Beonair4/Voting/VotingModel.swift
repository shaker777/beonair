//
//  VotingModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 21.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

struct VotingModel {
    let id:String = UUID().uuidString
    let timestamp:Double = Date().timeIntervalSince1970
    var isAnonymous:Bool = false
    var answerType:Bool = false
    var question:String?
    var isFinished:Bool = false
    var answers:[VotingAnswerModel] = []
    var numberOfListeners = 0
}
