//
//  VotingDetailsViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 25.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class VotingDetailsViewModel:NSObject {
    override init () {
        super.init()
    }
    
    let title = String(localized: "Voting details")
    let cellId = "VotingDetailCell"
    
    var sectionTitles:[String] = []
    var yesAnswers:[String] = []
    var noAnswers:[String] = []
    var abstainAnswers:[String] = []
        
    var voting:VotingModel?
    
    func setupData() {
        guard let voting = self.voting else {return}
        sectionTitles = [
            String(localized: "Answered yea"),
            String(localized: "Answered nay"),
        ]
        if voting.answerType == true {
            sectionTitles.append(String(localized: "Abstained"))
        }
        
        voting.answers.forEach{item in
            if let name = item.name {
                if item.answer == 0 {
                    yesAnswers.append(name)}
                if item.answer == 1 {
                    noAnswers.append(name)}
                if item.answer == 2 {
                    abstainAnswers.append(name)}
            }
        }
    }
}
