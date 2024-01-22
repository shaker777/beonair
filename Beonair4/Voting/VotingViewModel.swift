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
    
    let title = NSLocalizedString("Voting", comment: "")
    let votingResultsTitle = NSLocalizedString("Voting results", comment: "")
    let questionTitle = NSLocalizedString("Question", comment: "")
    let anonymousTitle = NSLocalizedString("Anonymous voting", comment: "")
    let answersTitle = NSLocalizedString("Possible answers", comment: "")
    let answer1Title = NSLocalizedString("Yea/Nay", comment: "")
    let answer2Title = NSLocalizedString("Yea/Nay/Abstain", comment: "")
    let startButtonTitle = NSLocalizedString("Start", comment: "")
    
    var votings:[VotingModel] = []
    var voting = VotingModel()
    
    func startVoting() {
        print(voting)
    }
}
