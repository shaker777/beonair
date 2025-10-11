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
    
    let cellId = "AudioViewCell"
    
    var streamTitle:String?
    
    var listenersCount:Int = 0
    
    var infoText = ""
    
    var messages: [MessageModel] = []
    
    var votings: [VotingModel] = []
    
    var delegate:AudioViewDelegate?
    
    var alert:UIAlertController?
    
    var connected = true
    
    var seconds = 0
    
    var audioPlayer:AudioPlayer?
        
    // UI callback
    var updateUI:(()->())? = nil
    var showVotingAlert:(()->())? = nil
    
    var tableItems: [String] = {
        return [String(localized: "Messages"), String(localized: "Votings")]
    }()
    
    func mute() -> Bool {
        if self.mode == .player {
            return self.player_mute()
        }
        
        if let del = self.delegate {
            return del.mute()
        }
        return false
    }
    
    func playing() -> Bool {
        if let aplayer = self.audioPlayer, let player = aplayer.player {
            if player.isPlaying {
                aplayer.pause()
            } else {
                aplayer.play()
            }
            return player.isPlaying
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
        //print("AudioView mode: \(mode)")
        self.infoText = mode != .listen ? String(localized: "Waiting for listeners") : String(localized: "Connected")
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleVotingAnswer(_:)), name: NSNotification.Name(rawValue: "votingAnswerNotification"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleVotingData(_:)), name: NSNotification.Name(rawValue: "votingDataNotification"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleVotingResult(_:)), name: NSNotification.Name(rawValue: "votingResultNotification"), object: nil)

    }
    
    lazy var updateHandler:((_ change:BeonairCoreChange, _ value: Any)->Void) = {(change,value) in
        print("AudioView updateHandler change: \(change), value: \(value)")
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
                            self.votingAnswerRecieved(val)
                            break
                        case .finishedVotingResult:
                            self.votingResultRecieved(val)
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
        print("AudioViewModel updateState: \(state.description)")
        switch state {
            case .ready:
                self.infoText = mode != .listen ? "\(String(localized: "Waiting for listeners"))" : String(localized: "Connected")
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
        guard let name = message["name"] as? String,
                let ms = message["message"] as? String else {return}
        
        let msg = MessageModel(name: name, message: ms)
        self.messages.insert(msg, at: 0)
        
        let state = UIApplication.shared.applicationState
        if state != .active {
            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                let info:(String, String) = (name, ms)
                appDelegate.scheduleMessageNotification(info)
            }
        }
    }
    
    func votingAnswerRecieved(_ data:[String:Any]) {
        guard let votingId = data["votingID"] as? Int,
                let answer = data["answer"] as? Int,
                let name = data["name"] as? String else {return}
        
        let votingAnswer = VotingAnswerModel(votingID: votingId, answer: answer, name: name)
        
        let index = self.indexByVotingId(votingId)
        if index > -1 {
            var voting = self.votings[index]
            voting.answers.append(votingAnswer)
            
            if voting.answers.count == voting.numberOfListeners {
                voting.isFinished = true
                self.createVotingResult(voting)
            }
            
            
            self.votings[index] = voting
        }

        if let callback = self.updateUI {callback()}
    }
    
    func createVotingResult(_ voting:VotingModel) {
        var fv = voting
        fv.id = "finishedVotingResult"
        
        var yesCount = 0
        var noCount = 0
        var refrainCount = 0
        voting.answers.forEach{answer in
            switch answer.answer {
            case 0:
                yesCount += 1
                break
            case 1:
                noCount += 1
                break
            case 2:
                refrainCount += 1
                break
            case .none:
                break
            case .some(_):
                break
            }
        }
        fv.yesCount = yesCount
        fv.noCount = noCount
        fv.refrainCount = refrainCount
        
        self.sendVotingResult(fv.toDictionary())
    }
    
    func votingDataRecieved(_ data:[String:Any]) {
        guard let votingId = data["votingID"] as? Int,
                let anonymous = data["anonymous"] as? Bool,
                let answerType = data["answerType"] as? Bool,
                let questionText = data["questionText"] as? String else {return}
        
        let voting = VotingModel(votingID: votingId, anonymous: anonymous, answerType: answerType, questionText: questionText)
        self.votings.append(voting)
        
        let state = UIApplication.shared.applicationState
        if state != .active {
            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                appDelegate.scheduleVotingNotification(voting: voting)
            }
        } else {
            self.showVotingAlert(voting)
        }
    }
    
    func votingResultRecieved(_ data:[String:Any]) {
        guard let answerType = data["answerType"] as? Bool,
                let questionText = data["questionText"] as? String else {return}
        
        print("votingResultRecieved:")
        print(data)
        
        let title = String(localized: "Voting results")
        
        var answerTypes:[String] = [String(localized: "Answered yea"), String(localized: "Answered nay")]
        if answerType == true {
            answerTypes.append(String(localized: "Abstained"))
        }
        
        let combinedMessage:NSMutableString = NSMutableString.init(string:"\(questionText)\n\(answerTypes[0]): \(data["yesCount"]!)\n\(answerTypes[1]): \(data["noCount"]!)")
        if answerType == true {
            combinedMessage.append("\n\(answerTypes[2]): \(data["refrainCount"]!)")
        }
        
        let info:(String, String) = (title, String(combinedMessage))
                
        let state = UIApplication.shared.applicationState
        if state != .active {
            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                appDelegate.scheduleMessageNotification(info)
            }
        } else {
            self.showVotingResultAlert(info)
        }
    }
    
    func showVotingResultAlert(_ message:(String, String)) {
        self.alert = nil
        let ac = UIAlertController(title: message.0, message: message.1, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "Ok", style: .default, handler: nil))
        self.alert = ac
        if let callback = self.showVotingAlert {callback()}
    }
    
    func showVotingAlert(_ voting:VotingModel) {
        guard let votingId = voting.votingID else {return}
        self.alert = nil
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
        let answer = VotingAnswerModel(votingID: votingId, answer: answerNumber, name: userName)
        self.sendVotingAnswer(answer.toDictionary())
    }
    
    func close() {
        self.audioPlayer?.stop()
        self.audioPlayer?.playerTimer.invalidate()
        self.audioPlayer?.playerTimer = nil
        self.audioPlayer?.closeAudioSession()
        self.audioPlayer?.audioPlayerDelegate = nil
        self.audioPlayer = nil
        self.delegate?.closeAudioView()
        self.updateUI = nil
        self.delegate = nil
    }
    
    func indexByMessageId(_ uid:String) -> Int{
        return messages.firstIndex{$0.uid == uid} ?? -1
    }
    
    func indexByVotingId(_ id:Int) -> Int{
        return votings.firstIndex{$0.votingID == id} ?? -1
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
        
    // MARK: Audio player
    
    var fileToPlay:FileModel? {
        didSet {
            setupPlayer()
        }
    }
    
    func setupPlayer() {
        self.audioPlayer = AudioPlayer(filePath: self.fileToPlay!.fileURL.path())
        self.audioPlayer?.audioPlayerDelegate = self
    }
    
    func player_mute() -> Bool {
        if let audioPlayer = self.audioPlayer {
            audioPlayer.muteVolume()
            return audioPlayer.mute
        }
        return false
    }
    
    func player_scroll(_ progress:Float) {
        self.audioPlayer?.adjustProgress(progress)
    }
    
    func playerLevelData() -> Float {
        if let audioPlayer = self.audioPlayer {
            return audioPlayer.levelValue
        }
        return 0
    }
    
    func playerCurrentTime() -> Float {
        if let audioPlayer = self.audioPlayer, let player = audioPlayer.player {
            return Float(player.currentTime)
        }
        return 0
    }
    
    func playerDuration() -> Float {
        if let audioPlayer = self.audioPlayer, let player = audioPlayer.player {
            return Float(player.duration)
        }
        return 0
    }
    
    func playerIsPlaying() -> Bool {
        if let audioPlayer = self.audioPlayer, let player = audioPlayer.player {
            return player.isPlaying
        }
        return false
    }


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
        var vot = data
        vot.votingID = votings.count
        vot.numberOfListeners = self.listenersCount
        self.votings.append(vot)
        let dict = vot.toDictionary()
        self.delegate?.send(data: dict)
        if let callback = self.updateUI {callback()}
    }
    
    func sendVotingResult(_ data: [String:Any]) {
        self.delegate?.send(data: data)
    }
    
    func sendVotingAnswer(_ data: [String:Any]) {
        self.delegate?.send(data: data)
    }
    
}

extension AudioViewModel: AudioPlayerDelegate {
    public func updateButton() {
        if let callback = self.updateUI {callback()}
    }
    
    public func updateCurrentTime(_ currTime: TimeInterval) {
        if let callback = self.updateUI {callback()}
    }
    
    public func updateCurrentLevelforPlayer(_ currLevel: Float) {
        // print("updateCurrentLevelforPlayer: \(currLevel)")
    }
    
    
}
