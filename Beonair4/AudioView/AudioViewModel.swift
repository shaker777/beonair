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
        setupUpdateHandler()
    }
    
    var mode: BeonairCoreMode = .listen
    var isPlayer = false
    
    let cellId = "AudioViewCell"
    
    var streamTitle:String?
    
    var listenersCount:Int = 0
    
    // UI callback
    var updateUI:(()->())? = nil
    
    var tableItems: [String] = {
        return [String(localized: "Messages"), String(localized: "Voting")]
    }()
    
    var isMute:Bool = {
            let res = false
            return res}()
        {didSet {
            print("set isMute: \(isMute)")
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
        let res = true
        return res}()
        {didSet {
            print("set isStreaming: \(isStreaming)")
        }
    }
    
    func setupUpdateHandler() {
        BeonairCore.shared.updateHandler = {(change,value) in
            print("AudioView updateHandler change: \(change.description), value: \(value)")
            switch change {
                case .streams:
                    break
                case .connection:
                    break
                case .listeners:
                    if let val = value as? Int {self.listenersCount = val}
                case .message:
                    break
            }
            if let callback = self.updateUI {callback()}
        }
    }
    
    func close() {
        BeonairCore.shared.updateHandler = nil
        updateUI = nil
    }
        
    // MOCKUP
    
    var messages: [Any] = {
        let items: [String] = ["Message 1", "Message 2", "Message 3", "Message 4"]
        return items
    }()
    
    var votings: [Any] = {
        let items: [String] = ["Voting 1", "Voting 2"]
        return []
    }()
    
    var fileToPlay:FileModel?

}
