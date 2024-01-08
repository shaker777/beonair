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
        setupView()
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupView()
    }
    
    func setupView() {
        self.backgroundColor = TintColors.cellColor
        imageView?.tintColor = .label
        textLabel?.font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
        detailTextLabel?.font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
        detailTextLabel?.textColor = TintColors.blueColor
        let backgroundView = UIView()
        backgroundView.backgroundColor = TintColors.selectionColor
        selectedBackgroundView = backgroundView
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
    }
}
