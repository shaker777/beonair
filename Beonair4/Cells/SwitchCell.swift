//
//  SwitchCell.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 05.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class SwitchCell: BaseTableViewCell {
    
    @IBOutlet var switcher:UISwitch?

    override func awakeFromNib() {
        super.awakeFromNib()
        switcher?.onTintColor = TintColors.greenColor
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
