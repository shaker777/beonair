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
        print("Beonair core version: \(BeonairCore.shared.version())")
        BeonairCore.shared.debug = true
        setupUpdateHandler()
    }
    
    let cellId_stream = "StreamCell"
    let cellId_switch = "SwitchCell"
    let cellId_files = "FilesCell"
    let cellId_textfield = "TextFieldCell"
    let cellId_wait = "WaitCell"
    
    let startButtonTitle = String(localized: "Start")
    
    var mode: BeonairCoreMode = .listen {
        didSet {
            BeonairCore.shared.mode = mode
        }
    }
    
    var streams: [String] = []
    
    // UI callbacks
    var updateUI:(()->())? = nil
    var showAudioView:(()->())? = nil
    var showPasswordAlert:(()->())? = nil
        
    var streamTitle: String? = UIDevice.current.name
    var passcode: String?
    var localRecording: Bool = false
    var forbidRecording: Bool = false
    var accessByPassccode: Bool = false
    
    var selectedStreamIndex = -1
    
    func validatePassword() -> Bool {
        if let pass = self.passcode {
            return BeonairCore.shared.validate(passcode: pass)
        }
        return false
    }
    
    func reset() {
        passcode = nil
        localRecording = false
        forbidRecording = false
        accessByPassccode = false
        selectedStreamIndex = -1
        BeonairCore.shared.reset()
        let currentMode = mode
        mode = currentMode
    }
    
    func setupUpdateHandler() {
        BeonairCore.shared.updateHandler = {(change,value) in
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
                case .message:
                    break
                case .log:
                    break
            }
            if let callback = self.updateUI {callback()}
        }
    }
    
    func handleConnectionStateUpdate(_ state: BeonairCoreState) {
        // print("SetupViewModel updateState: \(state.description)")
        switch state {
            case .ready:
                if let callback = self.showAudioView{callback()}
            case .connected:
                if let callback = self.showAudioView{callback()}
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
        BeonairCore.shared.updateHandler = nil
        BeonairCore.shared.reset()
    }
    
    func connectToStream(index:Int) {
        BeonairCore.shared.connect(index: index, localRecording: self.localRecording)
    }
    
    func start(completion: @escaping (_ allow: Bool) -> Void) {
        BeonairCore.shared.requestMicrophoneAccess(completionHandler: {granted in
            if granted {
                if let title = self.streamTitle {
                    let options:BeonairOptions = BeonairOptions(localRecording: self.localRecording, forbidRecording: self.forbidRecording, protected: self.accessByPassccode, passcode: self.passcode)
                    BeonairCore.shared.start(name: title, options: options)
                }
            }
            completion(granted)
        })
    }
    
    
    // MOCKUP
    
    var files: [Any] = {
        let items: [String] = ["File 1", "File 2", "File 3"]
        return items
    }()

}

