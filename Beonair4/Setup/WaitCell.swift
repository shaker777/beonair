//
//  WaitCell.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 07.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class WaitCell: UITableViewCell {

    @IBOutlet var activityIndicator:UIActivityIndicatorView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
