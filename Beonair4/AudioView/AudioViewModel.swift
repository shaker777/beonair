//
//  AudioViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 16.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class AudioViewModel:NSObject {
    override init() {
        super.init()
    }
    
    var mode: Mode = .listen
    var isPlayer = false
    
    let cellId = "AudioViewCell"
    
    var tableItems: [String] = {
        return [NSLocalizedString("Messages", comment: ""), NSLocalizedString("Voting", comment: "")]
    }()
    
    var mute = false
    var isPlaying = false
}
