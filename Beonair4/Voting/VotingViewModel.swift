//
//  VotingViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 21.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class VotingViewModel:NSObject {
    override init () {
        super.init()
    }
    
    let title = String(localized: "Voting")
    let votingResultsTitle = String(localized: "Voting results")
    let questionTitle = String(localized: "Question")
    let anonymousTitle = String(localized: "Anonymous voting")
    let answersTitle = String(localized: "Possible answers")
    let answer1Title = String(localized: "Yea/Nay")
    let answer2Title = String(localized: "Yea/Nay/Abstain")
    let startButtonTitle = String(localized: "Start")
    
    var votings:[VotingModel] = []
    var voting = VotingModel()
    
    var delegate:VotingDelegate?
    
    func startVoting() {
        if let del = self.delegate {
            self.voting.votingID = votings.count
            self.votings.append(self.voting)
            del.sendVoting(self.voting)
        }
    }
}
