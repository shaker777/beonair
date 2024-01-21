//
//  MessagesViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 19.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class MessagesViewModel:NSObject {
    
    override init () {
        super.init()
        let settings = UserDefaults.standard
        if let savedUserName = settings.string(forKey: "userName") {
            userName = savedUserName
        }        
    }
    
    let title = NSLocalizedString("Messages", comment: "")
    
    let cellId_message_my = "MesssageMyCell"
    let cellId_message = "MesssageCell"
  
    let sendButtonTitle = NSLocalizedString("SEND", comment: "")
    let nameTextfieldPlaceholder = NSLocalizedString("YOUR NAME", comment: "")
    
    var mode: Mode = .listen
    
    var favorites = false
    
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
        print(message)
        let m = MessageModel.init(name: userName, message: message)
        messages.insert(m, at: 0)
    }
    
    func deleteMessage(_ id: String) {
        let index = indexByMessageId(id)
        if index != -1 {
            self.messages.remove(at: index)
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
    
    func indexByMessageId(_ id:String) -> Int{
        return messages.firstIndex{$0.id == id} ?? -1
    }
    
    // MOCKUP
    
    var messages: [MessageModel] = []
    /*
     {
        var items: [MessageModel] = [
            MessageModel.init(name: "Alex", message: "Message 1"),
            MessageModel.init(name: "Mike", message: "Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum."),
            MessageModel.init(name: "Maria", message: "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.")
        ]
        return items
    }()
     */
    
    var filteredMessages: [MessageModel] {
        if favorites == true {
            return messages.filter {$0.isFavorite == true}
        } else {
            return messages
        }
    }
}
