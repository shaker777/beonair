//
//  PushButton.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 02.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class PushButton: UIButton {

    var width: CGFloat?
    
    override class func awakeFromNib() {
        super.awakeFromNib()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupActions()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if width == nil {
            width = frame.width
        }

    }

    func setupActions() {
        self.addTarget(self, action: #selector(pushButton), for: .touchDown)
        self.addTarget(self, action: #selector(popButton), for: .touchUpInside)
        self.addTarget(self, action: #selector(popButton), for: .touchUpOutside)
    }

    @objc func pushButton () {
        let feedbackGenerator = UIImpactFeedbackGenerator(style: .light)
        feedbackGenerator.impactOccurred()
        UIView.animate(withDuration: 0.2, delay: 0.0, options: .curveEaseOut, animations: {
            let scale: CGFloat = self.width! > 150 ? 0.95 : 0.85
            var t = CGAffineTransform.identity
            t = t.rotated(by: 0)
            t = t.scaledBy(x: scale, y: scale)
            self.transform = t

        }, completion: nil)
    }

    @objc func popButton () {
        UIView.animate(withDuration: 0.2, delay: 0.0, options: .curveEaseOut, animations: {
            let scale: CGFloat = self.width! > 150 ? 1.03 : 1.07
            var t = CGAffineTransform.identity
            t = t.rotated(by: 0)
            t = t.scaledBy(x: scale, y: scale)
            self.transform = t

        }, completion: {_ in
            UIView.animate(withDuration: 0.2, delay: 0.0, options: .curveEaseOut, animations: {

                var t = CGAffineTransform.identity
                t = t.rotated(by: 0)
                t = t.scaledBy(x: 1.0, y: 1.0)
                self.transform = t

            }, completion: nil)
        })
    }
}
