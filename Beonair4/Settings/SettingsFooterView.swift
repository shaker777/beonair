//
//  SettingsFooterView.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 02.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class SettingsFooterView: UIView {

    let label: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13)
        label.textColor = .gray
        label.textAlignment = .left
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    convenience init(text: String, frame: CGRect) {
        self.init(frame: frame)
        setupView()
        label.text = text
    }

    func setupView() {
        self.addSubview(label)
        label.setAnchorsWithConstants(leadingAnchor: self.safeAreaLayoutGuide.leadingAnchor, paddingLeading: 20, height: 30)
        label.setAnchorsWithoutConstants(trailingAnchor: self.trailingAnchor, centerYAnchor: self.centerYAnchor)
    }
}
