//
//  VotingModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 21.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

struct VotingModel: DictionaryConvertor {
    var votingID:Int?
    var anonymous:Bool = false
    var answerType:Bool = false
    var questionText:String?
    var id = "votingData"
    var isFinished:Bool = false
    var answers:[VotingAnswerModel] = []
    var numberOfListeners = 0
    var ip:String = ""
    let uid:String = UUID().uuidString
    let timestamp:Double = Date().timeIntervalSince1970
    
    var yesCount:Int = 0
    var noCount:Int = 0
    var refrainCount:Int = 0
}
