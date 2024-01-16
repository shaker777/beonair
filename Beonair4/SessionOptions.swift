//
//  SessionOptions.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 10.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

struct SessionOptions:DictionaryConvertor {
    var localRecording:Bool = false
    var allowRec:Bool = true
    var protected:Bool = false
    var corp:Bool = false
    var subStream:Bool = false
    var sampleRate:Int = 16000
    var audio:Int = 0
    var control:Int = 0
    var password:String?
    var streamName:String?
    // var speaker:String?
    // audio_port
    // control_port
}
