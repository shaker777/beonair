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
    var votings:[VotingModel] = [] {
        didSet {
            if let callback = self.updateUI {callback()}
        }
    }
    
}
