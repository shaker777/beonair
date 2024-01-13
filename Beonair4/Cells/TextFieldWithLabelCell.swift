//
//  TextFieldWithLabelCell.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 11.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class TextFieldWithLabelCell: BaseTableViewCell {

    @IBOutlet var label:UILabel?
    @IBOutlet var textField:UITextField?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        label?.font = UIFont.systemFont(ofSize: 22, weight: .medium)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
