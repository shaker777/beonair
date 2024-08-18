//
//  VotingResultCell.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 24.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class VotingResultCell: BaseTableViewCell {
    
    @IBOutlet var questionLabel:UILabel?
    
    @IBOutlet var answersView:UIStackView?
    @IBOutlet var answersHeight:NSLayoutConstraint?
    
    @IBOutlet var totalLabel:UILabel?

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    func setupWithData(_ voting:VotingModel) {
        questionLabel?.text = voting.questionText
        let totalTitle = NSLocalizedString("Total voted", comment: "")
        totalLabel?.text = "\(totalTitle): \(voting.answers.count) / \(voting.numberOfListeners)"
        
        var y = 0
        var n = 0
        var a = 0
        voting.answers.forEach{item in
            if item.answer == 0 {
                y = y + 1}
            if item.answer == 1 {
                n = n + 1}
            if item.answer == 2 {
                a = a + 1}
        }
        
        answersView?.subviews.forEach({ $0.removeFromSuperview() })
        let yesPV = VotingProgressView.init(type: 0, total: voting.numberOfListeners, count: y)
        let noPV = VotingProgressView.init(type: 1, total: voting.numberOfListeners, count: n)
        answersView?.addArrangedSubview(yesPV)
        answersView?.addArrangedSubview(noPV)
        
        if voting.answerType == true {
            let abstainPV = VotingProgressView.init(type: 2, total: voting.numberOfListeners, count: a)
            answersView?.addArrangedSubview(abstainPV)
        }
        
        answersHeight?.constant = voting.answerType == true ? 70 : 45
    }

}
