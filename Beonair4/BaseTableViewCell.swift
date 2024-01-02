//
//  BaseTableViewCell.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 02.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class BaseTableViewCell: UITableViewCell {

    public var allowSelection = true
    let fontSize:CGFloat = 22
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .value1, reuseIdentifier: reuseIdentifier)

        self.backgroundColor = TintColors.cellColor
        imageView?.tintColor = .label
        textLabel?.font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
        detailTextLabel?.font = UIFont.systemFont(ofSize: fontSize, weight: .medium)

        let backgroundView = UIView()
        backgroundView.backgroundColor = TintColors.selectionColor
        selectedBackgroundView = backgroundView
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // updateUI(selected: selected)

    }

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        // updateUI(selected: highlighted)
    }

    func updateUI(selected: Bool) {
        if selected {
            textLabel?.font = UIFont.systemFont(ofSize: fontSize, weight: .semibold)
            detailTextLabel?.font = UIFont.systemFont(ofSize: fontSize, weight: .semibold)
        } else {
            textLabel?.font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
            detailTextLabel?.font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
        }
    }

}
