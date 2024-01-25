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
    
    let title = NSLocalizedString("Voting details", comment: "")
    let cellId = "VotingDetailCell"
    
    var sectionTitles:[String] = []
    var yesAnswers:[String] = []
    var noAnswers:[String] = []
    var abstainAnswers:[String] = []
        
    var voting:VotingModel?
    
    func setupData() {
        guard let voting = self.voting else {return}
        sectionTitles = [
            NSLocalizedString("Answered yea", comment: ""),
            NSLocalizedString("Answered nay", comment: ""),
        ]
        if voting.answerType {
            sectionTitles.append(NSLocalizedString("Abstained", comment: ""))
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
