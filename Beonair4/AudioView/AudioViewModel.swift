//
//  AudioViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 16.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import BeonairCore
import UIKit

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
    
    var alert:UIAlertController?
        
    // UI callback
    var updateUI:(()->())? = nil
    var showVotingAlert:(()->())? = nil
    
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
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleVotingAnswer(_:)), name: NSNotification.Name(rawValue: "votingAnswerNotification"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleVotingData(_:)), name: NSNotification.Name(rawValue: "votingDataNotification"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleVotingResult(_:)), name: NSNotification.Name(rawValue: "votingResultNotification"), object: nil)

    }
    
    lazy var updateHandler:((_ change:BeonairCoreChange, _ value: Any)->Void) = {(change,value) in
        // print("AudioView updateHandler change: \(change), value: \(value)")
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
            case .controlData:
                if let val = value as? [String:Any], let id = val["id"] as? String, let type:BeonairCoreControlDataType = BeonairCoreControlDataType.init(rawValue: id) {
                    switch type {
                        case .message:
                            self.messageRecieved(val)
                            break
                        case .votingData:
                            self.votingDataRecieved(val)
                            break
                        case .votingAnswer:
                            break
                        case .finishedVotingResult:
                            break
                        default:
                            break
                    }
                }
                break
            default:
                break
        }
        if let callback = self.updateUI {callback()}
    }
    
    func handleConnectionStateUpdate(_ state: BeonairCoreState) {
        // print("AudioViewModel updateState: \(state.description)")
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
    
    func messageRecieved(_ message:[String:Any]) {
        // print("Message: \(message)")
        guard let name = message["name"] as? String,
                let ms = message["message"] as? String else {return}
        
        let msg = MessageModel(name: name, message: ms)
        self.messages.insert(msg, at: 0)
        
        let state = UIApplication.shared.applicationState
        if state != .active {
            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                appDelegate.scheduleMessageNotification(message: msg)
            }
        }
    }
    
    func votingDataRecieved(_ voting:[String:Any]) {
        guard let votingId = voting["votingID"] as? Int,
                let anonymous = voting["anonymous"] as? Bool,
                let answerType = voting["answerType"] as? Bool,
                let questionText = voting["questionText"] as? String else {return}
        
        let vot = VotingModel(votingID: votingId, anonymous: anonymous, answerType: answerType, questionText: questionText)
        
        let state = UIApplication.shared.applicationState
        if state != .active {
            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                appDelegate.scheduleVotingNotification(voting: vot)
            }
        } else {
            self.showVotingAlert(vot)
        }
    }
    
    func showVotingAlert(_ voting:VotingModel) {
        guard let votingId = voting.votingID else {return}
        let ac = UIAlertController(title: String(localized: "Voting"), message: voting.questionText, preferredStyle: .alert)
         
        ac.addAction(UIAlertAction(title: String(localized: "yea"), style: .default, handler: { action in
            self.createVotingAnswer(votingId: votingId, answerNumber: 0)
        }))
        ac.addAction(UIAlertAction(title: String(localized: "nay"), style: .default, handler: { action in
            self.createVotingAnswer(votingId: votingId, answerNumber: 1)
        }))
        
        if voting.answerType == true {
            ac.addAction(UIAlertAction(title: String(localized: "abstain"), style: .default, handler: { action in
                self.createVotingAnswer(votingId: votingId, answerNumber: 2)
            }))
        }
         
        self.alert = ac
        if let callback = self.showVotingAlert {callback()}
    }
    
    func createVotingAnswer(votingId:Int, answerNumber:Int) {
        var userName = UIDevice().name
        let settings = UserDefaults.standard
        if let savedUserName = settings.string(forKey: "userName") {
            userName = savedUserName
        }
        let answer = VotingAnswerModel(votingId: votingId, answer: answerNumber, name: userName)
        self.sendVotingAnswer(answer.toDictionary())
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
    
    // handle notification
     @objc func handleVotingAnswer(_ notification: NSNotification) {
        if let data = notification.userInfo as NSDictionary? {
            self.sendVotingAnswer(data as! [String : Any])
        }
     }
    
    @objc func handleVotingData(_ notification: NSNotification) {
       if let voting = notification.userInfo as NSDictionary? {
           guard let votingId = voting["votingID"] as? Int,
                   let anonymous = voting["anonymous"] as? Bool,
                   let answerType = voting["answerType"] as? Bool,
                   let questionText = voting["questionText"] as? String else {return}
           
           let vot = VotingModel(votingID: votingId, anonymous: anonymous, answerType: answerType, questionText: questionText)
           self.showVotingAlert(vot)
       }
    }
    
    @objc func handleVotingResult(_ notification: NSNotification) {
       if let dict = notification.userInfo as NSDictionary? {
           print(dict)
       }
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
    
    func sendVotingAnswer(_ data: [String:Any]) {
        self.delegate?.send(data: data)
    }
    
}
