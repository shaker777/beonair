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
    
    var delegate:AudioViewDelegate?
        
    // UI callback
    var updateUI:(()->())? = nil
    
    var tableItems: [String] = {
        return [String(localized: "Messages"), String(localized: "Voting")]
    }()
    
    func mute() -> Bool {
        if let del = self.delegate {
            return del.mute()
        }
        return false
    }
    
    func playing() -> Bool {
        if let del = self.delegate {
            return del.playing()
        }
        return false
    }
    
    func streaming() -> Bool {
        if let del = self.delegate {
            return del.streaming()
        }
        return false
    }
    
    func waveformData() -> [Float]? {
        return self.delegate?.waveformData()
    }
    
    func setup() {
        self.infoText = mode != .listen ? String(localized: "Waiting for listeners") : String(localized: "Connected")
    }
    
    lazy var updateHandler:((_ change:BeonairCoreChange, _ value: Any)->Void) = {(change,value) in
        print("AudioView updateHandler change: \(change.description), value: \(value)")
        switch change {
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
            default:
                break
        }
        if let callback = self.updateUI {callback()}
    }
    
    func handleConnectionStateUpdate(_ state: BeonairCoreState) {
        print("AudioViewModel updateState: \(state.description)")
        switch state {
            case .ready:
                self.infoText = String(localized: "Waiting for listeners")
            case .connected:
                self.connected = true
                self.infoText = String(localized: "Connected")
            case .disconnected:
                self.connected = false
                self.infoText = String(localized: "Disconnected")
            case .failed:
                self.connected = false
                print("BeonairCoreState failed")
            case .wait:
                self.infoText = mode != .listen ? "\(String(localized: "Waiting for listeners"))" : ""
            default:
                break
        }
    }
    
    var connected = false
    
    func close() {
        updateUI = nil
        delegate = nil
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
            self.delegate?.send(data: dict)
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

extension AudioViewModel:VotingDelegate {
    func sendVoting(_ data: VotingModel) {
        let dict = data.toDictionary()
        self.delegate?.send(data: dict)
    }
    
    func sendVotingResult(_ data: Any) {
        print("sendVotingResult: \(data)")
    }
    
    
}
