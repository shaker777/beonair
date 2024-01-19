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
  
    let sendButtonTitle = NSLocalizedString("Send", comment: "")
    
    var mode: Mode = .listen
    
    var userName:String? {
        didSet {
            let settings = UserDefaults.standard
            if let val = userName {
                settings.setValue(val, forKey: "userName")
            }
            settings.synchronize()
        }
    }
    
    
    func sendMessage(_ message:String) {
        print(message)
    }
    
    func deleteMessageAtIndex(_ index: Int) {
        self.messages.remove(at: index)
    }
    
    // MOCKUP
    
    var messages: [MessageModel] = {
        let items: [MessageModel] = [
            MessageModel.init(name: "Alex", message: "Message 1"),
            MessageModel.init(name: "Mike", message: "Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum."),
            MessageModel.init(name: "Maria", message: "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.")
        ]
        return items
    }()
}
