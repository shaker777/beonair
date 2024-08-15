//
//  VotingAnswerModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 23.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

struct VotingAnswerModel: DictionaryConvertor {
    var votingID:Int?
    var answer:Int?
    var name:String?
    let id:String = "votingAnswer"
    var ip:String = ""
}
