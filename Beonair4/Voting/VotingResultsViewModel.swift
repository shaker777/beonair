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
    
    let title = String(localized: "Votings results")
    let cellId = "VotingResultCell"
    
    var updateUI:(()->())? = nil
    var votings:[VotingModel] = []
    
    /*
    // MOCKUP
    
    var votings:[VotingModel] = [
        VotingModel.init(anonymous: false, answerType: true, questionText: "First question. Some long text here about this event.", isFinished: false, answers: [
            VotingAnswerModel(votingID: 0, answer: 0, name: "Alex"),
            VotingAnswerModel(votingID: 0, answer: 0, name: "Vladimir"),
            VotingAnswerModel(votingID: 0, answer: 0, name: "Bob"),
            VotingAnswerModel(votingID: 0, answer: 1, name: "Felix"),
            VotingAnswerModel(votingID: 0, answer: 1, name: "Mike"),
            VotingAnswerModel(votingID: 0, answer: 1, name: "Maria"),
            VotingAnswerModel(votingID: 0, answer: 2, name: "Sergei")],
            numberOfListeners: 7),
        VotingModel.init(anonymous: true, answerType: true, questionText: "Second question. Anonymous voting with abstain option. Long text here for testing user interface", isFinished: false, answers: [
            VotingAnswerModel(votingID: 1, answer: 0, name: nil),
            VotingAnswerModel(votingID: 1, answer: 1, name: nil),
            VotingAnswerModel(votingID: 1, answer: 1, name: nil),
            VotingAnswerModel(votingID: 1, answer: 0, name: nil),
            VotingAnswerModel(votingID: 1, answer: 0, name: nil),
            VotingAnswerModel(votingID: 1, answer: 2, name: nil)],numberOfListeners: 6)
    ]
     */
}
