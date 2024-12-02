//
//  BeonairCoreStructs.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 23.07.2024.
//

import Foundation

// MARK: - Options
public struct BeonairOptions {
    var localRecording:Bool = false
    var forbidRecording:Bool = false
    var protected:Bool = false
    var passcode:String? = nil
    var audio:Int = 0
    var control:Int = 0
    var server:String? = nil
    var corp:Bool = true
    var sampleRate:Int = 16000
    public var subStream:Bool = false

    public init(localRecording: Bool, forbidRecording: Bool, protected: Bool, passcode: String? = nil) {
        self.localRecording = localRecording
        self.forbidRecording = forbidRecording
        self.protected = protected
        self.passcode = passcode
    }
}

// MARK: - Message
public struct BeonairMessage {
    var name:String
    var message:String
    
    public init(name: String, message: String) {
        self.name = name
        self.message = message
    }
}
