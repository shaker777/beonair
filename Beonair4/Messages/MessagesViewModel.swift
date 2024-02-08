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
        let m = MessageModel.init(name: userName, message: message)
        let dict = m.toDictionary()
        BeonairCore.shared.send(message: dict)
        messages.insert(m, at: 0)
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
        }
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
