//
//  SessionOptions.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 10.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

struct SessionOptions {
    var localRecording:Bool = false
    var allowRec:Bool = false
    var protected:Bool = false
    var corp:Bool = false
    var subStream:Bool = false
    var sampleRate:Int = 16000
    var audio:Int = 0
    var control:Int = 0
    
}
