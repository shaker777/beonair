//
//  MessagesViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 19.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import BeonairCore

class MessagesViewModel:NSObject {
    
    override init () {
        super.init()
        let settings = UserDefaults.standard
        if let savedUserName = settings.string(forKey: "userName") {
            userName = savedUserName
        }        
    }
    
    let title = String(localized: "Messages")
    
    let cellId_message_my = "MesssageMyCell"
    let cellId_message = "MesssageCell"
  
    let sendButtonTitle = String(localized: "Send")
    let nameTextfieldPlaceholder = String(localized: "Your name")
    
    var mode: BeonairCoreMode = .listen
    
    // UI callback
    var updateUI:(()->())? = nil
    
    var delegate:MessagesDelegate?
    
    var favorites = false
    
    var messages: [MessageModel] = [] {
        didSet {
            if let callback = self.updateUI {callback()}
        }
    }
    
    var userName:String? {
        didSet {
            let settings = UserDefaults.standard
            if let val = userName {
                if val.count > 0 {
                    settings.setValue(val, forKey: "userName")
                } else {
                    settings.removeObject(forKey: "userName")
                }
            }
            settings.synchronize()
        }
    }
    
    func sendMessage(_ message:String) {
        
        self.delegate?.sendMessage(message)
    }
    
    func deleteMessage(_ id: String) {
        self.delegate?.deleteMessage(id)
    }
    
    func toggleMessageFavorite(_ id: String) {
        self.delegate?.toggleMessageFavorite(id)
    }
    
    func indexByMessageId(_ uid:String) -> Int{
        return messages.firstIndex{$0.uid == uid} ?? -1
    }
    
    var filteredMessages: [MessageModel] {
        if favorites == true {
            return messages.filter {$0.isFavorite == true}
        } else {
            return messages
        }
    }
}
