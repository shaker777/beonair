//
//  Protocols.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 13.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

protocol Loadable {
    func showHUD(mode: HudMode, autoHide:Bool, text: String?)
    func hideHUD()
}

protocol DictionaryConvertor {
    func toDictionary() -> [String : Any]
}

extension DictionaryConvertor {
    
    func toDictionary() -> [String : Any] {
        let reflect = Mirror(reflecting: self)
        let children = reflect.children
        let dictionary = toAnyHashable(elements: children)
        return dictionary
    }
    
    func toAnyHashable(elements: AnyCollection<Mirror.Child>) -> [String : Any] {
        var dictionary: [String : Any] = [:]
        for element in elements {
            if let key = element.label {
                
                if let collectionValidHashable = element.value as? [AnyHashable] {
                    dictionary[key] = collectionValidHashable
                }
                
                if let validHashable = element.value as? AnyHashable {
                    dictionary[key] = validHashable
                }
                
                if let convertor = element.value as? DictionaryConvertor {
                    dictionary[key] = convertor.toDictionary()
                }
                
                if let convertorList = element.value as? [DictionaryConvertor] {
                    dictionary[key] = convertorList.map({ e in
                        e.toDictionary()
                    })
                }
            }
        }
        return dictionary
    }
}

protocol AudioViewDelegate {
    func mute () -> Bool
    func streaming () -> Bool
    func playing () -> Bool
    
    func waveformData () -> [Float]?
    
    func send(data:[String:Any])
    
    func reconnect()
    
    func closeAudioView()
}

protocol MessagesDelegate {
    func sendMessage(_ message:String)
    func deleteMessage(_ id: String)
    func toggleMessageFavorite(_ id: String)
}

protocol VotingDelegate {
    func sendVoting(_ data:VotingModel)
    func sendVotingResult(_ data:[String:Any])
}
