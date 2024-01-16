//
//  SharedFunctions.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 16.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

func secondsToTimecode(_ seconds:Int) -> String {
    let h = seconds / 3600
    let m = (seconds / 60) % 60
    let s = seconds % 60
    
    let hours = h < 10 ? "0\(h)" : "\(h)"
    let minutes = m < 10 ? "0\(m)" : "\(m)"
    let secs = s < 10 ? "0\(s)" : "\(s)"
    return "\(hours):\(minutes):\(secs)"
}
