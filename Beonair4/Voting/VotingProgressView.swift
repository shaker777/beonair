//
//  VotingProgressView.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 24.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class VotingProgressView: UIView {
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.minimumScaleFactor = 0.7
        return label
    }()
    
    let progressView:UIProgressView = {
        let pv = UIProgressView(progressViewStyle: .bar)
        return pv
    }()
    
    let counterLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.textAlignment = .right
        return label
    }()

    override class func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    convenience init(type: Int, total:Int, count: Int) {
        self.init(frame: .zero)
        setupView()
        
        progressView.progress = Float(count) / Float(total)
        
        var title = ""
        var tint = TintColors.blueColor
        switch type {
        case 0:
            title = NSLocalizedString("Yea", comment: "")
            tint = TintColors.greenColor
        case 1:
            title = NSLocalizedString("Nay", comment: "")
            tint = TintColors.redColor
        case 2:
            title = NSLocalizedString("Abstain", comment: "")
        default:
            break
        }
        titleLabel.text = title
        counterLabel.text = "\(count)"
        progressView.progressTintColor = tint
    }
    
    func setupView() {
        self.backgroundColor = .clear
        self.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.centerYAnchor.constraint(equalTo: self.centerYAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            titleLabel.widthAnchor.constraint(equalToConstant: 90),
            titleLabel.heightAnchor.constraint(equalToConstant: 24)
            ])
        
        self.addSubview(progressView)
        progressView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            progressView.centerYAnchor.constraint(equalTo: self.centerYAnchor),
            progressView.leadingAnchor.constraint(equalTo: self.titleLabel.trailingAnchor),
            progressView.heightAnchor.constraint(equalToConstant: 12)
            ])
        
        self.addSubview(counterLabel)
        counterLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            counterLabel.centerYAnchor.constraint(equalTo: self.centerYAnchor),
            counterLabel.widthAnchor.constraint(equalToConstant: 35),
            counterLabel.leadingAnchor.constraint(equalTo: self.progressView.trailingAnchor),
            counterLabel.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -10)
            ])
        
        progressView.trackTintColor = TintColors.selectionColor //.init(white: 0.97, alpha: 1.0)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        progressView.layer.cornerRadius = 6
        progressView.clipsToBounds = true
    }

}
