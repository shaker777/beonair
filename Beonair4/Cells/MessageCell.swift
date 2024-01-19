//
//  MessageCell.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 19.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class MessageCell: BaseTableViewCell {

    @IBOutlet var nameLabel:UILabel?
    @IBOutlet var messageLabel:UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        nameLabel?.textColor = TintColors.blueColor
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
