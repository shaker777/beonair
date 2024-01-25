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
        VotingModel.init(isAnonymous: false, answerType: true, question: "First question. Some long text here about this event.", isFinished: false, answers: [
            VotingAnswerModel(votingId: 0, answer: 0, name: "Alex"),
            VotingAnswerModel(votingId: 0, answer: 0, name: "Vladimir"),
            VotingAnswerModel(votingId: 0, answer: 0, name: "Bob"),
            VotingAnswerModel(votingId: 0, answer: 1, name: "Felix"),
            VotingAnswerModel(votingId: 0, answer: 1, name: "Mike"),
            VotingAnswerModel(votingId: 0, answer: 1, name: "Maria"),
            VotingAnswerModel(votingId: 0, answer: 2, name: "Sergei")],
            numberOfListeners: 7),
        VotingModel.init(isAnonymous: true, answerType: true, question: "Second question. Anonymous voting with abstain option. Long text here for testing user interface", isFinished: false, answers: [
            VotingAnswerModel(votingId: 1, answer: 0, name: nil),
            VotingAnswerModel(votingId: 1, answer: 1, name: nil),
            VotingAnswerModel(votingId: 1, answer: 1, name: nil),
            VotingAnswerModel(votingId: 1, answer: 0, name: nil),
            VotingAnswerModel(votingId: 1, answer: 0, name: nil),
            VotingAnswerModel(votingId: 1, answer: 2, name: nil)],numberOfListeners: 6)
    ]
}
