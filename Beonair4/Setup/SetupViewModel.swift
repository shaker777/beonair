//
//  SetupViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import UIKit
import BeonairCore

enum SwitchType:Int, CaseIterable, Codable  {
    case localRecording,forbidRecording,accessByPasscode
}

class SetupViewModel:NSObject {
    
    override init () {
        super.init()
        loadFilesList()
    }
    
    var beonairCore = BeonairCore()
    
    let cellId_stream = "StreamCell"
    let cellId_switch = "SwitchCell"
    let cellId_files = "FilesCell"
    let cellId_textfield = "TextFieldCell"
    let cellId_wait = "WaitCell"
    
    let startButtonTitle = String(localized: "Start")
    
    var mode: BeonairCoreMode = .listen {
        didSet {
            beonairCore = BeonairCore()
            beonairCore.mode = mode
            beonairCore.debug = true
            setupUpdateHandler()
        }
    }
    
    var streams: [String] = []
    
    var audioViewUpdateHandler:((_ change:BeonairCoreChange, _ value: Any)->Void)? = nil
    
    // UI callbacks
    var updateUI:(()->())? = nil
    var showAudioView:(()->())? = nil
    var showPasswordAlert:(()->())? = nil
        
    var streamTitle: String = UIDevice.current.name {
        didSet {
            UserDefaults.standard.setValue(streamTitle, forKey: "lastStreamName")
            UserDefaults.standard.synchronize()
        }
    }
    
    var passcode: String?
    var localRecording: Bool = false
    var forbidRecording: Bool = false
    var accessByPassccode: Bool = false
    
    var selectedStreamIndex = -1
    
    func validatePassword() -> Bool {
        if let pass = self.passcode {
            return self.beonairCore.validate(passcode: pass)
        }
        return false
    }
    
    func lastStreamName() -> String? {
        return UserDefaults.standard.value(forKey: "lastStreamName") as? String
    }
    
    func reset() {
        passcode = nil
        localRecording = false
        forbidRecording = false
        accessByPassccode = false
        selectedStreamIndex = -1
        self.beonairCore.reset()
        let currentMode = mode
        mode = currentMode
        loadFilesList()
    }
    
    func setupUpdateHandler() {
        self.beonairCore.updateHandler = {(change,value) in
            // print("SetupView updateHandler change: \(change.description), value: \(value)")
            switch change {
                case .streams:
                    if let val = value as? [String] {self.streams = val}
                case .connection:
                    if let val = value as? BeonairCoreState {self.handleConnectionStateUpdate(val)}
                case .options:
                    break
                case .listeners:
                    break
                default:
                    break

            }
            DispatchQueue.main.async {
                if let callback = self.updateUI {callback()}
                if let audioHandler = self.audioViewUpdateHandler {
                    audioHandler(change, value)
                }
            }
        }
    }
    
    func handleConnectionStateUpdate(_ state: BeonairCoreState) {
        print("SetupViewModel updateState: \(state.description)")
        switch state {
            case .ready:
                if self.mode == .translate {
                    if self.beonairCore.started() {
                        if let callback = self.showAudioView{callback()}
                    } else {
                        print("Connected to Speaker. Need start translate")
                        var options:BeonairOptions = BeonairOptions(localRecording: self.localRecording, forbidRecording: self.forbidRecording, protected: self.accessByPassccode, passcode: self.passcode)
                        options.subStream = true
                        self.beonairCore.start(name: self.streamTitle, options: options)
                    }
                } else {
                    //if self.mode == .speak {
                        if let callback = self.showAudioView{callback()}
                    //}
                }
            case .connected:
                if self.mode == .listen && self.beonairCore.started() {
                    if let callback = self.showAudioView{callback()}
                }
            case .disconnected:
                print("BeonairCoreState disconnected")
            case .failed:
                print("BeonairCoreState failed")
            case .wait:
                print("BeonairCoreState wait")
                if let callback = self.showPasswordAlert{callback()}
            default:
                break
        }
    }
    
    func close() {
        self.selectedStreamIndex = -1
        self.beonairCore.updateHandler = nil
        self.beonairCore.reset()
    }
    
    func connectToStream(index:Int) {
        self.beonairCore.connect(index: index, localRecording: self.localRecording)
    }
    
    func start(completion: @escaping (_ subscriptionActive: Bool, _ allowMicrophone: Bool) -> Void) {
        /*
        if AppStoreManager.sharedInstance.status() == false {
            completion(false, false)
            return
        }
        */
        self.beonairCore.requestMicrophoneAccess(completionHandler: {granted in
            if granted {
                if self.mode == .translate {
                    if self.selectedStreamIndex != -1 {
                        self.beonairCore.connect(index: self.selectedStreamIndex, localRecording: false)
                    }
                }
                if self.mode == .speak {
                    let options:BeonairOptions = BeonairOptions(localRecording: self.localRecording, forbidRecording: self.forbidRecording, protected: self.accessByPassccode, passcode: self.passcode)
                    self.beonairCore.start(name: self.streamTitle, options: options)
                }
            }
            completion(true, granted)
        })
    }
    
    
    var files: [FileModel] = []
    
    func loadFilesList(){
        if let urls = FileManager.default.urls(for: .documentDirectory) {
            files = urls.map{FileModel.init(fileURL:$0)}
        }
        if let callback = self.updateUI {callback()}
    }

}

extension SetupViewModel:AudioViewDelegate {
    func closeAudioView() {
        self.close()
    }
    
    func reconnect() {
        if self.beonairCore.connected() { return }
        self.beonairCore.reconnect(localRecording: self.localRecording)
    }
    
    func mute() -> Bool{
        if let ac = self.beonairCore.audioController {
            ac.muteVolume()
            return ac.mute
        }
        return false
    }
    
    func streaming() -> Bool{
        if let ac = self.beonairCore.audioController {
            if ac.isPlaying {
                ac.stop()
            } else {
                ac.start()
            }
            // ac.isPlaying = !ac.isPlaying
            return ac.isPlaying
        }
        return false
    }
    
    func playing() -> Bool{
        if let ac = self.beonairCore.audioController {
            ac.isPlaying = !ac.isPlaying
            if ac.isPlaying {
                ac.stop()
            } else {
                ac.start()
            }
            return ac.isPlaying
        }
        return false
    }
    
    func waveformData() -> [Float]? {
        return self.beonairCore.audioController?.waveformData as? [Float]
    }
    
    func send(data: [String : Any]) {
        self.beonairCore.sendMessage(data)
    }
    
}

