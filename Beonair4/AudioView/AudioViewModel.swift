//
//  AudioViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 16.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import BeonairCore

class AudioViewModel:NSObject {
    override init() {
        super.init()
        setup()
    }
    
    var mode: BeonairCoreMode = .listen
    var isPlayer = false
    
    let cellId = "AudioViewCell"
    
    var streamTitle:String?
    
    var listenersCount:Int = 0
    
    var infoText = ""
    
    var messages: [MessageModel] = []
    
    // UI callback
    var updateUI:(()->())? = nil
    
    var tableItems: [String] = {
        return [String(localized: "Messages"), String(localized: "Voting")]
    }()
    
    var isMute:Bool = {
        if let ac = BeonairCore.shared.audioController {
            return ac.mute
        }
        return false
        }()
        {didSet {
            BeonairCore.shared.audioController?.muteVolume()
        }
    }
    
    var isPlaying:Bool = {
        let res = false
        return res}()
        {didSet {
            print("set isPlaying: \(isPlaying)")
        }
    }
    
    var isStreaming:Bool = {
        if let ac = BeonairCore.shared.audioController {
            return ac.isPlaying
        }
        return false
    }()
        {didSet {
            // print("set isStreaming: \(isStreaming)")
            guard let ac = BeonairCore.shared.audioController else {return}
            if ac.isPlaying {
                ac.stop()
            } else {
                ac.start()
            }
        }
    }
    
    func waveformData() -> [Float]? {
        return BeonairCore.shared.audioController?.waveformData as? [Float]
    }
    
    func setup() {
        self.infoText = mode != .listen ? "\(String(localized: "Waiting for listeners"))" : ""
        BeonairCore.shared.updateHandler = {(change,value) in
            // print("AudioView updateHandler change: \(change.description), value: \(value)")
            switch change {
                case .streams:
                    if self.mode != .listen {break}
                    var activeStreamPresent = false
                        if let val = value as? [String] {
                            if val.count > 0 {
                                if let title = self.streamTitle {
                                    if val.contains(title) {
                                        activeStreamPresent = true
                                    }
                                }
                            }
                            self.infoText = activeStreamPresent ? String(localized: "Connected") : String(localized: "Disconnected")
                        }
                case .connection:
                    if let val = value as? BeonairCoreState {self.handleConnectionStateUpdate(val)}
                case .listeners:
                    if let val = value as? Int {
                        self.listenersCount = val
                        if val > 0 {
                            self.infoText = "\(String(localized: "Listeners")): \(self.listenersCount)"
                        } else {
                            self.infoText = String(localized: "Waiting for listeners")
                        }
            
                }
                case .message:
                    if let val = value as? [String:String] {
                        print("Message: \(val)")
                        let msg = MessageModel(name: val["name"], message: val["message"])
                        self.messages.insert(msg, at: 0)
                    }
                    break
                case .options:
                    break
                case .log:
                    break
            }
            if let callback = self.updateUI {callback()}
        }
    }
    
    func handleConnectionStateUpdate(_ state: BeonairCoreState) {
        // print("AudioViewModel updateState: \(state.description)")
        switch state {
            case .ready:
                self.infoText = String(localized: "Waiting for listeners")
            case .connected:
                self.infoText = String(localized: "Connected")
            case .disconnected:
                self.infoText = String(localized: "Disconnected")
            case .failed:
                print("BeonairCoreState failed")
            case .wait:
                self.infoText = mode != .listen ? "\(String(localized: "Waiting for listeners"))" : ""
            default:
                break
        }
    }
    
    func close() {
        BeonairCore.shared.updateHandler = nil
        updateUI = nil
    }
    
    var seconds = 0
    
    func indexByMessageId(_ uid:String) -> Int{
        return messages.firstIndex{$0.uid == uid} ?? -1
    }
        
    // MOCKUP
    
    var votings: [Any] = {
        let items: [String] = ["Voting 1", "Voting 2"]
        return []
    }()
    
    var fileToPlay:FileModel?

}

extension AudioViewModel:MessagesDelegate {
    func sendMessage(_ message:String) {
        let settings = UserDefaults.standard
        if let userName = settings.object(forKey: "userName") as? String {
            let m = MessageModel.init(name: userName, message: message)
            let dict = m.toDictionary()
            BeonairCore.shared.send(message: dict)
            messages.insert(m, at: 0)
            if let callback = self.updateUI {callback()}
        }
    }
    
    func deleteMessage(_ id: String) {
        let index = indexByMessageId(id)
        if index != -1 {
            self.messages.remove(at: index)
            if let callback = self.updateUI {callback()}
        }
    }
    
    func toggleMessageFavorite(_ id: String) {
        let index = indexByMessageId(id)
        if index != -1 {
            var message = messages[index]
            message.isFavorite = !message.isFavorite
            messages[index] = message
            if let callback = self.updateUI {callback()}
        }
    }
}
