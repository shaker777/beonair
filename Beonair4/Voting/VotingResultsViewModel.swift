//
//  VotingResultsViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 23.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class VotingResultsViewModel:NSObject {
    override init () {
        super.init()
    }
    
    let title = NSLocalizedString("Voting results", comment: "")
    let cellId = "VotingResultCell"
    
    // MOCKUP
    
    var votings:[VotingModel] = [
        VotingModel.init(isAnonymous: false, answerType: false, question: "First question. Some long text here about this event.", isFinished: false, answers: [
            VotingAnswerModel(votingId: 0, answer: 0),
            VotingAnswerModel(votingId: 0, answer: 1),
            VotingAnswerModel(votingId: 0, answer: 1),
            VotingAnswerModel(votingId: 0, answer: 1)], numberOfListeners: 4),
        VotingModel.init(isAnonymous: true, answerType: true, question: "Second question. Anonymous voting with abstain option. Long text here for testing user interface", isFinished: false, answers: [
            VotingAnswerModel(votingId: 1, answer: 0),
            VotingAnswerModel(votingId: 1, answer: 1),
            VotingAnswerModel(votingId: 1, answer: 1),
            VotingAnswerModel(votingId: 1, answer: 0),
            VotingAnswerModel(votingId: 1, answer: 0),
            VotingAnswerModel(votingId: 1, answer: 2)],numberOfListeners: 6)
    ]
}
