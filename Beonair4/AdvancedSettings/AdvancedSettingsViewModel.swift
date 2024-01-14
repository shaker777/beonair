//
//  AdvancedSettingsViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class AdvancedSettingsViewModel:NSObject {
    
    override init () {
        super.init()
        self.setupValues()
    }
    
    let cellId_stepper = "StepperCell"
    let cellId_switch = "SwitchCell"
    let cellId_textfield = "TextFieldCell"
    
    let title = NSLocalizedString("Advanced settings", comment: "")
    
    let resetButtonTitle = NSLocalizedString("Reset", comment: "")
    
    var sectionsTitles:[String] = [
        NSLocalizedString("When working in WiFi infrastructure consisting of more than one router, like router->repeater or main switch with lot of access points it's recommended to try different setting from 1 to 2 or 3 to determine which settings allow maximum packets reach listener's device.", comment: ""),
        NSLocalizedString("Increase buffer size in case of weak wifi network to avoid audio glitches. Warning - increasing buffer will increase audio latency. For Listening only.", comment: ""),
        NSLocalizedString("Audio quality", comment: ""),
        NSLocalizedString("Broadcast address. Default 224.0.0.251", comment: ""),
        NSLocalizedString("Override automatic setting for multicast and control ports. Port numbers should be different from ports on another devices with interpreter or speaker running.", comment: "")
    ]
    
    var titles: [String] = [
            "UDP TTL",
            NSLocalizedString("Audio buffer size",comment: ""),
            NSLocalizedString("High",comment: ""),
            NSLocalizedString("Address",comment: ""),
            NSLocalizedString("Audio port", comment: ""),
            NSLocalizedString("Control port", comment: "")
        ]
    
    func reset() {
        print("reset")
        let settings = UserDefaults.standard
        settings.removeObject(forKey: "udp_ttl")
        settings.removeObject(forKey: "buffer_size")
        settings.removeObject(forKey: "sampleRate")
        settings.removeObject(forKey: "control_port")
        settings.removeObject(forKey: "audio_port")
        settings.removeObject(forKey: "broadcastHost")
        settings.synchronize()
        setupValues()
    }
    
    func setupValues() {
        print("setupValues")
        if let udpttl = getValueFromSettings(key: "udp_ttl") as? NSNumber {
            ttl = udpttl
        } else {
            ttl = 1
        }
        if let bufSize = getValueFromSettings(key: "buffer_size") as? NSNumber {
            bufferSize = bufSize
        } else {
            bufferSize = 4
        }
        if let sRate = getValueFromSettings(key: "sampleRate") as? NSNumber {
            sampleRate = sRate
        } else {
            sampleRate = 16000
        }
        controlPort = getValueFromSettings(key: "control_port") as? NSNumber
        audioPort = getValueFromSettings(key: "audio_port") as? NSNumber
        broadcastHost = getValueFromSettings(key: "broadcastHost") as? String
    }
    
    func getValueFromSettings(key:String) -> Any? {
        let settings = UserDefaults.standard
        return settings.value(forKey: key)
    }
    
    func saveToSettings(key:String, value:Any?) {
        // print("saveToSettings. key: \(key), value: \(value)")
        let settings = UserDefaults.standard
        if let val = value {
            settings.setValue(val, forKey: key)
        } else {
            settings.removeObject(forKey: key)
        }
        settings.synchronize()
    }
    
    var ttl:NSNumber? {
        didSet {
            saveToSettings(key: "udp_ttl", value: ttl)
        }
    }
    
    var bufferSize:NSNumber? {
        didSet {
            saveToSettings(key: "buffer_size", value: bufferSize)
        }
    }
    
    var sampleRate:NSNumber? {
        didSet {
            saveToSettings(key: "sampleRate", value: sampleRate)
        }
    }
    
    var controlPort:NSNumber? {
        didSet {
            saveToSettings(key: "control_port", value: controlPort)
        }
    }
    
    var audioPort:NSNumber? {
        didSet {
            saveToSettings(key: "audio_port", value: audioPort)
        }
    }
    
    var broadcastHost:String? {
        didSet {
            if let host = broadcastHost {
                if host.count > 0 {
                    saveToSettings(key: "broadcastHost", value: host)
                } else {
                    saveToSettings(key: "broadcastHost", value: nil)
                }
            } else {
                saveToSettings(key: "broadcastHost", value: nil)
            }
        }
    }
}
